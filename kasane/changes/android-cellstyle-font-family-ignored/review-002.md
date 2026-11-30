# レビュー結果: android-cellstyle-font-family-ignored (002 回目)

**日付**: 2026-11-30
**判定**: APPROVED

## サマリー

review-001 の指摘 1 (Major、lint の error) と指摘 2 (Minor、Root の Header / Footer のテスト) は、どちらも解消した。`./gradlew lint` は error 0 件、全件テストは 3230 件 / 失敗 0 で、修正が持ち込んだ問題は見つからなかった。指摘は無い。

## 照合した規約

- handbook `cross/comment-policy.md` (always): 修正で変わった `toBold()` の KDoc とテストを照合。`comment-policy-lint.py` は禁止 0 件 (検査対象 861 ファイル)
- handbook `cross/test-execution.md` (テストの実行・Robolectric のテスト): 全件を `--rerun-tasks` で実行し、件数を XML から集計
- handbook `cross/local-development-setup.md` (本体のビルド / lint): 「`./gradlew lint`」の手順を実行
- handbook の core / android に文書は無い。`maui/` の層に触れていないので maui の文書は対象なし

ロードしたスキル: ksn-review, kotlin-impl-skill
相手の拠り所: 節なし
lessons: `code-review.md` L-001、`test.md` L-001 / L-002 を観点に加えた

## 確認した観点

修正の範囲 (`18e5728..HEAD`) を中心に見て、範囲の外は修正が影響する箇所 (`toBold()` の呼び出し 4 か所と Header / Footer の適用) だけを全体の範囲で確かめた。

**ビルドとテスト**
- `./gradlew lint --rerun-tasks`: 成功。レポートの集計は error 0 (Warning 83、Hint 1)。`EffectiveStyle.kt` と `TextStyleTypefaceTest.kt` への警告も無い
- `./gradlew test --rerun-tasks`: 3230 tests / 0 failures / 0 errors / 0 skipped (本体 1420 × 2、bridge 195 × 2)

**review-001 の指摘の解消**
- 指摘 1 (Major): 解消。`Typeface.style` が取り得る 4 つの値のどれでも `Typeface.create` に渡る値は修正前と同じで、`@Suppress` や baseline での黙殺も無い。`isItalic` ではなく `style` で判定している。KDoc も新しい書き方に合わせて直っている
- 指摘 2 (Minor): 解消。既存のテストに Root の表明が足され、別のテストとして重ねていない。失敗したときに Section / Root と Header / Footer のどれかが分かる
- 指摘 3 (Suggestion、対応不要の所見): 変更なし。そのままでよい

**テストの検出力 (改変して実測。復元は毎回 shasum の一致で、最後に作業ツリーの差分が空であることで確認)**

実行したのは `TextStyleTypefaceTest`・`DateSelectionSheetTest`・`PickerSelectionSheetTest`・`KsWheelViewTest` (debug)。

| 改変 | 落ちたテスト |
|---|---|
| Root の書体の適用を外す | 1 件 (`Root (isHeader=true)`) |
| Root の書体を Header だけに適用する | 1 件 (`Root (isHeader=false)`) |
| Root の書体を Footer だけに適用する | 1 件 (`Root (isHeader=true)`) |
| Section の書体の適用を外す | 1 件 (`Section (isHeader=true)`) |
| Section の書体を Header だけに適用する | 1 件 (`Section (isHeader=false)`) |
| `toBold()` を常に `BOLD` にする | 4 件 (4 クラスで各 1 件) |
| `toBold()` を常に `BOLD_ITALIC` にする | 2 件 |
| `toBold()` の斜体の判定を逆にする | 5 件 |
| `toBold()` の斜体側を `ITALIC` にする | 4 件 (4 クラスで各 1 件) |

表明をループにまとめたことで Section 側の検出力は落ちていない。

**仕様充足・足場・証跡**
- 太字化の 4 か所はすべて `toBold()` を通り、本体に斜体を落とす `Typeface.create(<元>, Typeface.BOLD)` は残っていない
- 修正の範囲で足場 (exploration.md) と deviation.md は変わっていない。修正は 2 つのファイルに閉じ、スコープの拡大は無い
- `evidence/verification.txt` の追記 (lint の error 0、全件の件数、Root の検出力、画像を撮り直さない理由) は、実測と一致した。`Typeface.create` に渡る値が撮影時と同じなので、撮り直さないのは妥当である。今回のレビューで端末での目視はしていない

**設計品質**
- 公開 API・accepted ADR・コメント規約に触れる変化は無い。過剰な抽象も無い

## 指摘事項

なし

## アクションプラン

なし
