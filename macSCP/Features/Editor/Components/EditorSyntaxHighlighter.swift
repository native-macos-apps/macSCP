import Foundation
import SwiftTreeSitter
import TreeSitterBash
import TreeSitterJSON
import TreeSitterYAML

nonisolated enum EditorLanguage: Sendable {
    case json
    case bash
    case yaml

    init?(fileName: String) {
        switch (fileName as NSString).pathExtension.lowercased() {
        case "json": self = .json
        case "sh", "bash": self = .bash
        case "yaml", "yml": self = .yaml
        default: return nil
        }
    }

    fileprivate var grammar: Language {
        switch self {
        case .json: Language(language: tree_sitter_json())
        case .bash: Language(language: tree_sitter_bash())
        case .yaml: Language(language: tree_sitter_yaml())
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

        let parser = Parser()
        try parser.setLanguage(language.grammar)
        guard let tree = parser.parse(source), !Task.isCancelled else { return [] }

        let query = try query(for: language)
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

    private static func query(for language: EditorLanguage) throws -> Query {
        switch language {
        case .json: try jsonQuery.get()
        case .bash: try bashQuery.get()
        case .yaml: try yamlQuery.get()
        }
    }

    private static let jsonQuery = Result {
        try Query(language: EditorLanguage.json.grammar, data: Data("""
        (string) @string
        (pair key: (string) @key)
        (number) @number
        [(true) (false) (null)] @keyword
        (comment) @comment
        """.utf8))
    }

    private static let bashQuery = Result {
        try Query(language: EditorLanguage.bash.grammar, data: Data("""
        [(string) (raw_string) (ansi_c_string) (heredoc_body)] @string
        (command_name) @command
        (variable_name) @variable
        (file_descriptor) @number
        (comment) @comment
        ["case" "do" "done" "elif" "else" "esac" "export" "fi" "for" "function"
         "if" "in" "select" "then" "unset" "until" "while"] @keyword
        """.utf8))
    }

    private static let yamlQuery = Result {
        try Query(language: EditorLanguage.yaml.grammar, data: Data("""
        [(double_quote_scalar) (single_quote_scalar) (block_scalar) (string_scalar)] @string
        [(integer_scalar) (float_scalar)] @number
        [(boolean_scalar) (null_scalar) (tag)] @keyword
        [(alias_name) (anchor_name)] @variable
        (comment) @comment
        (block_mapping_pair key: (flow_node) @key)
        (flow_pair key: (flow_node) @key)
        """.utf8))
    }
}
