import Foundation
import Observation
import SwiftUI

public enum SidebarDestination: Hashable, Sendable {
    case today
    case review
    case genderTrainer
    case reader
    case verbLab
    case grammar
    case vocabulary
    case deck(String)
}

public struct ReviewUndoSnapshot: Sendable {
    public let cardId: String
    public let previousProgress: FSRSProgress
    public let wasNewCard: Bool
    public let dateKey: String
}

/// Central @Observable state coordinator for Lernraum.
/// Designed for low memory footprint: no background timers, bounded undo buffer, lazy lookups.
@MainActor
@Observable
public final class AppState {
    public var selectedDestination: SidebarDestination = .today
    public var selectedReviewDeckId: String? = nil

    public var decks: [Deck] = []
    public var cards: [VocabCard] = []
    public var customPassages: [ReadingPassage] = []
    public var completedReadingIds: Set<String> = []
    public var activities: [DailyActivityRecord] = []
    public var settings: AppSettings = AppSettings()

    // Ephemeral modal / UI presentation state
    public var showQuickLookup: Bool = false
    public var quickLookupInitialQuery: String = ""
    public var showNewCardSheet: Bool = false
    public var newCardInitialGerman: String = ""
    public var showSettingsSheet: Bool = false
    public var statusToast: String? = nil

    public let speech = SpeechService()
    public let fsrs = FSRSEngine()
    public let storage: StorageService

    private var undoStack: [ReviewUndoSnapshot] = []
    private let maxUndoDepth = 20

    public init(storage: StorageService = StorageService()) {
        self.storage = storage
        loadOrBootstrap()
    }

    // MARK: - Persistence & Bootstrap

    private func loadOrBootstrap() {
        if let saved = storage.loadLibrary() {
            self.decks = mergeDefaultDecks(saved: saved.decks)
            self.cards = mergeDefaultCards(saved: saved.cards)
            self.customPassages = saved.customPassages
            self.completedReadingIds = Set(saved.completedReadingIds)
            self.activities = saved.activities
            self.settings = saved.settings
        } else {
            self.decks = CurriculumVocab.defaultDecks
            self.cards = CurriculumVocab.defaultCards
            self.customPassages = []
            self.completedReadingIds = []
            self.activities = []
            self.settings = AppSettings()
            persist()
        }
    }

    private func mergeDefaultDecks(saved: [Deck]) -> [Deck] {
        var result = saved
        let existingIds = Set(saved.map(\.id))
        for deck in CurriculumVocab.defaultDecks where !existingIds.contains(deck.id) {
            result.append(deck)
        }
        return result
    }

    private func mergeDefaultCards(saved: [VocabCard]) -> [VocabCard] {
        var result = saved
        let existingIds = Set(saved.map(\.id))
        for card in CurriculumVocab.defaultCards where !existingIds.contains(card.id) {
            result.append(card)
        }
        return result
    }

    public func persist() {
        let snapshot = PersistedLibrary(
            schemaVersion: 1,
            decks: decks,
            cards: cards,
            customPassages: customPassages,
            completedReadingIds: Array(completedReadingIds),
            activities: Array(activities.suffix(120)), // keep bounded for low memory & fast JSON I/O
            settings: settings,
            updatedAt: Date()
        )
        do {
            try storage.saveLibrary(snapshot)
        } catch {
            showToast("本地保存失败：\(error.localizedDescription)")
        }
    }

