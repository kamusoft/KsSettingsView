# Delta: settings-view-android-ui (picker-sheet-text-color)

## ADDED Requirements

### Requirement: Android のシート型の選択面の字と確定ボタンの色

Android のシート型の選択面 — PickerCell の候補の一覧 (単一選択・複数選択)、NumberPickerCell と TimePickerCell のホイール、DatePickerCell の `Spinner` 形式のホイール — は、次の解決順で描く (SHALL)。どの部位も、最初に指定された値を使う。

| 部位 | 解決順 |
|---|---|
| ヘッダーの取消の字 | (`Spinner` 形式だけ) `DatePickerCell.androidButtonColor` → `Theme.pickerAccentTextColor` → アクセントの色の 3 段解決 |
| 確定の塗り | (`Spinner` 形式だけ) `DatePickerCell.androidButtonColor` → `Theme.pickerConfirmButtonColor` → アクセントの色の 3 段解決 |
| 確定の上の字 | `Theme.pickerConfirmButtonTextColor` → `Theme.backgroundColor` の解決値 |
| 「今日」の字 (`Spinner` 形式で `todayText` を指定したとき) | `Theme.pickerAccentTextColor` → アクセントの色の 3 段解決 |
| ホイールで選択中の行の字 | `Theme.pickerAccentTextColor` → アクセントの色の 3 段解決 |

アクセントの色の 3 段解決は、各 Cell の `accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor` である。候補の一覧の選択の印、ホイールの選択中の帯、「今日」の枠は、3 項目の指定に関わらずアクセントの色の 3 段解決で描く (SHALL)。単一選択の PickerCell は確定の操作を持たないので、確定の 2 項目は効かない。`androidButtonColor` は「今日」の字とホイールの字には効かない (SHALL — 変更前と同じ)。

**Side Effects**: なし

#### Scenario: 3 項目を指定しないシート型は変更前と同じ色になる
- **GIVEN** 3 項目をどれも指定しない Theme の中の、単一選択と複数選択の PickerCell、NumberPickerCell、TimePickerCell、`todayText` を指定した `Spinner` 形式の DatePickerCell
- **WHEN** 各 Cell の選択面を開く
- **THEN** 取消・「今日」・ホイールで選択中の行の字と確定の塗りはアクセントの色の 3 段解決の色で、確定の上の字は `Theme.backgroundColor` の解決値で描かれる

#### Scenario: 指定した 3 項目がシート型の各部位に効く
- **GIVEN** `pickerAccentTextColor` に色 B、`pickerConfirmButtonColor` に色 D、`pickerConfirmButtonTextColor` に色 E を指定した Theme の中の、複数選択の PickerCell と NumberPickerCell
- **WHEN** 各 Cell の選択面を開く
- **THEN** 取消の字とホイールで選択中の行の字は色 B、確定の塗りは色 D、確定の上の字は色 E で描かれ、選択の印とホイールの帯はアクセントの色のまま描かれる

#### Scenario: androidButtonColor は Spinner 形式のヘッダーで最優先する
- **GIVEN** `pickerAccentTextColor` と `pickerConfirmButtonColor` を指定した Theme の中の、`androidButtonColor` を指定し `todayText` を指定した `Spinner` 形式の DatePickerCell
- **WHEN** 選択面を開く
- **THEN** ヘッダーの取消の字と確定の塗りは `androidButtonColor` の色で描かれ、「今日」の字とホイールで選択中の行の字は `pickerAccentTextColor` の色で描かれ、確定の上の字は `pickerConfirmButtonTextColor` の指定があればその色で描かれる

#### Scenario: Spinner 形式の「今日」は字だけが変わる
- **GIVEN** `pickerAccentTextColor` を指定した Theme の中の、`todayText` を指定した `Spinner` 形式の DatePickerCell
- **WHEN** 選択面を開く
- **THEN** 「今日」の字は `pickerAccentTextColor` の色で描かれ、「今日」の枠はアクセントの色のまま描かれる

### Requirement: Android のカレンダー型の選択面の字の色

DatePickerCell の `Material` 形式 (カレンダーのダイアログ) は、操作行の取消・今日・確定の字と、年の選択の一覧の「今年」の字を、`Theme.pickerAccentTextColor` → アクセントの色の 3 段解決の順で描く (SHALL)。「今年」が選択中の年でもあるときは、選択中の年の字の色 (変更前と同じ) で描く (SHALL — 選択中の年の塗りはアクセントの色のまま残すため)。確定できない状態の確定の字は、この順で解決した色を変更前と同じ規則 (ダイアログの地に重ねて減光する) で減光した色で描く (SHALL)。選択日と選択中の年の塗り、無効な選択日と無効な選択中の年の塗り (変更前の減光したアクセントの色)、今日の日付の枠、日付の入力欄の枠とキャレットは、アクセントの色の 3 段解決のまま描く (SHALL — 確定できない確定の字の減光の色と、無効な塗りの減光の色は別の値になる)。この形式は塗りの確定を持たないので、`pickerConfirmButtonColor` と `pickerConfirmButtonTextColor` は効かない。`androidButtonColor` も変更前と同じく効かない (SHALL)。

