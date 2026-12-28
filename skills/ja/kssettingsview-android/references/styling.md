# スタイル

色・フォント・寸法・list 外観と、Cell の周りの補助領域のためのレシピ。このページの例はすべて以下の import を前提とする。スタイルの型と modifier は 2 つの package に分かれている — `Theme` / `CellStyle` / `KsSettingsViewDefaults` / `KsImage` / `KsSettingsViewStyle` は `jp.kamusoft.kssettingsview.ui` に、Handle に chain する modifier は `jp.kamusoft.kssettingsview.compose` にある。

```kotlin
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import jp.kamusoft.kssettingsview.compose.KsSettingsView
import jp.kamusoft.kssettingsview.compose.LabelCell
import jp.kamusoft.kssettingsview.compose.SwitchCell
import jp.kamusoft.kssettingsview.compose.backgroundColor
import jp.kamusoft.kssettingsview.compose.cellHeight
import jp.kamusoft.kssettingsview.compose.font
import jp.kamusoft.kssettingsview.compose.icon
import jp.kamusoft.kssettingsview.compose.sectionFooter
import jp.kamusoft.kssettingsview.compose.sectionHeader
import jp.kamusoft.kssettingsview.compose.titleColor
import jp.kamusoft.kssettingsview.ui.CellStyle
import jp.kamusoft.kssettingsview.ui.KsImage
import jp.kamusoft.kssettingsview.ui.KsSettingsViewDefaults
import jp.kamusoft.kssettingsview.ui.KsSettingsViewStyle
import jp.kamusoft.kssettingsview.ui.Theme
```

`dp` と `sp` は数値を寸法に変える拡張プロパティなので、生まれる型が `Dp` であっても `80.dp` を書くには `androidx.compose.ui.unit.dp` の import が要る。

値の解決順は、Cell 種別の意味上の固有値 → `CellStyle` → `Theme` → 現在の外観のライブラリ既定 → platform 既定値。Compose の型をそのまま使う (`androidx.compose.ui.graphics.Color` / `androidx.compose.ui.text.TextStyle` / `androidx.compose.ui.unit.Dp`)。

指定しなかった色は `Color.Unspecified` である。色の未指定はこの 1 流儀で表され、`Theme` / `CellStyle` の全色フィールドに加えて、Cell 種別が意味上の固有値として受け取る色引数の既定値もこれで、どれも nullable な `Color?` ではない (フォント・寸法・余白の未指定は `null` で表す)。未指定の色は描画時にライブラリ自身の light / dark の既定セットから埋められるので、`Theme` を渡さない画面もダークで判読できる。渡した色が別の値へ置き換わることは、どちらの外観でも起きない — その色に外観ごとの値を与える方法は以下のレシピで扱う。

platform 既定値の段まで落ちる場合、その先はアプリのテーマではなくライブラリが同梱する Material3 派生テーマである。XML テーマも Compose の `MaterialTheme` もライブラリ UI の色を変えないので、見た目を調整する手段はこのページに書かれたものがすべてになる。同梱テーマは DayNight 派生のため、ライト / ダークは端末の夜間モードと uiMode 制御で決まる。

## 画面全体に Theme を適用する

`Theme` は画面全体の既定値を持つ。全パラメータに既定値があるので、変えるものだけ指定する。

```kotlin
val warmTheme = Theme(
    separatorColor = Color(0xFFE6D9BA),
    backgroundColor = Color(0xFFF2F0E6),
    cellAccentColor = Color(0xFFFFBF00),
    cellTitleColor = Color(0xFFCC9900),
)

KsSettingsView(theme = warmTheme) {
    Section(header = "General") {
        LabelCell(title = "Version", valueText = "1.0.0")
    }
}
```

`backgroundColor` は list 全体の下地、`cellBackgroundColor` は Cell の背景を塗る。別々の領域なので、片方を指定してももう片方は決まらない。

`Theme` のフィールドは以下がすべてで、並びは宣言順である。`Theme` は data class なので、名前付き引数として順不同で渡し、変えないものは省略する。

