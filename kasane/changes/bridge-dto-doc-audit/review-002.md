# レビュー結果: bridge-dto-doc-audit (002 回目)

**日付**: 2026-10-19
**判定**: APPROVED

## サマリー
前回の Major と Minor は 2 つとも片付いた。Major については、決定事項の「蒸留時に反映」の行が、配布物の comment-policy.md への反映から、プロジェクト固有の handbook 文書 (`kasane/handbook/cross/` に新しく作る) への反映に書き換わっている。配布物を編集しない理由も同じ行に書かれている。Minor については、iOS の `isHeaderVisible` / `isFooterVisible` に、他と同じ文面・同じ置き方のマーカーが足された。この 2 か所は deviation.md に付随修正として記録されており、同梱条件に収まっている。lint の完了条件、両 platform の全件テスト、Swift 6 言語モードのビルドは、いずれもレビュー側でもう一度回して通ることを確かめた。

## 照合した規約
- kasane/handbook/cross/comment-policy.md (always。全節を照合: 許容する外部参照 / 禁止する参照 / 禁止する記述類型 / 公開メンバーの doc コメント / 書き換え時の判断基準 / 適用範囲と機械検査)
- kasane/handbook/cross/test-execution.md (テストを実行するとき・テスト結果を報告するとき。iOS はバンドル集計行で件数を数える節、Android は件数の併記)
- kasane/handbook/ios/swift6-language-mode-check.md (`ios/Sources/` を触る変更の完了判定)
- 照合の基準: exploration.md の決定事項 (S 級。オーナー決定 2026-10-18・2026-10-19)、ksn-core references/change-scope.md (付随修正の同梱条件・deviation の行の形・蒸留送りの行の形)

ロードしたスキル: ksn-review, kotlin-impl-skill (iOS の .swift は追加スキルなし。パッケージの指定どおり)

