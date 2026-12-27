import Foundation

/// Ultra-compact loader for the bundled Goethe A1–C2 frequency lexicon (`goethe_lexicon.json`).
/// Keeps startup fast (<25ms) and avoids bloating the Swift binary or user progress JSON.
public enum LexiconLoader {
    private struct CompactLexiconItem: Decodable {
        let i: String
        let d: String
        let w: String
        let g: String?
        let pl: String?
        let p: String
        let ipa: String?
        let zh: String?
        let en: String
        let ex: String?
        let ee: String?
        let n: String?
        let l: String
        let r: Int?
    }

    public static func loadBundledLexiconCards(explicitURL: URL? = nil) -> [VocabCard] {
        guard let url = resolveLexiconURL(explicitURL: explicitURL),
              let data = try? Data(contentsOf: url),
              let items = try? JSONDecoder().decode([CompactLexiconItem].self, from: data) else {
            return []
        }

        let baseDate = Date(timeIntervalSince1970: 1_766_880_000)
        var cards: [VocabCard] = []
        cards.reserveCapacity(items.count)

        for item in items {
            let level = CEFRLevel(rawValue: item.l) ?? .b1
            let gender = GermanGender(rawValue: item.g ?? "") ?? .none
            let pos = PartOfSpeech(rawValue: item.p) ?? .phrase
            let zh = (item.zh?.isEmpty == false) ? item.zh! : item.en
            let rank = item.r ?? 9999
            let note: String = {
                if let conj = item.n, !conj.isEmpty {
                    return "动词变位：\(conj)"
                }
                if rank < 9999 {
                    return "歌德 \(level.rawValue) · 语料词频 #\(rank)"
                }
                return "歌德 \(level.rawValue) 进阶词库"
            }()

            cards.append(
                VocabCard(
                    id: item.i,
                    deckId: item.d,
                    german: item.w,
                    gender: gender,
                    plural: item.pl ?? "",
                    partOfSpeech: pos,
                    ipa: item.ipa ?? "",
                    chinese: zh,
                    english: item.en,
                    exampleDE: item.ex ?? "",
                    exampleZH: "",
                    exampleEN: item.ee ?? "",
                    grammarNote: note,
                    level: level,
                    tags: [level.rawValue, "歌德高频"],
                    fsrs: FSRSProgress(state: .new, dueDate: baseDate),
                    isCustom: false,
                    createdAt: baseDate,
                    frequencyRank: rank
                )
            )
        }
        return cards
    }

    public static func resolveLexiconURL(explicitURL: URL? = nil) -> URL? {
        if let explicitURL, FileManager.default.fileExists(atPath: explicitURL.path) {
            return explicitURL
        }
        if let bundled = Bundle.main.url(forResource: "goethe_lexicon", withExtension: "json") {
            return bundled
        }
        // Development / CLI test fallback relative to current working directory
        let cwdURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Packaging/goethe_lexicon.json")
        if FileManager.default.fileExists(atPath: cwdURL.path) {
            return cwdURL
        }
        // Fallback walking up from executable path (e.g., .build/debug/LernraumVerify)
        var cursor = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
        for _ in 0..<5 {
            let candidate = cursor.appendingPathComponent("Packaging/goethe_lexicon.json")
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
            cursor.deleteLastPathComponent()
        }
        return nil
    }
}
