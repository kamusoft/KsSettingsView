package jp.kamusoft.kssettingsview.ui

import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.Dp

/**
 * SettingsView 全体に適用される論理スタイル（UI 層所属）。
 *
 * フィールド型は Compose Native 型 `androidx.compose.ui.graphics.Color` /
 * `androidx.compose.ui.text.TextStyle` / `androidx.compose.ui.unit.Dp` を直接保持する。
 * `KsColor` / `KsFont` のような独自論理表現を経由しないため、利用者は Compose の慣れた色・
 * フォント API をそのまま渡せる。
 *
 * Compose `Color` は `@JvmInline value class Color(val value: ULong)` であり、
 * `data class` のフィールドとして自然に `equals` / `hashCode` に参加する。
 * `TextStyle` は通常のクラスだが `equals` を実装しているため `data class` フィールドとして
 * 利用可能。
 *
 * 色フィールドの未指定は `Color.Unspecified` で表す。既定値はすべて `Color.Unspecified` であり、
 * 未指定の色は描画時に現在の外観（ライト / ダーク）の既定セットへ解決される。
 * 既定セットは [KsSettingsViewDefaults] の factory が返す。「既定へ戻す」意図では
 * `Color.Unspecified` を渡す。色以外（フォント・寸法・余白）の未指定は `null` で表す。
 *
 * 「Cell 全体既定」フィールド群（`cellTitleColor` / `cellDescriptionColor` 等）は
 * 個別 Cell の `CellStyle.X` が未指定のときの **フォールバック値** として `EffectiveStyle`
 * 経由で参照される（解決順序: `CellStyle.X` → `Theme.cellX` → 外観の既定セット）。
 *
 * `cellTitleFontSize` は `cellTitleFont` と並立する独立 `Double` フィールドで、
 * `> 0` のとき `cellTitleFont.fontSize` を **上書き** する（オリジナル
 * `AiForms.Maui.SettingsView.SettingsView.CellTitleFontSize` との運用互換のため）。
 *
 * 注意（`TextStyle?` 経由の等価性）：
 *   本 `data class` の自動生成 `equals` は Compose `TextStyle.equals` に委譲する。
 *   Compose `TextStyle` の `equals` は内部の `SpanStyle` / `ParagraphStyle` を比較し、
 *   `Color` / `fontWeight` / `fontSize` などの value class 系の差分は安定して検出できる。
 *   ただし `FontFamily` / `Brush` は実装上一部参照比較に依存することがあるため、
 *   Compose のメジャーアップグレード時には挙動回帰に注意する。
 *
 * Theme は Core ではなく UI 層に属し、色・フォント・サイズを Compose の Native 型
 * （`Color` / `TextStyle` / `Dp`）で保持する。
 *
 * フォントの `TextStyle` のうち文字に効くのは、書体（`fontFamily`）・太さ（`fontWeight`）・
 * 斜体（`fontStyle`）・大きさ（`fontSize`）である。効く書体の範囲は [CellStyle] のフォントと同じ。
 *
 * @property separatorColor セパレータ色（`Color.Unspecified` は未指定 → 外観の既定セット。以降の色フィールドも同じ）
 * @property backgroundColor SettingsView（`RecyclerView`）自身の背景色。`cellBackgroundColor` とは独立
 * @property cellBackgroundColor Cell 既定背景色
 * @property selectedColor Cell 選択時の背景色
 * @property cellAccentColor アクセント色（選択系 Cell の着色既定値）
 * @property disabledTextColor `isEnabled = false` 時のテキスト置換色
 * @property scrollIndicatorVisible スクロールインジケータ表示
 * @property rowHeight 行高さ基準値（論理単位、整数）。`-1` は未指定
 * @property hasUnevenRows 可変高さフラグ（`true` で個別 Cell ごとに可変 + 最低高さ保証、`false` で全 Cell 一律固定）。
 *   既定値は `true`（Auto 高さ + 下限保証）。これはオリジナル AiForms Android
 *   （`AiRecyclerView.UpdateRowHeight()` が `RowHeight = -1` のとき `60` を自動セットしつつ
 *   `cellbaseview.axml` 上は MinHeight 扱い）の挙動踏襲。
 *   「全 Cell を一律固定高さで揃えたい」場合のみ `Theme(hasUnevenRows = false)` を明示指定する。
 * @property headerTextColor Section ヘッダのテキスト色
 * @property headerBackgroundColor Section ヘッダの背景色
 * @property headerFontSize Section ヘッダ既定フォントサイズ（論理単位、`-1` は未指定）
 * @property headerFont Section ヘッダ既定フォント（family / weight / 装飾を含む。`null` は未指定）
 * @property headerHeight Section ヘッダの既定高さ（論理単位）。`-1.0` は未指定（自動）
 * @property footerTextColor Section フッタのテキスト色
 * @property footerBackgroundColor Section フッタの背景色
 * @property footerFontSize Section フッタ既定フォントサイズ（論理単位、`-1` は未指定）
 * @property footerFont Section フッタ既定フォント（`null` は未指定）
 * @property cellTitleColor Cell タイトル既定色（`Color.Unspecified` は未指定 → 外観の既定セット）
 * @property cellTitleFont Cell タイトル既定フォント（`null` は未指定 → プラットフォーム既定）
 * @property cellTitleFontSize Cell タイトル既定フォントサイズ（独立 `Double`、`-1.0` は未指定）。
 *   `> 0` のとき `cellTitleFont.fontSize` を上書きする
 * @property cellValueTextColor valueText 既定色。`Color.Unspecified` は未指定 → `cellTitleColor` 等にフォールバック
 * @property cellValueTextFont valueText 既定フォント。`null` は未指定 → `cellTitleFont` 等にフォールバック
 * @property cellDescriptionColor description 既定色。`Color.Unspecified` は未指定 → 外観の既定セット
 * @property cellDescriptionFont description 既定フォント。`null` は未指定 → caption 系にフォールバック
 * @property cellHintTextColor hintText 既定色。`Color.Unspecified` は未指定 → `cellAccentColor` にフォールバック
 * @property cellHintFont hintText 既定フォント。`null` は未指定 → footnote 相当にフォールバック
 * @property cellIconSize アイコンの既定サイズ（正方形の一辺 dp）。`null` は未指定 → 24dp
 * @property cellIconRadius アイコンの既定角丸半径（dp）。`null` は未指定 → 0dp（角丸なし）
 * @property sectionMargin Section 単位（Header・Cell の箱・Footer を一体とした表示単位）の**外側**余白。
 *   水平成分は start / end 基準で解釈する。`null` は未指定 → style ごとの既定
 *   （[SectionBoxMetrics] が解決する）。等価比較は `PaddingValues` の `equals` に委譲するため、
 *   可変な独自 `PaddingValues` 実装を同一参照のまま書き換えた場合の再描画は保証しない
 * @property sectionCornerRadius Modern の箱の角丸半径。`null` は未指定 → style ごとの既定
 * @property sectionBorderWidth Modern の箱のボーダー幅。`null` は未指定 → 実効 0dp（ボーダーなし）
 * @property sectionBorderColor Modern の箱のボーダー色。`Color.Unspecified` は未指定 → 実効透明
 * @property cellPlaceholderColor `EntryCell` の placeholder 既定色。`Color.Unspecified` は未指定 → プラットフォーム既定
 *   （同梱テーマの hint 色。現在の外観で解決される）にフォールバックし、ライブラリ独自の既定色を持ち込まない
 * @property pickerAccentTextColor PickerCell / NumberPickerCell / TimePickerCell / DatePickerCell の選択面で、
 *   地に直接載る操作と強調の文字色。効くのはシートのヘッダーの取消、「今日」の文字、ホイールで選択中の行の文字、
 *   カレンダーの操作行（取消・今日・確定）と年の一覧の「今年」の文字。指定すると Cell の `accentColor` と
 *   `CellStyle.accentColor` より優先する（`DatePickerCell.androidButtonColor` を指定したホイール型の取消だけは
 *   `androidButtonColor` が優先する）。選択の印・ホイールの選択中の帯・「今日」の枠・カレンダーの選択日と
 *   選択中の年の塗り・今日の日付の枠・入力欄の枠とキャレットには効かず、アクセントの色のまま描く。
 *   今年が選択中の年でもあるときは、指定しても選択中の年の文字の色（アクセントの色の塗りの上の黒か白）で描く。
 *   `Color.Unspecified` は未指定 → アクセントの色（Cell の `accentColor` → `CellStyle.accentColor` →
 *   `cellAccentColor`）。外観（ライト / ダーク）の変更でライブラリが置き換えることはない
 * @property pickerConfirmButtonColor 選択面の塗りで描かれる確定ボタン（複数選択の PickerCell・NumberPickerCell・
 *   TimePickerCell・ホイール型の DatePickerCell のシートの確定）の塗りの色。指定すると Cell の `accentColor` と
 *   `CellStyle.accentColor` より優先する（`DatePickerCell.androidButtonColor` を指定したホイール型だけは
 *   `androidButtonColor` が優先する）。カレンダー型の確定は文字だけのボタンなので効かない。
 *   `Color.Unspecified` は未指定 → アクセントの色。外観の変更でライブラリが置き換えることはない
 * @property pickerConfirmButtonTextColor 選択面の塗りで描かれる確定ボタンの上に載る文字色。効く所は
 *   [pickerConfirmButtonColor] と同じで、`androidButtonColor` を指定しても効く。
 *   `Color.Unspecified` は未指定 → [backgroundColor] の解決値。外観の変更でライブラリが置き換えることはない
 * @property cellTitleWrapRatio title と `valueText` が 1 行に並ばない行で、title に割り当てる幅の比率（0〜1）。
 *   `null` は未指定。
 *
 *   指定すると、title も `valueText` も省略せずに折り返す。未指定のときは、どちらも 1 行で描き、
 *   収まらない分は末尾を省略する。指定したときの幅の使い方は行によって変わる:
 *
 *   - title と `valueText` が 1 行に並ぶ行: 比率を使わず、未指定のときと同じに並べる
 *   - 並ばない行: アイコンと、スイッチや矢印などを除いた幅を、比率で title と `valueText` に分ける。
 *     片方が使い切らない幅は、もう片方が使う
 *   - `valueText` を持たない行（空文字を含む）: 比率の値に関わらず、スイッチや矢印などの手前まで
 *     全部の幅を title が使う
 *   - `EntryCell`: 比率は title の幅の上限になり、残りの幅を入力欄が使う。入力欄の行数は変わらない
 *
 *   描画には 0.1〜0.9 に丸めた値を使う。0 や 1 を指定しても、title と値のどちらも消えない。
 *   NaN と無限大は未指定として扱う。
 *
 *   [hasUnevenRows] が `true` なら、行は折り返した文字が全部見える高さに伸びる。`false` の
 *   固定の高さでは、折り返しても行は伸びないので、収まる高さを指定する。[CustomCell] には効かない
 * @property pickerCancelText PickerCell / NumberPickerCell / TimePickerCell / DatePickerCell の選択面を、確定せずに
 *   閉じる操作の文字。アプリの表示言語が端末の言語と違うときなどに、アプリの文字へ替えるために使う。
 *   渡した文字をそのまま 1 行で表示し、読み上げにも使うので、短い語を渡す。`null` と空文字は未指定 → 端末の言語の OS の文字。
 *   月・曜日・午前と午後の言語はこの項目では変わらず、端末の言語と地域に従う。「今日」の操作の文字は
 *   `DatePickerCell.todayText` で指定する。表示中の選択面の文字は変わらず、次に開いたときから効く
 * @property pickerConfirmText [pickerCancelText] と同じ選択面で、選んだ値を確定する操作の文字。
 *   確定の操作を持たない単一選択の PickerCell には効かない。`null` と空文字は未指定 → 端末の言語の OS の文字。
 *   ほかの扱いは [pickerCancelText] と同じ
 */
