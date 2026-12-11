//
//  MacSCPApp.swift
//  macSCP
//
//  Main application entry point
//

import SwiftUI
import SwiftData
import Sparkle

@main
struct MacSCPApp: App {
    @StateObject private var container = DependencyContainer.shared

    private let updaterController: SPUStandardUpdaterController
    @StateObject private var checkForUpdatesViewModel: CheckForUpdatesViewModel

    init() {
        AnalyticsService.initialize()
        AppLockManager.shared.lockIfNeeded()
        LocalBookmarkService.shared.restoreAccess()

        let controller = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
        self.updaterController = controller
        self._checkForUpdatesViewModel = StateObject(
            wrappedValue: CheckForUpdatesViewModel(updater: controller.updater)
        )
    }

    var body: some Scene {
        // Main Window - Dual-Pane Commander View (Transmit 5 style)
        WindowGroup {
            CommanderWorkspaceView(container: container)
                .appLockOverlay()
        }
        .modelContainer(container.modelContainer)
        .defaultSize(WindowSize.commander)
        .commands {
            CommandGroup(after: .appInfo) {
                CheckForUpdatesView(viewModel: checkForUpdatesViewModel)
            }

            appCommands
        }

        // File Browser Window
        WindowGroup(id: WindowID.fileBrowser, for: String.self) { $windowId in
            if let windowId = windowId {
                FileBrowserWindow(windowId: windowId)
                    .appLockOverlay()
            }
        }
        .modelContainer(container.modelContainer)
        .defaultSize(WindowSize.fileBrowser)
        .commands {
            appCommands
        }

        // File Editor Window
        WindowGroup(id: WindowID.fileEditor, for: String.self) { $windowId in
            if let windowId = windowId {
                FileEditorWindow(windowId: windowId)
                    .appLockOverlay()
            }
        }
        .modelContainer(container.modelContainer)
        .defaultSize(WindowSize.fileEditor)

        // Integrated SSH Terminal Window
        WindowGroup(id: WindowID.terminal, for: String.self) { $windowId in
            if let windowId = windowId {
                TerminalWindow(windowId: windowId)
                    .appLockOverlay()
            }
        }
        .defaultSize(WindowSize.terminal)

        // File Info Window
        WindowGroup(id: WindowID.fileInfo, for: String.self) { $windowId in
            if let windowId = windowId {
                FileInfoWindow(windowId: windowId)
                    .appLockOverlay()
            }
        }
        .modelContainer(container.modelContainer)
        .defaultSize(WindowSize.fileInfo)
        .windowResizability(.contentSize)


        // Settings Window (Cmd+,)
        Settings {
            SettingsView()
                .appLockOverlay()
        }
    }

    // MARK: - Commands
    @CommandsBuilder
    private var appCommands: some Commands {
        NewItemCommands()
        RefreshCommands()
        HiddenFilesCommands()

        CommandGroup(replacing: .help) {
            Button("Report a Bug…") {
                if let url = URL(string: "https://github.com/native-macos-apps/macSCP/issues") {
                    NSWorkspace.shared.open(url)
                }
            }
        }
    }
}

private struct NewItemCommands: Commands {
    @FocusedValue(\.openNewConnection) private var openNewConnection
    @FocusedValue(\.openNewFolder) private var openNewFolder

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Connection") {
                openNewConnection?()
            }
            .keyboardShortcut("n", modifiers: .command)
            .disabled(openNewConnection == nil)

            Button("New Folder") {
                if !AppLockManager.shared.isLocked { openNewFolder?() }
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
            .disabled(openNewFolder == nil || AppLockManager.shared.isLocked)
        }
    }
}

private struct RefreshCommands: Commands {
    @FocusedValue(\.refreshBrowser) private var refreshBrowser

    var body: some Commands {
        CommandGroup(after: .toolbar) {
            Button("Refresh") {
                if !AppLockManager.shared.isLocked { refreshBrowser?() }
            }
            .keyboardShortcut("r", modifiers: .command)
            .disabled(refreshBrowser == nil || AppLockManager.shared.isLocked)
        }
    }
}

private struct HiddenFilesCommands: Commands {
    @FocusedValue(FileBrowserViewModel.self) private var browser

    var body: some Commands {
        CommandGroup(after: .toolbar) {
            Button(browser?.showHiddenFiles == true ? "Hide Hidden Files" : "Show Hidden Files") {
                if !AppLockManager.shared.isLocked { browser?.showHiddenFiles.toggle() }
            }
            .keyboardShortcut(".", modifiers: [.command, .shift])
            .disabled(browser == nil || AppLockManager.shared.isLocked)
        }
    }
}
