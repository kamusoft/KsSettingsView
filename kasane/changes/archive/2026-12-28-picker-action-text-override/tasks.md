# Tasks: picker-action-text-override

## 1. Android core と Bridge

- [x] 1.1 `Theme` の末尾に `pickerCancelText` / `pickerConfirmText` (`String?`、既定 `null`) を足し、KDoc を書く。解決済みの Theme の処理で値が残ることを確かめる (→ Requirement: 選択面の取消と確定の文字の Theme 項目 / Android の選択面の取消と確定の文字)
- [x] 1.2 シート型の 4 種の共有ヘッダーと、カレンダー型の操作行 (行のタップと、画面の作り直しのあとの提示し直しの 2 か所) で、指定した文字 → OS の文字の順に決める。空文字は未指定とみなす。OS の文字だけを使うと書いている既存のコメントを直す (→ Requirement: Android の選択面の取消と確定の文字)
- [x] 1.3 `KsBridgeTheme` に 2 項目を足して native へ写す (→ Requirement: Android の Bridge の Theme の文字の輸送)
- [x] 1.4 テスト: 4 種のシート型・カレンダー型・提示し直し・未指定・空文字・片方だけ・操作の動作・Theme の同値判定・解決済みの Theme と factory・Store と宣言 DSL の再評価・Bridge (→ 1.1〜1.3 の各 Scenario)。既存の同じ対象のテストのファイルに足す

## 2. iOS core と Bridge

- [x] 2.1 `Theme` に `pickerCancelText` / `pickerConfirmText` (`String?`、既定 `nil`) を足し、init と `==` に含め、doc コメントを書く (→ Requirement: 選択面の取消と確定の文字の Theme 項目)
- [x] 2.2 一覧とツールバーで、記号で描くときは標準の項目に読み上げの名前を付け、文字で描くときは指定した文字の項目 (取消は `.plain`、完了は `.done`) にする。指定が無い操作は標準の項目のまま。判定は `Theme.drawsFilledConfirmButton` を使う。色の付け方は変えない (→ Requirement: iOS の選択面の取消と完了の文字)
- [x] 2.3 カレンダー型の取消と完了に指定した文字を出す (→ 同上)
- [x] 2.4 `KsBridgeTheme` に 2 項目を足して native へ写す (→ Requirement: iOS の Bridge の Theme の文字の輸送)
- [x] 2.5 テスト: 一覧・ツールバー (3 種の Cell)・カレンダー型を、文字で描く場合と記号で描く場合の両方で。未指定・空文字・片方だけ・色との両立・操作の動作・Theme の同値判定・Store と宣言 DSL の再評価・Bridge (→ 2.1〜2.4 の各 Scenario)。既存の同じ対象のテストのファイルに足す

## 3. MAUI

- [x] 3.1 `SettingsView` に `PickerCancelText` / `PickerConfirmText`、`KsThemeSnapshot` に 2 項目を足す (→ Requirement: SettingsView の選択面の取消と確定の文字 (Theme 段))
- [x] 3.2 iOS の Binding (`maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs`) に 2 項目を足し、両 OS の `KsBridgeGateway` で写す (→ Requirement: 選択面の取消と確定の文字の輸送)
- [x] 3.3 テスト: 写し・未指定・空文字・1 つだけの変更・`null` へ戻す・既定が `null`・Cell の側に項目が無いこと (→ 3.1・3.2 の各 Scenario)。既存の `ThemeAndCellStyleTests`・`CellShapeTests` に足す

## 4. 画面での確認

- [x] 4.1 Native の画面で、指定なしと指定ありを見比べ、変わるのが文字の中身だけであることを確かめる。Android はシート型とカレンダー型、iOS は文字で描く OS と記号で描く OS で一覧・ホイール・カレンダー型。読み上げの名前は要素の一覧で確かめる。Sample への変更は撮影のあいだだけで、撮影後に戻す。結果を `ui/brief.md` に書く (→ Requirement: Android の選択面の取消と確定の文字 / iOS の選択面の取消と完了の文字)
- [x] 4.2 MAUI の検証ホストで、両 OS の選択面に届くこと、表示中の変更が次に開いた選択面に効くこと、`null` で戻ることを確かめる。native の成果物が新しいソースから作り直されていることも確かめる。一時的な変更は残さない (→ Requirement: 選択面の取消と確定の文字の輸送 / SettingsView の選択面の取消と確定の文字 (Theme 段))
- [x] 4.3 `ios/Sources/` の Swift 6 言語モードの一時ビルド (error 0 件) と、Android の `./gradlew lint` を通す
