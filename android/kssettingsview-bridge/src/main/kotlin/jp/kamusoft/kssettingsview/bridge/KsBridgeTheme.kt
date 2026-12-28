package jp.kamusoft.kssettingsview.bridge

import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.ui.unit.dp
import jp.kamusoft.kssettingsview.ui.Theme

/**
 * Theme を interop 境界で輸送する DTO。
 *
 * 項目は Native の `Theme` の公開項目と 1 対 1 で対応する。色は ARGB を詰めた 32bit 整数、
 * フォントは [KsBridgeFont] の記述子、寸法とフラグは数値で表し、`null` は「未指定」を意味する
 * （maui/ADR-0004）。未指定の項目は `Theme` 側の未指定（既定値）として扱われる。
 *
 * この DTO は輸送専用であり、利用者向けの Theme 公開契約ではない。
 *
 * comment-policy:allow — bridge は MAUI binding 専用の非公開の輸送面であり、ADR 参照を設計根拠として残す。
 */
class KsBridgeTheme {

    // MARK: - 全体背景・装飾

    /** セパレータ色（ARGB） */
    var separatorColor: Int? = null

    /** SettingsView 自身の背景色（ARGB） */
    var backgroundColor: Int? = null

    /** Cell 既定背景色（ARGB） */
    var cellBackgroundColor: Int? = null

    /** Cell 選択時の背景色（ARGB） */
    var selectedColor: Int? = null

    /** アクセント色（ARGB） */
    var cellAccentColor: Int? = null

    /** 無効時のテキスト置換色（ARGB） */
    var disabledTextColor: Int? = null

    /** スクロールインジケータ表示 */
    var scrollIndicatorVisible: Boolean? = null

    // MARK: - 行高さ

    /** 行高さ基準値（論理単位、整数） */
    var rowHeight: Int? = null

    /** 可変高さフラグ */
    var hasUnevenRows: Boolean? = null

    // MARK: - Header / Footer

    /** Section ヘッダのテキスト色（ARGB） */
    var headerTextColor: Int? = null

    /** Section ヘッダの背景色（ARGB） */
    var headerBackgroundColor: Int? = null

    /** Section ヘッダ既定フォントサイズ（論理単位） */
    var headerFontSize: Double? = null

    /** Section ヘッダ既定フォント */
    var headerFont: KsBridgeFont? = null

    /** Section ヘッダの既定高さ（論理単位） */
    var headerHeight: Double? = null

    /** Section フッタのテキスト色（ARGB） */
    var footerTextColor: Int? = null

    /** Section フッタの背景色（ARGB） */
    var footerBackgroundColor: Int? = null

    /** Section フッタ既定フォントサイズ（論理単位） */
    var footerFontSize: Double? = null

    /** Section フッタ既定フォント */
    var footerFont: KsBridgeFont? = null

    // MARK: - Cell 全体既定

    /** Cell タイトル既定色（ARGB） */
    var cellTitleColor: Int? = null

    /** Cell タイトル既定フォント */
    var cellTitleFont: KsBridgeFont? = null

    /** Cell タイトル既定フォントサイズ（論理単位） */
    var cellTitleFontSize: Double? = null

    /** valueText 既定色（ARGB） */
    var cellValueTextColor: Int? = null

    /** valueText 既定フォント */
    var cellValueTextFont: KsBridgeFont? = null

    /** description 既定色（ARGB） */
    var cellDescriptionColor: Int? = null

    /** description 既定フォント */
    var cellDescriptionFont: KsBridgeFont? = null

    /** hintText 既定色（ARGB） */
    var cellHintTextColor: Int? = null

    /** hintText 既定フォント */
    var cellHintFont: KsBridgeFont? = null

    /** `EntryCell` の placeholder 既定色（ARGB） */
    var cellPlaceholderColor: Int? = null

    /** アイコン既定サイズ（dp） */
    var cellIconSize: Double? = null

    /** アイコン既定角丸半径（dp） */
    var cellIconRadius: Double? = null

    /** title と valueText を折り返すときの、title に割り当てる幅の比率 */
    var cellTitleWrapRatio: Double? = null

    // MARK: - Section 装飾

    /**
     * Section 単位の外側余白の上成分（dp）。
     *
     * 余白の 4 成分は全体で 1 つの指定として扱う。1 つでも `null` なら余白全体が未指定になる。
     */
    var sectionMarginTop: Double? = null

    /** Section 単位の外側余白の start 成分（dp） */
    var sectionMarginLeading: Double? = null

    /** Section 単位の外側余白の下成分（dp） */
    var sectionMarginBottom: Double? = null

    /** Section 単位の外側余白の end 成分（dp） */
    var sectionMarginTrailing: Double? = null

    /** Section の箱の角丸半径（dp） */
    var sectionCornerRadius: Double? = null

    /** Section の箱のボーダー幅（dp） */
    var sectionBorderWidth: Double? = null

