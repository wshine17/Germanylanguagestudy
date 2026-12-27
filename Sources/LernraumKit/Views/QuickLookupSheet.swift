import AppKit
import SwiftUI
import UniformTypeIdentifiers

// MARK: - ⌘K Quick Dictionary & Gender Rule Lookup Sheet

public struct QuickLookupSheet: View {
    @Bindable public var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var query: String

    public init(state: AppState, initialQuery: String = "") {
        self.state = state
        self._query = State(initialValue: initialQuery)
    }

    private var matchingCards: [VocabCard] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return Array(state.cards.prefix(8)) }
        var results: [VocabCard] = []
        results.reserveCapacity(14)
        // Prioritize exact headword hits first
        for card in state.cards where card.german.caseInsensitiveCompare(q) == .orderedSame {
            results.append(card)
            if results.count >= 14 { return results }
        }
        for card in state.cards where card.matches(query: q) {
            if !results.contains(where: { $0.id == card.id }) {
                results.append(card)
                if results.count >= 14 { break }
            }
        }
        return results
    }

    private var matchingVerbs: [VerbEntry] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        return Array(CurriculumGrammar.verbs.filter {
            $0.infinitive.lowercased().contains(q) || $0.chinese.lowercased().contains(q)
        }.prefix(5))
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(DS.Colors.secondaryText)
                TextField("输入德语单词、动词或中文释义...", text: $query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 16))
                if !query.isEmpty {
                    SpeakButton(text: query, speech: state.speech, slow: state.settings.slowSpeechMode)
                }
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(DS.Spacing.md)
            .background(DS.Colors.subSurface)

            Divider()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    if !matchingCards.isEmpty {
                        Text("词库匹配")
                            .font(DS.FontStyle.captionMedium)
                            .foregroundStyle(DS.Colors.tertiaryText)
                        ForEach(matchingCards) { card in
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(card.displayHeadword)
                                            .font(DS.FontStyle.bodyMedium)
                                            .foregroundStyle(card.gender != .none ? DS.Colors.forGender(card.gender) : DS.Colors.primaryText)
                                        if !card.plural.isEmpty {
                                            Text("(\(card.plural))")
                                                .font(DS.FontStyle.caption)
                                                .foregroundStyle(DS.Colors.tertiaryText)
                                        }
                                        LevelBadge(level: card.level)
                                    }
                                    Text("\(card.chinese) · \(card.english)")
                                        .font(DS.FontStyle.caption)
                                        .foregroundStyle(DS.Colors.secondaryText)
                                }
                                Spacer()
                                SpeakButton(text: card.displayHeadword, speech: state.speech, slow: state.settings.slowSpeechMode)
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(DS.Colors.surface))
                        }
                    }

                    if !matchingVerbs.isEmpty {
                        Text("动词变位匹配")
                            .font(DS.FontStyle.captionMedium)
                            .foregroundStyle(DS.Colors.tertiaryText)
                            .padding(.top, 4)
                        ForEach(matchingVerbs) { verb in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(verb.infinitive) — \(verb.chinese)")
                                        .font(DS.FontStyle.bodyMedium)
                                    Text("Präsens: \(verb.praesens.erSieEs) · Präteritum: \(verb.praeteritum.erSieEs) · Perfekt: \(verb.perfektDisplay)")
                                        .font(DS.FontStyle.caption)
                                        .foregroundStyle(DS.Colors.secondaryText)
                                }
                                Spacer()
                                SpeakButton(text: verb.infinitive, speech: state.speech, slow: state.settings.slowSpeechMode)
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(DS.Colors.surface))
                        }
                    }

                    if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Divider()
                        HStack {
                            Text("想把「\(query)」收入个人复习队列？")
                                .font(DS.FontStyle.callout)
                                .foregroundStyle(DS.Colors.secondaryText)
                            Spacer()
                            Button("创建为新词卡") {
                                let captured = query
                                dismiss()
                                state.newCardInitialGerman = captured
                                state.showNewCardSheet = true
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                }
                .padding(DS.Spacing.md)
            }
        }
        .background(DS.Colors.canvas)
        .frame(width: 580, height: 460)
    }
}

