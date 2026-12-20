# Delta: settings-view-ios-ui (picker-sheet-text-color)

## ADDED Requirements

### Requirement: iOS の PickerCell の選択面のボタンの色

iOS の PickerCell の選択面 (ナビゲーションバーを持つ候補の一覧) は、ナビゲーションバーのボタンを次の解決順で描く (SHALL)。アクセントの色の 3 段解決は `PickerCell.accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor` である。iOS 26 以降の完了は OS が塗り丸 + ✓ で描き、iOS 25 以前の完了は字だけで描く (Simulator での実測 — `ui/brief.md`「iOS の描画の実測」)。

| ボタン | 解決順 |
|---|---|
| 取消 | `Theme.pickerAccentTextColor` → アクセントの色の 3 段解決 |
| 完了 (複数選択)。iOS 26 以降 | 塗り: `Theme.pickerConfirmButtonColor` → アクセントの色の 3 段解決 |
| 完了 (複数選択)。iOS 25 以前 | `Theme.pickerAccentTextColor` → アクセントの色の 3 段解決 |

選択の印は 3 項目の指定に関わらずアクセントの色の 3 段解決で描く (SHALL)。iOS 26 以降の塗りの完了の上の ✓ の色は OS が決め、ライブラリは変えない (SHALL — 指定する公開 API が無い)。単一選択は完了を持たないので、確定の項目は効かない。

**Side Effects**: なし

#### Scenario: 3 項目を指定しない PickerCell は変更前と同じ色になる
- **GIVEN** 3 項目をどれも指定しない Theme の中の、単一選択と複数選択の PickerCell
- **WHEN** 選択面を開く
- **THEN** 取消と完了 (iOS 26 以降は塗り、iOS 25 以前は字) はアクセントの色の 3 段解決の色で描かれる

#### Scenario: iOS 26 以降で完了の塗りと取消が別の色になる
- **GIVEN** iOS 26 以降で、`pickerAccentTextColor` に色 B、`pickerConfirmButtonColor` に色 D を指定した Theme の中の複数選択の PickerCell
- **WHEN** 選択面を開く
- **THEN** 取消 (✕) は色 B、完了の塗りは色 D で描かれ、選択の印はアクセントの色のまま描かれる

#### Scenario: iOS 25 以前で字だけの完了に字の色が効く
- **GIVEN** iOS 25 以前で、`pickerAccentTextColor` に色 B、`pickerConfirmButtonColor` に色 D を指定した Theme の中の複数選択の PickerCell
- **WHEN** 選択面を開く
- **THEN** 取消と完了の字はどちらも色 B で描かれる

### Requirement: iOS のホイール型のツールバーのボタンの色

NumberPickerCell・TimePickerCell と、`wheels` 形式の DatePickerCell のホイールの上のツールバーは、ボタンを次のとおり描く (SHALL)。Theme のアクセントの色と `CellStyle.accentColor` は今までどおり見ない (SHALL — 3 段解決への是正は `ios-picker-surface-contract-gaps` の範囲)。iOS 26 以降の完了は OS が塗り丸 + ✓ で描き、iOS 25 以前の完了は字だけで描く (Simulator での実測)。

- 3 項目を指定しない部位は、変更前と同じ指定のしかた — Cell の `accentColor` をツールバー全体の tint として指定し、`nil` なら tint を指定しない — のまま描く (SHALL)。帰結として、iOS 26 以降ではツールバー全体の tint が完了の塗りにだけ効き、取消と今日は OS の既定の字の色で描かれる。iOS 25 以前ではツールバー全体の tint がすべてのボタンの字に効く (実測。変更前と同じ見た目)
- `Theme.pickerAccentTextColor` を指定したときは、取消と今日 (と iOS 25 以前の完了) にその色をボタンごとに指定して描く (SHALL — iOS 26 以降はツールバー全体の tint が取消と今日に効かないため)
- `Theme.pickerConfirmButtonColor` を指定したときは、iOS 26 以降の完了の塗りをその色で描く (SHALL)。iOS 25 以前は効かない
- ✓ の色は OS が決め、ライブラリは変えない (SHALL)
- ホイールの picker 本体の `tintColor` は Cell の `accentColor` のまま変えない (SHALL)
- ホイールを開いている間に Theme を適用したときの扱い (表示中の行の再構成でツールバーと picker の状態を組み直す) は変更前と同じで、この変更では変えない (SHALL)。Theme を変えたあとに開いたホイールは、新しい値で描く (SHALL)

**Side Effects**: なし

