# Exploration: ios-tests-fail-on-older-os

## 課題 / 動機

iOS の全テストは iOS 26.0 / 27.0 では失敗 0 だが、古い OS の Simulator では失敗がある。`ios-separator-thickness-differs-by-os` の実装と独立レビューで見つかった (同 change の `review-001.md`「テストの実行」)。その change の修正前 (053ea57) でも同じテストが失敗しており、区切り線の修正が原因ではない。オーナーが「これも直す」と判断した (2026-12-01)。

- iOS 18.6 (3x): 3 件 — `ScrollControlTests.test_スクロール中に内容が短くなっても末尾を越えずに一方向で止まる`、`ScrollControlTests.test_スクロール中に表示範囲が伸びても末尾を越えずに一方向で止まる`、`SectionBoxDecorationTests.test_可視Cellが0件のSectionは箱を生成しない`
- iOS 17.5 (3x): 9 テスト (13 failures。UI 6・Bridge 3)

CI (`.github/workflows/verify-ios.yml`) は最も新しいランタイムの iPhone だけでテストするため、検出されていない。

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

- 区切り線の change とは別の change で直す。触る機構 (スクロール制御・Section の箱・Bridge) が独立しているため
- 対象は上の iOS 18.6 の 3 件と iOS 17.5 の 9 テスト。失敗がライブラリの不具合なら本体を、テストの前提の誤りならテストを直す。OS による skip で失敗を隠すのは、テストの対象がその OS に存在しないときに限る

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 原因の調査中 (テストごとに、本体の不具合かテストの前提の誤りか)

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定 (調査の結果で決める)
