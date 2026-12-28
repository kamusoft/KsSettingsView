// Theme.swift
// KsSettingsViewUI
//
// SettingsView 全体に適用されるスタイル値型（UI 層所属）。
// フィールド型は UIKit Native 型 (`UIColor` / `UIFont` / `CGFloat`) を直接保持する。
//
// スタイルは Core ではなく UI 層に置き、Native 型で表現する（core/ADR-0009）。
//
// 主なフィールドは以下：
// - 画面全体の背景色（`backgroundColor`）
// - Cell 全体既定（`cellTitle*` / `cellValueText*` / `cellDescription*` / `cellHint*` / `cellIcon*`）
// - title と `valueText` の折り返し（`cellTitleWrapRatio`）
// - Header / Footer Font（`headerFont` / `footerFont`）および `headerHeight`
// - `cellTitleFontSize`（`cellTitleFont` の pointSize を上書きする独立 `Double` フィールド）
// - Section 装飾（`sectionMargin` / `sectionCornerRadius` / `sectionBorderWidth` / `sectionBorderColor`）
// - 選択面のボタンの色（`pickerAccentTextColor` / `pickerConfirmButtonColor`）と文字
//   （`pickerCancelText` / `pickerConfirmText`）

#if canImport(UIKit)
import UIKit

/// SettingsView 全体に適用されるスタイル値型。
///
/// すべての色フィールドは `UIColor`、フォントフィールドは `UIFont` を直接保持する。
/// 中間の論理色・論理フォント表現は経由しない。
///
/// `UIColor` / `UIFont` は Swift の `Equatable` に準拠していないため、本型の `==` は
/// 各フィールドについて `isEqual(_:)` ベースの手動実装で判定する。
///
/// 「Cell 全体既定」フィールド群（`cellTitleColor` / `cellDescriptionColor` 等）は
/// 個別 Cell の `CellStyle.X` が `nil` のときの **フォールバック値** として参照される
/// （解決順序: `CellStyle.X` → `Theme.cellX` → プラットフォーム既定）。
///
/// `cellTitleFontSize` は `cellTitleFont` と並立する独立 `Double` フィールドで、
/// `> 0` のとき `cellTitleFont.pointSize` を **上書き** する（オリジナル
/// `AiForms.Maui.SettingsView.SettingsView.CellTitleFontSize` との運用互換のため）。
///
/// `@unchecked Sendable` の根拠：
/// - 全フィールドが `let`（immutable）。
/// - 構成要素の `UIColor` / `UIFont` は Apple 実装上、内部状態が事実上 immutable で thread-safe。
/// - Swift 6.2 の strict concurrency では `UIColor` / `UIFont` が Sendable 適合していないため、
///   現実的な thread 安全性を確保した上で `@unchecked` を明示する。
public struct Theme: Equatable, @unchecked Sendable {
    // MARK: - 全体背景・装飾

    /// セパレータ色
    public let separatorColor: UIColor
    /// SettingsView (UICollectionView) 自身の背景色。`cellBackgroundColor` とは独立。
    public let backgroundColor: UIColor
    /// Cell 既定背景色
    public let cellBackgroundColor: UIColor
    /// Cell 選択時の背景色
    public let selectedColor: UIColor
    /// アクセント色（選択系 Cell の着色既定値）
    public let cellAccentColor: UIColor
    /// `isEnabled = false` 時のテキスト置換色
    public let disabledTextColor: UIColor
    /// スクロールインジケータ表示
    public let scrollIndicatorVisible: Bool

    // MARK: - 行高さ

    /// 行高さ基準値（論理 pt、整数）。`-1` は未指定。
    public let rowHeight: Int
    /// 可変高さフラグ（`true` で個別 Cell ごとに可変 + 最低高さ保証、`false` で全 Cell 一律固定）。
    ///
    /// **既定値は `true`**（Auto 高さ + 下限保証）。これはオリジナル AiForms iOS
    /// （`AiTableView.RowHeight = UITableView.AutomaticDimension` + `MinRowHeight = 48`）の
    /// 既定挙動を踏襲したもので、`Theme()` を引数なしで構築した状態では各 Cell が内容に応じて
    /// 自然に伸縮し、`description` / `hintText` 等が見切れない。
    /// 「全 Cell を一律固定高さで揃えたい」場合のみ `Theme(hasUnevenRows: false)` を明示指定する。
    public let hasUnevenRows: Bool

