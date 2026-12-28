# スタイル

色・フォント・寸法・list の外観と、Cell の周りの補助領域のレシピ。例はいずれも [SKILL.md](../SKILL.md) の最小動作コードと同じ import を前提とする。

描画値は Cell 種別の意味上の固有値 → `CellStyle` → `Theme` → 現在の外観のライブラリ既定値または UIKit 既定値の順で解決する。意味上の固有値とは、その Cell にとっての意味からその型が持っているフィールド — `ButtonCell.titleColor`、選択系・入力系 Cell の `accentColor` など — で、同じ属性を `CellStyle` で指定しても固有値が優先される。型は UIKit のものをそのまま使う (`UIColor` / `UIFont` / `CGFloat`)。`import SwiftUI` から UIKit が入らないファイルでは `import UIKit` が要る。

## 画面全体に Theme を適用する

`Theme` は画面全体の既定値を持つ。全パラメータに既定値があるので、変えるものだけを指定する。

```swift
let warmTheme = Theme(
    separatorColor: UIColor(red: 0.90, green: 0.85, blue: 0.73, alpha: 1.0),
    backgroundColor: UIColor(red: 0.95, green: 0.94, blue: 0.90, alpha: 1.0),
    cellAccentColor: UIColor(red: 1.0, green: 0.75, blue: 0.0, alpha: 1.0),
    cellTitleColor: UIColor(red: 0.8, green: 0.6, blue: 0.0, alpha: 1.0)
)

KsSettingsView {
    ksSection("General") {
        LabelCell(title: "Version", valueText: "1.0.0")
    }
}
.theme(warmTheme)
```

`backgroundColor` は list 全体の下地、`cellBackgroundColor` は Cell の背景であり、別の領域である。一方から他方を推論しない。上の例の色は固定値なので、ライトでもダークでもそのまま描かれる。外観に追随させる書き方は後述の「色をライト / ダーク外観に追随させる」を参照する。

`Theme` のフィールドは以下がすべてで、並びは宣言順である。実引数もこの順に並べる。

| 分類 | フィールド | 型 | 未指定時 |
|---|---|---|---|
| list | `separatorColor` | `UIColor` | ライブラリ既定 |
| list | `backgroundColor` | `UIColor` | ライブラリ既定 |
| list | `cellBackgroundColor` | `UIColor` | ライブラリ既定 |
| list | `selectedColor` | `UIColor` | ライブラリ既定 |
| list | `cellAccentColor` | `UIColor` | ライブラリ既定 |
| list | `disabledTextColor` | `UIColor` | ライブラリ既定 |
| list | `scrollIndicatorVisible` | `Bool` | `true` |
| Cell の高さ | `rowHeight` | `Int` | `-1` (自動) |
| Cell の高さ | `hasUnevenRows` | `Bool` | `true` |
| Header | `headerTextColor` | `UIColor` | ライブラリ既定 |
| Header | `headerBackgroundColor` | `UIColor` | ライブラリ既定 |
| Header | `headerFontSize` | `Double` | `-1` |
| Header | `headerFont` | `UIFont?` | `nil` |
| Header | `headerHeight` | `Double` | `-1` (自動) |
| Footer | `footerTextColor` | `UIColor` | ライブラリ既定 |
| Footer | `footerBackgroundColor` | `UIColor` | ライブラリ既定 |
| Footer | `footerFontSize` | `Double` | `-1` |
| Footer | `footerFont` | `UIFont?` | `nil` |
| Cell 既定 | `cellTitleColor` | `UIColor?` | `nil` |
| Cell 既定 | `cellTitleFont` | `UIFont?` | `nil` |
| Cell 既定 | `cellTitleFontSize` | `Double` | `-1` |
| Cell 既定 | `cellValueTextColor` | `UIColor?` | `nil` |
| Cell 既定 | `cellValueTextFont` | `UIFont?` | `nil` |
| Cell 既定 | `cellDescriptionColor` | `UIColor?` | `nil` |
| Cell 既定 | `cellDescriptionFont` | `UIFont?` | `nil` |
| Cell 既定 | `cellHintTextColor` | `UIColor?` | `nil` |
| Cell 既定 | `cellHintFont` | `UIFont?` | `nil` |
| Cell 既定 | `cellPlaceholderColor` | `UIColor?` | `nil` (OS 既定) |
| Cell 既定 | `cellIconSize` | `CGFloat?` | `nil` (24pt) |
| Cell 既定 | `cellIconRadius` | `CGFloat?` | `nil` (0pt) |
| Cell 既定 | `cellTitleWrapRatio` | `Double?` | `nil` (1 行・末尾を省略) |
| Section の Container | `sectionMargin` | `NSDirectionalEdgeInsets?` | `nil` |
| Section の Container | `sectionCornerRadius` | `CGFloat?` | `nil` |
| Section の Container | `sectionBorderWidth` | `CGFloat?` | `nil` (Border なし) |
| Section の Container | `sectionBorderColor` | `UIColor?` | `nil` |
| 選択面 | `pickerAccentTextColor` | `UIColor?` | `nil` |
| 選択面 | `pickerConfirmButtonColor` | `UIColor?` | `nil` |
| 選択面 | `pickerCancelText` | `String?` | `nil` (下記参照) |
| 選択面 | `pickerConfirmText` | `String?` | `nil` (下記参照) |

