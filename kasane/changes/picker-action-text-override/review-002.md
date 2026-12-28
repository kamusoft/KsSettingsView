# レビュー結果: picker-action-text-override (002 回目)

**日付**: 2026-12-28
**判定**: APPROVED

対象の範囲: 修正の範囲 `cb07c78..531e864` を中心に、影響する箇所を全体の範囲 `2519fef..531e864` で確かめた

## サマリー

前回までに確定・採用された 4 件の指摘は、すべて解消している。カレンダー型の取消と確定は折り返さず 1 行で描かれ、足したテストは、1 行の指定・確定の閉じ切りの通知・取消の無通知のどれを壊しても落ちる。Critical / Major は無い。修正が足したテストの待ち方に Minor が 1 件、この変更の前からある表示の限界に Suggestion が 1 件ある。

## 前回の指摘の解消

| 指摘 (出典) | 結果 |
|---|---|
| Android のカレンダー型の取消と確定に 1 行に保つ指定が無い (second-opinion-code-001 の Major、review-001 の Suggestion) | 解消。`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:404` の `ActionLabel` に集約し、取消と確定の両方が使う。シート型の `isSingleLine = true` と揃った |
| 指定した文字を押すテストが閉じ切りの通知を見ていない (second-opinion-code-001 の Minor) | 解消。確定は `changed` → `completed` の順に 1 回ずつ、取消はどちらも届かないことを、描かれた文字のタップから確かめている |
| Android の画像の一覧が細い理由の記録が無い (review-001 の Minor) | 解消。`ui/brief.md`「照合記録」に、一時の画面の幅の指定漏れと、指定したときに全幅で描かれることが書かれている |
| iOS の doc に「次に開いた選択面から効く」が無い・長い行 (review-001 の Suggestion) | 解消。`ios/Sources/KsSettingsViewUI/Theme.swift:194` と `ios/Tests/KsSettingsViewSwiftUITests/DSLPickerSheetColorTests.swift:4` |

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テストの実行と報告、Robolectric のテストの追加)
- `kasane/handbook/ios/swift6-language-mode-check.md` (`ios/Sources/` の変更)
- `kasane/handbook/cross/bridge-doc-comments.md`・`kasane/handbook/cross/diagnostic-message-language.md`・`kasane/handbook/maui/integration-host-verification.md` (全体の範囲で当たる。修正は触れていない)
- 決定: cross/ADR-0027 (負の検証の待機)
- 教訓: `kasane/lessons/code-review.md`・`kasane/lessons/test.md`・`kasane/lessons/impl.md`

ロードしたスキル: maui-native-binding-skill、dotnet-test-skill
相手の拠り所: 節なし

## 実行した確認

| 確認 | 結果 |
|---|---|
| iOS の全件 (iOS 27.3 の Simulator) | 1328 件成功、失敗 0 (UI 903 / SwiftUI 135 / Core 88 / Bridge 195 / TestSupport 7) |
| Android `./gradlew test --rerun-tasks` | Debug 1720 件・Release 1720 件成功、失敗 0・スキップ 0 |
| MAUI `dotnet test` | 648 件成功、失敗 0 |
| `ios/Sources/` の Swift 6 言語モードの一時ビルド | 成功、error 0 件。`ios/Package.swift` は控えから戻し、shasum の一致を確認 |
| 改変して落ちることの確認 (`DateCalendarDialog.kt` の 3 か所を同時に改変) | 改変ごとに、対応する 1 件だけが落ちた。1 行の指定を外す → 「幅に収まらない取消と確定の文字も 1 行で描く」、確定のタップで閉じ切りの控えを消す → 「操作行の文字は Theme の指定で描かれ …」、取消のタップで閉じ切りの控えを立てる → 「指定した文字の取消をタップすると通知せずに閉じる」。改変は控えから戻し、shasum の一致を確認 |
| 指定なしの OS の文字の表示 (幅 320dp・「今日」つき、日本語とドイツ語、文字の拡大率 1.0 / 1.3 / 2.0。一時のテストで、1 行の指定の有無を比べた) | 1.0 と 1.3 では、文字の大きさも行数も指定の有無で同じ。2.0 の結果は Suggestion に書いた。一時のテストは戻した |
| `scripts/comment-policy-lint.py`・`local-path-lint.py`・`identity-lint.py` | 違反 0 件。触った本体のファイルと Bridge の要確認も 0 件 |

