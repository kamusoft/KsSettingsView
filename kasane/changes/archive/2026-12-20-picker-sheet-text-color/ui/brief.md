# UI Brief: picker-sheet-text-color

## 画面と状態

対象は PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面の色だけ。レイアウト・寸法・字の大きさと書体・文言は変えない。

- **Android のシート型**: 候補の一覧 (PickerCell。単一選択は取消だけ、複数選択は取消と確定)、ホイール (NumberPickerCell・TimePickerCell)、「今日」つきのホイール (`Spinner` 形式の DatePickerCell で `todayText` を指定したとき)
- **Android のカレンダー型**: `Material` 形式の DatePickerCell。日の一覧と、年の選択の一覧 (切り替えたとき) の両方。確定できない状態 (テキスト入力の途中など) の確定の字を含む
- **iOS の PickerCell**: ナビゲーションバーの取消と完了。iOS 26 以降 (取消は ✕、完了は塗り丸 + ✓) と iOS 25 以前 (字だけ) の 2 つの描き方
- **iOS のホイール型**: NumberPickerCell・TimePickerCell・`wheels` 形式の DatePickerCell の入力欄の下に出るホイールとツールバー (取消・タイトル・「今日」・完了)。iOS 26 以降 (取消は ✕、「今日」は丸い枠の字、完了は塗り丸 + ✓) と iOS 25 以前 (字だけ) の 2 つの描き方
- **iOS のカレンダー型**: `calendar` 形式の DatePickerCell のシートの取消・今日・完了 (モックには描いていない。字だけのボタンで、ホイール型のツールバーと同じく `pickerAccentTextColor` が効く)
- **ライト / ダーク**: 3 項目は外観で変えない明示の色として描く。外観ごとに色を変えるのは利用者の手段 (iOS の dynamic な `UIColor`、Android の構築時の選び分け、MAUI の `AppThemeBinding`)。モックの右の列は、復習帳がライトとダークで `pickerAccentTextColor` を選び分けた場合を描いている
- 表示中の選択面が Theme の変更をどう扱うかは変更前と同じ (Android とモーダルで出る iOS の選択面は開いた時点の配色のまま。iOS のホイール型は表示中の行の再構成で組み直される)。Theme を変えたあとに開いた選択面は新しい値で描かれる

## リファレンス注釈

references/ なし (既存の部品の色の指定だけで、レイアウトと寸法は変えない)。

## デザイントークン参照

色はすべて Theme の解決値を使い、生値をライブラリに持ち込まない。

- 地に直接載る字 (取消・「今日」・字だけの確定と完了・ホイールで選択中の行・カレンダーの「今年」) ← `Theme.pickerAccentTextColor` → 今の解決 (Android と iOS の PickerCell はアクセントの色の 3 段解決、iOS のホイール型とカレンダー型は Cell の `accentColor` → OS 既定の tint。iOS のカレンダー型の「今日」は OS 既定の tint)
- 塗りの確定の塗り ← (Android の `Spinner` だけ `DatePickerCell.androidButtonColor` →) `Theme.pickerConfirmButtonColor` → 今の解決
- 塗りの確定の上の字 ← `Theme.pickerConfirmButtonTextColor` → `Theme.backgroundColor` (Android だけ。iOS の ✓ の色は OS が決め、項目を持たない)
- アクセントの色のまま: 選択の印、ホイールの帯、「今日」の枠、カレンダーの選択日・選択中の年の塗り、今日の日付の枠、入力欄の枠とキャレット、iOS の picker 本体の `tintColor`

モックの凡例に書いた色は、復習帳がこの 3 項目と `cellAccentColor` に指定する**例示の値**で、ライブラリの既定の色ではない。新しい役割の候補は無い (既存の Theme の色の項目に 3 つを足すだけ)。

