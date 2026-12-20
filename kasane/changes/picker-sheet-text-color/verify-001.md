# Verify 001: picker-sheet-text-color

- 検証日: 2026-12-20
- 対象: `848a066..d51ec52` (tasks の 0〜4。5 は未完了で対象外)
- 入力: `specs/` 5 capability (cell-types-input / settings-view-android-ui / settings-view-ios-ui / maui-bridge / maui-core)・`tasks.md`・`deviation.md`・`ui/brief.md`
- 判定: **INVALID** (❌ 2 件: Scenario 1 件のテストの欠落と、tasks 1.5 の 1 項目の虚偽チェック。どちらも同じ箇所に由来する)

テスト列の「Android」は `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/` 配下、「iOS」は `ios/Tests/KsSettingsViewUITests/` 配下、「MAUI」は `maui/KsSettingsView.Maui.Tests/` 配下のファイルを指す。

iOS のテストは、完了の描き分け (`Theme.drawsFilledConfirmButton`) で期待値を分けている。そのため「iOS 26 以降」の分岐は 26.0 / 27.0 で、「iOS 25 以前」の分岐は 18.6 で実行されたときに確認される (2.5 のテストの実行結果)。

---

## 1. 対応表

### 1.1 cell-types-input

#### Requirement: 選択面の字と確定ボタンの色の Theme 項目 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないと選択面の色は変更前と同じになる | Android `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheet.kt:157` (未指定なら強調色と `backgroundColor` に倒す)・`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DatePickerCellViewHolder.kt:249` (`actionText` は既定で強調色)・`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerDialogColors.kt:29`。iOS `ios/Sources/KsSettingsViewUI/PickerListViewController.swift:98`、`ios/Sources/KsSettingsViewUI/EmbeddedPickerToolbar.swift:127` (指定したときだけボタンごとの tint を付ける)、`ios/Sources/KsSettingsViewUI/DatePickerCalendarSheetController.swift:162` | Android `PickerSelectionSheetTest`「3 項目を指定しない複数選択の確定の塗りは強調色になる」と既存の「取消ボタンの文字色と選択印は強調色で描画される」(単一選択)、`NumberSelectionSheetTest`「3 項目を指定しないホイールは…」、`TimeSelectionSheetTest`「3 項目を指定しない 24 時間制と 12 時間制の…」、`DateSelectionSheetTest`「3 項目を指定しない今日つきの…」「…今日なしの…」、`DateCalendarDialogTest`「字の色を指定しないと操作の文字と確定できない確定の字は…」、`PickerDialogColorRolesTest`「操作の文字色を省略すると…」。iOS `PickerSelectionScreenTests`「2項目を指定しないと取消と完了は3段解決の強調色になる」、`InputCellsTests`「ホイール型_2項目を指定しないとツールバー全体のtintだけが変更前と同じに付く」「カレンダー型_字の色を指定しないと…」「カレンダー型_accentColorも無ければ…」 | ✅ 一致 |
| 字の色の項目は字だけを変える | Android `PickerSelectionSheet.kt:158` (`accentText` と `accent` を分ける)、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SheetChrome.kt:198`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt:413`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateSelectionSheet.kt:540` (「今日」の字) / `:555` (「今日」の枠) | `PickerSelectionSheetTest`「字の色だけを指定すると確定の塗りと確定の字は変わらない」(取消は B、選択の印は A)、`DateSelectionSheetTest`「字の色の項目は取消と今日とホイールの字だけを変え枠と帯は強調色のまま」 | ✅ 一致 |
| Cell 固有のアクセントの色より Theme の 3 項目が優先する | Android `PickerSelectionSheet.kt:158`、iOS `PickerListViewController.swift:98` | Android `PickerSelectionSheetTest`「Cell の accentColor より Theme の字の色と確定の塗りが優先し選択印は Cell の色になる」「CellStyle の accentColor より…」、iOS `PickerSelectionScreenTests`「Themeの2項目はCell固有とCellStyleの強調色より優先する」 | ✅ 一致 |
| 字の色だけを指定しても確定の塗りは変わらない | Android `PickerSelectionSheet.kt:163`、iOS `ios/Sources/KsSettingsViewUI/Theme.swift:475`・`EmbeddedPickerToolbar.swift:131` | Android `PickerSelectionSheetTest`「字の色だけを指定すると…」、iOS `PickerSelectionScreenTests`「字の色だけを指定すると塗りの完了は強調色のまま」、`InputCellsTests`「ホイール型_字の色を指定すると取消と今日にボタンごとに付く」(塗りの完了に tint が付かない) | ✅ 一致 |
| 確定の塗りの項目は字を変えない | 同上 | Android `PickerSelectionSheetTest`「確定の塗りだけを指定すると取消の字と確定の字は変わらない」、iOS `PickerSelectionScreenTests`「確定の色だけを指定すると取消は強調色のまま」、`InputCellsTests`「ホイール型_確定の色を指定すると塗りの完了にだけ付く」 | ✅ 一致 |
| Theme を変えたあとに開いた選択面は新しい値で描かれる | Android: 開くたびに `PickerSheetStyle.from` で解決する (変更前と同じ経路)。iOS: `applyTheme` で表示中の全行を組み直す (`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:467`) | Android `ThemeAppearanceResolutionTest`「開いたままの選択面は字の色の変更で描き直されず開き直すと新しい色になる」、`DateCalendarRecreationTest`「再生成後に提示し直したカレンダーは…」。iOS `PickerSelectionScreenTests`「Themeを変えたあとに開いた選択面は新しい字の色で描かれる」、`InputCellsTests`「ホイール型_Themeを変えたあとに開いたホイールは新しい値で描かれる」「カレンダー型_Themeを変えたあとに開いたシートは…」 | ✅ 一致 |
| Android とモーダルで出る iOS の選択面は開いた時点の配色のまま | 変更前と同じ (Android のシートは開いた時点のスタイルを持ち、カレンダーは構築時の `colors` を持つ: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:199`) | Android のシート型 `ThemeAppearanceResolutionTest`「開いたままの選択面は字の色の変更で…」。iOS の PickerCell `PickerSelectionScreenTests`「Themeを変えたあとに…」(`before` が変わらない)。iOS のカレンダー型 `InputCellsTests`「カレンダー型_Themeを変えたあとに…」(`before` が変わらない)。Android のカレンダー型はテストが無く、構造で担保している (review-001.md の Suggestion) | ✅ 一致 |
| 3 項目だけが違う Theme は等しくない | Android `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt:142` (data class)、iOS `Theme.swift:283` | Android `ThemeTest`「選択面の 3 色のどれか 1 つだけが違う Theme は等しくない」(ハッシュも)、iOS `InputCellsTests`「Themeの選択面の2項目のどれか1つだけ異なると非同値」 | ✅ 一致 |
| 外観が変わっても明示した色は置き換わらない | Android: 解決済みの Theme で 3 項目を埋めない (`KsSettingsViewDefaults` の解決は `copy` で他の項目だけを埋める)。iOS: 値を置き換える処理を持たない | Android `ThemeAppearanceResolutionTest`「明示した選択面の字の色は夜間へ切り替えたあとも置き換わらない」(確定の 2 色はダークの解決になる)、`KsSettingsViewDefaultsTest`「解決は明示した選択面の 3 色を外観で置き換えない」 | ✅ 一致 |
| 選択面の字と確定ボタンの色の Theme 項目 — Side Effects | 宣言は「なし」。実装が足したのは Theme の値と描画時の解決だけで、永続化・送信・他の能力が読む状態の変更は無い | — | ✅ 一致 |