| 分類 | フィールド | 型 | 未指定のとき |
|---|---|---|---|
| List | `separatorColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| List | `backgroundColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| List | `cellBackgroundColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| List | `selectedColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| List | `cellAccentColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| List | `disabledTextColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| List | `scrollIndicatorVisible` | `Boolean` | `true` |
| 高さ | `rowHeight` | `Int` | `-1` (自動) |
| 高さ | `hasUnevenRows` | `Boolean` | `true` |
| Header | `headerTextColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| Header | `headerBackgroundColor` | `Color` | 透明 |
| Header | `headerFontSize` | `Double` | `-1.0` |
| Header | `headerFont` | `TextStyle?` | `null` |
| Header | `headerHeight` | `Double` | `-1.0` (自動) |
| Footer | `footerTextColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| Footer | `footerBackgroundColor` | `Color` | 透明 |
| Footer | `footerFontSize` | `Double` | `-1.0` |
| Footer | `footerFont` | `TextStyle?` | `null` |
| Cell 既定値 | `cellTitleColor` | `Color` | `Color.Unspecified` — 外観の既定 (Cell 種別ごと) |
| Cell 既定値 | `cellTitleFont` | `TextStyle?` | `null` |
| Cell 既定値 | `cellTitleFontSize` | `Double` | `-1.0` |
| Cell 既定値 | `cellValueTextColor` | `Color` | `Color.Unspecified` — title の色に従う |
| Cell 既定値 | `cellValueTextFont` | `TextStyle?` | `null` |
| Cell 既定値 | `cellDescriptionColor` | `Color` | `Color.Unspecified` — 外観の既定 |
| Cell 既定値 | `cellDescriptionFont` | `TextStyle?` | `null` |
| Cell 既定値 | `cellHintTextColor` | `Color` | `Color.Unspecified` — `cellAccentColor` に従う |
| Cell 既定値 | `cellHintFont` | `TextStyle?` | `null` |
| Cell 既定値 | `cellIconSize` | `Dp?` | `null` (24dp) |
| Cell 既定値 | `cellIconRadius` | `Dp?` | `null` (0dp) |
| Section の Container | `sectionMargin` | `PaddingValues?` | `null` |
| Section の Container | `sectionCornerRadius` | `Dp?` | `null` |
| Section の Container | `sectionBorderWidth` | `Dp?` | `null` (Border なし) |
| Section の Container | `sectionBorderColor` | `Color` | `Color.Unspecified` (透明) |
| Cell 既定値 | `cellPlaceholderColor` | `Color` | `Color.Unspecified` (OS 既定) |
| 選択面 | `pickerAccentTextColor` | `Color` | `Color.Unspecified` - Cell のアクセントの色 |
| 選択面 | `pickerConfirmButtonColor` | `Color` | `Color.Unspecified` - Cell のアクセントの色 |
| 選択面 | `pickerConfirmButtonTextColor` | `Color` | `Color.Unspecified` - `backgroundColor` に従う |
| Cell 既定値 | `cellTitleWrapRatio` | `Double?` | `null` (title と値は 1 行のまま、収まらない分は末尾を省略) |
| 選択面 | `pickerCancelText` | `String?` | `null` - OS の文字 |
| 選択面 | `pickerConfirmText` | `String?` | `null` - OS の文字 |

`cellTitleFontSize` は独立したサイズで、解決された title font のサイズを上書きする。`headerFontSize` / `footerFontSize` も Header / Footer に対して同じ働きをする。3 つとも正の値のときだけ適用される。

title の色に「Cell 種別ごと」と書いてあるのは、`ButtonCell` のタイトルだけがタップできる見た目の色になり、他の Cell は通常の文字色になるためである。この既定は Theme に載せず Cell を描く時点で選ばれる。自分で `cellTitleColor` を指定するとこの区別は無くなり、`ButtonCell` も他と同じ色で描かれる。

## ライブラリの既定色を起点にする

`KsSettingsViewDefaults` はライブラリの既定色を、ロール名の付いた `Theme` として返す。既定値を基準に派生色を作るときや、既定色を保ったまま一部だけ変えるときに使う。`theme()` は現在の外観に対応するセットを選ぶ Composable 版で、`KsSettingsView` の `theme` 引数の既定値でもある。

