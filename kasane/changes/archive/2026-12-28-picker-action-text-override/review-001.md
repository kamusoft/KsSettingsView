# レビュー結果: picker-action-text-override (001 回目)

**日付**: 2026-12-28
**判定**: APPROVED

対象の範囲: `2519fef..cb07c78`

## サマリー

`Theme` の 2 項目が、両 OS のすべての選択面の形式・Bridge・MAUI へ、デルタスペックのとおりに通っている。未指定と空文字は変更前の経路 (OS の標準の項目・OS の文字リソース・`NSLocalizedString`) に戻り、記号で描く OS では標準の項目のまま読み上げの名前だけが変わる。Critical / Major は無い。証跡の記録に 1 件の Minor と、2 件の Suggestion がある。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/bridge-doc-comments.md` (Bridge の doc コメントの追加)
- `kasane/handbook/cross/test-execution.md` (テストの実行と報告、Robolectric のテストの追加)
- `kasane/handbook/cross/diagnostic-message-language.md` (本体コードの変更。開発者向けの文字列の追加は無い)
- `kasane/handbook/ios/swift6-language-mode-check.md` (`ios/Sources/` の変更)
- `kasane/handbook/maui/integration-host-verification.md` (`maui/` の binding と facade の変更)
- 決定: core/ADR-0035・core/ADR-0038・maui/ADR-0004
- 教訓: `kasane/lessons/code-review.md`・`kasane/lessons/test.md`・`kasane/lessons/impl.md`

ロードしたスキル: maui-native-binding-skill、dotnet-test-skill
相手の拠り所: 節なし

## 実行した確認

| 確認 | 結果 |
|---|---|
| iOS の全件 (iOS 27.3 の Simulator) | 1328 件成功、失敗 0 (UI 903 / SwiftUI 135 / Core 88 / Bridge 195 / TestSupport 7) |
| Android `./gradlew test --rerun-tasks` | Debug 1719 件・Release 1719 件成功、失敗 0・スキップ 0 |
| MAUI `dotnet test` | 648 件成功、失敗 0 |
| `ios/Sources/` の Swift 6 言語モードの一時ビルド | 成功、error 0 件。`ios/Package.swift` は控えから戻し、shasum の一致を確認 |
| iOS の配線の改変 (時刻のホイールの完了・日付のホイールの取消・カレンダーの完了へ渡す文字を `nil` にする) | `InputCellsTests` の 2 件が、改変した 3 か所のすべてで落ちた。Cell ごとの配線の欠落を検出できる。改変は控えから戻し、shasum の一致を確認 |
| Android のカレンダー型の操作行の幅 (幅 360dp、「今日」つき、5 言語ぶんの語。一時のテストで実測) | どの語も 1 行に収まった。一時のテストは戻した |
| `scripts/comment-policy-lint.py`・`local-path-lint.py`・`identity-lint.py` | 違反 0 件 |

流していないもの: iOS 18.6 でのテストと Android の lint (呼び出し元の結果を参照した)、検証ホストの起動 (`ui/verification/` の画像と `ui/brief.md` の照合記録で見た)。

## 確認した観点

- 仕様充足: 全 Scenario の実装とテスト (対応は `verify-001.md`)。tasks.md に虚偽のチェックは無い。proposal・exploration・specs は実装中に書き換えられていない。記録の無い仕様からの逸脱は無い。`[付随修正]` の行は無い
- deviation.md の `[具体化]` の行: `PickerActionBarButton` は、記号か文字かの分け方を 1 か所にまとめるだけの大きさで、過剰な抽象ではない
- テスト: 未指定・空文字・空白だけ・片方だけ・記号と文字の両方の描かれ方・色との両立・操作の動作・同値判定・Store と宣言 DSL・提示し直しがある。既存のテストのファイルに足しており、change ごとのファイルは無い。旧い振る舞いの表明は残っていない (未指定のときの OS の文字の表明は、今も正しい)
- 設計: 置き場は core/ADR-0038 と同じ `Theme` だけで、名前は maui/ADR-0004 に合う。月・曜日などの言語は core/ADR-0035 のまま変わらない
- 互換: Android の `Theme` は末尾に足しており、位置で渡す呼び出しと分解宣言を壊さない。iOS の `init` も末尾の既定値つきの引数
- 選択面を作る所の漏れ: 両 OS で生成の呼び出しを数え、Android のシート型 4 種 (`PickerSheetStyle.from`)・カレンダー型 2 か所、iOS の一覧 1・ツールバー 3・カレンダー 1 のすべてに文字が渡っている
- コメント: 公開 doc に内部用語は無い。OS の文字だけを使うと書いた旧い説明は残っていない
- 画像: 指定なしと指定ありの違いは、取消と確定の文字とボタンの幅だけ。写り込んだ個人情報は無い
- 入力検証・機密情報・リソースリーク・性能: 当たる変更は無い

## 指摘事項

### 🟡 Minor Android の証跡の画像で一覧が画面の左端の細い幅にしか描かれておらず、記録が無い

**該当箇所**: `ui/verification/android-off-on.png`、`ui/verification/android-calendar-after-rotation.png`、`ui/brief.md:29`
**問題点**: 選択面の後ろの設定の一覧が、画面の幅の 7 分の 1 ほどに縮み、行の title が見えない。指定なしと指定ありの両方で同じで、この diff は一覧のレイアウトに触れておらず、MAUI の Android の画像では全幅で描かれているので、この変更が原因とは考えにくい (撮影用の一時の画面の組み方と推定する。確かめてはいない)。ただし照合記録に説明が無く、後から見た人には不具合の証跡に見える。
**推奨修正**: 原因を確かめて、`ui/brief.md` の該当の行に一言書く (一時の画面の都合なら、その旨)。本体の不具合なら別の起票にする。

### 🔵 Suggestion Android のカレンダー型の操作の文字に、1 行に保つ指定が無い

**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:389`、`:397`
**問題点**: シート型は `isSingleLine = true` だが、カレンダー型の `Text` には行数の指定が無い。幅が足りないときや、改行を含む文字を渡したときは、2 行に折り返しうる。幅 360dp・「今日」つきの実測では、普通の長さの語 (Übernehmen、Подтвердить、Use this date など) は 1 行に収まった。spec も、取消と確定が 1 行に並ばない長さは保証していないので、違反ではない。
**推奨修正**: シート型と揃えるなら、2 つの `Text` に `maxLines = 1` を付ける。付けないままでもよい。

### 🔵 Suggestion iOS の説明の不足と、折り返していない行

**該当箇所**: `ios/Sources/KsSettingsViewUI/Theme.swift:190`、`:194`、`ios/Tests/KsSettingsViewSwiftUITests/DSLPickerSheetColorTests.swift:5`
**問題点**: Android と MAUI の doc には、変えた文字が次に開いた選択面から効くことが書いてあるが、iOS の `pickerCancelText` の doc には無い。また、挙げた 2 行は周りの折り返しの幅を大きく超えている。
**推奨修正**: iOS の doc に同じ趣旨の 1 文を足し、2 行を周りの幅で折り返す。

## アクションプラン

1. (Minor) Android の画像の一覧の幅について、`ui/brief.md` に説明を足す
2. (Suggestion、任意) iOS の doc の 1 文と行の折り返し
3. (Suggestion、任意) Android のカレンダー型の `maxLines = 1`
