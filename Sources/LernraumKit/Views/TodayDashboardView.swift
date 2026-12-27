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
                heroActionCard
                metricsStrip
                analyticsGrid
                quickJumpSection
            }
            .frame(maxWidth: 940, alignment: .leading)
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
                Text("\(formattedGermanDate) · 离线语音 \(state.speech.activeVoiceName)")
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

    // MARK: - Focal Action Card

    private var heroActionCard: some View {
        let queue = state.reviewQueue()
        let dueOnly = queue.filter { $0.fsrs.state != .new }.count
        let newCount = queue.filter { $0.fsrs.state == .new }.count
        let estimatedMins = max(1, Int(ceil(Double(queue.count) * 0.35)))

        return ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.xl) {
            HStack(alignment: .center, spacing: DS.Spacing.lg) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(queue.isEmpty ? "今日复习队列已清空" : "今日待复习队列已准备就绪")
                        .font(DS.FontStyle.title)
                        .foregroundStyle(DS.Colors.primaryText)

                    if queue.isEmpty {
                        Text("FSRS 记忆曲线显示当前所有到期词卡均已完成。你可以阅读一篇分级德语短文，或进行一组 Der · Die · Das 词性快训。")
                            .font(DS.FontStyle.body)
                            .foregroundStyle(DS.Colors.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        HStack(spacing: 14) {
                            Label("\(dueOnly) 张到期复习", systemImage: "clock.arrow.circlepath")
                            Label("\(newCount) 张今日新词", systemImage: "sparkles")
                            Label("约 \(estimatedMins) 分钟", systemImage: "hourglass")
                        }
                        .font(DS.FontStyle.callout)
                        .foregroundStyle(DS.Colors.secondaryText)
                    }
                }

                Spacer(minLength: 16)

                if queue.isEmpty {
                    Button {
                        state.selectedDestination = .reader
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "book.pages")
                            Text("打开德语阅读")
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
                detail: "目标 \(state.settings.dailyReviewGoal) 次复习",
                symbol: "checkmark.circle",
                tint: DS.Colors.accent
            )
            metricTile(
                title: "已学 / 掌握",
                value: "\(state.learnedCount) / \(state.cards.count)",
                detail: "稳定掌握 \(state.masteredCount) 词",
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
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Analytics Grid (Swift Charts + CEFR Progress)

    private var analyticsGrid: some View {
        HStack(alignment: .top, spacing: DS.Spacing.md) {
            ElevatedCard(padding: DS.Spacing.lg, cornerRadius: DS.Radius.lg) {
                VStack(alignment: .leading, spacing: DS.Spacing.md) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("近 14 天学习节律")
                                .font(DS.FontStyle.section)
                                .foregroundStyle(DS.Colors.primaryText)
                            Text("FSRS 闪卡复习与词性快训总次数")
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.tertiaryText)
                        }
                        Spacer()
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
                        .frame(height: 155)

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
                VStack(alignment: .leading, spacing: DS.Spacing.md) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("CEFR 歌德体系进度")
                            .font(DS.FontStyle.section)
                            .foregroundStyle(DS.Colors.primaryText)
                        Text("A1 → B1 螺旋式词汇与阅读覆盖")
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.tertiaryText)
                    }

                    VStack(spacing: 14) {
                        ForEach([CEFRLevel.a1, .a2, .b1], id: \.self) { level in
                            let stat = state.cefrProgress(for: level)
                            let ratio = stat.total > 0 ? Double(stat.learned) / Double(stat.total) : 0
                            VStack(alignment: .leading, spacing: 5) {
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
                                .frame(height: 6)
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
            .frame(width: 290)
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
                    subtitle: "按键盘 1 / 2 / 3 极速建立德语名词词性直觉与后缀铁律",
                    symbol: "tag",
                    tint: DS.Colors.feminine
                ) {
                    state.selectedDestination = .genderTrainer
                }

                quickModuleCard(
                    title: "Lektüre 沉浸阅读",
                    subtitle: "Apple Books 级排版，点击任意词即时查词、朗读并一键收卡",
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