    // MARK: - Header / Footer

    /// Section ヘッダのテキスト色
    public let headerTextColor: UIColor
    /// Section ヘッダの背景色
    public let headerBackgroundColor: UIColor
    /// Section ヘッダ既定フォントサイズ（論理単位 pt、`-1` は未指定）
    public let headerFontSize: Double
    /// Section ヘッダ既定フォント（family / weight / 装飾を含む。`nil` は未指定）
    ///
    /// `headerFontSize > 0` かつ `headerFont != nil` のとき、size は `headerFontSize` 優先。
    public let headerFont: UIFont?
    /// SettingsView 全体に適用される Section Header の既定高さ（論理 pt）。
    /// `-1.0` は未指定（自動）を表す。
    public let headerHeight: Double
    /// Section フッタのテキスト色
    public let footerTextColor: UIColor
    /// Section フッタの背景色
    public let footerBackgroundColor: UIColor
    /// Section フッタ既定フォントサイズ（論理単位 pt、`-1` は未指定）
    public let footerFontSize: Double
    /// Section フッタ既定フォント（family / weight / 装飾を含む。`nil` は未指定）
    ///
    /// `footerFontSize > 0` かつ `footerFont != nil` のとき、size は `footerFontSize` 優先。
    public let footerFont: UIFont?

    // MARK: - Cell 全体既定（オリジナル `CellXxx` 系の Theme 昇格）

    /// Cell タイトル既定色（`nil` は未指定 → `UIColor.label`）
    public let cellTitleColor: UIColor?
    /// Cell タイトル既定フォント（`nil` は未指定 → `UIFont.preferredFont(forTextStyle: .body)`）
    public let cellTitleFont: UIFont?
    /// Cell タイトル既定フォントサイズ（独立 `Double`、`-1.0` は未指定）。
    ///
    /// `> 0` のとき、`cellTitleFont.pointSize` を上書きする。family / weight 等は `cellTitleFont` 由来のまま維持。
    public let cellTitleFontSize: Double
    /// LabelCell / CommandCell の valueText 既定色。`nil` は未指定 → `cellTitleColor` 等にフォールバック。
    public let cellValueTextColor: UIColor?
    /// LabelCell / CommandCell の valueText 既定フォント。`nil` は未指定 → `cellTitleFont` 等にフォールバック。
    public let cellValueTextFont: UIFont?
    /// description の既定色。`nil` は未指定 → `UIColor.secondaryLabel` 相当にフォールバック。
    public let cellDescriptionColor: UIColor?
    /// description の既定フォント。`nil` は未指定 → footnote 相当フォントにフォールバック。
    public let cellDescriptionFont: UIFont?
    /// hintText の既定色。`nil` は未指定 → `cellAccentColor` にフォールバック。
    public let cellHintTextColor: UIColor?
    /// hintText の既定フォント。`nil` は未指定 → footnote 相当フォントにフォールバック。
    public let cellHintFont: UIFont?
    /// EntryCell の placeholder 既定色。`nil` は未指定 → プラットフォーム既定 (システムの placeholder 色)。
    public let cellPlaceholderColor: UIColor?
    /// アイコンの既定サイズ（正方形の一辺 pt）。`nil` は未指定 → 24pt にフォールバック。
    public let cellIconSize: CGFloat?
    /// アイコンの既定角丸半径（pt）。`nil` は未指定 → 0pt（角丸なし）にフォールバック。
    public let cellIconRadius: CGFloat?
    /// title と `valueText` が 1 行に並ばない行で、title に割り当てる幅の比率 (0〜1)。`nil` は未指定。
    ///
    /// 指定すると、title も `valueText` も省略せずに折り返す。未指定のときは、どちらも 1 行で描き、
    /// 収まらない分は末尾を省略する。指定したときの幅の使い方は行によって変わる:
    ///
    /// - title と `valueText` が 1 行に並ぶ行: 比率を使わず、未指定のときと同じに並べる
    /// - 並ばない行: アイコンと、スイッチや矢印などを除いた幅を、比率で title と `valueText` に分ける。
    ///   片方が使い切らない幅は、もう片方が使う
    /// - `valueText` を持たない行 (空文字を含む): 比率の値に関わらず、スイッチや矢印などの手前まで
    ///   全部の幅を title が使う
    /// - `EntryCell`: 比率は title の幅の上限になり、残りの幅を入力欄が使う。入力欄は折り返さない
    ///
    /// 描画には 0.1〜0.9 に丸めた値を使う。0 や 1 を指定しても、title と値のどちらも消えない。
    /// NaN と無限大は未指定として扱う。
    ///
    /// `hasUnevenRows` が `true` なら、行は折り返した文字が全部見える高さに伸びる。`false` の
    /// 固定の高さでは、折り返しても行は伸びないので、収まる高さを指定する。`CustomCell` には効かない。
    public let cellTitleWrapRatio: Double?

