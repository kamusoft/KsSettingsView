---
type: concept
title: スタイルの所有と実効値解決
description: UI 層が Theme と CellStyle を所有し、platform の描画値へ段階的に解決する共通規則。ライブラリ所有の light / dark 既定色と未指定色の外観解決、Android で効く書体の範囲、明示した CellStyle 色 / Cell 固有色の外観契約と platform 別の切替手段、ライブラリ既定色を中立に保ち AiForms 互換色は利用側が設定する方針、Theme だけで指定する title の折り返しの比率・選択面の字と確定ボタンの色・選択面の取消と確定の文字を含む
tags: [styling, theme, cell-style, native-types, dark-appearance]
timestamp: 2026-12-02
---

この文書は、iOS / Android の Theme と CellStyle の所有境界と解決順を説明する。読むと、Core に style を置かない理由、Cell 固有値・CellStyle・Theme・ライブラリ既定・platform default の優先順位、既定色が外観 (ライト / ダーク) にどう追随するか、Theme 更新の境界が分かる。

この文書で Core の Cell 抽象は ID を通して設定ツリーへ参加する最小契約、Cell model はそれに準拠する UI 層の具象値、Native cell は実際に描画する再利用行を指す。Core 抽象は style 型を要求しないが、UI 層の具象 Cell model は `CellStyle` を持てる。3層の関係は [Native Host の責務境界](../architecture/native-host-boundary.md#cell-の3層) を参照する。

## 所有境界

Theme、CellStyle、KsImage、色、font、寸法は UI 層が所有する。Core は `SettingsRoot`、`Section`、`Cell` の構造と identity を表し、見た目の型や実効 style を要求しない。

| 値 | iOS | Android |
|---|---|---|
| 色 | `UIColor` | Jetpack Compose `Color` |
| font | `UIFont` | Jetpack Compose `TextStyle` |
| 寸法 | `CGFloat` | `Dp` |
| 実効値 | `EffectiveStyle` が UIKit 値を解決 | `EffectiveStyle` が Android View 用 ARGB / Typeface / sp へ変換 |

共通化のための `KsColor` / `KsFont` のような中間表現を置かず、各 platform の型と慣例を利用者へ直接公開する。

## 解決順

通常の描画属性は、次の順で最初に指定された値を使う。

1. Cell 種別が持つ意味上の固有値
2. 単一 Cell の `CellStyle`
3. 画面全体の `Theme`
4. ライブラリ既定 (現在の外観の light / dark セット) または platform default

`CellStyle` の未指定値は、Theme から継承する意思を表す。Theme の未指定値は「現在の外観のライブラリ既定を使う」意思を表し、描画時に解決する (下記「既定色と外観の追随」)。どの段にも値がなければライブラリ既定または platform default へ解決し、描画時に未解決値を残さない。未指定の表現は iOS が `nil`、Android の色が `Color.Unspecified` で、旧既定値との値比較で「未指定だったはず」と推測しない ([core/ADR-0030](../../../decisions/core/0030-theme-dark-appearance-library-owned-light-dark-defaults.md))。Android の `Color.Unspecified` は Theme / CellStyle の色フィールドだけでなく、Cell 種別が意味上の固有値として持つ色 (`ButtonCell.titleColor`、選択系・入力系 Cell の `accentColor`、`EntryCell.placeholderColor`、`DatePickerCell.androidButtonColor`) と、対応する Compose DSL 関数の色引数も同じで、`null` を未指定として受ける色引数は無い (色以外のフィールドの未指定は `null`。[core/ADR-0031](../../../decisions/core/0031-explicit-cell-color-appearance-contract-and-beta-breaking-change.md))。

ButtonCell の title 色や Switch / Checkbox の accent など、Cell 固有の意味値は CellStyle より先に解決する。無効状態の text 色は、通常の実効値へ視覚状態を重ねる段階で優先する。

## 特殊な解決規則

通常の4段階だけでは表せない公開値は、次の順で解決する。

- 正の `Theme.cellTitleFontSize` は、`CellStyle.titleFont` を含めて選ばれた最終 title font の size を上書きする。
- hintText の色は `CellStyle.hintTextColor` → `Theme.cellHintTextColor` → `Theme.cellAccentColor` の順で解決する。
- Header / Footer の font は Theme の `headerFont` / `footerFont` を基礎にし、対応する正の `headerFontSize` / `footerFontSize` が最終 size を上書きする。

### valueText の色と font

`CellStyle` → Theme の valueText 既定 → Theme の title 既定 → platform default の順で解決する。EntryCell の入力中テキストの色と font (書体・大きさ) もこの解決順に従い、placeholder は入力欄と同じ font で描く。EntryCell は `valueText` を持たないが、入力欄が表示する値の色と font は valueText 系の契約に属する (iOS / Android 共通)。何も指定しなければ入力欄の字は title の字と同じ大きさになる。

例外は Android の伏せ字の行 (`inputType` が文字・Web・数字のパスワードで、点で伏せる行) で、書体は Android がパスワードに設定する等幅のまま残し、valueText の font からは大きさだけを受ける (太さ・斜体も効かない)。点の間隔を保って文字数を数えやすくするためで、その行の placeholder も等幅になる。伏せずに表示するパスワード (`TYPE_TEXT_VARIATION_VISIBLE_PASSWORD`) は例外に含めず、ほかの行と同じく valueText の書体に従う。

### icon size / radius

`CellStyle` → Theme → 既定 (24pt / 24dp と radius 0) の順で解決する。icon size は正の有限値のみ、radius は 0 以上の有限値のみを有効とし、無効値 (負・NaN・±∞) は未指定として次の段へ進める (正値を要求する `rowHeight` / `cellTitleFontSize` と同じパターン)。解決済み値は両 platform とも icon の正方形枠へ反映する ([Cell 共通行のレイアウト](cell-row-layout.md) の icon 枠、core/ADR-0025)。

### title の折り返しの比率

`cellTitleWrapRatio` は `Theme` だけが持ち、`CellStyle` の段を持たない。未指定 (`nil` / `null`、既定) の画面では、title と valueText を 1 行で描き、収まらない分は末尾を省略する。描画では 0.1 未満の値を 0.1、0.9 を超える値を 0.9 として扱うため、0 や 1 を指定しても title と valueText のどちらも消えない。NaN と無限大は未指定として扱う。幅の分け方は [Cell 共通行のレイアウト](cell-row-layout.md#title-の折り返しの比率を指定した画面) が持つ (core/ADR-0039)。

iOS の `Theme` の `==` は、この項目の NaN どうしを等しいとみなす。`Double` の `==` のままでは NaN を持つ `Theme` が自分自身とも等しくならず、同値の `Theme` の適用を省く判定が効かないので、`SettingsRootStore` ([Store の状態と更新通知](../architecture/store-and-update-streams.md)) を監視する SwiftUI の画面で適用と再評価が止まらなくなる。Android の `Theme` は data class で、生成される `equals` が NaN どうしを等しいとみなすため、特別な扱いは要らない。

### Section 装飾4属性

`sectionMargin` / `sectionCornerRadius` / `sectionBorderWidth` / `sectionBorderColor` は Section 単位の属性のため `CellStyle` 段を持たず、Theme → **platform default** の2段で解決する。margin の既定は style 間・platform 間とも同値の既定寸法で、Classic は水平成分を無視する (core/ADR-0027)。Theme へフラットに直置きし、集約用の中間型 (`SectionStyle` 等) を作らない。装飾の意味論は [設定 list の外観と補助領域](list-appearance.md) を参照する。

### 選択面の字と確定ボタンの色

PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面 (行のタップで開く選択の UI) の字と確定ボタンの色は、`Theme` だけが持つ次の 3 項目で指定する。この文書で「アクセントの色の3段解決」は、Cell 固有の `accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor` の順で最初に指定された色を指す (選択の印やスイッチの色と同じ解決)。3 項目は Cell 固有値と `CellStyle` には無く、指定されればその部位で Cell 固有の `accentColor` と `CellStyle.accentColor` より先に効く。通常の4段階では Cell 固有値と CellStyle が Theme より先に効くので、その例外になる ([core/ADR-0038](../../../decisions/core/0038-picker-surface-colors-theme-only.md))。

| 項目 | 効く所 | 未指定のとき | 持つ platform |
|---|---|---|---|
| `pickerAccentTextColor` | 選択面の地に直接載る操作の字 — 取消 (iOS の記号の ✕ を含む)・「今日」ボタンの字・字だけで描く確定と完了。Android はさらに、ホイールで選択中の行の字と、カレンダーの年の一覧で今年を示す「今年」の字 | 部位の既定の色。Android の全部位と iOS の PickerCell はアクセントの色の3段解決、iOS のホイール型とカレンダー型は Cell の `accentColor` (無ければ OS 既定の tint。iOS 26 以降のホイール型の ✕ と「今日」は下記のとおり OS 既定の字の色)、iOS のカレンダー型の「今日」は OS 既定の tint | iOS / Android |
| `pickerConfirmButtonColor` | 塗りで描く確定ボタンの塗り (Android のシート型の確定、iOS で塗り丸 + ✓ で描かれる完了) | アクセントの色の3段解決 (iOS のホイール型は Cell の `accentColor`、無ければ OS 既定の tint) | iOS / Android |
| `pickerConfirmButtonTextColor` | 塗りで描く確定ボタンの塗りに載る字 | `Theme.backgroundColor` の解決値 | Android だけ (iOS の塗り丸に載る ✓ の色は OS が決め、指定する公開 API が無い) |

3 項目は互いに独立で、`pickerAccentTextColor` だけを指定しても確定の塗りは変わらない。例外は Android の `DatePickerCell.androidButtonColor` で、`Spinner` 形式のヘッダーの取消の字と確定の塗りでは 3 項目より先に効く。「選ばれていること」を示す次の部位はアクセントの色のまま残し、3 項目で変えない: 選択の印、ホイールの選択中の帯、「今日」ボタンの枠、カレンダーの選択日と選択中の年の塗り、カレンダーで今日の日付を囲む枠、日付の入力欄の枠とキャレット、iOS の picker 本体の `tintColor`。

既定はどれも未指定で、3 項目を指定しないアプリの選択面は上の表の「未指定のとき」の色で描かれる。Android では、外観に合わせて未指定の色を埋めた解決済み Theme でも、`KsSettingsViewDefaults` の factory が返す Theme でも、3 項目は `Color.Unspecified` のまま残す — 未指定は「部位の既定の色を使う」意思で、外観ごとの既定色を持たないためである。明示した色は外観の変更で置き換えない (下記「既定色と外観の追随」の明示色の契約と同じ)。部位ごとの解決順は選択面の文書 ([PickerCell](../cells/picker-selection-surface.md)・[NumberPickerCell](../cells/number-picker-selection-surface.md)・[TimePickerCell](../cells/time-picker-selection-surface.md)・[DatePickerCell](../cells/date-picker-selection-surface.md)) が持つ。

iOS の完了ボタンは OS が描き方を決めるため、ライブラリは描き方を判定して効かせる項目を選ぶ。塗り丸 + ✓ で描かれるなら `pickerConfirmButtonColor`、字だけで描かれるなら `pickerAccentTextColor` を使う。下の表は OS の描画の観測 (iOS 18.6 / 26.0 / 27.0 の Simulator) で、OS の契約ではない。`calendar` 形式の DatePickerCell のシートは、完了をいつも字だけで描くので、この表の対象に含めない。選択面の文書の「塗り丸で描かれるとき」「字だけで描かれるとき」はこの表で決まる。

| iOS | 完了の描き方 | 効く項目 |
|---|---|---|
| 26 より前 (18 以前) | 字だけ | `pickerAccentTextColor` |
| 26 (Info.plist の `UIDesignRequiresCompatibility` が true) | 字だけ | `pickerAccentTextColor` |
| 26 (上記以外。古い SDK でビルドしたアプリは、判定する公開の手段が無いのでこの行として扱う。実際には字だけで描かれても、効くのは `pickerConfirmButtonColor` になる) | 塗り丸 + ✓ | `pickerConfirmButtonColor` |
| 27 以降 (設定に関係なく) | 塗り丸 + ✓ | `pickerConfirmButtonColor` |

完了が塗り丸 + ✓ で描かれる iOS では、取消も記号の ✕ で描かれ、色はボタンに付けた tint で決まる。ナビゲーションバー (PickerCell) はボタンごとに tint を付けるので、✕ にもアクセントの色が付く。入力ツールバー (ホイール型) は Cell の `accentColor` をツールバー全体の tint として付けていて、iOS 26 以降はツールバー全体の tint が完了の塗りにしか効かないため、✕ と「今日」は OS 既定の字の色になる。`pickerAccentTextColor` を指定したときだけ、ライブラリがボタンごとに tint を付けて ✕ と「今日」にも色を付ける。

### 選択面の取消と確定の文字

PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面の取消と確定 (iOS の完了) の文字は、`Theme` だけが持つ `pickerCancelText` / `pickerConfirmText` で指定する。アプリの中で表示言語を選べるアプリが、選択面の文字をアプリの表示言語に揃えるための項目で、Cell 固有値と `CellStyle` には無い ([core/ADR-0040](../../../decisions/core/0040-picker-action-text-theme-only.md))。既定は未指定で、空文字も未指定として扱う (空白だけの文字は指定になる)。2 項目は互いに独立で、確定の操作を持たない単一選択の PickerCell には `pickerConfirmText` が効かない。下の表のホイール型は NumberPickerCell・TimePickerCell・`wheels` 形式の DatePickerCell、カレンダー型は `calendar` 形式の DatePickerCell を指す。

| 選択面 | 未指定のとき | 指定したとき |
|---|---|---|
| Android の全形式 | 選択面を開く画面の Context の言語で OS が持つ文字 (`android.R.string.cancel` / `android.R.string.ok`) | 指定した文字 |
| iOS の PickerCell の一覧とホイール型で、完了が字だけで描かれるとき | OS の標準の取消と完了 | 指定した文字 |
| iOS の PickerCell の一覧とホイール型で、完了が塗り丸 + ✓ で描かれるとき | OS の標準の記号 (✕ と ✓) | 記号のまま。読み上げ (VoiceOver) の名前だけが指定した文字になる |
| iOS のカレンダー型 | アプリの文字列リソース (`NSLocalizedString`) のキー `Cancel` / `Done` の文字。キーが無ければ英語 | 指定した文字 (iOS のどのバージョンでも字で描く) |

iOS で完了がどちらに描かれるかは、上の「選択面の字と確定ボタンの色」の表で決まる。取消にも同じ判定を使う。表で塗り丸として扱う「古い SDK でビルドしたアプリ」の iOS 26 で、実際には字だけで描かれるときは、画面には OS の文字が出たままで、読み上げの名前だけが指定した文字になる。

ライブラリは渡された文字を翻訳も加工もせず 1 行で表示し、取消と確定が並びきらない長さの文字の表示は保証しない。言語を切り替えるのはアプリの役目で、新しい文字の `Theme` を適用すると、そのあとに開いた選択面から変わる。開いている選択面は、Android の全形式と iOS の PickerCell・カレンダー型では開いた時点の文字のままで、iOS のホイール型では新しい文字がその場で見えることを保証しない。

次のものは 2 項目で変わらない: 操作の色と動作、「今日」の文字 (`DatePickerCell.todayText` で指定する)、`EntryCell` のキーボードの完了、月・曜日・午前と午後の言語 (OS の言語と地域に従う。[core/ADR-0035](../../../decisions/core/0035-date-time-display-follows-user-device-locale.md))。

## Android の font の写し

Android の行の文字は View で描くため、`EffectiveStyle` が Compose の `TextStyle` を `Typeface` と sp へ写す。`TextStyle` のうち効くのは `fontFamily`・`fontWeight`・`fontStyle`・`fontSize` で、`fontSynthesis` は読まない。写した書体は、行の title / description / valueText / hintText、text 形式の Root / Section Header / Footer、行の実効値を引き継ぐ選択面に効く。選択面が太字にする文字 (タイトル・確定・選択中の行・Today) も、渡した書体と斜体を保つ。

| `fontFamily` | 描く書体 | 太さ・斜体を指定しない側 |
|---|---|---|
| 汎用の 4 種 (`FontFamily.SansSerif` / `Serif` / `Monospace` / `Cursive`) | 対応する端末の書体 | 標準の太さ・立体 |
| `android.graphics.Typeface` から作った `FontFamily` | その `Typeface` | 元の `Typeface` の値を残す |
| それ以外 (未指定、`FontFamily.Default`、フォントリソースなどの `Font` から作ったもの、Compose の `Typeface` を独自に実装したもの) | 既定の書体 | 標準の太さ・立体 |

指定した太さと斜体はどの書体にも重なり、写せない書体でも効く。写せない書体はログを出さずに既定の書体になる。`Font` から作った `FontFamily` を写さないのは、読み込みに `Context` を要し非同期にもなり得て、bind のたびに同期で値を求める実効値の解決に乗らないためである。`EntryCell` の入力欄にも valueText の書体と大きさが渡る (伏せ字の行の例外は上の「valueText の色と font」)。

## 表示領域

Theme の canvas（list 全体の下地）背景と Cell 背景は別の領域である。`Theme.backgroundColor` は list 全体、`Theme.cellBackgroundColor` は Cell の既定背景、`CellStyle.backgroundColor` は単一 Cell の背景を表す。一方の値から他方を推論しない。

Header / Footer、separator、選択色なども Theme が持つが、各 platform の list 構造に合わせて適用する。

## platform theme の前提

platform default の最終段は各 platform の標準的な既定値へ解決する。Theme の色の既定はこの段ではなくライブラリ既定 (light / dark セット) が持ち、iOS では Cell の title (`UIColor.label`)・description (`.secondaryLabel`)・ButtonCell の title (`.systemBlue`) だけがシステム色として外観に追随する (下記「既定色と外観の追随」)。Android はライブラリが同梱する Material3 派生テーマ (DayNight) から解決し、ホストアプリの XML テーマには依存しない — ライブラリ所有の UI (標準 Cell の行・chrome・選択面) は常に同梱テーマでラップした Context で生成され、ホストのテーマ属性 (カスタム色・dynamic color を含む) は反映されない ([android/ADR-0020](../../../decisions/android/0020-bundled-theme-always-wrap-host-independent.md))。ホストの XML テーマ・Activity 型に前提はなく、最小テーマ + `ComponentActivity` の構成でも全 Cell が動作する。見た目の調整はライブラリの Theme / CellStyle で行う。

Android で同梱テーマから解決される値 (chrome・選択面の配色、EntryCell の placeholder の既定 `textColorHint`、Switch のオフ色) のライト / ダークと、ライブラリ既定色の light / dark セットの選択は、どちらも端末の夜間モードとアプリの uiMode 制御 (Activity の Configuration 上書き・`AppCompatDelegate.setDefaultNightMode` 等) で決まる。ホストが XML テーマで Dark 系を明示するだけの指定は反映されない。Cell title の既定は同梱テーマの `textColorPrimary` から動的に解決せず、ライブラリ既定の値 (ライト #000000 / ダーク #FFFFFF) を使う。

利用者所有コンテンツ (CustomCell の content・`KsAnyView` 経由の利用者 View) は隔離の対象外で、従来どおりホストの Context (ホストテーマ) で解決される。利用者へ渡る Context はホストが `KsSettingsView` に渡した Context そのもの (同じインスタンス) で、設定 list 自身を同梱テーマ付きの Context から生成していてもこの保証は変わらない — ホストがテーマを被せた Context を渡せば、利用者所有コンテンツはそのテーマの属性を解決できる。

### 既定色と外観の追随

Theme を渡さない、または一部だけ上書きしたときの既定色は、3 platform ともアプリ外観 (iOS のライト / ダーク、Android の夜間モード) に追随する。ライブラリが light / dark の 2 セットの既定色を所有し、未指定の色だけを描画時に現在の外観のセットへ解決する。明示指定された色は外観で変えない ([core/ADR-0030](../../../decisions/core/0030-theme-dark-appearance-library-owned-light-dark-defaults.md))。

light セットは外観追随を入れる前からの固定値、dark セットは iOS の dark システムパレットを不透明に近似した値で、3 platform で同じ生値を置く。Header / Footer 背景だけは例外で、両セットとも透明である ([core/ADR-0032](../../../decisions/core/0032-header-footer-background-default-transparent.md))。生値の正はコード (iOS `Theme.swift` の既定色定数と dark 定数、Android `KsThemePalette`) で、3 面同値であることはテストが定数比較で固定する。

| 色ロール (Theme のフィールド) | light | dark |
|---|---|---|
| list 下地 `backgroundColor` | #FFFFFF | #000000 |
| Cell 背景 `cellBackgroundColor` | #FFFFFF | #1C1C1E |
| separator `separatorColor` | #C8C7CC | #38383A |
| 選択中背景 `selectedColor` | #D9D9D9 | #2C2C2E |
| accent `cellAccentColor` | #007AFF | #0A84FF |
| 無効時文字 `disabledTextColor` | #999999 | #636366 |
| Header / Footer 背景 `headerBackgroundColor` / `footerBackgroundColor` | 透明 | 透明 |
| Header / Footer 文字 `headerTextColor` / `footerTextColor` | #6D6D72 | #8E8E93 |
| Cell title `cellTitleColor` | #000000 (iOS は `.label`) | #FFFFFF (iOS は `.label`) |
| Cell description `cellDescriptionColor` | #6D6D72 (iOS は `.secondaryLabel`) | #8E8E93 (iOS は `.secondaryLabel`) |
| ButtonCell title (Theme にフィールドなし) | #007AFF (iOS は `.systemBlue`) | #0A84FF (iOS は `.systemBlue`) |

iOS の title / description / ButtonCell title はシステム色のままで、生値は OS の解釈に従う (dark の `.secondaryLabel` は半透明の合成値になり Android の不透明値と厳密には一致しない — 意図的な platform 差)。valueText / hintText / placeholder / `sectionBorderColor` は外観で決まる既定値を持たず、既存のフォールバック (valueText → title、hintText → accent、placeholder → 同梱テーマの現在の外観の hint 色、Border → 透明) に委ねる。

外観の表し方は platform の慣用に乗せ、Theme の型は変えない。

| platform | 未指定の印と既定の解決 | 利用者が両外観の色を決める手段 | 表示中の外観変更 |
|---|---|---|---|
| iOS | 既定色の `public static let` 自体が `UIColor(dynamicProvider:)` の light / dark の対。描画側は `UIColor` を渡すだけで UIKit が解決する | Theme・CellStyle・Cell 固有値のどれにも dynamic な `UIColor` (asset catalog の色や `UIColor(dynamicProvider:)`) を渡す。Cell の差し替えは要らない | trait 変更で既定色・利用者の dynamic 色とも描き直され、固定色は変わらない。CGColor を layer に置く箇所 (Section 装飾の Border、`KsCheckBoxView` の accent の塗りと枠) はライブラリが trait 変更を受けて再解決する |
| Android | `Color.Unspecified` が未指定 (Theme・CellStyle・Cell 固有色とも)。`KsSettingsView` が Theme を受け取った時点で現在の夜間モードのセットで未指定を埋めた解決済み Theme を 1 箇所で作り、描画に関わる全箇所はそれだけを読む。Cell 固有色は行の bind 時に `Unspecified` なら次の段へ倒す。公開 factory は `KsSettingsViewDefaults` ([Android Native Host](../../android/api/android-native-host.md)) | 構築時に `isSystemInDarkTheme()` (Compose) または Configuration の uiMode (View) で light / dark の Theme・CellStyle・Cell 固有色を選んで渡す。Compose 入口の `theme` の既定値式は `KsSettingsViewDefaults.theme()` | 夜間モードの Configuration 変更を View が受けたら未指定色だけを再解決し、既存の Theme 更新経路で再適用する。明示指定色は変わらない — Compose DSL では外観で選び直した色の再 composition が内容更新として行へ届き、Store / View 経路では `replaceCell` / `replaceCells` で style または Cell 固有色を差し替えた Cell に置き換える (どちらも行は作り直されない。Activity が再生成される構成では再構築で切り替わる) |
| MAUI | facade は未指定 (`null`) を native に渡し、native の既定に任せる (Android bridge は Cell 固有色の `null` を `Color.Unspecified` へ写す)。facade・DTO の変更なし | `SettingsView` の Theme プロパティも Cell / Section のプロパティも、XAML の `AppThemeBinding` で書く (下記「明示した CellStyle 色と Cell 固有色」) | native と同じ。Theme プロパティは facade → bridge → native の Theme 再適用まで、Cell の色は facade → snapshot → bridge → native の Cell 置換として表示中の行に届く |

Android の Cell title / description の既定は、解決済み Theme にも `KsSettingsViewDefaults` の factory が返す Theme にも載せず、実効 style の解決の最終段で外観から選ぶ。Theme の title が常に値を持つと ButtonCell の 4 段解決 (ButtonCell → CellStyle → Theme の title → ButtonCell 既定) が最終段へ到達せず、ButtonCell の title が通常の文字色になるためである。帰結として、端末がライトのまま `KsSettingsViewDefaults.darkTheme()` を渡すような食い違った組み合わせでは title / description だけ端末側の外観の既定になる (固定したい場合は返された Theme を `copy` して明示する)。

Sample の dark プリセットは AiForms 互換色を暗色へ写した Sample 固有の配色で、ライブラリの dark 既定とは別物であり製品契約ではない (下記「Sample の AiForms 互換色」)。

### 明示した CellStyle 色と Cell 固有色

利用者が `CellStyle` または Cell 固有値として明示した色は、Theme の明示色と同じくライブラリが置き換えない。表示中に外観が変わっても明示色は変わらず、同じ行の未指定の色だけが現在の外観の既定へ再解決される。両外観で異なる色を使う手段は上の表のとおり platform の慣用に乗せ、ライブラリは Cell へ外観を渡す型やコールバックを公開しない — Cell 粒度の追随機構は、Store 経路の利用者が `replaceCell` を 1 回書く手間を省くために Cell 抽象か Store へ外観の概念を持ち込むことになり、見合わないと判断した ([core/ADR-0031](../../../decisions/core/0031-explicit-cell-color-appearance-contract-and-beta-breaking-change.md))。

MAUI では、どの段でも手段は XAML の `AppThemeBinding` で共通する。facade の `Section` / `CellBase` は所属先 (`SettingsView` / `Section`) の論理子であり、設定したどの BindableProperty でも binding が外観変更と祖先の Resources 変更で再評価されるためである ([MAUI facade の公開契約](../../maui/api/maui-facade.md))。再評価された値は同じプロパティへの直接代入と同じ経路で行に届くので、外観を購読して値を入れ直すコードは要らない ([cross/ADR-0032](../../../decisions/cross/0032-maui-section-cell-as-logical-children.md) が core/ADR-0031 Decision 2 の MAUI 節を改める)。

Cell の色プロパティのうち見た目を変えるのは、その Cell がその platform で描画に使う項目だけ (`DatePickerCell.androidButtonColor` の iOS、表示していないスロットの色、`CustomCell` のテキスト系 style は届いても見た目を変えない)。

### iOS の提示物の外観

Cell から提示するモーダル (PickerCell の選択面・DatePickerCell のカレンダーシート) は、提示元 view の実効外観と window の実効外観が食い違うとき、提示元の外観を提示物とその presentation controller へ引き継ぐ (`PresentationAppearance`)。モーダルの土台 (container view) は提示元の階層ではなく window 直下に置かれるため、ホストが window ではなく root view controller に `overrideUserInterfaceStyle` を掛ける構成 (.NET MAUI の `Application.UserAppTheme` はこの形) では、引き継ぎがないとシートの地色と chrome だけが window の外観 (端末の外観) のまま残る。両者が同じ外観なら上書きを付けず、提示中の外観変更にホストが追随する余地を残す。`inputView` 経由のピッカー (TimePickerCell・NumberPickerCell・wheels 形式の DatePickerCell) は提示コンテナを経由しないため対象外で、同じ構成でも提示元の外観で描かれる。

## Sample の AiForms 互換色

ライブラリの Theme 既定値は、Sample が比較用に持つ AiForms 互換色へ変更しない。AiForms の見た目を再現する application は、利用側の `Theme` として互換色を明示する。Sample はその値を各 platform の `SampleTheme` に置くが、比較用の色値は製品契約ではなく実ソースが正である ([Sample のプラットフォーム間一致](../../../handbook/cross/sample-parity.md))。

この境界により、ライブラリ既定値は platform default を含む通常の解決順を維持し、特定の移植元 application の配色をすべての利用者へ暗黙適用しない。

Sample の `SampleTheme` は互換色の light プリセットと、それを暗色へ写した dark プリセットの対を持ち、Sample のルートメニューの外観切替 (システム / ライト / ダーク) がダークのとき dark 側を渡す。dark プリセットは AiForms 原典に無い Sample 固有の配色で、light 側と同じく製品契約ではない。

## Theme 更新

Theme は `SettingsRoot` の構造ではなく独立した表示状態である。同値 Theme は再適用せず、変更時は Section / Cell ID を維持したまま、各 platform が対応する表示属性を再評価する。表示中の Cell と canvas に加え、text 形式の Root / Section Header / Footer も両 platform とも表示中のまま色・フォントを再適用する。View 形式の accessory は Theme 通知の再適用対象にしない — 再 bind すると hosted view の内部状態が失われるためで、適用範囲の三分割は [表示状態同期](../architecture/display-state-synchronization.md) を参照する。Android はさらに行の背景と Section 装飾を再評価する。

夜間モードの Configuration 変更で未指定色を再解決したときも、同じ更新経路で再適用する (利用者の Theme は変わらないため同値スキップは通らず、内部経路で直接呼ぶ)。行が同梱テーマの属性から引く値 (placeholder の hint 色・Switch のオフ色) も再 bind 時に現在の外観のテーマ付き Context から引き直す。表示中の選択面・カレンダーの選択面は開いた時点の配色のまま (再配色も作り直しもしない) で、閉じて開き直したときから新しい外観になる。

## 保証すること

- Core の Cell 抽象へ style 型を要求しない。
- Cell 固有値、CellStyle、Theme、ライブラリ既定 (現在の外観の light / dark セット) または platform default の順で解決する。
- Theme を渡さない・一部だけ上書きした利用者は、3 platform ともダーク外観で判読できる既定色で描かれる。ライトの既定色はセットの値で固定で、ホストや同梱テーマの属性から動的に変わらない。
- 明示指定された色 (Theme・CellStyle・Cell 固有値のいずれも) はライブラリが別の値へ置き換えない。外観が変わっても利用者が渡した値のまま描き、同じ行の未指定色だけを再解決する。
- Android の色の未指定は Theme・CellStyle・Cell 固有色とも `Color.Unspecified` の 1 流儀で、`Unspecified` 同士の Cell は等価。
- dark セットの生値は 3 platform で同値 (iOS がシステム色のまま残すロールを除く)。
- size 専用フィールド、valueText / hintText の fallback、選択面の字と確定ボタンの色 (`Theme` だけが持ち、指定すれば Cell 固有の `accentColor` と `CellStyle.accentColor` より先に効く。Android の `androidButtonColor` は例外) を通常の4段階と区別する。
- canvas 背景と Cell 背景を別の表示領域として扱う。
- Theme 更新で設定ツリーの identity と構造を変えない。
- iOS の Cell から提示するモーダルは、提示元と window の実効外観が食い違う構成でも提示元の外観で描かれる。

## してはいけないこと

- 共通化のためだけに論理色・論理 font の中間型を追加しない。
- CellStyle の未指定値を「透明」「0」などの実値として扱わない。
- 未指定を旧既定値との値比較で推測しない。未指定の印は iOS が既定色の dynamic 定数そのもの、Android が `Color.Unspecified`。
- Android で `Color.Unspecified` を ARGB へ変換しない (透明な黒になる)。描画に関わる箇所へは解決済み Theme だけを渡す。
- Theme 更新を `SettingsRootDiff` へ混ぜない。
- Cell へ外観を渡す型やコールバックを公開しない。手段は platform の慣用に乗せる (上記「明示した CellStyle 色と Cell 固有色」、[core/ADR-0031](../../../decisions/core/0031-explicit-cell-color-appearance-contract-and-beta-breaking-change.md))。
- ホストの XML テーマや Compose `MaterialTheme` でライブラリ UI の配色を調整できると想定しない — ライブラリ UI はホストテーマから視覚隔離されている ([android/ADR-0020](../../../decisions/android/0020-bundled-theme-always-wrap-host-independent.md))。

## 関連

- [Cell 共通行のレイアウト](cell-row-layout.md)
- [Cell の視覚状態](cell-visual-states.md)
- [設定 list の外観と補助領域](list-appearance.md)
- [Store の状態と更新通知](../architecture/store-and-update-streams.md)
- [iOS Native Host](../../ios/api/ios-native-host.md)
- [Android Native Host](../../android/api/android-native-host.md)
