# Verify 002: picker-sheet-text-color

- 検証日: 2026-12-20
- 対象: change 全体 `848a066..abfd9ca` (tasks の 0〜5。修正の範囲は `0598d49..abfd9ca`)
- 入力: `specs/` 5 capability (cell-types-input / settings-view-android-ui / settings-view-ios-ui / maui-bridge / maui-core)・`tasks.md`・`deviation.md`・`ui/brief.md`
- 判定: **VALID**

テスト列の「Android」は `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/` 配下、「Android DSL」は `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/compose/` 配下、「iOS」は `ios/Tests/KsSettingsViewUITests/` 配下、「iOS DSL」は `ios/Tests/KsSettingsViewSwiftUITests/` 配下、「MAUI」は `maui/KsSettingsView.Maui.Tests/` 配下のファイルを指す。テストの名前と行番号は `abfd9ca` 時点のもので、照合し直した (`verify-001.md` から写していない)。

iOS のテストは、完了の描き分け (`Theme.drawsFilledConfirmButton`) で期待値を分けている。「iOS 26 以降」の分岐は 26.0 / 27.0 で、「iOS 25 以前」の分岐は 18.6 で実行されたときに確認される。この検証では 18.6 と 27.0 の両方を実行した (2.5)。

Android の `PickerSelectionSheetTest` の `multiColorCell()` (`:659`) は `selectionMode` を渡しておらず、単一選択の Cell になっている (確定ボタンは `View.GONE`)。色はモードに関係なく決まるので観測値は複数選択と同じだが、複数選択で開く GIVEN は `DSLPickerSheetColorTest` が受け持つ。下の対応表では両方を挙げる (`review-002.md` の Minor)。

---

## 1. 対応表

### 1.1 cell-types-input

