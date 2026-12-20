# 検証結果: cell-title-multiline (002 回目)

**日付**: 2026-12-21
**判定**: VALID (❌ 0 件)

検証の範囲: `d0ae26f..c2f18c5` (中心は `0b5a6d5..c2f18c5`)。テストの実行結果は `review-002.md` の「テストの実行」。

## 表の略記

| 略記 | ファイル |
|---|---|
| iOS 行 | `ios/Sources/KsSettingsViewUI/KsListCellBase.swift` |
| iOS 共通 | `ios/Sources/KsSettingsViewUI/CellBaseLayout.swift` |
| iOS 計算 | `ios/Sources/KsSettingsViewUI/MainRowWidthSplit.swift` |
| And 行 | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/MainRowLayout.kt` |
| And 共通 | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellBaseLayout.kt` |
| iOS 値 | `ios/Sources/KsSettingsViewUI/WrappedValueLabel.swift` |
| And 値 | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/WrappedValueTextView.kt` |
| iT | `ios/Tests/KsSettingsViewUITests/TitleWrappingTests.swift` |
| iE | `ios/Tests/KsSettingsViewUITests/EffectiveStyleResolutionTests.swift` |
| aT | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/TitleWrappingTest.kt` |
| aTheme | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeTest.kt` |
| mT | `maui/KsSettingsView.Maui.Tests/ThemeAndCellStyleTests.cs` |

## 対応表: settings-view-ios-ui

| Requirement / Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| **折り返しの指定** / 既定の Theme は折り返しを指定しない | `ios/Sources/KsSettingsViewUI/Theme.swift:144`・`:221` | iE `test_cellTitleWrapRatio_既定は未指定` | ✅ 一致 |
| 比率だけが違う Theme は等しくない | `ios/Sources/KsSettingsViewUI/Theme.swift:301` | iE `test_cellTitleWrapRatio_だけが違うThemeは等しくない` | ✅ 一致 |
| 非有限値は未指定と同じに描かれる | `ios/Sources/KsSettingsViewUI/EffectiveStyle.swift:290`、`ios/Sources/KsSettingsViewUI/Theme.swift:301`・`:314` | iT:29、iE `test_cellTitleWrapRatio_NaNどうしのThemeは等しい`、`ios/Tests/KsSettingsViewUITests/SettingsRootStoreTests.swift` `test_applyTheme_比率がNaNの同じthemeを適用し直しても通知しない` | ✅ 一致 (前回の ❌ は解消) |
| 0 と 1 を指定しても title と値のどちらも消えない | `ios/Sources/KsSettingsViewUI/EffectiveStyle.swift:292` | iT:275 (期待値: 分ける幅の 0.1 / 0.9) | ✅ 一致 |
| 折り返しの指定 — Side Effects (なし) | 値の保持と解決だけ | — | ✅ 一致 |
| **比率を指定しない行の維持** / 長い title は 1 行で末尾が省略される | iOS 共通:137-144、iOS 行:342 | iT:29、既存の `CellRowWidthAllocationTests` (変更なし) | ✅ 一致 |
| 指定を外すと元の描画に戻る | iOS 行:325 | iT:446 | ✅ 一致 |
| 比率を指定しない行の維持 — Side Effects (現在の `Theme`: 更新) | 既存の `applyTheme` の経路のまま | — | ✅ 一致 |
| **値のない行** / スイッチの行の長い title が折り返す | iOS 行:351 (`.none`) | iT:61 | ✅ 一致 |
| 値のない行の折り返す位置は比率で変わらない | 同上 | iT:77 | ✅ 一致 |
| ボタンの行の長い title が折り返す | 同上、`ios/Sources/KsSettingsViewUI/ButtonCellView.swift:57` | iT:123 (描いた画像で各行の余白を測る) | ✅ 一致 |
| description のある行では title の下に description が続く | iOS 行:351 | iT:137 | ✅ 一致 |
| 値のない行 — Side Effects (なし) | 行の表示だけ | — | ✅ 一致 |
| **title と valueText の分け方** / 1 行に並ぶ行は比率を使わない | iOS 計算:35 | iT:164 | ✅ 一致 |
| どちらも長い行は比率で分けて折り返す | iOS 計算:41 | iT:187・207 (期待値: 0.7 と 0.3) | ✅ 一致 |
| 値が短い行では余った幅を title が使う | iOS 計算:38 | iT:245 | ✅ 一致 |
| title が短い行では余った幅を値が使う | iOS 計算:37 | iT:260 | ✅ 一致 |
| 改行を含む title は幅に余裕があっても行を分ける | iOS 行:351 (`.natural`) | iT:294 | ✅ 一致 |
| 空文字の値の行は値のない行として折り返す | iOS 共通:138 | iT:152 | ✅ 一致 |
| Picker 系の Cell の自動の値も同じに分かれる | iOS 共通:138 | iT:309 | ✅ 一致 |
| 値を持つスイッチの行は値のある行として分かれる | iOS 行:443 (アクセサリを除いた幅) | iT:329 | ✅ 一致 |
| `valueText` の各行のそろえ方 (Scenario なし) | iOS 行:380・435、iOS 値:17 | iT:207・218・229 | ⚠️ deviation 記録済み (1 行目) |
| title と valueText の分け方 — Side Effects (なし) | 行の表示だけ | — | ✅ 一致 |
| **入力欄の行** / 長い title の入力欄の行で入力欄の幅が残る | iOS 行:351 (`.field`) | iT:360 (期待値: 0.7 と 0.3) | ✅ 一致 |
| 入力しても title の折り返しは変わらない | 同上 | iT:386 | ✅ 一致 |
| 入力欄の行 — Side Effects (なし) | 行の表示だけ | — | ✅ 一致 |
| **高さの追随** / 表示中に文字を大きくすると行が伸びる | iOS 行:475・543 | iT:422 | ✅ 一致 |
| 表示中の行の値が変わると幅と高さが合い直す | 同上 | iT:482 | ✅ 一致 |
| 表示中に幅が変わると折り返しと高さが合い直す | iOS 行:404・532 | iT:544・573 | ✅ 一致 |
| 再利用された行に前の折り返しが残らない | iOS 行:558 | iT:609・667 | ✅ 一致 |
| 固定の高さの行は折り返しても伸びない | iOS 行:543 | iT:687 | ✅ 一致 |
| 高さの追随 — Side Effects (現在の `Theme`: 更新) | 既存の `applyTheme` の経路のまま | — | ✅ 一致 |
| **Bridge の輸送** / Bridge の Theme の値が native の Theme へ写る | `ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:162` | `ios/Tests/KsSettingsViewBridgeTests/KsBridgeThemeTests.swift` `test_setTheme_のcellTitleWrapRatioがThemeへ変換される` | ✅ 一致 |
| nil は未指定として写る | 同上 | 同 `test_setTheme_のcellTitleWrapRatioのnilはTheme側の未指定になる` | ✅ 一致 |
| Bridge の輸送 — Side Effects (なし) | 値の変換だけ | — | ✅ 一致 |

## 対応表: settings-view-android-ui

| Requirement / Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| **折り返しの指定** / 既定の Theme は折り返しを指定しない | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt:166` | aTheme `title の折り返しの比率は既定で未指定で 渡した値をそのまま保持する` | ✅ 一致 |
| 比率だけが違う Theme は等しくない | 同上 (data class) | aTheme `title の折り返しの比率だけが違う Theme は等しくない` | ✅ 一致 |
| 非有限値は未指定と同じに描かれる | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt:414` | aT:83 | ✅ 一致 |
| 0 と 1 を指定しても title と値のどちらも消えない | 同上 | aT:359 (期待値: 分ける幅の 0.1 / 0.9) | ✅ 一致 |
| 折り返しの指定 — Side Effects (なし) | 値の保持と解決だけ | — | ✅ 一致 |
| **比率を指定しない行の維持** / 長い title は 1 行で末尾が省略される | And 行:52-56 | aT:83、既存の `CellRowWidthAllocationTest` (変更なし) | ✅ 一致 |
| 指定を外すと元の描画に戻る | And 行:34-41、And 共通:526 | aT:557 (描いた画像も比べる) | ✅ 一致 |
| 比率を指定しない行の維持 — Side Effects (現在の `Theme`: 更新) | 既存の適用の経路のまま | — | ✅ 一致 |
| **値のない行** / スイッチの行の長い title が折り返す | And 共通:526・627 | aT:118 | ✅ 一致 |
| 値のない行の折り返す位置は比率で変わらない | And 行:83 | aT:131 | ✅ 一致 |
| ボタンの行の長い title が折り返す | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/ButtonCellViewHolder.kt:140` | aT:172 | ✅ 一致 |
| description のある行では title の下に description が続く | And 共通:607 | aT:184 | ✅ 一致 |
| 値のない行 — Side Effects (なし) | 行の表示だけ | — | ✅ 一致 |
| **title と valueText の分け方** / 1 行に並ぶ行は比率を使わない | And 行:81 (`Natural`) | aT:214・238 | ✅ 一致 |
| どちらも長い行は比率で分けて折り返す | And 行:81 | aT:254 (期待値: 0.7) | ✅ 一致 |
| 値が短い行では余った幅を title が使う | 同上 | aT:335 | ✅ 一致 |
| title が短い行では余った幅を値が使う | 同上 | aT:347 | ✅ 一致 |
| 改行を含む title は幅に余裕があっても行を分ける | And 行:51・127 | aT:373 | ✅ 一致 |
| 空文字の値の行は値のない行として折り返す | And 共通:610 | aT:200 | ✅ 一致 |
| Picker 系の Cell の自動の値も同じに分かれる | And 行:81 | aT:396 | ✅ 一致 |
| 値を持つスイッチの行は値のある行として分かれる | And 行:81 | aT:415 | ✅ 一致 |
| `valueText` の各行のそろえ方 (Scenario なし) | And 共通:535、And 値:31 | aT:272・282・292・306 | ⚠️ deviation 記録済み (1 行目) |
| title と valueText の分け方 — Side Effects (なし) | 行の表示だけ | — | ✅ 一致 |
| **入力欄の行** / 長い title の入力欄の行で入力欄の幅が残る | And 行:81 (入力欄の側) | aT:458 (期待値: 0.7 と 0.3) | ✅ 一致 |
| 入力しても title の折り返しは変わらない | 同上 | aT:478 | ✅ 一致 |
| 複数行の入力の設定は折り返しを指定しても変わらない | 入力欄の設定に触れない | aT:501 | ✅ 一致 |
| 入力欄の行 — Side Effects (なし) | 行の表示だけ | — | ✅ 一致 |
| **高さの追随** / 表示中に文字を大きくすると行が伸びる | And 行:51 | aT:530 | ✅ 一致 |
| 表示中の行の値が変わると幅と高さが合い直す | And 行:51 | aT:590・610 | ✅ 一致 |
| 表示中に幅が変わると折り返しと高さが合い直す | And 行:51 | aT:641 | ✅ 一致 |
| 再利用された行に前の折り返しが残らない | And 共通:607・627 | aT:693 | ✅ 一致 |
| 固定の高さの行は折り返しても伸びない | 既存の高さの適用のまま | aT:746 (隣の行の画素で確認) | ✅ 一致 |
| 高さの追随 — Side Effects (現在の `Theme`: 更新) | 既存の適用の経路のまま | — | ✅ 一致 |
| **Bridge の輸送** / Bridge の Theme の値が native の Theme へ写る | `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeTheme.kt:207` | `android/kssettingsview-bridge/src/test/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeThemeTest.kt` `setTheme の cellTitleWrapRatio が Theme へ変換される` | ✅ 一致 |
| null は未指定として写る | 同上 | 同 `setTheme の cellTitleWrapRatio 未指定は Theme 側の未指定になる` | ✅ 一致 |
| Bridge の輸送 — Side Effects (なし) | 値の変換だけ | — | ✅ 一致 |