```kotlin
val brandedTheme = KsSettingsViewDefaults.theme().copy(
    cellAccentColor = Color(0xFFFFBF00),
)

KsSettingsView(theme = brandedTheme) {
    Section(header = "General") {
        LabelCell(title = "Version", valueText = "1.0.0")
    }
}
```

Composable の外 (ViewHolder や XML の View ホストを駆動する Activity) では `KsSettingsViewDefaults.theme(darkTheme = ...)` を使うか、`lightTheme()` / `darkTheme()` でセットを名指しする。

factory が返す `Theme` が値を持つのは、list 下地・Cell 背景・罫線・選択色・accent・無効時文字・Header / Footer の文字と背景の 10 色である。Header / Footer の背景は両外観セットとも透明である。残りは返り値の中でも `Color.Unspecified` のままで、Cell を描く時点で決まる — title と description は外観から、valueText は title から、hintText は accent から、placeholder は同梱テーマから、Section の Border はどこからも取らず透明になる。端末の外観と食い違うセット (ライトの端末で `darkTheme()`) を渡すと、これら後から決まる色だけが端末側に従う。固定したい場合は返された `Theme` を `copy` して明示する。

`Theme` companion に色の定数は無くなった。残っているのは icon の枠を決める 2 つの `Float` の dp 値、`DEFAULT_CELL_ICON_SIZE_DP_VALUE` と `DEFAULT_CELL_ICON_RADIUS_DP_VALUE` だけである。

## ライト / ダークの色を自分で決める

両方の外観の色を自分で決めるなら、Theme を組み立てる場所で選ぶ。Compose では `isSystemInDarkTheme()`、View ホストでは `resources.configuration` の夜間モードを読む。

```kotlin
val theme = if (isSystemInDarkTheme()) {
    KsSettingsViewDefaults.darkTheme().copy(cellAccentColor = Color(0xFFFFD54F))
} else {
    KsSettingsViewDefaults.lightTheme().copy(cellAccentColor = Color(0xFFFFBF00))
}

KsSettingsView(theme = theme) {
    Section(header = "General") {
        LabelCell(title = "Version", valueText = "1.0.0")
    }
}
```

未指定のままにした色は自動で外観に追随する。View ホストは足元で夜間モードが変わったときに未指定色を解決し直すので、`uiMode` を自前で処理して再生成されない Activity でも切り替わる。上の accent のように明示指定した色は利用者側の持ち物で、切り替えるならこの例のように自分で分岐する。

## Cell に明示した色にライト / ダークの値を与える

Cell に明示した色 — `CellStyle` のフィールド、または Cell 種別が意味上の固有値として受け取る色引数 — は、`Theme` の明示色と同じく、外観が変わっても書いたままの値で描かれる。宣言的 DSL では Cell を組み立てる場所で外観によって分岐する。夜間モードの変化に続く再 composition は内容更新として行へ届くので、行は作り直されずに新しい色で再 bind され、id もスクロール位置も保たれる。

```kotlin
val notifications = remember { mutableStateOf(true) }
val accent = if (isSystemInDarkTheme()) Color(0xFFFFD54F) else Color(0xFFFFBF00)

KsSettingsView {
    Section(header = "General") {
        LabelCell(
            title = "Version",
            valueText = "1.0.0",
            style = CellStyle(titleColor = accent),
        )
        SwitchCell(
            title = "Push notifications",
            isOn = notifications,
            accentColor = accent,
        )
    }
}
```

固有の色を持つ Cell は `ButtonCell` (`titleColor`)、`EntryCell` (`placeholderColor` / `accentColor`)、`DatePickerCell` (`androidButtonColor` / `accentColor`)、およびスイッチ・チェックボックス・簡易チェック・ラジオ・リスト選択・数値・時刻の各 Cell (`accentColor`)。`Color.Unspecified` のままにすると `CellStyle` → `Theme` → 現在の外観の既定へ順に倒れる。

宣言的 DSL の外側では、分岐を運ぶ再 composition が起きない。`uiMode` を自前の `configChanges` で処理する Activity は再生成もされないので、外観が変わったときに新しい色を載せた Cell を Store へ渡す — [updates.md](updates.md) を参照。

## Cell 1 つだけ見た目を上書きする