    /** Section の箱のボーダー色（ARGB） */
    var sectionBorderColor: Int? = null

    // MARK: - 選択面

    /** 選択面の地に直接載る操作と強調の文字色（ARGB） */
    var pickerAccentTextColor: Int? = null

    /** 選択面の塗りで描かれる確定ボタンの塗りの色（ARGB） */
    var pickerConfirmButtonColor: Int? = null

    /** 選択面の塗りで描かれる確定ボタンの上に載る文字色（ARGB） */
    var pickerConfirmButtonTextColor: Int? = null

    /** 選択面の取消の文字 */
    var pickerCancelText: String? = null

    /** 選択面の確定の文字 */
    var pickerConfirmText: String? = null

    /**
     * DTO から Native の `Theme` を解決する。
     *
     * 未指定（`null`）の色は native の未指定表現（`Color.Unspecified`）へ写し、外観に応じた既定への
     * 解決は native 側に委ねる。ここで固定の既定色を埋めると、ダーク外観での既定色の追随が効かなく
     * なる。色以外の未指定は `Theme` の既定値を用いる。
     */
    @JvmSynthetic
    internal fun resolve(): Theme {
        val base = Theme()
        return Theme(
            separatorColor = KsBridgeColor.color(separatorColor),
            backgroundColor = KsBridgeColor.color(backgroundColor),
            cellBackgroundColor = KsBridgeColor.color(cellBackgroundColor),
            selectedColor = KsBridgeColor.color(selectedColor),
            cellAccentColor = KsBridgeColor.color(cellAccentColor),
            disabledTextColor = KsBridgeColor.color(disabledTextColor),
            scrollIndicatorVisible = scrollIndicatorVisible ?: base.scrollIndicatorVisible,
            rowHeight = rowHeight ?: base.rowHeight,
            hasUnevenRows = hasUnevenRows ?: base.hasUnevenRows,
            headerTextColor = KsBridgeColor.color(headerTextColor),
            headerBackgroundColor = KsBridgeColor.color(headerBackgroundColor),
            headerFontSize = headerFontSize ?: base.headerFontSize,
            headerFont = headerFont?.resolve(),
            headerHeight = headerHeight ?: base.headerHeight,
            footerTextColor = KsBridgeColor.color(footerTextColor),
            footerBackgroundColor = KsBridgeColor.color(footerBackgroundColor),
            footerFontSize = footerFontSize ?: base.footerFontSize,
            footerFont = footerFont?.resolve(),
            cellTitleColor = KsBridgeColor.color(cellTitleColor),
            cellTitleFont = cellTitleFont?.resolve(),
            cellTitleFontSize = cellTitleFontSize ?: base.cellTitleFontSize,
            cellValueTextColor = KsBridgeColor.color(cellValueTextColor),
            cellValueTextFont = cellValueTextFont?.resolve(),
            cellDescriptionColor = KsBridgeColor.color(cellDescriptionColor),
            cellDescriptionFont = cellDescriptionFont?.resolve(),
            cellHintTextColor = KsBridgeColor.color(cellHintTextColor),
            cellHintFont = cellHintFont?.resolve(),
            cellPlaceholderColor = KsBridgeColor.color(cellPlaceholderColor),
            cellIconSize = cellIconSize?.dp,
            cellIconRadius = cellIconRadius?.dp,
            sectionMargin = resolveSectionMargin(),
            sectionCornerRadius = sectionCornerRadius?.dp,
            sectionBorderWidth = sectionBorderWidth?.dp,
            sectionBorderColor = KsBridgeColor.color(sectionBorderColor),
            pickerAccentTextColor = KsBridgeColor.color(pickerAccentTextColor),
            pickerConfirmButtonColor = KsBridgeColor.color(pickerConfirmButtonColor),
            pickerConfirmButtonTextColor = KsBridgeColor.color(pickerConfirmButtonTextColor),
            cellTitleWrapRatio = cellTitleWrapRatio,
            pickerCancelText = pickerCancelText,
            pickerConfirmText = pickerConfirmText,
        )
    }

    /**
     * margin の論理 4 成分から方向対応型を組み立てる。
     *
     * 4 成分は余白全体で 1 つの指定であり、1 つでも未指定なら余白全体を未指定として解決する。
     * 成分の値は検証せずそのまま運ぶ（負値・非有限の正規化は描画時の責務）ため、
     * 「0 以上」を構築時に要求する Compose 標準のファクトリではなく [KsBridgeSectionMargin] を使う。
     */
    private fun resolveSectionMargin(): PaddingValues? {
        val top = sectionMarginTop ?: return null
        val start = sectionMarginLeading ?: return null
        val bottom = sectionMarginBottom ?: return null
        val end = sectionMarginTrailing ?: return null
        return KsBridgeSectionMargin(
            start = start.dp,
            top = top.dp,
            end = end.dp,
            bottom = bottom.dp,
        )
    }
}
