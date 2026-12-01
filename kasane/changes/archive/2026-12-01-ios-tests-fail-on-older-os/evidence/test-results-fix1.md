# テストの実行結果と検出力 (修正サイクル 1)

条件は test-results.md と同じ。件数は 5 バンドルの合算。

| 環境 | 提出コード |
|---|---|
| iOS 17.5 3x | 1237 tests / 0 failures (skip 1) |
| iOS 18.6 3x | 1237 tests / 0 failures (skip 1) |
| iOS 26.0 3x | 1237 tests / 0 failures (skip 0) |
| iOS 27.0 3x | 1237 tests / 0 failures (skip 0) |
| iOS 17.5 2x | 1237 tests / 0 failures (skip 1) |
| iOS 18.6 2x | 1237 tests / 0 failures (skip 1) |

増えた 6 件: 対象以外の高さが保たれること (Root Header / Root Footer / Section Header / Section Footer の要求)、無効化の範囲、対象の無い要求。skip は既存の 1 件。Swift 6 言語モードの一時設定ビルド (写し): error 0。

## 改変して落ちることの確認 (提出コードの写しで実測)

対象: AccessoryMeasureInvalidationTests・AccessoryViewLiveProbeTests (19 tests)。

| 改変 | 17.5 | 18.6 | 27.0 |
|---|---|---|---|
| 改変なし | 0 failures | 0 failures | 0 failures |
| 全対象で対象を限定した無効化にする (= 03bfb5d の本体) | 高さの 4 テスト + 範囲のテストが失敗 | 通る (今の動き) | 通る (今の動き) |
| Root Header だけ対象を限定する | Root Header のテスト + 範囲が失敗 | 通る | 通る |
| Root Footer だけ対象を限定する | Root Footer のテスト + 範囲が失敗 | 通る | 通る |
| Section Header だけ対象を限定する | Section Header のテスト + 範囲が失敗 | 通る | 通る |
| Section Footer だけ対象を限定する | Section Footer のテスト + 範囲が失敗 | 通る | 通る |
| どの OS でも layout 全体を無効化する | 通る (今の動き) | 範囲のテストが失敗 | 範囲のテストが失敗 |
| 対象の無い要求でも layout 全体を無効化する | 未知の Section・未設定の Root Footer・対象の無い要求の 3 テストが失敗 | 同左 | 同左 |
| Root Footer の要求を捨てる | Root Footer のテスト + 範囲が失敗 | 同左 | 同左 |
| Root の index path を `[0, 0]` に戻す | 通る (index path を使わない) | 範囲のテストが失敗 | 範囲のテストが失敗 |

18 以降の範囲は高さから見分けられない。対象を限定した無効化でも、大きさが変わったまま要求を出していないほかの領域が同じレイアウトで測り直されることを、18.6 と 27.0 のテストプロセスで実測した。このため、layout が受け取った無効化そのものを読む。

## review-002 の指摘の修正の確認

Store の doc と、無効化の範囲のテスト (行と decoration の無効化も見る) を直した後の全件 (5 バンドルの合算)。専用の Simulator で各 1 回。

| 環境 | 結果 | 改変 (18 以降の context に表示中の行を足す。13 tests) |
|---|---|---|
| iOS 17.5 3x | 1237 tests / 0 failures (skip 1 = 既存) | 通る (17 以前はこの経路を使わない) |
| iOS 18.6 3x | 1237 tests / 0 failures (skip 1 = 既存) | 範囲のテストが失敗 (4 failures) |
| iOS 27.0 3x | 1237 tests / 0 failures (skip 0) | 範囲のテストが失敗 (4 failures) |