**Side Effects**: なし

#### Scenario: 3 項目を指定しないカレンダー型は変更前と同じ色になる
- **GIVEN** 3 項目をどれも指定しない Theme の中の、`todayText` を指定した `Material` 形式の DatePickerCell
- **WHEN** 選択面を開く
- **THEN** 操作行の取消・今日・確定の字、確定できない状態の確定の字、「今年」の字は、変更前と同じ色で描かれる

#### Scenario: カレンダー型で字の色の項目が字だけに効く
- **GIVEN** `cellAccentColor` に色 A、`pickerAccentTextColor` に色 B を指定した Theme の中の、`todayText` を指定した `Material` 形式の DatePickerCell
- **WHEN** 選択面を開き、年の選択の一覧も表示する
- **THEN** 操作行の取消・今日・確定の字と「今年」の字は色 B で描かれ、選択日・選択中の年の塗りと今日の日付の枠は色 A で描かれる

#### Scenario: 確定できない状態の確定の字は指定した字の色を減光する
- **GIVEN** `pickerAccentTextColor` に色 B を指定した Theme の中の `Material` 形式の DatePickerCell
- **WHEN** 選択日が定まらない状態 (テキスト入力の途中など) の確定の字の色を解決する
- **THEN** 確定の字は色 B を、変更前にアクセントの色へ掛けていたのと同じ減光の規則で減光した色になり、無効な選択日と無効な選択中の年の塗りは、変更前と同じくアクセントの色を減光した色のまま描かれる

#### Scenario: 今年が選択中の年でもあるときは選択中の年の字で描かれる
- **GIVEN** `pickerAccentTextColor` を指定した Theme の中の、今年の日付を選んでいる `Material` 形式の DatePickerCell
- **WHEN** 年の選択の一覧を表示する
- **THEN** 今年の年は、選択中の年の塗り (アクセントの色) と字 (変更前と同じ色) で描かれる

#### Scenario: 再生成のあとに提示し直したカレンダー型はその時点の Theme で描かれる
- **GIVEN** `Material` 形式の DatePickerCell のカレンダーを開いている状態で、`pickerAccentTextColor` を別の色にした Theme を適用した設定の画面
- **WHEN** Activity の再生成のあとに、カレンダーが提示し直される
- **THEN** 提示し直したカレンダーの操作行の字は、新しい Theme の色で描かれる

### Requirement: Android の Theme の 3 項目の未指定と同値判定

Android の `Theme` の 3 項目 (`pickerAccentTextColor` / `pickerConfirmButtonColor` / `pickerConfirmButtonTextColor`) は既定が `Color.Unspecified` である (SHALL)。外観に合わせて未指定の色を埋めた解決済みの Theme (`KsSettingsView` が受け取った Theme から作るもの) でも、3 項目は `Color.Unspecified` のまま残す (SHALL — 未指定はアクセントの色などの既存の解決へ倒す意思を表し、外観の既定色を持たないため)。`KsSettingsViewDefaults` の factory が返す Theme も 3 項目を未指定にする (SHALL)。Compose の入口と View の入口のどちらから渡した Theme でも同じに効く (SHALL)。

**Side Effects**: なし

#### Scenario: 解決済みの Theme で 3 項目が未指定のまま残る
- **GIVEN** 3 項目を指定しない Theme
- **WHEN** ライトとダークのそれぞれの外観で解決済みの Theme を作る
- **THEN** 3 項目はどちらの外観でも `Color.Unspecified` のままである

#### Scenario: 既定の Theme の factory は 3 項目を未指定にする
- **GIVEN** `KsSettingsViewDefaults` のライトとダークの Theme の factory
- **WHEN** Theme を作る
- **THEN** 3 項目は `Color.Unspecified` である

### Requirement: Android の Bridge の Theme の 3 項目の輸送

Android の `KsBridgeTheme` は 3 項目を ARGB の `Int?` で運び、既存の色の変換規則で native の `Theme` の同名の項目へ写す (SHALL)。`null` は `Color.Unspecified` に写す (SHALL)。

**Side Effects**: なし

#### Scenario: Bridge の Theme の値が native の Theme へ写る
- **GIVEN** 3 項目に ARGB の値を設定した `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** native の `Theme` の 3 項目に同じ色が写る

#### Scenario: null は未指定として写る
- **GIVEN** 3 項目を `null` にした `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** native の `Theme` の 3 項目は `Color.Unspecified` である
