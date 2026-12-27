import Foundation

/// Token emitted when splitting German text for interactive reading.
public struct GermanTextToken: Identifiable, Hashable, Sendable {
    public let id: String
    public let rawText: String
    public let cleanWord: String
    public let isWord: Bool

    public init(id: String, rawText: String, cleanWord: String, isWord: Bool) {
        self.id = id
        self.rawText = rawText
        self.cleanWord = cleanWord
        self.isWord = isWord
    }
}

/// Explanation for a German grammatical gender rule.
public struct GenderRuleMatch: Equatable, Sendable {
    public let gender: GermanGender
    public let suffixOrPattern: String
    public let confidenceLabel: String
    public let explanationZH: String
    public let explanationDE: String

    public init(
        gender: GermanGender,
        suffixOrPattern: String,
        confidenceLabel: String,
        explanationZH: String,
        explanationDE: String
    ) {
        self.gender = gender
        self.suffixOrPattern = suffixOrPattern
        self.confidenceLabel = confidenceLabel
        self.explanationZH = explanationZH
        self.explanationDE = explanationDE
    }
}

/// Pure-Swift offline German tokenizer, morphological matcher, and gender rule engine.
public enum GermanAnalyzer {
    private static let germanLetters = CharacterSet.letters.union(CharacterSet(charactersIn: "äöüÄÖÜß-"))

    /// Splits a German sentence into clickable word tokens and non-word separators/punctuation.
    public static func tokenize(_ text: String, prefix: String = "t") -> [GermanTextToken] {
        var tokens: [GermanTextToken] = []
        var buffer = ""
        var currentIsWord: Bool?
        var index = 0

        func flush() {
            guard !buffer.isEmpty, let isWord = currentIsWord else { return }
            let clean = buffer.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
            tokens.append(
                GermanTextToken(
                    id: "\(prefix)_\(index)",
                    rawText: buffer,
                    cleanWord: clean,
                    isWord: isWord && !clean.isEmpty
                )
            )
            index += 1
            buffer = ""
        }

        for scalar in text.unicodeScalars {
            let isLetter = germanLetters.contains(scalar)
            if let current = currentIsWord, current != isLetter {
                flush()
            }
            currentIsWord = isLetter
            buffer.unicodeScalars.append(scalar)
        }
        flush()
        return tokens
    }

