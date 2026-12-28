# レビュー結果: android-content-update-lost-on-successive-submit (1 回目)

**日付**: 2026-12-28
**判定**: APPROVED

## サマリー

決定事項の 5 点 (未通知の id をためて最後の commit でまとめて通知する・commit を待つ処理の再開より前に済ませる・ためるのは表示中の Cell だけ・消えて同じ id で戻った行へも通知する・指定の 2 クラスで確かめる) は、どれも実装されている。それぞれを壊す改変でテストが落ちることも実測した。直すべき指摘は無く、Suggestion が 1 件ある。別に、この change の前からある不具合を 1 件見つけた (「スコープ外の発見」)。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テストの実行と報告・Robolectric のテストを書く)
- `kasane/handbook/cross/runtime-behavior-verification.md` (タイミングが絡む不具合の修正の完了判定)
- 決定と概念: `android/ADR-0012`・`android/ADR-0001`・`core/ADR-0010`・`kasane/concepts/core/architecture/display-state-synchronization.md`
- 教訓: `kasane/lessons/code-review.md` の L-001 (改変して検出力を実測する)

ロードしたスキル: ksn-review のみ (config の code-review の追加スキルは無し)
相手の拠り所: 節なし

## 確認した観点

**テストの実行**

- `./gradlew test --rerun-tasks`: 3430 tests / 0 failures (skipped 0)。`evidence/test-results.txt` の件数と一致
- `./gradlew :kssettingsview:lint`: BUILD SUCCESSFUL (大半のタスクは up-to-date。全モジュールの lint は流し直していない)
- `scripts/comment-policy-lint.py`: 禁止 0 件

**検出力の実測** (`ContentUpdatePayloadTest` と `FullUpdateContentSyncTest` の 40 件。改変は書き戻し、shasum の一致を確認した)

| `KsSettingsListAdapter.kt` への改変 | 失敗 |
|---|---|
| 直す前の版に戻す | 9 件 (evidence の記録と一致) |
| 提出のたびに、ためた id を捨てる | 8 件 |
| 通知を、commit を待つ処理の再開より後へ動かす | 1 件 |
| 通知した後に id を消さない | 2 件 |
| 表示中の Cell に限る絞り込みを外す | 1 件 |
| 表示中なのに新しい一覧に無い Cell を足す処理を外す | 1 件 |

**仕様充足**

- 決定事項のとおりに動く。公開 API は変わっていない
- 足場: 実装のコミット 5ae5912 は exploration.md を触っていない。無断の逸脱も無い
- 提出の全経路 (`submitList` の 2 つの形・`submitContentUpdate`・`submitFullUpdate`) が `submit` を通る。差分計算を省いてその場で commit される場合 (初回の提出など) も同じ callback を通る

**設計品質**

- `android/ADR-0012`: CellRow の `areContentsTheSame` は常に true のまま。新しく現れる行へ内容通知を重ねない
- `android/ADR-0001`: 通知はすべて `PAYLOAD_CONTENT` 付き
- 取りこぼしが残る順序を探した。full 更新の対象は表示中の一覧との比較で決まり、Section の Header / Footer の差分も表示中の一覧との比較で出るので、どちらも捨てられた提出の影響を受けない
- 削除して同じ中身で入れ直した行にも通知が 1 回出るが、同じ ViewHolder への再 bind だけで害は無い
- 提出ごとに表示中と新しい一覧の id の集合を作る。平坦化と同じ行数に比例する処理で、問題にならない

**テスト**

- 待機は条件で待つ形 (`awaitDifferCommit`) で、固定時間の待機は無い
- 置き場は同じ対象の既存の 2 クラス。同じ振る舞いを確かめる既存のテストは diff の外に見つからなかった

**証跡**: `evidence/` の 2 枚で、修正の前後で同じ操作の結果が変わることを確かめた。画面で確かめたのは Store の経路だけで、DSL と MAUI はコードでの確認にとどまる (exploration.md に明記されている)

## 指摘事項

### 🔵 Suggestion クラスの説明が、足したテストの範囲を含んでいない

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ContentUpdatePayloadTest.kt:15`
**問題点**: クラスの KDoc は「同一 ViewHolder への再 bind として届くこと」だけを検証対象に挙げている。足した 7 件は、続けて提出したときの通知の対象と順序を確かめるもので、この説明に当たらない。`FullUpdateContentSyncTest` の KDoc は更新されている。
**推奨修正**: 続けて提出したときに通知の対象が失われず、commit を待つ処理より前に通知が済むことも検証する、と 1 文足す。

## スコープ外の発見 (判定には含めない)

**別スレッドから `replaceCells` と `insertCell` を続けて呼ぶと、足した行が二重に出る**

- 場所: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:846` (`applyContentUpdateBatch`)。この change では触っていない
- 実測: Store を bind した View で、一時のテストから確かめた (テストは削除済み)。メインスレッドから呼ぶと Store も表示も `[c0, c1]` になる。別スレッドから呼ぶと、Store は `[c0, c1]` なのに、表示は `[c0, c0, c1]` になる
- 原因の見立て: 内容更新のまとまりを受け取る側は、その時点の Store の全体を取り込む。別スレッドからの呼び出しでは、受け取る時点で Store に行が足し終わっている。その後に行の追加の差分が届き、もう一度足される
- 未確認: Store の構造の更新を別スレッドから呼んでよいかは、KDoc に書かれていない (明記があるのは Root の Header / Footer の更新だけ)。使い方の制約とするか直すかの判断が要るので、同梱せず別の起票が合う

## アクションプラン

1. (任意) `ContentUpdatePayloadTest` の KDoc に 1 文足す
2. スコープ外の発見を簡易起票するか決める
