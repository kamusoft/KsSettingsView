// SeparatorHairline.swift
// KsSettingsViewUI
//
// UIKit が描く区切り線の矩形を 1 物理 px の太さに揃える計算（内部用）。
//
// 区切り線の太さを指定する公開 API は無く、UIKit の既定の太さは OS と外観によって
// 1 物理 px と 1pt に分かれる。設定 list と `PickerCell` 選択面が同じ計算を共有する。

#if canImport(UIKit)
import UIKit

/// 区切り線の矩形を 1 物理 px の太さに揃える計算。
internal enum SeparatorHairline {
    /// 太さを変えるときに位置を保つ辺。
    enum Edge {
        case top
        case bottom
    }

    /// 区切り線とみなす太さの上限（pt）。UIKit が描く区切り線はこれより太くならない。
    private static let maximumThickness: CGFloat = 1
    /// 寸法の比較で許す浮動小数の誤差（pt）。
    private static let tolerance: CGFloat = 0.001

    /// `edge` の位置を保ったまま高さを 1 物理 px に縮めた矩形。
    ///
    /// 縮める必要が無い・縮めてよいと判断できない場合は `nil` を返し、呼び出し側は UIKit の矩形を
    /// そのまま使う。既に 1 物理 px 以下の線、1pt より高いもの（区切り線ではない）、
    /// `displayScale` が未確定（0 以下・非有限）の間が該当する。
    static func thinnedFrame(_ frame: CGRect, keeping edge: Edge, displayScale: CGFloat) -> CGRect? {
        guard let result = hairlineFrame(frame, keeping: edge, displayScale: displayScale),
              result.height < frame.height else { return nil }
        return result
    }

    /// `edge` の位置を保ったまま高さを 1 物理 px に揃えた矩形。1 物理 px より細い線も揃える。
    ///
    /// 前に揃えた矩形が残ったまま `displayScale` が下がると、線は 1 物理 px より細くなる。矩形を
    /// 毎回作り直さない呼び出し側はこちらを使う。既に 1 物理 px の線、高さの無いもの、1pt より
    /// 高いもの、`displayScale` が未確定の間は `nil` を返す。
    static func hairlineFrame(_ frame: CGRect, keeping edge: Edge, displayScale: CGFloat) -> CGRect? {
        guard displayScale.isFinite, displayScale > 0 else { return nil }
        let thickness = 1 / displayScale
        guard frame.height > tolerance,
              frame.height <= maximumThickness + tolerance,
              abs(frame.height - thickness) > tolerance else { return nil }
        var result = frame
        result.size.height = thickness
        if edge == .bottom {
            result.origin.y = frame.maxY - thickness
        }
        return result
    }

    /// `bounds` の上端または下端に接する線について、どちらの端に接しているか。
    ///
    /// どちらにも接していない、または両方に接していて決められない場合は `nil`。
    static func edge(of frame: CGRect, touching bounds: CGRect) -> Edge? {
        let touchesTop = abs(frame.minY - bounds.minY) <= tolerance
        let touchesBottom = abs(frame.maxY - bounds.maxY) <= tolerance
        guard touchesTop != touchesBottom else { return nil }
        return touchesTop ? .top : .bottom
    }
}
#endif