`cellTitleFontSize` は独立したサイズで、解決された title font の pointSize を上書きする。`headerFontSize` / `footerFontSize` も Header / Footer に対して同じ働きをする。3 つとも正の値のときだけ適用される。

## ライブラリ既定値を起点にする

上の「未指定時」のライブラリ既定は `Theme` の `public static` 定数として公開されている。属性を既定へ戻すときや、既定値から派生値を作るときに参照する。色の定数はライトとダークの 2 値を持つ dynamic な `UIColor` である。ただし `defaultCellTitleColor` / `defaultCellDescriptionColor` / `defaultButtonTitleColor` はシステム色 (`.label` / `.secondaryLabel` / `.systemBlue`) そのものである。

| 定数 | 既定値の対象 |
|---|---|
| `defaultSeparatorColor` | 罫線色 |
| `defaultSelectedColor` | 選択中の Cell の背景色 |
| `defaultAccentColor` | アクセント色 |
| `defaultBackgroundColor` | list 背景色 |
| `defaultCellBackgroundColor` | Cell 背景色 |
| `defaultDisabledTextColor` | 無効時テキスト色 |
| `defaultHeaderBackgroundColor` | Header 背景色 |
| `defaultFooterBackgroundColor` | Footer 背景色 |
| `defaultHeaderTextColor` | Header テキスト色 |
| `defaultFooterTextColor` | Footer テキスト色 |
| `defaultHeaderFooterFont` | Header / Footer フォント |
| `defaultCellTitleColor` | Cell タイトル色 |
| `defaultCellTitleFont` | Cell タイトルフォント |
| `defaultCellDescriptionColor` | Cell 説明文色 |
| `defaultCellDescriptionFont` | Cell 説明文フォント |
| `defaultCellHintFont` | Cell ヒントフォント |
| `defaultButtonTitleColor` | ButtonCell タイトル色 |
| `defaultCellIconSize` | icon サイズ |
| `defaultCellIconRadius` | icon 角丸半径 |

## 色をライト / ダーク外観に追随させる

未指定の色は描画時点の外観に対して解決されるため、Theme を渡さない画面も、一部の属性だけ上書きした画面も、ダーク外観で判読できる配色で描かれる。明示的に渡した色をライブラリが別の値へ置き換えることはない — `UIColor(red:green:blue:alpha:)` のような固定色は、どちらの外観でもその色のまま描かれる。

自分で指定した色を外観に追随させたいときは、dynamic な `UIColor` (asset catalog の色、または `UIColor(dynamicProvider:)` で作った色) を渡す。解決は UIKit が行うため、表示中に外観が切り替わると既定色も渡した dynamic 色も描き直される。