#### Requirement: 選択面の字と確定ボタンの色の Theme 項目 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないと選択面の色は変更前と同じになる | Android `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheet.kt:157` (未指定なら強調色と `backgroundColor` に倒す)、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DatePickerCellViewHolder.kt:249`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerDialogColors.kt:29`。iOS `ios/Sources/KsSettingsViewUI/PickerListViewController.swift:98`、`ios/Sources/KsSettingsViewUI/EmbeddedPickerToolbar.swift:127`、`ios/Sources/KsSettingsViewUI/DatePickerCalendarSheetController.swift:162` | Android `PickerSelectionSheetTest`「確定ボタンの文字色は Theme の backgroundColor で描画される」(`:621`)「取消ボタンの文字色と確定ボタンの塗りと選択印は強調色で描画される」(`:638`)、Android DSL `DSLPickerSheetColorTest`「DSL の再評価で選択面の 3 色だけを変えた Theme が次に開く選択面へ届く」の前半 (複数選択)、`NumberSelectionSheetTest`「3 項目を指定しないホイールは文字と確定の塗りが強調色で確定の字が下地色になる」、`TimeSelectionSheetTest`「3 項目を指定しない 24 時間制と 12 時間制のホイールは…」、`DateSelectionSheetTest`「3 項目を指定しない今日つきの選択面は変更前と同じ色になる」「androidButtonColor と accentColor が未指定なら操作色は Theme の強調色になる」(今日なし)、`DateCalendarDialogTest`「字の色を指定しないと操作の文字と確定できない確定の字は変更前と同じ強調色から導く」、`PickerDialogColorRolesTest`「操作の文字色を省略すると…」。iOS `PickerSelectionScreenTests`「選択面_単一選択のCancelへ解決値が反映される」「選択面_複数選択のCancelと確定とタイトルへ解決値が反映される」(3 段階の解決のどこで決まる場合も)、`InputCellsTests`「ホイール型_2項目を指定しないとツールバー全体のtintだけが変更前と同じに付く」「カレンダー型_字の色を指定しないと取消と完了はaccentColorで今日はシステム既定」「カレンダー型_accentColorも無ければ3つのボタンはシステム既定」。画面: `ui/brief.md`「照合の結果」の変更前との画素比較 | ✅ 一致 |
| 字の色の項目は字だけを変える | Android `PickerSelectionSheet.kt:158`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SheetChrome.kt:198`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt:413`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateSelectionSheet.kt:540` / `:555` | `PickerSelectionSheetTest`「字の色だけを指定すると確定の塗りと確定の字は変わらない」(取消は B、選択の印は A)、`DateSelectionSheetTest`「字の色の項目は取消と今日とホイールの字だけを変え枠と帯は強調色のまま」 | ✅ 一致 |
| Cell 固有のアクセントの色より Theme の 3 項目が優先する | Android `PickerSelectionSheet.kt:158`、iOS `PickerListViewController.swift:98` | Android `PickerSelectionSheetTest`「Cell の accentColor より Theme の字の色と確定の塗りが優先し選択印は Cell の色になる」「CellStyle の accentColor より Theme の字の色と確定の塗りが優先する」。iOS `PickerSelectionScreenTests`「選択面_Themeの2項目はCell固有とCellStyleの強調色より優先する」 | ✅ 一致 |
| 字の色だけを指定しても確定の塗りは変わらない | Android `PickerSelectionSheet.kt:163`、iOS `ios/Sources/KsSettingsViewUI/Theme.swift:475`・`EmbeddedPickerToolbar.swift:131` | Android `PickerSelectionSheetTest`「字の色だけを指定すると確定の塗りと確定の字は変わらない」。iOS `PickerSelectionScreenTests`「選択面_字の色だけを指定すると塗りの完了は強調色のまま」、`InputCellsTests`「ホイール型_字の色を指定すると取消と今日にボタンごとに付く」 | ✅ 一致 |
| 確定の塗りの項目は字を変えない | 同上 | Android `PickerSelectionSheetTest`「確定の塗りだけを指定すると取消の字と確定の字は変わらない」「確定の字だけを指定すると取消の字と確定の塗りは変わらない」。iOS `PickerSelectionScreenTests`「選択面_確定の色だけを指定すると取消は強調色のまま」、`InputCellsTests`「ホイール型_確定の色を指定すると塗りの完了にだけ付く」 | ✅ 一致 |
| Theme を変えたあとに開いた選択面は新しい値で描かれる | Android: 開くたびに `PickerSheetStyle.from` / `resolveDatePickerDialogColors` で解決する。iOS: `applyTheme` で表示中の全行を組み直す (`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:467`) | Android (Store) `ThemeAppearanceResolutionTest`「開いたままの選択面は字の色の変更で描き直されず開き直すと新しい色になる」(`:678`)、Android DSL `DSLPickerSheetColorTest`「DSL の再評価で選択面の 3 色だけを変えた Theme が次に開く選択面へ届く」(`:241`)、`DateCalendarRecreationTest`「再生成後に提示し直したカレンダーは提示し直した時点の Theme の字の色になる」。iOS (Store) `InputCellsTests`「Store経由で選択面の2項目だけを変えたThemeが次に開く選択面とホイールに届く」(`:1895`)、iOS DSL `DSLPickerSheetColorTests`「DSL再評価で選択面の2項目だけを変えたThemeが次に開く選択面とホイールに届く」(`:53`)、iOS `PickerSelectionScreenTests`「選択面_Themeを変えたあとに開いた選択面は新しい字の色で描かれる」、`InputCellsTests`「ホイール型_Themeを変えたあとに開いたホイールは新しい値で描かれる」「カレンダー型_Themeを変えたあとに開いたシートは新しい字の色で描かれる」 | ✅ 一致 (core/ADR-0018 の Store と DSL の両経路のテストが両 OS で揃った) |
| Android とモーダルで出る iOS の選択面は開いた時点の配色のまま | 変更前と同じ (Android のシートは開いた時点のスタイルを持ち、カレンダーは構築時の `colors` を持つ: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:200`) | Android のシート型 `ThemeAppearanceResolutionTest`「開いたままの選択面は字の色の変更で描き直されず…」(`:678`)。Android のカレンダー型 `ThemeAppearanceResolutionTest`「開いたままのカレンダーの選択面は字の色の変更で描き直されない」(`:713`)。iOS の PickerCell `PickerSelectionScreenTests`「選択面_Themeを変えたあとに開いた選択面は…」(`before` が変わらない)。iOS のカレンダー型 `InputCellsTests`「カレンダー型_Themeを変えたあとに開いたシートは…」(`before` が変わらない) | ✅ 一致 (Android のカレンダー型のテストの前半の表明は構造上必ず成り立ち、検出力は弱い。`review-002.md` の Suggestion) |
| 3 項目だけが違う Theme は等しくない | Android `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt:142` (data class)、iOS `Theme.swift:283` | Android `ThemeTest`「選択面の 3 色のどれか 1 つだけが違う Theme は等しくない」、iOS `InputCellsTests`「Themeの選択面の2項目のどれか1つだけ異なると非同値」。経路の上では iOS の Store / DSL の 2 件も、2 項目だけが違う Theme の適用が届くことを見ている | ✅ 一致 |
| 外観が変わっても明示した色は置き換わらない | Android: 解決済みの Theme で 3 項目を埋めない。iOS: 値を置き換える処理を持たない | Android `ThemeAppearanceResolutionTest`「明示した選択面の字の色は夜間へ切り替えたあとも置き換わらない」(`:1033`)、`KsSettingsViewDefaultsTest`「解決は明示した選択面の 3 色を外観で置き換えない」 | ✅ 一致 |
| (本文) 既定は未指定 | Android `Theme.kt:142`、iOS `Theme.swift` の init (既定 `nil`) | Android `KsSettingsViewDefaultsTest`「引数なしの Theme は全ての色フィールドが未指定」(3 項目を列挙)、iOS `InputCellsTests`「Themeの選択面の2項目は既定で未指定」 | ✅ 一致 |
| 選択面の字と確定ボタンの色の Theme 項目 — Side Effects | 宣言は「なし」。実装が足したのは Theme の値と描画時の解決、テストから観測するための internal の関数 (`toActionButtonColors` / `toDatePickerColors`) だけで、永続化・送信・他の能力が読む状態の変更は無い | — | ✅ 一致 |