### 1.2 settings-view-android-ui

#### Requirement: Android のシート型の選択面の字と確定ボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないシート型は変更前と同じ色になる | `PickerSelectionSheet.kt:157`・`SheetChrome.kt:198` / `:227` / `:241` | 1.1 の 1 行目の Android の各テスト (単一選択・複数選択・NumberPickerCell・12/24 時間制の TimePickerCell・`todayText` あり/なしの `Spinner`) | ✅ 一致 |
| 指定した 3 項目がシート型の各部位に効く | 同上 | `PickerSelectionSheetTest`「指定した 3 項目が取消 確定の塗り 確定の字に効き選択印は強調色のまま」、`NumberSelectionSheetTest`「指定した 3 項目がホイールの各部位に効き帯は強調色のまま」、`TimeSelectionSheetTest`「指定した 3 項目が 24 時間制と 12 時間制の…」 | ✅ 一致 |
| androidButtonColor は Spinner 形式のヘッダーで最優先する | `DatePickerCellViewHolder.kt:145`、`DateSelectionSheet.kt:374`、`PickerSelectionSheet.kt:83` (`withHeaderButtonColor` は取消の字と確定の塗りだけを差し替える) | `DateSelectionSheetTest`「androidButtonColor は Theme の 3 項目よりヘッダーで優先し今日とホイールは字の色になる」「androidButtonColor は取消の字と確定の塗りだけを変え今日の字と確定の字は変えない」 | ✅ 一致 |
| Spinner 形式の「今日」は字だけが変わる | `DateSelectionSheet.kt:540` / `:555` | `DateSelectionSheetTest`「字の色の項目は取消と今日とホイールの字だけを変え枠と帯は強調色のまま」 | ✅ 一致 |
| (本文) 単一選択は確定を持たない | 変更前と同じ | `PickerSelectionSheetTest`「単一選択の取消は字の色で描かれ確定は出さない」 | ✅ 一致 |
| Android のシート型 — Side Effects | 宣言は「なし」。描画時の色の解決だけ | — | ✅ 一致 |