```swift
let adaptiveTheme = Theme(
    backgroundColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(white: 0.07, alpha: 1.0)
            : UIColor(white: 0.98, alpha: 1.0)
    },
    cellAccentColor: UIColor(named: "Accent") ?? Theme.defaultAccentColor
)
```

既定と同じ生値を固定色で書き下すことは、未指定のままにすることとは違う。その Theme は既定 Theme と等価ではなくなり、その属性はダークでも変わらなくなる。ライブラリ既定へ戻すときは `default...` 定数そのものを渡す (ダーク側の値も一緒に戻る)。

Modern の Section Container の `sectionBorderColor` は `CGColor` として layer に載るが、外観の変化を受けてライブラリが再解決するため、dynamic な Border 色だけが前の外観のまま残ることはない。

## Cell 1 つの色を外観に追随させる

同じ規則が Theme の下の 2 段 — `CellStyle` に渡した色と、その Cell にとっての意味からその型が持つフィールド (`ButtonCell.titleColor`、選択系・入力系 Cell の `accentColor`、`EntryCell.placeholderColor`) に渡した色 — にも当てはまる。そこに渡した dynamic な `UIColor` はその色自身の現在の外観の値へ解決され、固定色はどちらの外観でもその色のまま描かれる。Cell へ外観を渡す型やコールバックは公開していない。dynamic な `UIColor` を渡せばよく、Cell そのものを差し替える必要はない。

```swift
let brandTitle = UIColor { trait in
    trait.userInterfaceStyle == .dark
        ? UIColor(red: 0.65, green: 0.80, blue: 1.00, alpha: 1.0)
        : UIColor(red: 0.10, green: 0.30, blue: 0.65, alpha: 1.0)
}

ksSection("Account") {
    LabelCell(style: CellStyle(titleColor: brandTitle), title: "Plan", valueText: "Pro")
    SwitchCell(title: "Sync", isOn: true, accentColor: brandTitle)
}
```

表示中に外観が変わっても行は作り直されない。identity は維持され、明示した色はそのまま描かれ、その行で未指定のままにした色だけが新しい外観に対して解決し直される。チェックボックスの accent の塗りと枠は `CGColor` として layer に載るが、Section の Border と同じく外観の変化を受けてライブラリが再解決する。

## 縦スクロールインジケータを制御する

`Theme.scrollIndicatorVisible` は設定 list の縦スクロールインジケータを制御し、既定は `true`。実行中に変更しても行を作り直さず、スクロール位置も変えずにインジケータだけを更新する。Picker の候補 list は開いた時点の値を使う。`CustomCell` の content 内の list と、ホイール型の選択面はそれぞれの content が所有するため、この設定では変えない。

```swift
let quietScrollingTheme = Theme(scrollIndicatorVisible: false)
```

同じ値は SwiftUI の `.theme(_:)` modifier、`SettingsRootStore.applyTheme(_:)`、`KsSettingsViewController.applyTheme(_:)` のいずれからも list へ届く。

## Cell 1 つだけ見た目を上書きする

`CellStyle` は Cell 1 つ分だけ Theme を上書きする。指定しないフィールドは `nil` のままで、Theme から継承する。

```swift
LabelCell(
    style: CellStyle(
        titleColor: .systemOrange,
        cellHeight: 80,
        backgroundColor: .secondarySystemGroupedBackground
    ),
    title: "Highlighted"
)
```

`style` は `title` 以降の Cell のフィールドより前に置く。`CellStyle` の中の実引数も以下の宣言順に並べる。

| フィールド | 型 |
|---|---|
| `titleColor` | `UIColor?` |
| `titleFont` | `UIFont?` |
| `descriptionColor` | `UIColor?` |
| `descriptionFont` | `UIFont?` |
| `valueTextColor` | `UIColor?` |
| `valueTextFont` | `UIFont?` |
| `iconSize` | `CGFloat?` |
| `iconRadius` | `CGFloat?` |
| `cellHeight` | `CGFloat?` |
| `hintTextColor` | `UIColor?` |
| `hintTextFont` | `UIFont?` |
| `backgroundColor` | `UIColor?` |
| `accentColor` | `UIColor?` |
| `placeholderColor` | `UIColor?` |

