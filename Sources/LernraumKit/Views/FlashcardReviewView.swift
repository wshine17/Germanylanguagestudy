import SwiftUI

public struct FlashcardReviewView: View {
    @Bindable public var state: AppState
    @State private var isRevealed: Bool = false
    @State private var sessionCompletedCount: Int = 0
    @State private var hideArticleBeforeReveal: Bool = false

    public init(state: AppState) {
        self.state = state
    }

    private var queue: [VocabCard] {
        state.reviewQueue(forDeckId: state.selectedReviewDeckId)
    }

    private var currentCard: VocabCard? {
        queue.first
    }

    public var body: some View {
        VStack(spacing: 0) {
            topSessionBar
            Divider()

            if let card = currentCard {
                ScrollView {
                    VStack(spacing: DS.Spacing.lg) {
                        flashcardPaper(card: card)
                        actionFooter(card: card)
                        keyboardHintBar
                    }
                    .frame(maxWidth: 680)
                    .padding(.horizontal, DS.Spacing.xl)
                    .padding(.vertical, DS.Spacing.xl)
                    .frame(maxWidth: .infinity)
                }
            } else {
                emptyCompletedState
            }
        }
        .background(DS.Colors.canvas)
    }

    // MARK: - Top Bar

    private var topSessionBar: some View {
        HStack(spacing: DS.Spacing.md) {
            Picker("复习范围", selection: $state.selectedReviewDeckId) {
                Text("全部词库 (\(state.dueCount()))").tag(String?.none)
                ForEach(state.decks) { deck in
                    Text("\(deck.name) (\(state.dueCount(forDeckId: deck.id)))").tag(Optional(deck.id))
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: 250)
            .onChange(of: state.selectedReviewDeckId) { _, _ in
                isRevealed = false
            }

            Toggle("隐藏冠词自测", isOn: $hideArticleBeforeReveal)
                .toggleStyle(.checkbox)
                .font(DS.FontStyle.caption)
                .foregroundStyle(DS.Colors.secondaryText)

            Spacer()

            Text("本次已评 \(sessionCompletedCount) 张 · 剩余 \(queue.count) 张")
                .font(DS.FontStyle.caption)
                .monospacedDigit()
                .foregroundStyle(DS.Colors.secondaryText)

            Button {
                if state.undoLastReview() != nil {
                    sessionCompletedCount = max(0, sessionCompletedCount - 1)
                    isRevealed = false
                }
            } label: {
                Label("撤销", systemImage: "arrow.uturn.backward")
                    .font(DS.FontStyle.captionMedium)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(!state.canUndoReview)
            .keyboardShortcut("z", modifiers: .command)
        }
        .padding(.horizontal, DS.Spacing.lg)
        .padding(.vertical, DS.Spacing.sm)
        .background(DS.Colors.subSurface)
    }

    // MARK: - Elevated Paper Flashcard

    private func flashcardPaper(card: VocabCard) -> some View {
        let deckName = state.decks.first(where: { $0.id == card.deckId })?.germanTitle ?? "Wortschatz"

        return ElevatedCard(padding: DS.Spacing.xl, cornerRadius: DS.Radius.xl) {
            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                // Metadata row
                HStack(spacing: 8) {
                    LevelBadge(level: card.level)
                    Text(deckName)
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.tertiaryText)
                    Text("·")
                        .foregroundStyle(DS.Colors.tertiaryText)
                    Text(card.partOfSpeech.labelZH)
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.secondaryText)
                    Spacer()
                    Text(card.fsrs.state.labelZH)
                        .font(DS.FontStyle.micro)
                        .foregroundStyle(DS.Colors.secondaryText)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(DS.Colors.subSurface))
                }

                // Headword focal block
                VStack(alignment: .center, spacing: 10) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        if card.partOfSpeech == .noun, card.gender != .none {
                            if isRevealed || !hideArticleBeforeReveal {
                                Text(card.gender.article)
                                    .font(.system(size: 26, weight: .semibold))
                                    .foregroundStyle(DS.Colors.forGender(card.gender))
                            } else {
                                Text("___")
                                    .font(.system(size: 26, weight: .semibold))
                                    .foregroundStyle(DS.Colors.tertiaryText)
                            }
                        }

                        Text(card.german)
                            .font(DS.FontStyle.cardWord)
                            .foregroundStyle(DS.Colors.primaryText)
                    }

                    HStack(spacing: 10) {
                        if !card.ipa.isEmpty {
                            Text(card.ipa)
                                .font(DS.FontStyle.mono)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                        if card.partOfSpeech == .noun, !card.plural.isEmpty, isRevealed {
                            Text("Pl. \(card.plural)")
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                    }

                    HStack(spacing: 8) {
                        SpeakButton(
                            text: card.displayHeadword,
                            speech: state.speech,
                            slow: state.settings.slowSpeechMode,
                            label: "朗读单词"
                        )
                        .keyboardShortcut("r", modifiers: [])

                        SpeakButton(
                            text: card.displayHeadword,
                            speech: state.speech,
                            slow: true,
                            label: "慢速"
                        )
                    }
                    .padding(.top, 4)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.Spacing.md)

                if isRevealed {
                    Divider()

                    // Meaning block
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text(card.chinese)
                                .font(DS.FontStyle.title)
                                .foregroundStyle(DS.Colors.primaryText)
                            Text(card.english)
                                .font(DS.FontStyle.body)
                                .foregroundStyle(DS.Colors.secondaryText)
                            Spacer()
                            if card.partOfSpeech == .noun, card.gender != .none {
                                GenderPill(gender: card.gender)
                            }
                        }
                    }