    // MARK: - Section 装飾

    /// Section 単位（Header・Cell の箱・Footer を一体とした表示単位）の**外側**余白。
    ///
    /// `nil` は未指定を表し、style ごとの既定へ解決する（`.modern` はライブラリ既定の箱の余白、
    /// `.classic` は上下 0）。水平成分は leading / trailing 基準で解釈し、`.classic` では
    /// 「Section 境界は全幅」の契約を保つため無視する。負の成分は 0 として扱う。
    ///
    /// 隣接 Section 間の間隔は前 Section の bottom と次 Section の top の加算になる。
    public let sectionMargin: NSDirectionalEdgeInsets?
    /// `.modern` の Section の箱の角丸半径（pt）。`nil` は未指定 → ライブラリ既定へ解決する。
    ///
    /// 箱の寸法に対して大きすぎる値は描画時に幾何的に許される値へ clamp する（構築時には拒否しない）。
    public let sectionCornerRadius: CGFloat?
    /// `.modern` の Section の箱のボーダー幅（pt）。`nil` は未指定 → 実効 0（ボーダーなし）。
    public let sectionBorderWidth: CGFloat?
    /// `.modern` の Section の箱のボーダー色。`nil` は未指定 → 実効透明。
    public let sectionBorderColor: UIColor?

    // MARK: - 選択面の文字と確定ボタン
    // 選択面の色は Theme だけに置き、Cell 固有と CellStyle の accentColor より優先する (core/ADR-0038)

    /// PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面で、地に直接載る
    /// ボタンの文字色。`nil` は未指定。
    ///
    /// 効く所は、PickerCell の選択面の取消、ホイールの上のツールバーの取消と今日、カレンダーの
    /// シートの取消・今日・完了と、文字だけで描かれる完了 (iOS 25 以前と、Info.plist の
    /// `UIDesignRequiresCompatibility` を `true` にしたアプリの iOS 26)。指定すると Cell の
    /// `accentColor` と `CellStyle.accentColor` より優先する。未指定のときは、各選択面の既定の
    /// 色の決め方 (アクセントの色、またはシステム既定の色) のまま描く。
    ///
    /// 選択の印とカレンダーの選択日など、ボタン以外の部位の色は変えない。
    public let pickerAccentTextColor: UIColor?
    /// PickerCell の複数選択の選択面と、ホイールの上のツールバーで、塗りで描かれる完了ボタンの
    /// 塗りの色。`nil` は未指定。
    ///
    /// iOS 26 以降の完了 (塗りの丸と ✓) にだけ効く。iOS 25 以前の完了は文字だけで描かれるので、
    /// `pickerAccentTextColor` が効く。Info.plist の `UIDesignRequiresCompatibility` を `true` に
    /// したアプリの iOS 26 も、完了は文字だけで描かれ `pickerAccentTextColor` が効く (iOS 27 以降は
    /// この設定に関係なく塗りで描かれる)。✓ の色はシステムが決める。指定すると Cell の `accentColor`
    /// と `CellStyle.accentColor` より優先する。未指定のときは、各選択面の既定の色の決め方のまま描く。
    public let pickerConfirmButtonColor: UIColor?

