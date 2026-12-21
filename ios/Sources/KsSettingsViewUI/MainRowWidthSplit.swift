// MainRowWidthSplit.swift
// KsSettingsViewUI
//
// `Theme.cellTitleWrapRatio` を指定した行で、主行の幅を title と行内の値に分ける計算。
// View に依存しない関数として持ち、Android の同じ計算と同じ入力・期待値の表でテストする。

import CoreGraphics

/// 主行の幅の分け方の計算結果。
///
/// 以下で「分ける幅」は主行の幅から title と行内の値の間の余白を引いた幅、「自然な幅」は
/// 折り返さずに描いたときの幅を指す（core/ADR-0039）。
internal enum MainRowWidthSplit: Equatable {
    /// 分ける必要がない。比率を指定しないときと同じ配分で描く。
    case natural
    /// title をこの幅にし、残りを行内の値が使う。
    case titleWidth(CGFloat)

    /// title と `valueText` の分け方を求める。
    ///
    /// 1 行に並ぶなら分けない。並ばないなら比率で分け、片方の自然な幅が取り分より小さいときは、
    /// 余った幅をもう片方へ渡す。
    /// - Parameters:
    ///   - available: 分ける幅
    ///   - titleNaturalWidth: title の自然な幅
    ///   - valueNaturalWidth: `valueText` の自然な幅
    ///   - ratio: title の取り分の比率（正規化済み）
    static func betweenTitleAndValue(
        available: CGFloat,
        titleNaturalWidth: CGFloat,
        valueNaturalWidth: CGFloat,
        ratio: CGFloat
    ) -> MainRowWidthSplit {
        let available = max(0, available)
        if titleNaturalWidth + valueNaturalWidth <= available { return .natural }
        let titleShare = available * ratio
        if titleNaturalWidth <= titleShare { return .titleWidth(titleNaturalWidth) }
        if valueNaturalWidth <= available - titleShare {
            return .titleWidth(available - valueNaturalWidth)
        }
        return .titleWidth(titleShare)
    }

    /// title と入力欄の分け方を求める。
    ///
    /// 比率は title の幅の上限として使い、title が上限に収まるなら分けない。入力欄の中身の幅は
    /// 分け方に影響しない。
    /// - Parameters:
    ///   - available: 分ける幅
    ///   - titleNaturalWidth: title の自然な幅
    ///   - ratio: title の幅の上限の比率（正規化済み）
    static func betweenTitleAndField(
        available: CGFloat,
        titleNaturalWidth: CGFloat,
        ratio: CGFloat
    ) -> MainRowWidthSplit {
        let titleLimit = max(0, available) * ratio
        return titleNaturalWidth <= titleLimit ? .natural : .titleWidth(titleLimit)
    }
}