#### Requirement: Android のカレンダー型の選択面の字の色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないカレンダー型は変更前と同じ色になる | `DatePickerCellViewHolder.kt:249` (`actionText` は既定で強調色)、`PickerDialogColors.kt:73` (`disabledActionText` は `actionText == accent` のとき `disabledAccent` と一致する) | `DateCalendarDialogTest`「字の色を指定しないと操作の文字と確定できない確定の字は変更前と同じ強調色から導く」、`PickerDialogColorRolesTest`「操作の文字色を省略すると…」、`ThemeAppearanceResolutionTest` (夜間の `colors.actionText`) | ✅ 一致 (テストは色の束の値まで。操作行と「今年」への配線は review-001.md の Major) |
| カレンダー型で字の色の項目が字だけに効く | `DateCalendarDialog.kt:362` (操作行)・`:449` (`currentYearContentColor`)・`:452` / `:458` / `:461` (塗りと枠は強調色のまま) | `DateCalendarDialogTest`「字の色は操作の文字だけに効き選択日の塗りと無効な塗りは強調色のまま」「字の色は Cell の accentColor より優先し…」「行タップで開いたカレンダーは Theme の字の色で操作の文字を描く」 | ✅ 一致 (テストは色の束の値まで。配線は review-001.md の Major) |
| 確定できない状態の確定の字は指定した字の色を減光する | `PickerDialogColors.kt:73`、`DateCalendarDialog.kt:364` | `DateCalendarDialogTest`「字の色は操作の文字だけに効き…」(`disabledActionText` と `disabledAccent` の両方)、`PickerDialogColorRolesTest`「無効表示の操作の文字は操作の文字色を背景へ 38 パーセントで重ねた色で…」(期待値: `0xFFCCBA8E`、無効な塗りは `0xFFF6DC8E` のまま) | ✅ 一致 |
| 今年が選択中の年でもあるときは選択中の年の字で描かれる | `DateCalendarDialog.kt:449` / `:450` (`selectedYearContentColor = onAccent` のまま。優先は Material3 の YearPicker に任せている) | なし。テストのコードに「今年」「currentYear」「selectedYear」を扱う表明が無い | ❌ 欠落 |
| 再生成のあとに提示し直したカレンダー型はその時点の Theme で描かれる | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:1454` (`resolveDatePickerDialogColors` を通す) | `DateCalendarRecreationTest`「再生成後に提示し直したカレンダーは提示し直した時点の Theme の字の色になる」 | ✅ 一致 |
| Android のカレンダー型 — Side Effects | 宣言は「なし」。描画時の色の解決だけ | — | ✅ 一致 |

#### Requirement: Android の Theme の 3 項目の未指定と同値判定 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 解決済みの Theme で 3 項目が未指定のまま残る | `Theme.kt:142` (既定 `Color.Unspecified`)、解決は 3 項目に触れない | `KsSettingsViewDefaultsTest`「解決は選択面の 3 色をどちらの外観でも未指定のまま残す」、`ThemeAppearanceResolutionTest`「選択面の 3 色は夜間の解決済み Theme でも…」「…ライトの解決済み Theme でも…」(View の入口から) | ✅ 一致 |
| 既定の Theme の factory は 3 項目を未指定にする | `KsSettingsViewDefaults` (factory は 3 項目を埋めない。KDoc に理由を書いた) | `KsSettingsViewDefaultsTest`「どちらのセットも選択面の 3 色を未指定にする」 | ✅ 一致 |
| Android の Theme の 3 項目 — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: Android の Bridge の Theme の 3 項目の輸送 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| Bridge の Theme の値が native の Theme へ写る | `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeTheme.kt:148`・`:201` | `android/kssettingsview-bridge/src/test/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeThemeTest.kt`「setTheme の選択面の 3 色が Theme の同名の項目へ変換される」 | ✅ 一致 |
| null は未指定として写る | 同上 (`KsBridgeColor.color`) | 同ファイル「setTheme の選択面の 3 色の未指定は Theme 側の未指定になる」と、既存の全色未指定のテストに足した 3 項目 | ✅ 一致 |
| Android の Bridge — Side Effects | 宣言は「なし」。DTO から Theme への変換だけ (Store への適用は既存の `setTheme` の操作) | — | ✅ 一致 |

### 1.3 settings-view-ios-ui

#### Requirement: iOS の PickerCell の選択面のボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しない PickerCell は変更前と同じ色になる | `PickerListViewController.swift:98` / `:99` | iOS `PickerSelectionScreenTests`「2項目を指定しないと取消と完了は3段解決の強調色になる」と既存の「単一選択のCancelへ解決値が反映される」「複数選択のCancelと確定とタイトルへ解決値が反映される」 | ✅ 一致 |
| iOS 26 以降で完了の塗りと取消が別の色になる | `PickerListViewController.swift:99`、`Theme.swift:475` | `PickerSelectionScreenTests`「字の色と確定の色を指定すると取消と完了に効き選択印は強調色のまま」(26.0 / 27.0 で塗りの分岐) | ✅ 一致 |
| iOS 25 以前で字だけの完了に字の色が効く | 同上 | 同テスト (18.6 で文字だけの分岐)、「完了の色は描き方に応じてThemeの項目を選び分ける」 | ✅ 一致 |
| (deviation `[具体化]`) `UIDesignRequiresCompatibility` を true にしたアプリの iOS 26 は完了を文字だけとして扱う | `Theme.swift:426` / `:443` / `:456` | `PickerSelectionScreenTests`「完了の描き分け_…」6 件、「互換の設定はInfoplistの値から読む」「互換の設定があるiOS26では文字だけの完了に字の色が効く」「完了の描き分けは実行中のOSとアプリの設定から判定される」 | ⚠️ deviation 記録済み |
| iOS の PickerCell — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: iOS のホイール型のツールバーのボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないホイール型は変更前と同じ指定のしかたで描かれる | `EmbeddedPickerToolbar.swift:127` / `:131` (指定したときだけ付ける)。呼び出し元 `ios/Sources/KsSettingsViewUI/NumberPickerCellView.swift:117`、`ios/Sources/KsSettingsViewUI/TimePickerCellView.swift:112`、`ios/Sources/KsSettingsViewUI/DatePickerCellView.swift:196` | `InputCellsTests`「ホイール型_2項目を指定しないとツールバー全体のtintだけが変更前と同じに付く」(3 種の Cell と `todayText` あり/なし、`accentColor` あり/なし。Theme と CellStyle のアクセントの色が効かないことも) | ✅ 一致 |
| iOS 26 以降で取消と今日に字の色が効く | `EmbeddedPickerToolbar.swift:127` | `InputCellsTests`「ホイール型_字の色を指定すると取消と今日にボタンごとに付く」 | ✅ 一致 |
| iOS 26 以降の完了の塗りに確定の色が効く | `EmbeddedPickerToolbar.swift:131` | `InputCellsTests`「ホイール型_2項目はCell固有のaccentColorより優先する」「ホイール型_完了の色は描き方に応じて選び分ける」「ホイール型_確定の色を指定すると塗りの完了にだけ付く」 | ✅ 一致 |
| Theme を変えたあとに開いたホイールは新しい値で描かれる | 各 `render` でツールバーを組み直す。`applyTheme` で全行を組み直す (`KsSettingsViewController.swift:467`) | `InputCellsTests`「ホイール型_Themeを変えたあとに開いたホイールは新しい値で描かれる」(未指定に戻すとボタンごとの tint が外れることも) | ✅ 一致 |
| iOS 25 以前の完了は字の色で描かれる | `EmbeddedPickerToolbar.swift:131` | `InputCellsTests`「ホイール型_完了の色は描き方に応じて選び分ける」(`isFilled = false`)、「ホイール型_2項目はCell固有の…」(18.6 で文字だけの分岐) | ✅ 一致 |
| (本文) picker 本体の `tintColor` は Cell の `accentColor` のまま | 変更していない | 既存の Wheels の tint のテスト (この change は picker 本体に触れていない) | ✅ 一致 |
| iOS のホイール型 — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: iOS のカレンダー型のボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないカレンダー型は変更前と同じ色になる | `DatePickerCalendarSheetController.swift:162` / `:166`、`DatePickerCellView.swift:171` | `InputCellsTests`「カレンダー型_字の色を指定しないと取消と完了はaccentColorで今日はシステム既定」「カレンダー型_accentColorも無ければ3つのボタンはシステム既定」 | ✅ 一致 |
| カレンダー型の 3 つのボタンに字の色が効く | 同上 | `InputCellsTests`「カレンダー型_字の色は3つのボタンに効きカレンダー本体はaccentColorのまま」 | ✅ 一致 |
| iOS のカレンダー型 — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: iOS の Theme の 2 項目の同値判定と Bridge の輸送 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| Bridge の Theme の値が native の Theme へ写る | `ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:117` / `:119` / `:164` | `ios/Tests/KsSettingsViewBridgeTests/KsBridgeThemeTests.swift`「setTheme_の選択面の2項目がThemeへ変換される」「setTheme_の選択面の2項目は片方だけを写せる」 | ✅ 一致 |
| nil は未指定として写る | 同上 | 同ファイル「setTheme_の選択面の2項目のnilはTheme側の未指定になる」 | ✅ 一致 |
| (本文) `==` に含め、`Hashable` にしない。`pickerConfirmButtonTextColor` を持たない | `Theme.swift:283` / `:284`。init と `KsBridgeTheme` に該当の項目が無い | `InputCellsTests`「Themeの選択面の2項目は既定で未指定」「Themeの選択面の2項目のどれか1つだけ異なると非同値」 | ✅ 一致 |
| iOS の Theme と Bridge — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

### 1.4 maui-bridge

#### Requirement: 選択面の字と確定ボタンの色の輸送 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| snapshot の値が native の Theme へ写る | `maui/KsSettingsView.Maui/Internals/KsThemeSnapshot.cs:126` / `:129` / `:136`、`maui/KsSettingsView.Maui/Platforms/Android/KsBridgeGateway.cs:534`、`maui/KsSettingsView.Maui/Platforms/iOS/KsBridgeGateway.cs:529`、`maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs:1060` | MAUI `ThemeAndCellStyleTests` `PickerColorsAreCarriedByTheme` / `PickerColorsKeepAlpha`、両 OS の Bridge のテスト (1.2・1.3)。Gateway の変換は条件コンパイルのため単体テストの対象外で、コードで照合した (端末での確認は tasks 5.2) | ✅ 一致 |
| null は未指定として写る | 同上 (`Number(null)` → null、Bridge で未指定) | MAUI `UnspecifiedPickerColorsAreCarriedAsUnspecified`、両 OS の Bridge の null / nil のテスト | ✅ 一致 |
| 1 つのプロパティの変更が Gateway に渡る | `maui/KsSettingsView.Maui/SettingsView.cs:488` / `:496` / `:504` (`propertyChanged` → `ApplyTheme()`) | MAUI `SinglePickerColorChangeWhileConnectedIsApplied` (3 つのプロパティそれぞれ) | ✅ 一致 |
| iOS で Android だけの項目を変えても native の実効の Theme は変わらない | facade は snapshot を更新する (`SettingsView.cs:1234`)。iOS の Gateway はこの項目を写さず (`Platforms/iOS/KsBridgeGateway.cs:532`)、Binding に項目が無い。同じ値の Theme は Store が捨てる (`ios/Sources/KsSettingsViewUI/SettingsRootStore.swift:341`) | MAUI `SinglePickerColorChangeWhileConnectedIsApplied` の `AndroidPickerConfirmButtonTextColor` の場合 (snapshot が変わる)。Gateway 以降はコードで照合した (端末での確認は tasks 5.2) | ✅ 一致 |
| (SHALL NOT) CellStyle と Cell の輸送に項目を足さない | `KsCellStyleSnapshot` と各 Cell の snapshot に変更なし | MAUI `CellShapeTests` `PickerColorsAreExposedByThemeOnly` | ✅ 一致 |
| 輸送 — Side Effects (snapshot の更新・native の Theme の更新) | 既存の Theme の適用の経路だけを使う。ほかの状態の変更は無い | 上の各テスト | ✅ 一致 |

### 1.5 maui-core

#### Requirement: SettingsView の選択面の字と確定ボタンの色 (Theme 段) (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| Android で Theme 段の色が選択面に効く | `SettingsView.cs:962` / `:980` / `:994` → snapshot → Android の Gateway → Bridge → native | MAUI `PickerColorsAreCarriedByTheme`、Android の Bridge (1.2)、native の `PickerSelectionSheetTest`「指定した 3 項目が…」。経路の通しの確認は tasks 5.2 | ✅ 一致 |
| iOS 26 以降で Theme 段の色が選択面に効く | 同上 (iOS の Gateway) | MAUI `PickerColorsAreCarriedByTheme`、iOS の Bridge (1.3)、native の `PickerSelectionScreenTests`「字の色と確定の色を指定すると…」 | ✅ 一致 |
| iOS 25 以前は完了に字の色が効く | 同上 | 同上 (18.6 の分岐) | ✅ 一致 |
| 指定しない SettingsView は変更前と同じ色になる | 既定 `null` → 未指定 | MAUI `UnspecifiedPickerColorsAreCarriedAsUnspecified`、native の 1.1 の 1 行目 | ✅ 一致 |
| 表示中の変更が次に開く選択面に効く | `propertyChanged` → `ApplyTheme()` | MAUI `SinglePickerColorChangeWhileConnectedIsApplied`、native の 1.1 の「Theme を変えたあとに開いた…」 | ✅ 一致 |
| 指定した色を null に戻すと変更前の色に戻る | 同上 | MAUI `PickerColorResetToNullIsAppliedAsUnspecified` (何も指定しない snapshot と一致)、iOS `InputCellsTests`「ホイール型_Themeを変えたあとに…」(未指定に戻す) | ✅ 一致 |
| 接続前に指定した色は接続したときに届く | 既存の接続時の Theme の配信 | MAUI `PickerColorsAreCarriedByTheme` (指定してから接続する) | ✅ 一致 |
| 外観の変更で AppThemeBinding の値が次に開く選択面に届く | BindableProperty の再評価 → `ApplyTheme()` | MAUI `AppearanceBindingTests` `ReevaluatedPickerAccentTextColorIsDeliveredAsATheme` | ✅ 一致 |
| Android だけの項目は iOS で無視される | iOS の Gateway と Binding に項目が無い | コードで照合した (端末での確認は tasks 5.2) | ✅ 一致 |
| (本文) 3 つのプロパティの既定は null | `SettingsView.cs:488` / `:496` / `:504` (`default(Color)`) | MAUI `CellShapeTests` (既定値の一覧に 3 つを足した) | ✅ 一致 |
| SettingsView — Side Effects (snapshot の更新・native の Theme の更新) | 既存の Theme のプロパティと同じ経路だけを使う | 上の各テスト | ✅ 一致 |

---

## 2. 追加検査

### 2.1 tasks.md の虚偽チェック

0〜4 はすべて `[x]`、5.1・5.2 は `[ ]` (未完了で、実態と一致する)。対応表と突き合わせた結果、次の 1 件が虚偽チェックに当たる。

- ❌ 1.5 の「「今年」が選択中の年でもあるときに選択中の年の字の色で描かれること」(`tasks.md:21`) — 対応するテストが無い。同じ箇条の「カレンダー型で、字の色を指定しても無効な選択日・無効な選択中の年の塗りがアクセントの色から導いたまま変わらないこと」と「Activity の再生成のあとに…」は、テストがある (`DateCalendarDialogTest`・`DateCalendarRecreationTest`)

それ以外の項目は対応表の実装とテストで裏付けられた。0.1 の証跡 (`evidence/spike-ios-*.png` の 6 枚と、deviation の `[具体化]` の根拠 2 枚) は存在する。

### 2.2 逆流検査

`git diff 848a066..d51ec52 -- kasane/changes/picker-sheet-text-color/` で変わったのは、次だけだった。

- `tasks.md` — チェックボックスの `[ ]` → `[x]` だけ。本文は変わっていない
- `deviation.md` — 新しく作った (付随修正 4 行・具体化 1 行)
- `evidence/spike-ios-26-light-compatibility.png`・`evidence/spike-ios-27-light-compatibility.png` — 新しく足した

`proposal.md`・`exploration.md`・`specs/` の 5 ファイル・`ui/brief.md`・`ui/mock/`・`second-opinion-spec-001.md` は変わっていない。**逆流は無い**。

### 2.3 未記録乖離

- 対応表の ❌ は「今年が選択中の年でもあるとき」の 1 件で、実装の乖離ではなくテストの欠落。deviation.md に記録は無い
- diff にあって Scenario に対応しない変更は、次のとおり deviation.md の `[付随修正]` に記録済み
  - `DatePickerCell.kt` の KDoc
  - `KsWheelViewTest.kt`
  - `maui/KsSettingsView.Maui/DatePickerCell.cs` の doc
  - `CellShapeTests.cs`・`AppearanceBindingTests.cs`
- テストから観測するための internal のアクセサの追加 (`_toolbar`・`_wheelsToolbar`・`_cancelButton` など) は、Scenario のテストに必要な付随物で、範囲内とした
- **記録の無い実装の乖離は 0 件**

### 2.4 UI 変更の検査

- `ui/brief.md` に承認済みのモックの記録がある (`mock/picker-text-color.html` を採用、`approved.png`、2026-12-20 オーナー承認)。合意済みの妥協は無い
- 画面での照合 (tasks 5.1) と MAUI の検証ホスト (5.2) は未完了で、`ui/verification/` はまだ無い。パッケージの指示により、これを判定の理由にしない。蒸留前に証跡と brief.md の照合結果を確認すること (L-003)

### 2.5 テストの実行結果

| 対象 | 実行 | 結果 |
|---|---|---|
| iOS 27.0 | このレビューで実行。`ios/` で `xcodebuild test -scheme KsSettingsView -destination 'platform=iOS Simulator,id=<ksn-kssettingsview-pickertext-27-0>' -collect-test-diagnostics never` (DerivedData はスクラッチパッド) | 1268 件、失敗 0 件。バンドル集計: UI 848・TestSupport 7・SwiftUI 133・Core 88・Bridge 192 |
| iOS 18.6 / 26.0 | 依頼元が 2026-12-20 に実行。18.6 と 26.0 の Simulator は依頼元が tasks 5 で起動中だったため、再実行しなかった | 18.6: 1268 件 (1 件 skip)、失敗 0 件。26.0: 1268 件、失敗 0 件 |
| iOS の Swift 6 言語モード | このレビューで実行。`xcodebuild build ... SWIFT_VERSION=6` (`ios/Package.swift` は編集していない) | 全 9 件のコンパイルが `-swift-version 6` で、error は 0 件、BUILD SUCCEEDED |
| MAUI | このレビューで実行。`dotnet test maui/KsSettingsView.Maui.Tests/KsSettingsView.Maui.Tests.csproj` | 633 件、失敗 0 件 |
| Android | 依頼元が 2026-12-20 に実行 (`./gradlew` はこのレビューでは禁止) | debug / release とも 1659 / 1659 件、失敗 0 件 |
| MAUI の net10.0-android / net10.0-ios のビルド | 依頼元が実行 | 警告 0、エラー 0 |

---

## 3. 判定

**INVALID**

- ❌ 1: settings-view-android-ui「今年が選択中の年でもあるときは選択中の年の字で描かれる」にテストが無い
- ❌ 2: tasks 1.5 の上と同じ項目が、テストが無いまま `[x]` になっている
- そのほかの Requirement・Scenario (Side Effects の行を含む) はすべて「✅ 一致」か「⚠️ deviation 記録済み」。逆流は無く、実行したテストは全件成功した

### ❌ の見立て (決定は呼び出し元とユーザー)

- **実装を直すべき (推奨)**: `DateCalendarDialog` の `datePickerColors()` と操作行のボタンの色をテストから観測できる形にし、`createComposeRule` で次を表明するテストを足す。足せばテストの欠落と tasks の記載の両方が解消する。同じテストで、「カレンダー型で字の色の項目が字だけに効く」の操作行と「今年」への配線 (今は色の束の値までしかテストが無い) も固定できる
  - `currentYearContentColor == actionText`、`selectedYearContentColor == onAccent`
  - 操作行の `contentColor == actionText`、`disabledContentColor == disabledActionText`
- **deviation として合意する場合**: 選択中の年の字が「今年」の字より優先されることを Material3 の挙動に頼ると合意する。そのうえで、5.1 の撮影に年の一覧 (今年を選択している状態と、ほかの年を選択している状態) を含めて証跡とし、テストを持たないことを deviation.md に記録する

### 申し送り (判定に影響しない事項)

1. tasks 5.1・5.2 が未完了。蒸留前に `ui/verification/` の証跡と brief.md の照合結果を確認する (L-003)
2. MAUI の Gateway の変換 (`Platforms/*/KsBridgeGateway.cs`) は条件コンパイルのため単体テストの対象外で、5.2 の端末での確認が担保になる。既存の輸送の実装と同じ構造
3. iOS の「iOS 25 以前」の分岐は、18.6 での実行 (依頼元の結果) で確認されている。iOS のテストを再実行するときは 18.6 と 26.0 以降の両方で行う
