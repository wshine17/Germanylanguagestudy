import Charts
import SwiftUI

public struct TodayDashboardView: View {
    @Bindable public var state: AppState

    public init(state: AppState) {
        self.state = state
    }

    private var germanGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11: return "Guten Morgen"
        case 11..<18: return "Guten Tag"
        default: return "Guten Abend"
        }
    }

    private var formattedGermanDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.dateFormat = "EEEE, d. MMMM yyyy"
        return formatter.string(from: Date())
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                headerSection
                if state.completedTeacherIds.count < 3 {
                    beginnerTeacherBanner
                }
                heroActionCard
                todayFreshStrip
                metricsStrip
                analyticsGrid
                quickJumpSection
            }
            .frame(maxWidth: 960, alignment: .leading)
            .padding(.horizontal, DS.Spacing.xl)
            .padding(.vertical, DS.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .background(DS.Colors.canvas)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(germanGreeting)
                    .font(DS.FontStyle.hero)
                    .foregroundStyle(DS.Colors.primaryText)
                Text("\(formattedGermanDate) · 离线语音 \(state.speech.activeVoiceName) · 词库共 \(state.cards.count) 词 (A1–C2)")
                    .font(DS.FontStyle.callout)
                    .foregroundStyle(DS.Colors.secondaryText)
            }
            Spacer()
            HStack(spacing: 6) {
                GenderPill(gender: .masculine, compact: true)
                GenderPill(gender: .feminine, compact: true)
                GenderPill(gender: .neuter, compact: true)
            }
        }
    }

    // MARK: - Beginner Teacher Banner

    private var beginnerTeacherBanner: some View {
        Button {
            state.selectedDestination = .teacher
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(DS.Colors.accent)
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(DS.Colors.accentSoft))
                VStack(alignment: .leading, spacing: 2) {
                    Text("德语完全零基础？先跟「新手导师课」建立全局地图")
                        .font(DS.FontStyle.bodyMedium)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text("A0→B2 学习路线 · 发音拼读 · 六大时态全景对比 · 6 节核心语法微课与随堂小测")
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.secondaryText)
                }
                Spacer()
                Text("进入导师课")
                    .font(DS.FontStyle.captionMedium)
                    .foregroundStyle(DS.Colors.accent)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(DS.Colors.accent)
            }
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                    .fill(DS.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                    .strokeBorder(DS.Colors.accent.opacity(0.28), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Focal Action Card (with Daily Auto-Refresh Status & +10 Boost)

    private var heroActionCard: some View {
        let queue = state.reviewQueue()
        let dueOnly = queue.filter { $0.fsrs.state != .new }.count
        let newCount = queue.filter { $0.fsrs.state == .new }.count
        let estimatedMins = max(1, Int(ceil(Double(queue.count) * 0.35)))
        let effectiveLimit = state.effectiveDailyNewLimit()

        return ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.xl) {
            HStack(alignment: .center, spacing: DS.Spacing.lg) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Text(queue.isEmpty ? "今日复习队列已清空" : "今日待复习队列已准备就绪")
                            .font(DS.FontStyle.title)
                            .foregroundStyle(DS.Colors.primaryText)
                        Text("每日零点自动刷新")
                            .font(DS.FontStyle.micro)
                            .foregroundStyle(DS.Colors.neuter)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(DS.Colors.neuter.opacity(0.11)))
                    }

                    if queue.isEmpty {
                        Text("今天计划的 \(effectiveLimit) 个新词与到期旧词已全部完成！明天零点会自动刷新下一批新词，或点击右侧随时再加学 +10 个新词。")
                            .font(DS.FontStyle.body)
                            .foregroundStyle(DS.Colors.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        HStack(spacing: 14) {
                            Label("\(dueOnly) 张到期复习", systemImage: "clock.arrow.circlepath")
                            Label("\(newCount) 张今日新词 (配额 \(effectiveLimit))", systemImage: "sparkles")
                            Label("约 \(estimatedMins) 分钟", systemImage: "hourglass")
                        }
                        .font(DS.FontStyle.callout)
                        .foregroundStyle(DS.Colors.secondaryText)
                    }

                    Text("词库剩余未学 \(state.unlearnedCount) 词 · 按每日 \(state.settings.dailyNewLimit) 新词可持续自动刷新约 \(state.estimatedFreshDaysRemaining) 天")
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.tertiaryText)
                }

                Spacer(minLength: 16)

                VStack(alignment: .trailing, spacing: 8) {
                    if queue.isEmpty {
                        Button {
                            state.unlockExtraNewCardsToday(count: 10)
                            state.startReview(deckId: nil)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text("今天再加学 +10 新词")
                            }
                            .font(DS.FontStyle.bodyMedium)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(DS.Colors.accent))
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            state.startReview(deckId: nil)
                        } label: {
                            HStack(spacing: 8) {
                                Text("开始今日复习")
                                    .font(DS.FontStyle.bodyMedium)
                                Text("(\(queue.count))")
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .opacity(0.85)
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 11)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(DS.Colors.accent))
                        }
                        .buttonStyle(.plain)
                        .keyboardShortcut(.return, modifiers: .command)

                        Button {
                            state.unlockExtraNewCardsToday(count: 10)
                        } label: {
                            Label("今日多学 +10 新词", systemImage: "plus")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.accent)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Today's Fresh Words Preview

    private var todayFreshStrip: some View {
        let preview = state.todayFreshPreview
        return Group {
            if !preview.isEmpty {
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    HStack {
                        Text("今日新词预览 · Heute neu")
                            .font(DS.FontStyle.section)
                            .foregroundStyle(DS.Colors.primaryText)
                        Spacer()
                        Button("查看全部 \(state.cards.count) 词 →") {
                            state.selectedDestination = .vocabulary
                        }
                        .buttonStyle(.plain)
                        .font(DS.FontStyle.captionMedium)
                        .foregroundStyle(DS.Colors.accent)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: DS.Spacing.sm)], spacing: DS.Spacing.sm) {
                        ForEach(preview) { card in
                            ElevatedCard(padding: DS.Spacing.sm, cornerRadius: DS.Radius.md) {
                                HStack(alignment: .top, spacing: 8) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 6) {
                                            Text(card.displayHeadword)
                                                .font(DS.FontStyle.bodyMedium)
                                                .foregroundStyle(card.gender != .none ? DS.Colors.forGender(card.gender) : DS.Colors.primaryText)
                                                .lineLimit(1)
                                            LevelBadge(level: card.level)
                                        }
                                        Text(card.chinese == card.english ? card.english : "\(card.chinese) · \(card.english)")
                                            .font(DS.FontStyle.caption)
                                            .foregroundStyle(DS.Colors.secondaryText)
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 4)
                                    SpeakButton(
                                        text: card.displayHeadword,
                                        speech: state.speech,
                                        slow: state.settings.slowSpeechMode
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Metrics Strip

    private var metricsStrip: some View {
        let today = state.todayActivity
        let accuracy: String = {
            guard today.genderDrillsCompleted > 0 else { return "—" }
            let pct = Int((Double(today.genderDrillsCorrect) / Double(today.genderDrillsCompleted) * 100.0).rounded())
            return "\(pct)%"
        }()

        return HStack(spacing: DS.Spacing.md) {
            metricTile(
                title: "今日完成",
                value: "\(today.reviewsCompleted)",
                detail: "新学 \(today.newCardsLearned) / \(state.effectiveDailyNewLimit()) · 目标 \(state.settings.dailyReviewGoal)",
                symbol: "checkmark.circle",
                tint: DS.Colors.accent
            )
            metricTile(
                title: "已学 / 总词库",
                value: "\(state.learnedCount) / \(state.cards.count)",
                detail: "稳定掌握 \(state.masteredCount) 词 · \(state.nounCards.count) 个带词性名词",
                symbol: "brain.head.profile",
                tint: DS.Colors.neuter
            )
            metricTile(
                title: "连续打卡",
                value: "\(state.currentStreakDays) 天",
                detail: "词性快训准确率 \(accuracy)",
                symbol: "flame",
                tint: DS.Colors.verbOchre
            )
        }
    }

    private func metricTile(title: String, value: String, detail: String, symbol: String, tint: Color) -> some View {
        ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(title)
                        .font(DS.FontStyle.captionMedium)
                        .foregroundStyle(DS.Colors.secondaryText)
                    Spacer()
                    Image(systemName: symbol)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(tint)
                }
                Text(value)
                    .font(DS.FontStyle.metric)
                    .monospacedDigit()
                    .foregroundStyle(DS.Colors.primaryText)
                Text(detail)
                    .font(DS.FontStyle.caption)
                    .foregroundStyle(DS.Colors.tertiaryText)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Analytics Grid (Swift Charts + CEFR A1–C2 Progress)

    private var analyticsGrid: some View {
        HStack(alignment: .top, spacing: DS.Spacing.md) {
            ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.lg) {
                VStack(alignment: .leading, spacing: DS.Spacing.md) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("近 14 天学习节律")
                            .font(DS.FontStyle.section)
                            .foregroundStyle(DS.Colors.primaryText)
                        Text("FSRS 闪卡复习与词性快训总次数")
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.tertiaryText)
                    }

                    let data = state.last14DaysChartData
                    let maxCount = max(10, data.map(\.count).max() ?? 0)
                    let isAllZero = data.allSatisfy { $0.count == 0 }

                    ZStack {
                        Chart(data, id: \.date) { item in
                            BarMark(
                                x: .value("日期", item.label),
                                y: .value("次数", item.count)
                            )
                            .foregroundStyle(item.count > 0 ? DS.Colors.accent : DS.Colors.hairlineStrong)
                            .cornerRadius(4)
                        }
                        .chartYScale(domain: 0...maxCount)
                        .chartXAxis {
                            AxisMarks(values: .automatic(desiredCount: 7)) { _ in
                                AxisValueLabel()
                                    .font(.system(size: 10))
                                    .foregroundStyle(DS.Colors.tertiaryText)
                            }
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading) { _ in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                    .foregroundStyle(DS.Colors.hairline)
                                AxisValueLabel()
                                    .font(.system(size: 10))
                                    .foregroundStyle(DS.Colors.tertiaryText)
                            }
                        }
                        .frame(height: 195)

                        if isAllZero {
                            Text("完成首组复习后，这里将自动记录你的 14 天记忆节律")
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.tertiaryText)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(DS.Colors.subSurface))
                                .offset(y: -10)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)

            ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.lg) {
                VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("歌德 CEFR A1–C2 全覆盖")
                            .font(DS.FontStyle.section)
                            .foregroundStyle(DS.Colors.primaryText)
                        Text("按欧标与真实词频梯度自动推进")
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.tertiaryText)
                    }

                    VStack(spacing: 10) {
                        ForEach(CEFRLevel.allCases) { level in
                            let stat = state.cefrProgress(for: level)
                            let ratio = stat.total > 0 ? Double(stat.learned) / Double(stat.total) : 0
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(level.titleZH)
                                        .font(DS.FontStyle.captionMedium)
                                        .foregroundStyle(DS.Colors.primaryText)
                                    Spacer()
                                    Text("\(stat.learned) / \(stat.total)")
                                        .font(DS.FontStyle.mono)
                                        .foregroundStyle(DS.Colors.secondaryText)
                                }
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(DS.Colors.hairline)
                                        Capsule()
                                            .fill(DS.Colors.forLevel(level))
                                            .frame(width: max(4, geo.size.width * ratio))
                                    }
                                }
                                .frame(height: 5)
                            }
                        }

                        Divider()

                        HStack {
                            Text("分级阅读 Lektüre")
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.secondaryText)
                            Spacer()
                            Text("已读 \(state.completedReadingIds.count) / \(state.allPassages.count) 篇")
                                .font(DS.FontStyle.mono)
                                .foregroundStyle(DS.Colors.primaryText)
                        }
                    }
                }
            }
            .frame(width: 295)
        }
    }

    // MARK: - Quick Jump Cards

    private var quickJumpSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("快速进入专题训练")
                .font(DS.FontStyle.section)
                .foregroundStyle(DS.Colors.primaryText)

            HStack(spacing: DS.Spacing.md) {
                quickModuleCard(
                    title: "Der · Die · Das 快训",
                    subtitle: "覆盖 \(state.nounCards.count)+ 带词性名词，1 / 2 / 3 极速建立德语三性直觉",
                    symbol: "tag",
                    tint: DS.Colors.feminine
                ) {
                    state.selectedDestination = .genderTrainer
                }

                quickModuleCard(
                    title: "Lektüre 沉浸阅读",
                    subtitle: "支持 5,700+ 词离线瞬时点击查词、朗读并一键加入 FSRS",
                    symbol: "book.pages",
                    tint: DS.Colors.neuter
                ) {
                    state.selectedDestination = .reader
                }

                quickModuleCard(
                    title: "动词变位 & 四格矩阵",
                    subtitle: "24 个核心动词全时态 + 交互式 Nominativ / Akkusativ / Dativ / Genitiv",
                    symbol: "tablecells",
                    tint: DS.Colors.accent
                ) {
                    state.selectedDestination = .grammar
                }
            }
        }
    }

    private func quickModuleCard(
        title: String,
        subtitle: String,
        symbol: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ElevatedCard(padding: DS.Spacing.md, cornerRadius: DS.Radius.lg) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: symbol)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(tint)
                            .frame(width: 28, height: 28)
                            .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(tint.opacity(0.11)))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(DS.Colors.tertiaryText)
                    }
                    Text(title)
                        .font(DS.FontStyle.bodyMedium)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text(subtitle)
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.secondaryText)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }
}