    /// PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面を、確定せずに閉じる
    /// ボタン (取消) の文字。`nil` と空文字は未指定。
    ///
    /// アプリの表示言語が端末の言語と違うときなどに、アプリの文字へ替えるために使う。渡した文字を
    /// そのまま 1 行で表示し、読み上げにも使うので、短い語を渡す。変えた文字は、次に開いた選択面から効く。
    ///
    /// iOS 26 以降で、PickerCell の選択面とホイールの上のツールバーの取消が記号 (✕) で描かれるときは、
    /// 記号のまま変えず、渡した文字を読み上げにだけ使う (Info.plist の `UIDesignRequiresCompatibility`
    /// を `true` にしたアプリの iOS 26 では文字で描かれるので、渡した文字を表示する)。カレンダーの
    /// シートの取消は、どの OS でも渡した文字を表示する。
    ///
    /// 未指定のときは、システムの標準の取消のまま表示する。カレンダーのシートだけは、アプリの翻訳にある
    /// `Cancel` の文字を使い、無ければ英語で表示する。
    ///
    /// 月・曜日・午前と午後の言語はこの項目では変わらず、端末の言語と地域に従う。「今日」のボタンの文字は
    /// `DatePickerCell.todayText` で指定する。
    public let pickerCancelText: String?
    /// `pickerCancelText` と同じ選択面で、選んだ値を確定するボタン (完了) の文字。`nil` と空文字は未指定。
    ///
    /// iOS 26 以降で完了が記号 (✓) で描かれるときは、記号のまま変えず、渡した文字を読み上げにだけ使う。
    /// 未指定のときのカレンダーのシートは、アプリの翻訳にある `Done` の文字を使い、無ければ英語で表示する。
    /// 完了のボタンを持たない単一選択の PickerCell には効かない。ほかの扱いは `pickerCancelText` と同じ。
    public let pickerConfirmText: String?

    /// 任意フィールドを指定して `Theme` を生成する。
    public init(
        separatorColor: UIColor = Theme.defaultSeparatorColor,
        backgroundColor: UIColor = Theme.defaultBackgroundColor,
        cellBackgroundColor: UIColor = Theme.defaultCellBackgroundColor,
        selectedColor: UIColor = Theme.defaultSelectedColor,
        cellAccentColor: UIColor = Theme.defaultAccentColor,
        disabledTextColor: UIColor = Theme.defaultDisabledTextColor,
        scrollIndicatorVisible: Bool = true,
        rowHeight: Int = -1,
        hasUnevenRows: Bool = true,
        headerTextColor: UIColor = Theme.defaultHeaderTextColor,
        headerBackgroundColor: UIColor = Theme.defaultHeaderBackgroundColor,
        headerFontSize: Double = -1,
        headerFont: UIFont? = nil,
        headerHeight: Double = -1.0,
        footerTextColor: UIColor = Theme.defaultFooterTextColor,
        footerBackgroundColor: UIColor = Theme.defaultFooterBackgroundColor,
        footerFontSize: Double = -1,
        footerFont: UIFont? = nil,
        cellTitleColor: UIColor? = nil,
        cellTitleFont: UIFont? = nil,
        cellTitleFontSize: Double = -1.0,
        cellValueTextColor: UIColor? = nil,
        cellValueTextFont: UIFont? = nil,
        cellDescriptionColor: UIColor? = nil,
        cellDescriptionFont: UIFont? = nil,
        cellHintTextColor: UIColor? = nil,
        cellHintFont: UIFont? = nil,
        cellPlaceholderColor: UIColor? = nil,
        cellIconSize: CGFloat? = nil,
        cellIconRadius: CGFloat? = nil,
        cellTitleWrapRatio: Double? = nil,
        sectionMargin: NSDirectionalEdgeInsets? = nil,
        sectionCornerRadius: CGFloat? = nil,
        sectionBorderWidth: CGFloat? = nil,
        sectionBorderColor: UIColor? = nil,
        pickerAccentTextColor: UIColor? = nil,
        pickerConfirmButtonColor: UIColor? = nil,
        pickerCancelText: String? = nil,
        pickerConfirmText: String? = nil
    ) {
        self.separatorColor = separatorColor
        self.backgroundColor = backgroundColor
        self.cellBackgroundColor = cellBackgroundColor
        self.selectedColor = selectedColor
        self.cellAccentColor = cellAccentColor
        self.disabledTextColor = disabledTextColor
        self.scrollIndicatorVisible = scrollIndicatorVisible
        self.rowHeight = rowHeight
        self.hasUnevenRows = hasUnevenRows
        self.headerTextColor = headerTextColor
        self.headerBackgroundColor = headerBackgroundColor
        self.headerFontSize = headerFontSize
        self.headerFont = headerFont
        self.headerHeight = headerHeight
        self.footerTextColor = footerTextColor
        self.footerBackgroundColor = footerBackgroundColor
        self.footerFontSize = footerFontSize
        self.footerFont = footerFont
        self.cellTitleColor = cellTitleColor
        self.cellTitleFont = cellTitleFont
        self.cellTitleFontSize = cellTitleFontSize
        self.cellValueTextColor = cellValueTextColor
        self.cellValueTextFont = cellValueTextFont
        self.cellDescriptionColor = cellDescriptionColor
        self.cellDescriptionFont = cellDescriptionFont
        self.cellHintTextColor = cellHintTextColor
        self.cellHintFont = cellHintFont
        self.cellPlaceholderColor = cellPlaceholderColor
        self.cellIconSize = cellIconSize
        self.cellIconRadius = cellIconRadius
        self.cellTitleWrapRatio = cellTitleWrapRatio
        self.sectionMargin = sectionMargin
        self.sectionCornerRadius = sectionCornerRadius
        self.sectionBorderWidth = sectionBorderWidth
        self.sectionBorderColor = sectionBorderColor
        self.pickerAccentTextColor = pickerAccentTextColor
        self.pickerConfirmButtonColor = pickerConfirmButtonColor
        self.pickerCancelText = pickerCancelText
        self.pickerConfirmText = pickerConfirmText
    }

