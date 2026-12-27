import SwiftUI

public struct VerbLabView: View {
    @Bindable public var state: AppState

    @State private var selectedCategory: VerbCategory? = nil
    @State private var searchText: String = ""
    @State private var selectedVerbId: String = CurriculumGrammar.verbs.first?.id ?? ""
    @State private var isPracticeMode: Bool = false

    // Practice state
    @State private var quizPronounIndex: Int = 1 // default "du"
    @State private var quizTenseIndex: Int = 0 // 0 = Präsens, 1 = Präteritum, 2 = Partizip II
    @State private var userInput: String = ""
    @State private var feedbackState: QuizFeedback? = nil
    @State private var quizCorrect: Int = 0
    @State private var quizTotal: Int = 0

    private enum QuizFeedback {
        case exact(String)
        case umlautWarning(String)
        case wrong(expected: String)
    }

    public init(state: AppState) {
        self.state = state
    }

    private var filteredVerbs: [VerbEntry] {
        CurriculumGrammar.verbs.filter { verb in
            if let selectedCategory, verb.category != selectedCategory { return false }
            if !searchText.isEmpty {
                let q = searchText.lowercased()
                return verb.infinitive.lowercased().contains(q)
                    || verb.chinese.lowercased().contains(q)
                    || verb.english.lowercased().contains(q)
            }
            return true
        }
    }

    private var currentVerb: VerbEntry {
        filteredVerbs.first(where: { $0.id == selectedVerbId })
            ?? filteredVerbs.first
            ?? CurriculumGrammar.verbs[0]
    }

    public var body: some View {
        HStack(spacing: 0) {
            verbListColumn
                .frame(width: 255)
            Divider()
            verbDetailColumn
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(DS.Colors.canvas)
    }

    private var verbListColumn: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                TextField("搜索动词（德语/中文）", text: $searchText)
                    .textFieldStyle(.roundedBorder)

                Picker("分类", selection: $selectedCategory) {
                    Text("全部分类 (24)").tag(VerbCategory?.none)
                    ForEach(VerbCategory.allCases, id: \.self) { cat in
                        Text(cat.rawValue).tag(Optional(cat))
                    }
                }
                .pickerStyle(.menu)
            }
            .padding(DS.Spacing.sm)
            .background(DS.Colors.subSurface)

