# 一致検証: picker-action-text-override (004 回目)

**日付**: 2026-12-28
**判定**: VALID

対象の範囲: `2519fef..HEAD` (HEAD は faf6618。修正の範囲は `5257405..HEAD`)

修正の範囲で変わったのは、Android のテスト 1 ファイル (`DateCalendarRecreationTest.kt`) と証跡の文書だけである。`git diff 5257405..HEAD` で、本体・Bridge・iOS・MAUI のソースとほかのテストに差分が無いことを確かめた。

足したテストが裏付けるのは、カレンダー型の「指定しないと変更前と同じ」「片方だけの指定」「OS の文字になる」の行で、テストを読み、本体を改変して落ちることも確かめた (review-004.md「実行した確認」)。残りの行は verify-003.md の対応を引き継いだ。`DateCalendarRecreationTest.kt` の既存の行番号 (`:329`・`:358`・`:380`・`:394`) は HEAD でも同じテストを指す。

## 対応表

パスの略記:

| 略記 | 実際のパス |
|---|---|
| A: | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/` |
| AT: | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/` |
| AC: | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/compose/` |
| I: | `ios/Sources/KsSettingsViewUI/` |
| IT: | `ios/Tests/KsSettingsViewUITests/` |

### cell-types-input — 選択面の取消と確定の文字の Theme 項目

| Requirement / Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 指定した文字が 4 種の選択面に出る | `A:SheetChrome.kt:208`・`:237`、`A:DateCalendarDialog.kt:210`・`:213`、`I:PickerActionBarButton.swift:46`、`I:DatePickerCalendarSheetController.swift:144` | `AT:PickerSelectionSheetTest.kt:141`・`AT:NumberSelectionSheetTest.kt:106`・`AT:TimeSelectionSheetTest.kt:169`・`AT:DateSelectionSheetTest.kt:181`・`AT:DateCalendarRecreationTest.kt:329`、`IT:PickerSelectionScreenTests.swift:548`・`:639`、`IT:InputCellsTests.swift:1870`・`:1886`・`:2100` | ✅ 一致 |
| 指定しないと変更前と同じ文字になる | 同上 (未指定の分岐)。カレンダー型は `A:DateCalendarDialog.kt:409` が未指定のとき `Text` の既定値を渡し、描き方も変更前と同じ | `AT:DateCalendarDialogTest.kt:196` (文字)、`AT:DateCalendarRecreationTest.kt:402` (取消が未指定のときの描き方。期待値: `softWrap` が真、`maxLines` が `Int.MAX_VALUE`)、シート型 4 種の既存のテスト (OS の文字の表明)、`IT:PickerSelectionScreenTests.swift:572`、`IT:InputCellsTests.swift:1870`・`:2100` | ✅ 一致 |
| 空文字は指定しないときと同じになる | `A:SheetChrome.kt` の `pickerActionText`、`I:PickerActionBarButton.swift`・`I:DatePickerCalendarSheetController.swift` の空文字の判定 | `AT:PickerSelectionSheetTest.kt:178` (空白だけの文字は指定として出ることも含む) と、ほかのシート型 3 種・カレンダー型の上記のテスト、カレンダー型の折り返しの決まりは `AT:DateCalendarRecreationTest.kt:394` (期待値: `softWrap` が真、`maxLines` が `Int.MAX_VALUE`)、`IT:PickerSelectionScreenTests.swift:572`、`IT:InputCellsTests.swift:1870`・`:2100` | ✅ 一致 |
| 片方だけ指定すると、もう片方は変わらない | 同上 | `AT:PickerSelectionSheetTest.kt:165`・`AT:DateCalendarDialogTest.kt:196`・`AT:DateCalendarRecreationTest.kt:394` (取消だけ)・`:402` (確定だけ)、`IT:PickerSelectionScreenTests.swift:586`、`IT:InputCellsTests.swift:2100` | ✅ 一致 |
| 指定した文字の操作も同じ動作をする | 操作の配線は文字の指定で分岐しない (`I:PickerActionBarButton.swift:46` の target / action、Android は click の処理を変えていない) | `AT:PickerSelectionSheetTest.kt:141`、`AT:DateCalendarRecreationTest.kt:329`・`:358`、`IT:PickerSelectionScreenTests.swift:621`、`IT:InputCellsTests.swift:1886`。閉じ切りの通知の回数と順序は、カレンダー型は前記の 2 件が指定した文字のタップから直接見ており、ほかは同じ操作を通る既存の `AT:PickerSelectionSheetTest.kt:369`・`:396`、`AT:DateCalendarDialogTest.kt:276`・`:292`、`IT:PickerSelectionScreenTests.swift:1003`・`:1065` | ✅ 一致 |
| Theme を変えたあとに開いた選択面は新しい文字になる | `A:PickerSelectionSheet.kt:180`、`I:PickerListViewController.swift:110` | Store: `AT:ThemeAppearanceResolutionTest.kt:710`、`IT:InputCellsTests.swift:2010`。宣言 DSL: `AC:DSLPickerSheetColorTest.kt:97`、`ios/Tests/KsSettingsViewSwiftUITests/DSLPickerSheetColorTests.swift:78` | ✅ 一致 |
| 2 項目だけが違う Theme は等しくない | `A:Theme.kt:176` (data class)、`I:Theme.swift:337` | `AT:ThemeTest.kt:117`、`IT:InputCellsTests.swift:1675` | ✅ 一致 |
| 文字は 1 行で表示する (Requirement の本文) | `A:SheetChrome.kt` の `isSingleLine`、`A:DateCalendarDialog.kt:409` (指定した文字だけに掛ける) | カレンダー型は `AT:DateCalendarRecreationTest.kt:380` (幅 320dp で収まらない文字。期待値: 1 行)。シート型と iOS は実装と画面の画像で確かめた | ✅ 一致 |
| 選択面の取消と確定の文字の Theme 項目 — Side Effects | なし | 文字の決定は値の読み取りだけで、残る状態を変えない | ✅ 一致 |

### settings-view-android-ui

| Requirement / Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| シート型の 4 種に指定した文字が出る | `A:PickerSelectionSheet.kt:180`、`A:SheetChrome.kt:208`・`:237` | `AT:PickerSelectionSheetTest.kt:141`・`AT:NumberSelectionSheetTest.kt:106`・`AT:TimeSelectionSheetTest.kt:169`・`AT:DateSelectionSheetTest.kt:181` | ✅ 一致 |
| 単一選択の PickerCell は取消だけに効く | `A:SheetChrome.kt` の確定の表示の切り替え (変更なし) | `AT:PickerSelectionSheetTest.kt:191` | ✅ 一致 |
| カレンダー型に指定した文字が出る | `A:DatePickerCellViewHolder.kt:109`、`A:DateCalendarDialog.kt:389`・`:397`・`:409` | `AT:DateCalendarRecreationTest.kt:329` (描かれた文字)、`AT:DateCalendarDialogTest.kt:196` | ✅ 一致 |
| 画面の作り直しのあとも指定した文字が出る | `A:KsSettingsView.kt:1455` | `AT:DateCalendarRecreationTest.kt:329` (作り直しの前後で違う文字) | ✅ 一致 |
| 指定しない・空文字なら OS の文字になる | `A:SheetChrome.kt` の `pickerActionText` | `AT:PickerSelectionSheetTest.kt:178`・`AT:DateCalendarDialogTest.kt:196`・`AT:DateCalendarRecreationTest.kt:394`・`:402` ほか。期待値: `android.R.string.cancel` / `android.R.string.ok` | ✅ 一致 |
| 解決済みの Theme と既定の factory | `A:KsSettingsViewDefaults.kt:101` (`copy` で 2 項目に触れない) | `AT:KsSettingsViewDefaultsTest.kt:191` | ✅ 一致 |
| Android の選択面の取消と確定の文字 — Side Effects | なし | 残る状態を変えない (作り直しで控える表示状態に文字は入らない) | ✅ 一致 |
| Bridge の文字が native の Theme へ写る (Android) | `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeTheme.kt:214` | `android/kssettingsview-bridge/src/test/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeThemeTest.kt:182` | ✅ 一致 |
| Android の Bridge の Theme の文字の輸送 — Side Effects | なし | 変換は新しい `Theme` を返すだけ | ✅ 一致 |

### settings-view-ios-ui

| Requirement / Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 文字で描く OS で、一覧とツールバーに指定した文字が出る | `I:PickerActionBarButton.swift:46`、`I:PickerListViewController.swift:143`・`:151`、`I:EmbeddedPickerToolbar.swift:80`、`I:NumberPickerCellView.swift:119`・`I:TimePickerCellView.swift:114`・`I:DatePickerCellView.swift:200` | `IT:PickerSelectionScreenTests.swift:548`、`IT:InputCellsTests.swift:1886`、3 種の Cell の配線は `:1870`。画面は `ui/verification/ios-18-off-on.png`、読み上げの名前は `ui/brief.md` の表 | ✅ 一致 |
| 記号で描く OS では、記号のまま読み上げだけが変わる | `I:PickerActionBarButton.swift:46` | `IT:PickerSelectionScreenTests.swift:560`、`IT:InputCellsTests.swift:1886`。画面は `ui/verification/ios-26-off-on.png`・`ui/verification/ios-27-on.png` | ✅ 一致 |
| カレンダー型はどの OS でも指定した文字が出る | `I:DatePickerCalendarSheetController.swift:144`、`I:DatePickerCellView.swift:172` | `IT:InputCellsTests.swift:2100`。画面は iOS 18.6 と 26.0 の画像 | ✅ 一致 |
| 指定しない・空文字なら標準の項目のまま | `I:PickerActionBarButton.swift:46`、`I:DatePickerCalendarSheetController.swift:144` | `IT:PickerSelectionScreenTests.swift:572`、`IT:InputCellsTests.swift:1870`・`:2100` | ✅ 一致 |
| 色の指定と文字の指定は両方効く | `I:PickerListViewController.swift` の `makeBarButtonItem`、`I:EmbeddedPickerToolbar.swift` の tint (変更なし) | `IT:PickerSelectionScreenTests.swift:596`、`IT:InputCellsTests.swift:1886`・`:2100` | ✅ 一致 |
| iOS の選択面の取消と完了の文字 — Side Effects | なし | 残る状態を変えない | ✅ 一致 |
| Bridge の文字が native の Theme へ写る (iOS) | `ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:173` | `ios/Tests/KsSettingsViewBridgeTests/KsBridgeThemeTests.swift:123` | ✅ 一致 |
| iOS の Bridge の Theme の文字の輸送 — Side Effects | なし | 変換は新しい `Theme` を返すだけ | ✅ 一致 |

### maui-bridge・maui-core

| Requirement / Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 文字が native の選択面まで届く | `maui/KsSettingsView.Maui/Platforms/Android/KsBridgeGateway.cs:538`、`maui/KsSettingsView.Maui/Platforms/iOS/KsBridgeGateway.cs:532`、`maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs:1078` | platform 向けのコードは単体テストが動かさない範囲なので、検証ホストの画面 (`ui/verification/maui-android-ja-en-null.png`・`ui/verification/maui-ios-18-ja-en.png`) と `ui/brief.md` の読み上げの表 | ✅ 一致 |
| 1 つのプロパティの変更が Gateway に渡る | `maui/KsSettingsView.Maui/SettingsView.cs:520`・`:1342` | `maui/KsSettingsView.Maui.Tests/ThemeAndCellStyleTests.cs:474` | ✅ 一致 |
| 選択面の取消と確定の文字の輸送 — Side Effects | `ApplyTheme()` の既存の経路 | 起きる変更は snapshot と native の Theme の更新だけで、列挙に収まる | ✅ 一致 |
| 接続前に指定した文字は接続したときに届く | `maui/KsSettingsView.Maui/SettingsView.cs:1342` | `maui/KsSettingsView.Maui.Tests/ThemeAndCellStyleTests.cs:459` | ✅ 一致 |
| 指定しないと未指定として届く | 同上 | `maui/KsSettingsView.Maui.Tests/ThemeAndCellStyleTests.cs:459` (両方 `null` の場合)、`maui/KsSettingsView.Maui.Tests/CellShapeTests.cs` の既定値の表明 | ✅ 一致 |
| 表示中の変更が次に開く選択面に効く | 同上 | `maui/KsSettingsView.Maui.Tests/ThemeAndCellStyleTests.cs:474`、検証ホストの画面 (日本語 → 英語) | ✅ 一致 |
| null に戻すと未指定に戻る | 同上 | `maui/KsSettingsView.Maui.Tests/ThemeAndCellStyleTests.cs:474`、検証ホストの画面 (Android は画像、iOS 26.0 は読み上げの名前) | ✅ 一致 |
| Cell と Cell 個別のスタイルに項目を置かない (SHALL NOT) | 項目なし | `maui/KsSettingsView.Maui.Tests/CellShapeTests.cs:444` | ✅ 一致 |
| SettingsView の選択面の取消と確定の文字 (Theme 段) — Side Effects | `ApplyTheme()` の既存の経路 | 列挙に収まる | ✅ 一致 |

❌ は 0 件。

## 追加検査

- tasks.md: 全 15 件が完了で、対応表・証跡と食い違う虚偽のチェックは無い。修正の範囲で変更は無い
- 逆流検査: `2519fef..HEAD` で proposal.md・exploration.md・specs/ の変更は無い
- 未記録の乖離: 無い。deviation.md の `[具体化]` の行は合意済みとして扱った
- 付随修正: `[付随修正]` の行は無い。Scenario に対応しない変更も diff に無い
- 旧い挙動の表明: 未指定のときに OS の文字を期待する既存のテストは、変更後の仕様でも正しい
- UI: モックを作らない判断とオーナーの承認が `ui/brief.md`「承認モック」にある。照合記録は自動照合で、オーナーは未確認と書かれている。撮影のあとの変更の記述は、今の実装と合っている
- `samples/`・`skills/`・README・長命層の変更は無い

カレンダー型の描き方 (折り返しと行数) のテストは、確定の空文字と取消の未指定を見る。取消の空文字と確定の未指定の描き方は、実装を読んで確かめた (両方の操作が同じ `isNullOrEmpty()` で判定する)。Scenario が求めるのは表示される文字で、そのテストは未指定と空文字の両方を、両方の操作で見ているので、欠落とはしない。

## テストの実行

| 対象 | 結果 |
|---|---|
| Android `./gradlew test --rerun-tasks` | Debug 1722 件・Release 1722 件成功、失敗 0・スキップ 0 |

iOS と MAUI のテストは今回は流していない。`ios/` と `maui/` は 5257405 から変わっていないので、verify-003.md の結果 (iOS 1328 件・MAUI 648 件、失敗 0) を引き継いだ。Android の lint、iOS 18.6 でのテスト、Swift 6 言語モードの一時ビルド、検証ホストの起動も流していない。