    // MARK: - Equatable 手動実装

    public static func == (lhs: Theme, rhs: Theme) -> Bool {
        return uiColorEqual(lhs.separatorColor, rhs.separatorColor)
            && uiColorEqual(lhs.backgroundColor, rhs.backgroundColor)
            && uiColorEqual(lhs.cellBackgroundColor, rhs.cellBackgroundColor)
            && uiColorEqual(lhs.selectedColor, rhs.selectedColor)
            && uiColorEqual(lhs.cellAccentColor, rhs.cellAccentColor)
            && uiColorEqual(lhs.disabledTextColor, rhs.disabledTextColor)
            && lhs.scrollIndicatorVisible == rhs.scrollIndicatorVisible
            && lhs.rowHeight == rhs.rowHeight
            && lhs.hasUnevenRows == rhs.hasUnevenRows
            && uiColorEqual(lhs.headerTextColor, rhs.headerTextColor)
            && uiColorEqual(lhs.headerBackgroundColor, rhs.headerBackgroundColor)
            && lhs.headerFontSize == rhs.headerFontSize
            && uiFontEqualOptional(lhs.headerFont, rhs.headerFont)
            && lhs.headerHeight == rhs.headerHeight
            && uiColorEqual(lhs.footerTextColor, rhs.footerTextColor)
            && uiColorEqual(lhs.footerBackgroundColor, rhs.footerBackgroundColor)
            && lhs.footerFontSize == rhs.footerFontSize
            && uiFontEqualOptional(lhs.footerFont, rhs.footerFont)
            && uiColorEqualOptional(lhs.cellTitleColor, rhs.cellTitleColor)
            && uiFontEqualOptional(lhs.cellTitleFont, rhs.cellTitleFont)
            && lhs.cellTitleFontSize == rhs.cellTitleFontSize
            && uiColorEqualOptional(lhs.cellValueTextColor, rhs.cellValueTextColor)
            && uiFontEqualOptional(lhs.cellValueTextFont, rhs.cellValueTextFont)
            && uiColorEqualOptional(lhs.cellDescriptionColor, rhs.cellDescriptionColor)
            && uiFontEqualOptional(lhs.cellDescriptionFont, rhs.cellDescriptionFont)
            && uiColorEqualOptional(lhs.cellHintTextColor, rhs.cellHintTextColor)
            && uiFontEqualOptional(lhs.cellHintFont, rhs.cellHintFont)
            && uiColorEqualOptional(lhs.cellPlaceholderColor, rhs.cellPlaceholderColor)
            && lhs.cellIconSize == rhs.cellIconSize
            && lhs.cellIconRadius == rhs.cellIconRadius
            && titleWrapRatioEqual(lhs.cellTitleWrapRatio, rhs.cellTitleWrapRatio)
            && lhs.sectionMargin == rhs.sectionMargin
            && lhs.sectionCornerRadius == rhs.sectionCornerRadius
            && lhs.sectionBorderWidth == rhs.sectionBorderWidth
            && uiColorEqualOptional(lhs.sectionBorderColor, rhs.sectionBorderColor)
            && uiColorEqualOptional(lhs.pickerAccentTextColor, rhs.pickerAccentTextColor)
            && uiColorEqualOptional(lhs.pickerConfirmButtonColor, rhs.pickerConfirmButtonColor)
            && lhs.pickerCancelText == rhs.pickerCancelText
            && lhs.pickerConfirmText == rhs.pickerConfirmText
    }

