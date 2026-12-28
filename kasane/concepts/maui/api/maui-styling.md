---
type: concept
title: スタイルの MAUI 表現 (Theme / CellStyle / ListStyle)
description: native の Theme / CellStyle / style 切替が KsSettingsView.Maui でどう公開されるか — 個別プロパティへの展開・Android で効く書体名・未設定の色と外観・Cell の色を外観ごとに変える手段とマルチウィンドウでの制約・Style が当たる範囲・ListStyle・Section 装飾 4 属性・選択面の字と確定ボタンの色・選択面の取消と確定の文字・プロパティ一覧
tags: [maui, facade, styling, theme]
timestamp: 2026-09-17
---

# スタイルの MAUI 表現 (Theme / CellStyle / ListStyle)

この文書を読むと、native の `Theme` (画面全体の既定値) と `CellStyle` (Cell 単位の上書き)、設定 list の style 切替が `KsSettingsView.Maui` でどのプロパティとして公開され、何が facade 側で検証されず Native に委ねられるかが分かる。facade の入口は [MAUI facade の公開契約](maui-facade.md)、視覚的契約の共通部分は [設定 list の外観](../../core/styling/list-appearance.md) を先に読むと分かりやすい。決定の経緯は maui/ADR-0008 (公開面方針)・maui/ADR-0023 (ListStyle)・maui/ADR-0024 (SectionMargin の論理方向解釈)・cross/ADR-0032 (Section / Cell の論理子化)。

## 公開の形

画面全体の既定値 (native の `Theme` に対応) は SettingsView の個別プロパティとして展開して公開する。Cell 単位の上書き (native の `CellStyle` に対応) は CellBase / 各 Cell のプロパティと Cell 固有の `AccentColor` (対話型 Cell — Switch / Checkbox / SimpleCheck / Radio / Entry / Picker / NumberPicker / TimePicker / DatePicker — が持つ。画面全体の既定は `CellAccentColor`)。フォントは FontFamily / FontSize / FontAttributes に分けて公開し facade が合成する (maui/ADR-0008)。プロパティの全一覧は下の「プロパティ一覧」。

### Android で効く書体名

`FontFamily` に渡した名前は、facade が変換せずに Native へ渡す。Android では端末が知っている書体名 (`monospace` / `serif` など) だけが効き、知らない名前は既定の書体になる。MAUI の `ConfigureFonts` で付けた登録名も、Android は知らないため既定の書体になる (知らない名前の扱いは bridge のテストで確認済み。登録名を使う MAUI アプリでの表示は未確認)。`FontAttributes` の太字・斜体と `FontSize` はどの書体にも重なる ([スタイル解決](../../core/styling/style-resolution.md) の「Android の font の写し」)。

## 未設定の色と外観 (ライト / ダーク)

色プロパティを設定しない (`null`) とき、facade は未指定のまま Native へ渡し、Native のライブラリ既定に任せる。Native の既定色は 3 platform 共通の light / dark セットで端末の外観に追随するため、色を設定しない SettingsView はダーク端末でも判読できる既定色で描かれ、facade は外観を受け取る型やイベントを持たない ([スタイル解決](../../core/styling/style-resolution.md) の「既定色と外観の追随」)。設定した色は外観で変わらず、`null` に戻すと Native の未指定表現へ写されて Theme または外観既定へ継承する。

`ScrollIndicatorVisible` と `HeaderBackgroundColor` / `FooterBackgroundColor` も、未指定 (`null`) は未指定のまま native へ渡り、facade は自前の既定値で埋めない。そのため見た目は native の契約にそのまま追随する — 未指定または `true` なら両 platform で設定 list と PickerCell の候補リストに縦スクロールバーが出て (`false` で両方消える。回転ホイールには出ない)、背景色が未指定なら text の Header / Footer の領域に list 下地が見える ([core/ADR-0032](../../../decisions/core/0032-header-footer-background-default-transparent.md))。指定した背景色は両 platform とも同じ範囲 (text 形式の Section / Root Header・Footer) に描かれる ([設定 list の外観](../../core/styling/list-appearance.md))。