同名の Theme フィールドより先まで fallback する系統が 2 つある。`valueTextColor` / `valueTextFont` は `Theme.cellValueTextColor` / `cellValueTextFont` の次に title の色 / フォントを経て UIKit 既定に至る — `EntryCell` の入力中テキストもこの valueText の規則に従う。`hintTextColor` は `Theme.cellHintTextColor` の次に `Theme.cellAccentColor` へ落ちるため、何も指定しないヒントはアクセント色で描かれる。

## Cell に style modifier を連ねる

宣言ツリーでは同じ上書きを、Cell の copy を返す modifier として書ける。連鎖しても、それまでに指定した値と Cell の identity は維持される。

```swift
LabelCell(title: "Name")
    .titleColor(.systemOrange)
    .backgroundColor(.secondarySystemGroupedBackground)
    .font(.preferredFont(forTextStyle: .headline))
    .icon(.systemName("person"))
    .cellHeight(60)
```

使える modifier は `font` / `descriptionFont` / `iconSize` / `cellHeight` / `titleColor` / `backgroundColor` / `icon` / `disabled` / `cellID`。`descriptionFont` と `iconSize` は iOS のみで、Android の DSL に対応するものは無い。`disabled` は [cells.md](cells.md) のとおり全 Cell で no-op。

## Entry の placeholder に色を付ける

`EntryCell` の placeholder の文字色は `EntryCell.placeholderColor` → `CellStyle.placeholderColor` → `Theme.cellPlaceholderColor` → OS 既定の placeholder 色の順で解決する。OS 既定はダークモードに自動追従する。

```swift
@State private var nickname = ""

EntryCell(
    title: "Nickname",
    text: $nickname,
    placeholder: "Up to 20 characters",
    placeholderColor: .systemTeal
)
```

## 選択面のボタンに色を付ける

`PickerCell`・`NumberPickerCell`・`TimePickerCell`・`DatePickerCell` が開く選択面には、`Theme` だけが持つ 2 つの色を指定できる。選択面の地に直接載る操作の字の色 `pickerAccentTextColor` と、塗り丸で描かれる確定ボタンの塗りの色 `pickerConfirmButtonColor` である。Cell や `CellStyle` に対応するフィールドは無い。

```swift
@State private var fontSize = 14

let pickerTheme = Theme(
    pickerAccentTextColor: .systemTeal,
    pickerConfirmButtonColor: .systemOrange
)

KsSettingsView {
    ksSection("Preferences") {
        NumberPickerCell(
            title: "Font size",
            min: 10,
            max: 30,
            step: 1,
            value: $fontSize,
            unit: "pt"
        )
    }
}
.theme(pickerTheme)
```

ここで指定した色は、下の部位では Cell 固有の `accentColor` と `CellStyle.accentColor` より先に効く。`nil` のままにすると、その部位は従来どおりの色で描かれる。

| フィールド | 効く部位 | `nil` のとき |
|---|---|---|
| `pickerAccentTextColor` | 取消・「今日」・字だけで描かれる完了のボタン | `PickerCell`: アクセントの色 (`accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor`)。ホイール型とカレンダー型: Cell の `accentColor`、無ければ OS 既定の tint。ただしカレンダー型の「今日」と、iOS 26 以降のホイールの上の取消と「今日」は、Cell の `accentColor` によらず OS 既定の色 |
| `pickerConfirmButtonColor` | 塗り丸 + ✓ で描かれる完了の塗り (複数選択の `PickerCell` と、ホイールの上のツールバー) | `PickerCell`: アクセントの色。ホイール型: Cell の `accentColor`、無ければ OS 既定の tint |

