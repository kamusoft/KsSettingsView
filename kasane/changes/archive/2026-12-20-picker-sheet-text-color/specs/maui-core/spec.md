# Delta: maui-core (picker-sheet-text-color)

## ADDED Requirements

### Requirement: SettingsView の選択面の字と確定ボタンの色 (Theme 段)

MAUI の `SettingsView` は、native の `Theme` の項目に対応する Theme 段のプロパティ (BindableProperty、`Color?`、既定 `null`) を持つ (SHALL — 既存の `CellAccentColor` / `CellPlaceholderColor` と同じ Theme のプロパティ群の一員)。

| プロパティ | 写す先 |
|---|---|
| `PickerAccentTextColor` | 両 OS の `Theme.pickerAccentTextColor` |
| `PickerConfirmButtonColor` | 両 OS の `Theme.pickerConfirmButtonColor` |
| `AndroidPickerConfirmButtonTextColor` | Android の `Theme.pickerConfirmButtonTextColor` (iOS は項目を持たない) |

`pickerConfirmButtonTextColor` は Android だけの項目なので、maui/ADR-0004 の規則で platform の接頭辞を付けた名前にする (SHALL)。iOS ではこのプロパティを native に届けない (SHALL)。

`null` は未指定を表し、native の未指定へ写す (SHALL)。プロパティの変更は、facade が控える Theme の snapshot を更新し、native に接続済みならその場で、未接続なら接続したときに Theme として届ける (SHALL — 既存の Theme のプロパティと同じ経路)。Theme を変えたあとに開いた選択面は新しい値で描かれ、表示中の選択面の扱いは native の契約 (cell-types-input) のとおり変更前と同じである (SHALL)。値は XAML の `AppThemeBinding` で外観ごとに書け、外観の変更で再評価された値も同じ経路で届く (SHALL — 既存の Theme のプロパティと同じ)。

**Side Effects**:
- facade が控える Theme の snapshot: 更新
- native の Theme (Bridge 経由。接続済みのときはその場で、未接続なら接続時): 更新

#### Scenario: Android で Theme 段の色が選択面に効く
- **GIVEN** Android で、`PickerAccentTextColor`・`PickerConfirmButtonColor`・`AndroidPickerConfirmButtonTextColor` を指定した `SettingsView` の中の、複数選択の PickerCell
- **WHEN** 選択面を開く
- **THEN** 取消の字は `PickerAccentTextColor`、確定の塗りは `PickerConfirmButtonColor`、確定の上の字は `AndroidPickerConfirmButtonTextColor` の色で描かれる

#### Scenario: iOS 26 以降で Theme 段の色が選択面に効く
- **GIVEN** iOS 26 以降で、`PickerAccentTextColor` と `PickerConfirmButtonColor` を指定した `SettingsView` の中の、複数選択の PickerCell
- **WHEN** 選択面を開く
- **THEN** 取消は `PickerAccentTextColor`、完了の塗りは `PickerConfirmButtonColor` の色で描かれる

#### Scenario: iOS 25 以前は完了に字の色が効く
- **GIVEN** iOS 25 以前で、`PickerAccentTextColor` と `PickerConfirmButtonColor` を指定した `SettingsView` の中の、複数選択の PickerCell
- **WHEN** 選択面を開く
- **THEN** 取消と完了の字はどちらも `PickerAccentTextColor` の色で描かれる

#### Scenario: 指定しない SettingsView は変更前と同じ色になる
- **GIVEN** 3 つのプロパティをどれも指定しない `SettingsView`
- **WHEN** 各 Picker 系の Cell の選択面を開く
- **THEN** 選択面の色は変更前と同じである

#### Scenario: 表示中の変更が次に開く選択面に効く
- **GIVEN** 表示中の `SettingsView`
- **WHEN** `PickerAccentTextColor` を別の色に変えてから選択面を開く
- **THEN** 選択面の字は新しい色で描かれる

#### Scenario: 指定した色を null に戻すと変更前の色に戻る
- **GIVEN** `PickerAccentTextColor` を指定して表示している `SettingsView`
- **WHEN** `PickerAccentTextColor` を `null` にしてから選択面を開く
- **THEN** 選択面の字は、プロパティを指定しないときと同じ色で描かれる

#### Scenario: 接続前に指定した色は接続したときに届く
- **GIVEN** native に接続する前に `PickerAccentTextColor` を指定した `SettingsView`
- **WHEN** native に接続してから選択面を開く
- **THEN** 選択面の字は指定した色で描かれる

#### Scenario: 外観の変更で AppThemeBinding の値が次に開く選択面に届く
- **GIVEN** `PickerAccentTextColor` を `AppThemeBinding` でライトとダークに別の色で書いた `SettingsView`
- **WHEN** アプリの外観をライトからダークに変えてから選択面を開く
- **THEN** 選択面の字はダークの値の色で描かれる

#### Scenario: Android だけの項目は iOS で無視される
- **GIVEN** `AndroidPickerConfirmButtonTextColor` を指定した `SettingsView`
- **WHEN** iOS で選択面を開く
- **THEN** 選択面の色は、このプロパティを指定しないときと同じである