## 確認した観点
- 前回 Major の解消 (オーナー決定 2026-10-19): `exploration.md:33` の蒸留送りの行の反映先は「`kasane/handbook/cross/` に新しく作るプロジェクト固有の規約文書 (例 bridge-doc-comments.md、当てるパスは bridge の 2 ディレクトリ)」になっている。行の中身は 3 つ。bridge の doc を「公開 doc の ADR 参照」の対象外とすること、マーカーを独立した行で書き添えること、配布物の comment-policy.md は `managed-by: ksn-update` なので編集しないこと。change-scope.md の蒸留送りの形 (`蒸留時に反映: <層・対象> — <要点>`) にも沿っている。handbook の文書そのものは蒸留で作るため、まだ無いのは正しい
- 前回 Minor の解消 (付随修正): `ios/Sources/KsSettingsViewBridge/KsBridgeSection.swift:52`・`:57` に、他と一字も違わない文面のマーカーが入った。置き方は空の `///` 行の後で宣言の直前と、他の iOS のマーカーに揃っている。Android の対応するメンバー (`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeSection.kt:54`・`:61`) と対になった
- 付随修正の同梱条件: deviation.md の行は change-scope.md の付随修正の形 (`- [付随修正] <箇所>: <何を直したか>。理由: <一言> (YYYY-MM-DD)`) をとっている。中身は条件 ①〜⑤ のどれにも当たらない。本務で触るファイルの中のコメント 2 行だけの変更で、公開 API にも ADR にも触れず、新しい判断も持ち込まず、既存のテストで担保できる。2 platform で揃えるという方針は、前回のレビューで (a) として示し、指揮側の裁定で採ったもの
- 漏れの再確認 (lint の推定に頼らない数え方): bridge 本体の doc ブロック (Kotlin の `/** */`、Swift の連続した `///`) のうち `ADR-NNNN` を含むものを、宣言の可視性とあわせて全部数えた。Android は 25 ブロックのうち 19 にマーカーが付いている。iOS は 27 ブロックのうち 18。マーカーが無い残りの 15 ブロックは、すべて `internal` の宣言か、`internal` の型そのものだった (例 `ios/Sources/KsSettingsViewBridge/KsBridgeAccessoryView.swift:17`、`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsSettingsBridge.kt:100`)。このため、前回の Minor と同じ「属性の付いた public 宣言に付け漏れる」形は、もう残っていない
- 完了条件 (lint): `python3 scripts/comment-policy-lint.py --advisory` は 105 ファイル / 禁止 0 件 / 要確認 139 件。このうち bridge 本体の分は 0 件。起点 d3dba0e の写し (git archive で取り出したもの) では 132 ファイル / 要確認 174 件で、そのうち bridge 本体の分が 35 件だった。bridge 以外の 139 件は、行番号まで含めて起点と完全に一致した (diff 0)。strict の実行は exit 0 で、`--selftest` は全件 OK
- 範囲外を触っていないか: 前回からの差は `KsBridgeSection.swift` のコメント 4 行 (マーカー 2 行と、その前の空の `///` 2 行) と、exploration.md / deviation.md だけ。`ApiDefinition.cs`・bridge のテスト・`scripts/comment-policy-lint.py`・`kasane/config.yaml`・`ios/Package.swift` に変更は無い
- テスト: Android は `./gradlew test --rerun-tasks` で BUILD SUCCESSFUL、3188 tests / 0 failures / 0 errors (TEST-*.xml を合計した)。iOS は Simulator の全件実行で `** TEST SUCCEEDED **`、1201 tests / 0 failures (バンドル集計行で数えた)。実装側の報告 (iOS 1201 件 / 失敗 0) と一致する
- Swift 6 言語モード: `ios/` を scratchpad に写し、写しの `Package.swift` に `swiftLanguageVersions: [.version("6")]` を足して `xcodebuild build` した。BUILD SUCCEEDED、error 0 件。リポジトリの `ios/Package.swift` の差分は 0 件
- 設計品質: accepted ADR (maui/ADR-0004「interop DTO は非公開の輸送表現」) と矛盾しない。マーカーの文面は理由を含んでいて、そのファイルだけを読む人にも意味が通る。過剰な実装は無い
- Kotlin 観点 (kotlin-impl-skill): 前回から Kotlin の変更は無い。KDoc のタグ構造が保たれていることは前回に確認済みで、今回の全件テストも通っている
- 入力検証・機密情報: 該当なし (コメントだけの変更)
- lessons/code-review.md: 重点観点 L-001 はアサーションの検出力が争点になるときの手法で、今回は該当しない。「指摘しないこと」に当たる指摘も出していない
- 前回の Suggestion (lint の可視性の推定の穴): 指揮側の裁定どおり、この change では扱わないものとして指摘し直さない

## 指摘事項

### 🔵 Suggestion 蒸留する handbook 文書に、lint が拾わない対応メンバーにも付ける基準を入れる
**該当箇所**: `exploration.md:33`、`deviation.md:3`
**問題点**: 蒸留送りの行に書かれた要点は「要確認には comment-policy:allow を書き添える」までで、付ける範囲は lint の要確認に限られている。今回の付随修正では、lint が出さない public の対応メンバー (iOS の `isHeaderVisible` / `isFooterVisible`) にも付けた。付けた基準は「ADR 参照を含む public の doc には、lint の出力にかかわらず付け、2 platform で揃える」で、これは deviation.md にしか書かれていない。蒸留でこの基準が handbook 文書に入らないと、次に bridge を触る人は lint の出力だけを見て付けることになる。そうなると、同じ付け漏れがまた起きる。
**推奨修正**: 実装の変更は要らない。ksn-distill で handbook 文書を書くとき、deviation.md の付随修正の行も入力に入れ、「lint の要確認は推定なので、ADR 参照を含む public の doc には、lint に出なくても付け、Android / iOS の対応メンバーで揃える」という 1 文を入れる

## アクションプラン
1. 実装コードの修正は要らない。今の差分のままコミット・マージしてよい
2. (蒸留時・任意) Suggestion: handbook 文書に、付ける範囲の基準 (lint に出ない public の対応メンバーも含めて揃える) を入れる
