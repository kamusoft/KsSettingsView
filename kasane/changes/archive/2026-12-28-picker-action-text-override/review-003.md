# レビュー結果: picker-action-text-override (003 回目)

**日付**: 2026-12-28
**判定**: APPROVED

対象の範囲: 修正の範囲 `531e864..5257405` を中心に、影響する箇所を全体の範囲 `2519fef..5257405` で確かめた

## サマリー

前回の突き合わせで採用された 2 件は、どちらも解消している。カレンダー型の 1 行の指定は、アプリが指定した文字だけに掛かり、指定の無い操作の OS の文字は変更前と同じ描き方に戻った。Critical / Major は無い。足したテストの確かめる範囲に Minor が 1 件ある (実装は正しい)。

## 前回の指摘の解消

| 指摘 (出典) | 結果 |
|---|---|
| カレンダー型の 1 行の指定が、指定の無い操作の OS の文字にも掛かる (second-opinion-code-002 の Minor、採用) | 解消。`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:409` の `ActionLabel` が、指定の有無を操作ごとに受け取る。指定が無いときに渡す `softWrap = true`・`maxLines = Int.MAX_VALUE` は `Text` の既定値で、変更前の `Text(文字)` と同じ描き方になる。判定は文字の決め方 (`pickerActionText`) と同じく、`null` と空文字を未指定とみなす |
| 足したテストの待機が、既存のヘルパを使っていない (review-002 の Minor、採用) | 解消。`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:345` は通知 2 件の到着を条件に待ってから、余分な通知が無いことを見る。`:366` は負の検証の待機になった |
| 幅 320dp・文字の拡大率 2.0 で「OK」がほぼ見えない (review-002 の Suggestion、降格) | この変更では直さない決定のとおり。改めて指摘しない |

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テストの実行と報告、Robolectric のテストの追加)
- 決定: cross/ADR-0027 (負の検証の待機)
- 教訓: `kasane/lessons/code-review.md`・`kasane/lessons/test.md`・`kasane/lessons/impl.md`
- 全体の範囲で当たる `kasane/handbook/ios/swift6-language-mode-check.md`・`kasane/handbook/cross/bridge-doc-comments.md`・`kasane/handbook/maui/integration-host-verification.md` は、修正の範囲が該当するファイルに触れていないので、review-002.md の照合を引き継いだ

ロードしたスキル: maui-native-binding-skill、dotnet-test-skill
相手の拠り所: 節なし

## 実行した確認

| 確認 | 結果 |
|---|---|
| Android `./gradlew test --rerun-tasks` | Debug 1721 件・Release 1721 件成功、失敗 0・スキップ 0 |
| iOS の全件 (iOS 27.3 の Simulator) | 1328 件成功、失敗 0 (UI 903 / SwiftUI 135 / Core 88 / Bridge 195 / TestSupport 7) |
| MAUI `dotnet test` | 648 件成功、失敗 0 |
| `scripts/comment-policy-lint.py`・`local-path-lint.py`・`identity-lint.py` | 違反 0 件 |
| `DateCalendarDialog.kt` を改変し、カレンダー型のテスト 70 件が落ちるかの確認 | 下の表 |

| 改変 | 結果 |
|---|---|
| 確定の判定で空文字を指定とみなす | 「指定の無い操作の文字は折り返しの決まりを変えない」が落ちた |
| 確定の判定が取消の指定を見る | 同じテストが落ちた |
| どちらも 1 行に保たず、確定で閉じ切りの控えも立てない | 「幅に収まらない取消と確定の文字も 1 行で描く」と上のテスト、閉じ切りの通知を見る 3 件が落ちた |
| 取消を常に 1 行に保つ | どのテストも落ちなかった (指摘事項を参照) |

改変は控えから戻し、shasum の一致を確認した。戻したあとのカレンダー型のテスト 70 件も成功した。

流していないもの: Android の lint (呼び出し元の結果を参照した)、Swift 6 言語モードの一時ビルド (`ios/Sources/` は 531e864 から変わっていない)、iOS 18.6 でのテスト、検証ホストの起動。

## 確認した観点

- 仕様充足: `specs/cell-types-input/spec.md` の「未指定と空文字は変更前と同じ」「片方だけの指定で、もう片方は変わらない」「文字は 1 行で表示する」を、どれも満たす
- 経路: 行のタップで開く経路と、画面の作り直しのあとに提示し直す経路は、同じコンストラクタに Theme の値を渡すので、どちらにも効く。シート型と iOS に修正の影響は無い
- 足場: 修正の範囲でも全体の範囲でも、proposal・exploration・specs の変更は無い。tasks・deviation は修正の範囲で変更が無く、虚偽のチェックも無い
- テスト: 負の検証の待機は名前で区別できる。Compose のテスト用の rule があるクラスなので、カレンダーの提示後に looper を流しても固まらない。通知が届かない改変では、5 秒の期限で受け取った通知を載せて落ちる
- コメント: 足した KDoc は現在の仕様を現在形で書いており、単独で読める
- 記録: `ui/brief.md` の追記は、今の実装 (指定した文字だけが 1 行) と合っている。画像の文字は 1 行に収まっているので、証跡として有効
- 設計・互換・リソースリーク・機密情報: 修正が持ち込んだ問題は無い。変更は非公開のクラスの中だけ

## 指摘事項

### 🟡 Minor 指定の無い操作のテストが、取消の側と `null` を通っていない

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt:392`
**問題点**: コメントは「指定の無い操作 (未指定と空文字)」が対象と書いているが、テストが見るのは、確定に空文字を渡した場合だけである。取消の判定を「常に 1 行」に改変しても、カレンダー型のテスト 70 件は 1 件も落ちなかった。前回採用された指摘 (OS の文字にも 1 行の指定が掛かる) が、取消の側で再発しても気付けない。今の実装は取消も正しいので、利用者への影響は無い。
**推奨修正**: 逆の組み合わせ (`Theme(pickerConfirmText = "決める")` で、取消は `null`) も確かめる。一時のテストで、取消の OS の文字の `softWrap` が真、`maxLines` が `Int.MAX_VALUE` であることを見る形を試し、今の実装では成功し、上の改変では落ちることを確かめた。

## アクションプラン

1. (Minor、優先度は低い) 確定だけを指定した場合の確認を、既存のテストに足す
