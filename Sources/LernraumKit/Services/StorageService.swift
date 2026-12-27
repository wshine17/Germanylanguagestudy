import Foundation

/// Local-first transparent JSON persistence with:
/// - Ultra-fast v2 delta storage (`progress_v2.json`, <5–50 KB per save instead of rewriting 5,700 static cards)
/// - Automatic v1 (`library.json`) migration
/// - Rolling 10-day automatic backups + JSON / Anki TSV import-export
public final class StorageService: Sendable {
    public let baseDirectory: URL

    public init(baseDirectory: URL? = nil) {
        if let baseDirectory {
            self.baseDirectory = baseDirectory
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
            self.baseDirectory = appSupport.appendingPathComponent("Lernraum", isDirectory: true)
        }
    }

    public var progressFileURL: URL {
        baseDirectory.appendingPathComponent("progress_v2.json")
    }

    public var legacyLibraryFileURL: URL {
        baseDirectory.appendingPathComponent("library.json")
    }

    public var backupsDirectoryURL: URL {
        baseDirectory.appendingPathComponent("backups", isDirectory: true)
    }

    // MARK: - V2 Delta Load & Save (Primary)

    public func loadProgressSnapshot() -> UserProgressSnapshot? {
        if FileManager.default.fileExists(atPath: progressFileURL.path) {
            do {
                let data = try Data(contentsOf: progressFileURL)
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                return try decoder.decode(UserProgressSnapshot.self, from: data)
            } catch {
                return nil
            }
        }
        // Seamless one-time migration from v1 library.json if present
        if let legacy = loadLegacyLibrary() {
            var progressMap: [String: FSRSProgress] = [:]
            var customCards: [VocabCard] = []
            for card in legacy.cards {
                if card.isCustom {
                    customCards.append(card)
                }
                if card.fsrs.state != .new || card.fsrs.reps > 0 {
                    progressMap[card.id] = card.fsrs
                }
            }
            let customDecks = legacy.decks.filter(\.isCustom)
            return UserProgressSnapshot(
                schemaVersion: 2,
                progressByCardId: progressMap,
                customCards: customCards,
                editedBuiltInCards: [:],
                customDecks: customDecks,
                customPassages: legacy.customPassages,
                completedReadingIds: legacy.completedReadingIds,
                activities: legacy.activities,
                dailyBonusNewByDate: [:],
                settings: legacy.settings,
                updatedAt: legacy.updatedAt
            )
        }
        return nil
    }

    public func saveProgressSnapshot(_ snapshot: UserProgressSnapshot) throws {
        let fm = FileManager.default
        try fm.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        try fm.createDirectory(at: backupsDirectoryURL, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(snapshot)

        try data.write(to: progressFileURL, options: [.atomic])
        try writeDailyBackupIfNeeded(data: data)
    }

    // MARK: - Legacy V1 Load & Full Export/Import

    public func loadLegacyLibrary() -> PersistedLibrary? {
        guard FileManager.default.fileExists(atPath: legacyLibraryFileURL.path) else {
            return nil
        }
        do {
            let data = try Data(contentsOf: legacyLibraryFileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(PersistedLibrary.self, from: data)
        } catch {
            return nil
        }
    }

    public func exportProgressJSONData(from snapshot: UserProgressSnapshot) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(snapshot)
    }

    public func decodeProgressOrLegacy(from data: Data) throws -> UserProgressSnapshot {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let v2 = try? decoder.decode(UserProgressSnapshot.self, from: data), v2.schemaVersion >= 2 {
            return v2
        }
        let v1 = try decoder.decode(PersistedLibrary.self, from: data)
        var progressMap: [String: FSRSProgress] = [:]
        var customCards: [VocabCard] = []
        for card in v1.cards {
            if card.isCustom { customCards.append(card) }
            if card.fsrs.state != .new || card.fsrs.reps > 0 {
                progressMap[card.id] = card.fsrs
            }
        }
        return UserProgressSnapshot(
            schemaVersion: 2,
            progressByCardId: progressMap,
            customCards: customCards,
            editedBuiltInCards: [:],
            customDecks: v1.decks.filter(\.isCustom),
            customPassages: v1.customPassages,
            completedReadingIds: v1.completedReadingIds,
            activities: v1.activities,
            dailyBonusNewByDate: [:],
            settings: v1.settings,
            updatedAt: v1.updatedAt
        )
    }

    /// Exports cards in Anki-compatible tab-separated format (Front \t Back \t Tags).
    public func exportAnkiTSV(cards: [VocabCard]) -> String {
        var lines: [String] = [
            "#separator:tab",
            "#html:false",
            "#columns:German\tMeaning\tExample\tLevel\tTags"
        ]
        for card in cards {
            let front = card.plural.isEmpty ? card.displayHeadword : "\(card.displayHeadword) (\(card.plural))"
            let meaning = card.chinese == card.english ? card.english : "\(card.chinese) | \(card.english)"
            let example = card.exampleDE.isEmpty ? "" : (card.exampleZH.isEmpty ? "\(card.exampleDE) — \(card.exampleEN)" : "\(card.exampleDE) — \(card.exampleZH)")
            let tags = ([card.level.rawValue, card.partOfSpeech.rawValue] + card.tags)
                .map { $0.replacingOccurrences(of: " ", with: "_") }
                .joined(separator: " ")
            let row = [front, meaning, example, card.level.rawValue, tags]
                .map { $0.replacingOccurrences(of: "\t", with: " ").replacingOccurrences(of: "\n", with: " ") }
                .joined(separator: "\t")
            lines.append(row)
        }
        return lines.joined(separator: "\n")
    }

    public static func dateKey(for date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    private func writeDailyBackupIfNeeded(data: Data) throws {
        let fm = FileManager.default
        let todayKey = Self.dateKey()
        let backupURL = backupsDirectoryURL.appendingPathComponent("progress-\(todayKey).json")
        if !fm.fileExists(atPath: backupURL.path) {
            try data.write(to: backupURL, options: [.atomic])
            pruneOldBackups(keepCount: 10)
        }
    }

    private func pruneOldBackups(keepCount: Int) {
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(
            at: backupsDirectoryURL,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        let sorted = urls
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }

        if sorted.count > keepCount {
            for url in sorted.dropFirst(keepCount) {
                try? fm.removeItem(at: url)
            }
        }
    }
}
