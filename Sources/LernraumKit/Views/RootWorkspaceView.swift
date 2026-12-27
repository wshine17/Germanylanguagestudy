import SwiftUI

public struct RootWorkspaceView: View {
    @Bindable public var state: AppState
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    public init(state: AppState) {
        self.state = state
    }

    public var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            sidebarContent
                .navigationSplitViewColumnWidth(min: 215, ideal: 235, max: 270)
        } detail: {
            ZStack(alignment: .bottom) {
                detailContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(DS.Colors.canvas)

                if let toast = state.statusToast {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(DS.Colors.good)
                        Text(toast)
                            .font(DS.FontStyle.callout)
                            .foregroundStyle(DS.Colors.primaryText)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(.regularMaterial, in: Capsule(style: .continuous))
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(DS.Colors.hairlineStrong, lineWidth: 0.75)
                    )
                    .shadow(color: .black.opacity(0.10), radius: 12, x: 0, y: 4)
                    .padding(.bottom, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.snappy(duration: 0.22), value: state.statusToast)
        }
        .navigationSplitViewStyle(.balanced)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    state.settings.slowSpeechMode.toggle()
                    state.persist()
                    state.showToast(state.settings.slowSpeechMode ? "已切换慢速德语朗读 (0.72×)" : "已切换标准德语朗读 (1.0×)")
                } label: {
                    Label(
                        state.settings.slowSpeechMode ? "慢速朗读" : "标准语速",
                        systemImage: state.settings.slowSpeechMode ? "tortoise" : "speaker.wave.2"
                    )
                }
                .help("切换德语朗读语速（正常 / 慢速精听）")

                Button {
                    state.quickLookupInitialQuery = ""
                    state.showQuickLookup = true
                } label: {
                    Label("快速查词", systemImage: "magnifyingglass")
                }
                .help("全局德语速查与词性规则查询 (⌘K)")

                Button {
                    state.newCardInitialGerman = ""
                    state.showNewCardSheet = true
                } label: {
                    Label("新建词卡", systemImage: "plus")
                }
                .help("创建自定义德语词卡 (⌘N)")

                Button {
                    state.showSettingsSheet = true
                } label: {
                    Label("设置", systemImage: "slider.horizontal.3")
                }
                .help("学习目标、外观与备份设置 (⌘,)")
            }
        }
        .sheet(isPresented: $state.showQuickLookup) {
            QuickLookupSheet(state: state, initialQuery: state.quickLookupInitialQuery)
        }
        .sheet(isPresented: $state.showNewCardSheet) {
            CardEditorSheet(state: state, initialGerman: state.newCardInitialGerman)
        }
        .sheet(isPresented: $state.showSettingsSheet) {
            SettingsSheetView(state: state)
        }
        .preferredColorScheme(preferredColorScheme)
    }

    private var preferredColorScheme: ColorScheme? {
        switch state.settings.preferredAppearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    // MARK: - Sidebar

    private var sidebarSelectionBinding: Binding<SidebarDestination?> {
        Binding(
            get: { state.selectedDestination },
            set: { if let next = $0 { state.selectedDestination = next } }
        )
    }

    private var sidebarContent: some View {
        List(selection: sidebarSelectionBinding) {
            Section("学习") {
                sidebarRow(
                    title: "今日概览",
                    subtitleDE: "Heute",
                    icon: "sun.max",
                    destination: .today
                )
                sidebarRow(
                    title: "新手导师课",
                    subtitleDE: "Start A0 · 指南与时态",
                    icon: "graduationcap",
                    destination: .teacher
                )
                sidebarRow(
                    title: "闪卡复习",
                    subtitleDE: "Wiederholen",
                    icon: "rectangle.stack",
                    badgeCount: state.dueCount(),
                    destination: .review
                )
                sidebarRow(
                    title: "词性快训",
                    subtitleDE: "Der · Die · Das",
                    icon: "tag",
                    destination: .genderTrainer
                )
            }

            Section("沉浸与体系") {
                sidebarRow(
                    title: "分级阅读",
                    subtitleDE: "Lektüre",
                    icon: "book.pages",
                    destination: .reader
                )
                sidebarRow(
                    title: "动词变位",
                    subtitleDE: "Konjugation",
                    icon: "arrow.triangle.branch",
                    destination: .verbLab
                )
                sidebarRow(
                    title: "语法手册",
                    subtitleDE: "Grammatik",
                    icon: "text.book.closed",
                    destination: .grammar
                )
            }

            Section("词库") {
                sidebarRow(
                    title: "全部词汇",
                    subtitleDE: "\(state.cards.count) 词",
                    icon: "character.book.closed",
                    destination: .vocabulary
                )

                ForEach(state.decks) { deck in
                    let due = state.dueCount(forDeckId: deck.id)
                    let isSelected = state.selectedDestination == .deck(deck.id)
                    NavigationLink(value: SidebarDestination.deck(deck.id)) {
                        HStack(spacing: 9) {
                            Image(systemName: deck.symbolName)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(isSelected ? .white : DS.Colors.forLevel(deck.level))
                                .frame(width: 18)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(deck.name)
                                    .font(DS.FontStyle.callout)
                                    .lineLimit(1)
                                Text(deck.germanTitle)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 4)
                            if due > 0 {
                                Text("\(due)")
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundStyle(isSelected ? Color.white : DS.Colors.secondaryText)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 1.5)
                                    .background(Capsule().fill(isSelected ? Color.white.opacity(0.24) : DS.Colors.hairline))
                            }
                        }
                        .padding(.vertical, 1.5)
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Lernraum")
    }

    private func sidebarRow(
        title: String,
        subtitleDE: String,
        icon: String,
        badgeCount: Int = 0,
        destination: SidebarDestination
    ) -> some View {
        let isSelected = state.selectedDestination == destination
        return NavigationLink(value: destination) {
            HStack(spacing: 9) {
                Image(systemName: icon)
                    .font(.system(size: 13.5, weight: .medium))
                    .frame(width: 18)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(DS.FontStyle.callout)
                    Text(subtitleDE)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 4)
                if badgeCount > 0 {
                    Text("\(badgeCount)")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 1.5)
                        .background(Capsule().fill(isSelected ? Color.white.opacity(0.26) : DS.Colors.accent))
                }
            }
            .padding(.vertical, 2)
        }
    }

    @ViewBuilder
    private var detailContent: some View {
        switch state.selectedDestination {
        case .today:
            TodayDashboardView(state: state)
        case .teacher:
            TeacherStudioView(state: state)
        case .review:
            FlashcardReviewView(state: state)
        case .genderTrainer:
            GenderTrainerView(state: state)
        case .reader:
            ReaderWorkspaceView(state: state)
        case .verbLab:
            VerbLabView(state: state)
        case .grammar:
            GrammarStudioView(state: state)
        case .vocabulary:
            VocabularyLibraryView(state: state, lockedDeckId: nil)
        case .deck(let deckId):
            VocabularyLibraryView(state: state, lockedDeckId: deckId)
        }
    }
}
