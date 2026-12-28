# Delta: maui-bridge (picker-action-text-override)

## ADDED Requirements

### Requirement: 選択面の取消と確定の文字の輸送

Theme の輸送 (`KsThemeSnapshot` と両 OS の `KsBridgeTheme`) は、`SettingsView` の 2 つのプロパティの値を文字列のまま運び、両 OS の Gateway が native の `Theme` の `pickerCancelText` / `pickerConfirmText` へ写す (SHALL)。`null` は native の未指定になる (SHALL)。空文字は空文字のまま運び、未指定とみなすのは native が決める (SHALL)。CellStyle と Cell の輸送には項目を足さない (SHALL NOT)。

**Side Effects**:
- facade が控える Theme の snapshot: 更新
- native の Theme (Bridge 経由): 更新

#### Scenario: 文字が native の選択面まで届く
- **GIVEN** 2 つのプロパティに文字を指定した `SettingsView`
- **WHEN** 両 OS で native に接続し、選択面を開く
- **THEN** 取消と確定に、指定した文字が native の契約のとおり現れる (iOS の記号の操作では読み上げの名前)

#### Scenario: 1 つのプロパティの変更が Gateway に渡る
- **GIVEN** native に接続済みの `SettingsView`
- **WHEN** 2 つのプロパティのうち 1 つだけを変える
- **THEN** 変えた値だけが違う snapshot が、Gateway の Theme の適用に渡る
