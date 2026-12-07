import AppKit
import XCTest
@testable import macSCP

@MainActor
final class EditorLineNumberRulerTests: XCTestCase {
    func testLineStartsIncludeEmptyLinesAndUseUTF16Offsets() {
        XCTAssertEqual(EditorLineNumberRuler.lineStarts(in: ""), [0])
        XCTAssertEqual(EditorLineNumberRuler.lineStarts(in: "🦊\r\n\r\nlast\n"), [0, 4, 6, 11])
        XCTAssertEqual(EditorLineNumberRuler.lineStarts(in: "first\rsecond"), [0, 6])
    }

    func testRulerResizesWhenTextAddsAnotherDigit() {
        let scrollView = NSScrollView()
        let textView = EditorTextView(usingTextLayoutManager: false)
        textView.string = String(repeating: "x\n", count: 98)
        scrollView.documentView = textView
        let ruler = EditorLineNumberRuler(scrollView: scrollView, textView: textView)
        let widthFor99Lines = ruler.ruleThickness

        textView.insertText("\n", replacementRange: NSRange(location: textView.string.utf16.count, length: 0))

        XCTAssertGreaterThan(ruler.ruleThickness, widthFor99Lines)
    }
}
