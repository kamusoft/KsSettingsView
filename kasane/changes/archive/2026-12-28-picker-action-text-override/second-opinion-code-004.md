# セカンドオピニオン: picker-action-text-override (code-004)
**相方**: codex / **label**: so-code-picker-action-text-override-004 / **日付**: 2026-12-28 / **対象**: 修正の範囲 `5257405..faf6618` / 全体の範囲 `2519fef..faf6618`
---
# レビュー結果 — picker-action-text-override（004 回目）

**日付** 2026-12-28  
**判定** `APPROVED`  
**出力先** `kasane/changes/picker-action-text-override/review-004.md`  
**対象** `5257405..faf6618` を中心に、関連する本体の経路を `2519fef..faf6618` で確認  
**指摘件数** Critical 0 件、Major 0 件、Minor 0 件、Suggestion 0 件

## サマリー

`second-opinion-code-003.md` の「突き合わせ結果」で確定した 1 件は解消しています。確定だけを指定したとき、未指定の取消に OS の文言と既定の折り返し設定が適用されることを、実際に開いたカレンダーのテキストノードで検証しています。既存の空文字の確定ケースも維持されています。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時）、`kasane/handbook/cross/test-execution.md`（Robolectric の描画テスト、片付け、実行結果の報告）
- 全体差分の関連経路では `kasane/handbook/cross/bridge-doc-comments.md`（Bridge の公開プロパティ）、`kasane/handbook/ios/swift6-language-mode-check.md`（iOS ソース）、`kasane/handbook/maui/integration-host-verification.md`（C# から Native 表示までの疎通記録）
- 関連する設計判断は `android/ADR-0021`（カレンダー再提示）、`core/ADR-0035`（日付・時刻のロケール）、`core/ADR-0038`（選択面のスタイルを Theme に置く前例）、`maui/ADR-0004`（MAUI 公開 API）

ロードしたスキルは `ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill`。相手リポジトリの拠り所は指定なし。

## 確認した観点

- **前回指摘の解消** `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:402` で確定だけを指定し、取消の `null` を通しています。共有ヘルパーは OS の取消文言で描画ノードを取得し、`softWrap = true` と `maxLines = Int.MAX_VALUE` を検証します（同ファイル `:409`）。取消を常に 1 行扱いにする回帰は、この表明で検出できます。
- **既存ケースとテストの独立性** 同ファイル `:394` の空文字の確定ケースも、OS の OK ラベルに対する両方の表明を維持しています。両ケースは既存の行タップ・Compose テスト基盤を使い、各テストの前にホスト設定を初期化し、終了時に Activity を閉じます。
- **仕様と変更範囲** `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:389` と `:397` は操作ごとに指定の有無を判定しています。初回表示と再提示は同じ描画処理を通ります。今回のコード差分はテストのみで、`proposal.md` と `specs/` に変更はありません。iOS のボタン生成の共通化は `deviation.md` の合意済み差分として扱いました。
- **実行結果** ホスト報告では iOS Simulator 27.3 で 1,328 件、Android の `testDebugUnitTest` と `testReleaseUnitTest` で各 1,721 件、MAUI 単体テストで 648 件が成功しています。Android の `./gradlew lint` は成功し、Swift 6 言語モードの一時ビルドはエラー 0 件です。本レビューは静的確認で、実行結果はホスト報告に基づきます。

## 指摘事項

なし。

## アクションプラン

承認。追加修正は不要です。

## 突き合わせ結果

ホスト側は review-004.md (APPROVED)・verify-004.md (VALID)。

| 指摘 | 出典 | 採否 |
|---|---|---|
| 折り返しのテストに、取消の空文字と確定の `null` の組み合わせが無い | ホスト側のみ (Suggestion) | 降格。両方の操作は同じ式で判定しており、表示される文字は 4 つの組み合わせとも既存のテストが見ている |

確定 0 件・採用 0 件・降格 1 件・未解決 0 件
