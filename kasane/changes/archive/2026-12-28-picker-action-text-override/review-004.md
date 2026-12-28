# レビュー結果: picker-action-text-override (004 回目)

**日付**: 2026-12-28
**判定**: APPROVED

対象の範囲: 修正の範囲 `5257405..HEAD` (HEAD は faf6618)。全体の範囲は `2519fef..HEAD`

## サマリー

前回の突き合わせで確定した 1 件 (指定の無い操作のテストが、取消の側と `null` を見ていない) は解消した。修正はテスト 1 ファイルと証跡の文書だけで、本体のソースは 5257405 と同じである。Critical / Major / Minor は無い。対応が任意の Suggestion が 1 件ある。

## 前回の指摘の解消

| 指摘 (出典) | 結果 |
|---|---|
| 指定の無い操作のテストが、取消の側と `null` を見ていない (review-003 の Minor、second-opinion-code-003 の Suggestion、確定) | 解消。`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:402` が、確定だけを指定して取消を未指定にした場合を見る。前回は落ちなかった取消の側の改変で落ちる (下の表の 1・2 行目) |

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テストの実行と報告、Robolectric のテストの追加)
- 教訓: `kasane/lessons/code-review.md`・`kasane/lessons/test.md`
- 本体のソースに掛かる規約と決定は、本体が変わっていないので review-003.md までの照合を引き継いだ

ロードしたスキル: maui-native-binding-skill、dotnet-test-skill (どちらも、修正の範囲の Kotlin のテストには当たらない)
相手の拠り所: 節なし

## 実行した確認

| 確認 | 結果 |
|---|---|
| Android `./gradlew test --rerun-tasks` | Debug 1722 件・Release 1722 件成功、失敗 0・スキップ 0 (2 分 33 秒)。前回から各 1 件増え、足したテストの数と合う |
| `scripts/comment-policy-lint.py` | 禁止 0 件 |
| `scripts/local-path-lint.py`・`scripts/identity-lint.py` | 報告なし |
| `DateCalendarDialog.kt` を改変し、カレンダー型のテスト 71 件が落ちるかの確認 (Debug、各 1 回) | 下の表 |

| 改変 | 結果 |
|---|---|
| 取消の判定で `null` を指定とみなす | 「未指定の取消の文字は折り返しの決まりを変えない」が落ちた |
| 取消の判定が確定の指定を見る | 上のテストと「空文字を渡した確定の文字は折り返しの決まりを変えない」が落ちた |
| 確定の判定が取消の指定を見る | 同じ 2 件が落ちた |
| 取消の判定で空文字を指定とみなす | どのテストも落ちなかった (指摘事項を参照) |
| 確定の判定で `null` を指定とみなす | どのテストも落ちなかった (指摘事項を参照) |

改変は控えから戻し、shasum の一致を確認した。戻したあとのカレンダー型のテスト 71 件も成功した。

流していないもの: iOS と MAUI のテスト、Android の lint、端末での確認 (どれも、対象のソースが 5257405 から変わっていない)。

## 確認した観点

- 仕様充足: 足したテストは `specs/cell-types-input/spec.md` の「片方だけ指定すると、もう片方は変わらない」と「指定しないと変更前と同じ文字になる」に沿う
- テストの検出力: 共通の補助関数へまとめたあとも、確定の側の検出力は落ちていない (上の表の 3 行目)
- テストの重複: `DateCalendarDialogTest.kt:196` は決まった文字を、足したテストは描き方 (折り返しと行数) を見ており、同じ確認の書き直しではない
- テストの独立性: 補助関数は、テストごとに 1 回だけ画面を起動する。Theme はテストの前に既定値へ戻るので、ほかのテストの指定が残らない
- テストの置き場と書き方: 同じ対象の既存のクラスにある。Compose のテスト用の rule があるクラスなので、カレンダーの提示後に固まる条件に当たらない。見ているのは描画の結果ではなくレイアウトの入力の値なので、既定の描画モードで空振りしない
- コメント: KDoc は現在の仕様を現在形で書いており、単独で読める。テストの名前と KDoc の対象の範囲が、実際に見ている範囲と合う
- 足場: proposal・exploration・specs は全体の範囲で変更が無い。tasks・deviation・`ui/` は修正の範囲で変更が無い

## 指摘事項

### 🔵 Suggestion 取消の空文字と、確定の未指定は、描き方のテストに無い

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:394`・`:402`
**問題点**: 描き方を見る組み合わせは、確定の空文字と取消の `null` の 2 つである。残る 2 つ (取消の空文字、確定の `null`) は、判定を改変しても落ちない。今の実装は両方の操作が同じ `isNullOrEmpty()` で判定しており正しい。表示される文字は 4 つの組み合わせとも `DateCalendarDialogTest.kt:196` が見ているので、spec の Scenario の欠落ではない。
**推奨修正**: 直さなくてよい。このテストを次に触る機会があれば、残る 2 つの組み合わせも同じ補助関数で確かめる。

## アクションプラン

必須の対応は無い。