`CellStyle` は Cell 1 つに対して Theme を上書きする。指定しなかったフィールドは Theme から継承する。

```kotlin
LabelCell(
    title = "Highlighted",
    style = CellStyle(
        titleColor = Color(0xFFFF9500),
        backgroundColor = Color(0xFFFFF6E5),
        cellHeight = 80.dp,
    ),
)
```

`CellStyle` のフィールドは以下がすべてで、並びは宣言順である。すべて未指定にでき、未指定は「Theme から継承する」を意味する — 色は `Color.Unspecified`、フォントと寸法は `null`。

| フィールド | 型 | 未指定 |
|---|---|---|
| `titleColor` | `Color` | `Color.Unspecified` |
| `titleFont` | `TextStyle?` | `null` |
| `descriptionColor` | `Color` | `Color.Unspecified` |
| `descriptionFont` | `TextStyle?` | `null` |
| `valueTextColor` | `Color` | `Color.Unspecified` |
| `valueTextFont` | `TextStyle?` | `null` |
| `iconSize` | `Dp?` | `null` |
| `iconRadius` | `Dp?` | `null` |
| `cellHeight` | `Dp?` | `null` |
| `hintTextColor` | `Color` | `Color.Unspecified` |
| `hintTextFont` | `TextStyle?` | `null` |
| `backgroundColor` | `Color` | `Color.Unspecified` |
| `accentColor` | `Color` | `Color.Unspecified` |
| `placeholderColor` | `Color` | `Color.Unspecified` |

`placeholderColor` が意味を持つのは `EntryCell` だけで、解決順では Cell 側の `placeholderColor` 引数と `Theme.cellPlaceholderColor` の間に入る。

## Cell に style modifier を chain する

同じ上書きは、各 Cell 関数が返す `CellHandle` 上の modifier としても使える。chain しても先に指定した値と Cell の同一性は保たれる。

```kotlin
LabelCell(title = "Name")
    .titleColor(Color(0xFFFF9500))
    .backgroundColor(Color(0xFFFFF6E5))
    .font(TextStyle(fontSize = 18.sp, fontWeight = FontWeight.Bold))
    .icon(KsImage.Resource(R.drawable.ic_person))
    .cellHeight(60.dp)
```

`CellHandle` で使える modifier は `font` / `cellHeight` / `titleColor` / `backgroundColor` / `icon` / `cellID` / `disabled`。`font` が変えるのは title のフォントだけで、hintText のフォントは変えない。`disabled` は Cell をそのまま返す no-op なので、Cell を無効化するには Cell 関数へ `isEnabled = false` を渡す。`SectionHandle` の側は代わりに `sectionHeader` / `sectionFooter` / `sectionID` を取る。

## 書体と斜体を指定する

`CellStyle` や `Theme` に渡した `TextStyle` は、`fontFamily`・`fontWeight`・`fontStyle`・`fontSize` が行の文字に効く。`fontSynthesis` は読まない。効く先は Cell の title / description / valueText / hintText、text 形式の Section / 画面の Header・Footer、行のスタイルを引き継ぐ選択面である。

```kotlin
val serifTheme = Theme(
    cellTitleFont = TextStyle(fontFamily = FontFamily.Serif, fontStyle = FontStyle.Italic),
    cellValueTextFont = TextStyle(fontFamily = FontFamily.Monospace),
)
```

`fontFamily` のうち効くもの:

| `fontFamily` | 描く書体 |
|---|---|
| `FontFamily.SansSerif` / `Serif` / `Monospace` / `Cursive` | 対応する端末の書体 |
| `android.graphics.Typeface` から作った `FontFamily` | その `Typeface` |
| それ以外 (未指定、`FontFamily.Default`、フォントリソースなどの `Font` から作ったもの、独自実装の Compose `Typeface`) | 既定の書体 (通知なし) |

指定した太さと斜体は、既定の書体になる場合も含めてどの書体にも重なる。フォントリソースから作った `FontFamily` が効かないのは、行を表示する時点で同期的に解決できないためである。同梱のフォントを使うときは、そこから `android.graphics.Typeface` を作って `FontFamily` に包む。

## 選択面の字と確定ボタンの色を変える

