import AppKit
import XCTest
@testable import macSCP

@MainActor
final class DotEnvSyntaxTests: XCTestCase {
    func testDotEnvFilesAreEditableAndSelectDotEnvSyntax() {
        for name in [".env", ".env.local", ".ENV.example", "config.env"] {
            let file = RemoteFile(name: name, path: "/\(name)", isDirectory: false, size: 32, permissions: "-rw-r--r--")

            XCTAssertEqual(EditorLanguage(fileName: name), .dotenv, name)
            XCTAssertEqual(file.fileType, .configuration, name)
            XCTAssertTrue(FileTypeService.isPreviewable(file), name)
        }

        XCTAssertNil(EditorLanguage(fileName: ".environment"))
    }

    func testDotEnvHighlightsValuesAndCommentsAcrossCRLFLines() throws {
        let source = [
            "# settings",
            ##"export MESSAGE = "🦊 \"# literal" # inline"##,
            "MULTILINE='first",
            "# second'",
            "URL=https://example.com?a=b",
            "EMPTY= # blank",
        ].joined(separator: "\r\n")
        let text = source as NSString
        let highlights = try EditorSyntaxHighlighter.highlights(in: source, language: .dotenv)

        XCTAssertEqual(highlights.map(\.style), [
            .comment, .keyword, .key, .string, .comment, .key, .string, .key, .string, .key, .comment,
        ])
        XCTAssertEqual(highlights.map { text.substring(with: $0.range) }, [
            "# settings", "export", "MESSAGE", ##""🦊 \"# literal""##, "# inline", "MULTILINE",
            "'first\r\n# second'", "URL", "https://example.com?a=b", "EMPTY", "# blank",
        ])
    }

    func testDotEnvUsesPlainTextIndentation() {
        let dotenv = EditorTextView(usingTextLayoutManager: false)
        dotenv.language = .dotenv
        let plain = EditorTextView(usingTextLayoutManager: false)

        for editor in [dotenv, plain] {
            editor.string = "  KEY={"
            editor.setSelectedRange(NSRange(location: editor.string.utf16.count, length: 0))
            editor.insertNewline(nil)
            editor.insertTab(nil)
            editor.insertBacktab(nil)
        }

        XCTAssertEqual(dotenv.string, plain.string)
        XCTAssertEqual(dotenv.selectedRange(), plain.selectedRange())
    }
}
