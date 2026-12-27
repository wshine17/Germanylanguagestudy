import Foundation

// MARK: - CEFR & Linguistic Enums

public enum CEFRLevel: String, Codable, CaseIterable, Identifiable, Sendable, Comparable {
    case a1 = "A1"
    case a2 = "A2"
    case b1 = "B1"
    case b2 = "B2"
    case c1 = "C1"
    case c2 = "C2"

    public var id: String { rawValue }

    public var titleZH: String {
        switch self {
        case .a1: return "A1 入门"
        case .a2: return "A2 基础"
        case .b1: return "B1 进阶"
        case .b2: return "B2 高阶"
        case .c1: return "C1 流利"
        case .c2: return "C2 精通"
        }
    }

    public var rank: Int {
        switch self {
        case .a1: return 1
        case .a2: return 2
        case .b1: return 3
        case .b2: return 4
        case .c1: return 5
        case .c2: return 6
        }
    }

    public static func < (lhs: CEFRLevel, rhs: CEFRLevel) -> Bool {
        lhs.rank < rhs.rank
    }
}

public enum GermanGender: String, Codable, CaseIterable, Identifiable, Sendable {
    case masculine = "der"
    case feminine = "die"
    case neuter = "das"
    case plural = "die (Pl.)"
    case none = ""

    public var id: String { rawValue }

    public var article: String {
        switch self {
        case .masculine: return "der"
        case .feminine: return "die"
        case .neuter: return "das"
        case .plural: return "die"
        case .none: return ""
        }
    }

    public var shortLabel: String {
        switch self {
        case .masculine: return "der · 阳性"
        case .feminine: return "die · 阴性"
        case .neuter: return "das · 中性"
        case .plural: return "die · 复数"
        case .none: return "非名词"
        }
    }

    public var grammaticalNameDE: String {
        switch self {
        case .masculine: return "Maskulinum"
        case .feminine: return "Femininum"
        case .neuter: return "Neutrum"
        case .plural: return "Plural"
        case .none: return "—"
        }
    }

    public static var nounCases: [GermanGender] {
        [.masculine, .feminine, .neuter]
    }
}

public enum PartOfSpeech: String, Codable, CaseIterable, Identifiable, Sendable {
    case noun = "Nomen"
    case verb = "Verb"
    case adjective = "Adjektiv"
    case adverb = "Adverb"
    case phrase = "Wendung"
    case preposition = "Präposition"
    case conjunction = "Konjunktion"

    public var id: String { rawValue }

    public var labelZH: String {
        switch self {
        case .noun: return "名词"
        case .verb: return "动词"
        case .adjective: return "形容词"
        case .adverb: return "副词"
        case .phrase: return "表达"
        case .preposition: return "介词"
        case .conjunction: return "连词"
        }
    }
}

// MARK: - FSRS Spaced Repetition Models

public enum FSRSCardState: String, Codable, CaseIterable, Sendable {
    case new
    case learning
    case review
    case relearning

    public var labelZH: String {
        switch self {
        case .new: return "新词"
        case .learning: return "学习中"
        case .review: return "复习"
        case .relearning: return "重学"
        }
    }
}

public enum FSRSRating: Int, Codable, CaseIterable, Identifiable, Sendable {
    case again = 1
    case hard = 2
    case good = 3
    case easy = 4

    public var id: Int { rawValue }

    public var titleDE: String {
        switch self {
        case .again: return "Nochmal"
        case .hard: return "Schwer"
        case .good: return "Gut"
        case .easy: return "Einfach"
        }
    }

    public var titleZH: String {
        switch self {
        case .again: return "重来"
        case .hard: return "困难"
        case .good: return "良好"
        case .easy: return "简单"
        }
    }

    public var shortcutKey: String {
        "\(rawValue)"
    }
}

public struct FSRSProgress: Codable, Equatable, Hashable, Sendable {
    public var state: FSRSCardState
    public var stability: Double
    public var difficulty: Double
    public var reps: Int
    public var lapses: Int
    public var elapsedDays: Double
    public var scheduledDays: Double
    public var dueDate: Date
    public var lastReview: Date?