`PickerCell` / `NumberPickerCell` / `TimePickerCell` / `DatePickerCell` の選択面には、`Theme` だけにある 3 つの色の項目がある。指定すると、Cell の `accentColor` と `CellStyle.accentColor` より先に効く。

```kotlin
val pickerTheme = Theme(
    pickerAccentTextColor = Color(0xFF6A1B9A),
    pickerConfirmButtonColor = Color(0xFF6A1B9A),
    pickerConfirmButtonTextColor = Color.White,
)
```

| 項目 | 効く所 | 未指定のとき |
|---|---|---|
| `pickerAccentTextColor` | 取消と「今日」の字、カレンダーの操作行 (取消 / 今日 / 確定) の字、年の一覧の「今年」の字、ホイールで選択中の行の字 | Cell のアクセントの色 |
| `pickerConfirmButtonColor` | 塗りで描かれる確定ボタンの塗り: 複数選択の `PickerCell`、`NumberPickerCell`、`TimePickerCell`、`Spinner` 形式の `DatePickerCell` | Cell のアクセントの色 |
| `pickerConfirmButtonTextColor` | その塗りの確定ボタンに載る字 | `Theme.backgroundColor` |

Cell のアクセントの色は、Cell 固有の `accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor` の順の解決を指す。3 項目は互いに独立で、`pickerAccentTextColor` だけを指定しても確定の塗りは変わらない。`DatePickerCell` の `Material` のカレンダーは字だけの確定ボタンなので、`pickerConfirmButtonColor` は効かない。`Spinner` のシートの取消の字と確定の塗りでは、`DatePickerCell.androidButtonColor` が先に効く。選ばれていることを示す部位はアクセントの色のまま残る: 選択の印、ホイールの選択中の帯、「今日」の枠、カレンダーの選択日と選択中の年の塗り、今日の日付の枠、日付の入力欄の枠とキャレット。カレンダーの年の一覧で今年が選択中の年でもあるときは、`pickerAccentTextColor` ではなく選択中の年の字で描かれる。

## 選択面の取消と確定の文字をアプリの言語に合わせる

`PickerCell` / `NumberPickerCell` / `TimePickerCell` / `DatePickerCell` の選択面の取消と確定の文字は、何も指定しなければ OS の文字 (端末の言語、OS 管理のアプリ単位の言語設定があればその言語) になる。アプリの中で表示言語を選べる場合は、`Theme.pickerCancelText` / `Theme.pickerConfirmText` にアプリの言語の文字を渡し、その `Theme` を `KsSettingsView` の `theme` 引数 (Store で駆動する画面では `applyTheme`) へ渡す。

```kotlin
var useJapanese by remember { mutableStateOf(false) }

val localizedTheme = KsSettingsViewDefaults.theme().copy(
    pickerCancelText = if (useJapanese) "キャンセル" else "Cancel",
    pickerConfirmText = if (useJapanese) "決定" else "Done",
)
```

- `null` と空文字は未指定として扱う。
- 渡した文字は翻訳も加工もされず 1 行で表示され、読み上げにも使われるので、短い語を渡す。
- 表示中の選択面の文字は変わらず、次に開いた選択面から効く。
- 単一選択の `PickerCell` は確定の操作を持たないので、`pickerConfirmText` は効かない。
- 月・曜日・午前と午後の言語は変わらない。「今日」の操作の文字は `DatePickerCell` の `todayText` で指定する。

## Section の区切り方を切り替える (Classic の罫線 / Modern の角丸 Container)

`KsSettingsViewStyle` は Section の区切り方を選ぶ。`Classic` は Cell と Section の境界を細線で引くだけで、Cell は画面の全幅に並ぶ。`Modern` は Section の Cell だけを角丸の Container にまとめ、Section Header / Footer はその Container の外側に置く。style を切り替えても内容と ID は変わらない。

```kotlin
KsSettingsView(style = KsSettingsViewStyle.Modern) {
    Section(header = "General") {
        LabelCell(title = "Version", valueText = "1.0.0")
    }
}
```

## Modern の Section Container を調整する

Container は Theme の 4 属性で決まる。未指定ならライブラリ既定へ解決し、既定では Border を描かない。