### 1.2 settings-view-android-ui

#### Requirement: Android のシート型の選択面の字と確定ボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないシート型は変更前と同じ色になる | `PickerSelectionSheet.kt:157`・`SheetChrome.kt:198` / `:227` / `:241` | 単一選択 `PickerSelectionSheetTest` `:621`・`:638`。複数選択 `DSLPickerSheetColorTest` の前半 (`PickerSelectionMode.Multiple` で取消・確定の塗り・確定の字)。NumberPickerCell `NumberSelectionSheetTest`「3 項目を指定しないホイールは…」。TimePickerCell `TimeSelectionSheetTest`「3 項目を指定しない 24 時間制と 12 時間制の…」。`Spinner` `DateSelectionSheetTest`「3 項目を指定しない今日つきの選択面は変更前と同じ色になる」 | ✅ 一致 |
| 指定した 3 項目がシート型の各部位に効く | 同上 | PickerCell `PickerSelectionSheetTest`「指定した 3 項目が取消 確定の塗り 確定の字に効き選択印は強調色のまま」(`multiColorCell()` は単一選択の Cell)、複数選択で開く確認は `DSLPickerSheetColorTest` の後半 (取消 B・確定の塗り D・確定の字 E)。NumberPickerCell `NumberSelectionSheetTest`「指定した 3 項目がホイールの各部位に効き帯は強調色のまま」。TimePickerCell `TimeSelectionSheetTest`「指定した 3 項目が 24 時間制と 12 時間制のホイールの各部位に効く」 | ✅ 一致 |
| androidButtonColor は Spinner 形式のヘッダーで最優先する | `DatePickerCellViewHolder.kt:145`、`DateSelectionSheet.kt:374`、`PickerSelectionSheet.kt:83` | `DateSelectionSheetTest`「androidButtonColor は Theme の 3 項目よりヘッダーで優先し今日とホイールは字の色になる」(`:822`)「androidButtonColor は取消の字と確定の塗りへ引き継がれ今日の字と確定の字は変えない」(`:695`) | ✅ 一致 |
| Spinner 形式の「今日」は字だけが変わる | `DateSelectionSheet.kt:540` / `:555` | `DateSelectionSheetTest`「字の色の項目は取消と今日とホイールの字だけを変え枠と帯は強調色のまま」(`:801`) | ✅ 一致 |
| (本文) 単一選択は確定を持たない | 変更前と同じ | `PickerSelectionSheetTest`「単一選択の取消は字の色で描かれ確定は出さない」 | ✅ 一致 |
| Android のシート型 — Side Effects | 宣言は「なし」。描画時の色の解決だけ | — | ✅ 一致 |