    /// 折り返しの比率の等価判定。NaN どうしは等しいとみなす。
    ///
    /// `Double` の `==` のままでは NaN を持つ `Theme` が自分自身とも等しくならず、同じ `Theme` の適用を
    /// 省く判定が効かない。Store を監視する SwiftUI の画面では、適用と再評価が止まらなくなる。
    private static func titleWrapRatioEqual(_ lhs: Double?, _ rhs: Double?) -> Bool {
        if let lhs, let rhs, lhs.isNaN, rhs.isNaN { return true }
        return lhs == rhs
    }
}

// MARK: - 既定色プリセット

extension Theme {
    /// separator の既定色。ライトはシステム標準の灰色（おおよそ #C8C7CC）、ダークは #38383A。
    public static let defaultSeparatorColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkSeparatorColorValue
            : UIColor(red: 0.78, green: 0.78, blue: 0.80, alpha: 1.0)
    }
    /// 選択時の背景の既定色。ライトはグレー（おおよそ #D9D9D9）、ダークは #2C2C2E。
    public static let defaultSelectedColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkSelectedColorValue
            : UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1.0)
    }
    /// アクセント既定色。ライトはシステム強調色相当の青（おおよそ #007AFF）、ダークは #0A84FF。
    public static let defaultAccentColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkAccentColorValue
            : UIColor(red: 0.0, green: 0.478, blue: 1.0, alpha: 1.0)
    }
    /// ヘッダ既定背景色。ライト・ダークとも透明で、何も指定しない Header には list 下地が見える。
    ///
    /// 他の既定色と同じ「両外観の値を持つ色」の形を保つ。これにより等価性の扱いも他の既定色と揃う
    /// ため、この定数を明示した Theme は既定 Theme と等価になり、同じ見た目の固定色を明示した
    /// Theme は等価にならない。
    public static let defaultHeaderBackgroundColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkHeaderBackgroundColorValue
            : Theme.lightHeaderBackgroundColorValue
    }
    /// フッタ既定背景色（ヘッダ既定背景色と同じ）
    public static let defaultFooterBackgroundColor: UIColor = defaultHeaderBackgroundColor
    /// ヘッダ既定テキスト色。ライトは灰色（おおよそ #6D6D72）、ダークは #8E8E93。
    public static let defaultHeaderTextColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkHeaderTextColorValue
            : UIColor(red: 0.43, green: 0.43, blue: 0.45, alpha: 1.0)
    }
    /// フッタ既定テキスト色。ライトは灰色（おおよそ #6D6D72）、ダークは #8E8E93。
    public static let defaultFooterTextColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkFooterTextColorValue
            : UIColor(red: 0.43, green: 0.43, blue: 0.45, alpha: 1.0)
    }
    /// SettingsView 全体の既定背景色。ライトは白、ダークは黒。
    public static let defaultBackgroundColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkBackgroundColorValue
            : UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    }
    /// Cell の既定背景色。ライトは白、ダークは #1C1C1E。
    public static let defaultCellBackgroundColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkCellBackgroundColorValue
            : UIColor.white
    }
    /// `isEnabled = false` 時のテキスト色。ライトはやや薄い灰色（おおよそ #999999）、ダークは #636366。
    public static let defaultDisabledTextColor = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? Theme.darkDisabledTextColorValue
            : UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
    }

    // MARK: - Cell 全体既定 / フォールバック先既定値（内部の実効値解決と共有）

    /// `cellTitleColor` 未指定時のフォールバック色（`UIColor.label`）。
    public static let defaultCellTitleColor: UIColor = .label
    /// `cellTitleFont` 未指定時のフォールバックフォント（body スタイル）。
    public static let defaultCellTitleFont: UIFont = UIFont.preferredFont(forTextStyle: .body)
    /// `cellDescriptionColor` 未指定時のフォールバック色（`UIColor.secondaryLabel`）。
    public static let defaultCellDescriptionColor: UIColor = .secondaryLabel
    /// `cellDescriptionFont` 未指定時のフォールバックフォント（footnote スタイル）。
    public static let defaultCellDescriptionFont: UIFont = UIFont.preferredFont(forTextStyle: .footnote)
    /// `cellHintFont` 未指定時のフォールバックフォント（footnote スタイル）。
    public static let defaultCellHintFont: UIFont = UIFont.preferredFont(forTextStyle: .footnote)
    /// `cellIconSize` 未指定時のフォールバック値（24pt）。
    public static let defaultCellIconSize: CGFloat = 24.0
    /// `cellIconRadius` 未指定時のフォールバック値（0pt = 角丸なし）。
    public static let defaultCellIconRadius: CGFloat = 0.0
    /// ButtonCell の `titleColor` 4 段解決で「いずれも未指定」のときに使う既定色（`.systemBlue`）。
    ///
    /// 通常 Cell の `cellTitleColor` 既定 (`UIColor.label`) と異なり、ButtonCell は
    /// 「tappable に見えるよう慣習的に青色を使う」運用のためここで分離する。
    /// ButtonCell の title 色は `ButtonCell.titleColor` → `CellStyle.titleColor` → `Theme.cellTitleColor` → 本値
    /// の順で解決される。
    public static let defaultButtonTitleColor: UIColor = .systemBlue
    /// Section / Root Header / Footer のテキストフォントの既定（`UIListContentConfiguration.cell()` の
    /// text 既定相当 = footnote スタイル）。`Theme.headerFont` / `Theme.footerFont` が `nil` のときの
    /// フォールバック先。`headerFontSize` / `footerFontSize` が `> 0` のときは pointSize が上書きされる。
    public static let defaultHeaderFooterFont: UIFont = UIFont.preferredFont(forTextStyle: .footnote)
}