```kotlin
val boxedTheme = Theme(
    sectionMargin = PaddingValues(start = 16.dp, top = 22.dp, end = 16.dp, bottom = 0.dp),
    sectionCornerRadius = 12.dp,
    sectionBorderWidth = 1.dp,
    sectionBorderColor = Color(0xFFD0D0D0),
)
```

Container が覆うのは Section の Cell だけ。Section の Header / Footer は Container の外に置かれ、画面全体の Header / Footer は装飾対象にならない。`Classic` では `sectionMargin` の上下成分だけが効く (Classic の Section は全幅のため)。

## List のスクロールインジケータを表示・非表示にする

`Theme.scrollIndicatorVisible` は設定 list の縦スクロールインジケータを制御し、既定は `true`。表示中の View で変更しても行を作り直したりスクロール位置を動かしたりせずに反映される。`PickerCell` の候補シートも開いた時点の同じ値を使うが、数値・日付・時刻のホイール選択面や、利用者の `CustomCell` / View 形式 accessory の中の list は対象外。

## Cell の高さを決める

高さは `CellStyle.cellHeight` → `Theme.rowHeight` → platform の最低値 60dp の順で解決する。この 2 つは書き方が違う。`CellStyle.cellHeight` は `Dp?` で `80.dp` を取り、`Theme.rowHeight` は dp を単位とする素の `Int` で未指定が `-1`、つまり `64` を取り `64.dp` は受け付けない。

`hasUnevenRows` が既定の `true` のままなら解決値は最低高として働き、内容に応じて伸びる。`false` にすると全 Cell を固定する。

```kotlin
val compactTheme = Theme(rowHeight = 64, hasUnevenRows = false)
```

固定高では内容がはみ出しても Cell は伸びないので、複数行のテキストが入る高さを選ぶ。60dp は fallback であるだけでなく下限でもある。どちらの経路から解決した値でもこれを下回れば 60dp へ引き上げられるため、`Theme(rowHeight = 40)` としても Cell の高さは 60dp になる。

## 長い title と値を省略せずに折り返す

既定では、行の title と `valueText` はそれぞれ 1 行で描かれ、収まらない分は末尾が省略される。`Theme.cellTitleWrapRatio` に title へ割り当てる幅の比率を指定すると、title と値が横に並んで収まらない行は、省略されずに折り返される。この項目は `Theme` だけにあり、`CellStyle` には対応する指定がないので、Cell ごとには指定できず画面全体に効く。

```kotlin
KsSettingsView(theme = Theme(cellTitleWrapRatio = 0.7)) {
    Section(header = "General") {
        LabelCell(
            title = "Notification schedule for weekday mornings",
            valueText = "Every weekday at 7:30, and again at 8:00 when the first alarm is dismissed",
        )
        LabelCell(title = "Version", valueText = "1.0.0")
    }
}
```

title と値が横に並んで収まる行は、比率によらず指定前と見た目が変わらない。収まらない行では、アイコンとスイッチ・矢印などを除いた幅を比率で分ける (`0.7` なら title が 7 割、値が 3 割)。片方が割り当て分を使い切らないときは、余った幅をもう片方が使う。`valueText` のない行は比率の値によらず、title が全幅で折り返す。`EntryCell` では比率が title の幅の上限になり、入力欄には残りの幅が残る。折り返した値は、各行の始まりがそろう。

`0.1` 未満は `0.1`、`0.9` 超は `0.9` として扱い、`NaN` と無限大は未指定になる。折り返した文字が全文見えるように行が伸びるのは、`hasUnevenRows` が既定の `true` のときだけ。固定の高さでは文字は折り返されても行は伸びないので、収まる高さを自分で指定する (「Cell の高さを決める」を参照)。選択面の中の行、`hintText`、`CustomCell` の中身には効かない。

## Cell のアイコンの大きさを決める

`CellStyle.iconSize` と `iconRadius` は Cell 1 つ分のアイコン枠の一辺と角の丸めを決め、`Theme.cellIconSize` と `cellIconRadius` が画面全体に同じことをする。4 つとも `Dp?` で、既定は 24dp 四方・角丸なし。

```kotlin
val avatarTheme = Theme(cellIconSize = 32.dp, cellIconRadius = 16.dp)
```

