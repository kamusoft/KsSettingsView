// PickerActionBarButton.swift
// KsSettingsViewUI
//
// 選択面のナビゲーションバーと、ホイールの上の `UIToolbar` に置く取消・完了のボタンの生成。

#if canImport(UIKit)
import UIKit

/// 選択面のバーに置く取消・完了のボタン。
@MainActor
internal enum PickerActionBarButton {

    /// ボタンの役割。
    internal enum Role {
        case cancel
        case done

        fileprivate var systemItem: UIBarButtonItem.SystemItem {
            switch self {
            case .cancel: return .cancel
            case .done: return .done
            }
        }

        /// 文字の項目にするときの種類。システムの標準の項目と同じ書体の太さになるものを選ぶ。
        fileprivate var titleStyle: UIBarButtonItem.Style {
            switch self {
            case .cancel: return .plain
            case .done: return .done
            }
        }
    }

    /// ボタンを組み立てる。
    ///
    /// 文字の指定が無ければ、システムの標準の項目をそのまま使う (文字の言語は OS が決める)。
    /// 指定があるときの扱いは、OS の描き方で変わる:
    ///
    /// - 記号で描かれるとき: 標準の項目のまま、読み上げの名前だけを指定した文字にする
    /// - 文字で描かれるとき: 指定した文字の項目にする。標準の項目は `title` を無視するため、
    ///   標準の項目へ文字を足す形では表示が変わらない
    ///
    /// - Parameters:
    ///   - text: Theme で指定された文字 (`nil` と空文字は指定なし)
    ///   - drawsSymbol: 標準の項目が記号で描かれるか
    static func make(
        role: Role,
        text: String?,
        drawsSymbol: Bool,
        target: AnyObject,
        action: Selector
    ) -> UIBarButtonItem {
        if let text, !text.isEmpty, !drawsSymbol {
            return UIBarButtonItem(title: text, style: role.titleStyle, target: target, action: action)
        }
        let item = UIBarButtonItem(barButtonSystemItem: role.systemItem, target: target, action: action)
        if let text, !text.isEmpty {
            item.accessibilityLabel = text
        }
        return item
    }
}
#endif