#### Requirement: Android のカレンダー型の選択面の字の色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないカレンダー型は変更前と同じ色になる | `DatePickerCellViewHolder.kt:249` (`actionText` は既定で強調色)、`PickerDialogColors.kt:73` | `DateCalendarDialogTest`「字の色を指定しないと操作の文字と確定できない確定の字は変更前と同じ強調色から導く」、`PickerDialogColorRolesTest`「操作の文字色を省略すると強調色と同じになり…」。配線 (操作行・「今年」が色ロールの `actionText` を読むこと) は下の 2 行のテスト。画面: `ui/brief.md`「照合の結果」の Android の変更前との画素比較 (10 組とも一致) | ✅ 一致 |
| カレンダー型で字の色の項目が字だけに効く | 操作行 `DateCalendarDialog.kt:363` → `PickerDialogColors.toActionButtonColors()` (`:468`)。年の一覧と日付 `DateCalendarDialog.kt:334` → `PickerDialogColors.toDatePickerColors()` (`:486`、「今年」は `:505`) | `DateCalendarDialogTest`「操作行の取消 今日 確定の字は字の色で確定できない確定の字は字の色を減光した色になる」(`:717`)「年の一覧の今年は字の色で選択中の年は強調色の塗りとアクセント上の文字色になる」(`:733`、選択日の塗りと今日の枠が強調色のままであることも)「字の色は操作の文字だけに効き選択日の塗りと無効な塗りは強調色のまま」「字の色は Cell の accentColor より優先し強調は Cell の色のまま」「行タップで開いたカレンダーは Theme の字の色で操作の文字を描く」 | ✅ 一致 |
| 確定できない状態の確定の字は指定した字の色を減光する | `PickerDialogColors.kt:73`、`DateCalendarDialog.kt:468` (`disabledContentColor`) | `DateCalendarDialogTest` `:717` (`disabledContentColor == disabledActionText`、前提として `disabledAccent != disabledActionText`)、「字の色は操作の文字だけに効き…」、`PickerDialogColorRolesTest`「無効表示の操作の文字は操作の文字色を背景へ 38 パーセントで重ねた色で無効な塗りは強調色から導いたまま」(期待値: `0xFFCCBA8E`、無効な塗りは `0xFFF6DC8E` のまま)。画面: `ui/verification/android-calendar-states-light.png` の右側 | ✅ 一致 |
| 今年が選択中の年でもあるときは選択中の年の字で描かれる | `DateCalendarDialog.kt:505` / `:506` (`currentYearContentColor = actionText`、`selectedYearContentColor = onAccent`。どちらを優先するかは Material3 の `DatePicker` が決める) | `DateCalendarDialogTest` `:733` (3 つの色が別々の値で渡ることまで)。優先順位は単体テストで観測せず、`ui/verification/android-calendar-states-light.png` (今年 2026 が選択中の年。指定しても選択中の年の字の色のまま) で確認 | ⚠️ deviation 記録済み (deviation.md「Android のカレンダー型の選択面の字の色 / Scenario「今年が選択中の年でもあるときは…」」。画像の実在と記述との一致を確認した) |
| 再生成のあとに提示し直したカレンダー型はその時点の Theme で描かれる | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:1454` (`resolveDatePickerDialogColors` を通す) | `DateCalendarRecreationTest`「再生成後に提示し直したカレンダーは提示し直した時点の Theme の字の色になる」(`:295`) | ✅ 一致 |
| Android のカレンダー型 — Side Effects | 宣言は「なし」。描画時の色の解決と、配色の組み立ての internal の関数への移動だけ (`[付随修正]` に記録済み) | — | ✅ 一致 |

#### Requirement: Android の Theme の 3 項目の未指定と同値判定 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 解決済みの Theme で 3 項目が未指定のまま残る | `Theme.kt:142` (既定 `Color.Unspecified`)、解決は 3 項目に触れない | `KsSettingsViewDefaultsTest`「解決は選択面の 3 色をどちらの外観でも未指定のまま残す」(`:172`)、`ThemeAppearanceResolutionTest`「選択面の 3 色は夜間の解決済み Theme でも未指定のまま残る」(`:1014`)「…ライトの解決済み Theme でも…」(`:1020`) (View の入口から)。Compose の入口は `DSLPickerSheetColorTest` の前半 (未指定の 3 色が強調色と下地色に倒れる) | ✅ 一致 |
| 既定の Theme の factory は 3 項目を未指定にする | `KsSettingsViewDefaults` (factory は 3 項目を埋めない) | `KsSettingsViewDefaultsTest`「どちらのセットも選択面の 3 色を未指定にする」(`:119`) | ✅ 一致 |
| Android の Theme の 3 項目 — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: Android の Bridge の Theme の 3 項目の輸送 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| Bridge の Theme の値が native の Theme へ写る | `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeTheme.kt:148`・`:201` | `android/kssettingsview-bridge/src/test/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeThemeTest.kt`「setTheme の選択面の 3 色が Theme の同名の項目へ変換される」(`:140`) | ✅ 一致 |
| null は未指定として写る | 同上 | 同ファイル「setTheme の選択面の 3 色の未指定は Theme 側の未指定になる」(`:159`) | ✅ 一致 |
| Android の Bridge — Side Effects | 宣言は「なし」。DTO から Theme への変換だけ | — | ✅ 一致 |

### 1.3 settings-view-ios-ui

#### Requirement: iOS の PickerCell の選択面のボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しない PickerCell は変更前と同じ色になる | `PickerListViewController.swift:98` / `:99` | `PickerSelectionScreenTests`「選択面_単一選択のCancelへ解決値が反映される」(`:342`)「選択面_複数選択のCancelと確定とタイトルへ解決値が反映される」(`:356`)。どちらも Cell 固有・CellStyle・Theme の 3 つの場合を表で回し、複数選択は完了と選択の印も見る | ✅ 一致 |
| iOS 26 以降で完了の塗りと取消が別の色になる | `PickerListViewController.swift:99`、`Theme.swift:475` | `PickerSelectionScreenTests`「選択面_字の色と確定の色を指定すると取消と完了に効き選択印は強調色のまま」(`:378`、27.0 で塗りの分岐を実行)、iOS DSL / Store の 2 件 | ✅ 一致 |
| iOS 25 以前で字だけの完了に字の色が効く | 同上 | 同テスト (18.6 で文字だけの分岐を実行)、「選択面_完了の色は描き方に応じてThemeの項目を選び分ける」 | ✅ 一致 |
| (deviation `[具体化]`) `UIDesignRequiresCompatibility` を true にしたアプリの iOS 26 は完了を文字だけとして扱う | `Theme.swift:426` / `:443` / `:456` | `PickerSelectionScreenTests`「選択面_完了の描き分け_…」5 件、「選択面_互換の設定はInfoplistの値から読む」「選択面_互換の設定があるiOS26では文字だけの完了に字の色が効く」(`:500`)「選択面_完了の描き分けは実行中のOSとアプリの設定から判定される」。MAUI の公開 doc にも同じ扱いを書いた (`maui/KsSettingsView.Maui/SettingsView.cs:955`・`:977`) | ⚠️ deviation 記録済み |
| (本文) 単一選択は完了を持たない | 変更前と同じ | `PickerSelectionScreenTests`「選択面_単一選択の取消に字の色が効く」(`:434`)、`:342` (`rightBarButtonItem` が無い) | ✅ 一致 |
| iOS の PickerCell — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: iOS のホイール型のツールバーのボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないホイール型は変更前と同じ指定のしかたで描かれる | `EmbeddedPickerToolbar.swift:127` / `:131`。呼び出し元 `ios/Sources/KsSettingsViewUI/NumberPickerCellView.swift:117`、`ios/Sources/KsSettingsViewUI/TimePickerCellView.swift:112`、`ios/Sources/KsSettingsViewUI/DatePickerCellView.swift:196` | `InputCellsTests`「ホイール型_2項目を指定しないとツールバー全体のtintだけが変更前と同じに付く」(`:1742`。3 種の Cell、`todayText` あり/なし、`accentColor` あり/なし) | ✅ 一致 |
| iOS 26 以降で取消と今日に字の色が効く | `EmbeddedPickerToolbar.swift:127` | `InputCellsTests`「ホイール型_字の色を指定すると取消と今日にボタンごとに付く」(`:1761`) | ✅ 一致 |
| iOS 26 以降の完了の塗りに確定の色が効く | `EmbeddedPickerToolbar.swift:131` | `InputCellsTests`「ホイール型_確定の色を指定すると塗りの完了にだけ付く」(`:1779`)「ホイール型_2項目はCell固有のaccentColorより優先する」(`:1794`)「ホイール型_完了の色は描き方に応じて選び分ける」(`:1806`) | ✅ 一致 |
| Theme を変えたあとに開いたホイールは新しい値で描かれる | 各 `render` でツールバーを組み直す。`applyTheme` で全行を組み直す (`KsSettingsViewController.swift:467`) | `InputCellsTests`「ホイール型_Themeを変えたあとに開いたホイールは新しい値で描かれる」(`:1834`)、Store の経路 `InputCellsTests` `:1895`、DSL の経路 `DSLPickerSheetColorTests` `:53` (どちらも NumberPickerCell のツールバーの取消・完了) | ✅ 一致 |
| iOS 25 以前の完了は字の色で描かれる | `EmbeddedPickerToolbar.swift:131` | `InputCellsTests`「ホイール型_完了の色は描き方に応じて選び分ける」(`isFilled = false`)、「ホイール型_2項目はCell固有の…」(18.6 で文字だけの分岐を実行) | ✅ 一致 |
| (本文) picker 本体の `tintColor` は Cell の `accentColor` のまま | 変更していない | 既存の Wheels の tint のテスト (この change は picker 本体に触れていない) | ✅ 一致 |
| iOS のホイール型 — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: iOS のカレンダー型のボタンの色 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| 3 項目を指定しないカレンダー型は変更前と同じ色になる | `DatePickerCalendarSheetController.swift:162` / `:166`、`DatePickerCellView.swift:171` | `InputCellsTests`「カレンダー型_字の色を指定しないと取消と完了はaccentColorで今日はシステム既定」(`:1953`)「カレンダー型_accentColorも無ければ3つのボタンはシステム既定」(`:1965`) | ✅ 一致 |
| カレンダー型の 3 つのボタンに字の色が効く | 同上 | `InputCellsTests`「カレンダー型_字の色は3つのボタンに効きカレンダー本体はaccentColorのまま」(`:1974`) | ✅ 一致 |
| iOS のカレンダー型 — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

#### Requirement: iOS の Theme の 2 項目の同値判定と Bridge の輸送 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| Bridge の Theme の値が native の Theme へ写る | `ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:117` / `:119` / `:164` | `ios/Tests/KsSettingsViewBridgeTests/KsBridgeThemeTests.swift`「setTheme_の選択面の2項目がThemeへ変換される」(`:77`)「setTheme_の選択面の2項目は片方だけを写せる」(`:110`) | ✅ 一致 |
| nil は未指定として写る | 同上 | 同ファイル「setTheme_の選択面の2項目のnilはTheme側の未指定になる」(`:97`) | ✅ 一致 |
| (本文) `==` に含め、`Hashable` にしない。`pickerConfirmButtonTextColor` を持たない | `Theme.swift:283` / `:284`。init と `KsBridgeTheme` に該当の項目が無い | `InputCellsTests`「Themeの選択面の2項目は既定で未指定」(`:1656`)「Themeの選択面の2項目のどれか1つだけ異なると非同値」(`:1662`) | ✅ 一致 |
| iOS の Theme と Bridge — Side Effects | 宣言は「なし」 | — | ✅ 一致 |

### 1.4 maui-bridge

#### Requirement: 選択面の字と確定ボタンの色の輸送 (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| snapshot の値が native の Theme へ写る | `maui/KsSettingsView.Maui/Internals/KsThemeSnapshot.cs:126` / `:129` / `:136`、`maui/KsSettingsView.Maui/Platforms/Android/KsBridgeGateway.cs:534`、`maui/KsSettingsView.Maui/Platforms/iOS/KsBridgeGateway.cs:529`、`maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs:1060` | MAUI `ThemeAndCellStyleTests` `PickerColorsAreCarriedByTheme` (`:361`) / `PickerColorsKeepAlpha` (`:380`)、両 OS の Bridge のテスト (1.2・1.3)。Gateway 以降は tasks 5.2 の検証ホスト (`ui/brief.md`「照合の結果」の MAUI の項) | ✅ 一致 |
| null は未指定として写る | 同上 | MAUI `UnspecifiedPickerColorsAreCarriedAsUnspecified` (`:393`)、両 OS の Bridge の null / nil のテスト | ✅ 一致 |
| 1 つのプロパティの変更が Gateway に渡る | `maui/KsSettingsView.Maui/SettingsView.cs:488` / `:496` / `:504` (`propertyChanged` → `ApplyTheme()`) | MAUI `SinglePickerColorChangeWhileConnectedIsApplied` (`:411`、3 つのプロパティそれぞれ) | ✅ 一致 |
| iOS で Android だけの項目を変えても native の実効の Theme は変わらない | facade は snapshot を更新する。iOS の Gateway はこの項目を写さず、Binding に項目が無い。同じ値の Theme は Store が捨てる (`ios/Sources/KsSettingsViewUI/SettingsRootStore.swift:341`) | MAUI `SinglePickerColorChangeWhileConnectedIsApplied` の `AndroidPickerConfirmButtonTextColor` の場合 (snapshot が変わる)。iOS の見た目が変わらないことは tasks 5.2 の検証ホストで確認済み (`ui/brief.md`「照合の結果」) | ✅ 一致 |
| (SHALL NOT) CellStyle と Cell の輸送に項目を足さない | `KsCellStyleSnapshot` と各 Cell の snapshot に変更なし | MAUI `CellShapeTests` `PickerColorsAreExposedByThemeOnly` (`:441`) | ✅ 一致 |
| 輸送 — Side Effects (snapshot の更新・native の Theme の更新) | 既存の Theme の適用の経路だけを使う | 上の各テスト | ✅ 一致 |

### 1.5 maui-core

#### Requirement: SettingsView の選択面の字と確定ボタンの色 (Theme 段) (ADDED)

| Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| Android で Theme 段の色が選択面に効く | `SettingsView.cs:963` / `:983` / `:997` のプロパティ → snapshot → Android の Gateway → Bridge → native | MAUI `PickerColorsAreCarriedByTheme`、Android の Bridge (1.2)、native の `PickerSelectionSheetTest`「指定した 3 項目が…」と `DSLPickerSheetColorTest`。通しの確認は tasks 5.2 (`ui/verification/maui.png`) | ✅ 一致 |
| iOS 26 以降で Theme 段の色が選択面に効く | 同上 (iOS の Gateway) | MAUI `PickerColorsAreCarriedByTheme`、iOS の Bridge (1.3)、native の `PickerSelectionScreenTests` `:378`。通しの確認は tasks 5.2 | ✅ 一致 |
| iOS 25 以前は完了に字の色が効く | 同上 | 同上 (18.6 の分岐)。通しの確認は tasks 5.2 (iOS 18.6) | ✅ 一致 |
| 指定しない SettingsView は変更前と同じ色になる | 既定 `null` → 未指定 | MAUI `UnspecifiedPickerColorsAreCarriedAsUnspecified`、native の 1.1 の 1 行目 | ✅ 一致 |
| 表示中の変更が次に開く選択面に効く | `propertyChanged` → `ApplyTheme()` | MAUI `SinglePickerColorChangeWhileConnectedIsApplied`、native の 1.1 の「Theme を変えたあとに開いた…」 | ✅ 一致 |
| 指定した色を null に戻すと変更前の色に戻る | 同上 | MAUI `PickerColorResetToNullIsAppliedAsUnspecified` (`:440`)、iOS `InputCellsTests`「ホイール型_Themeを変えたあとに…」(未指定に戻す)、tasks 5.2 | ✅ 一致 |
| 接続前に指定した色は接続したときに届く | 既存の接続時の Theme の配信 | MAUI `PickerColorsAreCarriedByTheme` (指定してから接続する) | ✅ 一致 |
| 外観の変更で AppThemeBinding の値が次に開く選択面に届く | BindableProperty の再評価 → `ApplyTheme()` | MAUI `AppearanceBindingTests` `ReevaluatedPickerAccentTextColorIsDeliveredAsATheme` (`:207`)、tasks 5.2 (ライト→ダーク、ダーク→ライト) | ✅ 一致 |
| Android だけの項目は iOS で無視される | iOS の Gateway と Binding に項目が無い | tasks 5.2 の検証ホスト (`ui/brief.md`「照合の結果」) | ✅ 一致 |
| (本文) 3 つのプロパティの既定は null | `SettingsView.cs:488` / `:496` / `:504` | MAUI `CellShapeTests` (既定値の一覧に 3 つを足した) | ✅ 一致 |
| SettingsView — Side Effects (snapshot の更新・native の Theme の更新) | 既存の Theme のプロパティと同じ経路だけを使う | 上の各テスト | ✅ 一致 |

---

## 2. 追加検査

### 2.1 tasks.md の虚偽チェック

0〜5 はすべて `[x]`。対応表と突き合わせた。

- 1.5 の「「今年」が選択中の年でもあるときに選択中の年の字の色で描かれること」(`tasks.md:21`): `verify-001.md` で ❌ にした項目。今は、配線のテスト (`DateCalendarDialogTest` `:733`)、deviation.md の行、証跡の画像 (`ui/verification/android-calendar-states-light.png`) で扱いが決まっている。テストで観測しない部分は deviation として合意済みなので、虚偽チェックとしない
- 5.1・5.2: `ui/verification/` に `native-light.png`・`native-dark.png`・`android-calendar-states-light.png`・`maui.png` が実在する。`ui/brief.md`「照合の結果」に、照合の対象、変更前との画素比較、MAUI の 4 つの確認の結果が書かれている。tasks 5.2 の手順と期待の 4 項目すべてに対応する記述がある
- それ以外の項目は、対応表の実装とテストで裏付けられた

**虚偽チェックは無い**。

### 2.2 逆流検査

`git diff 848a066..abfd9ca -- kasane/changes/picker-sheet-text-color/` で変わったのは次だけ。

- `tasks.md` — チェックボックスの `[ ]` → `[x]` だけ (本文の行に差分が無いことを、チェックボックス以外の差分の行を抜き出して確認した)
- `ui/brief.md` — 末尾に「照合の結果」を足しただけ (tasks 5.1 の指示。既存の行は変わっていない)
- `deviation.md` — 新しく作った (付随修正 7 行・具体化 1 行・合意 1 行)
- `evidence/` の 2 枚、`ui/verification/` の 4 枚、`review-001.md`・`verify-001.md`・`second-opinion-code-001.md` — 新しく足した

`proposal.md`・`exploration.md`・`specs/` の 5 ファイル・`ui/mock/`・`second-opinion-spec-001.md` は変わっていない。**逆流は無い**。

### 2.3 未記録乖離

- 対応表の ⚠️ は 2 件で、どちらも deviation.md に記録がある (「今年が選択中の年でもあるとき」の合意の行、`UIDesignRequiresCompatibility` の `[具体化]`)
- 対応表に ❌ は無い
- diff にあって Scenario に対応しない変更は、次のとおり deviation.md の `[付随修正]` に記録済み
  - `DatePickerCell.kt` の KDoc
  - `KsWheelViewTest.kt`
  - `maui/KsSettingsView.Maui/DatePickerCell.cs` の doc
  - `CellShapeTests.cs`・`AppearanceBindingTests.cs`
  - `DateCalendarDialog.kt` の配色の組み立ての internal の拡張関数への切り出し (修正の範囲)
  - `DSLPickerSheetColorTest.kt`・`DSLPickerSheetColorTests.swift` (修正の範囲)
- 修正の範囲で既存のテストへ表明を移した変更 (`PickerSelectionSheetTest`・`DateSelectionSheetTest`・`PickerSelectionScreenTests` の既存のテストの拡張、`ThemeTest`・`DateSelectionSheetTest`・`PickerSelectionSheetTest`・`PickerSelectionScreenTests` の重なるテストの削除) は、tasks 1.5・2.5 のテストの範囲の中の整理で、Scenario のテストに含まれる
- `maui/KsSettingsView.Maui/SettingsView.cs` の remarks の追記 (修正の範囲) は、tasks 4.1 が足したプロパティの doc の修正で、範囲の中
- **記録の無い乖離は 0 件**

### 2.4 UI 変更の検査

- `ui/brief.md` に承認済みのモックの記録がある (`mock/picker-text-color.html` を採用、`approved.png`、2026-12-20 オーナー承認)。合意済みの妥協は無い
- 画面での照合 (5.1) と MAUI の検証ホスト (5.2) の証跡と結果がある (2.1)。モックとの違いは文言の言語だけと記録されている
- 修正の範囲の本体の変更 (`DateCalendarDialog.kt`) は、配色の組み立ての移動だけで、渡す色は変わらない (diff で 1 項目ずつ照合した)。撮り直していないことは、照合の証跡の範囲を損なわない
- オーナーの最終確認は「まだ」と記録されている。パッケージの指示により、判定の理由にしない

### 2.5 テストの実行結果

| 対象 | 実行 | 結果 |
|---|---|---|
| iOS 18.6 | この検証で実行。`ios/` で `xcodebuild test -scheme KsSettingsView -destination 'platform=iOS Simulator,id=<ksn-kssettingsview-pickertext-18-6>' -collect-test-diagnostics never` (DerivedData はスクラッチパッド) | 1269 件 (1 件 skip)、失敗 0 件。バンドル集計: UI 848・TestSupport 7・SwiftUI 134・Core 88・Bridge 192 |
| iOS 27.0 | この検証で実行。同じコマンドを `ksn-kssettingsview-pickertext-27-0` で | 1269 件、失敗 0 件。バンドル集計: UI 848・TestSupport 7・SwiftUI 134・Core 88・Bridge 192 |
| iOS 26.0 | 依頼元が 2026-12-20 に実行 | 1269 件、失敗 0 件 |
| MAUI | この検証で実行。`dotnet test maui/KsSettingsView.Maui.Tests/KsSettingsView.Maui.Tests.csproj` | 633 件、失敗 0 件 |
| Android | 依頼元が 2026-12-20 に実行 (`./gradlew` はこの検証では禁止) | debug / release とも 1659 / 1659 件、失敗 0 件 |
| MAUI の net10.0-android のビルド | 依頼元が実行 | 警告 0、エラー 0 |

iOS の件数は `verify-001.md` の 1268 件から 1 件増えた (iOS の重なる 1 件を消し、Store の経路の 1 件と DSL の経路の 1 件を足した)。

---

## 3. 判定

**VALID**

- 全 Requirement・Scenario (Side Effects の行を含む) が「✅ 一致」か「⚠️ deviation 記録済み」
- 虚偽チェックは無い。`verify-001.md` の ❌ 2 件 (「今年が選択中の年でもあるとき」のテストの欠落と、tasks 1.5 の該当項目) は、配線のテストと deviation.md の合意で解消した
- 逆流は無く、この検証で実行したテスト (iOS 18.6・27.0、MAUI) は全件成功した

### 申し送り (判定に影響しない事項)

1. Android の `PickerSelectionSheetTest` の `multiColorCell()` が単一選択の Cell になっている。複数選択の GIVEN は `DSLPickerSheetColorTest` が受け持っているので Scenario の欠落ではないが、直すと複数選択の退行を検出できる (`review-002.md` の Minor)
2. Android のカレンダー型の「開いた時点の配色のまま」のテストの前半の表明は、構造上必ず成り立つ (`review-002.md` の Suggestion)
3. iOS のテストを再実行するときは、18.6 と 26.0 以降の両方で行う (完了の描き分けの両方の分岐を通すため)
