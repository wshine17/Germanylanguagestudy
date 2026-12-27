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

            check(decks.count == 13, "13 decks (8 scenario + 5 Goethe A1-C2), got \(decks.count)")
            check(cards.count >= 100, "at least 100 core starter cards, got \(cards.count)")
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

        // 8. V2 Delta Storage Round-Trip, Rolling Daily Backup & Anki TSV
        runCase("Delta storage saves compact progress_v2.json, writes backup, and exports Anki TSV") {
            let tempDir = FileManager.default.temporaryDirectory
                .appendingPathComponent("LernraumTests-\(UUID().uuidString)", isDirectory: true)
            defer { try? FileManager.default.removeItem(at: tempDir) }

            let storage = StorageService(baseDirectory: tempDir)
            let snap = UserProgressSnapshot(
                progressByCardId: ["core_alltag_001": FSRSProgress(state: .review, stability: 12.5, difficulty: 4.8, reps: 3)],
                customCards: [Array(CurriculumVocab.defaultCards)[0]]
            )
            try storage.saveProgressSnapshot(snap)

            let fileAttrs = try FileManager.default.attributesOfItem(atPath: storage.progressFileURL.path)
            let byteSize = (fileAttrs[.size] as? Int) ?? 999_999
            check(byteSize < 10_000, "delta progress JSON must stay tiny (<10KB), got \(byteSize) bytes")

            let loaded = storage.loadProgressSnapshot()
            check(loaded != nil && loaded?.progressByCardId["core_alltag_001"]?.reps == 3, "reloaded FSRS progress")

            let backups = try FileManager.default.contentsOfDirectory(atPath: storage.backupsDirectoryURL.path)
            check(backups.count == 1, "created 1 daily backup snapshot")

            let tsv = storage.exportAnkiTSV(cards: Array(CurriculumVocab.defaultCards.prefix(5)))
            check(tsv.contains("#separator:tab") && tsv.contains("der Tag"), "valid Anki TSV output")
        }

        // 9. AppState Review, Undo, Mining, 5,700+ Lexicon & Midnight Daily Refresh
        runMainActorCase("AppState loads 5,700+ A1-C2 words, supports Cmd+Z undo, +10 boost, and automatic midnight refresh") {
            let tempDir = FileManager.default.temporaryDirectory
                .appendingPathComponent("LernraumState-\(UUID().uuidString)", isDirectory: true)
            defer { try? FileManager.default.removeItem(at: tempDir) }

            let state = AppState(storage: StorageService(baseDirectory: tempDir))
            check(state.cards.count >= 5600, "expected >= 5,600 total A1-C2 cards, got \(state.cards.count)")
            check(state.nounCards.count >= 2800, "expected >= 2,800 der/die/das nouns, got \(state.nounCards.count)")
            for lv in CEFRLevel.allCases {
                check(state.cefrProgress(for: lv).total > 0, "level \(lv.rawValue) has words")
            }

            // Test O(1) reader lookup against 5,700-word lexicon
            let hit = GermanAnalyzer.lookupWordIndexed("Schlussfolgerung", inPassageGlosses: [], cardIndex: state.cardLookupIndex, cards: state.cards)
            check(hit != nil && hit?.gender == .feminine, "O(1) lookup resolves C1 noun die Schlussfolgerung")

            let day1 = Date(timeIntervalSince1970: 1_766_900_000)
            let day2 = day1.addingTimeInterval(86_400)

            // Study all 20 daily new cards on Day 1
            let day1Queue = state.reviewQueue(now: day1)
            check(day1Queue.count == 20, "day 1 queue equals default dailyNewLimit (20), got \(day1Queue.count)")
            let first = day1Queue[0]
            state.rateCard(id: first.id, rating: .easy, now: day1)
            let undone = state.undoLastReview()
            check(undone == first.id && state.cards.first(where: { $0.id == first.id })?.fsrs.state == .new, "undo restores new card")

            for c in day1Queue {
                state.rateCard(id: c.id, rating: .easy, now: day1)
            }
            check(state.remainingNewAllowance(for: day1) == 0, "day 1 new allowance exhausted after 20 cards")

            // Unlock +10 extra new cards on Day 1
            state.unlockExtraNewCardsToday(count: 10, now: day1)
            check(state.remainingNewAllowance(for: day1) == 10, "+10 bonus unlocks 10 fresh cards on Day 1")

            // Advance to Day 2: automatically refreshes brand-new 20-card daily quota!
            check(state.remainingNewAllowance(for: day2) == 20, "Day 2 automatically refreshes fresh 20 new words")
            let day2Queue = state.reviewQueue(now: day2)
            check(day2Queue.count >= 20, "Day 2 review queue has fresh batch, got \(day2Queue.count)")
            check(!day2Queue.contains(where: { $0.id == first.id }), "Day 2 fresh words do not repeat Easy-graded Day 1 words")

            // Custom passage & reader mining
            state.addCustomPassage(title: "Test Artikel", rawGermanText: "Guten Morgen. Heute ist ein guter Tag!", level: .a1)
            check(state.customPassages.count == 1 && state.customPassages[0].sentences.count == 2, "custom passage split into 2 sentences")

            // Teacher Studio milestone persistence
            state.toggleTeacherItemCompleted(id: "stage_a0")
            state.markTeacherItemCompleted(id: "ml_01_gender")
            check(state.completedTeacherIds.contains("stage_a0") && state.completedTeacherIds.contains("ml_01_gender"), "teacher progress tracked")
            let reloadedState = AppState(storage: StorageService(baseDirectory: tempDir))
            check(reloadedState.completedTeacherIds.contains("ml_01_gender"), "teacher progress persists across restart")
        }

        // 10. A0 Beginner Teacher Studio Integrity
        runCase("A0 Teacher curriculum (roadmap, phonics, 6 tenses x 3 scenarios, 6 lessons, 12 quiz items) is complete") {
            check(CurriculumTeacher.roadmapStages.count == 5, "5 roadmap stages")
            check(CurriculumTeacher.phonicsRules.count == 12, "12 phonics rule cards")
            for rule in CurriculumTeacher.phonicsRules {
                check(!rule.examples.isEmpty, "phonics rule \(rule.id) has spoken examples")
            }
            check(CurriculumTeacher.tenseScenarios.count == 3, "3 tense scenarios")
            for sc in CurriculumTeacher.tenseScenarios {
                check(sc.forms.count == 6, "scenario \(sc.id) covers all 6 German tenses")
            }
            check(CurriculumTeacher.microLessons.count == 6, "6 teacher micro-lessons")
            for lesson in CurriculumTeacher.microLessons {
                check(lesson.quickCheckAnswerIndex >= 0 && lesson.quickCheckAnswerIndex < lesson.quickCheckOptions.count, "valid quick check answer for \(lesson.id)")
            }
            check(CurriculumTeacher.quizQuestions.count == 12, "12 beginner quiz questions")
            for q in CurriculumTeacher.quizQuestions {
                check(q.correctIndex >= 0 && q.correctIndex < q.options.count, "valid quiz answer for \(q.id)")
                check(!q.spokenSentenceDE.isEmpty && !q.teacherFeedback.isEmpty, "spoken sentence & feedback for \(q.id)")
            }
        }

        print("\nVerification summary: \(passed) passed, \(failed) failed.")
        if failed > 0 {
            exit(1)
        }
    }
}
