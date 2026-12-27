import SwiftUI

public struct GenderTrainerView: View {
    @Bindable public var state: AppState

    @State private var currentNoun: VocabCard?
    @State private var selectedGender: GermanGender?
    @State private var sessionTotal: Int = 0
    @State private var sessionCorrect: Int = 0
    @State private var currentStreak: Int = 0
    @State private var missedIds: Set<String> = []
    @State private var focusMissedOnly: Bool = false
    @State private var levelFilter: CEFRLevel? = nil

    public init(state: AppState) {
        self.state = state
    }

    private var eligibleNouns: [VocabCard] {
        var pool = state.nounCards
        if let levelFilter {
            pool = pool.filter { $0.level == levelFilter }
        }
        if focusMissedOnly && !missedIds.isEmpty {
            let filtered = pool.filter { missedIds.contains($0.id) }
            if !filtered.isEmpty { pool = filtered }
        }
        return pool
    }

    public var body: some View {
        VStack(spacing: 0) {
            topBar
            Divider()

            ScrollView {
                VStack(spacing: DS.Spacing.lg) {
                    if let noun = currentNoun {
                        nounDrillCard(noun)
                        choiceButtons(noun)
                        if let chosen = selectedGender {
                            feedbackCard(noun: noun, chosen: chosen)
                        }
                        ruleCheatSheet
                    } else {
                        Text("正在加载名词库...")
                            .foregroundStyle(DS.Colors.secondaryText)
                    }
                }
                .frame(maxWidth: 680)
                .padding(.horizontal, DS.Spacing.xl)
                .padding(.vertical, DS.Spacing.xl)
                .frame(maxWidth: .infinity)
            }
        }
        .background(DS.Colors.canvas)
        .onAppear {
            if currentNoun == nil {
                pickNextNoun()
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: DS.Spacing.md) {
            Picker("等级", selection: $levelFilter) {
                Text("全部 (\(state.nounCards.count))").tag(CEFRLevel?.none)
                ForEach(CEFRLevel.allCases) { lv in
                    Text(lv.rawValue).tag(Optional(lv))
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(maxWidth: 370)
            .onChange(of: levelFilter) { _, _ in pickNextNoun() }

            Toggle("仅练错题 (\(missedIds.count))", isOn: $focusMissedOnly)
                .toggleStyle(.checkbox)
                .font(DS.FontStyle.caption)
                .disabled(missedIds.isEmpty)

            Spacer()

            let acc = sessionTotal > 0 ? Int((Double(sessionCorrect) / Double(sessionTotal) * 100.0).rounded()) : 0
            HStack(spacing: 14) {
                Label("连对 \(currentStreak)", systemImage: "flame")
                    .foregroundStyle(currentStreak >= 5 ? DS.Colors.verbOchre : DS.Colors.secondaryText)
                Text("准确率 \(sessionTotal > 0 ? "\(acc)%" : "—") (\(sessionCorrect)/\(sessionTotal))")
                    .foregroundStyle(DS.Colors.secondaryText)
            }
            .font(DS.FontStyle.captionMedium)
            .monospacedDigit()
        }
        .padding(.horizontal, DS.Spacing.lg)
        .padding(.vertical, DS.Spacing.sm)
        .background(DS.Colors.subSurface)
    }

    private func nounDrillCard(_ noun: VocabCard) -> some View {
        ElevatedCard(padding: DS.Spacing.xl, cornerRadius: DS.Radius.xl) {
            VStack(spacing: DS.Spacing.md) {
                HStack {
                    LevelBadge(level: noun.level)
                    Spacer()
                    if !noun.plural.isEmpty {
                        Text("Pl. \(noun.plural)")
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.tertiaryText)
                    }
                }

                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    if selectedGender != nil {
                        Text(noun.gender.article)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(DS.Colors.forGender(noun.gender))
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Text("?")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(DS.Colors.tertiaryText)
                            .frame(width: 44, height: 40)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(DS.Colors.subSurface))
                    }
                    Text(noun.german)
                        .font(.system(size: 38, weight: .semibold))
                        .foregroundStyle(DS.Colors.primaryText)
                }
                .padding(.top, 8)

                Text("\(noun.chinese) · \(noun.english)")
                    .font(DS.FontStyle.title)
                    .foregroundStyle(DS.Colors.secondaryText)

                if selectedGender != nil {
                    SpeakButton(
                        text: noun.displayHeadword,
                        speech: state.speech,
                        slow: state.settings.slowSpeechMode,
                        label: "朗读 \(noun.displayHeadword)"
                    )
                    .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func choiceButtons(_ noun: VocabCard) -> some View {
        HStack(spacing: DS.Spacing.md) {
            genderChoiceButton(.masculine, shortcut: "1", subtitle: "阳性 · Maskulinum", noun: noun)
            genderChoiceButton(.feminine, shortcut: "2", subtitle: "阴性 · Femininum", noun: noun)
            genderChoiceButton(.neuter, shortcut: "3", subtitle: "中性 · Neutrum", noun: noun)
        }
    }

    private func genderChoiceButton(
        _ gender: GermanGender,
        shortcut: String,
        subtitle: String,
        noun: VocabCard
    ) -> some View {
        let tint = DS.Colors.forGender(gender)
        let isCorrectAnswer = selectedGender != nil && noun.gender == gender
        let isWrongPick = selectedGender == gender && noun.gender != gender

        let bgColor: Color = {
            if isCorrectAnswer { return tint.opacity(0.16) }
            if isWrongPick { return DS.Colors.again.opacity(0.14) }
            return DS.Colors.surface
        }()

        let borderColor: Color = {
            if isCorrectAnswer { return tint }
            if isWrongPick { return DS.Colors.again }
            return DS.Colors.hairlineStrong
        }()

        return Button {
            guard selectedGender == nil else { return }
            answer(gender, for: noun)
        } label: {
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Text(gender.article)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(tint)
                    KeyCapBadge(shortcut)
                }
                Text(subtitle)
                    .font(DS.FontStyle.caption)
                    .foregroundStyle(DS.Colors.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous).fill(bgColor))
            .overlay(RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous).strokeBorder(borderColor, lineWidth: isCorrectAnswer || isWrongPick ? 1.5 : 1))
        }
        .buttonStyle(.plain)
        .keyboardShortcut(KeyEquivalent(Character(shortcut)), modifiers: [])
    }

    private func feedbackCard(noun: VocabCard, chosen: GermanGender) -> some View {
        let isCorrect = chosen == noun.gender
        let rule = GermanAnalyzer.inferGenderRule(for: noun.german, knownGender: noun.gender)

        return ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(
                        isCorrect ? "正确！\(noun.displayHeadword)" : "应为 \(noun.displayHeadword)",
                        systemImage: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill"
                    )
                    .font(DS.FontStyle.section)
                    .foregroundStyle(isCorrect ? DS.Colors.good : DS.Colors.again)

                    Spacer()

                    Text("\(rule.suffixOrPattern) · \(rule.confidenceLabel)")
                        .font(DS.FontStyle.micro)
                        .foregroundStyle(DS.Colors.forGender(noun.gender))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(DS.Colors.forGender(noun.gender).opacity(0.11)))
                }

