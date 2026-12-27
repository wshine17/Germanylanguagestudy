import AppKit
import LernraumKit
import SwiftUI

@MainActor
final class LernraumAppDelegate: NSObject, NSApplicationDelegate {
    weak var state: AppState?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.servicesProvider = self
        NSUpdateDynamicServices()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    /// macOS NSServices handler (learned via REA analysis of Melingo.app).
    /// Allows users to right-click selected German text in Safari, Preview, or Mail -> Services -> Add to Lernraum.
    @objc func importSelectedGermanText(
        _ pboard: NSPasteboard,
        userData: String?,
        error: AutoreleasingUnsafeMutablePointer<NSString>
    ) {
        guard let text = pboard.string(forType: .string), !text.isEmpty else { return }
        NSApp.activate(ignoringOtherApps: true)
        state?.handleIncomingServiceText(text)
    }
}

@main
struct LernraumMainApp: App {
    @NSApplicationDelegateAdaptor(LernraumAppDelegate.self) private var appDelegate
    @State private var state = AppState()

    var body: some Scene {
        WindowGroup("Lernraum") {
            RootWorkspaceView(state: state)
                .frame(minWidth: 960, minHeight: 640)
                .onAppear {
                    appDelegate.state = state
                    if let tab = ProcessInfo.processInfo.environment["LERNRAUM_INITIAL_TAB"] {
                        switch tab {
                        case "today": state.selectedDestination = .today
                        case "teacher": state.selectedDestination = .teacher
                        case "review": state.selectedDestination = .review
                        case "gender": state.selectedDestination = .genderTrainer
                        case "reader": state.selectedDestination = .reader
                        case "verbs": state.selectedDestination = .verbLab
                        case "grammar": state.selectedDestination = .grammar
                        case "vocabulary": state.selectedDestination = .vocabulary
                        default: break
                        }
                    }
                }
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1180, height: 760)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("新建德语词卡") {
                    state.newCardInitialGerman = ""
                    state.showNewCardSheet = true
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("快速查词") {
                    state.quickLookupInitialQuery = ""
                    state.showQuickLookup = true
                }
                .keyboardShortcut("k", modifiers: .command)
            }

            CommandGroup(replacing: .appSettings) {
                Button("设置与备份...") {
                    state.showSettingsSheet = true
                }
                .keyboardShortcut(",", modifiers: .command)
            }

            CommandMenu("学习导航") {
                Button("新手导师课 (A0)") { state.selectedDestination = .teacher }
                    .keyboardShortcut("0", modifiers: .command)
                Button("今日概览") { state.selectedDestination = .today }
                    .keyboardShortcut("1", modifiers: .command)
                Button("开始闪卡复习") { state.startReview(deckId: nil) }
                    .keyboardShortcut("2", modifiers: .command)
                Button("Der · Die · Das 词性快训") { state.selectedDestination = .genderTrainer }
                    .keyboardShortcut("3", modifiers: .command)
                Button("Lektüre 分级阅读") { state.selectedDestination = .reader }
                    .keyboardShortcut("4", modifiers: .command)
                Button("Konjugation 动词变位") { state.selectedDestination = .verbLab }
                    .keyboardShortcut("5", modifiers: .command)
                Button("Grammatik 语法与四格") { state.selectedDestination = .grammar }
                    .keyboardShortcut("6", modifiers: .command)
                Button("全部词库") { state.selectedDestination = .vocabulary }
                    .keyboardShortcut("7", modifiers: .command)
            }
        }
    }
}
