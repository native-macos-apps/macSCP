import SwiftUI

struct EditorContentView: View {
    let viewModel: FileEditorViewModel

    var body: some View {
        NativeFileEditor(
            content: viewModel.content,
            language: EditorLanguage(fileName: viewModel.fileName),
            onTextChange: { viewModel.content = $0 }
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct NativeFileEditor: NSViewRepresentable {
    let content: String
    let language: EditorLanguage?
    let onTextChange: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onTextChange: onTextChange)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .noBorder

        // TextKit 1 provides temporary layout attributes that are kept out of the file and Undo.
        let textView = EditorTextView(usingTextLayoutManager: false)
        textView.frame = scrollView.contentView.bounds
        textView.textContainer?.widthTracksTextView = true
        textView.autoresizingMask = [.width]
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.textContainerInset = NSSize(width: 4, height: 8)
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isAutomaticTextCompletionEnabled = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isAutomaticLinkDetectionEnabled = false
        textView.font = .monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        textView.textColor = .textColor
        textView.backgroundColor = .textBackgroundColor
        textView.language = language
        textView.string = content
        textView.delegate = context.coordinator
        scrollView.documentView = textView
        scrollView.verticalRulerView = EditorLineNumberRuler(scrollView: scrollView, textView: textView)
        scrollView.hasVerticalRuler = true
        scrollView.rulersVisible = true
        context.coordinator.updateHighlighting(in: textView)

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? EditorTextView else { return }
        context.coordinator.onTextChange = onTextChange
        context.coordinator.updateContent(content, in: textView)
    }

    static func dismantleNSView(_ scrollView: NSScrollView, coordinator: Coordinator) {
        coordinator.highlightTask?.cancel()
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var onTextChange: (String) -> Void
        var highlightTask: Task<Void, Never>?
        private var isUpdatingContent = false
        private var hasHighlighting = false

        init(onTextChange: @escaping (String) -> Void) {
            self.onTextChange = onTextChange
        }

        func updateContent(_ content: String, in textView: EditorTextView) {
            guard textView.string != content else { return }

            let selection = textView.selectedRange()
            let fullRange = NSRange(location: 0, length: textView.string.utf16.count)
            isUpdatingContent = true
            textView.breakUndoCoalescing()
            textView.insertText(content, replacementRange: fullRange)
            textView.breakUndoCoalescing()
            let length = content.utf16.count
            let start = min(selection.location, length)
            textView.setSelectedRange(NSRange(location: start, length: min(selection.length, length - start)))
            isUpdatingContent = false
            updateHighlighting(in: textView)
        }

        func textDidChange(_ notification: Notification) {
            guard !isUpdatingContent, let textView = notification.object as? EditorTextView else { return }
            onTextChange(textView.string)
            updateHighlighting(in: textView)
        }

        func updateHighlighting(in textView: EditorTextView) {
            guard let language = textView.language else { return }
            highlightTask?.cancel()
            let source = textView.string
            let length = source.utf16.count
            guard length > 0, length <= EditorSyntaxHighlighter.maximumLength else {
                clearHighlighting(in: textView, length: length)
                return
            }

            highlightTask = Task { [weak self, weak textView] in
                do {
                    try await Task.sleep(for: .milliseconds(120))
                    let worker = Task.detached(priority: .userInitiated) {
                        try EditorSyntaxHighlighter.highlights(in: source, language: language)
                    }
                    let highlights = try await withTaskCancellationHandler {
                        try await worker.value
                    } onCancel: {
                        worker.cancel()
                    }
                    guard !Task.isCancelled, let self, let textView,
                          !textView.hasMarkedText(), textView.string == source else { return }

                    clearHighlighting(in: textView, length: length)
                    for highlight in highlights {
                        textView.layoutManager?.addTemporaryAttribute(
                            .foregroundColor, value: highlight.style.color, forCharacterRange: highlight.range
                        )
                    }
                    hasHighlighting = !highlights.isEmpty
                } catch is CancellationError {
                    return
                } catch {
                    guard !Task.isCancelled, let textView else { return }
                    self?.clearHighlighting(in: textView, length: length)
                    logWarning("Editor syntax highlighting failed for \(language): \(error)")
                }
            }
        }

        private func clearHighlighting(in textView: EditorTextView, length: Int) {
            guard hasHighlighting else { return }
            hasHighlighting = false
            guard length > 0 else { return }
            textView.layoutManager?.removeTemporaryAttribute(
                .foregroundColor, forCharacterRange: NSRange(location: 0, length: length)
            )
        }
    }
}

private extension EditorSyntaxHighlighter.Style {
    var color: NSColor {
        switch self {
        case .key: .systemBlue
        case .string: .systemRed
        case .number: .systemPurple
        case .keyword: .systemPink
        case .comment: .secondaryLabelColor
        case .command: .systemTeal
        case .variable: .systemOrange
        }
    }
}

#Preview {
    EditorContentView(viewModel: FileEditorViewModel(
        filePath: "/test.json",
        fileName: "test.json",
        initialContent: """
        {
          "editor": "MacSCP",
          "enabled": true,
          "tabWidth": 2
        }
        """,
        session: LocalBrowserSession(repository: LocalFileRepository())
    ))
}
