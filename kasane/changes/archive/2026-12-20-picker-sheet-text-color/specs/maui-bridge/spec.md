# Delta: maui-bridge (picker-sheet-text-color)

## ADDED Requirements

### Requirement: 選択面の字と確定ボタンの色の輸送

Theme の輸送 (`KsThemeSnapshot` と両 OS の `KsBridgeTheme`) は、`SettingsView` の 3 つのプロパティの値を ARGB の nullable の整数で運び、両 OS の Gateway が既存の色の変換規則で native の `Theme` の対応する項目へ写す (SHALL)。`null` は native の未指定 (iOS は `nil`、Android は `Color.Unspecified`) として写す (SHALL)。`AndroidPickerConfirmButtonTextColor` は Android の Gateway だけが運び、iOS の Gateway と iOS の Binding (`ApiDefinition.cs`) は運ばない (SHALL NOT — iOS の native は項目を持たない)。CellStyle の輸送と Cell の輸送には項目を足さない (SHALL NOT — native が Theme の段だけに置くため)。

プロパティの変更は、facade の snapshot の変更として Gateway の Theme の適用へ毎回渡す (SHALL — 既存の Theme のプロパティと同じ。facade は snapshot の同値判定で配信を止めない)。同じ値の Theme の再適用を止めるのは native の Theme の同値判定で、iOS で `AndroidPickerConfirmButtonTextColor` だけを変えたときは、facade の snapshot は変わるが iOS の native の実効の Theme は変わらない。

**Side Effects**:
- facade が控える Theme の snapshot: 更新
- native の Theme (Bridge 経由): 更新

#### Scenario: snapshot の値が native の Theme へ写る
- **GIVEN** 3 つのプロパティに色を指定した `SettingsView`
- **WHEN** Theme を両 OS の native へ配信する
- **THEN** native の `Theme` の対応する項目に platform の色型で同じ色が写る (iOS には `AndroidPickerConfirmButtonTextColor` を写さない)

#### Scenario: null は未指定として写る
- **GIVEN** 3 つのプロパティを指定しない `SettingsView`
- **WHEN** Theme を両 OS の native へ配信する
- **THEN** native の `Theme` の対応する項目は未指定である

#### Scenario: 1 つのプロパティの変更が Gateway に渡る
- **GIVEN** native に接続済みの `SettingsView`
- **WHEN** 3 つのプロパティのうち 1 つだけを別の色に変える
- **THEN** 変えた値を持つ snapshot が Gateway の Theme の適用に渡る

#### Scenario: iOS で Android だけの項目を変えても native の実効の Theme は変わらない
- **GIVEN** iOS で native に接続済みの `SettingsView`
- **WHEN** `AndroidPickerConfirmButtonTextColor` だけを別の色に変える
- **THEN** facade の snapshot は変わるが、iOS の Gateway が作る `KsBridgeTheme` と native の `Theme` は変更前と等しい
