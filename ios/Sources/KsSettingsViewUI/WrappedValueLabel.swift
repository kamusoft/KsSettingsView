// WrappedValueLabel.swift
// KsSettingsViewUI
//
// `Theme.cellTitleWrapRatio` を指定した行の `valueText` の label。

import UIKit

/// 折り返した行の始まりをそろえたまま、文字のかたまりを trailing 側へ寄せて描く label。
///
/// label の幅をかたまりの幅まで縮める方法は使わない。縮めた幅で折り返しが計算し直され、行の分かれ方や
/// 高さが、測ったときと変わりうるため。
internal final class WrappedValueLabel: UILabel {

    /// 文字のかたまりを寄せる側。各行の始まりは反対側でそろう。
    ///
    /// `nil` は 1 行に収まる値を表し、寄せずに、折り返しの指定がない行の値と同じ揃え方で描く。
    var blockEdge: CGRectEdge? {
        didSet {
            guard blockEdge != oldValue else { return }
            textAlignment = blockEdge == .maxXEdge ? .left : .right
            setNeedsDisplay()
        }
    }

    override func drawText(in rect: CGRect) {
        guard let blockEdge else {
            super.drawText(in: rect)
            return
        }
        let scale = max(1, traitCollection.displayScale)
        // 画素の途中へ寄せると文字がにじむため、画素の境目にそろえる。
        let slack = max(0, ((rect.width - blockWidth) * scale).rounded(.down) / scale)
        super.drawText(in: rect.offsetBy(dx: blockEdge == .maxXEdge ? slack : -slack, dy: 0))
    }

    /// 文字のかたまりの幅（最も長い行の幅）。行末の空白は見えないので数えない。
    ///
    /// `textRect` の幅は、空白の位置で折れた行の末尾の空白を含む。行ごとに文字を組んで空白の分を除く。
    private var blockWidth: CGFloat {
        let widthWithSpaces = textRect(forBounds: bounds, limitedToNumberOfLines: numberOfLines).width
        guard let text, let font else { return widthWithSpaces }
        // 行の分かれ方を label とそろえる。渡さないと、単語の途中で折らない言語 (韓国語など) で食い違う。
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakStrategy = lineBreakStrategy
        let storage = NSTextStorage(string: text, attributes: [.font: font, .paragraphStyle: paragraph])
        let container = NSTextContainer(size: CGSize(width: bounds.width, height: .greatestFiniteMagnitude))
        container.lineFragmentPadding = 0
        let manager = NSLayoutManager()
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)

        func lineWidth(_ glyphs: NSRange, without trimmed: CharacterSet) -> CGFloat {
            var characters = manager.characterRange(forGlyphRange: glyphs, actualGlyphRange: nil)
            let line = (text as NSString).substring(with: characters)
            let last = (line as NSString).rangeOfCharacter(from: trimmed.inverted, options: .backwards)
            guard last.location != NSNotFound else { return 0 }
            characters.length = NSMaxRange(last)
            let visible = manager.glyphRange(forCharacterRange: characters, actualCharacterRange: nil)
            return manager.boundingRect(forGlyphRange: visible, in: container).width
        }
        var widest: CGFloat = 0
        var widestWithSpaces: CGFloat = 0
        manager.enumerateLineFragments(forGlyphRange: manager.glyphRange(for: container)) { _, _, _, glyphs, _ in
            widest = max(widest, lineWidth(glyphs, without: .whitespacesAndNewlines))
            widestWithSpaces = max(widestWithSpaces, lineWidth(glyphs, without: .newlines))
        }
        // 行の分かれ方が label と食い違ったときに寄せすぎると文字が切れるため、label の幅を使う。
        return abs(widestWithSpaces - widthWithSpaces) < 1 ? widest : widthWithSpaces
    }
}
