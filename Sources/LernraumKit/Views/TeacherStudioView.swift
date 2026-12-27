import SwiftUI

public struct TeacherStudioView: View {
    @Bindable public var state: AppState

    public enum TeacherTab: Int, CaseIterable, Identifiable {
        case roadmap = 0
        case phonics = 1
        case tenses = 2
        case rules = 3
        case quiz = 4

        public var id: Int { rawValue }
        public var label: String {
            switch self {
            case .roadmap: return "学习路线图"
            case .phonics: return "发音拼读"
            case .tenses: return "六大时态"
            case .rules: return "核心规则微课"
            case .quiz: return "新手小测验"
            }
        }
    }

    @State private var selectedTab: TeacherTab = .roadmap
    @State private var selectedScenarioId: String = CurriculumTeacher.tenseScenarios.first?.id ?? ""
    @State private var selectedLessonId: String = CurriculumTeacher.microLessons.first?.id ?? ""
    @State private var lessonPickedOption: [String: Int] = [:]

    // Quiz state
    @State private var quizIndex: Int = 0
    @State private var quizSelectedOption: Int? = nil
    @State private var quizScore: Int = 0
    @State private var quizFinished: Bool = false

    public init(state: AppState) {
        self.state = state
    }

    public var body: some View {
        VStack(spacing: 0) {
            topTabBar
            Divider()

            switch selectedTab {
            case .roadmap:
                roadmapTabView
            case .phonics:
                phonicsTabView
            case .tenses:
                tensesTabView
            case .rules:
                microLessonsTabView
            case .quiz:
                quizTabView
            }
        }
        .background(DS.Colors.canvas)
        .onAppear {
            if let sub = ProcessInfo.processInfo.environment["LERNRAUM_TEACHER_TAB"] {
                switch sub {
                case "roadmap": selectedTab = .roadmap
                case "phonics": selectedTab = .phonics
                case "tenses": selectedTab = .tenses
                case "rules": selectedTab = .rules
                case "quiz": selectedTab = .quiz
                default: break
                }
            }
        }
    }

    // MARK: - Top Tab Bar

