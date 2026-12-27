import SwiftUI

/// Lightweight zero-WebView horizontal wrapping flow layout for interactive German word tokens.
public struct WordFlowLayout: Layout {
    public var spacing: CGFloat = 0
    public var lineSpacing: CGFloat = 9

    public init(spacing: CGFloat = 0, lineSpacing: CGFloat = 9) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 640
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += lineHeight + lineSpacing
                lineHeight = 0
            }
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + lineHeight)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                x = bounds.minX
                y += lineHeight + lineSpacing
                lineHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

public struct ReaderWorkspaceView: View {
    @Bindable public var state: AppState

    @State private var selectedPassageId: String = CurriculumReadings.defaultPassages.first?.id ?? ""
    @State private var selectedWordSurface: String? = nil
    @State private var selectedGloss: ReadingTokenGloss? = nil
    @State private var selectedSentenceDE: String = ""
    @State private var selectedSentenceZH: String = ""
    @State private var showImportSheet: Bool = false
    @State private var showInspector: Bool = true

    public init(state: AppState) {
        self.state = state
    }

    private var currentPassage: ReadingPassage? {
        state.allPassages.first(where: { $0.id == selectedPassageId }) ?? state.allPassages.first
    }

    public var body: some View {
        HStack(spacing: 0) {
            passageListColumn
                .frame(width: 215)
            Divider()

            if let passage = currentPassage {
                readingPaperColumn(passage: passage)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                if showInspector {
                    Divider()
                    wordInspectorColumn(passage: passage)
                        .frame(width: 252)
                }
            }
        }
        .background(DS.Colors.canvas)
        .sheet(isPresented: $showImportSheet) {
            ImportReadingSheet(state: state) { newId in
                selectedPassageId = newId
            }
        }
    }

    // MARK: - Left Passage Picker