    public init(
        state: FSRSCardState = .new,
        stability: Double = 0,
        difficulty: Double = 0,
        reps: Int = 0,
        lapses: Int = 0,
        elapsedDays: Double = 0,
        scheduledDays: Double = 0,
        dueDate: Date = Date(),
        lastReview: Date? = nil
    ) {
        self.state = state
        self.stability = stability
        self.difficulty = difficulty
        self.reps = reps
        self.lapses = lapses
        self.elapsedDays = elapsedDays
        self.scheduledDays = scheduledDays
        self.dueDate = dueDate
        self.lastReview = lastReview
    }

    public var isMastered: Bool {
        state == .review && stability >= 14.0
    }

    public func isDue(at date: Date = Date()) -> Bool {
        state != .new && dueDate <= date
    }
}

// MARK: - Vocabulary & Decks

public struct Deck: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var germanTitle: String
    public var subtitle: String
    public var symbolName: String
    public var level: CEFRLevel
    public var isCustom: Bool

    public init(
        id: String,
        name: String,
        germanTitle: String,
        subtitle: String,
        symbolName: String,
        level: CEFRLevel,
        isCustom: Bool = false
    ) {
        self.id = id
        self.name = name
        self.germanTitle = germanTitle
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.level = level
        self.isCustom = isCustom
    }
}

public struct VocabCard: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var deckId: String
    public var german: String
    public var gender: GermanGender
    public var plural: String
    public var partOfSpeech: PartOfSpeech
    public var ipa: String
    public var chinese: String
    public var english: String
    public var exampleDE: String
    public var exampleZH: String
    public var exampleEN: String
    public var grammarNote: String
    public var level: CEFRLevel
    public var tags: [String]
    public var fsrs: FSRSProgress
    public var isCustom: Bool
    public var createdAt: Date
    public var frequencyRank: Int?

    public init(
        id: String,
        deckId: String,
        german: String,
        gender: GermanGender = .none,
        plural: String = "",
        partOfSpeech: PartOfSpeech = .noun,
        ipa: String = "",
        chinese: String,
        english: String,
        exampleDE: String,
        exampleZH: String,
        exampleEN: String = "",
        grammarNote: String = "",
        level: CEFRLevel = .a1,
        tags: [String] = [],
        fsrs: FSRSProgress = FSRSProgress(),
        isCustom: Bool = false,
        createdAt: Date = Date(),
        frequencyRank: Int? = nil
    ) {
        self.id = id
        self.deckId = deckId
        self.german = german
        self.gender = gender
        self.plural = plural
        self.partOfSpeech = partOfSpeech
        self.ipa = ipa
        self.chinese = chinese
        self.english = english
        self.exampleDE = exampleDE
        self.exampleZH = exampleZH
        self.exampleEN = exampleEN
        self.grammarNote = grammarNote
        self.level = level
        self.tags = tags
        self.fsrs = fsrs
        self.isCustom = isCustom
        self.createdAt = createdAt
        self.frequencyRank = frequencyRank
    }

    public var displayHeadword: String {
        if partOfSpeech == .noun, !gender.article.isEmpty {
            return "\(gender.article) \(german)"
        }
        return german
    }

    /// Allocation-light direct query match across key fields without retaining giant concatenated strings.
    public func matches(query lowerQuery: String) -> Bool {
        if german.localizedCaseInsensitiveContains(lowerQuery) { return true }
        if chinese.localizedCaseInsensitiveContains(lowerQuery) { return true }
        if english.localizedCaseInsensitiveContains(lowerQuery) { return true }
        if !plural.isEmpty && plural.localizedCaseInsensitiveContains(lowerQuery) { return true }
        if !gender.article.isEmpty && displayHeadword.localizedCaseInsensitiveContains(lowerQuery) { return true }
        return false
    }

    public var searchableText: String {
        [displayHeadword, german, plural, chinese, english, exampleDE]
            .joined(separator: " ")
            .lowercased()
    }
}

// MARK: - Interactive Reading (Lektüre)

public struct ReadingTokenGloss: Codable, Identifiable, Hashable, Sendable {
    public var id: String { surface.lowercased() + "_" + lemma.lowercased() }
    public let surface: String
    public let lemma: String
    public let gender: GermanGender
    public let plural: String
    public let partOfSpeech: PartOfSpeech
    public let ipa: String
    public let chinese: String
    public let english: String
    public let grammarNote: String