## Section に Header / Footer を付ける

`Section` に渡した文字列がそのまま Header / Footer になる。同じ値は Handle 上の modifier で後から付けることもできる。

```kotlin
Section(header = "Notifications", footer = "Also check the system settings.") {
    LabelCell(title = "Sound")
}
```

## Section の Header に任意の Compose を置く

`Section` は文字列用の `header` / `footer` と並んで、Composable 用の `headerContent` / `footerContent` を取る。

```kotlin
Section(
    headerContent = {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(Icons.Default.Notifications, contentDescription = null)
            Text(text = "Notifications", style = MaterialTheme.typography.titleMedium)
        }
    },
    footer = "Also check the system settings.",
) {
    LabelCell(title = "Sound")
}
```

`SectionHandle` 上の `sectionHeader` / `sectionFooter` modifier でも同じ選択ができる。どちらも文字列版と Composable 版の overload を持つ。

```kotlin
Section {
    LabelCell(title = "Sound")
}.sectionHeader {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Icon(Icons.Default.Notifications, contentDescription = null)
        Text(text = "Notifications", style = MaterialTheme.typography.titleMedium)
    }
}.sectionFooter("Also check the system settings.")
```

同じ位置に文字列と Composable を同時指定することはできない。指定すると構築時に例外になる。

Composable の Header は内容で比較されないため、lambda の中身を変えただけでは model の変更として検出されない。新しい中身で高さも変わる場合は、画面を Store から駆動してその位置に `invalidateAccessoryMeasurement` を呼ぶ ([updates.md](updates.md) を参照)。

## 画面全体に Header / Footer を付ける

画面全体の Header / Footer は設定ツリーではなく View 側に属し、Modern の Section Container に覆われることはない。

```kotlin
KsSettingsView(
    rootHeader = { Text(text = "Welcome back") },
    rootFooter = { Text(text = "© 2026 MyApp", style = MaterialTheme.typography.bodySmall) },
) {
    Section(header = "General") {
        LabelCell(title = "Version", valueText = "1.0.0")
    }
}
```

素の文字列を出すだけなら `rootHeaderText` / `rootFooterText` を渡す。文字列は一覧が持つ画面全体の Header / Footer の描き方 (View ホストに文字列の Root Header を渡したときと同じ文字の大きさ・色・余白) で描かれるので、自前の Composable は要らない。この 2 つの引数は `KsSettingsView` の DSL 方式と Store 方式の両方の overload にある。

```kotlin
KsSettingsView(
    rootHeaderText = "Signed in as a guest",
    rootFooterText = "Version 1.0.0",
) {
    Section(header = "General") {
        LabelCell(title = "Version", valueText = "1.0.0")
    }
}
```

どちらの引数も既定は `null` で、Composable も文字列も無い位置には何も表示されない。同じ位置に Composable と文字列の両方を渡すと Composable が表示され、文字列は使われない。前述の Section の Header / Footer と違い、例外にはならない。

文字列の Header / Footer には `headerBackgroundColor` / `footerBackgroundColor` が対応する領域の背景として適用される。ライブラリの既定は両外観とも透明なので list の下地が見える。View として渡した Header / Footer はホスト Context で作られるその View の所有物で、ライブラリの背景塗りは適用されない。

## 内容を消さずに Section の Header を隠す

`isHeaderVisible` / `isFooterVisible` は内容を保持したまま accessory を隠す。隠れている間に適用した更新は、再表示時に反映される。内容が無いものを表示させることはできない。

```kotlin
var showHeaders by remember { mutableStateOf(true) }

Section(header = "General", isHeaderVisible = showHeaders) {
    LabelCell(title = "Version", valueText = "1.0.0")
}
```

## Section の Header に固定高さを与える

`headerHeight` は dp を単位とする `Double` (`Dp` と `Int` に続く 3 つ目の書き方) で、`-1.0` が自動高さ、正値が固定高さ。適用されるのは Header だけで、中身が文字列でも Composable でも同じように効き、固定高さからはみ出す分は clip される。

```kotlin
Section(header = "General", headerHeight = 44.0) {
    LabelCell(title = "Version", valueText = "1.0.0")
}
```
