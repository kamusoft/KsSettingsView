# レビュー結果: ios-transition-coordinator-use-after-free (002 回目)

**日付**: 2026-11-30
**判定**: APPROVED

## サマリー

review-001 の 3 件 (Minor 1・Suggestion 2) はすべて解消している。足した実際の戻る遷移のテストは、差し替え口の既定値を壊す改変 2 種で狙いどおり落ち、20 回の繰り返しで揺れなかった。修正が持ち込んだ問題は無く、新しい指摘は無い。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テスト実行・結果の報告)
- `kasane/handbook/cross/runtime-behavior-verification.md` (タイミングが絡む不具合の完了判定)
- `kasane/handbook/ios/swift6-language-mode-check.md` (`ios/Sources/**` を触る変更の完了判定)
- `kasane/lessons/code-review.md` (L-001: 検出力は改変して実測する)
- 決定: `kasane/decisions/ios/0005-cell-press-feedback-library-controlled-timing.md`、`kasane/decisions/cross/0027-negative-verification-fixed-wait-exception.md`

ロードしたスキル: 無し (`skills.code-review` は空)
相手の拠り所: 節なし

## 確認した観点

修正の範囲 `8e4e1cd..93cdff0` を見て、修正が影響する箇所だけを全体の範囲 `c198aa1..93cdff0` で確かめた。

**前回の指摘の解消**

| review-001 の指摘 | 判定 | 根拠 |
|---|---|---|
| Minor: 差し替え口の既定値をどのテストも通らない | 解消 | `ios/Tests/KsSettingsViewUITests/CellTouchFeedbackTimingTests.swift:392` の 1 件が、既定値のまま本物の `UINavigationController` で戻る。既定値を壊すと落ちる (下の表) |
| Suggestion: `isDisappearing` の説明 | 解消 | `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:589` に両方の用途がある。参照箇所 (`:557`・`:2684`) と一致 |
| Suggestion: `internal` の明示 | 解消 | 同 `:586` |

**実行した確認** (iOS 27.0 シミュレータ。改変は `ios/` の写しで行い、worktree のソースは変えていない)

- 全件テスト: 1208 件・失敗 0 (バンドル集計行 793 + 7 + 131 + 88 + 189 の合算)。`evidence/evidence.md` の iOS の件数と一致し、前回から増えたのは足した 1 件だけ
- `CellTouchFeedbackTimingTests` (15 件) を 20 回繰り返し: 300 件・失敗 0
- Swift 6 言語モードの一時設定ビルド (写し): error 0 件。`ios/Package.swift` に一時設定は残っていない
- コメント規約・絶対パス・識別子の lint: 検出 0 件
- 改変して落ちること (写しは改変後に戻し、worktree のソースと一致を確認):

| 改変 | 落ちたテスト (`test_` を略) |
|---|---|
| 差し替え口の既定値を常に nil にする | 実際の戻る遷移では戻り始めに選択が残り_その後に解除される (1 つ目の表明) |
| 差し替え口の既定値を、別の画面の遷移の情報にする | 同上 |
| 待ちの後の解除を呼ばない | 同上を含む 5 件 |
| 待つ前に取った coordinator を Task が保持する | 待つ間は戻りの遷移の情報を保持しない |
| 隠れ始めの判定を外す | 待つ間に画面が隠れ始めたら選択が残る |
| nil のとき解除しない | 待つ間に戻りの遷移が終わったら選択が解除される |
| 取り消しを見ない | インタラクティブな戻りが取り消されたら選択が残る |

**足したテスト**

- 「戻り始めに選択が残る」は、RunLoop を回す前に同期で表明するので、実行機の速さに左右されない。続く解除は条件ベースの待機で、規約どおり
- push で載せたときの待ちの Task が残っていても、戻りの `viewWillAppear` が張り直して取り消すため、後段の表明が古い Task で通ることはない
- 既存のテストとの重なりは無い (他の 6 件は差し替えた遷移の情報で分岐を、この 1 件は本番の配線を確かめる)

**仕様・記録**

- 本体の差分はコメントと `internal` の明示だけで、動作は変わらない。クラッシュの A/B と押下色の証跡を取り直さない判断は妥当で、その旨も `evidence/evidence.md` に書かれている
- `evidence/evidence.md` の件数・改変の表は実測と一致。`deviation.md`・`exploration.md` は修正の範囲で変わっていない
- 公開 API・秒数は変わらず、スコープ外の変更も無い

この回で確かめていないもの: Android・MAUI のテスト (修正の範囲に触れていない)、アプリを動かしての再現、実機。

## 指摘事項

無し。

## アクションプラン

無し。実機での 3 操作の確認は、自律決定のとおり報告の「確かめてほしいこと」に残す。
