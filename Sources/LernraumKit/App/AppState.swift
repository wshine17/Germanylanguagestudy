import Foundation
import Observation
import SwiftUI

public enum SidebarDestination: Hashable, Sendable {
    case today
    case teacher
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
/// Scales cleanly to 5,700+ Goethe A1–C2 German words with:
/// - O(1) indexed dictionary lookups for interactive Lektüre reading
/// - Sub-millisecond delta persistence (<5–50 KB JSON writes)
/// - Automatic midnight new-word refresh + optional "+10 extra today" unlock
@MainActor
@Observable
public final class AppState {
    public var selectedDestination: SidebarDestination = .today
    public var selectedReviewDeckId: String? = nil

    public var decks: [Deck] = []
    public var cards: [VocabCard] = []
    public var customPassages: [ReadingPassage] = []
    public var completedReadingIds: Set<String> = []
    public var completedTeacherIds: Set<String> = []
    public var activities: [DailyActivityRecord] = []
    public var dailyBonusNewByDate: [String: Int] = [:]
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

    /// Fast O(1) lookup index (lowercased German headword / plural token -> index in `cards`)
    @ObservationIgnored
    public private(set) var cardLookupIndex: [String: Int] = [:]

    @ObservationIgnored
    private var editedBuiltInCardIds: Set<String> = []

    @ObservationIgnored
    private var undoStack: [ReviewUndoSnapshot] = []
    private let maxUndoDepth = 20

    public init(storage: StorageService = StorageService(), lexiconURL: URL? = nil) {
        self.storage = storage
        loadOrBootstrap(lexiconURL: lexiconURL)
    }

    // MARK: - Bootstrap & Ultra-Fast Delta Persistence

    private func loadOrBootstrap(lexiconURL: URL?) {
        let baseDecks = CurriculumVocab.defaultDecks
        var combinedCards = CurriculumVocab.defaultCards
        let lexiconCards = LexiconLoader.loadBundledLexiconCards(explicitURL: lexiconURL)
        combinedCards.reserveCapacity(combinedCards.count + lexiconCards.count)
        combinedCards.append(contentsOf: lexiconCards)

        if let saved = storage.loadProgressSnapshot() {
            // Merge custom decks
            var mergedDecks = baseDecks
            let baseDeckIds = Set(baseDecks.map(\.id))
            for customDeck in saved.customDecks where !baseDeckIds.contains(customDeck.id) {
                mergedDecks.insert(customDeck, at: 0)
            }
            self.decks = mergedDecks

            // Apply user edits & FSRS progress onto built-in lexicon
            for idx in combinedCards.indices {
                let id = combinedCards[idx].id
                if let edited = saved.editedBuiltInCards[id] {
                    combinedCards[idx] = edited
                    editedBuiltInCardIds.insert(id)
                }
                if let progress = saved.progressByCardId[id] {
                    combinedCards[idx].fsrs = progress
                }
            }

            // Prepend user custom/mined cards
            var customWithProgress = saved.customCards
            for idx in customWithProgress.indices {
                if let progress = saved.progressByCardId[customWithProgress[idx].id] {
                    customWithProgress[idx].fsrs = progress
                }
            }
            self.cards = customWithProgress + combinedCards
            self.customPassages = saved.customPassages
            self.completedReadingIds = Set(saved.completedReadingIds)
            self.completedTeacherIds = Set(saved.completedTeacherIds)
            self.activities = saved.activities
            self.dailyBonusNewByDate = saved.dailyBonusNewByDate
            self.settings = saved.settings
        } else {
            self.decks = baseDecks
            self.cards = combinedCards
            self.customPassages = []
            self.completedReadingIds = []
            self.completedTeacherIds = []
            self.activities = []
            self.dailyBonusNewByDate = [:]
            self.settings = AppSettings()
            persist()
        }

        rebuildLookupIndex()
    }

    private func rebuildLookupIndex() {
        var index: [String: Int] = [:]
        index.reserveCapacity(cards.count * 2)
        for (i, card) in cards.enumerated() {
            let key = card.german.lowercased()
            if index[key] == nil {
                index[key] = i
            }
            if !card.plural.isEmpty {
                let pluralWords = card.plural.lowercased()
                    .components(separatedBy: CharacterSet.letters.inverted)
                    .filter { $0.count >= 3 && $0 != "die" && $0 != "der" && $0 != "das" }
                for pw in pluralWords where index[pw] == nil {
                    index[pw] = i
                }
            }
        }
        self.cardLookupIndex = index
    }

