import Foundation
import SwiftTreeSitter
import TreeSitterBash
import TreeSitterJSON
import TreeSitterYAML

nonisolated enum EditorLanguage: Sendable {
    case json
    case bash
    case yaml
    case dotenv

    init?(fileName: String) {
        if FileType.isDotEnv(fileName: fileName) {
            self = .dotenv
            return
        }

        switch (fileName as NSString).pathExtension.lowercased() {
        case "json": self = .json
        case "sh", "bash": self = .bash
        case "yaml", "yml": self = .yaml
        default: return nil
        }
    }
}

nonisolated enum EditorSyntaxHighlighter {
    enum Style: String, Sendable {
        case key, string, number, keyword, comment, command, variable
    }

    struct Highlight: Sendable {
        let range: NSRange
        let style: Style
    }

    static let maximumLength = 1_048_576

    static func highlights(in source: String, language: EditorLanguage) throws -> [Highlight] {
        guard source.utf16.count <= maximumLength, !Task.isCancelled else { return [] }
        guard let (grammar, query) = try treeSitterQuery(for: language) else {
            return try dotenvHighlights(in: source)
        }

        let parser = Parser()
        try parser.setLanguage(grammar)
        guard let tree = parser.parse(source), !Task.isCancelled else { return [] }

        let cursor = query.execute(in: tree)
        var highlights: [Highlight] = []
        var keys: [Highlight] = []
        while let capture = cursor.nextCapture() {
            guard !Task.isCancelled else { return [] }
            guard let name = capture.name, let style = Style(rawValue: name), capture.range.length > 0 else { continue }

            let highlight = Highlight(range: capture.range, style: style)
            // Object and mapping keys also match the general string patterns.
            if style == .key {
                keys.append(highlight)
            } else {
                highlights.append(highlight)
            }
        }
        return highlights + keys
    }

    private static func dotenvHighlights(in source: String) throws -> [Highlight] {
        let pattern = try dotenvPattern.get()
        let styles: [Style] = [.comment, .keyword, .key, .string, .comment]
        var highlights: [Highlight] = []
        pattern.enumerateMatches(in: source, range: NSRange(location: 0, length: source.utf16.count)) { match, _, stop in
            guard !Task.isCancelled else {
                stop.pointee = true
                return
            }
            guard let match else { return }

            for (offset, style) in styles.enumerated() {
                let range = match.range(at: offset + 1)
                if range.length > 0 {
                    highlights.append(Highlight(range: range, style: style))
                }
            }
        }
        return Task.isCancelled ? [] : highlights
    }

    private static let dotenvPattern = Result {
        // Quoted values consume embedded hashes and may span lines.
        try NSRegularExpression(pattern:
            #"(?m)^[\t \uFEFF]*(?:(#[^\r\n]*)|(?:(export)[\t ]+)?([\w.-]+)[\t ]*=[\t ]*"# +
            #"("(?:[^"\\]++|\\[\s\S])*+"|'(?:[^'\\]++|\\[\s\S])*+'|[^#\r\n]*+)"# +
            #"[\t ]*(#[^\r\n]*)?)"#
        )
    }

    private static func treeSitterQuery(for language: EditorLanguage) throws -> (Language, Query)? {
        switch language {
        case .json: try jsonQuery.get()
        case .bash: try bashQuery.get()
        case .yaml: try yamlQuery.get()
        case .dotenv: nil
        }
    }

    private static func makeQuery(language: Language, patterns: String) throws -> (Language, Query) {
        (language, try Query(language: language, data: Data(patterns.utf8)))
    }

    private static let jsonQuery = Result {
        try makeQuery(language: Language(language: tree_sitter_json()), patterns: """
        (string) @string
        (pair key: (string) @key)
        (number) @number
        [(true) (false) (null)] @keyword
        (comment) @comment
        """)
    }

    private static let bashQuery = Result {
        try makeQuery(language: Language(language: tree_sitter_bash()), patterns: """
        [(string) (raw_string) (ansi_c_string) (heredoc_body)] @string
        (command_name) @command
        (variable_name) @variable
        (file_descriptor) @number
        (comment) @comment
        ["case" "do" "done" "elif" "else" "esac" "export" "fi" "for" "function"
         "if" "in" "select" "then" "unset" "until" "while"] @keyword
        """)
    }

    private static let yamlQuery = Result {
        try makeQuery(language: Language(language: tree_sitter_yaml()), patterns: """
        [(double_quote_scalar) (single_quote_scalar) (block_scalar) (string_scalar)] @string
        [(integer_scalar) (float_scalar)] @number
        [(boolean_scalar) (null_scalar) (tag)] @keyword
        [(alias_name) (anchor_name)] @variable
        (comment) @comment
        (block_mapping_pair key: (flow_node) @key)
        (flow_pair key: (flow_node) @key)
        """)
    }
}