両外観の色を自分で決める手段は、どの段でも XAML の `AppThemeBinding` で共通する。段によって違うのは、再評価された値が表示へ届く経路だけである ([core/ADR-0031](../../../decisions/core/0031-explicit-cell-color-appearance-contract-and-beta-breaking-change.md)、[cross/ADR-0032](../../../decisions/cross/0032-maui-section-cell-as-logical-children.md))。

| 段 | 手段と届き方 |
|---|---|
| `SettingsView` の Theme プロパティ (`CellTitleColor` / `CellAccentColor` 等) | XAML の `AppThemeBinding` で書く。外観変更時に facade のプロパティ変更 → snapshot → bridge DTO → Native の Theme 再適用まで届き、Android で Activity が再生成されないホストでも表示中に切り替わる (Simulator / Emulator で確認済み) |
| Cell / Section の色プロパティ (`TitleColor` / `AccentColor` / `PlaceholderColor` / `AndroidButtonColor` 等) | 同じく XAML の `AppThemeBinding` で書く。再評価はその Cell の内容更新として Native の Cell 置換まで届き、表示中の行が描き直される (iOS / Android で確認済み。検証ホスト `KsSettingsView.MauiHost` の既定シナリオが回帰資産) |

段で手段が分かれないのは、`Section` / `CellBase` が所属先 (`SettingsView` / `Section`) の論理子であり、設定したどの BindableProperty でも MAUI の binding 機構がそのまま働くためである ([MAUI facade の公開契約](maui-facade.md) の「してはいけないこと・制約」)。`DynamicResource` も同じく、所属先の祖先 (ページ / アプリ) の Resources を差し替えると再評価される。外観の追随のために値を入れ直す購読コードは要らない ([cross/ADR-0032](../../../decisions/cross/0032-maui-section-cell-as-logical-children.md))。

```xml
<!-- 段が違っても書き方は同じ -->
<ks:SettingsView CellTitleColor="{AppThemeBinding Light=Black, Dark=White}">
  <ks:Section HeaderText="アカウント">
    <ks:ButtonCell Title="ログアウト"
                   TitleColor="{AppThemeBinding Light=Green, Dark=Magenta}" />
  </ks:Section>
</ks:SettingsView>
```

届いた色のうち見た目を変えるのは、その Cell がその platform で描画に使う項目だけ (`AndroidButtonColor` は iOS で無効、`CustomCell` のテキスト系 style は silent no-op)。

`AppThemeBinding` が見る外観は、対象が `VisualElement` かどうかで変わる。`Section` / `CellBase` は素の `Element` のため window ごとの外観を見ず `Application.Current` の外観に落ちる。窓ごとに異なる外観を持たせるマルチウィンドウ構成では、Cell / Section に書いた `AppThemeBinding` が窓の外観と食い違う色を引き得る ([cross/ADR-0032](../../../decisions/cross/0032-maui-section-cell-as-logical-children.md))。`SettingsView` の Theme プロパティは `View` なのでこの制約を受けない。

## Style の扱い

`SettingsView` は `View` なので XAML の `Style` (暗黙 Style・`x:Key` 付き明示 Style とも) が当たる。`Section` / `CellBase` は素の `Element` であり、暗黙 Style が当たる `NavigableElement` に届かないため **`Style` を設定できない** — 論理子であることと `Style` が当たることは別で、Cell / Section の見た目は上の「プロパティ一覧」のプロパティで指定する ([cross/ADR-0032](../../../decisions/cross/0032-maui-section-cell-as-logical-children.md) の前提)。設定 list 全体の style 切替は `Style` ではなく次の `ListStyle` が担う。

## ListStyle (設定 list の style 切替)

