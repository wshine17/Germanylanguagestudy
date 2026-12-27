import Foundation
import LernraumKit

private var passed = 0
private var failed = 0

private func check(_ condition: Bool, _ message: String, file: StaticString = #file, line: UInt = #line) {
    if !condition {
        fputs("  FAIL [\(file):\(line)]: \(message)\n", stderr)
        failed += 1
    }
}

private func runCase(_ name: String, _ block: () throws -> Void) {
    let beforeFail = failed
    do {
        try block()
    } catch {
        fputs("  ERROR in \(name): \(error)\n", stderr)
        failed += 1
    }
    if failed == beforeFail {
        print("  PASS: \(name)")
        passed += 1
    }
}

@MainActor
private func runMainActorCase(_ name: String, _ block: @MainActor () throws -> Void) {
    let beforeFail = failed
    do {
        try block()
    } catch {
        fputs("  ERROR in \(name): \(error)\n", stderr)
        failed += 1
    }
    if failed == beforeFail {
        print("  PASS: \(name)")
        passed += 1
    }
}

@main
struct LernraumVerifyRunner {
    @MainActor
    static func main() {
        print("Running LernraumKit automated verification suite...")

        // 1. FSRS-5 New Card Monotonicity
        runCase("FSRS new card ratings produce strictly increasing due dates") {
            let engine = FSRSEngine()
            let now = Date(timeIntervalSince1970: 1_766_880_000)
            let fresh = FSRSProgress(state: .new, dueDate: now)

            let again = engine.schedule(current: fresh, rating: .again, now: now)
            let hard = engine.schedule(current: fresh, rating: .hard, now: now)
            let good = engine.schedule(current: fresh, rating: .good, now: now)
            let easy = engine.schedule(current: fresh, rating: .easy, now: now)

            check(again.dueDate < hard.dueDate, "again < hard")
            check(hard.dueDate < good.dueDate, "hard < good")
            check(good.dueDate < easy.dueDate, "good < easy")
            check(easy.state == .review, "easy promotes directly to review")
            check(easy.scheduledDays >= 1.0, "easy scheduledDays >= 1")
            check(again.lapses == 1, "again increments lapses")
        }

        // 2. FSRS-5 Recall Growth & Lapse Penalty
        runCase("FSRS recall grows stability and lapse reduces stability") {
            let engine = FSRSEngine()
            let day0 = Date(timeIntervalSince1970: 1_766_880_000)
            let reviewed = FSRSProgress(
                state: .review,
                stability: 10.0,
                difficulty: 5.0,
                reps: 3,
                lapses: 0,
                elapsedDays: 0,
                scheduledDays: 10.0,
                dueDate: day0.addingTimeInterval(10 * 86_400),
                lastReview: day0
            )

            let day10 = day0.addingTimeInterval(10 * 86_400)
            let afterGood = engine.schedule(current: reviewed, rating: .good, now: day10, desiredRetention: 0.90)
            check(afterGood.stability > reviewed.stability, "recall stability increases")
            check(afterGood.scheduledDays > 10.0, "recall interval grows")
            check(afterGood.state == .review, "remains in review")

            let afterAgain = engine.schedule(current: reviewed, rating: .again, now: day10, desiredRetention: 0.90)
            check(afterAgain.stability < reviewed.stability, "lapse stability drops")
            check(afterAgain.state == .relearning, "lapse enters relearning")
            check(afterAgain.lapses == 1, "lapse increments lapse counter")
        }

        // 3. FSRS-5 Retrievability Curve & Interval Previews
        runCase("FSRS retrievability curve and interval preview labels") {
            let engine = FSRSEngine()
            let r0 = engine.retrievability(elapsedDays: 0, stability: 10)
            let r10 = engine.retrievability(elapsedDays: 10, stability: 10)
            let r30 = engine.retrievability(elapsedDays: 30, stability: 10)

            check(abs(r0 - 1.0) < 0.0001, "r(0) == 1.0")
            check(abs(r10 - 0.90) < 0.005, "r(S) ~= 0.90")
            check(r30 < r10 && r30 > 0, "r(30) strictly decays")

            let previews = engine.previewIntervals(for: FSRSProgress())
            check(previews.count == 4, "4 rating previews produced")
            for rating in FSRSRating.allCases {
                check(!(previews[rating] ?? "").isEmpty, "non-empty preview for \(rating)")
            }
        }

        // 4. German Tokenizer & Precision Lookup
        runCase("German tokenizer preserves umlauts, ß, and avoids false-positive noun matching") {
            let tokens = GermanAnalyzer.tokenize("Grüß Gott! Zwei Brötchen, bitte.")
            let words = tokens.filter(\.isWord).map(\.cleanWord)
            check(words == ["Grüß", "Gott", "Zwei", "Brötchen", "bitte"], "got \(words)")

            let falseHit = GermanAnalyzer.lookupWord("nach", inPassageGlosses: [], cards: CurriculumVocab.defaultCards)
            check(falseHit == nil, "lowercase preposition 'nach' must not falsely match noun 'Nachbarn'")

            let trueHit = GermanAnalyzer.lookupWord("Bäckerei", inPassageGlosses: [], cards: CurriculumVocab.defaultCards)
            check(trueHit?.lemma == "Bäckerei" && trueHit?.gender == .feminine, "exact noun lookup matches die Bäckerei")
        }

        // 5. German Gender Suffix Rules
        runCase("German morphological gender rules match suffixes accurately") {
            let wohnung = GermanAnalyzer.inferGenderRule(for: "Wohnung", knownGender: .feminine)
            check(wohnung.suffixOrPattern == "-ung" && wohnung.gender == .feminine, "Wohnung -> -ung die")

            let broetchen = GermanAnalyzer.inferGenderRule(for: "Brötchen", knownGender: .neuter)
            check(broetchen.suffixOrPattern == "-chen" && broetchen.gender == .neuter, "Brötchen -> -chen das")

            let gesundheit = GermanAnalyzer.inferGenderRule(for: "Gesundheit", knownGender: .feminine)
            check(gesundheit.suffixOrPattern == "-heit", "Gesundheit -> -heit")

            let montag = GermanAnalyzer.inferGenderRule(for: "Montag", knownGender: .masculine)
            check(montag.gender == .masculine && montag.suffixOrPattern == "时间/季节/天气", "Montag semantic rule")
        }

        // 6. German Answer Grading (Umlaut Sensitivity)
        runCase("Answer evaluation distinguishes exact match vs umlaut fallback") {
            let exact = GermanAnalyzer.evaluateAnswer(userInput: "  fährst ", expected: "fährst")
            check(exact.exact && !exact.umlautOnlyDiff, "exact match")

            let umlaut = GermanAnalyzer.evaluateAnswer(userInput: "faehrst", expected: "fährst")
            check(!umlaut.exact && umlaut.umlautOnlyDiff, "umlaut-only diff")

            let wrong = GermanAnalyzer.evaluateAnswer(userInput: "fahrst", expected: "fährst")
            check(!wrong.exact && !wrong.umlautOnlyDiff, "wrong form")
        }

        // 7. Curriculum Integrity & Completeness
        runCase("Curriculum decks, cards, readings, verbs, grammar, and 64 case cells are valid") {
            let decks = CurriculumVocab.defaultDecks
            let cards = CurriculumVocab.defaultCards
            let deckIds = Set(decks.map(\.id))

            check(decks.count == 8, "8 decks, got \(decks.count)")
            check(cards.count >= 100, "at least 100 core cards, got \(cards.count)")
            check(Set(cards.map(\.id)).count == cards.count, "all card IDs unique")

            for card in cards {
                check(deckIds.contains(card.deckId), "valid deckId for \(card.id)")
                check(!card.german.isEmpty && !card.chinese.isEmpty, "non-empty texts for \(card.id)")
                if card.partOfSpeech == .noun {
                    check(card.gender != .none, "noun \(card.german) must have gender")
                }
            }

            check(CurriculumReadings.defaultPassages.count == 6, "6 graded readings")
            for p in CurriculumReadings.defaultPassages {
                check(!p.sentences.isEmpty, "non-empty sentences in \(p.id)")
            }

            check(CurriculumGrammar.verbs.count == 24, "24 verbs")
            check(CurriculumGrammar.topics.count == 10, "10 grammar chapters")

            for det in CurriculumGrammar.determinerTypes {
                for c in CurriculumGrammar.caseNames {
                    for g in CurriculumGrammar.genderColumns {
                        let cell = CurriculumGrammar.matrixCell(determiner: det, caseName: c, genderKey: g.key)
                        check(!cell.form.isEmpty && !cell.exampleDE.isEmpty, "non-empty matrix cell \(det)/\(c)/\(g.key)")
                    }
                }
            }
        }

        // 8. Storage Round-Trip, Rolling Daily Backup & Anki TSV
        runCase("Storage saves atomically, writes daily backup, and exports Anki TSV") {
            let tempDir = FileManager.default.temporaryDirectory
                .appendingPathComponent("LernraumTests-\(UUID().uuidString)", isDirectory: true)
            defer { try? FileManager.default.removeItem(at: tempDir) }

            let storage = StorageService(baseDirectory: tempDir)
            let lib = PersistedLibrary(
                decks: CurriculumVocab.defaultDecks,
                cards: Array(CurriculumVocab.defaultCards.prefix(5))
            )
            try storage.saveLibrary(lib)

            let loaded = storage.loadLibrary()
            check(loaded != nil && loaded?.cards.count == 5, "reloaded 5 cards")

            let backups = try FileManager.default.contentsOfDirectory(atPath: storage.backupsDirectoryURL.path)
            check(backups.count == 1, "created 1 daily backup snapshot")

            let tsv = storage.exportAnkiTSV(cards: lib.cards)
            check(tsv.contains("#separator:tab") && tsv.contains("der Tag"), "valid Anki TSV output")
        }

        // 9. AppState Review, Undo, Mining & Custom Passage Import
        runMainActorCase("AppState review, Cmd+Z undo, reader mining, and custom passage import") {
            let tempDir = FileManager.default.temporaryDirectory
                .appendingPathComponent("LernraumState-\(UUID().uuidString)", isDirectory: true)
            defer { try? FileManager.default.removeItem(at: tempDir) }

            let state = AppState(storage: StorageService(baseDirectory: tempDir))
            let initialCount = state.cards.count
            guard let first = state.reviewQueue().first else {
                check(false, "initial review queue should not be empty")
                return
            }

            state.rateCard(id: first.id, rating: .easy)
            check(state.cards.first(where: { $0.id == first.id })?.fsrs.state == .review, "rated card moved to review")
            check(state.todayActivity.reviewsCompleted == 1, "today activity incremented")

            let undone = state.undoLastReview()
            check(undone == first.id, "undo returned rated card id")
            check(state.cards.first(where: { $0.id == first.id })?.fsrs.state == .new, "card state restored to new")
            check(state.todayActivity.reviewsCompleted == 0, "activity restored to 0")

            let gloss = ReadingTokenGloss(
                surface: "Stoßlüften",
                lemma: "Stoßlüften",
                gender: .neuter,
                plural: "—",
                partOfSpeech: .noun,
                ipa: "/ˈʃtoːsˌlʏftn̩/",
                chinese: "强通风",
                english: "shock ventilation",
                grammarNote: "测试采词"
            )
            state.mineGlossToVocabulary(gloss, exampleDE: "Das Stoßlüften hilft.", exampleZH: "强通风很有帮助。")
            check(state.cards.count == initialCount + 1, "mined gloss added new card")

            state.addCustomPassage(title: "Test Artikel", rawGermanText: "Guten Morgen. Heute ist ein guter Tag!", level: .a1)
            check(state.customPassages.count == 1 && state.customPassages[0].sentences.count == 2, "custom passage split into 2 sentences")
        }

        print("\nVerification summary: \(passed) passed, \(failed) failed.")
        if failed > 0 {
            exit(1)
        }
    }
}
