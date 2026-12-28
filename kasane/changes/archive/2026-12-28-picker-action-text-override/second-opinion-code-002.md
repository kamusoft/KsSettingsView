# セカンドオピニオン: picker-action-text-override (code-002)
**相方**: codex / **label**: so-code-picker-action-text-override-002 / **日付**: 2026-12-28 / **対象**: 修正の範囲 `cb07c78..531e864` / 全体の範囲 `2519fef..531e864`
---
# レビュー結果: picker-action-text-override (002 回目)

**日付** 2026-12-28  
**判定** `CHANGES_REQUESTED`  
**対象** `cb07c78..HEAD` を中心に、影響する経路を `2519fef..HEAD` で確認  
**出力先** `kasane/changes/picker-action-text-override/review-002.md`  
**指摘件数** Critical 0 件、Major 0 件、Minor 1 件（修正必須）、Suggestion 0 件

## サマリー

前回の突き合わせで確定・採用した 4 件には、すべて対応が入りました。今回の Android カレンダーの 1 行化は、上書きを指定していない操作にも適用されます。幅が足りないときに OS 標準のラベルの表示が変わるため、1 行化の適用範囲を修正してください。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時）と `kasane/handbook/cross/bridge-doc-comments.md`（両 OS の Bridge の公開プロパティ）
- `kasane/handbook/cross/test-execution.md`（Robolectric の描画、再生成、通知の観測とホスト結果の報告）
- `kasane/handbook/ios/swift6-language-mode-check.md`（`ios/Sources/` の変更）
- `kasane/handbook/maui/integration-host-verification.md`（facade と binding を通じた Native 表示の照合記録）
- `core/ADR-0018`、`core/ADR-0035`、`core/ADR-0038`、`android/ADR-0021`、`maui/ADR-0004`（Store と DSL、日付のロケール、Theme 段、カレンダーの復元、MAUI の命名）

ロードしたスキルは `ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill`。相手リポジトリの拠り所の指定はありません。

## 確認した観点

| 前回の指摘 | 今回の確認結果 |
|---|---|
| Android カレンダーの取消・確定が折り返す | 指定ラベルには `softWrap = false` と `maxLines = 1` が効きます。幅 320dp の回帰テストは Robolectric の Native Graphics モードで、両ラベルのレイアウト結果から行数を確認します。既定ラベルへの波及は下記の指摘事項です。 |
| 指定ラベルを押すテストが閉じ切りの通知を見ていない | 再生成後の確定は、同じ日付の `changed` → `completed` が各 1 回届くことを確認します。取消は、ダイアログが閉じて両通知が届かないことを確認します。 |
| Android の画像で背後の一覧が細い理由が記録されていない | `ui/brief.md:37` に撮影用画面の幅指定が原因だったことと、幅指定後の確認が記録されています。`ui/brief.md:39` には撮影後の 1 行化と、画像を再取得していない理由も記録されています。 |
| iOS の公開 doc に反映時期がなく、行が長い | `ios/Sources/KsSettingsViewUI/Theme.swift:194` に次に開く選択面から効くことが追記され、長い行は分割されています。確定側は同ファイルの `:211` で取消側と同じ扱いを参照しています。 |

- カレンダーを初めて開く経路と再提示する経路の両方で、現在の Theme の値が渡ることを確認しました。今回の修正で閉じる処理、通知、配色への変更はありません。
- 両 OS の Bridge、MAUI Gateway、iOS binding で、文字列と未指定値を運ぶ変更を確認しました。`deviation.md` の iOS ボタン生成の共通化は合意済み差分として扱いました。`proposal.md` と `specs/` に実装期間中の差分はありません。
- ホスト報告では iOS Simulator 27.3 が 1,328 件成功、Android は `testDebugUnitTest` と `testReleaseUnitTest` が各 1,720 件成功、`./gradlew lint` が成功、MAUI 単体テストが 648 件成功、Swift 6 言語モードの一時ビルドがエラー 0 件です。本レビューは静的レビューで、実行結果と画面の照合記録はホスト報告を参照しました。

## 指摘事項

### [🟡 Minor] Android カレンダーの 1 行化が OS 標準ラベルにも適用される

**該当箇所** `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:210`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:389`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:397`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:405`

**問題点** `null` と空文字は OS の文字列に解決されますが、描画時にはすべてのラベルに `softWrap = false` と `maxLines = 1` が適用されます。大きい文字サイズや幅の狭いウィンドウで、「今日」ボタンなどが幅を使い、OS 標準ラベルが以前は折り返していた場合、修正後は 1 行で切れます。片側だけを上書きした場合も、反対側の標準ラベルに同じ変更が及びます。`specs/cell-types-input/spec.md:15`–`:18` は、未指定・空文字の表示を従来どおりに保つことを求めています。追加テストは両側を上書きするため、この差を検出しません。上書きを使わない既存アプリの操作ラベルにも影響するため、修正必須と判断します。

**推奨修正** 取消と確定それぞれで、空文字でない上書きを受け取った場合にだけ 1 行制限を適用してください。`null` と空文字から OS 標準ラベルを表示する場合は、従来の `Text` の折り返し設定を使います。追加した狭幅テストを活用し、片側だけを指定したときに、指定側は 1 行になり、標準ラベル側は従来のレイアウトを保つことを確認してください。

## アクションプラン

1. Android カレンダーの 1 行制限を、上書きされた操作ラベルごとに適用する。
2. 幅制約下の既定表示と片側指定を回帰テストで確認し、ホスト側で Android の Debug・Release テストを再実行する。

## 突き合わせ結果

ホスト側は review-002.md (APPROVED)・verify-002.md (VALID)。

| 指摘 | 出典 | 採否 |
|---|---|---|
| Android のカレンダー型の 1 行の指定が、指定の無い操作の OS の文字にも掛かる | 相方のみ (Minor、修正必須) | 採用。未指定と空文字は表示を変えない決まり (`specs/cell-types-input/spec.md`) に反する。1 行の指定を、指定した文字だけに掛ける。片方だけの指定と空文字のテストを足す |
| 足したテストの待機が、既存のヘルパを使っていない | ホスト側のみ (Minor) | 採用。`awaitMainLooperCondition` と `drainMainLooperForUnchangedCheck` に替える |
| 幅 320dp・文字の拡大率 2.0 で「OK」がほぼ見えない | ホスト側のみ (Suggestion) | 降格。この変更の前からある表示で、文字を指定しなくても起きる。この変更では直さない |

確定 0 件・採用 2 件・降格 1 件・未解決 0 件