                    // Example sentence block
                    if !card.exampleDE.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .top, spacing: 10) {
                                Text(card.exampleDE)
                                    .font(.system(size: 16, weight: .regular, design: .serif))
                                    .foregroundStyle(DS.Colors.primaryText)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 8)
                                SpeakButton(
                                    text: card.exampleDE,
                                    speech: state.speech,
                                    slow: state.settings.slowSpeechMode
                                )
                            }
                            if !card.exampleZH.isEmpty {
                                Text(card.exampleZH)
                                    .font(DS.FontStyle.callout)
                                    .foregroundStyle(DS.Colors.secondaryText)
                            }
                            if !card.exampleEN.isEmpty {
                                Text(card.exampleEN)
                                    .font(card.exampleZH.isEmpty ? DS.FontStyle.callout : DS.FontStyle.caption)
                                    .foregroundStyle(card.exampleZH.isEmpty ? DS.Colors.secondaryText : DS.Colors.tertiaryText)
                            }
                        }
                        .padding(DS.Spacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                                .fill(DS.Colors.subSurface)
                        )
                    }

                    // Grammar & memory insight
                    if !card.grammarNote.isEmpty {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "lightbulb")
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundStyle(DS.Colors.verbOchre)
                                .padding(.top, 2)
                            Text(card.grammarNote)
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Rating Footer

    @ViewBuilder
    private func actionFooter(card: VocabCard) -> some View {
        if !isRevealed {
            Button {
                reveal(card: card)
            } label: {
                HStack(spacing: 10) {
                    Text("显示释义与例句")
                        .font(DS.FontStyle.bodyMedium)
                    KeyCapBadge("Space", inverted: true)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous).fill(DS.Colors.accent))
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.space, modifiers: [])
        } else {
            let previews = state.fsrs.previewIntervals(
                for: card.fsrs,
                desiredRetention: state.settings.desiredRetention
            )
            HStack(spacing: DS.Spacing.sm) {
                ForEach(FSRSRating.allCases) { rating in
                    let tint = DS.Colors.forRating(rating)
                    Button {
                        submitRating(rating, for: card)
                    } label: {
                        VStack(spacing: 4) {
                            HStack(spacing: 6) {
                                Text(rating.titleDE)
                                    .font(DS.FontStyle.bodyMedium)
                                    .foregroundStyle(tint)
                                KeyCapBadge(rating.shortcutKey)
                            }
                            Text("\(rating.titleZH) · \(previews[rating] ?? "")")
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                                .fill(DS.Colors.surface)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                                .strokeBorder(tint.opacity(0.32), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(KeyEquivalent(Character(rating.shortcutKey)), modifiers: [])
                }
            }
        }
    }

    private var keyboardHintBar: some View {
        HStack(spacing: 16) {
            HStack(spacing: 4) { KeyCapBadge("Space"); Text("翻面") }
            HStack(spacing: 4) { KeyCapBadge("1–4"); Text("FSRS 评分") }
            HStack(spacing: 4) { KeyCapBadge("R"); Text("朗读发音") }
            HStack(spacing: 4) { KeyCapBadge("⌘Z"); Text("撤销") }
        }
        .font(DS.FontStyle.caption)
        .foregroundStyle(DS.Colors.tertiaryText)
    }

    private var emptyCompletedState: some View {
        VStack(spacing: DS.Spacing.md) {
            Image(systemName: "checkmark.seal")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(DS.Colors.good)
            Text("当前范围复习已全部完成")
                .font(DS.FontStyle.title)
                .foregroundStyle(DS.Colors.primaryText)
            Text("FSRS-5 已根据你的记忆稳定度安排好下次复习时间。明天零点将自动刷新 \(state.settings.dailyNewLimit) 个新词，你也可以现在额外加学。")
                .font(DS.FontStyle.body)
                .foregroundStyle(DS.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 460)
            HStack(spacing: 12) {
                if state.unlearnedCount > 0 {
                    Button("今天再加学 +10 新词") {
                        state.unlockExtraNewCardsToday(count: 10)
                    }
                    .buttonStyle(.borderedProminent)
                }
                Button("前往 Der·Die·Das 快训") {
                    state.selectedDestination = .genderTrainer
                }
                .buttonStyle(.bordered)
                Button("返回今日概览") {
                    state.selectedDestination = .today
                }
                .buttonStyle(.bordered)
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(DS.Spacing.xl)
    }

    // MARK: - Helpers

    private func reveal(card: VocabCard) {
        withAnimation(.easeOut(duration: 0.16)) {
            isRevealed = true
        }
        if state.settings.autoSpeakOnReveal {
            state.speech.speak(card.displayHeadword, slow: state.settings.slowSpeechMode)
        }
    }

    private func submitRating(_ rating: FSRSRating, for card: VocabCard) {
        state.rateCard(id: card.id, rating: rating)
        sessionCompletedCount += 1
        withAnimation(.easeOut(duration: 0.15)) {
            isRevealed = false
        }
    }
}