    public init(
        surface: String,
        lemma: String,
        gender: GermanGender = .none,
        plural: String = "",
        partOfSpeech: PartOfSpeech = .noun,
        ipa: String = "",
        chinese: String,
        english: String,
        grammarNote: String = ""
    ) {
        self.surface = surface
        self.lemma = lemma
        self.gender = gender
        self.plural = plural
        self.partOfSpeech = partOfSpeech
        self.ipa = ipa
        self.chinese = chinese
        self.english = english
        self.grammarNote = grammarNote
    }
}

public struct ReadingSentence: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let german: String
    public let chinese: String
    public let english: String

    public init(id: String = UUID().uuidString, german: String, chinese: String, english: String) {
        self.id = id
        self.german = german
        self.chinese = chinese
        self.english = english
    }
}

public struct ReadingPassage: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public var title: String
    public var subtitle: String
    public var level: CEFRLevel
    public var category: String
    public var readingMinutes: Int
    public var sentences: [ReadingSentence]
    public var glosses: [ReadingTokenGloss]
    public var isCustom: Bool
    public var createdAt: Date

    public init(
        id: String,
        title: String,
        subtitle: String,
        level: CEFRLevel,
        category: String,
        readingMinutes: Int,
        sentences: [ReadingSentence],
        glosses: [ReadingTokenGloss] = [],
        isCustom: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.level = level
        self.category = category
        self.readingMinutes = readingMinutes
        self.sentences = sentences
        self.glosses = glosses
        self.isCustom = isCustom
        self.createdAt = createdAt
    }

    public var fullGermanText: String {
        sentences.map(\.german).joined(separator: " ")
    }
}

// MARK: - Verb Conjugation Lab

public enum VerbCategory: String, Codable, CaseIterable, Sendable {
    case core = "核心基础"
    case regular = "规则动词"
    case stemChanging = "元音变化"
    case modal = "情态动词"
    case separable = "可分动词"
    case irregular = "强变化动词"
}

public struct VerbForms: Codable, Hashable, Sendable {
    public let ich: String
    public let du: String
    public let erSieEs: String
    public let wir: String
    public let ihr: String
    public let sieSie: String

    public init(ich: String, du: String, erSieEs: String, wir: String, ihr: String, sieSie: String) {
        self.ich = ich
        self.du = du
        self.erSieEs = erSieEs
        self.wir = wir
        self.ihr = ihr
        self.sieSie = sieSie
    }

    public var pairs: [(pronoun: String, form: String)] {
        [
            ("ich", ich),
            ("du", du),
            ("er / sie / es", erSieEs),
            ("wir", wir),
            ("ihr", ihr),
            ("sie / Sie", sieSie)
        ]
    }
}

public struct VerbEntry: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let infinitive: String
    public let chinese: String
    public let english: String
    public let level: CEFRLevel
    public let category: VerbCategory
    public let auxiliary: String // "haben" or "sein"
    public let partizipII: String
    public let praesens: VerbForms
    public let praeteritum: VerbForms
    public let imperativeDu: String
    public let imperativeIhr: String
    public let imperativeSie: String
    public let exampleDE: String
    public let exampleZH: String
    public let grammarTip: String

    public init(
        id: String,
        infinitive: String,
        chinese: String,
        english: String,
        level: CEFRLevel,
        category: VerbCategory,
        auxiliary: String,
        partizipII: String,
        praesens: VerbForms,
        praeteritum: VerbForms,
        imperativeDu: String,
        imperativeIhr: String,
        imperativeSie: String,
        exampleDE: String,
        exampleZH: String,
        grammarTip: String
    ) {
        self.id = id
        self.infinitive = infinitive
        self.chinese = chinese
        self.english = english
        self.level = level
        self.category = category
        self.auxiliary = auxiliary
        self.partizipII = partizipII
        self.praesens = praesens
        self.praeteritum = praeteritum
        self.imperativeDu = imperativeDu
        self.imperativeIhr = imperativeIhr
        self.imperativeSie = imperativeSie
        self.exampleDE = exampleDE
        self.exampleZH = exampleZH
        self.grammarTip = grammarTip
    }

    public var perfektDisplay: String {
        "\(auxiliary) + \(partizipII)"
    }
}

// MARK: - Grammar Studio

