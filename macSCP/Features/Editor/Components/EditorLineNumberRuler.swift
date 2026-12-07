import AppKit

final class EditorLineNumberRuler: NSRulerView {
    private let labelFont = NSFont.monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize, weight: .regular)
    private let padding: CGFloat = 7
    private var lineStarts = [0]

    convenience init(scrollView: NSScrollView, textView: NSTextView) {
        self.init(scrollView: scrollView, orientation: .verticalRuler)
        clientView = textView
        reservedThicknessForMarkers = 0
        updateLineStarts()

        let clipView = scrollView.contentView
        clipView.postsBoundsChangedNotifications = true
        NotificationCenter.default.addObserver(
            self, selector: #selector(textDidChange(_:)), name: NSText.didChangeNotification, object: textView
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(boundsDidChange(_:)), name: NSView.boundsDidChangeNotification, object: clipView
        )
    }

    @objc private func textDidChange(_ notification: Notification) {
        updateLineStarts()
    }

    @objc private func boundsDidChange(_ notification: Notification) {
        needsDisplay = true
    }

    private func updateLineStarts() {
        guard let textView = clientView as? NSTextView else { return }
        lineStarts = Self.lineStarts(in: textView.string as NSString)

        let digits = max(2, String(lineStarts.count).count)
        let sample = String(repeating: "0", count: digits) as NSString
        let width = ceil(sample.size(withAttributes: [.font: labelFont]).width) + padding * 2
        if ruleThickness != width {
            ruleThickness = width
        }
        needsDisplay = true
    }

    override func drawHashMarksAndLabels(in rect: NSRect) {
        guard let textView = clientView as? NSTextView,
              let layout = textView.layoutManager,
              let container = textView.textContainer,
              let editorFont = textView.font else { return }

        let origin = textView.textContainerOrigin
        let visible = textView.visibleRect.offsetBy(dx: -origin.x, dy: -origin.y)
        let glyphs = layout.glyphRange(forBoundingRect: visible, in: container)
        let characters = layout.characterRange(forGlyphRange: glyphs, actualGlyphRange: nil)
        var line = firstLineStarting(atOrAfter: characters.location)
        while line < lineStarts.count, lineStarts[line] < NSMaxRange(characters) {
            let glyph = layout.glyphIndexForCharacter(at: lineStarts[line])
            let fragment = layout.lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
            let baseline = fragment.minY + layout.location(forGlyphAt: glyph).y
            drawLabel(line + 1, baseline: origin.y + baseline, in: rect, textView: textView)
            line += 1
        }

        // TextKit uses a separate fragment for the final empty line because it has no glyph.
        if layout.extraLineFragmentTextContainer === container || textView.string.isEmpty {
            let baseline = layout.extraLineFragmentRect.minY + layout.defaultBaselineOffset(for: editorFont)
            drawLabel(lineStarts.count, baseline: origin.y + baseline, in: rect, textView: textView)
        }
    }

    private func drawLabel(_ number: Int, baseline: CGFloat, in rect: NSRect, textView: NSTextView) {
        let attributes: [NSAttributedString.Key: Any] = [.font: labelFont, .foregroundColor: NSColor.secondaryLabelColor]
        let label = String(number) as NSString
        let size = label.size(withAttributes: attributes)
        let y = convert(NSPoint(x: 0, y: baseline), from: textView).y - labelFont.ascender
        let frame = NSRect(x: bounds.maxX - padding - size.width, y: y, width: size.width, height: size.height)
        if frame.intersects(rect) {
            label.draw(at: frame.origin, withAttributes: attributes)
        }
    }

    static func lineStarts(in text: NSString) -> [Int] {
        var starts = [0]
        var offset = 0
        while offset < text.length {
            var end = 0
            var contentsEnd = 0
            text.getLineStart(nil, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: offset, length: 0))
            if contentsEnd < end {
                starts.append(end)
            }
            offset = end
        }
        return starts
    }

    private func firstLineStarting(atOrAfter position: Int) -> Int {
        var lower = 0
        var upper = lineStarts.count
        while lower < upper {
            let middle = lower + (upper - lower) / 2
            if lineStarts[middle] < position {
                lower = middle + 1
            } else {
                upper = middle
            }
        }
        return lower
    }
}