public data class Theme(
    val separatorColor: Color = Color.Unspecified,
    val backgroundColor: Color = Color.Unspecified,
    val cellBackgroundColor: Color = Color.Unspecified,
    val selectedColor: Color = Color.Unspecified,
    val cellAccentColor: Color = Color.Unspecified,
    val disabledTextColor: Color = Color.Unspecified,
    val scrollIndicatorVisible: Boolean = true,
    val rowHeight: Int = -1,
    val hasUnevenRows: Boolean = true,
    val headerTextColor: Color = Color.Unspecified,
    val headerBackgroundColor: Color = Color.Unspecified,
    val headerFontSize: Double = -1.0,
    val headerFont: TextStyle? = null,
    val headerHeight: Double = -1.0,
    val footerTextColor: Color = Color.Unspecified,
    val footerBackgroundColor: Color = Color.Unspecified,
    val footerFontSize: Double = -1.0,
    val footerFont: TextStyle? = null,
    val cellTitleColor: Color = Color.Unspecified,
    val cellTitleFont: TextStyle? = null,
    val cellTitleFontSize: Double = -1.0,
    val cellValueTextColor: Color = Color.Unspecified,
    val cellValueTextFont: TextStyle? = null,
    val cellDescriptionColor: Color = Color.Unspecified,
    val cellDescriptionFont: TextStyle? = null,
    val cellHintTextColor: Color = Color.Unspecified,
    val cellHintFont: TextStyle? = null,
    val cellIconSize: Dp? = null,
    val cellIconRadius: Dp? = null,
    val sectionMargin: PaddingValues? = null,
    val sectionCornerRadius: Dp? = null,
    val sectionBorderWidth: Dp? = null,
    val sectionBorderColor: Color = Color.Unspecified,
    val cellPlaceholderColor: Color = Color.Unspecified,
    // 選択面の色は Theme だけに置き、Cell 固有と CellStyle の accentColor より優先する (core/ADR-0038)
    val pickerAccentTextColor: Color = Color.Unspecified,
    val pickerConfirmButtonColor: Color = Color.Unspecified,
    val pickerConfirmButtonTextColor: Color = Color.Unspecified,
    // 折り返しの指定は画面全体で揃える項目として Theme だけに置く (core/ADR-0039)
    val cellTitleWrapRatio: Double? = null,
    // 選択面の操作の文字は、選択面の色 (core/ADR-0038) と同じく Theme だけに置く
    val pickerCancelText: String? = null,
    val pickerConfirmText: String? = null,
) {
    public companion object {

        /** `cellIconSize` 未指定時のフォールバックサイズ（24dp 相当のスカラー値、Dp は呼び出し側で解釈）。 */
        public const val DEFAULT_CELL_ICON_SIZE_DP_VALUE: Float = 24.0f

        /** `cellIconRadius` 未指定時のフォールバック半径（0dp = 角丸なし）。 */
        public const val DEFAULT_CELL_ICON_RADIUS_DP_VALUE: Float = 0.0f
    }
}