public struct GrammarExample: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let german: String
    public let highlight: String
    public let chinese: String
    public let note: String

    public init(id: String = UUID().uuidString, german: String, highlight: String, chinese: String, note: String = "") {
        self.id = id
        self.german = german
        self.highlight = highlight
        self.chinese = chinese
        self.note = note
    }
}

public struct GrammarTable: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let headers: [String]
    public let rows: [[String]]

    public init(id: String = UUID().uuidString, title: String, headers: [String], rows: [[String]]) {
        self.id = id
        self.title = title
        self.headers = headers
        self.rows = rows
    }
}

public struct GrammarTopic: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let chapterNumber: Int
    public let titleDE: String
    public let titleZH: String
    public let level: CEFRLevel
    public let summary: String
    public let keyTakeaways: [String]
    public let tables: [GrammarTable]
    public let examples: [GrammarExample]
    public let commonPitfall: String

    public init(
        id: String,
        chapterNumber: Int,
        titleDE: String,
        titleZH: String,
        level: CEFRLevel,
        summary: String,
        keyTakeaways: [String],
        tables: [GrammarTable],
        examples: [GrammarExample],
        commonPitfall: String
    ) {
        self.id = id
        self.chapterNumber = chapterNumber
        self.titleDE = titleDE
        self.titleZH = titleZH
        self.level = level
        self.summary = summary
        self.keyTakeaways = keyTakeaways
        self.tables = tables
        self.examples = examples
        self.commonPitfall = commonPitfall
    }
}

public struct CaseMatrixExample: Codable, Identifiable, Hashable, Sendable {
    public var id: String { "\(caseName)_\(genderKey)_\(determinerType)" }
    public let caseName: String
    public let genderKey: String
    public let determinerType: String
    public let form: String
    public let exampleDE: String
    public let exampleZH: String
    public let explanation: String

    public init(
        caseName: String,
        genderKey: String,
        determinerType: String,
        form: String,
        exampleDE: String,
        exampleZH: String,
        explanation: String
    ) {
        self.caseName = caseName
        self.genderKey = genderKey
        self.determinerType = determinerType
        self.form = form
        self.exampleDE = exampleDE
        self.exampleZH = exampleZH
        self.explanation = explanation
    }
}

// MARK: - Activity, Settings & Persistence

public struct DailyActivityRecord: Codable, Identifiable, Hashable, Sendable {
    public var id: String { dateKey }
    public let dateKey: String // yyyy-MM-dd
    public var reviewsCompleted: Int
    public var newCardsLearned: Int
    public var genderDrillsCompleted: Int
    public var genderDrillsCorrect: Int

    public init(
        dateKey: String,
        reviewsCompleted: Int = 0,
        newCardsLearned: Int = 0,
        genderDrillsCompleted: Int = 0,
        genderDrillsCorrect: Int = 0
    ) {
        self.dateKey = dateKey
        self.reviewsCompleted = reviewsCompleted
        self.newCardsLearned = newCardsLearned
        self.genderDrillsCompleted = genderDrillsCompleted
        self.genderDrillsCorrect = genderDrillsCorrect
    }

    public var totalActions: Int {
        reviewsCompleted + genderDrillsCompleted
    }
}

public struct AppSettings: Codable, Equatable, Sendable {
    public var dailyNewLimit: Int
    public var dailyReviewGoal: Int
    public var desiredRetention: Double
    public var autoSpeakOnReveal: Bool
    public var slowSpeechMode: Bool
    public var showGenderTintInReader: Bool
    public var showParallelTranslationInReader: Bool
    public var preferredAppearance: AppearancePreference

    public init(
        dailyNewLimit: Int = 20,
        dailyReviewGoal: Int = 35,
        desiredRetention: Double = 0.90,
        autoSpeakOnReveal: Bool = true,
        slowSpeechMode: Bool = false,
        showGenderTintInReader: Bool = true,
        showParallelTranslationInReader: Bool = true,
        preferredAppearance: AppearancePreference = .system
    ) {
        self.dailyNewLimit = dailyNewLimit
        self.dailyReviewGoal = dailyReviewGoal
        self.desiredRetention = desiredRetention
        self.autoSpeakOnReveal = autoSpeakOnReveal
        self.slowSpeechMode = slowSpeechMode
        self.showGenderTintInReader = showGenderTintInReader
        self.showParallelTranslationInReader = showParallelTranslationInReader
        self.preferredAppearance = preferredAppearance
    }
}