## 対応表: maui-bridge / maui-core

facade のテストは Gateway の手前までを見る。そこから native の画面までは、`ui/verification/maui-*.png` の画像で照合した。

| Requirement / Scenario | 実装 | テスト | 状態 |
|---|---|---|---|
| **輸送** / snapshot の値が native の Theme へ写る | `maui/KsSettingsView.Maui/Platforms/iOS/KsBridgeGateway.cs:522`、`maui/KsSettingsView.Maui/Platforms/Android/KsBridgeGateway.cs:527`、`maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs:1024` | mT `CellTitleWrapRatioIsCarriedByThemeAsIs`、両 OS の Bridge のテスト、画像 `maui-{ios,android}-2-ratio-0.7.png` | ✅ 一致 |
| null は未指定として写る | 同上 | mT `UnspecifiedCellTitleWrapRatioIsCarriedAsUnspecified`、両 OS の Bridge のテスト | ✅ 一致 |
| 輸送 — Side Effects (snapshot・native の `Theme`: 更新) | 既存の `ApplyTheme` の経路のまま | — | ✅ 一致 |
| **Theme 段のプロパティ** / 指定すると長い title が折り返す | `maui/KsSettingsView.Maui/SettingsView.cs:940`・`:1278` | 画像 `maui-{ios,android}-2-ratio-0.7.png` | ✅ 一致 |
| 指定しない SettingsView は変更前と同じに描かれる | 同上 | mT `UnspecifiedCellTitleWrapRatioIsCarriedAsUnspecified`、画像 `maui-{ios,android}-1-none.png` | ✅ 一致 |
| 表示中の変更がその場で届く | `maui/KsSettingsView.Maui/SettingsView.cs:452` | mT `CellTitleWrapRatioChangesWhileConnectedAreApplied`、画像 `maui-{ios,android}-{2,3,4}-*.png` | ✅ 一致 |
| 接続前に指定した値は接続したときに届く | 同上 | mT `CellTitleWrapRatioIsCarriedByThemeAsIs` | ✅ 一致 |
| Theme 段のプロパティ — Side Effects (snapshot・native の `Theme`: 更新) | 既存の `ApplyTheme` の経路のまま | — | ✅ 一致 |