カレンダー型の完了は字だけで描かれ、`pickerAccentTextColor` が効く。複数選択の `PickerCell` とホイール型の完了は描き方を OS が決めるため、効くフィールドも OS で変わる。iOS 26 より前は字だけで描かれ、`pickerAccentTextColor` が効く。iOS 26 は塗り丸で描かれ、`pickerConfirmButtonColor` が効く。ただしアプリが Info.plist の `UIDesignRequiresCompatibility` を `true` にしていれば、完了は字だけに戻り `pickerAccentTextColor` が効く。iOS 27 以降はこの設定に関係なく塗り丸で描かれる。古い SDK でビルドしたアプリの iOS 26 は塗り丸の場合として扱うため、実際には字だけで描かれていても効くのは `pickerConfirmButtonColor` になる。塗り丸の中の ✓ の色は OS が決める。どの OS でも色を付けたいときは、2 つとも指定する。

この 2 つでは変わらない部位もある: 選択した候補のチェックマーク、カレンダーの選択日と今日の枠、ホイールで選択中の行の字。`Theme` を変えたときの新しい色は、そのあとに開いた選択面から反映されるものとして扱う。

## 選択面の取消と完了の文字をアプリの表示言語に揃える

アプリの中で表示言語を選べる場合は、`Theme.pickerCancelText` と `Theme.pickerConfirmText` にアプリの文字を渡すと、`PickerCell`・`NumberPickerCell`・`TimePickerCell`・`DatePickerCell` の選択面の文字を揃えられる。上の 2 つの色と同じく、持っているのは `Theme` だけである。例の `appLanguageBundle` は、アプリで選ばれた言語の文字列を持つ bundle とする。

```swift
struct PreferencesScreen: View {
    let appLanguageBundle: Bundle
    @State private var fontSize = 14

    var body: some View {
        KsSettingsView {
            ksSection("Preferences") {
                NumberPickerCell(
                    title: "Font size",
                    min: 10,
                    max: 30,
                    step: 1,
                    value: $fontSize,
                    unit: "pt"
                )
            }
        }
        .theme(Theme(
            pickerCancelText: appLanguageBundle.localizedString(forKey: "Cancel", value: nil, table: nil),
            pickerConfirmText: appLanguageBundle.localizedString(forKey: "Done", value: nil, table: nil)
        ))
    }
}
```

`nil` と空文字はどちらも未指定になる。渡した文字は加工せず 1 行で表示するので、短い語を渡す。

| 選択面 | 未指定のとき | 指定したとき |
|---|---|---|
| `PickerCell` の一覧とホイールの上のツールバーで、完了が字だけで描かれるとき | OS の標準の取消と完了 | 指定した文字 |
| `PickerCell` の一覧とホイールの上のツールバーで、完了が塗り丸で描かれるとき | OS の標準の記号 (✕ と ✓) | 記号のまま。指定した文字は VoiceOver の読み上げ名になる |
| `DatePickerCell` のカレンダーのシート | アプリの翻訳にある `Cancel` / `Done` キー (`NSLocalizedString`) の文字。無ければ英語 | 指定した文字 |

完了がどちらに描かれるかは上の色のレシピに書いた OS ごとの規則で決まり、取消も同じ規則に従う。古い SDK でビルドしたアプリは、iOS 26 で字が表示されていても記号の場合として扱うことがある。その場合、画面の字は OS の文字のままで、VoiceOver の読み上げ名だけが指定した文字になる。

単一選択の `PickerCell` には完了が無いので、`pickerConfirmText` は効かない。変えた文字は、次に開いた選択面から効く。「今日」のボタン (`DatePickerCell.todayText` で指定する)、`EntryCell` のキーボードの完了、月・曜日・午前と午後の言語 (OS の言語と地域に従う) は、この 2 つでは変わらない。

## Section の区切り方を切り替える (Classic の罫線 / Modern の角丸 Container)