public enum AppearancePreference: String, Codable, CaseIterable, Identifiable, Sendable {
    case system = "跟随系统"
    case light = "浅色"
    case dark = "深色"

    public var id: String { rawValue }
}

/// Ultra-lean v2 delta persistence: stores ONLY user progress, custom cards/edits, and settings (<5-50 KB)
/// while keeping the 5,700-word built-in Goethe lexicon in read-only app resources for sub-ms saves and minimal RAM.
public struct UserProgressSnapshot: Codable, Sendable {
    public var schemaVersion: Int
    public var progressByCardId: [String: FSRSProgress]
    public var customCards: [VocabCard]
    public var editedBuiltInCards: [String: VocabCard]
    public var customDecks: [Deck]
    public var customPassages: [ReadingPassage]
    public var completedReadingIds: [String]
    public var completedTeacherIds: [String]
    public var activities: [DailyActivityRecord]
    public var dailyBonusNewByDate: [String: Int]
    public var settings: AppSettings
    public var updatedAt: Date

    public init(
        schemaVersion: Int = 2,
        progressByCardId: [String: FSRSProgress] = [:],
        customCards: [VocabCard] = [],
        editedBuiltInCards: [String: VocabCard] = [:],
        customDecks: [Deck] = [],
        customPassages: [ReadingPassage] = [],
        completedReadingIds: [String] = [],
        completedTeacherIds: [String] = [],
        activities: [DailyActivityRecord] = [],
        dailyBonusNewByDate: [String: Int] = [:],
        settings: AppSettings = AppSettings(),
        updatedAt: Date = Date()
    ) {
        self.schemaVersion = schemaVersion
        self.progressByCardId = progressByCardId
        self.customCards = customCards
        self.editedBuiltInCards = editedBuiltInCards
        self.customDecks = customDecks
        self.customPassages = customPassages
        self.completedReadingIds = completedReadingIds
        self.completedTeacherIds = completedTeacherIds
        self.activities = activities
        self.dailyBonusNewByDate = dailyBonusNewByDate
        self.settings = settings
        self.updatedAt = updatedAt
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.schemaVersion = try c.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 2
        self.progressByCardId = try c.decodeIfPresent([String: FSRSProgress].self, forKey: .progressByCardId) ?? [:]
        self.customCards = try c.decodeIfPresent([VocabCard].self, forKey: .customCards) ?? []
        self.editedBuiltInCards = try c.decodeIfPresent([String: VocabCard].self, forKey: .editedBuiltInCards) ?? [:]
        self.customDecks = try c.decodeIfPresent([Deck].self, forKey: .customDecks) ?? []
        self.customPassages = try c.decodeIfPresent([ReadingPassage].self, forKey: .customPassages) ?? []
        self.completedReadingIds = try c.decodeIfPresent([String].self, forKey: .completedReadingIds) ?? []
        self.completedTeacherIds = try c.decodeIfPresent([String].self, forKey: .completedTeacherIds) ?? []
        self.activities = try c.decodeIfPresent([DailyActivityRecord].self, forKey: .activities) ?? []
        self.dailyBonusNewByDate = try c.decodeIfPresent([String: Int].self, forKey: .dailyBonusNewByDate) ?? [:]
        self.settings = try c.decodeIfPresent(AppSettings.self, forKey: .settings) ?? AppSettings()
        self.updatedAt = try c.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }
}

public struct PersistedLibrary: Codable, Sendable {
    public var schemaVersion: Int
    public var decks: [Deck]
    public var cards: [VocabCard]
    public var customPassages: [ReadingPassage]
    public var completedReadingIds: [String]
    public var activities: [DailyActivityRecord]
    public var settings: AppSettings
    public var updatedAt: Date

    public init(
        schemaVersion: Int = 1,
        decks: [Deck],
        cards: [VocabCard],
        customPassages: [ReadingPassage] = [],
        completedReadingIds: [String] = [],
        activities: [DailyActivityRecord] = [],
        settings: AppSettings = AppSettings(),
        updatedAt: Date = Date()
    ) {
        self.schemaVersion = schemaVersion
        self.decks = decks
        self.cards = cards
        self.customPassages = customPassages
        self.completedReadingIds = completedReadingIds
        self.activities = activities
        self.settings = settings
        self.updatedAt = updatedAt
    }
}
