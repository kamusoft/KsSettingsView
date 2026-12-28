# セカンドオピニオン: picker-action-text-override (code-001)
**相方**: codex / **label**: so-code-picker-action-text-override-001 / **日付**: 2026-12-28 / **対象**: `2519fef..cb07c78`
---
# レビュー結果: picker-action-text-override (001 回目)

**日付** 2026-12-28  
**判定** `CHANGES_REQUESTED`  
**対象** `2519fef..cb07c78`  
**出力先** `kasane/changes/picker-action-text-override/review-001.md`  
**指摘件数** Critical 0 件、Major 1 件、Minor 1 件、Suggestion 0 件

## サマリー

Android のカレンダー型では、指定した取消・確定ラベルが幅制約で折り返され得るため、1 行表示の仕様を満たしていません。Theme から各選択面への値の伝達、iOS の標準記号と読み上げ名の扱い、MAUI の nullable プロパティから両 OS の Bridge への輸送をコード上で確認しました。

## 照合した規約

- **ソースコメント規約**（常時）と **Bridge の doc コメント**（両 OS の Bridge DTO の公開メンバー追加）
- **テスト実行規約**（Robolectric のカレンダー再提示テスト、非同期反映の待機、ホスト報告の扱い）
- **公開識別子**（Theme と MAUI facade のプロパティ追加）
- **iOS source の Swift 6 言語モード適合確認**（`ios/Sources/` の変更）
- **MAUI 検証ホストの実行規約**（binding と facade を通じた Native 表示の照合記録）

ロードしたスキルは `ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill`。相手リポジトリの拠り所の指定はありません。

## 確認した観点

- デルタスペック、タスク、実装 diff を照合。`proposal.md` と `specs/` に変更はなく、iOS のボタン生成の共通化は `deviation.md` の合意済み差分として扱いました。
- Theme の既定値と値の比較、未指定・空文字・片側指定の分岐、単一選択での確定操作の扱い、Store と DSL からの更新、Android の再提示経路を確認しました。
- 両 OS の Bridge 変換、iOS binding のセレクターと null 許容、MAUI の接続前後の snapshot 更新、Cell と CellStyle の公開面を確認しました。
- ホスト報告では iOS Simulator 27.3 が 1,328 件成功、Android は Debug・Release 各 1,719 件成功および lint 成功、MAUI は 648 件成功、Swift 6 一時ビルドはエラー 0 件です。レビューは静的に実施し、画面とアクセシビリティの実行結果は `ui/brief.md` の記録を参照しました。

## 指摘事項

### [🟠 Major] Android のカレンダー型で取消・確定ラベルが複数行になる

**該当箇所** `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:389`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:397`

**問題点** `ActionRow` の取消と確定は、Compose の `Text` に行数の上限を設定せず、アプリから渡された文字を描画します。幅の狭い画面や大きい文字サイズで残り幅が減ると、ラベルが折り返され、操作行が高くなります。`specs/cell-types-input/spec.md:18` は幅が足りない場合の全文表示を保証対象外としていますが、操作ラベルの表示は 1 行と定めています。既存の文字列やノードの存在を確認するテストでは、この折り返しを検出できません。

**推奨修正** 取消・確定の `Text` に `maxLines = 1` を指定し、既存の `Row` の幅配分を使って表示してください。狭い幅か大きい文字サイズで、指定したラベルが 1 行に収まることを行数または描画結果で確認してください。

### [🟡 Minor] 指定ラベルを押すテストで閉じ切り通知を観測していない

**該当箇所** `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:334`、`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:351`

**問題点** 追加テストは指定ラベルを実際に押しますが、登録するのは `onValueChanged` だけです。`specs/cell-types-input/spec.md` の「指定した文字の操作も同じ動作をする」では、取消時に両通知が発火せず、確定時は値通知と閉じ切り通知が従来どおりの順序と回数で届くことを求めています。同ファイルの既存テストは通知順序を検証していますが、ダイアログのメソッドを直接呼ぶため、指定ラベルを押す経路での通知契約は観測できていません。

**推奨修正** 既存の `recordingCell(events)` を指定ラベルのクリックテストでも使い、確定時に `changed` → `completed` が同じ日付で各 1 回届くこと、取消時に両方とも届かないことを確かめてください。

## アクションプラン

1. Android のカレンダー型で取消・確定ラベルを 1 行に制限し、幅制約下の描画を確認する。
2. 指定ラベルのクリックテストに閉じ切り通知の検証を追加し、ホスト側で Android の関連テストを再実行する。

## 突き合わせ結果

ホスト側は review-001.md (APPROVED)・verify-001.md (VALID)。

| 指摘 | 出典 | 採否 |
|---|---|---|
| Android のカレンダー型の取消と確定の文字に、1 行に保つ指定が無い | 双方 (相方 Major、ホスト側 Suggestion) | 確定。幅 320dp で長い文字を渡すと折り返すことをテストで再現した。2 つの文字を折り返さない 1 行の表示にし、同じテストを足す |
| 指定した文字を押すテストが、閉じ切りの通知を見ていない | 相方のみ | 採用。Scenario「指定した文字の操作も同じ動作をする」が求める順序と回数を、2 つのテストで観測する |
| Android の画像の一覧が細い理由が照合記録に無い | ホスト側のみ (Minor) | 採用。原因を確かめて ui/brief.md に書いた |
| iOS の doc に「次に開いた選択面から効く」が無い・長い行 | ホスト側のみ (Suggestion) | 採用 |

確定 1 件・採用 3 件・降格 0 件・未解決 0 件