`SettingsView.ListStyle` (`SettingsViewStyle { Classic, Modern }`、非 nullable・既定 `Classic`) — 設定 list の style 切替 ([設定 list の外観](../../core/styling/list-appearance.md))。素直な `Style` は `VisualElement.Style` (XAML の Style 機構) と衝突するため使えない。Theme とは独立の経路で native の style プロパティへ伝わり、切替は設定内容と Section / Cell の identity を変えない (maui/ADR-0023)。

## Section 装飾 4 属性

`SectionMargin` (`Thickness?`) / `SectionCornerRadius` (`double?`) / `SectionBorderWidth` (`double?`) / `SectionBorderColor` (`Color?`) — Modern の Section Container ([設定 list の外観](../../core/styling/list-appearance.md) の「Modern の Section Container」) の外側余白・角丸・Border を Theme として伝える。null (既定) は platform 既定へ委譲し、facade は既定値定数を持たず値の検証 (負値の正規化・radius clamp・例外送出) を行わない — 正規化は Native の描画時のみで、負値・非有限 (NaN・±∞) の寸法は 0 として描画される。

`SectionMargin` の `Left` / `Right` は MAUI 標準の物理座標ではなく **leading / trailing (論理方向)** として解釈し、RTL の左右解決は Native に委ねる (facade は `FlowDirection` を監視しない)。Classic では上下成分のみ適用され左右は無視される (Classic の Section 境界は画面の全幅を占める、という全幅契約 — [設定 list の外観](../../core/styling/list-appearance.md)) (maui/ADR-0024)。

## 選択面の字と確定ボタンの色