    private var passageListColumn: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Lektüre · 分级阅读")
                    .font(DS.FontStyle.section)
                    .foregroundStyle(DS.Colors.primaryText)
                Spacer()
                Button {
                    showImportSheet = true
                } label: {
                    Image(systemName: "doc.badge.plus")
                        .font(.system(size: 13, weight: .medium))
                }
                .buttonStyle(.borderless)
                .help("粘贴或导入自定义德语文章")
            }
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.sm)
            .background(DS.Colors.subSurface)

            Divider()

            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(state.allPassages) { passage in
                        let isSelected = passage.id == currentPassage?.id
                        let isDone = state.completedReadingIds.contains(passage.id)
                        Button {
                            selectedPassageId = passage.id
                            selectedWordSurface = nil
                            selectedGloss = nil
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 6) {
                                    LevelBadge(level: passage.level)
                                    Text(passage.category)
                                        .font(DS.FontStyle.micro)
                                        .foregroundStyle(DS.Colors.tertiaryText)
                                    Spacer()
                                    if isDone {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 12))
                                            .foregroundStyle(DS.Colors.good)
                                    }
                                }
                                Text(passage.title)
                                    .font(DS.FontStyle.callout.weight(.medium))
                                    .foregroundStyle(DS.Colors.primaryText)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Text("约 \(passage.readingMinutes) 分钟 · \(passage.sentences.count) 句")
                                    .font(.system(size: 11))
                                    .foregroundStyle(DS.Colors.tertiaryText)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(isSelected ? DS.Colors.accentSoft : Color.clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(isSelected ? DS.Colors.accent.opacity(0.3) : Color.clear, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(DS.Spacing.sm)
            }
        }
        .background(DS.Colors.subSurface)
    }

    // MARK: - Center Editorial Reading Canvas

    private func readingPaperColumn(passage: ReadingPassage) -> some View {
        VStack(spacing: 0) {
            // Reader controls toolbar
            HStack(spacing: DS.Spacing.sm) {
                SpeakButton(
                    text: passage.fullGermanText,
                    speech: state.speech,
                    slow: state.settings.slowSpeechMode,
                    label: "全文朗读"
                )

                Toggle("词性着色", isOn: $state.settings.showGenderTintInReader)
                    .toggleStyle(.checkbox)
                    .font(DS.FontStyle.caption)
                    .fixedSize(horizontal: true, vertical: false)
                    .onChange(of: state.settings.showGenderTintInReader) { _, _ in state.persist() }

                Toggle("双语对照", isOn: $state.settings.showParallelTranslationInReader)
                    .toggleStyle(.checkbox)
                    .font(DS.FontStyle.caption)
                    .fixedSize(horizontal: true, vertical: false)
                    .onChange(of: state.settings.showParallelTranslationInReader) { _, _ in state.persist() }

                Spacer(minLength: 8)

                let isDone = state.completedReadingIds.contains(passage.id)
                Button {
                    state.toggleReadingCompleted(id: passage.id)
                } label: {
                    Label(isDone ? "已读" : "标为已读", systemImage: isDone ? "checkmark.circle.fill" : "circle")
                        .font(DS.FontStyle.captionMedium)
                        .lineLimit(1)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .fixedSize(horizontal: true, vertical: false)

                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        showInspector.toggle()
                    }
                } label: {
                    Image(systemName: "sidebar.right")
                        .font(.system(size: 13))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("显示或隐藏右侧查词面板")
            }
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.sm)
            .background(DS.Colors.subSurface)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                    // Editorial header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            LevelBadge(level: passage.level)
                            Text(passage.category)
                                .font(DS.FontStyle.captionMedium)
                                .foregroundStyle(DS.Colors.secondaryText)
                            Text("·")
                                .foregroundStyle(DS.Colors.tertiaryText)
                            Text("点击文中任意德语单词即时查词、发音并加入 FSRS")
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.tertiaryText)
                        }

                        Text(passage.title)
                            .font(DS.FontStyle.readerTitle)
                            .foregroundStyle(DS.Colors.primaryText)

                        Text(passage.subtitle)
                            .font(DS.FontStyle.body)
                            .foregroundStyle(DS.Colors.secondaryText)
                    }

                    Divider()

                    // Interactive sentences (LazyVStack for lean memory)
                    LazyVStack(alignment: .leading, spacing: DS.Spacing.lg) {
                        ForEach(passage.sentences) { sentence in
                            sentenceBlock(sentence: sentence, passage: passage)
                        }
                    }
                }
                .frame(maxWidth: 680, alignment: .leading)
                .padding(.horizontal, DS.Spacing.xl)
                .padding(.vertical, DS.Spacing.xl)
                .frame(maxWidth: .infinity)
            }
        }
        .background(DS.Colors.surface)
    }

    private func sentenceBlock(sentence: ReadingSentence, passage: ReadingPassage) -> some View {
        let tokens = GermanAnalyzer.tokenize(sentence.german, prefix: sentence.id)

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                WordFlowLayout(spacing: 0, lineSpacing: 8) {
                    ForEach(tokens) { token in
                        if token.isWord {
                            wordButton(token: token, sentence: sentence, passage: passage)
                        } else {
                            Text(token.rawText)
                                .font(DS.FontStyle.readerBody)
                                .foregroundStyle(DS.Colors.primaryText)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                SpeakButton(
                    text: sentence.german,
                    speech: state.speech,
                    slow: state.settings.slowSpeechMode
                )
                .padding(.top, 2)
            }

            if state.settings.showParallelTranslationInReader {
                VStack(alignment: .leading, spacing: 2) {
                    Text(sentence.chinese)
                        .font(DS.FontStyle.callout)
                        .foregroundStyle(DS.Colors.secondaryText)
                    if !sentence.english.isEmpty {
                        Text(sentence.english)
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.tertiaryText)
                    }
                }
                .padding(.leading, 12)
                .overlay(
                    Rectangle()
                        .fill(DS.Colors.hairlineStrong)
                        .frame(width: 2),
                    alignment: .leading
                )
            }
        }
    }

    private func wordButton(token: GermanTextToken, sentence: ReadingSentence, passage: ReadingPassage) -> some View {
        let matched = GermanAnalyzer.lookupWordIndexed(
            token.cleanWord,
            inPassageGlosses: passage.glosses,
            cardIndex: state.cardLookupIndex,
            cards: state.cards
        )
        let isSelected = selectedWordSurface?.lowercased() == token.cleanWord.lowercased()
        let tintColor: Color? = {
            guard state.settings.showGenderTintInReader,
                  let gloss = matched,
                  gloss.partOfSpeech == .noun,
                  gloss.gender != .none else { return nil }
            return DS.Colors.forGender(gloss.gender)
        }()

        return Button {
            selectedWordSurface = token.cleanWord
            selectedGloss = matched
            selectedSentenceDE = sentence.german
            selectedSentenceZH = sentence.chinese
            showInspector = true
            let spoken = matched.map { $0.gender.article.isEmpty ? $0.lemma : "\($0.gender.article) \($0.lemma)" } ?? token.cleanWord
            state.speech.speak(spoken, slow: state.settings.slowSpeechMode)
        } label: {
            Text(token.rawText)
                .font(DS.FontStyle.readerBody)
                .foregroundStyle(tintColor ?? DS.Colors.primaryText)
                .padding(.horizontal, 1.5)
                .background(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(
                            isSelected
                                ? DS.Colors.accentSoft
                                : (tintColor != nil ? tintColor!.opacity(0.07) : Color.clear)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Right Word Inspector

    private func wordInspectorColumn(passage: ReadingPassage) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("词典检查器")
                    .font(DS.FontStyle.section)
                    .foregroundStyle(DS.Colors.primaryText)
                Spacer()
                Text("Inspector")
                    .font(DS.FontStyle.micro)
                    .foregroundStyle(DS.Colors.tertiaryText)
            }
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.sm)
            .background(DS.Colors.subSurface)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.md) {
                    if let surface = selectedWordSurface {
                        if let gloss = selectedGloss {
                            matchedGlossInspector(surface: surface, gloss: gloss)
                        } else {
                            unknownWordInspector(surface: surface)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            Image(systemName: "hand.tap")
                                .font(.system(size: 24, weight: .light))
                                .foregroundStyle(DS.Colors.tertiaryText)
                            Text("点击文中任意德语单词")
                                .font(DS.FontStyle.bodyMedium)
                                .foregroundStyle(DS.Colors.primaryText)
                            Text("选中后将在这里显示词性（der/die/das）、复数、音标、中英释义、语法提示，并支持朗读和一键加入 FSRS 复习队列。")
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.secondaryText)
                        }
                        .padding(.top, 12)
                    }

                    if !passage.glosses.isEmpty {
                        Divider()
                            .padding(.top, 8)
                        Text("本篇重点词汇 (\(passage.glosses.count))")
                            .font(DS.FontStyle.captionMedium)
                            .foregroundStyle(DS.Colors.secondaryText)

                        ForEach(passage.glosses) { gloss in
                            Button {
                                selectedWordSurface = gloss.surface
                                selectedGloss = gloss
                                state.speech.speak(gloss.gender.article.isEmpty ? gloss.lemma : "\(gloss.gender.article) \(gloss.lemma)", slow: state.settings.slowSpeechMode)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(gloss.gender.article.isEmpty ? gloss.lemma : "\(gloss.gender.article) \(gloss.lemma)")
                                            .font(DS.FontStyle.callout.weight(.medium))
                                            .foregroundStyle(gloss.gender != .none ? DS.Colors.forGender(gloss.gender) : DS.Colors.primaryText)
                                        Text(gloss.chinese)
                                            .font(DS.FontStyle.caption)
                                            .foregroundStyle(DS.Colors.secondaryText)
                                    }
                                    Spacer()
                                    Image(systemName: "speaker.wave.1")
                                        .font(.system(size: 11))
                                        .foregroundStyle(DS.Colors.tertiaryText)
                                }
                                .padding(.vertical, 5)
                                .padding(.horizontal, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(selectedGloss?.id == gloss.id ? DS.Colors.accentSoft : Color.clear)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(DS.Spacing.md)
            }
        }
        .background(DS.Colors.subSurface)
    }

    private func matchedGlossInspector(surface: String, gloss: ReadingTokenGloss) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                if gloss.gender != .none {
                    GenderPill(gender: gloss.gender)
                }
                Text(gloss.gender.article.isEmpty ? gloss.lemma : "\(gloss.gender.article) \(gloss.lemma)")
                    .font(DS.FontStyle.title)
                    .foregroundStyle(DS.Colors.primaryText)

                HStack(spacing: 8) {
                    Text(gloss.partOfSpeech.labelZH)
                        .font(DS.FontStyle.micro)
                        .foregroundStyle(DS.Colors.secondaryText)
                    if !gloss.plural.isEmpty {
                        Text("Pl. \(gloss.plural)")
                            .font(DS.FontStyle.caption)
                            .foregroundStyle(DS.Colors.secondaryText)
                    }
                }

                if !gloss.ipa.isEmpty {
                    Text(gloss.ipa)
                        .font(DS.FontStyle.mono)
                        .foregroundStyle(DS.Colors.tertiaryText)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                Text(gloss.chinese)
                    .font(DS.FontStyle.section)
                    .foregroundStyle(DS.Colors.primaryText)
                Text(gloss.english)
                    .font(DS.FontStyle.callout)
                    .foregroundStyle(DS.Colors.secondaryText)
            }

            if !gloss.grammarNote.isEmpty {
                Text(gloss.grammarNote)
                    .font(DS.FontStyle.caption)
                    .foregroundStyle(DS.Colors.secondaryText)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(DS.Colors.surface))
            }

            HStack(spacing: 8) {
                SpeakButton(
                    text: gloss.gender.article.isEmpty ? gloss.lemma : "\(gloss.gender.article) \(gloss.lemma)",
                    speech: state.speech,
                    slow: state.settings.slowSpeechMode,
                    label: "发音"
                )

                Button {
                    state.mineGlossToVocabulary(
                        gloss,
                        exampleDE: selectedSentenceDE,
                        exampleZH: selectedSentenceZH
                    )
                } label: {
                    Label("加入 FSRS", systemImage: "plus.circle.fill")
                        .font(DS.FontStyle.captionMedium)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(DS.Colors.accent))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func unknownWordInspector(surface: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(surface)
                .font(DS.FontStyle.title)
                .foregroundStyle(DS.Colors.primaryText)
            Text("本地离线核心词典暂未收录该词形，你可以直接听德语发音，或一键创建为你的自定义 FSRS 词卡。")
                .font(DS.FontStyle.caption)
                .foregroundStyle(DS.Colors.secondaryText)

            HStack(spacing: 8) {
                SpeakButton(text: surface, speech: state.speech, slow: state.settings.slowSpeechMode, label: "朗读")
                Button {
                    state.newCardInitialGerman = surface
                    state.showNewCardSheet = true
                } label: {
                    Label("建为新词卡", systemImage: "plus")
                        .font(DS.FontStyle.captionMedium)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
    }
}

private struct ImportReadingSheet: View {
    @Bindable var state: AppState
    let onCreated: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var level: CEFRLevel = .a2
    @State private var bodyText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("导入自定义德语阅读文章")
                .font(DS.FontStyle.title)
            Text("粘贴德语新闻、邮件或书摘，Lernraum 会自动分句并启用点击查词、词性着色与离线朗读。")
                .font(DS.FontStyle.caption)
                .foregroundStyle(DS.Colors.secondaryText)

            HStack {
                TextField("文章标题（例如：Spiegel 短评）", text: $title)
                    .textFieldStyle(.roundedBorder)
                Picker("等级", selection: $level) {
                    ForEach(CEFRLevel.allCases) { lv in
                        Text(lv.rawValue).tag(lv)
                    }
                }
                .frame(width: 90)
            }

            TextEditor(text: $bodyText)
                .font(.system(size: 14))
                .frame(minHeight: 190)
                .padding(6)
                .background(RoundedRectangle(cornerRadius: 8).strokeBorder(DS.Colors.hairlineStrong))

            HStack {
                Spacer()
                Button("取消") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("导入并阅读") {
                    state.addCustomPassage(title: title, rawGermanText: bodyText, level: level)
                    if let first = state.customPassages.first {
                        onCreated(first.id)
                    }
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(DS.Spacing.lg)
        .frame(width: 540)
    }
}
