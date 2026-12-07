import AppKit
import XCTest
@testable import macSCP

@MainActor
final class EditorSyntaxTests: XCTestCase {
    func testGrammarSelectionUsesFileExtension() {
        XCTAssertEqual(EditorLanguage(fileName: "config.JSON"), .json)
        XCTAssertEqual(EditorLanguage(fileName: "deploy.sh"), .bash)
        XCTAssertEqual(EditorLanguage(fileName: "deploy.bash"), .bash)
        XCTAssertEqual(EditorLanguage(fileName: "compose.YAML"), .yaml)
        XCTAssertEqual(EditorLanguage(fileName: "compose.yml"), .yaml)
        XCTAssertNil(EditorLanguage(fileName: "deploy.zsh"))
        XCTAssertNil(EditorLanguage(fileName: "notes.txt"))
    }

    func testJSONCapturesUseUTF16RangesAfterEmoji() throws {
        let source = #"{"name":"🦊","enabled":true}"#
        let highlights = try EditorSyntaxHighlighter.highlights(in: source, language: .json)
        let text = source as NSString

        XCTAssertEqual(highlights.filter { $0.style == .key }.map { text.substring(with: $0.range) },
                       [#""name""#, #""enabled""#])
        XCTAssertTrue(highlights.contains { $0.style == .keyword && $0.range == text.range(of: "true") })
    }

    func testBashAndYAMLQueriesCompileAndCaptureTokens() throws {
        let shell = "if true; then\n  echo \"$HOME\" # message\nfi" as NSString
        let shellHighlights = try EditorSyntaxHighlighter.highlights(in: shell as String, language: .bash)
        XCTAssertTrue(shellHighlights.contains { $0.style == .command && shell.substring(with: $0.range) == "echo" })
        XCTAssertTrue(shellHighlights.contains { $0.style == .variable && shell.substring(with: $0.range) == "HOME" })

        let yaml = "app: {enabled: true}\nport: 80 # http" as NSString
        let yamlHighlights = try EditorSyntaxHighlighter.highlights(in: yaml as String, language: .yaml)
        XCTAssertTrue(yamlHighlights.contains { $0.style == .key && yaml.substring(with: $0.range) == "enabled" })
        XCTAssertTrue(yamlHighlights.contains { $0.style == .number && yaml.substring(with: $0.range) == "80" })
        XCTAssertTrue(yamlHighlights.contains { $0.style == .comment && yaml.substring(with: $0.range) == "# http" })
    }

    func testEnterAddsIndentAndPreservesCRLF() {
        let editor = EditorTextView(usingTextLayoutManager: false)
        editor.language = .json
        editor.string = "{\r\n  \"list\": ["
        editor.setSelectedRange(NSRange(location: editor.string.utf16.count, length: 0))

        editor.insertNewline(nil)

        XCTAssertEqual(editor.string, "{\r\n  \"list\": [\r\n    ")
    }

    func testTabAndBacktabIndentSelectedLines() {
        let editor = EditorTextView(usingTextLayoutManager: false)
        editor.language = .yaml
        editor.string = "one: 1\ntwo: 2\nthree: 3"
        editor.setSelectedRange(NSRange(location: 0, length: 14))

        editor.insertTab(nil)
        XCTAssertEqual(editor.string, "  one: 1\n  two: 2\nthree: 3")

        editor.insertBacktab(nil)
        XCTAssertEqual(editor.string, "one: 1\ntwo: 2\nthree: 3")
    }
}