    /// Normalizes German text for typo-tolerant comparison (trims whitespace, lowercases).
    public static func normalizeForComparison(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "  ", with: " ")
            .lowercased()
    }

    /// Checks typed answer equality (exact or umlaut-lenient flag).
    public static func evaluateAnswer(userInput: String, expected: String) -> (exact: Bool, umlautOnlyDiff: Bool) {
        let a = normalizeForComparison(userInput)
        let b = normalizeForComparison(expected)
        if a == b {
            return (true, false)
        }
        let stripUmlauts: (String) -> String = { s in
            s.replacingOccurrences(of: "ä", with: "ae")
                .replacingOccurrences(of: "ö", with: "oe")
                .replacingOccurrences(of: "ü", with: "ue")
                .replacingOccurrences(of: "ß", with: "ss")
        }
        if stripUmlauts(a) == stripUmlauts(b) {
            return (false, true)
        }
        return (false, false)
    }

    /// O(1) indexed word lookup for 5,700+ word lexicons inside interactive Reader rendering.
    public static func lookupWordIndexed(
        _ surface: String,
        inPassageGlosses glosses: [ReadingTokenGloss],
        cardIndex: [String: Int],
        cards: [VocabCard]
    ) -> ReadingTokenGloss? {
        let trimmed = surface.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = trimmed.lowercased()
        guard !lower.isEmpty else { return nil }
        let isCapitalized = trimmed.first?.isUppercase == true

        if let exact = glosses.first(where: { $0.surface.lowercased() == lower || $0.lemma.lowercased() == lower }) {
            return exact
        }

        if let idx = cardIndex[lower], idx < cards.count {
            let card = cards[idx]
            if card.partOfSpeech != .noun || isCapitalized {
                return glossFromCard(card, surface: surface)
            }
        }

        for candidate in stemCandidates(for: lower) {
            if let gloss = glosses.first(where: {
                ($0.partOfSpeech != .noun || isCapitalized) &&
                ($0.lemma.lowercased() == candidate || $0.surface.lowercased() == candidate)
            }) {
                return gloss
            }
            if let idx = cardIndex[candidate], idx < cards.count {
                let card = cards[idx]
                if card.partOfSpeech != .noun || isCapitalized {
                    return glossFromCard(card, surface: surface)
                }
            }
        }

        return nil
    }

    /// Finds the best matching gloss or vocabulary card for a clicked surface word.
    public static func lookupWord(
        _ surface: String,
        inPassageGlosses glosses: [ReadingTokenGloss],
        cards: [VocabCard]
    ) -> ReadingTokenGloss? {
        let lower = surface.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !lower.isEmpty else { return nil }

        // 1. Exact surface match in passage glosses
        if let exact = glosses.first(where: { $0.surface.lowercased() == lower || $0.lemma.lowercased() == lower }) {
            return exact
        }

        // 2. Exact match in vocabulary cards (exact word match on plural tokens, never substring!)
        let isCapitalized = surface.trimmingCharacters(in: .whitespacesAndNewlines).first?.isUppercase == true
        if let card = cards.first(where: {
            if $0.partOfSpeech == .noun && !isCapitalized {
                return false
            }
            if $0.german.lowercased() == lower || $0.displayHeadword.lowercased() == lower {
                return true
            }
            let pluralWords = $0.plural.lowercased()
                .components(separatedBy: CharacterSet.letters.inverted)
                .filter { $0.count >= 3 && $0 != "die" && $0 != "der" && $0 != "das" }
            return pluralWords.contains(lower)
        }) {
            return glossFromCard(card, surface: surface)
        }

        // 3. Lightweight morphological suffix stemming for inflected German forms
        let candidates = stemCandidates(for: lower)
        for candidate in candidates {
            if let gloss = glosses.first(where: {
                ($0.partOfSpeech != .noun || isCapitalized) &&
                ($0.lemma.lowercased() == candidate || $0.surface.lowercased() == candidate)
            }) {
                return gloss
            }
            if let card = cards.first(where: {
                ($0.partOfSpeech != .noun || isCapitalized) &&
                $0.german.lowercased() == candidate
            }) {
                return glossFromCard(card, surface: surface)
            }
        }

        return nil
    }

    public static func glossFromCard(_ card: VocabCard, surface: String? = nil) -> ReadingTokenGloss {
        ReadingTokenGloss(
            surface: surface ?? card.german,
            lemma: card.german,
            gender: card.gender,
            plural: card.plural,
            partOfSpeech: card.partOfSpeech,
            ipa: card.ipa,
            chinese: card.chinese,
            english: card.english,
            grammarNote: card.grammarNote
        )
    }

    public static func stemCandidates(for lowerWord: String) -> [String] {
        var candidates: [String] = []
        let suffixes = ["ungen", "heiten", "keiten", "ern", "en", "er", "es", "em", "st", "te", "ten", "e", "n", "s", "t"]
        for suffix in suffixes where lowerWord.count > suffix.count + 2 && lowerWord.hasSuffix(suffix) {
            let base = String(lowerWord.dropLast(suffix.count))
            candidates.append(base)
            candidates.append(base + "en")
            candidates.append(base + "e")
        }
        return candidates
    }

    /// Infers a helpful German gender rule explanation for a noun based on suffix & morphology.
    public static func inferGenderRule(for noun: String, knownGender: GermanGender) -> GenderRuleMatch {
        let lower = noun.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // 100% Feminine suffixes (die)
        let strictFeminine: [(String, String)] = [
            ("schaft", "-schaft 结尾的名词 100% 为阴性（die），如 die Freundschaft、die Wirtschaft。"),
            ("heit", "-heit 结尾的抽象名词 100% 为阴性（die），如 die Gesundheit、die Freiheit。"),
            ("keit", "-keit 结尾的抽象名词 100% 为阴性（die），如 die Möglichkeit、die Pünktlichkeit。"),
            ("ung", "-ung 结尾的动词派生名词 100% 为阴性（die），如 die Wohnung、die Rechnung。"),
            ("tät", "-tät 结尾的外来名词 100% 为阴性（die），如 die Universität、die Qualität。"),
            ("ion", "-ion 结尾的名词 100% 为阴性（die），如 die Station、die Information。"),
            ("ik", "-ik 结尾的学科/抽象名词几乎全为阴性（die），如 die Musik、die Technik。"),
            ("ei", "-ei 结尾表示场所或行为的名词为阴性（die），如 die Bäckerei。"),
            ("in", "-in 结尾表示女性职业/身份的名词 100% 为阴性（die），如 die Ärztin、die Kollegin。")
        ]
        if knownGender == .feminine {
            for (suffix, note) in strictFeminine where lower.hasSuffix(suffix) && lower.count > suffix.count + 1 {
                return GenderRuleMatch(
                    gender: .feminine,
                    suffixOrPattern: "-\(suffix)",
                    confidenceLabel: "铁律 100%",
                    explanationZH: note,
                    explanationDE: "Nomen auf -\(suffix) sind immer feminin (die)."
                )
            }
            if lower.hasSuffix("e") && lower.count >= 4 {
                return GenderRuleMatch(
                    gender: .feminine,
                    suffixOrPattern: "-e",
                    confidenceLabel: "高频规律 ~90%",
                    explanationZH: "绝大多数以 -e 结尾的双音节德语名词为阴性（die），如 die Straße、die Lampe、die Sprache。",
                    explanationDE: "Die meisten Nomen auf -e sind feminin (die)."
                )
            }
        }

        // 100% Neuter suffixes (das)
        let strictNeuter: [(String, String)] = [
            ("chen", "-chen 指小后缀名词 100% 为中性（das），如 das Brötchen、das Mädchen。"),
            ("lein", "-lein 指小后缀名词 100% 为中性（das），如 das Fräulein。"),
            ("ment", "-ment 结尾的外来词几乎全为中性（das），如 das Dokument、das Medikament。"),
            ("tum", "-tum 结尾的名词绝大多数为中性（das），如 das Eigentum、das Studium 类似结构。"),
            ("um", "-um 结尾的学术/外来词多为中性（das），如 das Studium、das Zentrum、das Museum。"),
            ("ma", "-ma 结尾的外来词多为中性（das），如 das Thema、das Klima。")
        ]
        if knownGender == .neuter {
            for (suffix, note) in strictNeuter where lower.hasSuffix(suffix) && lower.count > suffix.count + 1 {
                return GenderRuleMatch(
                    gender: .neuter,
                    suffixOrPattern: "-\(suffix)",
                    confidenceLabel: "强规律 ~98%",
                    explanationZH: note,
                    explanationDE: "Nomen auf -\(suffix) sind fast immer neutral (das)."
                )
            }
            if lower.hasPrefix("ge") && lower.count >= 5 {
                return GenderRuleMatch(
                    gender: .neuter,
                    suffixOrPattern: "Ge-...",
                    confidenceLabel: "高频规律 ~85%",
                    explanationZH: "以 Ge- 开头的集合或动作结果名词大多为中性（das），如 das Gespräch、das Gebäude、das Gepäck。",
                    explanationDE: "Viele Nomen mit der Vorsilbe Ge- sind neutral (das)."
                )
            }
        }

        // Masculine suffixes (der)
        let strongMasculine: [(String, String)] = [
            ("ismus", "-ismus 结尾表示主义/体系的名词 100% 为阳性（der）。"),
            ("ling", "-ling 结尾的名词 100% 为阳性（der），如 der Frühling、der Lehrling。"),
            ("ist", "-ist 结尾表示人物职业/身份的名词为阳性（der），如 der Tourist。"),
            ("or", "-or 结尾表示人物或装置的名词多为阳性（der），如 der Motor、der Professor。"),
            ("ig", "-ig 结尾的名词多为阳性（der），如 der Honig、der König。"),
            ("er", "以 -er 结尾表示施动者/工具的名词高频为阳性（der），如 der Lehrer、der Computer、der Drucker。")
        ]
        if knownGender == .masculine {
            for (suffix, note) in strongMasculine where lower.hasSuffix(suffix) && lower.count > suffix.count + 1 {
                return GenderRuleMatch(
                    gender: .masculine,
                    suffixOrPattern: "-\(suffix)",
                    confidenceLabel: suffix == "er" ? "高频规律 ~80%" : "强规律 ~95%",
                    explanationZH: note,
                    explanationDE: "Nomen auf -\(suffix) sind meistens maskulin (der)."
                )
            }
            let timeDays = ["montag", "dienstag", "mittwoch", "donnerstag", "freitag", "samstag", "sonntag", "morgen", "mittag", "abend", "frühling", "sommer", "herbst", "winter", "regen", "schnee", "wind"]
            if timeDays.contains(lower) {
                return GenderRuleMatch(
                    gender: .masculine,
                    suffixOrPattern: "时间/季节/天气",
                    confidenceLabel: "语义铁律",
                    explanationZH: "星期、月份、四季、大部分时段与天气现象名词均为阳性（der）。",
                    explanationDE: "Wochentage, Monate, Jahreszeiten und Wetter sind maskulin (der)."
                )
            }
        }

        // Fallback: core lexical gender memorization tip
        switch knownGender {
        case .masculine:
            return GenderRuleMatch(
                gender: .masculine,
                suffixOrPattern: "高频核心词",
                confidenceLabel: "词性绑定记忆",
                explanationZH: "该词属于德语高频基础阳性名词，建议连同定冠词「der \(noun)」作为整体语音块记忆。",
                explanationDE: "Merke das Wort immer direkt mit Artikel: der \(noun)."
            )
        case .feminine:
            return GenderRuleMatch(
                gender: .feminine,
                suffixOrPattern: "高频核心词",
                confidenceLabel: "词性绑定记忆",
                explanationZH: "该词属于德语高频基础阴性名词，建议连同定冠词「die \(noun)」整体朗读形成语感。",
                explanationDE: "Merke das Wort immer direkt mit Artikel: die \(noun)."
            )
        case .neuter:
            return GenderRuleMatch(
                gender: .neuter,
                suffixOrPattern: "高频核心词",
                confidenceLabel: "词性绑定记忆",
                explanationZH: "该词属于德语高频基础中性名词，建议连同定冠词「das \(noun)」搭配例句记忆。",
                explanationDE: "Merke das Wort immer direkt mit Artikel: das \(noun)."
            )
        case .plural, .none:
            return GenderRuleMatch(
                gender: knownGender,
                suffixOrPattern: "—",
                confidenceLabel: "参考",
                explanationZH: "复数定冠词在第一格与第四格统一为 die。",
                explanationDE: "Im Plural lautet der bestimmte Artikel im Nominativ immer die."
            )
        }
    }
}