#### Scenario: 3 項目を指定しないホイール型は変更前と同じ指定のしかたで描かれる
- **GIVEN** 3 項目をどれも指定しない Theme の中の、`accentColor` を指定した Cell と指定しない Cell (NumberPickerCell・TimePickerCell・`todayText` を指定した `wheels` 形式の DatePickerCell)
- **WHEN** 各 Cell のホイールを開く
- **THEN** ツールバーには変更前と同じく、`accentColor` を指定した Cell ではその色がツールバー全体の tint として指定され、指定しない Cell では tint が指定されず、ボタンごとの色は指定されない

#### Scenario: iOS 26 以降で取消と今日に字の色が効く
- **GIVEN** iOS 26 以降で、`pickerAccentTextColor` に色 B を指定した Theme の中の、`accentColor` を指定しない `wheels` 形式の DatePickerCell (`todayText` を指定)
- **WHEN** ホイールを開く
- **THEN** ツールバーの取消 (✕) と今日は色 B で描かれる

#### Scenario: iOS 26 以降の完了の塗りに確定の色が効く
- **GIVEN** iOS 26 以降で、`pickerAccentTextColor` に色 B、`pickerConfirmButtonColor` に色 D を指定した Theme の中の NumberPickerCell
- **WHEN** ホイールを開く
- **THEN** 完了の塗りは色 D、取消は色 B で描かれる

#### Scenario: Theme を変えたあとに開いたホイールは新しい値で描かれる
- **GIVEN** `pickerAccentTextColor` に色 B を指定した Theme の中の、閉じている NumberPickerCell
- **WHEN** `pickerAccentTextColor` を色 F にした Theme を適用してから、ホイールを開く
- **THEN** ツールバーの取消は色 F で描かれる

#### Scenario: iOS 25 以前の完了は字の色で描かれる
- **GIVEN** iOS 25 以前で、`pickerAccentTextColor` に色 B、`pickerConfirmButtonColor` に色 D を指定した Theme の中の NumberPickerCell
- **WHEN** ホイールを開く
- **THEN** 取消と完了の字はどちらも色 B で描かれる

### Requirement: iOS のカレンダー型のボタンの色

`calendar` 形式の DatePickerCell のカレンダーのシートは、取消・今日・完了のボタンの字を次の順で描く (SHALL): 取消と完了は `Theme.pickerAccentTextColor` → Cell の `accentColor` → OS 既定の tint、今日は `Theme.pickerAccentTextColor` → OS 既定の tint (今日は変更前と同じく Cell の `accentColor` を見ない)。カレンダー本体 (`UIDatePicker`) の `tintColor` は Cell の `accentColor` のまま変えない (SHALL)。この形式は塗りの完了を持たないので、`pickerConfirmButtonColor` は効かない。

**Side Effects**: なし

#### Scenario: 3 項目を指定しないカレンダー型は変更前と同じ色になる
- **GIVEN** 3 項目をどれも指定しない Theme の中の、`accentColor` と `todayText` を指定した `calendar` 形式の DatePickerCell
- **WHEN** カレンダーのシートを開く
- **THEN** 取消と完了は `accentColor` の色、今日は OS 既定の tint で描かれる

#### Scenario: カレンダー型の 3 つのボタンに字の色が効く
- **GIVEN** `pickerAccentTextColor` に色 B を指定した Theme の中の、`accentColor` に色 C と `todayText` を指定した `calendar` 形式の DatePickerCell
- **WHEN** カレンダーのシートを開く
- **THEN** 取消・今日・完了は色 B で描かれ、カレンダーの選択日は色 C で描かれる

### Requirement: iOS の Theme の 2 項目の同値判定と Bridge の輸送

iOS の `Theme` は `pickerAccentTextColor` と `pickerConfirmButtonColor` を `UIColor?` で持ち、既定は `nil` とする (SHALL)。`Theme` の `==` はこの 2 項目を含める (SHALL。`Theme` は `Equatable` だけで、`Hashable` に適合させない — 変更前と同じ)。iOS の `Theme` と iOS の `KsBridgeTheme` は `pickerConfirmButtonTextColor` を持たない (SHALL NOT — iOS 26 以降の ✓ の色を指定する公開 API が無く、iOS 25 以前は塗りの確定が無いため。Android だけの項目)。iOS の `KsBridgeTheme` は 2 項目を ARGB の `NSNumber?` で運び、既存の色の変換規則で native の `Theme` へ写す (SHALL)。`nil` は未指定として写す (SHALL)。

**Side Effects**: なし

#### Scenario: Bridge の Theme の値が native の Theme へ写る
- **GIVEN** 2 項目に ARGB の値を設定した `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** native の `Theme` の同名の項目に同じ色が写る

#### Scenario: nil は未指定として写る
- **GIVEN** 2 項目を `nil` にした `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** native の `Theme` の同名の項目は `nil` である
