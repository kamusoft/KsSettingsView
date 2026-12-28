# Delta: settings-view-android-ui (picker-action-text-override)

## ADDED Requirements

### Requirement: Android の選択面の取消と確定の文字

Android の選択面 — シート型 (PickerCell の候補の一覧、NumberPickerCell と TimePickerCell のホイール、DatePickerCell の `Spinner` 形式) と、カレンダー型 (DatePickerCell の `Material` 形式) — は、操作の文字を次の順で決める (SHALL)。読み上げの名前も表示した文字と同じになる (SHALL)。

| 操作 | 決め方 |
|---|---|
| 取消 | `Theme.pickerCancelText` (空文字でないとき) → OS の取消の文字 |
| 確定 | `Theme.pickerConfirmText` (空文字でないとき) → OS の OK の文字 |

画面の作り直し (回転など) のあとに提示し直したカレンダー型は、提示し直した時点の Theme の文字で表示する (SHALL)。外観に合わせて未指定の色を埋めた解決済みの Theme でも、2 項目は指定された値のまま残る (SHALL)。`KsSettingsViewDefaults` の factory が返す Theme は、2 項目を未指定にする (SHALL)。

**Side Effects**: なし

#### Scenario: シート型の 4 種に指定した文字が出る
- **GIVEN** 2 項目を指定した Theme の中の、複数選択の PickerCell・NumberPickerCell・TimePickerCell・`Spinner` 形式の DatePickerCell
- **WHEN** 行をタップして選択面を開く
- **THEN** ヘッダーの取消と確定は指定した文字で表示される

#### Scenario: 単一選択の PickerCell は取消だけに効く
- **GIVEN** 2 項目を指定した Theme の中の、単一選択の PickerCell
- **WHEN** 選択面を開く
- **THEN** 取消は指定した文字で表示され、確定の操作は現れない

#### Scenario: カレンダー型に指定した文字が出る
- **GIVEN** 2 項目を指定した Theme の中の、`Material` 形式の DatePickerCell
- **WHEN** 行をタップして選択面を開く
- **THEN** 操作行の取消と確定は指定した文字で表示される

#### Scenario: 画面の作り直しのあとも指定した文字が出る
- **GIVEN** 2 項目を指定した Theme で、`Material` 形式の DatePickerCell の選択面を開いている画面
- **WHEN** 画面が作り直され、別の文字を指定した Theme で選択面が提示し直される
- **THEN** 提示し直した選択面の取消と確定は、作り直したあとの Theme の文字で表示される

#### Scenario: 指定しない・空文字なら OS の文字になる
- **GIVEN** 2 項目を指定しない Theme と、2 項目に空文字を指定した Theme
- **WHEN** シート型とカレンダー型の選択面を開く
- **THEN** 取消と確定は、OS の取消と OK の文字で表示される

#### Scenario: 解決済みの Theme と既定の factory
- **GIVEN** 2 項目を指定した Theme と、`KsSettingsViewDefaults` のライトとダークの Theme の factory
- **WHEN** 前者からライトとダークの解決済みの Theme を作り、後者で Theme を作る
- **THEN** 前者は指定した文字がどちらの外観でも残り、後者は 2 項目が未指定である

### Requirement: Android の Bridge の Theme の文字の輸送

Android の `KsBridgeTheme` は 2 項目を `String?` で運び、native の `Theme` の同名の項目へ、空文字も含めてそのまま写す (SHALL)。`null` は未指定として写す (SHALL)。

**Side Effects**: なし

#### Scenario: Bridge の文字が native の Theme へ写る
- **GIVEN** 2 項目に文字を設定した `KsBridgeTheme` と、2 項目が `null` の `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** 前者は同じ文字、後者は未指定になる
