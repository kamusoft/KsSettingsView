# Delta: cell-types-input (picker-action-text-override)

## ADDED Requirements

### Requirement: 選択面の取消と確定の文字の Theme 項目

`Theme` は、PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面 (行のタップで開く選択の UI) の操作の文字を指定する 2 項目を持つ (SHALL — iOS は `String?`、Android は `String?`)。どちらも既定は未指定 (`nil` / `null`) である (SHALL)。

| 項目 | 効く所 |
|---|---|
| `pickerCancelText` | 選択面を確定せずに閉じる操作 (取消) |
| `pickerConfirmText` | 選んだ値を確定する操作 (iOS の完了、Android の OK) |

- 指定した文字は、4 種の Cell の選択面のすべての形式で、対応する操作の文字として表示する (SHALL)。例外は、OS が操作を記号で描くとき (settings-view-ios-ui が定める) で、記号のまま表示し、指定した文字は読み上げの名前にする (SHALL)
- 未指定と空文字は同じに扱い、表示も読み上げも変更前と同じにする (SHALL)。空白だけの文字は指定として扱う
- 2 項目は互いに独立で、片方だけを指定したときは、もう片方の操作は変更前と同じ文字になる (SHALL)
- 指定した文字は、アプリが渡したまま表示し、翻訳も加工もしない (SHALL)。言語を切り替えるのはアプリの責務で、アプリが新しい文字の `Theme` を適用する
- 文字は 1 行で表示する。幅が足りないときの配分は変更前の規則のまま (Android のシート型はタイトルが先に縮む) で、取消と確定が 1 行に並ばない長さの文字の表示は保証しない (SHALL — 操作の文字には短い語を渡す前提で、公開の doc コメントで案内する)
- 確定の操作を持たない選択面 (単一選択の PickerCell) には、`pickerConfirmText` は何も足さない (SHALL)
- 2 項目は、操作の色・動作 (閉じる・確定する)・「今日」の文字・月と曜日と午前午後の言語・`EntryCell` のキーボードの完了を変えない (SHALL)
- 2 項目は `Theme` の段だけに置き、Cell 固有値と `CellStyle` の段を持たない (SHALL NOT)
- Theme を変えたあとに開いた選択面は、新しい文字で表示する (SHALL)。表示中の選択面が Theme の変更をどう扱うかは変更前と同じで、この変更では変えない (SHALL — Android の選択面と、iOS の PickerCell・カレンダー型は開いた時点の文字のまま。iOS のホイール型は、表示中の行の再構成でツールバーを組み直すが、開いているホイールに新しい文字がその場で見えるかは保証しない)
- 2 項目のどちらかだけが違う 2 つの Theme は等しくない (SHALL — 同値判定で変更が捨てられないため)
- Store と宣言 DSL のどちらから渡した Theme でも同じに効く (SHALL)

**Side Effects**: なし

#### Scenario: 指定した文字が 4 種の選択面に出る
- **GIVEN** `pickerCancelText` に「やめる」、`pickerConfirmText` に「決める」を指定した Theme の中の、複数選択の PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell (両 OS のすべての選択面の形式。操作を文字で描く OS)
- **WHEN** 各 Cell の選択面を開く
- **THEN** 取消は「やめる」、確定は「決める」と表示される

#### Scenario: 指定しないと変更前と同じ文字になる
- **GIVEN** 2 項目を指定しない Theme の中の、4 種の Cell
- **WHEN** 各 Cell の選択面を開く
- **THEN** 取消と確定の文字と読み上げの名前は、変更前と同じである

#### Scenario: 空文字は指定しないときと同じになる
- **GIVEN** 2 項目に空文字を指定した Theme の中の、4 種の Cell
- **WHEN** 各 Cell の選択面を開く
- **THEN** 取消と確定の文字と読み上げの名前は、2 項目を指定しないときと同じである

#### Scenario: 片方だけ指定すると、もう片方は変わらない
- **GIVEN** `pickerCancelText` だけを指定した Theme
- **WHEN** 確定を持つ選択面を開く
- **THEN** 取消は指定した文字、確定は変更前と同じ文字になる

#### Scenario: 指定した文字の操作も同じ動作をする
- **GIVEN** 2 項目を指定した Theme の中の、値の確定を受け取る Cell
- **WHEN** 選択面を開いて、取消を操作する。もう一度開いて、確定を操作する
- **THEN** 取消では値の通知も閉じ切りの通知も届かずに閉じ、確定ではその Cell が持つ通知 (値の通知・閉じ切りの通知) が、変更前と同じ回数と順序で届く

#### Scenario: Theme を変えたあとに開いた選択面は新しい文字になる
- **GIVEN** 2 項目に日本語の文字を指定して表示している設定の画面
- **WHEN** 2 項目を英語の文字にした Theme を、Store か宣言 DSL の再評価で適用してから、選択面を開く
- **THEN** 取消と確定は英語の文字で表示される

#### Scenario: 2 項目だけが違う Theme は等しくない
- **GIVEN** ほかの項目がすべて同じで、2 項目のどちらか 1 つだけが違う 2 つの Theme
- **WHEN** 2 つの Theme を比べる
- **THEN** 等しくないと判定される