// MARK: - 既定色の生値（core/ADR-0030。ダーク外観の値と、両外観で透明な Header / Footer 背景 (core/ADR-0032)。Android の KsThemePalette と同じ値を置く）

extension Theme {
    /// `0xRRGGBB` 形式の値から不透明な `UIColor` を作る。
    private static func opaqueColor(_ rgb: UInt32) -> UIColor {
        return UIColor(
            red: CGFloat((rgb >> 16) & 0xFF) / 255.0,
            green: CGFloat((rgb >> 8) & 0xFF) / 255.0,
            blue: CGFloat(rgb & 0xFF) / 255.0,
            alpha: 1.0
        )
    }

    /// ダークの SettingsView 全体の下地。
    internal static let darkBackgroundColorValue = Theme.opaqueColor(0x000000)
    /// ダークの Cell 背景。
    internal static let darkCellBackgroundColorValue = Theme.opaqueColor(0x1C1C1E)
    /// ダークの separator。
    internal static let darkSeparatorColorValue = Theme.opaqueColor(0x38383A)
    /// ダークの選択時の背景。
    internal static let darkSelectedColorValue = Theme.opaqueColor(0x2C2C2E)
    /// ダークのアクセント色。
    internal static let darkAccentColorValue = Theme.opaqueColor(0x0A84FF)
    /// ダークの `isEnabled = false` の文字色。
    internal static let darkDisabledTextColorValue = Theme.opaqueColor(0x636366)
    /// ライトの Header 背景。透明であり、下に敷かれた list 下地がそのまま見える。
    internal static let lightHeaderBackgroundColorValue = UIColor.clear
    /// ダークの Header 背景。ライトと同じく透明。
    internal static let darkHeaderBackgroundColorValue = UIColor.clear
    /// ダークの Footer 背景。
    internal static let darkFooterBackgroundColorValue = Theme.darkHeaderBackgroundColorValue
    /// ダークの Header 文字。
    internal static let darkHeaderTextColorValue = Theme.opaqueColor(0x8E8E93)
    /// ダークの Footer 文字。
    internal static let darkFooterTextColorValue = Theme.opaqueColor(0x8E8E93)
}

// MARK: - 選択面の取消・完了ボタンの描かれ方と色の選び分け

