# テストの実行結果と検出力

xcodebuild (Xcode 27.0) の `test-without-building`、`-parallel-testing-enabled NO -collect-test-diagnostics never`。件数は 5 バンドルの合算。専用の Simulator、同時起動は 2 台まで。

## 全件

| 環境 | 修正前 (6d64c10) | 提出コード |
|---|---|---|
| iOS 17.5 3x | 1230 tests / 13 failures (9 テスト、3 回とも同じ) | 1231 tests / 0 failures |
| iOS 18.6 3x | 1230 tests / 3 failures (3 回とも同じ) | 1231 tests / 0 failures |
| iOS 26.0 3x | この記録では未実行 | 1231 tests / 0 failures |
| iOS 27.0 3x | この記録では未実行 | 1231 tests / 0 failures |
| iOS 17.5 2x | 1230 tests / 12 failures (8 テスト、2 回とも同じ) | 1231 tests / 0 failures |
| iOS 18.6 2x | 1230 tests / 2 failures (2 回とも同じ) | 1231 tests / 0 failures |

- 1 件増えたのは、CustomCell の行高さの追従のテストを「伸びる」「縮む」に分けたため
- 17.5 / 18.6 の skip 1 件は既存の `test_更新中に現れる区切り線の出現属性も1物理px` (26.0 / 27.0 は skip 0)。この change で skip は足していない
- Swift 6 言語モードの一時設定ビルド (写しで実施): error 0

## 改変して落ちることの確認 (提出コードの写しに改変を入れて実測)

対象クラス: AccessoryMeasureInvalidationTests・CustomCellTests・ScrollControlTests・SectionBoxDecorationTests・KsBridgeAccessoryViewTests・KsBridgeCustomCellTests (185 tests)。C の前提の 2 行は ScrollControlTests だけ (49 tests)。

| 改変 | 17.5 | 18.6 | 26.0 |
|---|---|---|---|
| 改変なし | 0 failures | 0 failures | 0 failures |
| A: Root の index path を `[0, 0]` に戻す | root_header の 2 テストが失敗 | 通る | 通る |
| B: 遷移なしの指定を外す | 差し替えの 2 テストが失敗 | 通る | 通る |
| C: 行き先を命令の時点で固定する (最後の詰めも外す) | C の 2 テストを含む 6 テストが失敗 | 同左 | 同左 |
| C: 行き先を命令の時点で固定する (最後の詰めは残す) | C の 2 テストが失敗 | C の 2 テストが失敗 | C の 2 テストを含む 3 テストが失敗 |
| C の前提: 全行の実測を外す (テストの改変) | C の 2 テストが失敗 | C の 2 テストが失敗 | C の 2 テストが失敗 |
| C の前提: 内容 / 表示範囲の変化を起こさない (テストの改変) | C の 2 テストが失敗 | C の 2 テストが失敗 | C の 2 テストが失敗 |
| D: Section の間隔から下余白を落とす | D を含む 3 テストが失敗 | 同左 | 同左 |
| D: 行の無い Section に箱を出す | D が失敗 | D が失敗 | D が失敗 |
| E: 行が伸びるだけになる | 「縮む」だけが失敗 | 同左 | 同左 |
| E: 行が縮むだけになる | 「伸びる」だけが失敗 | 同左 | 同左 |

A と B は 17.5 でしか検出できない。C の前提は、変化の直前に末尾が動いていないこと、変化の直後に末尾が手前へ移り、スクロールがまだそこへ着いていないことを、変化を起こすフレームの中で表明している。
