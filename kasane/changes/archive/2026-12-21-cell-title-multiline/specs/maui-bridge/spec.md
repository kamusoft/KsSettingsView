# Delta: maui-bridge (cell-title-multiline)

## ADDED Requirements

### Requirement: title の折り返しの指定の輸送

Theme の輸送 (`KsThemeSnapshot` と両 OS の `KsBridgeTheme`) は、`SettingsView.CellTitleWrapRatio` の値を nullable の数値で運び、両 OS の Gateway が値を変えずに native の `Theme` の `cellTitleWrapRatio` へ写す (SHALL)。`null` は native の未指定として写す (SHALL)。範囲の外の値と非有限値の扱いは native の契約に任せ、facade と Gateway では丸めない (SHALL — 規則を 1 か所に置くため)。CellStyle の輸送と Cell の輸送には項目を足さない (SHALL NOT)。

**Side Effects**:
- facade が控える Theme の snapshot: 更新
- native の Theme (Bridge 経由): 更新

#### Scenario: snapshot の値が native の Theme へ写る
- **GIVEN** `CellTitleWrapRatio` に 0.7 を指定した `SettingsView`
- **WHEN** Theme を両 OS の native へ配信する
- **THEN** native の `Theme` の `cellTitleWrapRatio` は 0.7 である

#### Scenario: null は未指定として写る
- **GIVEN** `CellTitleWrapRatio` を指定しない `SettingsView`
- **WHEN** Theme を両 OS の native へ配信する
- **THEN** native の `Theme` の `cellTitleWrapRatio` は未指定である