            Divider()

            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(filteredVerbs) { verb in
                        let isSelected = verb.id == currentVerb.id
                        Button {
                            selectedVerbId = verb.id
                            feedbackState = nil
                            userInput = ""
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(verb.infinitive)
                                        .font(DS.FontStyle.bodyMedium)
                                        .foregroundStyle(DS.Colors.primaryText)
                                    Text("\(verb.chinese) · \(verb.category.rawValue)")
                                        .font(DS.FontStyle.caption)
                                        .foregroundStyle(DS.Colors.secondaryText)
                                }
                                Spacer()
                                LevelBadge(level: verb.level)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(isSelected ? DS.Colors.accentSoft : Color.clear)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(DS.Spacing.xs)
            }
        }
        .background(DS.Colors.subSurface)
    }

    private var verbDetailColumn: some View {
        VStack(spacing: 0) {
            HStack {
                Picker("模式", selection: $isPracticeMode) {
                    Text("全时态变位表").tag(false)
                    Text("拼写主动回忆").tag(true)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 240)

                Spacer()

                if isPracticeMode && quizTotal > 0 {
                    Text("练习得分 \(quizCorrect) / \(quizTotal)")
                        .font(DS.FontStyle.captionMedium)
                        .monospacedDigit()
                        .foregroundStyle(DS.Colors.secondaryText)
                }
            }
            .padding(.horizontal, DS.Spacing.lg)
            .padding(.vertical, DS.Spacing.sm)
            .background(DS.Colors.subSurface)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    if isPracticeMode {
                        practicePanel
                    } else {
                        referencePanel(verb: currentVerb)
                    }
                }
                .frame(maxWidth: 740, alignment: .leading)
                .padding(DS.Spacing.xl)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func referencePanel(verb: VerbEntry) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.xl) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center, spacing: 10) {
                        Text(verb.infinitive)
                            .font(DS.FontStyle.cardWord)
                            .foregroundStyle(DS.Colors.primaryText)
                        LevelBadge(level: verb.level)
                        Text(verb.category.rawValue)
                            .font(DS.FontStyle.micro)
                            .foregroundStyle(DS.Colors.verbOchre)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(DS.Colors.verbOchre.opacity(0.11)))
                        Spacer()
                        SpeakButton(text: verb.infinitive, speech: state.speech, slow: state.settings.slowSpeechMode, label: "朗读")
                    }

                    Text("\(verb.chinese) · \(verb.english)")
                        .font(DS.FontStyle.title)
                        .foregroundStyle(DS.Colors.secondaryText)

                    HStack(spacing: 12) {
                        Label("完成时：\(verb.perfektDisplay)", systemImage: "clock.arrow.circlepath")
                            .font(DS.FontStyle.callout.weight(.medium))
                            .foregroundStyle(verb.auxiliary == "sein" ? DS.Colors.neuter : DS.Colors.accent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(RoundedRectangle(cornerRadius: 8).fill(DS.Colors.subSurface))

                        if verb.imperativeDu != "—" {
                            Text("命令式：\(verb.imperativeDu) / \(verb.imperativeIhr) / \(verb.imperativeSie)")
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                    }
                }
            }

            HStack(alignment: .top, spacing: DS.Spacing.md) {
                conjugationTable(title: "Präsens · 现在时", forms: verb.praesens)
                conjugationTable(title: "Präteritum · 过去时", forms: verb.praeteritum)
            }

            ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(verb.exampleDE)
                            .font(.system(size: 16, design: .serif))
                            .foregroundStyle(DS.Colors.primaryText)
                        Spacer()
                        SpeakButton(text: verb.exampleDE, speech: state.speech, slow: state.settings.slowSpeechMode)
                    }
                    Text(verb.exampleZH)
                        .font(DS.FontStyle.callout)
                        .foregroundStyle(DS.Colors.secondaryText)
                    Divider()
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lightbulb")
                            .foregroundStyle(DS.Colors.verbOchre)
                        Text(verb.grammarTip)
                            .font(DS.FontStyle.callout)
                            .foregroundStyle(DS.Colors.secondaryText)
                    }
                }
            }
        }
    }

    private func conjugationTable(title: String, forms: VerbForms) -> some View {
        ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(DS.FontStyle.section)
                    .foregroundStyle(DS.Colors.primaryText)
                Divider()
                ForEach(forms.pairs, id: \.pronoun) { pair in
                    HStack {
                        Text(pair.pronoun)
                            .font(DS.FontStyle.callout)
                            .foregroundStyle(DS.Colors.secondaryText)
                            .frame(width: 92, alignment: .leading)
                        Text(pair.form)
                            .font(DS.FontStyle.bodyMedium)
                            .foregroundStyle(DS.Colors.primaryText)
                        Spacer()
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Active Typing Drill

    private var practicePanel: some View {
        let verb = currentVerb
        let tenseLabel = ["Präsens (现在时)", "Präteritum (过去时)", "Partizip II (第二分词)"][quizTenseIndex]
        let pronounLabel = quizTenseIndex == 2 ? "Perfekt 分词" : verb.praesens.pairs[quizPronounIndex].pronoun
        let expectedForm: String = {
            switch quizTenseIndex {
            case 0: return verb.praesens.pairs[quizPronounIndex].form
            case 1: return verb.praeteritum.pairs[quizPronounIndex].form
            default: return verb.partizipII
            }
        }()

        return ElevatedCard(padding: DS.Spacing.xl, cornerRadius: DS.Radius.xl) {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                HStack {
                    Text("主动输入变位训练")
                        .font(DS.FontStyle.section)
                    Spacer()
                    Picker("时态", selection: $quizTenseIndex) {
                        Text("现在时").tag(0)
                        Text("过去时").tag(1)
                        Text("Partizip II").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 240)
                    .onChange(of: quizTenseIndex) { _, _ in
                        feedbackState = nil
                        userInput = ""
                    }
                }

                VStack(alignment: .center, spacing: 10) {
                    Text("\(verb.infinitive)（\(verb.chinese)）")
                        .font(DS.FontStyle.hero)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text("\(tenseLabel) · 人称：\(pronounLabel)")
                        .font(DS.FontStyle.title)
                        .foregroundStyle(DS.Colors.accent)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

                HStack(spacing: 8) {
                    TextField("请输入正确变位形式...", text: $userInput)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 16))
                        .onSubmit {
                            checkAnswer(expected: expectedForm)
                        }

                    ForEach(["ä", "ö", "ü", "ß"], id: \.self) { ch in
                        Button(ch) {
                            userInput.append(ch)
                        }
                        .buttonStyle(.bordered)
                        .help("插入德语变音字母 \(ch)")
                    }
                }

                HStack(spacing: 12) {
                    Button("提交检查") {
                        checkAnswer(expected: expectedForm)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(userInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    Button("换一题") {
                        advancePracticeQuestion()
                    }
                    .buttonStyle(.bordered)
                }

                if let fb = feedbackState {
                    switch fb {
                    case .exact(let ans):
                        Label("完全正确！\(pronounLabel) \(ans)", systemImage: "checkmark.circle.fill")
                            .font(DS.FontStyle.bodyMedium)
                            .foregroundStyle(DS.Colors.good)
                    case .umlautWarning(let ans):
                        Label("拼写接近，请注意变音符号：\(ans)", systemImage: "exclamationmark.triangle.fill")
                            .font(DS.FontStyle.bodyMedium)
                            .foregroundStyle(DS.Colors.hard)
                    case .wrong(let expected):
                        Label("参考答案：\(expected)（\(verb.grammarTip)）", systemImage: "xmark.circle.fill")
                            .font(DS.FontStyle.bodyMedium)
                            .foregroundStyle(DS.Colors.again)
                    }
                }
            }
        }
    }

    private func checkAnswer(expected: String) {
        let eval = GermanAnalyzer.evaluateAnswer(userInput: userInput, expected: expected)
        quizTotal += 1
        if eval.exact {
            quizCorrect += 1
            feedbackState = .exact(expected)
            state.speech.speak(expected, slow: state.settings.slowSpeechMode)
        } else if eval.umlautOnlyDiff {
            feedbackState = .umlautWarning(expected)
        } else {
            feedbackState = .wrong(expected: expected)
        }
    }

    private func advancePracticeQuestion() {
        let nextVerb = CurriculumGrammar.verbs.randomElement() ?? currentVerb
        selectedVerbId = nextVerb.id
        quizPronounIndex = Int.random(in: 0..<6)
        userInput = ""
        feedbackState = nil
    }
}