extension Theme {
    /// 実行中のアプリで `.done` のバーボタンが塗りの丸と ✓ で描かれるか。
    ///
    /// `.cancel` のバーボタンも同じ条件で記号 (✕) になる。偽のときは、どちらも文字だけで描かれる。
    ///
    /// 実行中の OS のメジャーバージョンと、`Bundle.main` の Info.plist の
    /// `UIDesignRequiresCompatibility` から `drawsFilledConfirmButton(osMajorVersion:requiresCompatibility:)`
    /// で判定する。
    internal static var drawsFilledConfirmButton: Bool {
        return drawsFilledConfirmButton(
            osMajorVersion: ProcessInfo.processInfo.operatingSystemVersion.majorVersion,
            requiresCompatibility: requiresDesignCompatibility(infoDictionary: Bundle.main.infoDictionary)
        )
    }

    /// `.done` のバーボタンが塗りの丸と ✓ で描かれるかを、OS のメジャーバージョンと
    /// `UIDesignRequiresCompatibility` の値から判定する。
    ///
    /// - iOS 25 以前: 文字だけ
    /// - iOS 26: 設定が `true` なら従来の見た目で文字だけ、それ以外は塗り
    /// - iOS 27 以降: 設定は効かず、塗り
    ///
    /// ナビゲーションバーと `UIToolbar` (`inputAccessoryView` に載せたものを含む) の両方で
    /// 同じ描き分けになる。古い SDK でビルドしたアプリが iOS 26 で従来の見た目になる場合は、
    /// 実行時に判定する公開の手段が無いため扱わない (塗りとして判定する)。
    internal static func drawsFilledConfirmButton(osMajorVersion: Int, requiresCompatibility: Bool) -> Bool {
        if osMajorVersion >= 27 {
            return true
        }
        if osMajorVersion == 26 {
            return !requiresCompatibility
        }
        return false
    }

    /// Info.plist の `UIDesignRequiresCompatibility` が真かを読む。キーが無ければ `false`。
    ///
    /// 真偽値で書かれた値に加え、文字列で書かれた値 (`YES` / `true` など) も真として読む。
    internal static func requiresDesignCompatibility(infoDictionary: [String: Any]?) -> Bool {
        switch infoDictionary?["UIDesignRequiresCompatibility"] {
        case let value as Bool:
            return value
        case let value as String:
            return (value as NSString).boolValue
        default:
            return false
        }
    }

    /// 選択面の完了ボタンへ付ける色の Theme の指定。どちらも未指定なら `nil` を返す。
    ///
    /// 塗りで描かれる完了は `pickerConfirmButtonColor`、文字だけで描かれる完了は
    /// `pickerAccentTextColor` を使う。`nil` のときの色の決め方は呼び出し元の選択面が持つ。
    ///
    /// - Parameter isFilled: 完了ボタンが塗りで描かれるか。既定は実行中のアプリでの描き分け
    ///   (`drawsFilledConfirmButton`)。
    internal func pickerConfirmButtonTint(isFilled: Bool = Theme.drawsFilledConfirmButton) -> UIColor? {
        return isFilled ? pickerConfirmButtonColor : pickerAccentTextColor
    }
}

// MARK: - UIColor / UIFont 比較ヘルパ

/// `UIColor.isEqual(_:)` ベースの等価判定。
@inline(__always)
internal func uiColorEqual(_ lhs: UIColor, _ rhs: UIColor) -> Bool {
    return lhs.isEqual(rhs)
}

/// Optional 版の `UIColor` 等価判定。
@inline(__always)
internal func uiColorEqualOptional(_ lhs: UIColor?, _ rhs: UIColor?) -> Bool {
    switch (lhs, rhs) {
    case (nil, nil): return true
    case (let l?, let r?): return l.isEqual(r)
    default: return false
    }
}

/// `UIFont.isEqual(_:)` ベースの等価判定。
@inline(__always)
internal func uiFontEqual(_ lhs: UIFont, _ rhs: UIFont) -> Bool {
    return lhs.isEqual(rhs)
}

/// Optional 版の `UIFont` 等価判定。
@inline(__always)
internal func uiFontEqualOptional(_ lhs: UIFont?, _ rhs: UIFont?) -> Bool {
    switch (lhs, rhs) {
    case (nil, nil): return true
    case (let l?, let r?): return l.isEqual(r)
    default: return false
    }
}
#endif
