// WrappedValueLabel.swift
// KsSettingsViewUI
//
// `Theme.cellTitleWrapRatio` を指定した行の `valueText` の label。

import UIKit

/// 折り返した行の始まりをそろえたまま、文字のかたまりを trailing 側へ寄せて描く label。
///
/// 1 行に収まる値は、trailing 側にそろえて描いたときと同じ位置になる。`textAlignment` は行の始まりの側
/// （左から右へ並べる画面では `.left`、逆では `.right`）を指定する。
///
/// label の幅をかたまりの幅まで縮める方法は使わない。縮めた幅で折り返しが計算し直され、行の分かれ方や
/// 高さが、測ったときと変わりうるため。
internal final class WrappedValueLabel: UILabel {

    override func drawText(in rect: CGRect) {
        let blockWidth = textRect(forBounds: bounds, limitedToNumberOfLines: numberOfLines).width
        let scale = max(1, traitCollection.displayScale)
        // 画素の途中へ寄せると文字がにじむため、画素の境目にそろえる。
        let slack = max(0, ((rect.width - blockWidth) * scale).rounded(.down) / scale)
        super.drawText(in: rect.offsetBy(dx: textAlignment == .right ? -slack : slack, dy: 0))
    }
}
