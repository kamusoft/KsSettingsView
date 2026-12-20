# Delta: cell-types-input (picker-sheet-text-color)

## ADDED Requirements

### Requirement: 選択面の字と確定ボタンの色の Theme 項目

`Theme` は、PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面 (行のタップで開く選択の UI。シート・ダイアログ・入力欄の下に出るホイールとツールバーを含む) の色を指定する次の 3 項目を持つ (SHALL — iOS は `UIColor?`、Android は Compose `Color` で `Color.Unspecified` を未指定とする。platform の色型を直接公開する既存の方針に従う)。どれも既定は未指定である (SHALL)。

| 項目 | 効く所 |
|---|---|
| `pickerAccentTextColor` | 選択面の地に直接載る字のうち、変更前にアクセントの色 (Cell 固有の `accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor` の 3 段解決、または OS 既定の tint) で描いていた字 |
| `pickerConfirmButtonColor` | 塗りで描かれる確定の操作の塗り |
| `pickerConfirmButtonTextColor` | 塗りで描かれる確定の操作の上に載る字 |

`pickerConfirmButtonTextColor` は Android の `Theme` だけが持ち、iOS の `Theme` は持たない (SHALL — iOS 26 以降の塗りの完了の上の ✓ の色は OS が決め、指定する公開 API が無い。iOS 25 以前は塗りの確定が無い。Simulator での実測による)。以下の「3 項目」は、iOS では持っている 2 項目を指す。各項目が platform のどの部位に効くかは settings-view-android-ui / settings-view-ios-ui の Requirement が定める。

- 未指定の項目が受け持つ部位は、変更前と同じ色に解決する (SHALL)。3 項目のどれも指定しないアプリの選択面の見た目は、両 OS のすべての形式で変更前と同じである (SHALL)
- 指定された項目は、その部位で `Cell` 固有の `accentColor` と `CellStyle.accentColor` より優先する (SHALL)。例外は Android の `DatePickerCell.androidButtonColor` で、`Spinner` 形式のヘッダーの取消の字と確定の塗りでは今までどおり最優先する (SHALL)
- 3 項目は互いに独立で、ある項目の指定はほかの項目が受け持つ部位の色を変えない (SHALL)。`pickerAccentTextColor` だけを指定しても、確定の塗りと、その上の字は変わらない
- 次の部位はアクセントの色のまま描き、3 項目の指定で変えない (SHALL): 選択の印、ホイールの選択中の帯、「今日」の枠、カレンダーの選択日と選択中の年の塗り、今日の日付の枠、日付の入力欄の枠とキャレット、iOS の picker 本体の `tintColor`
- 3 項目は Theme の段だけに置き、Cell 固有値と `CellStyle` の段を持たない (SHALL NOT — 選択面だけで使う色で、Cell ごとに替える用途が今は無いため)
- Theme を変えたあとに開いた選択面は、新しい値で描く (SHALL)。表示中の選択面が Theme の変更をどう扱うかは変更前と同じで、この変更では変えない (SHALL — 決定事項は色の指定だけで、挙動は変えない)。変更前の扱いは次のとおり: Android の選択面と、iOS でモーダルで出る PickerCell の選択面・カレンダー型は、開いた時点の配色のまま描き直さない。iOS のホイール型は、表示中の行の再構成でツールバーと picker の状態を組み直す (変更前からの挙動)
- Android で Activity の再生成のあとに提示し直したカレンダー型は、提示し直した時点の Theme で描く (SHALL — 変更前と同じ)
- 3 項目のどれかだけが違う 2 つの Theme は等しくない (SHALL — Theme の同値判定で変更が捨てられないため)
- 明示した色は外観 (ライト / ダーク) の変更でライブラリが置き換えない (SHALL — 明示した色の外観契約に従う。両外観で色を変える手段は既存の platform の慣用のまま)。Android では外観に合わせて未指定の色を既定色で埋める処理が 3 項目を埋めず、未指定のまま残す (SHALL)

