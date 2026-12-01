// PickerListItemCell.swift
// KsSettingsViewUI
//
// `PickerCell` 選択面の候補行セル（内部用）。
//
// 主表示の下に副表示を置ける `.subtitle` 構成に固定する。副表示テキストが無い行は
// 主表示のみの 1 行構成として描画され、副表示は 1 行に収めて末尾を省略する。
// 行の区切り線は OS のバージョンによらず 1 物理 px の太さで描く。

#if canImport(UIKit)
import UIKit

/// 選択面の候補行セル（内部用）。主表示 + 任意の副表示の 2 行構成を持つ。
@MainActor
internal final class PickerListItemCell: UITableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        // 呼び出し元（`dequeueReusableCell` 経由の生成）が渡す style に関わらず、
        // 副表示を置ける構成へ固定する。
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        detailTextLabel?.numberOfLines = 1
        detailTextLabel?.lineBreakMode = .byTruncatingTail
    }

    /// UIKit が描く区切り線を 1 物理 px の太さに揃える。
    ///
    /// 自前の線へ置き換えると行の高さと先頭の行の上端の線が変わるため、UIKit の線の矩形だけを直す。
    /// UIKit は行の大きさが変わるまで線の矩形を作り直さないため、表示スケールが下がって細くなった
    /// 線もここで揃える。
    override func layoutSubviews() {
        super.layoutSubviews()
        let displayScale = traitCollection.displayScale
        for view in subviews where !view.isHidden && !isKnownSubview(view) {
            guard let edge = SeparatorHairline.edge(of: view.frame, touching: bounds),
                  let frame = SeparatorHairline.hairlineFrame(
                      view.frame, keeping: edge, displayScale: displayScale
                  ) else { continue }
            view.frame = frame
        }
    }

    /// 区切り線ではないと分かっている subview か。
    ///
    /// 区切り線の view は公開されていないため、行が公開する view を除いたうえで、高さと行の端に
    /// 接していることで見分ける。当てはまる view が無ければ線は OS の太さのまま描かれる。
    private func isKnownSubview(_ view: UIView) -> Bool {
        return view === contentView
            || view === backgroundView
            || view === selectedBackgroundView
            || view === multipleSelectionBackgroundView
            || view === accessoryView
            || view === editingAccessoryView
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}
#endif