## 前回の ❌ の確認

**iOS: 非有限値は未指定と同じに描かれる** — 解消。親の View が `store` を監視する Store 方式の画面で NaN を指定しても、body の評価は 2 回で止まった (0.7 と ∞ も 2 回)。`Theme` の比較を元に戻すと、足されたテスト 2 件が落ちる。

## 判定に含めなかった点

どちらも Scenario の THEN は満たしており、`review-002.md` の Minor に書いた。

- iOS の 1 行に並ぶ行は、値の位置が指定しないときと最大 1 画素ずれる。値の末尾に空白があると、その幅の分だけずれる
- 画面と逆向きに書く値を折り返したときの行のそろう側が、iOS と Android で違う。`deviation.md` の「行の始まり」は、画面の向きと文字の向きのどちらで決めるかを書いていない

## 追加検査

- [x] tasks.md: 全タスクがチェック済みで、虚偽チェックは無い。6.1 の件数 (iOS 1311・Android 1703 / 1703・MAUI 643) は、この検証で実行した件数と一致。5.3 と 5.4 の結果は `ui/brief.md` に記録された
- [x] 逆流検査: 範囲内で proposal・specs・exploration・モックの変更なし
- [x] 未記録乖離: なし
- [x] Side Effects: 列挙に収まらない状態変更なし
- [x] 付随修正: 記録なし。Scenario に対応しない変更も見当たらない
- [x] UI: `ui/brief.md` に承認モックの記録と、承認の後の変更 (値の行のそろえ方) の記録あり。オーナーの最終承認と画像の撮り直しは別に進む前提で、判定に含めない
- [x] Scenario の無い規定: `CustomCell` は対象外のまま。`CellStyle` と各 Cell に項目は足されていない
- [x] テスト: 全件成功 (iOS 1311、Android debug 1703 / release 1703、MAUI 643。失敗 0)