**Side Effects**: なし

#### Scenario: 3 項目を指定しないと選択面の色は変更前と同じになる
- **GIVEN** 3 項目をどれも指定しない Theme と、`Theme.cellAccentColor` を指定した構成の PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell (両 OS のすべての選択面の形式)
- **WHEN** 各 Cell の選択面を開く
- **THEN** 取消・確定・「今日」・ホイールで選択中の行の字と、確定の塗りとその上の字は、変更前と同じ色で描かれる

#### Scenario: 字の色の項目は字だけを変える
- **GIVEN** Android で、`Theme.cellAccentColor` に色 A、`pickerAccentTextColor` に色 B を指定した Theme の中の、複数選択の PickerCell と、`todayText` を指定し `androidButtonColor` を指定しない `Spinner` 形式の DatePickerCell
- **WHEN** 各 Cell の選択面を開く
- **THEN** 取消・「今日」・ホイールで選択中の行の字は色 B で描かれ、選択の印・ホイールの帯・「今日」の枠は色 A のまま描かれる (iOS のホイールの選択中の行は変更前からアクセントの色で描かないので、この項目は効かない)

#### Scenario: Cell 固有のアクセントの色より Theme の 3 項目が優先する
- **GIVEN** `pickerAccentTextColor` に色 B を指定した Theme の中の、`accentColor` に色 C を指定した PickerCell
- **WHEN** その Cell の選択面を開く
- **THEN** 取消の字は色 B で描かれ、選択の印は色 C で描かれる

#### Scenario: 字の色だけを指定しても確定の塗りは変わらない
- **GIVEN** `pickerAccentTextColor` だけを指定した Theme の中の、`androidButtonColor` を指定しない Cell
- **WHEN** 塗りの確定を持つ選択面 (Android のシート型の確定、iOS 26 以降の完了) を開く
- **THEN** 確定の塗りとその上の字は、変更前と同じ色で描かれる

#### Scenario: 確定の塗りの項目は字を変えない
- **GIVEN** `pickerConfirmButtonColor` だけを指定した Theme の中の、`androidButtonColor` を指定しない Cell
- **WHEN** 塗りの確定を持つ選択面 (Android のシート型の確定、iOS 26 以降の完了) を開く
- **THEN** 確定の塗りは指定した色で描かれ、取消の字と確定の上の字は変更前と同じ色で描かれる

#### Scenario: Theme を変えたあとに開いた選択面は新しい値で描かれる
- **GIVEN** `pickerAccentTextColor` に色 B を指定した Theme で表示している設定の画面
- **WHEN** `pickerAccentTextColor` を色 F にした Theme を適用してから、選択面を開く
- **THEN** 選択面の字は色 F で描かれる

#### Scenario: Android とモーダルで出る iOS の選択面は開いた時点の配色のまま
- **GIVEN** Android のシート型・カレンダー型、または iOS の PickerCell・カレンダー型の選択面を開いている状態
- **WHEN** `pickerAccentTextColor` を別の色にした Theme を適用する
- **THEN** 表示中の選択面の字の色は変わらず、閉じて開き直すと新しい色で描かれる

#### Scenario: 3 項目だけが違う Theme は等しくない
- **GIVEN** ほかの項目がすべて同じで、`pickerAccentTextColor`・`pickerConfirmButtonColor`・`pickerConfirmButtonTextColor` のどれか 1 つだけが違う 2 つの Theme
- **WHEN** 2 つの Theme を比べる
- **THEN** 等しくないと判定される

#### Scenario: 外観が変わっても明示した色は置き換わらない
- **GIVEN** `pickerAccentTextColor` に固定の色を指定し、ほかの 2 項目を指定しない Theme
- **WHEN** 外観をライトからダークに変えてから選択面を開く
- **THEN** 字は指定した固定の色で描かれ、確定の塗りとその上の字は変更前と同じ解決で、ダークの外観の色で描かれる
