import SwiftUI

public struct GrammarStudioView: View {
    @Bindable public var state: AppState

    @State private var activeTab: Int = 0 // 0 = Interactive Case Matrix, 1 = Spiral 10-Chapter Manual
    @State private var selectedDeterminer: String = CurriculumGrammar.determinerTypes[0]
    @State private var selectedCase: String = "Akkusativ"
    @State private var selectedGenderKey: String = "m"
    @State private var selectedTopicId: String = CurriculumGrammar.topics.first?.id ?? ""

    public init(state: AppState) {
        self.state = state
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Picker("语法视图", selection: $activeTab) {
                    Text("四格交互矩阵 (Kasus)").tag(0)
                    Text("A1–B1 螺旋语法手册 (10 章)").tag(1)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 340)

                Spacer()

                Text("例句驱动 · 规律一目了然")
                    .font(DS.FontStyle.caption)
                    .foregroundStyle(DS.Colors.tertiaryText)
            }
            .padding(.horizontal, DS.Spacing.lg)
            .padding(.vertical, DS.Spacing.sm)
            .background(DS.Colors.subSurface)

            Divider()

            if activeTab == 0 {
                caseMatrixWorkspace
            } else {
                spiralManualWorkspace
            }
        }
        .background(DS.Colors.canvas)
    }

    // MARK: - Interactive 4-Case Matrix

    private var caseMatrixWorkspace: some View {
        let selectedCell = CurriculumGrammar.matrixCell(
            determiner: selectedDeterminer,
            caseName: selectedCase,
            genderKey: selectedGenderKey
        )

        return ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("德语四格交互变格矩阵")
                        .font(DS.FontStyle.hero)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text("点击任意单元格，即可查看真实德语例句、语法解析并朗读发音。")
                        .font(DS.FontStyle.body)
                        .foregroundStyle(DS.Colors.secondaryText)
                }

                Picker("冠词类型", selection: $selectedDeterminer) {
                    ForEach(CurriculumGrammar.determinerTypes, id: \.self) { kind in
                        Text(kind).tag(kind)
                    }
                }
                .pickerStyle(.segmented)

                ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
                    VStack(spacing: 8) {
                        // Header row
                        HStack(spacing: 8) {
                            Text("格 \\ 词性")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.tertiaryText)
                                .frame(width: 110, alignment: .leading)
                            ForEach(CurriculumGrammar.genderColumns, id: \.key) { col in
                                Text(col.title)
                                    .font(DS.FontStyle.captionMedium)
                                    .foregroundStyle(DS.Colors.forGender(col.gender))
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.bottom, 4)

                        Divider()

                        ForEach(CurriculumGrammar.caseNames, id: \.self) { caseName in
                            HStack(spacing: 8) {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(caseName)
                                        .font(DS.FontStyle.bodyMedium)
                                        .foregroundStyle(DS.Colors.primaryText)
                                    Text(caseSubtitle(caseName))
                                        .font(.system(size: 10.5))
                                        .foregroundStyle(DS.Colors.tertiaryText)
                                }
                                .frame(width: 110, alignment: .leading)

                                ForEach(CurriculumGrammar.genderColumns, id: \.key) { col in
                                    let cell = CurriculumGrammar.matrixCell(
                                        determiner: selectedDeterminer,
                                        caseName: caseName,
                                        genderKey: col.key
                                    )
                                    let isSelected = selectedCase == caseName && selectedGenderKey == col.key
                                    let tint = DS.Colors.forGender(col.gender)

                                    Button {
                                        selectedCase = caseName
                                        selectedGenderKey = col.key
                                        if !cell.exampleDE.isEmpty {
                                            state.speech.speak(cell.exampleDE, slow: state.settings.slowSpeechMode)
                                        }
                                    } label: {
                                        Text(cell.form)
                                            .font(.system(size: 16, weight: isSelected ? .bold : .semibold))
                                            .foregroundStyle(isSelected ? .white : tint)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .fill(isSelected ? tint : tint.opacity(0.08))
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .strokeBorder(isSelected ? tint : tint.opacity(0.20), lineWidth: 1)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }

                // Live selected cell detail
                ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.xl) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("\(selectedCell.caseName) · \(selectedCell.determinerType)")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.secondaryText)
                            Spacer()
                            Text(selectedCell.form)
                                .font(DS.FontStyle.title)
                                .foregroundStyle(DS.Colors.accent)
                        }

                        Divider()

                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(selectedCell.exampleDE)
                                    .font(.system(size: 19, design: .serif))
                                    .foregroundStyle(DS.Colors.primaryText)
                                Text(selectedCell.exampleZH)
                                    .font(DS.FontStyle.body)
                                    .foregroundStyle(DS.Colors.secondaryText)
                            }
                            Spacer()
                            SpeakButton(
                                text: selectedCell.exampleDE,
                                speech: state.speech,
                                slow: state.settings.slowSpeechMode,
                                label: "朗读例句"
                            )
                        }

                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "info.circle")
                                .foregroundStyle(DS.Colors.accent)
                            Text(selectedCell.explanation)
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 8).fill(DS.Colors.subSurface))
                    }
                }
            }
            .frame(maxWidth: 860, alignment: .leading)
            .padding(DS.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
    }

    private func caseSubtitle(_ name: String) -> String {
        switch name {
        case "Nominativ": return "一格 · 主语"
        case "Akkusativ": return "四格 · 直接宾语"
        case "Dativ": return "三格 · 对象/静态"
        case "Genitiv": return "二格 · 所属关系"
        default: return ""
        }
    }

    // MARK: - 10-Chapter Spiral Grammar Manual

    private var spiralManualWorkspace: some View {
        let activeTopic = CurriculumGrammar.topics.first(where: { $0.id == selectedTopicId })
            ?? CurriculumGrammar.topics[0]

        return HStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(CurriculumGrammar.topics) { topic in
                        let isSelected = topic.id == activeTopic.id
                        Button {
                            selectedTopicId = topic.id
                        } label: {
                            HStack(spacing: 8) {
                                Text("\(topic.chapterNumber)")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundStyle(isSelected ? .white : DS.Colors.secondaryText)
                                    .frame(width: 22, height: 22)
                                    .background(Circle().fill(isSelected ? DS.Colors.accent : DS.Colors.hairline))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(topic.titleZH)
                                        .font(DS.FontStyle.callout.weight(.medium))
                                        .foregroundStyle(DS.Colors.primaryText)
                                        .lineLimit(1)
                                    Text(topic.titleDE)
                                        .font(.system(size: 11))
                                        .foregroundStyle(DS.Colors.tertiaryText)
                                        .lineLimit(1)
                                }
                                Spacer()
                                LevelBadge(level: topic.level)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(isSelected ? DS.Colors.accentSoft : Color.clear)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(DS.Spacing.sm)
            }
            .frame(width: 265)
            .background(DS.Colors.subSurface)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            LevelBadge(level: activeTopic.level)
                            Text("第 \(activeTopic.chapterNumber) 章 · \(activeTopic.titleDE)")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                        Text(activeTopic.titleZH)
                            .font(DS.FontStyle.hero)
                            .foregroundStyle(DS.Colors.primaryText)
                        Text(activeTopic.summary)
                            .font(DS.FontStyle.body)
                            .foregroundStyle(DS.Colors.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("核心规则精要")
                                .font(DS.FontStyle.section)
                            ForEach(activeTopic.keyTakeaways, id: \.self) { item in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 12))
                                        .foregroundStyle(DS.Colors.accent)
                                        .padding(.top, 2)
                                    Text(item)
                                        .font(DS.FontStyle.callout)
                                        .foregroundStyle(DS.Colors.primaryText)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }

                    ForEach(activeTopic.tables) { table in
                        ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(table.title)
                                    .font(DS.FontStyle.section)
                                Divider()
                                HStack {
                                    ForEach(table.headers, id: \.self) { head in
                                        Text(head)
                                            .font(DS.FontStyle.captionMedium)
                                            .foregroundStyle(DS.Colors.secondaryText)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                                ForEach(table.rows.indices, id: \.self) { rowIdx in
                                    Divider()
                                    HStack(alignment: .top) {
                                        ForEach(table.rows[rowIdx].indices, id: \.self) { colIdx in
                                            Text(table.rows[rowIdx][colIdx])
                                                .font(colIdx == 0 ? DS.FontStyle.callout.weight(.medium) : DS.FontStyle.callout)
                                                .foregroundStyle(DS.Colors.primaryText)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                    .padding(.vertical, 3)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                        Text("场景例句与语音")
                            .font(DS.FontStyle.section)
                        ForEach(activeTopic.examples) { ex in
                            ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.md) {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(alignment: .top) {
                                        Text(ex.german)
                                            .font(.system(size: 16, design: .serif))
                                            .foregroundStyle(DS.Colors.primaryText)
                                        Spacer()
                                        SpeakButton(text: ex.german, speech: state.speech, slow: state.settings.slowSpeechMode)
                                    }
                                    Text(ex.chinese)
                                        .font(DS.FontStyle.callout)
                                        .foregroundStyle(DS.Colors.secondaryText)
                                    if !ex.note.isEmpty {
                                        Text("解析：\(ex.note)")
                                            .font(DS.FontStyle.caption)
                                            .foregroundStyle(DS.Colors.accent)
                                    }
                                }
                            }
                        }
                    }

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(DS.Colors.verbOchre)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("中文母语者常见避坑")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.verbOchre)
                            Text(activeTopic.commonPitfall)
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.primaryText)
                        }
                    }
                    .padding(DS.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: DS.Radius.md).fill(DS.Colors.verbOchre.opacity(0.08)))
                }
                .frame(maxWidth: 740, alignment: .leading)
                .padding(DS.Spacing.xl)
                .frame(maxWidth: .infinity)
            }
        }
    }
}