流していないもの: Android の lint と iOS 18.6 でのテスト (lint は呼び出し元の結果を参照した)、検証ホストの起動 (修正は MAUI に触れていない)。

## 確認した観点

- 仕様充足: `specs/cell-types-input/spec.md` の「1 行で表示」「指定した文字の操作も同じ動作をする」を満たす。未指定のときの OS の文字も同じ `ActionLabel` を通るが、上の実測で普通の大きさの表示は変わらない
- 同じ問題の残り: 選択面の操作の文字を描くほかの所を見た。Android のシート型は `isSingleLine = true`、iOS のカレンダー型は構成 (`configuration`) を使わない `UIButton` で、複数行にする指定は無い
- 足場: 修正の範囲で proposal・exploration・specs・tasks・deviation は変わっていない。記録の無い仕様からの逸脱も無い
- テスト: 描画モードの切り替えはメソッド単位で、同じモジュールに前例がある。`idle()` はカレンダーを閉じたあとに呼ばれ、クラスは Compose のテスト用の rule を持つので、「カレンダーの選択面を提示した後に looper を空にしない」の固まる条件には当たらない
- コメント: 足した KDoc は現在の仕様だけを書いており、単独で読める。iOS の公開 doc に内部用語は無い
- 記録: `ui/brief.md` は、撮影のあとに 1 行の指定を足したことと、撮り直していない理由を書いている。画像の文字は 1 行に収まっているので、証跡として有効
- 設計・互換・リソースリーク・機密情報: 修正が持ち込んだ問題は無い

## 指摘事項

### 🟡 Minor 足したテストの待機が、同じファイルの待機のヘルパを使っていない

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:345`、`:365`
**問題点**: 閉じ切りの通知を見る 2 つのテストが、`shadowOf(Looper.getMainLooper()).idle()` を直接呼んでいる。`kasane/handbook/cross/test-execution.md`「収束を待つアサーション」は、収束待ちを完了条件の観測で書き、負の検証の待機は名前で意図が分かる形にすると定める。`:365` は「届かないこと」の待機なのに、名前から区別できない。同じファイルの既存のテストは、同じ通知を `awaitMainLooperCondition` と `drainMainLooperForUnchangedCheck` で待っており、直接の呼び出しはこの 2 か所だけである。通知は main looper への投稿で届くので、今の結果は正しく、不安定になる兆しも無い。
**推奨修正**: `:345` を `awaitMainLooperCondition(diagnostics = { "受け取った通知: $events" }) { events.size == 2 }` に、`:365` を `drainMainLooperForUnchangedCheck()` に替える。`:345` は 2 件そろった所で待機を終えるので、余分な通知が無いことも見続けるなら、その後ろに `drainMainLooperForUnchangedCheck()` を続ける。

### 🔵 Suggestion 狭い画面で文字を大きくすると、カレンダー型の確定が見えなくなる (この変更の前からの限界)

**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:372`
**問題点**: 幅 320dp・文字の拡大率 2.0・「今日」つきでは、文字を指定しなくても、確定の「OK」の文字に残る幅が日本語で 9dp、ドイツ語で 0dp になり、読めない。操作行の `Row` が左から順に幅を取るためである。1 行の指定が無いときも幅は同じで、2 行に折れるだけなので、今回の修正で悪くなったものではない。spec も、1 行に並ばない長さの表示は保証していない。320dp 以外の幅では測っていない。
**推奨修正**: この change では直さない。直すなら、操作行の幅の配分の判断が要るので別の起票にする。

## アクションプラン

1. (Minor) 2 か所の待機を、既存のヘルパに替える
2. (Suggestion、任意) 大きい文字での操作行の幅の配分を、別の起票にする
