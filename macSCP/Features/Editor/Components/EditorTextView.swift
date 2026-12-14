import AppKit

final class EditorTextView: NSTextView {
    var language: EditorLanguage?

    private let indent = "  "

    override func insertNewline(_ sender: Any?) {
        guard let language, language != .dotenv, !hasMarkedText() else {
            super.insertNewline(sender)
            return
        }

        let text = string as NSString
        let selection = selectedRange()
        var lineStart = 0
        var lineEnd = 0
        var contentsEnd = 0
        text.getLineStart(&lineStart, end: &lineEnd, contentsEnd: &contentsEnd, for: NSRange(location: selection.location, length: 0))
        let prefix = text.substring(with: NSRange(location: lineStart, length: selection.location - lineStart))
        let leadingWhitespace = prefix.prefix { $0 == " " || $0 == "\t" }
        let line = prefix.trimmingCharacters(in: .whitespaces)
        let extraIndent = opensBlock(line, language: language) ? indent : ""

        let newline: String
        if contentsEnd < lineEnd {
            newline = text.substring(with: NSRange(location: contentsEnd, length: lineEnd - contentsEnd))
        } else if lineStart > 0 {
            text.getLineStart(nil, end: &lineEnd, contentsEnd: &contentsEnd,
                              for: NSRange(location: lineStart - 1, length: 0))
            newline = text.substring(with: NSRange(location: contentsEnd, length: lineEnd - contentsEnd))
        } else {
            newline = "\n"
        }

        insertText(newline + leadingWhitespace + extraIndent, replacementRange: selection)
    }

    override func insertTab(_ sender: Any?) {
        guard let language, language != .dotenv, !hasMarkedText() else {
            super.insertTab(sender)
            return
        }

        if selectedRange().length == 0 {
            insertText(indent, replacementRange: selectedRange())
        } else {
            changeLineIndent(increase: true)
        }
    }

    override func insertBacktab(_ sender: Any?) {
        guard let language, language != .dotenv, !hasMarkedText() else {
            super.insertBacktab(sender)
            return
        }

        changeLineIndent(increase: false)
    }

    private func opensBlock(_ line: String, language: EditorLanguage) -> Bool {
        switch language {
        case .json:
            return line.hasSuffix("{") || line.hasSuffix("[")
        case .bash:
            guard !line.hasPrefix("#") else { return false }
            let lastWord = line.split(whereSeparator: \.isWhitespace).last
            return line.hasSuffix("{") || ["then", "do", "else", "in"].contains(lastWord.map(String.init) ?? "")
        case .yaml:
            guard !line.hasPrefix("#") else { return false }
            return line == "-" || line.hasSuffix(":") || line.hasSuffix("|") || line.hasSuffix(">")
        case .dotenv:
            return false
        }
    }

    private func changeLineIndent(increase: Bool) {
        let text = string as NSString
        let selection = selectedRange()
        let lines = text.lineRange(for: selection)
        var offset = lines.location
        var replacement = ""
        var removedFromFirstLine = 0

        // A zero-length range on the trailing empty line is still an editable line.
        repeat {
            let line = text.lineRange(for: NSRange(location: offset, length: 0))
            let original = text.substring(with: line)
            if increase {
                replacement += indent + original
            } else {
                let count = original.hasPrefix("\t") ? 1 : original.prefix(indent.count).prefix { $0 == " " }.count
                if offset == lines.location { removedFromFirstLine = count }
                replacement += original.dropFirst(count)
            }
            offset = NSMaxRange(line)
        } while offset < NSMaxRange(lines)

        guard replacement != text.substring(with: lines) else { return }
        insertText(replacement, replacementRange: lines)
        if selection.length == 0 {
            setSelectedRange(NSRange(location: max(lines.location, selection.location - removedFromFirstLine), length: 0))
        } else {
            setSelectedRange(NSRange(location: lines.location, length: replacement.utf16.count))
        }
    }
}
