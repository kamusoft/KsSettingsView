# Delta: maui-core (cell-title-multiline)

## ADDED Requirements

### Requirement: SettingsView の title の折り返しの指定 (Theme 段)

MAUI の `SettingsView` は、native の `Theme.cellTitleWrapRatio` に対応する Theme 段のプロパティ `CellTitleWrapRatio` (BindableProperty、`double?`、既定 `null`) を持つ (SHALL)。`null` は未指定を表し、title と `ValueText` は 1 行で描かれる。

プロパティの変更は、facade が控える Theme の snapshot を更新し、native に接続済みならその場で、未接続なら接続したときに届ける (SHALL — 既存の Theme のプロパティと同じ経路)。表示中の行は、届いた値で描き直される (SHALL)。各 Cell のプロパティには足さない (SHALL NOT)。

**Side Effects**:
- facade が控える Theme の snapshot: 更新
- native の Theme (Bridge 経由。接続済みのときはその場で、未接続なら接続時): 更新

#### Scenario: 指定すると長い title が折り返す
- **GIVEN** 両 OS のそれぞれで、可変高さで `CellTitleWrapRatio` を指定した `SettingsView` の中の、折り返した高さが最低の高さを超える長さの `Title` の `SwitchCell` と、`Title` と値が 1 行に並ばない `PickerCell`
- **WHEN** 画面を表示する
- **THEN** `Title` と値は省略されずに折り返し、行の高さは末尾の文字まで見えるように伸びる

#### Scenario: 指定しない SettingsView は変更前と同じに描かれる
- **GIVEN** `CellTitleWrapRatio` を指定しない `SettingsView`
- **WHEN** 画面を表示する
- **THEN** 長い `Title` は変更前と同じく 1 行で末尾が省略される

#### Scenario: 表示中の変更がその場で届く
- **GIVEN** native に接続済みの `SettingsView`
- **WHEN** `CellTitleWrapRatio` を `null` から 0.7 に変え、その後 `null` に戻す
- **THEN** 変えた値を持つ snapshot がそのつど Gateway の Theme の適用に渡り、行は折り返した描画に変わってから元に戻る

#### Scenario: 接続前に指定した値は接続したときに届く
- **GIVEN** native に接続する前に `CellTitleWrapRatio` を指定した `SettingsView`
- **WHEN** native に接続する
- **THEN** 指定した値を持つ snapshot が Gateway の Theme の適用に渡る
