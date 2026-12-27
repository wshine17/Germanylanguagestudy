import AppKit
import SwiftUI
import UniformTypeIdentifiers

public struct VocabularyLibraryView: View {
    @Bindable public var state: AppState
    public let lockedDeckId: String?

    @State private var searchText: String = ""
    @State private var levelFilter: CEFRLevel? = nil
    @State private var genderFilter: GermanGender? = nil
    @State private var selectedCardId: String? = nil
    @State private var editingCard: VocabCard? = nil
    @State private var visibleLimit: Int = 200

    public init(state: AppState, lockedDeckId: String? = nil) {
        self.state = state
        self.lockedDeckId = lockedDeckId
    }

    private var activeDeck: Deck? {
        guard let lockedDeckId else { return nil }
        return state.decks.first(where: { $0.id == lockedDeckId })
    }

    private var filteredCards: [VocabCard] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return state.cards.filter { card in
            if let lockedDeckId, card.deckId != lockedDeckId { return false }
            if let levelFilter, card.level != levelFilter { return false }
            if let genderFilter, card.gender != genderFilter { return false }
            if !q.isEmpty, !card.matches(query: q) { return false }
            return true
        }
    }

    private var displayedCards: ArraySlice<VocabCard> {
        filteredCards.prefix(visibleLimit)
    }

    private var selectedCard: VocabCard? {
        if let selectedCardId, let hit = filteredCards.first(where: { $0.id == selectedCardId }) {
            return hit
        }
        return filteredCards.first
    }

    public var body: some View {
        VStack(spacing: 0) {
            filterHeader
            Divider()

            HStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(displayedCards) { card in
                            cardRow(card)
                        }
                        if filteredCards.count > visibleLimit {
                            Button {
                                visibleLimit += 250
                            } label: {
                                Text("加载更多词条（已显示 \(visibleLimit) / \(filteredCards.count)）")
                                    .font(DS.FontStyle.captionMedium)
                                    .foregroundStyle(DS.Colors.accent)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(DS.Colors.surface))
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 6)
                        }
                    }
                    .padding(DS.Spacing.sm)
                }
                .frame(minWidth: 360, maxWidth: .infinity)

                Divider()

                detailInspector
                    .frame(width: 340)
            }
        }
        .background(DS.Colors.canvas)
        .onChange(of: searchText) { _, _ in visibleLimit = 200 }
        .onChange(of: levelFilter) { _, _ in visibleLimit = 200 }
        .onChange(of: genderFilter) { _, _ in visibleLimit = 200 }
        .onChange(of: lockedDeckId) { _, _ in visibleLimit = 200 }
        .sheet(item: $editingCard) { card in
            CardEditorSheet(state: state, existingCard: card)
        }
    }

    private var filterHeader: some View {
        HStack(spacing: DS.Spacing.sm) {
            VStack(alignment: .leading, spacing: 2) {
                Text(activeDeck?.name ?? "全部德语词库")
                    .font(DS.FontStyle.section)
                    .foregroundStyle(DS.Colors.primaryText)
                Text("\(filteredCards.count) 张词卡 · 待复习 \(state.dueCount(forDeckId: lockedDeckId)) 张")
                    .font(DS.FontStyle.caption)
                    .foregroundStyle(DS.Colors.tertiaryText)
            }

            Spacer(minLength: 12)

            TextField("搜索德语 / 中文 / 英文...", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 210)

            Picker("等级", selection: $levelFilter) {
                Text("全部等级").tag(CEFRLevel?.none)
                ForEach(CEFRLevel.allCases) { lv in
                    Text(lv.rawValue).tag(Optional(lv))
                }
            }
            .frame(width: 96)

            Picker("词性", selection: $genderFilter) {
                Text("全部词性").tag(GermanGender?.none)
                Text("der 阳性").tag(Optional(GermanGender.masculine))
                Text("die 阴性").tag(Optional(GermanGender.feminine))
                Text("das 中性").tag(Optional(GermanGender.neuter))
                Text("非名词").tag(Optional(GermanGender.none))
            }
            .frame(width: 105)

            Button {
                state.startReview(deckId: lockedDeckId)
            } label: {
                Label("复习本组", systemImage: "play.fill")
                    .font(DS.FontStyle.captionMedium)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .padding(.horizontal, DS.Spacing.lg)
        .padding(.vertical, DS.Spacing.sm)
        .background(DS.Colors.subSurface)
    }

    private func cardRow(_ card: VocabCard) -> some View {
        let isSelected = selectedCard?.id == card.id
        return Button {
            selectedCardId = card.id
        } label: {
            HStack(spacing: 12) {
                if card.partOfSpeech == .noun, card.gender != .none {
                    Text(card.gender.article)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(DS.Colors.forGender(card.gender))
                        .frame(width: 34)
                        .padding(.vertical, 3)
                        .background(RoundedRectangle(cornerRadius: 6).fill(DS.Colors.forGender(card.gender).opacity(0.11)))
                } else {
                    Text(card.partOfSpeech.labelZH)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(DS.Colors.verbOchre)
                        .frame(width: 34)
                        .padding(.vertical, 3)
                        .background(RoundedRectangle(cornerRadius: 6).fill(DS.Colors.verbOchre.opacity(0.10)))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(card.german)
                        .font(DS.FontStyle.bodyMedium)
                        .foregroundStyle(DS.Colors.primaryText)
                    Text("\(card.chinese) · \(card.english)")
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.secondaryText)
                        .lineLimit(1)
                }

                Spacer()

                Text(card.fsrs.state.labelZH)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(card.fsrs.isMastered ? DS.Colors.good : DS.Colors.tertiaryText)
                LevelBadge(level: card.level)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? DS.Colors.accentSoft : DS.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(isSelected ? DS.Colors.accent.opacity(0.35) : DS.Colors.hairline, lineWidth: 0.75)
            )
        }
        .buttonStyle(.plain)
    }

    private var detailInspector: some View {
        ScrollView {
            if let card = selectedCard {
                VStack(alignment: .leading, spacing: DS.Spacing.md) {
                    HStack {
                        LevelBadge(level: card.level)
                        if card.gender != .none {
                            GenderPill(gender: card.gender, compact: true)
                        }
                        Spacer()
                        Button {
                            editingCard = card
                        } label: {
                            Label("编辑", systemImage: "pencil")
                                .font(DS.FontStyle.captionMedium)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(card.displayHeadword)
                            .font(DS.FontStyle.hero)
                            .foregroundStyle(DS.Colors.primaryText)
                        if !card.plural.isEmpty {
                            Text("复数：\(card.plural)")
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                        if !card.ipa.isEmpty {
                            Text(card.ipa)
                                .font(DS.FontStyle.mono)
                                .foregroundStyle(DS.Colors.tertiaryText)
                        }
                    }

                    HStack(spacing: 8) {
                        SpeakButton(text: card.displayHeadword, speech: state.speech, slow: state.settings.slowSpeechMode, label: "朗读")
                        SpeakButton(text: card.displayHeadword, speech: state.speech, slow: true, label: "慢速")
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 4) {
                        Text(card.chinese)
                            .font(DS.FontStyle.title)
                            .foregroundStyle(DS.Colors.primaryText)
                        Text(card.english)
                            .font(DS.FontStyle.body)
                            .foregroundStyle(DS.Colors.secondaryText)
                    }

                    if !card.exampleDE.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .top) {
                                Text(card.exampleDE)
                                    .font(.system(size: 15, design: .serif))
                                    .foregroundStyle(DS.Colors.primaryText)
                                Spacer()
                                SpeakButton(text: card.exampleDE, speech: state.speech, slow: state.settings.slowSpeechMode)
                            }
                            if !card.exampleZH.isEmpty {
                                Text(card.exampleZH)
                                    .font(DS.FontStyle.caption)
                                    .foregroundStyle(DS.Colors.secondaryText)
                            }
                            if !card.exampleEN.isEmpty {
                                Text(card.exampleEN)
                                    .font(DS.FontStyle.caption)
                                    .foregroundStyle(card.exampleZH.isEmpty ? DS.Colors.secondaryText : DS.Colors.tertiaryText)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 10).fill(DS.Colors.surface))
                    }

                    if !card.grammarNote.isEmpty {
                        Text(card.grammarNote)
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.secondaryText)
                    }

                    Divider()

                    // FSRS diagnostics
                    VStack(alignment: .leading, spacing: 6) {
                        Text("FSRS-5 记忆参数")
                            .font(DS.FontStyle.captionMedium)
                            .foregroundStyle(DS.Colors.secondaryText)
                        HStack {
                            Text("状态：\(card.fsrs.state.labelZH)")
                            Spacer()
                            Text("复习次数：\(card.fsrs.reps)")
                        }
                        .font(DS.FontStyle.caption)
                        .foregroundStyle(DS.Colors.tertiaryText)
                        if card.fsrs.stability > 0 {
                            HStack {
                                Text(String(format: "稳定度 S = %.1f 天", card.fsrs.stability))
                                Spacer()
                                Text(String(format: "难度 D = %.1f", card.fsrs.difficulty))
                            }
                            .font(DS.FontStyle.mono)
                            .foregroundStyle(DS.Colors.tertiaryText)
                        }
                    }

                    if card.isCustom {
                        Button(role: .destructive) {
                            state.deleteCard(id: card.id)
                        } label: {
                            Label("删除这张自定义词卡", systemImage: "trash")
                                .font(DS.FontStyle.caption)
                        }
                        .buttonStyle(.borderless)
                        .padding(.top, 8)
                    }
                }
                .padding(DS.Spacing.lg)
            } else {
                Text("暂无匹配词卡")
                    .font(DS.FontStyle.body)
                    .foregroundStyle(DS.Colors.tertiaryText)
                    .padding(DS.Spacing.xl)
            }
        }
        .background(DS.Colors.subSurface)
    }
}