    public func showToast(_ message: String) {
        statusToast = message
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            if self?.statusToast == message {
                self?.statusToast = nil
            }
        }
    }

    // MARK: - Computed Metrics & Queues

    public var allPassages: [ReadingPassage] {
        customPassages + CurriculumReadings.defaultPassages
    }

    public var nounCards: [VocabCard] {
        cards.filter { $0.partOfSpeech == .noun && GermanGender.nounCases.contains($0.gender) }
    }

    public var todayKey: String {
        StorageService.dateKey(for: Date())
    }

    public var todayActivity: DailyActivityRecord {
        activities.first(where: { $0.dateKey == todayKey }) ?? DailyActivityRecord(dateKey: todayKey)
    }

    public var masteredCount: Int {
        cards.filter { $0.fsrs.isMastered }.count
    }

    public var learnedCount: Int {
        cards.filter { $0.fsrs.state != .new }.count
    }

    public var currentStreakDays: Int {
        let activeKeys = Set(activities.filter { $0.totalActions > 0 }.map(\.dateKey))
        guard !activeKeys.isEmpty else { return 0 }
        let cal = Calendar.current
        var streak = 0
        var cursor = Date()
        if !activeKeys.contains(StorageService.dateKey(for: cursor)) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: cursor),
                  activeKeys.contains(StorageService.dateKey(for: yesterday)) else {
                return 0
            }
            cursor = yesterday
        }
        while activeKeys.contains(StorageService.dateKey(for: cursor)) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    public func reviewQueue(forDeckId deckId: String? = nil, now: Date = Date()) -> [VocabCard] {
        let pool = deckId == nil ? cards : cards.filter { $0.deckId == deckId }
        let due = pool
            .filter { $0.fsrs.isDue(at: now) }
            .sorted { $0.fsrs.dueDate < $1.fsrs.dueDate }

        let newRemaining = max(0, settings.dailyNewLimit - todayActivity.newCardsLearned)
        let newSlice = Array(
            pool
                .filter { $0.fsrs.state == .new }
                .prefix(newRemaining)
        )
        return due + newSlice
    }

    public func dueCount(forDeckId deckId: String? = nil, now: Date = Date()) -> Int {
        reviewQueue(forDeckId: deckId, now: now).count
    }

    public var canUndoReview: Bool {
        !undoStack.isEmpty
    }

    public var last14DaysChartData: [(date: Date, label: String, count: Int)] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let byKey = Dictionary(uniqueKeysWithValues: activities.map { ($0.dateKey, $0.totalActions) })
        let shortFormatter = DateFormatter()
        shortFormatter.dateFormat = "M/d"

        return (0..<14).reversed().compactMap { offset in
            guard let day = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let key = StorageService.dateKey(for: day)
            return (day, shortFormatter.string(from: day), byKey[key] ?? 0)
        }
    }

    public func cefrProgress(for level: CEFRLevel) -> (learned: Int, total: Int) {
        let matching = cards.filter { $0.level == level }
        let learned = matching.filter { $0.fsrs.state != .new }.count
        return (learned, matching.count)
    }

    // MARK: - Review Actions

    public func rateCard(id: String, rating: FSRSRating, now: Date = Date()) {
        guard let index = cards.firstIndex(where: { $0.id == id }) else { return }
        let previous = cards[index].fsrs
        let wasNew = previous.state == .new

        let updated = fsrs.schedule(
            current: previous,
            rating: rating,
            now: now,
            desiredRetention: settings.desiredRetention
        )
        cards[index].fsrs = updated

        let key = StorageService.dateKey(for: now)
        recordActivity(dateKey: key, reviewsDelta: 1, newDelta: wasNew ? 1 : 0)

        undoStack.append(
            ReviewUndoSnapshot(
                cardId: id,
                previousProgress: previous,
                wasNewCard: wasNew,
                dateKey: key
            )
        )
        if undoStack.count > maxUndoDepth {
            undoStack.removeFirst(undoStack.count - maxUndoDepth)
        }
        persist()
    }

    @discardableResult
    public func undoLastReview() -> String? {
        guard let snap = undoStack.popLast(),
              let index = cards.firstIndex(where: { $0.id == snap.cardId }) else {
            return nil
        }
        cards[index].fsrs = snap.previousProgress
        recordActivity(dateKey: snap.dateKey, reviewsDelta: -1, newDelta: snap.wasNewCard ? -1 : 0)
        persist()
        showToast("已撤销上一条评分")
        return snap.cardId
    }

    public func recordGenderDrill(correct: Bool, cardId: String) {
        recordActivity(dateKey: todayKey, genderTotalDelta: 1, genderCorrectDelta: correct ? 1 : 0)
        // If user missed the gender of a known card, gently schedule it due soon for reinforcement
        if !correct, let index = cards.firstIndex(where: { $0.id == cardId }) {
            if cards[index].fsrs.state == .review {
                cards[index].fsrs.dueDate = Date()
            }
        }
        persist()
    }

    private func recordActivity(
        dateKey: String,
        reviewsDelta: Int = 0,
        newDelta: Int = 0,
        genderTotalDelta: Int = 0,
        genderCorrectDelta: Int = 0
    ) {
        if let idx = activities.firstIndex(where: { $0.dateKey == dateKey }) {
            activities[idx].reviewsCompleted = max(0, activities[idx].reviewsCompleted + reviewsDelta)
            activities[idx].newCardsLearned = max(0, activities[idx].newCardsLearned + newDelta)
            activities[idx].genderDrillsCompleted = max(0, activities[idx].genderDrillsCompleted + genderTotalDelta)
            activities[idx].genderDrillsCorrect = max(0, activities[idx].genderDrillsCorrect + genderCorrectDelta)
        } else {
            activities.append(
                DailyActivityRecord(
                    dateKey: dateKey,
                    reviewsCompleted: max(0, reviewsDelta),
                    newCardsLearned: max(0, newDelta),
                    genderDrillsCompleted: max(0, genderTotalDelta),
                    genderDrillsCorrect: max(0, genderCorrectDelta)
                )
            )
        }
    }

    // MARK: - Card & Reading CRUD + macOS Services Intake

    public func addOrUpdateCard(_ card: VocabCard) {
        if let idx = cards.firstIndex(where: { $0.id == card.id }) {
            cards[idx] = card
        } else {
            cards.insert(card, at: 0)
        }
        persist()
    }

    public func deleteCard(id: String) {
        cards.removeAll { $0.id == id }
        persist()
    }

    public func mineGlossToVocabulary(_ gloss: ReadingTokenGloss, exampleDE: String, exampleZH: String) {
        let normalizedLemma = gloss.lemma.lowercased()
        if let existing = cards.first(where: { $0.german.lowercased() == normalizedLemma }) {
            showToast("「\(existing.displayHeadword)」已在词库中")
            return
        }
        let targetDeckId = ensureCustomDeckId()
        let newCard = VocabCard(
            id: "mined_\(UUID().uuidString.prefix(8))",
            deckId: targetDeckId,
            german: gloss.lemma,
            gender: gloss.gender,
            plural: gloss.plural,
            partOfSpeech: gloss.partOfSpeech,
            ipa: gloss.ipa,
            chinese: gloss.chinese,
            english: gloss.english,
            exampleDE: exampleDE,
            exampleZH: exampleZH,
            grammarNote: gloss.grammarNote,
            level: .a2,
            tags: ["阅读采词"],
            fsrs: FSRSProgress(state: .new, dueDate: Date()),
            isCustom: true,
            createdAt: Date()
        )
        cards.insert(newCard, at: 0)
        persist()
        showToast("已加入词卡：\(newCard.displayHeadword)")
    }

    public func addCustomPassage(title: String, rawGermanText: String, level: CEFRLevel) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let lines = rawGermanText
            .components(separatedBy: CharacterSet.newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var sentences: [ReadingSentence] = []
        for (lineIdx, line) in lines.enumerated() {
            // Split long paragraphs by sentence end punctuation while keeping punctuation attached
            let parts = splitGermanSentences(line)
            for (partIdx, part) in parts.enumerated() {
                sentences.append(
                    ReadingSentence(
                        id: "custom_\(lineIdx)_\(partIdx)_\(UUID().uuidString.prefix(4))",
                        german: part,
                        chinese: "（自定义导入文章 · 点击任意德语词查词或收卡）",
                        english: ""
                    )
                )
            }
        }
        guard !sentences.isEmpty else { return }

        let wordCount = rawGermanText.split(whereSeparator: \.isWhitespace).count
        let passage = ReadingPassage(
            id: "custom_reading_\(UUID().uuidString.prefix(8))",
            title: trimmedTitle.isEmpty ? "自定义德语阅读" : trimmedTitle,
            subtitle: "用户导入 · \(wordCount) 词",
            level: level,
            category: "我的导入",
            readingMinutes: max(1, wordCount / 110),
            sentences: sentences,
            glosses: [],
            isCustom: true,
            createdAt: Date()
        )
        customPassages.insert(passage, at: 0)
        persist()
        showToast("已导入阅读篇目：\(passage.title)")
    }

    public func toggleReadingCompleted(id: String) {
        if completedReadingIds.contains(id) {
            completedReadingIds.remove(id)
        } else {
            completedReadingIds.insert(id)
        }
        persist()
    }

    /// Invoked from macOS NSServices ("Add to Lernraum") when user highlights German text in any app.
    public func handleIncomingServiceText(_ text: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        quickLookupInitialQuery = cleaned
        showQuickLookup = true
        showToast("已接收系统划词：\(String(cleaned.prefix(24)))")
    }

    public func startReview(deckId: String? = nil) {
        selectedReviewDeckId = deckId
        selectedDestination = .review
    }

    public func importLibraryJSON(from data: Data) throws -> Int {
        let imported = try storage.decodeLibrary(from: data)
        var added = 0
        let existingById = Dictionary(uniqueKeysWithValues: cards.enumerated().map { ($0.element.id, $0.offset) })
        for card in imported.cards {
            if let idx = existingById[card.id] {
                if (card.fsrs.lastReview ?? .distantPast) > (cards[idx].fsrs.lastReview ?? .distantPast) {
                    cards[idx] = card
                }
            } else {
                cards.append(card)
                added += 1
            }
        }
        for deck in imported.decks where !decks.contains(where: { $0.id == deck.id }) {
            decks.append(deck)
        }
        persist()
        return added
    }

    public func buildPersistedSnapshot() -> PersistedLibrary {
        PersistedLibrary(
            schemaVersion: 1,
            decks: decks,
            cards: cards,
            customPassages: customPassages,
            completedReadingIds: Array(completedReadingIds),
            activities: activities,
            settings: settings,
            updatedAt: Date()
        )
    }

    public func ensureCustomDeckId() -> String {
        let customId = "meine_karten"
        if !decks.contains(where: { $0.id == customId }) {
            decks.insert(
                Deck(
                    id: customId,
                    name: "我的自建与采词",
                    germanTitle: "Meine Sammlung",
                    subtitle: "从阅读器和划词服务收集的个人专属词卡",
                    symbolName: "bookmark",
                    level: .a2,
                    isCustom: true
                ),
                at: 0
            )
        }
        return customId
    }

    private func splitGermanSentences(_ paragraph: String) -> [String] {
        var result: [String] = []
        var current = ""
        for ch in paragraph {
            current.append(ch)
            if ch == "." || ch == "!" || ch == "?" {
                let trimmed = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.count >= 4 {
                    result.append(trimmed)
                    current = ""
                }
            }
        }
        let remainder = current.trimmingCharacters(in: .whitespacesAndNewlines)
        if !remainder.isEmpty {
            result.append(remainder)
        }
        return result
    }
}