style は `KsSettingsViewStyle` で、Section の区切り方を選ぶ。`.classic` は Cell と Section の境界を罫線で引くだけで、Cell は画面の全幅に並ぶ。`.modern` は Section の Cell だけを角丸の Container にまとめ、Section Header / Footer はその Container の外側に置く。style を切り替えても内容と識別子は変わらない。区切り線は OS のバージョンによらず 1 物理 pixel の太さで描かれる (設定 list と、`PickerCell` の候補行)。

```swift
KsSettingsView {
    ksSection("General") {
        LabelCell(title: "Version", valueText: "1.0.0")
    }
}
.style(.modern)
```

## SwiftUI の埋め込みを親のセーフエリア内に収める

`KsSettingsView` は既定で親の container セーフエリアを無視するため、画面全体の list は navigation / tab bar の背後まで広がり、UIKit Host が bar 用の content inset を調整する。部分領域への埋め込みや sheet で設定画面を親のセーフエリア内に収めたいときは `.respectsSafeArea()` を付ける。この modifier は DSL 方式と Store 方式の両方に適用され、`.respectsSafeArea(false)` で既定の全面配置へ戻せる。辺は個別に選べず、キーボード領域の回避は維持される。

```swift
struct EmbeddedSettings: View {
    var body: some View {
        KsSettingsView {
            ksSection("General") {
                LabelCell(title: "Version", valueText: "1.0.0")
            }
        }
        .respectsSafeArea()
    }
}
```

## Modern の Section Container を調整する

Container は Theme の 4 属性で決まる。未指定なら既定値へ解決し、既定では Border を描かない。

```swift
let boxedTheme = Theme(
    sectionMargin: NSDirectionalEdgeInsets(top: 22, leading: 16, bottom: 0, trailing: 16),
    sectionCornerRadius: 12,
    sectionBorderWidth: 1,
    sectionBorderColor: .separator
)
```

Container が覆うのは Section の Cell だけで、Section Header / Footer は Container の外側、画面全体の Header / Footer は装飾対象外である。`.classic` では Section が全幅になるため、`sectionMargin` の上下成分だけが効く。

## 押下 feedback と無効 Cell を理解する

操作可能な enabled Cell は、タッチが始まった直後から選択背景を表示する。スクロールジェスチャーでは押下状態を残さない。push 遷移では遷移中も feedback を残し、その場で完結する操作や Picker の提示では短い猶予の後にフェードアウトする。`Switch` や `Slider` 上から始めたタッチはその control が優先するため、list のスクロールを開始しない。

Cell を無効にするには `isEnabled: false` を渡す。組み込み Cell は text 色を `Theme.disabledTextColor` に置き換え、Native control の無効表示を使う。行全体を薄くはしない。例外は `CustomCell` で、任意の text 要素を特定できないため content 全体を淡色化する。宣言 DSL の `.disabled(_:)` Cell modifier は現在 no-op。

## Cell の高さを決める

高さは `CellStyle.cellHeight` → `Theme.rowHeight` → platform の最低 Cell 高 48pt の順で解決する。`hasUnevenRows` が既定の `true` のときは解決値が最低高になり内容に応じて伸びる。`false` にすると全 Cell が固定される。

```swift
let compactTheme = Theme(rowHeight: 52, hasUnevenRows: false)
```

固定高では内容が Cell を押し広げないため、複数行のテキストが収まる高さを指定する。

## 長い title と値を省略せずに折り返す

既定では title と `valueText` を 1 行で描き、収まらない分は末尾を省略する。title に割り当てる幅の比率を `Theme.cellTitleWrapRatio` で指定すると、title と値が横に並んで収まらない行は省略されずに複数行へ折り返す。`Theme` だけの項目で、Cell ごとの指定は無い。

```swift
let wrappingTheme = Theme(cellTitleWrapRatio: 0.7)

KsSettingsView {
    ksSection("About") {
        LabelCell(
            title: "Terms of service and privacy policy",
            valueText: "Last updated on the first of the month"
        )
    }
}
.theme(wrappingTheme)
```