// MARK: - ⌘N Card Editor Sheet

public struct CardEditorSheet: View {
    @Bindable public var state: AppState
    @Environment(\.dismiss) private var dismiss

    private let existingCard: VocabCard?
    @State private var german: String
    @State private var gender: GermanGender
    @State private var plural: String
    @State private var pos: PartOfSpeech
    @State private var chinese: String
    @State private var english: String
    @State private var exampleDE: String
    @State private var exampleZH: String
    @State private var grammarNote: String
    @State private var level: CEFRLevel
    @State private var deckId: String

    public init(state: AppState, existingCard: VocabCard? = nil, initialGerman: String = "") {
        self.state = state
        self.existingCard = existingCard
        self._german = State(initialValue: existingCard?.german ?? initialGerman)
        self._gender = State(initialValue: existingCard?.gender ?? .masculine)
        self._plural = State(initialValue: existingCard?.plural ?? "")
        self._pos = State(initialValue: existingCard?.partOfSpeech ?? .noun)
        self._chinese = State(initialValue: existingCard?.chinese ?? "")
        self._english = State(initialValue: existingCard?.english ?? "")
        self._exampleDE = State(initialValue: existingCard?.exampleDE ?? "")
        self._exampleZH = State(initialValue: existingCard?.exampleZH ?? "")
        self._grammarNote = State(initialValue: existingCard?.grammarNote ?? "")
        self._level = State(initialValue: existingCard?.level ?? .a2)
        self._deckId = State(initialValue: existingCard?.deckId ?? state.decks.first?.id ?? "alltag")
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text(existingCard == nil ? "新建德语词卡" : "编辑德语词卡")
                .font(DS.FontStyle.title)

            Form {
                HStack {
                    TextField("德语原词（如 Wohnung / verstehen）", text: $german)
                    ForEach(["ä", "ö", "ü", "ß"], id: \.self) { ch in
                        Button(ch) { german.append(ch) }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                    }
                }

                Picker("词类", selection: $pos) {
                    ForEach(PartOfSpeech.allCases) { p in
                        Text("\(p.labelZH) (\(p.rawValue))").tag(p)
                    }
                }

                if pos == .noun {
                    Picker("名词词性", selection: $gender) {
                        Text("der · 阳性").tag(GermanGender.masculine)
                        Text("die · 阴性").tag(GermanGender.feminine)
                        Text("das · 中性").tag(GermanGender.neuter)
                        Text("die · 复数").tag(GermanGender.plural)
                    }
                    .pickerStyle(.segmented)

                    TextField("复数形式（如 die Wohnungen）", text: $plural)
                }

                TextField("中文释义", text: $chinese)
                TextField("英文释义（可选）", text: $english)
                TextField("德语例句（可选）", text: $exampleDE)
                TextField("例句中文翻译（可选）", text: $exampleZH)
                TextField("语法/记忆提示（可选）", text: $grammarNote)

                HStack {
                    Picker("等级", selection: $level) {
                        ForEach(CEFRLevel.allCases) { lv in Text(lv.rawValue).tag(lv) }
                    }
                    Picker("所属词组", selection: $deckId) {
                        ForEach(state.decks) { deck in Text(deck.name).tag(deck.id) }
                    }
                }
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("取消") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("保存词卡") {
                    let targetDeck = existingCard?.deckId ?? deckId
                    let card = VocabCard(
                        id: existingCard?.id ?? "custom_\(UUID().uuidString.prefix(8))",
                        deckId: targetDeck,
                        german: german.trimmingCharacters(in: .whitespacesAndNewlines),
                        gender: pos == .noun ? gender : .none,
                        plural: pos == .noun ? plural : "",
                        partOfSpeech: pos,
                        ipa: existingCard?.ipa ?? "",
                        chinese: chinese.trimmingCharacters(in: .whitespacesAndNewlines),
                        english: english.trimmingCharacters(in: .whitespacesAndNewlines),
                        exampleDE: exampleDE.trimmingCharacters(in: .whitespacesAndNewlines),
                        exampleZH: exampleZH.trimmingCharacters(in: .whitespacesAndNewlines),
                        exampleEN: existingCard?.exampleEN ?? "",
                        grammarNote: grammarNote.trimmingCharacters(in: .whitespacesAndNewlines),
                        level: level,
                        tags: existingCard?.tags ?? ["自建"],
                        fsrs: existingCard?.fsrs ?? FSRSProgress(),
                        isCustom: existingCard?.isCustom ?? true,
                        createdAt: existingCard?.createdAt ?? Date()
                    )
                    state.addOrUpdateCard(card)
                    state.showToast("已保存词卡：\(card.displayHeadword)")
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(german.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || chinese.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(DS.Spacing.lg)
        .frame(width: 540)
    }
}

// MARK: - ⌘, Settings & Backup Sheet

public struct SettingsSheetView: View {
    @Bindable public var state: AppState
    @Environment(\.dismiss) private var dismiss

    public init(state: AppState) {
        self.state = state
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Text("Lernraum 设置与数据管理")
                    .font(DS.FontStyle.title)
                Spacer()
                Button("完成") {
                    state.persist()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.cancelAction)
            }

            Form {
                Section("外观与阅读") {
                    Picker("界面外观", selection: $state.settings.preferredAppearance) {
                        ForEach(AppearancePreference.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("FSRS-5 记忆调度与语音") {
                    Stepper("每日自动刷新新词：\(state.settings.dailyNewLimit) 张", value: $state.settings.dailyNewLimit, in: 5...100, step: 5)
                    Stepper("每日复习目标：\(state.settings.dailyReviewGoal) 次", value: $state.settings.dailyReviewGoal, in: 10...150, step: 5)
                    HStack {
                        Text("目标记忆保留率：\(Int((state.settings.desiredRetention * 100).rounded()))%")
                        Slider(value: $state.settings.desiredRetention, in: 0.80...0.95, step: 0.01)
                    }
                    Toggle("翻面时自动德语朗读", isOn: $state.settings.autoSpeakOnReveal)
                    Toggle("默认启用慢速精听朗读 (0.72×)", isOn: $state.settings.slowSpeechMode)
                }

                Section("本地透明数据与导出（零云端锁定）") {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("本地数据目录")
                                .font(DS.FontStyle.callout)
                            Text(state.storage.baseDirectory.path)
                                .font(DS.FontStyle.caption)
                                .foregroundStyle(DS.Colors.tertiaryText)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        Spacer()
                        Button("在访达中显示") {
                            NSWorkspace.shared.activateFileViewerSelecting([state.storage.baseDirectory])
                        }
                    }

                    HStack(spacing: 10) {
                        Button("导出 JSON 备份") { exportJSON() }
                        Button("导出 Anki TSV") { exportAnkiTSV() }
                        Button("导入 JSON 备份") { importJSON() }
                    }
                }
            }
            .formStyle(.grouped)
            .onChange(of: state.settings) { _, _ in
                state.persist()
            }
        }
        .padding(DS.Spacing.lg)
        .frame(width: 540, height: 500)
    }

    private func exportJSON() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "Lernraum-Progress-\(StorageService.dateKey()).json"
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try state.storage.exportProgressJSONData(from: state.buildProgressSnapshot())
                try data.write(to: url, options: [.atomic])
                state.showToast("已导出轻量学习进度 JSON 备份")
            } catch {
                state.showToast("导出失败：\(error.localizedDescription)")
            }
        }
    }

    private func exportAnkiTSV() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.tabSeparatedText, .plainText]
        panel.nameFieldStringValue = "Lernraum-Anki-\(StorageService.dateKey()).tsv"
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let tsv = state.storage.exportAnkiTSV(cards: state.cards)
                try tsv.write(to: url, atomically: true, encoding: .utf8)
                state.showToast("已导出 \(state.cards.count) 词 Anki 兼容 TSV")
            } catch {
                state.showToast("导出失败：\(error.localizedDescription)")
            }
        }
    }

    private func importJSON() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.canChooseDirectories = false
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try Data(contentsOf: url)
                let updated = try state.importProgressJSON(from: data)
                state.showToast("导入成功，合并 \(updated) 条学习记录")
            } catch {
                state.showToast("导入失败：\(error.localizedDescription)")
            }
        }
    }
}
