# レビュー結果: ios-description-clipped-after-safe-area-narrows-row (001 回目)

**日付**: 2026-12-28
**判定**: APPROVED

## サマリー

測り直しの判定を「左右のセーフエリアを除いた行の幅」に置き換える修正は、合意したスコープ (`exploration.md` の決定事項) のとおりで、比率の指定に関わらず同じ判定になっている。足した 3 件のテストは、修正を外す改変で 4 つの OS のどれでも落ちる。付随修正は同梱条件に収まる。指摘は、テストのファイル冒頭の説明についての Suggestion 1 件だけ。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テストの実行・結果の報告)
- `kasane/handbook/cross/runtime-behavior-verification.md` (実行時挙動の不具合の完了判定)
- `kasane/handbook/ios/swift6-language-mode-check.md` (`ios/Sources/` を触る変更の完了判定)
- 関連する決定・概念: core/ADR-0026、core/ADR-0039、`kasane/concepts/core/styling/cell-row-layout.md`
- `kasane/lessons/code-review.md` L-001 (検出力は改変で実測する)

ロードしたスキル: ksn-review のみ (コード用の用途キーは空)
相手の拠り所: 節なし

## 確認した観点

### 仕様充足

- 測り直しの対象: `KsListCellBase` を使う全部の Cell に広がった。測ったときと並べるときの幅が違うときに 1 回だけ求める。幅の配分と折り返しの計算は変わっていない
- 固定の高さの行: 判定を分けず、高さは変わらない (下の一時テストで確認)
- CustomCell: `CustomCellView` は `KsListCellBase` の派生ではなく、変更の影響を受けない
- `deviation.md` の付随修正: 本務と同じファイルと能力の中で、2 ファイル・テスト 1 件、公開 API と ADR に触れない。同梱条件に収まる。stack に並ぶ View の `isHidden` を直接変える箇所は、ほかに残っていない
- 記録の無い逸脱、足場の書き換えは無い (`exploration.md` の変更は、実装前の無人の探索の結果と証跡への参照)

### テスト

- 全件: iOS 17.5・18.6・26.0・27.3 のそれぞれで 1317 件 / 失敗 0 件 (5 バンドルの合計。17.5 と 18.6 はうち 1 件が skip)
- 検出力: ソースを一時的に改変して 4 つの OS で実測した

| 改変 | 落ちたテスト (4 つの OS とも同じ) |
|---|---|
| 測り直しを比率の指定がある行だけに戻す | `test_未指定でもセーフエリアで狭まる行のtitleとdescriptionの全文が入る`・`test_行の測り直しは幅が変わったときに1回だけ求める` |
| `isHidden` の切り替えを `performWithoutAnimation` の外に出す (上と同じビルド) | `test_アニメーションの中で表示を切り替えても行の形は変わらない`。description・icon・アクセサリの 3 つとも、出す・隠すの両方向で落ちる |
| 測り直しを求めた後に、測った幅を更新しない | `test_行の測り直しは幅が変わったときに1回だけ求める` |

- 既存のテストとの重なりは無い。置き場は同じ対象の既存のファイル。収束待ちは条件ベースで、行数が 0 でないことも確かめている

### 設計品質・実行時の挙動

- 表示中の変化: 一時のテスト (確認後に削除) で、40 行の一覧の左のセーフエリアを 0 → 260.37 → 0 → 171.13 → 0pt と変え、そのたびに 900pt 送った
  - Classic・Modern・アニメーションの中での変化・固定の高さの 4 通りが、4 つの OS とも必要な高さ (固定は 60pt) に収束した
  - 測り直しを比率の指定がある行だけに戻す改変を含むビルドでは、固定の高さを除く 3 通りが落ちた
- 測り直しの繰り返し: 求めた時点で測った幅を更新するので、並べ直しだけが続いても要求は増えない
- 実アプリの証跡: 修正前後の画像と `evidence/measurements.txt` の記述が合う。`evidence/ipad-sidebar-*`・`evidence/rotate-back-*`・`evidence/landscape-inset-*` で、症状の再現と解消を確かめた。付随修正の前のビルドで測った項目は、その旨が書かれている
- Swift 6 言語モードの一時設定のビルド: error 0 件。`ios/Package.swift` は元に戻した
- コメント規約: lint は禁止 0 件。足したコメントは単独で読める。公開 API・入力検証・機密情報に関わる変更は無い

## 指摘事項

### [🔵 Suggestion] テストのファイル冒頭の説明が、足したテストの範囲を含んでいない

**該当箇所**: `ios/Tests/KsSettingsViewUITests/TitleWrappingTests.swift:4`
**問題点**: 冒頭の説明は、このファイルが比率を「指定した行」を検証し、指定しない行は `CellRowWidthAllocationTests` が受け持つと読める。足した 2 件は、指定しない行の高さの測り直しも検証する。指定しない行の高さのテストを探す人が、このファイルを見落としうる。
**推奨修正**: 「行の幅が測った後に変わったときの測り直しは、比率の指定に関わらずここで検証する」という趣旨の 1 文を足す。

## アクションプラン

1. (任意) 上の Suggestion を反映する。反映しなくても次の工程へ進める
