# セカンドオピニオン: picker-action-text-override (code-003)
**相方**: codex / **label**: so-code-picker-action-text-override-003 / **日付**: 2026-12-28 / **対象**: 修正の範囲 `531e864..5257405` / 全体の範囲 `2519fef..5257405`
---
# レビュー結果: picker-action-text-override (003 回目)

**日付** 2026-12-28  
**判定** `APPROVED`  
**対象** `531e864..5257405` を中心に、影響する経路を `2519fef..5257405` で確認  
**出力先** `kasane/changes/picker-action-text-override/review-003.md`  
**指摘件数** Critical 0 件、Major 0 件、Minor 0 件、Suggestion 1 件

## サマリー

`second-opinion-code-002.md` の突き合わせで採用された 2 件は、いずれも解消しました。Android のカレンダーでは、取消・確定それぞれに空でない文字を指定した場合にだけ 1 行制限がかかります。回帰テストの対象を広げる任意の提案が 1 件あります。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時）、`bridge-doc-comments.md`（両 OS の Bridge の公開プロパティ）、`diagnostic-message-language.md`（本体の診断文言）
- `kasane/handbook/cross/test-execution.md` と `cross/ADR-0027`（Robolectric の描画、通知を観測する待機、テスト結果の報告）
- `kasane/handbook/ios/swift6-language-mode-check.md`（iOS ソースの変更）、`kasane/handbook/maui/integration-host-verification.md`（C# から Native 表示までの疎通記録）
- `core/ADR-0035`、`core/ADR-0038`、`android/ADR-0021`、`maui/ADR-0004`（ロケール、Theme、カレンダー再提示、MAUI 公開 API の命名）

ロードしたスキルは `ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill`。相手リポジトリの拠り所は指定なし。

## 確認した観点

| 前回の突き合わせ | 今回の確認結果 |
|---|---|
| OS 標準ラベルにも 1 行制限がかかる | 解消。`DateCalendarDialog.kt:389` と `:397` で操作ごとに指定の有無を判定し、`:412` と `:413` で `null`・空文字の場合は Compose `Text` の既定の折り返し設定を使います。空白だけの文字は仕様どおり指定として扱います。 |
| 通知テストが既存の待機ヘルパーを使っていない | 解消。`DateCalendarRecreationTest.kt:345` で通知 2 件を待ち、`:346` で余分な通知を観測できるよう上限付きでキューを進めます。続く表明は `changed` → `completed` が各 1 回届くことを確認します。取消は `:366` の上限付き処理のあと、閉じたことと通知がないことを確認します。 |
| 幅 320dp・文字拡大率 2.0 で「OK」がほぼ見えない | 突き合わせで対象外とした既存の表示制約。操作行の幅配分は今回の修正範囲に含まれません。 |

- 初回表示は行に適用された Theme、再提示は再生成後の `KsSettingsView` が持つ Theme から、取消・確定の値を受け取ります。両経路が同じ `ActionLabel` を使うことを確認しました。
- 狭幅の既存テストは Native Graphics モードで指定ラベルの行数を検証します。追加テストは実際のテキストノードからレイアウト入力を取得し、取消だけを指定したとき、空文字を渡した確定側に OS の文言と既定の折り返し設定が適用されることを検証します。
- `proposal.md` と `specs/` に実装期間中の差分はありません。iOS のボタン生成の共通化は `deviation.md` に記録された合意済み差分として扱いました。iOS と MAUI の輸送経路は全体差分で確認し、画面の確認は `ui/brief.md` の記録を参照しました。
- ホスト報告は、iOS Simulator 27.3 で 1,328 件成功、Android `testDebugUnitTest`・`testReleaseUnitTest` 各 1,721 件成功、`./gradlew lint` 成功、MAUI 単体テスト 648 件成功、Swift 6 言語モードの一時ビルドはエラー 0 件です。本レビューは静的確認で、実行結果はホスト報告に基づきます。

## 指摘事項

### [🔵 Suggestion] 未指定の取消側も折り返し設定の回帰テストで確認する

**該当箇所** `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:396`

**問題点** このテストは、取消に文字を指定し、確定に空文字を渡す組み合わせを検証しています。既存の `DateCalendarDialogTest.kt:196` は `null` と空文字の両方で OS の文字列に解決されることを確認していますが、描画時の折り返し設定までは観測しません。たとえば、取消側の判定が将来 `null` を指定ありとして扱うように変わると、現在のテストでは検出できません。

**推奨修正** 同じ回帰テストに、確定だけを指定して取消を `null` にするケースを加え、OS の取消ラベルの `softWrap` と `maxLines` も確認してください。

## アクションプラン

承認。追加のテストケースは任意です。

## 突き合わせ結果

ホスト側は review-003.md (APPROVED)・verify-003.md (VALID)。

| 指摘 | 出典 | 採否 |
|---|---|---|
| 指定の無い操作のテストが、取消の側と `null` を見ていない | 双方 (ホスト側 Minor、相方 Suggestion) | 確定。確定だけを指定して取消を未指定にするテストを足す。本体は変えない |

確定 1 件・採用 0 件・降格 0 件・未解決 0 件