                Text(rule.explanationZH)
                    .font(DS.FontStyle.body)
                    .foregroundStyle(DS.Colors.primaryText)

                if !noun.exampleDE.isEmpty {
                    Text("例句：\(noun.exampleDE)（\(noun.exampleZH)）")
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.secondaryText)
                }

                HStack {
                    Spacer()
                    Button {
                        pickNextNoun()
                    } label: {
                        HStack(spacing: 8) {
                            Text("下一题")
                                .font(DS.FontStyle.bodyMedium)
                            KeyCapBadge("Space", inverted: true)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(DS.Colors.accent))
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.space, modifiers: [])
                }
            }
        }
    }

    private var ruleCheatSheet: some View {
        ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
            VStack(alignment: .leading, spacing: 10) {
                Text("德语词性高频后缀铁律速查")
                    .font(DS.FontStyle.captionMedium)
                    .foregroundStyle(DS.Colors.secondaryText)

                HStack(alignment: .top, spacing: DS.Spacing.md) {
                    ruleMiniCol(gender: .masculine, rules: "-ling, -ismus, -ig, -or, -er（工具/人）, 星期/月份/四季")
                    ruleMiniCol(gender: .feminine, rules: "-ung, -heit, -keit, -schaft, -tät, -ion, -ei, -in（100%）")
                    ruleMiniCol(gender: .neuter, rules: "-chen, -lein（100%）, -ment, -um, -ma, Ge-..., 动词名词化")
                }
            }
        }
    }

    private func ruleMiniCol(gender: GermanGender, rules: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            GenderPill(gender: gender, compact: true)
            Text(rules)
                .font(DS.FontStyle.caption)
                .foregroundStyle(DS.Colors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func answer(_ gender: GermanGender, for noun: VocabCard) {
        let correct = gender == noun.gender
        withAnimation(.easeOut(duration: 0.15)) {
            selectedGender = gender
        }
        sessionTotal += 1
        if correct {
            sessionCorrect += 1
            currentStreak += 1
            missedIds.remove(noun.id)
        } else {
            currentStreak = 0
            missedIds.insert(noun.id)
        }
        state.recordGenderDrill(correct: correct, cardId: noun.id)
        state.speech.speak(noun.displayHeadword, slow: state.settings.slowSpeechMode)
    }

    private func pickNextNoun() {
        let pool = eligibleNouns
        guard !pool.isEmpty else { return }
        let candidates = pool.count > 1 ? pool.filter { $0.id != currentNoun?.id } : pool
        withAnimation(.easeOut(duration: 0.12)) {
            currentNoun = candidates.randomElement() ?? pool.first
            selectedGender = nil
        }
    }
}