    public func buildProgressSnapshot() -> UserProgressSnapshot {
        var progressById: [String: FSRSProgress] = [:]
        var customCards: [VocabCard] = []
        var editedCore: [String: VocabCard] = [:]

        for card in cards {
            if card.fsrs.state != .new || card.fsrs.reps > 0 {
                progressById[card.id] = card.fsrs
            }
            if card.isCustom {
                customCards.append(card)
            } else if editedBuiltInCardIds.contains(card.id) {
                editedCore[card.id] = card
            }
        }

        // Keep only recent 7 days of daily bonus overrides
        let recentBonusKeys = Set(dailyBonusNewByDate.keys.sorted().suffix(7))
        let trimmedBonuses = dailyBonusNewByDate.filter { recentBonusKeys.contains($0.key) }

        return UserProgressSnapshot(
            schemaVersion: 2,
            progressByCardId: progressById,
            customCards: customCards,
            editedBuiltInCards: editedCore,
            customDecks: decks.filter(\.isCustom),
            customPassages: customPassages,
            completedReadingIds: Array(completedReadingIds),
            completedTeacherIds: Array(completedTeacherIds),
            activities: Array(activities.suffix(120)),
            dailyBonusNewByDate: trimmedBonuses,
            settings: settings,
            updatedAt: Date()
        )
    }