Picker 系 4 種の選択面の字と確定ボタンの色は、`SettingsView` の Theme のプロパティだけで指定する (Cell と CellStyle に当たるプロパティは無い — [core/ADR-0038](../../../decisions/core/0038-picker-surface-colors-theme-only.md))。意味と部位ごとの解決は native の Theme の同名の項目が持つ ([スタイル解決](../../core/styling/style-resolution.md#選択面の字と確定ボタンの色))。

| プロパティ | 写す先 |
|---|---|
| `PickerAccentTextColor` | 両 OS の `Theme.pickerAccentTextColor` |
| `PickerConfirmButtonColor` | 両 OS の `Theme.pickerConfirmButtonColor` |
| `AndroidPickerConfirmButtonTextColor` | Android の `Theme.pickerConfirmButtonTextColor`。iOS は項目を持たず、指定しても届かない |

Android だけに効く項目は platform の接頭辞を付けた名前にする (maui/ADR-0004)。ほかの Theme のプロパティと同じく、`null` は未指定として native へ渡り、`AppThemeBinding` で外観ごとに書け、表示中の変更は次に開く選択面から効く。

## 選択面の取消と確定の文字

Picker 系 4 種の選択面の取消と確定の文字も、`SettingsView` の Theme のプロパティだけで指定する ([core/ADR-0040](../../../decisions/core/0040-picker-action-text-theme-only.md))。未指定のときの文字、iOS で記号のまま残る場合、変わらない文字 (「今日」・月・曜日など) は native の規則に従う ([スタイル解決](../../core/styling/style-resolution.md#選択面の取消と確定の文字))。

| プロパティ (`string?`、既定 `null`) | 写す先 |
|---|---|
| `PickerCancelText` | 両 OS の `Theme.pickerCancelText` |
| `PickerConfirmText` | 両 OS の `Theme.pickerConfirmText` |

facade は値を加工せずに native へ渡し、空文字を未指定とみなすのは native である。表示中の変更は次に開く選択面から効き、`null` に戻すと未指定に戻る。

## プロパティ一覧

各プロパティの意味の正は native の `Theme` / `CellStyle` の対応項目で、視覚的契約は [設定 list の外観](../../core/styling/list-appearance.md) と [スタイル解決](../../core/styling/style-resolution.md) が持つ。facade は名前を MAUI 向けに展開して公開するだけで、独自の意味は足さない。

画面全体の既定値 (SettingsView、native の `Theme` に対応):

| 分類 | プロパティ |
|---|---|
| 色・挙動 | `SeparatorColor`、`SelectedColor`、`CellBackgroundColor`、`CellAccentColor`、`DisabledTextColor`、`CellPlaceholderColor`、`ScrollIndicatorVisible`、`RowHeight`、`HasUnevenRows` |
| 選択面の色 | `PickerAccentTextColor`、`PickerConfirmButtonColor`、`AndroidPickerConfirmButtonTextColor` (上記「選択面の字と確定ボタンの色」) |
| 選択面の文字 | `PickerCancelText`、`PickerConfirmText` (上記「選択面の取消と確定の文字」) |
| Header 書式 | `HeaderTextColor`、`HeaderBackgroundColor`、`HeaderFontFamily`、`HeaderFontSize`、`HeaderFontAttributes`、`HeaderHeight` (画面全体の既定。Section ごとの固定高さは `Section.HeaderHeight` — [MAUI facade の公開契約](maui-facade.md)) |
| Footer 書式 | `FooterTextColor`、`FooterBackgroundColor`、`FooterFontFamily`、`FooterFontSize`、`FooterFontAttributes` |
| Cell タイトル既定 | `CellTitleColor`、`CellTitleFontFamily`、`CellTitleFontSize`、`CellTitleFontAttributes` |
| title の折り返し | `CellTitleWrapRatio` (`double?`)。値を丸めずに native へ渡し、範囲外の値と非有限値の扱いは native が決める ([スタイル解決](../../core/styling/style-resolution.md#title-の折り返しの比率)) |
| Cell 値テキスト既定 | `CellValueTextColor`、`CellValueTextFontFamily`、`CellValueTextFontSize`、`CellValueTextFontAttributes` |
| Cell 説明文既定 | `CellDescriptionColor`、`CellDescriptionFontFamily`、`CellDescriptionFontSize`、`CellDescriptionFontAttributes` |
| Cell ヒント既定 | `CellHintTextColor`、`CellHintFontFamily`、`CellHintFontSize`、`CellHintFontAttributes` |
| icon | `CellIconSize`、`CellIconRadius` |
| Section 装飾 | `SectionMargin`、`SectionCornerRadius`、`SectionBorderWidth`、`SectionBorderColor` (上記「Section 装飾 4 属性」) |

Cell 単位の上書き (CellBase、native の `CellStyle` に対応):

| 分類 | プロパティ |
|---|---|
| タイトル | `TitleColor`、`TitleFontFamily`、`TitleFontSize`、`TitleFontAttributes` |
| 値テキスト | `ValueTextColor`、`ValueTextFontFamily`、`ValueTextFontSize`、`ValueTextFontAttributes` |
| 説明文 | `DescriptionColor`、`DescriptionFontFamily`、`DescriptionFontSize`、`DescriptionFontAttributes` |
| ヒント | `HintTextColor`、`HintFontFamily`、`HintFontSize`、`HintFontAttributes` |
| 行・icon | `BackgroundColor`、`IconSize`、`IconRadius`、`Height` |
| Cell 固有 (対話型 Cell) | `AccentColor` |

CustomCell ではテキスト系のスタイル項目は表示に影響しない (silent no-op — [Cell の MAUI 表現](maui-cells.md) の「CustomCell」)。

## 関連

- [MAUI facade の公開契約](maui-facade.md) — facade の入口
- [Cell の MAUI 表現](maui-cells.md) — 各 Cell の公開プロパティと CustomCell の不適用プロパティ
- [設定 list の外観](../../core/styling/list-appearance.md) — Classic / Modern と Section Container の視覚的契約
- [MAUI Native Bridge の interop 境界](native-bridge.md) — Theme / CellStyle / style / Section 装飾の DTO 輸送

決定の経緯: maui/ADR-0008 (AiForms 互換公開面の方針)、maui/ADR-0023 (ListStyle の Theme 独立経路)、maui/ADR-0024 (SectionMargin の論理方向解釈)、cross/ADR-0032 (Section / Cell を SettingsView の論理子にする)
