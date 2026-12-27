import Foundation

/// Local-first transparent JSON persistence with atomic writes, rolling 10-day backups,
/// and JSON / Anki TSV import-export (inspired by REA analysis of Anvi.app).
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

    public var libraryFileURL: URL {
        baseDirectory.appendingPathComponent("library.json")
    }

    public var backupsDirectoryURL: URL {
        baseDirectory.appendingPathComponent("backups", isDirectory: true)
    }

    public func loadLibrary() -> PersistedLibrary? {
        guard FileManager.default.fileExists(atPath: libraryFileURL.path) else {
            return nil
        }
        do {
            let data = try Data(contentsOf: libraryFileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(PersistedLibrary.self, from: data)
        } catch {
            return nil
        }
    }

    public func saveLibrary(_ library: PersistedLibrary) throws {
        let fm = FileManager.default
        try fm.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        try fm.createDirectory(at: backupsDirectoryURL, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(library)

        try data.write(to: libraryFileURL, options: [.atomic])
        try writeDailyBackupIfNeeded(data: data)
    }

    public func exportJSONData(from library: PersistedLibrary) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(library)
    }

    public func decodeLibrary(from data: Data) throws -> PersistedLibrary {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(PersistedLibrary.self, from: data)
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
            let meaning = "\(card.chinese) | \(card.english)"
            let example = card.exampleDE.isEmpty ? "" : "\(card.exampleDE) — \(card.exampleZH)"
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
        let backupURL = backupsDirectoryURL.appendingPathComponent("library-\(todayKey).json")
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