モックの左の列 (3 項目を指定しない) は、今の実装の描画と照合して描いた (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/` の `SheetChrome.kt`・`PickerSelectionSheet.kt`・`KsWheelView.kt`・`DateSelectionSheet.kt`・`DateCalendarDialog.kt`・`PickerDialogColors.kt`・`DatePickerCellViewHolder.kt`、`ios/Sources/KsSettingsViewUI/` の `PickerListViewController.swift`・`EmbeddedPickerToolbar.swift`・`DatePickerCalendarSheetController.swift`・`DatePickerCellView.swift`): Android の取消の字・確定の塗り・選択の印・ホイールの選択中の行の字と帯・「今日」の字と枠・カレンダーの操作行と「今年」の字はアクセントの色、確定の字は `Theme.backgroundColor` (未指定ならライブラリの既定の下地色で、ダークでは黒い字になる)、カレンダーの選択日の字は塗りとのコントラストで選ぶ黒。iOS の PickerCell は 3 段解決したアクセントの色。iOS のホイール型のツールバーは Theme のアクセントを見ず、Cell の `accentColor` も無いので tint を指定しない — iOS 26 以降は完了の塗りが OS 既定の青で、✕ と「今日」は既定の字の色 (ライトは黒、ダークは白)、iOS 25 以前はすべて OS 既定の青の字 (下の実測の結果の 4)。

## iOS のカレンダー型の照合の基準

`calendar` 形式の DatePickerCell のシートはモックに描いていないので、実装後の画面は部位ごとに次の基準で照合する (tasks.md 5.1)。照合は iOS 26 以降と iOS 25 以前の両方で、ライトとダークの両方で行う。

| 部位 | 3 項目を指定しない | `pickerAccentTextColor` を指定 |
|---|---|---|
| 取消・完了の字 | Cell の `accentColor`。無ければ OS 既定の tint | `pickerAccentTextColor` |
| 今日の字 (`todayText` を指定したとき) | OS 既定の tint (Cell の `accentColor` があっても付かない) | `pickerAccentTextColor` |
| カレンダー本体 (選択日など) | Cell の `accentColor`。無ければ OS 既定 | 変わらない |
| タイトル・地 | 変更前と同じ | 変わらない |

`pickerConfirmButtonColor` はこの形式に効かない (塗りの完了が無い)。

## iOS の描画の実測

依頼元が 2026-12-20 に、KsSettingsView を使わない UIKit だけの最小の確認用アプリで、iOS 18.6 / 26.0 / 27.0 の Simulator のライトとダークを撮った。証跡は change 内の `evidence/spike-ios-18-light.png`・`evidence/spike-ios-18-dark.png`・`evidence/spike-ios-26-light.png`・`evidence/spike-ios-26-dark.png`・`evidence/spike-ios-27-light.png`・`evidence/spike-ios-27-dark.png` (個人情報が写っていないことを確認済み)。画面は、ナビゲーションバー (`.cancel` と `.done` にボタンごとの tint)、A: `UIToolbar.tintColor` だけを指定、B: ツールバーのボタンごとに tint を指定、C: B に `setTitleTextAttributes` で赤を足したもの、画面の下に `inputAccessoryView` に載せた B。

1. iOS 26.0 / 27.0 では、ナビゲーションバーとツールバー (`inputAccessoryView` を含む) の両方の `.done` が塗り丸 + ✓ で描かれる。塗りは `.done` の tint
2. iOS 18.6 では、両方の `.done` が字だけで描かれる
3. iOS 26.0 / 27.0 の ✓ の色は OS が決め、`setTitleTextAttributes` で変わらない。記号の色だけを指定する公開 API は無い (ツールバーでは白、ナビゲーションバーでは 27.0 が白、26.0 が少し黄みがかった白)
4. iOS 26.0 / 27.0 では、`UIToolbar.tintColor` だけを指定すると (A) 完了の塗りにしか色が付かず、✕ と「今日」は既定の字の色のまま。ボタンごとに tint を指定すると (B) ✕ と「今日」にも色が付く。iOS 18.6 では A でもすべてのボタンの字に色が付く

この結果で、仕様の iOS の効く所を確定した (完了は iOS 26 以降が塗りで `pickerConfirmButtonColor`、iOS 25 以前が字で `pickerAccentTextColor`。iOS は `pickerConfirmButtonTextColor` を持たない)。

## 承認モック
mock/picker-text-color.html を採用 (approved.png) — 2026-12-20 オーナー承認

- 1 案のみ提示した。色は利用者が指定した値をそのまま当てるだけで、デザインの分かれ道が無いため (前例 add-entrycell-placeholder-color と同じ)
- `approved.png` は 1 枚にライトとダークの全形式 (Android のシート型 3 つ・カレンダー型、iOS の PickerCell 2 つ・ホイール型のツールバー 2 つ) を、未指定と復習帳の値の 2 列で並べている
- 承認は Native の 3 項目の名前 (`pickerAccentTextColor`・`pickerConfirmButtonColor`・`pickerConfirmButtonTextColor`) を含む。MAUI での名前 (`PickerAccentTextColor`・`PickerConfirmButtonColor`・`AndroidPickerConfirmButtonTextColor`) は maui/ADR-0004 の規則から導いたもので、オーナーには個別に聞いていない
- 現行との照合 (lessons spec-review L-003): 左の列の各部位の色を、上の「デザイントークン参照」に挙げたソースと照合した。iOS のホイール型のツールバーは「iOS の描画の実測」の結果の 4 と照合した

## 照合の結果

2026-12-20 に依頼元が撮影し、照合した (tasks 5.1・5.2)。リポジトリの写しを一時フォルダに作って撮影したので、Sample と検証ホストのファイルは変えていない。

- 画像 (`ui/verification/`):
  - `native-light.png`・`native-dark.png`: Native の全形式。未指定と復習帳の値の 2 列
  - `android-calendar-states-light.png`: 今年が選択中の年である年の一覧と、確定できない状態の操作行
  - `maui.png`: MAUI
  - `cellAccentColor` はすべて #DBA529
- 環境: Android は API 36 の Emulator、iOS は 18.6 と 26.0 の Simulator
- モック (`mock/approved.png`) との照合:
  - ライトとダークの全形式で、効く部位と効かない部位の色がモックと一致した
  - iOS のカレンダー型は、上の「iOS のカレンダー型の照合の基準」の部位ごとの基準と一致した
  - 選択の印・ホイールの帯・「今日」の枠・カレンダーの選択日と選択中の年の塗り・今日の日付の枠は、指定してもアクセントの色のまま
  - 今年が選択中の年でもあるときは、指定しても黒い字のまま
  - 確定できない状態の確定の字は、指定した色を減光した色
- 変更前との比較: 3 項目を指定しない画面と、変更前のコード (848a066) の画面を画素単位で比較した (Android 10 組、iOS 16 組。ステータスバーは除外)
  - Android は 10 組とも完全に一致した
  - iOS は 12 組が完全に一致し、3 組は 1/255 の差だけ、1 組はホームインジケーター (OS が描く部分) だけが違った
- MAUI (検証ホストの写し。3 つのプロパティは XAML の `AppThemeBinding` で指定):
  - 指定した値がライトとダークの両方で反映される
  - `AndroidPickerConfirmButtonTextColor` だけを指定すると、Android の確定の字だけが変わり、iOS の見た目は変わらない
  - `null` に戻して開くと、未指定と同じ色に戻る
  - 表示中に外観を切り替えてから開くと、切り替えたあとの外観の色になる (ライト→ダーク、ダーク→ライトの両方)
- モックとの違いは文言の言語だけ (撮影した端末の言語の都合で、取消と確定が英語)
- オーナーの最終確認: 2026-12-20 承認済み。依頼元が `ui/verification/` の `native-light.png`・`native-dark.png`・`maui.png` を見せて最終の見た目として承認してもらえるかを聞き、オーナーが「承認する」と答えた
