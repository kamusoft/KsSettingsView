# Exploration: picker-sheet-text-color

## 課題 / 動機

起票元: ../Remorica/kasane/changes/archive/2026-12-08-kmp-text-contrast-help-link/exploration.md

**選択シートの字の色を、チェックボックス・ラジオ・スイッチの色 (`cellAccentColor`) と別に指定したい**

### 何が起きたか

復習帳 (Remorica) の KMP 版で、白・薄い地に載せたアクセントの色 (黄色 #FFBF00) の字が読みにくい (白い地の上での明るさの差が目安 1.7 対 1) ので、オーナーの決定 (2026-12-08) で、その字をタイトルの色 (#CC9900) にそろえた。アプリで色を指定している字はすべて直したが、KsSettingsView の選択シートの字は直せなかった:

- 対象の字: PickerCell・TimePickerCell・DatePickerCell のシートの見出しの取消・確定、「今日」のボタン、ホイールで選んでいる行の文字 (Android は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateSelectionSheet.kt`・`KsWheelView.kt`、iOS は `ios/Sources/KsSettingsViewUI/PickerListViewController.swift` のバーのボタンの tint)
- これらは `Theme.cellAccentColor` (3 段解決: `PickerCell.accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor`) で描かれる。同じ色がチェックボックス・ラジオ・スイッチ・入力の挿入位置にも使われるので、アプリが替えると字以外も変わる

### 相手に関係する理由

Remorica は KsSettingsView に依存している (設定画面・間隔の編集・教材の登録・ご意見で PickerCell 系を使う)。アプリの規約 (`../Remorica/kasane/handbook/text-color.md`) では、選択シートの字はライブラリに口ができるまで今のまま (アクセントの色) にしている。

### 提案する対応 (判断は KsSettingsView に委ねる)

選択シートの字 (見出しの操作・「今日」・選んでいる行) の色を指定できる Theme の項目を足す (例: `selectionSheetTextColor`。既定は今の解決結果のアクセントの色で、今の利用者の見た目は変わらない)。DatePicker には Cell ごとの `androidButtonColor` があるので、それとの関係も整理する。

### 復習帳のリニューアルで必要になった (2026-12-20)

復習帳のリニューアルの配色が決まり、この指定が要ることが確定した (オーナーの決定)。チェックボックス・ラジオ・スイッチはメインカラー #DBA529、白・薄い地の字は #8F6500 (ダークは #DBA529) に分ける。今のままだと、選択シートの字が #DBA529 になり、ライトの白い地での明るさの差が 2.2 対 1 にとどまる。

- 要る時期: リニューアルの画面の実装を始める前。モックはこれを待たずに進める
- 復習帳が当てたい形: 選択シートの字だけを #8F6500 にし、チェックボックスなどは `cellAccentColor` のままにする。指定しないアプリの見た目は変えない
- 決定の出典: ../Remorica/kasane/roadmaps/renewal/phases/phase-1-ui-foundation/agenda.md (決定事項「メインカラーと使い分け」「ライブラリが決める字の色」)

### 現状 (2026-12-20 にコードで確認)

Android (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/`):

- シート型 (`PickerSelectionSheet` / `NumberSelectionSheet` / `TimeSelectionSheet` / `DateSelectionSheet`) は `PickerSheetStyle.accentColor` の 1 色で、取消の字・確定の塗り・「今日」の字と枠・ホイールで選択中の行の字と帯・選択の印を描く
- 「確定」は字だけのボタンではなく塗りのボタン (`SheetChrome.kt` の `SheetHeaderView`)。塗りがアクセントの色、字が `Theme.backgroundColor`
- `DatePickerCell` の `Spinner` は、ヘッダーの取消の字と確定の塗りに `androidButtonColor` を最優先で使う (`DateSelectionSheet` の `actionColor`)
- `DatePickerCell` の `Material` (`DateCalendarDialog.kt`) は、操作行 (取消・今日・確定) が字だけのボタンで、どれもアクセントの色。年選択の「今年」の字もアクセントの色。復習帳はこの形式を使っている

iOS (`ios/Sources/KsSettingsViewUI/`):

- `PickerCell` (`PickerListViewController.swift`) は、ナビゲーションバーの取消・完了と選択の印に、3 段解決したアクセントの色を使う
- ホイール型 (`EmbeddedPickerToolbar.swift`。NumberPicker / TimePicker / DatePicker の Wheels) と `DatePickerCalendarSheetController.swift` のボタンは `Cell.accentColor` だけを見ていて、nil なら OS 既定の tint になる。3 段解決との食い違いは `ios-picker-surface-contract-gaps` の 2 で起票済み
- カレンダー型の「今日」のボタンは `Cell.accentColor` があっても着色されない
- ホイールで選択中の行にはアクセントの色が付かない (OS 既定のまま)
- iOS 26 以降では、ナビゲーションバーの `.done` が塗り丸 + ✓ で描かれる (`kasane/concepts/core/cells/picker-selection-surface.md` の観測結果)。iOS 25 以前は字だけのボタン。ホイール型のツールバーの `.done` が iOS 26 以降で塗りになるかは未確認

復習帳の配色では、地に直接載る字は #8F6500 (ダークは #DBA529)、塗りに文字を載せるボタンは両方の外観で #BE8B00 の塗りに白い字と決まっている。字と確定の塗りは別の色になる。

## 検討した選択肢 (却下案と理由を含む)

1. **載せる段**
   - Cell 固有値 → CellStyle → Theme の 3 段解決 — 却下: Picker 系 4 種の Cell すべてと CellStyle に公開 API が増えるが、Cell ごとに色を変えたい利用者が今いない。必要になれば互換を保って足せる
   - **採用: Theme だけ**
2. **「確定」の塗りの扱い**
   - 字の色の 1 項目で塗りも変える — 却下: 復習帳のほかの塗りのボタン (#BE8B00 に白) とそろわない。「Text」と付く項目が塗りの色まで変える分かりにくさもある
   - **採用: 確定の塗りと、その上の字の色を別の項目にする**
3. **字の色の項目の名前**
   - `selectionSheetTextColor` (起票時の例) — 却下: 候補の行の字 (タイトルの色) まで変わるように読める。iOS のホイール型と Android のカレンダー型はシートでもない
   - **採用: `pickerAccentTextColor`** (アクセントの色で描いていた字、の意味)
4. **`picker-sheet-background-color` (選択面の地の色) との関係**
   - 一緒に扱う — 却下: 復習帳のリニューアルに必要がなく、対象の Cell など未決の論点が別にある
   - **採用: 別の change のまま。** 名前の接頭辞 `picker` だけをそろえられるようにしておく

## 決定事項

2026-12-20 オーナー決定。

- `Theme` に次の 3 項目を足す。どれも既定は未指定で、未指定なら今の描画の結果と同じ色になる

| 項目 | 効く所 | 未指定のとき |
|---|---|---|
| `pickerAccentTextColor` | 選択面の地に直接載る、アクセントの色で描いていた字 | 今の色 |
| `pickerConfirmButtonColor` | 塗りで描かれる確定ボタンの塗り | 今の色 |
| `pickerConfirmButtonTextColor` | 塗りで描かれる確定ボタンの字 | 今の色 (`Theme.backgroundColor`) |

- `pickerAccentTextColor` が効く字:
  - Android のシート型: 取消、「今日」の字、ホイールで選択中の行の字
  - Android のカレンダー型: 操作行の取消・今日・確定、年選択の「今年」の字
  - iOS の `PickerCell`: 取消。完了は、字だけで描かれる iOS 25 以前だけ
  - iOS のホイール型: ツールバーの取消・今日と、字だけで描かれるときの完了
  - iOS のカレンダー型: 取消・今日・完了
- `pickerConfirmButtonColor` が効く塗り: Android のシート型の確定と、iOS で塗りとして描かれる完了 (iOS 26 以降のナビゲーションバー。ホイール型のツールバーは実際の描画を確認して決める)
- `pickerConfirmButtonTextColor` は Android のシート型の確定だけに効く見込み。iOS の ✓ の色を個別に指定する API は見つかっていない。iOS で効かせられないなら、iOS の Theme には持たせない
- アクセントの色のまま残すもの: 選択の印、ホイールの帯、「今日」の枠、カレンダーの選択日・選択中の年の塗り、今日の日付の枠、入力欄の枠とキャレット、iOS の picker 本体の `tintColor`
- 3 項目は、指定されていれば `Cell.accentColor` と `CellStyle.accentColor` より優先する (役割が別の色のため)。`DatePickerCell.androidButtonColor` だけは今までどおり `Spinner` のヘッダーの取消の字と確定の塗りで最優先
- `pickerAccentTextColor` だけを指定したとき、確定の塗りは変わらない
- 過去の色の項目 (`cellPlaceholderColor`) と同じく、Bridge と MAUI の公開 API にも通す。片方の OS だけに効く項目の MAUI での名前は maui/ADR-0004 の規則に従う
- 新しい項目を指定しないアプリの見た目は、両 OS とも変えない。iOS のホイール型のツールバーが Theme のアクセントの色を見ていない件は、`ios-picker-surface-contract-gaps` に任せて直さない
- 蒸留時に反映: `kasane/concepts/core/cells/` の選択面の 4 文書と `input-cells.md`、`kasane/concepts/core/styling/style-resolution.md`、`kasane/concepts/maui/api/maui-styling.md` — 選択面の字と確定ボタンの色の解決順

復習帳での指定: `pickerAccentTextColor` はライト #8F6500・ダーク #DBA529、`pickerConfirmButtonColor` は #BE8B00、`pickerConfirmButtonTextColor` は #FFFFFF。

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

- 未起票: 選択面だけで使う色は Theme の段だけに置き、Cell 固有値と CellStyle の段を持たせない。標準の解決順 (Cell 固有値 → CellStyle → Theme) と違う形で、`picker-sheet-background-color` など選択面の色を足すときの前例になる。理由と却下案は「検討した選択肢」の 1

## 未決の論点

なし。探索の時点で残っていた次の 2 点は、提案の前に Simulator で実測して決まった (2026-12-20。画像は `evidence/spike-ios-*.png`、結果は `ui/brief.md`)。

- iOS のホイール型のツールバーの完了は、iOS 26 以降では塗りで描かれる。`pickerConfirmButtonColor` が効く
- iOS の ✓ の色は OS が決める。`pickerConfirmButtonTextColor` は iOS に持たせない

## UI 素材 (ui/references/ の一覧と注釈)

なし (既存の部品の色の指定だけで、レイアウトと寸法は変えない)

## 変更級の推奨: M (2026-12-20 オーナー確定)

公開 API が増える (Native の Theme と MAUI)。設計は既存の色の項目の追加にならい、レイアウト・挙動・データ形式は変わらない。