    private var topTabBar: some View {
        HStack(spacing: DS.Spacing.md) {
            Picker("新手课堂", selection: $selectedTab) {
                ForEach(TeacherTab.allCases) { tab in
                    Text(tab.label).tag(tab)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(maxWidth: 520)

            Spacer()

            let done = state.completedTeacherIds.count
            let total = state.totalTeacherMilestones
            HStack(spacing: 6) {
                Image(systemName: done >= total ? "checkmark.seal.fill" : "graduationcap")
                    .foregroundStyle(done >= total ? DS.Colors.good : DS.Colors.accent)
                Text("入门进度 \(done) / \(total)")
                    .font(DS.FontStyle.captionMedium)
                    .monospacedDigit()
                    .foregroundStyle(DS.Colors.secondaryText)
            }
        }
        .padding(.horizontal, DS.Spacing.lg)
        .padding(.vertical, DS.Spacing.sm)
        .background(DS.Colors.subSurface)
    }

    // MARK: - Tab 1: A0 -> B2 Learning Roadmap

    private var roadmapTabView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                // Teacher Welcome Banner
                ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.xl) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: "graduationcap.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(DS.Colors.accent)
                                .frame(width: 34, height: 34)
                                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(DS.Colors.accentSoft))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Willkommen! 德语零基础导师课堂")
                                    .font(DS.FontStyle.title)
                                    .foregroundStyle(DS.Colors.primaryText)
                                Text("专为零基础学习者设计 · 把德语拆成清晰的底层逻辑与每日步骤")
                                    .font(DS.FontStyle.caption)
                                    .foregroundStyle(DS.Colors.secondaryText)
                            }
                            Spacer()
                            SpeakButton(text: "Willkommen im Lernraum! Deutsch ist eine logische Sprache.", speech: state.speech, slow: state.settings.slowSpeechMode, label: "听老师问好")
                        }

                        Text("如果你英语不错或习惯系统化思考，学德语其实非常有成就感：它几乎 **100% 见词能读**、总共只有 **6 个时态**（日常 95% 只用前 3 个）、语序像写代码一样遵循严格的 **V2 与句框法则**。按下面 5 步走，每天只需 20–30 分钟就能稳步进阶。")
                            .font(DS.FontStyle.body)
                            .foregroundStyle(DS.Colors.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(spacing: 10) {
                            Button("先学 5 分钟发音规则") { selectedTab = .phonics }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                            Button("看懂德语六大时态") { selectedTab = .tenses }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                            Button("听 6 节核心语法微课") { selectedTab = .rules }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                        }
                        .padding(.top, 2)
                    }
                }

                // 5 Stages
                LazyVStack(spacing: DS.Spacing.md) {
                    ForEach(CurriculumTeacher.roadmapStages) { stage in
                        roadmapStageCard(stage)
                    }
                }
            }
            .frame(maxWidth: 880, alignment: .leading)
            .padding(DS.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
    }

    private func roadmapStageCard(_ stage: LearningStageStep) -> some View {
        let isDone = state.completedTeacherIds.contains(stage.id)
        return ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.lg) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 10) {
                    Button {
                        state.toggleTeacherItemCompleted(id: stage.id)
                    } label: {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 18))
                            .foregroundStyle(isDone ? DS.Colors.good : DS.Colors.tertiaryText)
                    }
                    .buttonStyle(.plain)
                    .help("勾选标记本阶段已完成")

                    Text(stage.stageBadge)
                        .font(DS.FontStyle.captionMedium)
                        .foregroundStyle(DS.Colors.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(DS.Colors.accentSoft))

                    Text(stage.title)
                        .font(DS.FontStyle.section)
                        .foregroundStyle(DS.Colors.primaryText)

                    Spacer()

                    Text("\(stage.durationHint) · \(stage.vocabTarget)")
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.tertiaryText)
                }

                Text(stage.teacherSummary)
                    .font(DS.FontStyle.body)
                    .foregroundStyle(DS.Colors.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "clock")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(DS.Colors.neuter)
                        .padding(.top, 2)
                    Text("每日建议节奏：\(stage.dailyRoutine)")
                        .font(DS.FontStyle.callout)
                        .foregroundStyle(DS.Colors.primaryText)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(DS.Colors.subSurface))

                VStack(alignment: .leading, spacing: 5) {
                    ForEach(stage.checklist, id: \.self) { point in
                        HStack(alignment: .top, spacing: 7) {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(DS.Colors.tertiaryText)
                                .padding(.top, 3)
                            Text(point)
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                    }
                }

                HStack {
                    Spacer()
                    Button {
                        if stage.id == "stage_a0" {
                            selectedTab = .phonics
                        } else {
                            state.selectedDestination = stage.recommendedDestination
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Text(stage.recommendedActionLabel)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .font(DS.FontStyle.captionMedium)
                        .foregroundStyle(DS.Colors.accent)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Tab 2: Phonics & Pronunciation (Aussprache)

    private var phonicsTabView: some View {
        let categories = ["4 个特色字母", "高频字母组合", "核心拼读规律"]
        return ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("德语发音拼读课 · Aussprache")
                        .font(DS.FontStyle.hero)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text("德语高度“见词能读”——点开下面每个音标例词听标准与慢速发音，3 天就能独立拼读绝大多数德语词。")
                        .font(DS.FontStyle.body)
                        .foregroundStyle(DS.Colors.secondaryText)
                }

                ForEach(categories, id: \.self) { cat in
                    let items = CurriculumTeacher.phonicsRules.filter { $0.category == cat }
                    VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                        Text(cat)
                            .font(DS.FontStyle.section)
                            .foregroundStyle(DS.Colors.primaryText)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 360), spacing: DS.Spacing.md)], spacing: DS.Spacing.md) {
                            ForEach(items) { rule in
                                phonicsCard(rule)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: 940, alignment: .leading)
            .padding(DS.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
    }

    private func phonicsCard(_ rule: PhonicsRule) -> some View {
        ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(rule.symbol)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(DS.Colors.accentSoft))
                    Text(rule.headlineZH)
                        .font(DS.FontStyle.bodyMedium)
                        .foregroundStyle(DS.Colors.primaryText)
                    Spacer()
                }

                Text(rule.mouthGuideZH)
                    .font(DS.FontStyle.callout)
                    .foregroundStyle(DS.Colors.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Text("对比提示：\(rule.contrastHint)")
                    .font(DS.FontStyle.caption)
                    .foregroundStyle(DS.Colors.verbOchre)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 7).fill(DS.Colors.verbOchre.opacity(0.08)))

                Divider()

                VStack(spacing: 6) {
                    ForEach(rule.examples) { ex in
                        HStack(spacing: 8) {
                            Text(ex.german)
                                .font(DS.FontStyle.bodyMedium)
                                .foregroundStyle(DS.Colors.primaryText)
                            Text(ex.ipa)
                                .font(DS.FontStyle.mono)
                                .foregroundStyle(DS.Colors.tertiaryText)
                            Text(ex.meaningZH)
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.secondaryText)
                                .lineLimit(1)
                            Spacer()
                            SpeakButton(text: ex.german, speech: state.speech, slow: state.settings.slowSpeechMode)
                            SpeakButton(text: ex.german, speech: state.speech, slow: true)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Tab 3: All 6 German Tenses Interactive Comparator

    private var tensesTabView: some View {
        let scenario = CurriculumTeacher.tenseScenarios.first(where: { $0.id == selectedScenarioId })
            ?? CurriculumTeacher.tenseScenarios[0]

        return ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("德语六大时态全景对比 · Die 6 Zeitformen")
                        .font(DS.FontStyle.hero)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text("德语总共只有 6 个时态（比英语少一半），且日常交流 95% 只用前 3 个。切换下方情景，用同一句话一次看透全部 6 种时态变化。")
                        .font(DS.FontStyle.body)
                        .foregroundStyle(DS.Colors.secondaryText)
                }

                HStack(spacing: DS.Spacing.md) {
                    Picker("对比情景", selection: $selectedScenarioId) {
                        ForEach(CurriculumTeacher.tenseScenarios) { sc in
                            Text(sc.title).tag(sc.id)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 430)

                    Text(scenario.verbInfo)
                        .font(DS.FontStyle.captionMedium)
                        .foregroundStyle(DS.Colors.secondaryText)
                    Spacer()
                }

                LazyVStack(spacing: DS.Spacing.md) {
                    ForEach(scenario.forms) { tense in
                        tenseCard(tense)
                    }
                }
            }
            .frame(maxWidth: 880, alignment: .leading)
            .padding(DS.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
    }

    private func tenseCard(_ tense: TenseTransformation) -> some View {
        ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.lg) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(tense.nameDE)
                        .font(DS.FontStyle.title)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text(tense.nameZH)
                        .font(DS.FontStyle.bodyMedium)
                        .foregroundStyle(DS.Colors.secondaryText)
                    LevelBadge(level: tense.level)
                    Text(tense.priorityLabel)
                        .font(DS.FontStyle.micro)
                        .foregroundStyle(tense.frequencyStars >= 4 ? DS.Colors.neuter : DS.Colors.secondaryText)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2.5)
                        .background(Capsule().fill((tense.frequencyStars >= 4 ? DS.Colors.neuter : DS.Colors.tertiaryText).opacity(0.11)))
                    Spacer()
                    Text(String(repeating: "★", count: tense.frequencyStars) + String(repeating: "☆", count: max(0, 5 - tense.frequencyStars)))
                        .font(.system(size: 11))
                        .foregroundStyle(DS.Colors.verbOchre)
                }

                Text("结构公式：\(tense.formula)")
                    .font(DS.FontStyle.mono)
                    .foregroundStyle(DS.Colors.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(RoundedRectangle(cornerRadius: 7).fill(DS.Colors.accentSoft))

                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(tense.sentenceDE)
                            .font(.system(size: 18, design: .serif))
                            .foregroundStyle(DS.Colors.primaryText)
                        Text(tense.sentenceZH)
                            .font(DS.FontStyle.callout)
                            .foregroundStyle(DS.Colors.secondaryText)
                        Text(tense.sentenceEN)
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.tertiaryText)
                    }
                    Spacer()
                    VStack(spacing: 6) {
                        SpeakButton(text: tense.sentenceDE, speech: state.speech, slow: state.settings.slowSpeechMode, label: "朗读")
                        SpeakButton(text: tense.sentenceDE, speech: state.speech, slow: true, label: "慢速")
                    }
                }
                .padding(DS.Spacing.sm)
                .background(RoundedRectangle(cornerRadius: 10).fill(DS.Colors.subSurface))

                HStack(alignment: .top, spacing: 7) {
                    Image(systemName: "person.wave.2")
                        .font(.system(size: 12))
                        .foregroundStyle(DS.Colors.accent)
                        .padding(.top, 2)
                    Text("老师划重点：\(tense.teacherNote)")
                        .font(DS.FontStyle.callout)
                        .foregroundStyle(DS.Colors.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: - Tab 4: 6 Conversational Teacher Micro-Lessons

    private var microLessonsTabView: some View {
        let activeLesson = CurriculumTeacher.microLessons.first(where: { $0.id == selectedLessonId })
            ?? CurriculumTeacher.microLessons[0]
        let isDone = state.completedTeacherIds.contains(activeLesson.id)
        let picked = lessonPickedOption[activeLesson.id]

        return HStack(spacing: 0) {
            // Left syllabus
            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(CurriculumTeacher.microLessons) { lesson in
                        let selected = lesson.id == activeLesson.id
                        let done = state.completedTeacherIds.contains(lesson.id)
                        Button {
                            selectedLessonId = lesson.id
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: done ? "checkmark.circle.fill" : "\(lesson.number).circle")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(done ? DS.Colors.good : (selected ? DS.Colors.accent : DS.Colors.secondaryText))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lesson.title)
                                        .font(DS.FontStyle.callout.weight(.medium))
                                        .foregroundStyle(DS.Colors.primaryText)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                    Text("\(lesson.subtitleDE) · 约 \(lesson.durationMinutes) 分钟")
                                        .font(.system(size: 11))
                                        .foregroundStyle(DS.Colors.tertiaryText)
                                        .lineLimit(1)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(selected ? DS.Colors.accentSoft : Color.clear)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(DS.Spacing.sm)
            }
            .frame(width: 270)
            .background(DS.Colors.subSurface)

            Divider()

            // Right teacher lesson canvas
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("零基础核心规则 · 第 \(activeLesson.number) 课 · \(activeLesson.subtitleDE)")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.accent)
                            Text(activeLesson.title)
                                .font(DS.FontStyle.hero)
                                .foregroundStyle(DS.Colors.primaryText)
                        }
                        Spacer()
                        Button {
                            state.toggleTeacherItemCompleted(id: activeLesson.id)
                        } label: {
                            Label(isDone ? "已掌握本课" : "标记已掌握", systemImage: isDone ? "checkmark.circle.fill" : "circle")
                                .font(DS.FontStyle.captionMedium)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }

                    // Teacher Opening
                    ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.lg) {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("老师开场白", systemImage: "quote.bubble")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.accent)
                            Text(activeLesson.teacherOpening)
                                .font(DS.FontStyle.body)
                                .foregroundStyle(DS.Colors.primaryText)
                                .fixedSize(horizontal: false, vertical: true)
                            Divider()
                            Text(activeLesson.analogyBlock)
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    // Core Formula Banner
                    HStack(spacing: 10) {
                        Image(systemName: "function")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(DS.Colors.accent)
                        Text(activeLesson.coreFormula)
                            .font(DS.FontStyle.bodyMedium)
                            .foregroundStyle(DS.Colors.primaryText)
                    }
                    .padding(DS.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(DS.Colors.accentSoft))

                    // Spoken Examples
                    VStack(alignment: .leading, spacing: 8) {
                        Text("跟着老师听例句")
                            .font(DS.FontStyle.section)
                        ForEach(activeLesson.spokenExamples.indices, id: \.self) { idx in
                            let ex = activeLesson.spokenExamples[idx]
                            ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.md) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(ex.de)
                                            .font(.system(size: 17, design: .serif))
                                            .foregroundStyle(DS.Colors.primaryText)
                                        Text(ex.zh)
                                            .font(DS.FontStyle.callout)
                                            .foregroundStyle(DS.Colors.secondaryText)
                                        Text("要点：\(ex.highlight)")
                                            .font(DS.FontStyle.caption)
                                            .foregroundStyle(DS.Colors.accent)
                                    }
                                    Spacer()
                                    SpeakButton(text: ex.de, speech: state.speech, slow: state.settings.slowSpeechMode, label: "朗读")
                                }
                            }
                        }
                    }

                    // Embedded Quick Check
                    ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.lg) {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("随堂检验（测测刚刚听懂了吗）", systemImage: "checkmark.shield")
                                .font(DS.FontStyle.section)
                                .foregroundStyle(DS.Colors.primaryText)
                            Text(activeLesson.quickCheckQuestion)
                                .font(DS.FontStyle.body)
                                .foregroundStyle(DS.Colors.primaryText)

                            VStack(spacing: 8) {
                                ForEach(activeLesson.quickCheckOptions.indices, id: \.self) { optIdx in
                                    let option = activeLesson.quickCheckOptions[optIdx]
                                    let isRight = picked != nil && optIdx == activeLesson.quickCheckAnswerIndex
                                    let isWrong = picked == optIdx && optIdx != activeLesson.quickCheckAnswerIndex
                                    Button {
                                        lessonPickedOption[activeLesson.id] = optIdx
                                        if optIdx == activeLesson.quickCheckAnswerIndex {
                                            state.markTeacherItemCompleted(id: activeLesson.id)
                                        }
                                    } label: {
                                        HStack {
                                            Text(option)
                                                .font(DS.FontStyle.bodyMedium)
                                                .foregroundStyle(DS.Colors.primaryText)
                                            Spacer()
                                            if isRight {
                                                Image(systemName: "checkmark.circle.fill").foregroundStyle(DS.Colors.good)
                                            } else if isWrong {
                                                Image(systemName: "xmark.circle.fill").foregroundStyle(DS.Colors.again)
                                            }
                                        }
                                        .padding(11)
                                        .background(
                                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                .fill(isRight ? DS.Colors.good.opacity(0.13) : (isWrong ? DS.Colors.again.opacity(0.12) : DS.Colors.subSurface))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                .strokeBorder(isRight ? DS.Colors.good : (isWrong ? DS.Colors.again : DS.Colors.hairlineStrong), lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            if picked != nil {
                                Text("老师点评：\(activeLesson.quickCheckExplanation)")
                                    .font(DS.FontStyle.callout)
                                    .foregroundStyle(DS.Colors.secondaryText)
                                    .padding(.top, 4)
                            }
                        }
                    }
                }
                .frame(maxWidth: 740, alignment: .leading)
                .padding(DS.Spacing.xl)
                .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - Tab 5: 12-Question Interactive Beginner Quiz

    private var quizTabView: some View {
        let questions = CurriculumTeacher.quizQuestions
        let q = questions[min(quizIndex, questions.count - 1)]

        return ScrollView {
            VStack(spacing: DS.Spacing.lg) {
                if quizFinished {
                    ElevatedCard(padding: DS.Spacing.xl, cornerRadius: DS.Radius.xl) {
                        VStack(spacing: DS.Spacing.md) {
                            Image(systemName: quizScore >= 9 ? "star.circle.fill" : "checkmark.seal.fill")
                                .font(.system(size: 46))
                                .foregroundStyle(quizScore >= 9 ? DS.Colors.verbOchre : DS.Colors.good)
                            Text("新手入门小测验完成：\(quizScore) / \(questions.count)")
                                .font(DS.FontStyle.hero)
                            Text(quizScore >= 10
                                 ? "太棒了！你已经掌握了德语发音、词性、V2 语序、四格与时态的核心逻辑，现在直接开启每日 FSRS 刷词会非常丝滑！"
                                 : "很棒的起步！刚才不确定的题目可以随时回到「发音拼读」「六大时态」或「核心规则微课」看一眼，再刷一遍马上就牢了。")
                                .font(DS.FontStyle.body)
                                .foregroundStyle(DS.Colors.secondaryText)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: 480)
                            HStack(spacing: 12) {
                                Button("再测一遍") {
                                    quizIndex = 0
                                    quizScore = 0
                                    quizSelectedOption = nil
                                    quizFinished = false
                                }
                                .buttonStyle(.bordered)
                                Button("开始今日 FSRS 复习") {
                                    state.startReview(deckId: nil)
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    HStack {
                        Text("新手综合小测验 · 第 \(quizIndex + 1) / \(questions.count) 题")
                            .font(DS.FontStyle.section)
                        Spacer()
                        Text("当前答对 \(quizScore) 题")
                            .font(DS.FontStyle.captionMedium)
                            .monospacedDigit()
                            .foregroundStyle(DS.Colors.secondaryText)
                    }

                    ProgressView(value: Double(quizIndex + (quizSelectedOption == nil ? 0 : 1)), total: Double(questions.count))
                        .tint(DS.Colors.accent)

                    ElevatedCard(padding: DS.Spacing.xl, cornerRadius: DS.Radius.xl) {
                        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                            Text(q.category)
                                .font(DS.FontStyle.micro)
                                .foregroundStyle(DS.Colors.accent)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(DS.Colors.accentSoft))

                            Text(q.prompt)
                                .font(DS.FontStyle.title)
                                .foregroundStyle(DS.Colors.primaryText)
                                .fixedSize(horizontal: false, vertical: true)

                            VStack(spacing: 10) {
                                ForEach(q.options.indices, id: \.self) { idx in
                                    let isRight = quizSelectedOption != nil && idx == q.correctIndex
                                    let isWrong = quizSelectedOption == idx && idx != q.correctIndex
                                    Button {
                                        guard quizSelectedOption == nil else { return }
                                        quizSelectedOption = idx
                                        if idx == q.correctIndex {
                                            quizScore += 1
                                        }
                                        state.speech.speak(q.spokenSentenceDE, slow: state.settings.slowSpeechMode)
                                    } label: {
                                        HStack {
                                            Text(q.options[idx])
                                                .font(DS.FontStyle.bodyMedium)
                                                .foregroundStyle(DS.Colors.primaryText)
                                            Spacer()
                                            if isRight {
                                                Image(systemName: "checkmark.circle.fill").foregroundStyle(DS.Colors.good)
                                            } else if isWrong {
                                                Image(systemName: "xmark.circle.fill").foregroundStyle(DS.Colors.again)
                                            }
                                        }
                                        .padding(14)
                                        .background(
                                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                                .fill(isRight ? DS.Colors.good.opacity(0.13) : (isWrong ? DS.Colors.again.opacity(0.12) : DS.Colors.subSurface))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                                .strokeBorder(isRight ? DS.Colors.good : (isWrong ? DS.Colors.again : DS.Colors.hairlineStrong), lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            if quizSelectedOption != nil {
                                Divider()
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("示范朗读：\(q.spokenSentenceDE)")
                                            .font(.system(size: 16, design: .serif))
                                            .foregroundStyle(DS.Colors.primaryText)
                                        Spacer()
                                        SpeakButton(text: q.spokenSentenceDE, speech: state.speech, slow: state.settings.slowSpeechMode, label: "再听一遍")
                                    }
                                    Text("老师解析：\(q.teacherFeedback)")
                                        .font(DS.FontStyle.callout)
                                        .foregroundStyle(DS.Colors.secondaryText)
                                    HStack {
                                        Spacer()
                                        Button {
                                            if quizIndex + 1 < questions.count {
                                                quizIndex += 1
                                                quizSelectedOption = nil
                                            } else {
                                                quizFinished = true
                                            }
                                        } label: {
                                            Text(quizIndex + 1 < questions.count ? "下一题" : "查看成绩总结")
                                                .font(DS.FontStyle.bodyMedium)
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 18)
                                                .padding(.vertical, 9)
                                                .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(DS.Colors.accent))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: 700, alignment: .leading)
            .padding(DS.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
    }
}
