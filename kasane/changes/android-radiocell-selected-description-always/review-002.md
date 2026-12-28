# レビュー結果: android-radiocell-selected-description-always (002 回目)

**日付**: 2026-12-28
**判定**: APPROVED

## サマリー

前回の指摘 1 (`CheckboxCell` と `SimpleCheckCell` の状態の知らせがテストで守られていない) は解消した。前回挙げた 3 か所をそれぞれ消すと、足したテストが落ちる。
修正はテスト 1 件の追加だけで、本体のコードは変わっていない。新しい指摘は無い。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テストの実行と報告、Robolectric のテストの追加)
- core・android の handbook の index は無い

ロードしたスキル: ksn-review (実装スキルの追加はなし)
相手の拠り所: 節なし

## 確認した観点

見た範囲は、修正のコミットと、足したテストが確かめる本体の処理 (3 種の ViewHolder と共通の部品)。前回のレビューが見たほかの箇所は見直していない。

**前回の指摘の解消**

足したテストは `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/BasicCellsTest.kt:1514`。3 種それぞれで、タップと値の更新で行が 1 回だけ知らせること、値が同じ更新では知らせないことを確かめる。

本体を 1 か所ずつ変えて `BasicCellsTest` (85 件) を流し、落ちるかを確かめた。改変なしでは 85 件とも成功する。

| 改変 | 足したテストの結果 |
|---|---|
| `CheckboxCell` の値の更新の知らせを消す (`CheckboxCellViewHolder.kt:50`) | 落ちる (値の更新の表明) |
| `CheckboxCell` のタップの知らせを消す (`CheckboxCellViewHolder.kt:64`) | 落ちる (タップの表明) |
| `SimpleCheckCell` の知らせを消す (`SimpleCheckCellViewHolder.kt:61`) | 落ちる (タップの表明) |
| `RadioCell` の知らせを消す (`RadioCellViewHolder.kt:63`) | 落ちる (タップの表明。一覧に載せた既存のテストも落ちる) |
| `CheckboxCell` で、値が変わらないときも知らせる | 落ちる (値が同じ更新の表明) |
| `SimpleCheckCell` で、値が変わらないときも知らせる | 落ちる (値が同じ更新の表明) |
| `CheckboxCell` のタップで 2 回知らせる | 落ちる (タップの表明) |

改変した 3 ファイルは書き戻し、shasum が改変の前と一致した。

**修正が持ち込んだ問題**

- 重なり: 同じファイルの `RadioCell` のテストは、Store からの更新で選択が移る経路を確かめる。足したテストは行 1 つのタップと再 bind を確かめるので、同じ確認のくり返しではない
- 置き場: 同じ対象の既存のテストのファイルにあり、既存の `checkableRows()` と `StateChangeRecordingParent` を使っている
- 待ち: 確かめる処理はその場で終わるので、待ちが無くてよい
- コメント: 足したコメントは無い。`comment-policy-lint.py` は禁止 0 件

**仕様充足**

- `exploration.md` は実装の開始から変わっていない。`deviation.md` は修正のコミットで変わっていない
- 決定事項の「状態の変化を読み上げへ知らせる」は、タップ・値の更新・ほかの `RadioCell` の選択のどれもテストで守られている

**実行したテスト**

| 実行 | 件数 | 結果 | 所要時間 |
|---|---|---|---|
| `test --rerun-tasks` | 3,444 件 (本体 1,523 × 2、bridge 199 × 2) | 失敗 0・エラー 0・スキップ 0 | 2 分 36 秒 |

件数は前回の 3,442 件から、足した 1 件の debug と release の分だけ増えた。本体のコードが前回から変わっていないので、`lint` は流していない。

## 指摘事項

なし

## アクションプラン

なし
