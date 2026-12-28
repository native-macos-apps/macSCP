//
//  FileEditorWindow.swift
//  macSCP
//
//  Window wrapper for the file editor
//

import SwiftUI

struct FileEditorWindow: View {
    let windowId: String
    @State private var viewModel: FileEditorViewModel?
    @State private var attempt = 0
    @State private var connectionError: AppError?
    @State private var showMissingDataError = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            if showMissingDataError {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.orange)
                    Text("Session Expired")
                        .font(.headline)
                    Text("This editor's session data was lost. Please reopen the file from the browser.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Close Window") {
                        dismiss()
                    }
                }
                .padding(32)
            } else if let viewModel = viewModel {
                FileEditorView(viewModel: viewModel)
                    .navigationTitle(viewModel.fileName)
                    .background {
                        EditorWindowAccessor(viewModel: viewModel)
                    }
            } else if let error = connectionError {
                ErrorView(error: error) {
                    connectionError = nil
                    attempt += 1
                }
            } else {
                LoadingView(message: "Connecting...")
            }
        }
        .task(id: attempt) {
            guard viewModel == nil else { return }
            await initializeViewModel()
        }
        .frame(minWidth: WindowSize.fileEditor.width, minHeight: WindowSize.fileEditor.height)
        .onDisappear {
            WindowManager.shared.removeFileEditorData(for: windowId)
            if let viewModel {
                Task { await viewModel.cleanup() }
            }
        }
    }

    @MainActor
    private func initializeViewModel() async {
        let windowManager = WindowManager.shared

        guard let data = windowManager.getFileEditorData(for: windowId) else {
            logError("No editor data found for ID: \(windowId)", category: .ui)
            showMissingDataError = true
            return
        }

        let session = DependencyContainer.shared.makeFileSession(
            for: data.connection, password: data.password
        )
        do {
            viewModel = try await Self.makeViewModel(for: data, session: session)
        } catch {
            guard !Task.isCancelled else { return }
            logError("Failed to connect for editor: \(error)", category: session.logCategory)
            connectionError = AppError.from(error)
        }
    }

    @MainActor
    static func makeViewModel(
        for data: FileEditorWindowData, session: FileSessionProtocol
    ) async throws -> FileEditorViewModel {
        do {
            try Task.checkCancellation()
            try await session.connect()
            try Task.checkCancellation()
            return FileEditorViewModel(
                filePath: data.filePath,
                fileName: data.fileName,
                initialContent: data.content,
                session: session
            )
        } catch {
            await session.disconnect()
            throw error
        }
    }
}

// MARK: - Preview
#Preview {
    FileEditorWindow(windowId: "preview")
}