    public func persist() {
        let snapshot = buildProgressSnapshot()
        do {
            try storage.saveProgressSnapshot(snapshot)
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

    // MARK: - Daily Auto-Refresh & Metrics

    public var allPassages: [ReadingPassage] {
        customPassages + CurriculumReadings.defaultPassages
    }

    public var nounCards: [VocabCard] {
        cards.filter { $0.partOfSpeech == .noun && GermanGender.nounCases.contains($0.gender) }
    }

    public var todayKey: String {
        StorageService.dateKey(for: Date())
    }

    public func activity(for date: Date) -> DailyActivityRecord {
        let key = StorageService.dateKey(for: date)
        return activities.first(where: { $0.dateKey == key }) ?? DailyActivityRecord(dateKey: key)
    }

    public var todayActivity: DailyActivityRecord {
        activity(for: Date())
    }

    public func effectiveDailyNewLimit(for date: Date = Date()) -> Int {
        let key = StorageService.dateKey(for: date)
        return settings.dailyNewLimit + (dailyBonusNewByDate[key] ?? 0)
    }

    public func remainingNewAllowance(for date: Date = Date()) -> Int {
        let learnedToday = activity(for: date).newCardsLearned
        return max(0, effectiveDailyNewLimit(for: date) - learnedToday)
    }

    /// Lets the learner pull extra fresh words for today only (automatically resets to `dailyNewLimit` tomorrow).
    public func unlockExtraNewCardsToday(count: Int = 10, now: Date = Date()) {
        let key = StorageService.dateKey(for: now)
        dailyBonusNewByDate[key, default: 0] += count
        persist()
        showToast("已为今日解锁额外 +\(count) 个新词（明日自动恢复每日 \(settings.dailyNewLimit) 词）")
    }

    public var masteredCount: Int {
        cards.filter { $0.fsrs.isMastered }.count
    }

    public var learnedCount: Int {
        cards.filter { $0.fsrs.state != .new }.count
    }

    public var unlearnedCount: Int {
        cards.count - learnedCount
    }

    public var estimatedFreshDaysRemaining: Int {
        guard settings.dailyNewLimit > 0 else { return 0 }
        return Int(ceil(Double(unlearnedCount) / Double(settings.dailyNewLimit)))
    }

    public var todayFreshPreview: [VocabCard] {
        let limit = min(6, max(4, remainingNewAllowance()))
        return Array(cards.lazy.filter { $0.fsrs.state == .new }.prefix(limit))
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

    /// Returns today's review queue: all FSRS due reviews first, followed by today's fresh new-word allowance.
    /// Automatically refreshes a brand-new batch every calendar day!
    public func reviewQueue(forDeckId deckId: String? = nil, now: Date = Date()) -> [VocabCard] {
        var due: [VocabCard] = []
        var fresh: [VocabCard] = []
        let newAllowance = remainingNewAllowance(for: now)
        fresh.reserveCapacity(newAllowance)

        for card in cards {
            if let deckId, card.deckId != deckId { continue }
            if card.fsrs.isDue(at: now) {
                due.append(card)
            } else if card.fsrs.state == .new && fresh.count < newAllowance {
                fresh.append(card)
            }
        }
        due.sort { $0.fsrs.dueDate < $1.fsrs.dueDate }
        return due + fresh
    }

    public func dueCount(forDeckId deckId: String? = nil, now: Date = Date()) -> Int {
        let newAllowance = remainingNewAllowance(for: now)
        var dueTotal = 0
        var newFound = 0
        for card in cards {
            if let deckId, card.deckId != deckId { continue }
            if card.fsrs.isDue(at: now) {
                dueTotal += 1
            } else if card.fsrs.state == .new && newFound < newAllowance {
                newFound += 1
            }
        }
        return dueTotal + newFound
    }

    public func cardCount(forDeckId deckId: String) -> Int {
        cards.reduce(0) { $0 + ($1.deckId == deckId ? 1 : 0) }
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
        var total = 0
        var learned = 0
        for card in cards where card.level == level {
            total += 1
            if card.fsrs.state != .new { learned += 1 }
        }
        return (learned, total)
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
            if !card.isCustom {
                editedBuiltInCardIds.insert(card.id)
            }
        } else {
            cards.insert(card, at: 0)
        }
        rebuildLookupIndex()
        persist()
    }

    public func deleteCard(id: String) {
        cards.removeAll { $0.id == id }
        rebuildLookupIndex()
        persist()
    }

    public func mineGlossToVocabulary(_ gloss: ReadingTokenGloss, exampleDE: String, exampleZH: String) {
        let normalizedLemma = gloss.lemma.lowercased()
        if let existingIdx = cardLookupIndex[normalizedLemma], existingIdx < cards.count {
            let existing = cards[existingIdx]
            // Prioritize this existing word into today's due review queue!
            if existing.fsrs.state == .new {
                cards[existingIdx].fsrs.state = .learning
                cards[existingIdx].fsrs.dueDate = Date()
                persist()
                showToast("已将「\(existing.displayHeadword)」提前加入今日复习队列")
            } else {
                showToast("「\(existing.displayHeadword)」已在你的学习计划中")
            }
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
            fsrs: FSRSProgress(state: .learning, dueDate: Date()),
            isCustom: true,
            createdAt: Date()
        )
        cards.insert(newCard, at: 0)
        rebuildLookupIndex()
        persist()
        showToast("已加入词卡并排入今日复习：\(newCard.displayHeadword)")
    }

    public func addCustomPassage(title: String, rawGermanText: String, level: CEFRLevel) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let lines = rawGermanText
            .components(separatedBy: CharacterSet.newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var sentences: [ReadingSentence] = []
        for (lineIdx, line) in lines.enumerated() {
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

    public func toggleTeacherItemCompleted(id: String) {
        if completedTeacherIds.contains(id) {
            completedTeacherIds.remove(id)
        } else {
            completedTeacherIds.insert(id)
        }
        persist()
    }

    public func markTeacherItemCompleted(id: String) {
        if !completedTeacherIds.contains(id) {
            completedTeacherIds.insert(id)
            persist()
        }
    }

    public var totalTeacherMilestones: Int {
        CurriculumTeacher.roadmapStages.count + CurriculumTeacher.microLessons.count
    }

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

    public func importProgressJSON(from data: Data) throws -> Int {
        let imported = try storage.decodeProgressOrLegacy(from: data)
        var updatedCount = 0

        let indexById = Dictionary(uniqueKeysWithValues: cards.enumerated().map { ($0.element.id, $0.offset) })
        for (id, fsrs) in imported.progressByCardId {
            if let idx = indexById[id] {
                if (fsrs.lastReview ?? .distantPast) >= (cards[idx].fsrs.lastReview ?? .distantPast) {
                    cards[idx].fsrs = fsrs
                    updatedCount += 1
                }
            }
        }
        for custom in imported.customCards where indexById[custom.id] == nil {
            cards.insert(custom, at: 0)
            updatedCount += 1
        }
        for deck in imported.customDecks where !decks.contains(where: { $0.id == deck.id }) {
            decks.insert(deck, at: 0)
        }
        rebuildLookupIndex()
        persist()
        return updatedCount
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
