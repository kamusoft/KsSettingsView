# Delta: settings-view-ios-ui (picker-action-text-override)

## ADDED Requirements

### Requirement: iOS の選択面の取消と完了の文字

iOS の選択面は、取消と完了を次のとおり表示する (SHALL)。「指定」は `Theme` の `pickerCancelText` (取消) と `pickerConfirmText` (完了) が空文字でない値を持つことを指す。

| 選択面 | 指定しないとき | 指定したとき |
|---|---|---|
| PickerCell の一覧のナビゲーションバーと、ホイール型 (NumberPickerCell・TimePickerCell・`wheels` 形式の DatePickerCell) のツールバー。OS が操作を文字で描くとき | OS の標準の取消と完了 (変更前と同じ) | 指定した文字。書体の太さと色は、変更前の取消・完了と同じ |
| 同じ 2 つの選択面で、OS が操作を記号で描くとき | OS の標準の取消と完了の記号 (変更前と同じ) | 記号のまま。読み上げの名前が指定した文字になる |
| カレンダー型 (`calendar` 形式の DatePickerCell) のボタン | 変更前と同じ (アプリの翻訳の `Cancel` / `Done`。無ければ英語) | 指定した文字 (どの OS でも文字で描く) |

OS が記号で描くのは iOS 26 以降で、iOS 26 で Info.plist の `UIDesignRequiresCompatibility` を true にしたアプリは文字で描く (Simulator での実測。選択面の完了の色の描き分けと同じ判定を使う — SHALL)。単一選択の PickerCell は完了を持たないので、`pickerConfirmText` は効かない。

**Side Effects**: なし

#### Scenario: 文字で描く OS で、一覧とツールバーに指定した文字が出る
- **GIVEN** 操作を文字で描く OS で、2 項目を指定した Theme の中の、複数選択の PickerCell・NumberPickerCell・TimePickerCell・`wheels` 形式の DatePickerCell
- **WHEN** 選択面を開く
- **THEN** 取消と完了は指定した文字で表示され、読み上げの名前も同じ文字になる

#### Scenario: 記号で描く OS では、記号のまま読み上げだけが変わる
- **GIVEN** 操作を記号で描く OS で、2 項目を指定した Theme の中の、複数選択の PickerCell と NumberPickerCell
- **WHEN** 選択面を開く
- **THEN** 取消と完了は変更前と同じ記号で表示され、読み上げの名前は指定した文字になる

#### Scenario: カレンダー型はどの OS でも指定した文字が出る
- **GIVEN** 2 項目を指定した Theme の中の、`calendar` 形式の DatePickerCell
- **WHEN** 選択面を開く
- **THEN** 取消と完了は指定した文字で表示される

#### Scenario: 指定しない・空文字なら標準の項目のまま
- **GIVEN** 2 項目を指定しない Theme と、2 項目に空文字を指定した Theme
- **WHEN** 一覧・ツールバー・カレンダー型の選択面を開く
- **THEN** 一覧とツールバーは OS の標準の取消と完了のままで、カレンダー型は変更前と同じ文字になる

#### Scenario: 色の指定と文字の指定は両方効く
- **GIVEN** 選択面の色の項目 (`pickerAccentTextColor`・`pickerConfirmButtonColor`) と、文字の 2 項目を指定した Theme
- **WHEN** 一覧とツールバーとカレンダー型の選択面を開く
- **THEN** 取消と完了の色は、文字の 2 項目を指定しないときと同じ色になる

### Requirement: iOS の Bridge の Theme の文字の輸送

iOS の `KsBridgeTheme` は 2 項目を `String?` で運び、native の `Theme` の同名の項目へ、空文字も含めてそのまま写す (SHALL)。`nil` は未指定として写す (SHALL)。

**Side Effects**: なし

#### Scenario: Bridge の文字が native の Theme へ写る
- **GIVEN** 2 項目に文字を設定した `KsBridgeTheme` と、2 項目が `nil` の `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** 前者は同じ文字、後者は未指定になる