横に並んで収まる行は、比率を指定しても見た目が変わらない。収まらない行は、アイコンとスイッチ・矢印などを除いた幅を比率で分け、片方が使い切らない幅はもう片方が使う。値のない行は、比率の値によらず title が全幅で折り返す。`EntryCell` では比率が title の幅の上限になり、残りの幅を入力欄が使う。折り返した値は、行の始まりがそろう。0.1 未満は 0.1、0.9 超は 0.9 として扱い、NaN と無限大は未指定になる。

行が伸びて折り返した文字が全部見えるのは、`hasUnevenRows` が `true` (既定) のときだけ。固定の高さでは折り返しても行は伸びないため、収まる高さを指定する。選択面の中の行・`hintText`・`CustomCell` には効かない。

## Section に Header / Footer を付ける

`ksSection` へ渡した文字列がそのまま Header と Footer になる。同じものを modifier で後から付けることもできる。

```swift
ksSection("Notifications", footer: "Also check the system settings.") {
    LabelCell(title: "Sound")
}
```

Text 形式の Header / Footer の背景は `Theme.headerBackgroundColor` / `Theme.footerBackgroundColor` を使う。ライブラリ既定は透明なので list の下地が見える。View 形式の Header / Footer の見た目は利用者が所有し、ライブラリの text 用背景色は適用しない。Header / Footer の文字色とフォントは対応する Theme フィールドと dynamic color に従い、外観の切替へ追随する。

## Section Header に任意の SwiftUI View を置く

`sectionHeader` / `sectionFooter` は View builder も受ける。

```swift
ksSection {
    LabelCell(title: "Sound")
}
.sectionHeader {
    HStack {
        Image(systemName: "bell.fill")
        Text("Notifications").font(.headline)
    }
}
.sectionFooter("Also check the system settings.")
```

View 形式の Header は中身で比較されないため、クロージャの中を変えただけでは model の変更として検出されない。それでも差し替えたいときは Store でツリーを所有し、`store.updateAccessory(target:accessory:)` で明示的に送る (この API は中身を比較せずに更新を発行する。Store に無い `sectionID` を指す Section target は no-op、Root target は無条件に発行される)。中身の計測結果だけが変わった場合は `store.invalidateAccessoryMeasurement(target:)` を呼ぶとその領域だけ測り直される。

## Store や UIKit から Header に View を載せる

DSL の外 — `store.updateAccessory` や、UIKit の Controller の `rootHeader` / `rootFooter` — では、View は accessory の `.view(_:)` case が運ぶ `KsAnyView` として渡す。`KsAnyView.swiftUI { ... }` は SwiftUI の View builder を、`KsAnyView.uiKit { ... }` は `UIView` を返すファクトリをラップする。

```swift
store.updateAccessory(
    target: .rootFooter,
    accessory: .root(.view(.swiftUI {
        Text("Signed in as taro").font(.caption)
    }))
)
```

## 画面全体に Header / Footer を付ける

画面レベルの Header / Footer は設定ツリーではなく View 側が持ち、Modern の Section Container の装飾対象にはならない。

```swift
KsSettingsView {
    ksSection("General") {
        LabelCell(title: "Version", valueText: "1.0.0")
    }
}
.rootHeader("Welcome back")
.rootFooter {
    Text("© 2026 MyApp").font(.caption)
}
```

## 内容を保ったまま Section Header を隠す

`isHeaderVisible` / `isFooterVisible` は内容を保ったまま非表示にするため、隠れている間の更新は再表示時に現れる。内容がないものを表示させることはできない。

```swift
@State private var showHeaders = true

ksSection("General", isHeaderVisible: showHeaders) {
    LabelCell(title: "Version", valueText: "1.0.0")
}
```

## Section Header の高さを固定する

`headerHeight` は `-1` が自動高さ、正値が固定高さ。text か View かによらず Header にだけ適用され、固定高からはみ出す内容は clip される。

```swift
ksSection("General", headerHeight: 44) {
    LabelCell(title: "Version", valueText: "1.0.0")
}
```
