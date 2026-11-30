# レビュー結果: ios-transition-coordinator-use-after-free (001 回目)

**日付**: 2026-11-30
**判定**: APPROVED

## サマリー

待ちの後に coordinator を取り直す案 A が、決定事項の 4 分岐どおりに実装されている。Task は待つ前の coordinator を捕捉せず、秒数と公開 API も変わっていない。4 分岐・取り消し・保持しないことのテストは、こちらの改変でも狙った 1 件だけが落ち、検出力がある。残るのは、足した差し替え口の既定値 (本番の配線) をどのテストも通らないこと (Minor 1 件) と、細部の提案 2 件。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テスト実行・結果の報告)
- `kasane/handbook/cross/runtime-behavior-verification.md` (タイミングが絡む不具合の完了判定)
- `kasane/handbook/ios/swift6-language-mode-check.md` (`ios/Sources/**` を触る変更の完了判定)
- `kasane/lessons/code-review.md` (L-001: 検出力は改変して実測する)
- 決定: `kasane/decisions/ios/0005-cell-press-feedback-library-controlled-timing.md`、`kasane/decisions/cross/0027-negative-verification-fixed-wait-exception.md`
- 概念: `kasane/concepts/core/styling/cell-visual-states.md`、`kasane/concepts/ios/api/ios-native-host.md` (押下色の記述)

ロードしたスキル: 無し (`skills.code-review` は空)
相手の拠り所: 節なし

## 確認した観点

**実行した確認** (iOS 27.0 シミュレータ。改変は `ios/` の写しで行い、worktree のソースは変えていない)

- 全件テスト: 1207 件・失敗 0 (バンドル集計行 792 + 7 + 131 + 88 + 189 の合算)。`evidence/evidence.md` の iOS の件数と一致する
- `CellTouchFeedbackTimingTests` を 15 回繰り返し: 225 件実行・失敗 0 (指摘 1 の試作を含む 15 件 × 15 回)
- Swift 6 言語モードの一時設定ビルド (写し): error 0 件。`ios/Package.swift` に一時設定は残っていない
- コメント規約の lint: 禁止 0 件。要確認 1 件 (`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:2071`) は diff の外の行
- 改変して落ちること:

| 改変 | 落ちたテスト (`test_` を略) |
|---|---|
| 待つ前に取った coordinator を Task が保持する (判定には使わない) | 待つ間は戻りの遷移の情報を保持しない |
| 隠れ始めの判定を外す | 待つ間に画面が隠れ始めたら選択が残る |
| nil のとき解除しない | 待つ間に戻りの遷移が終わったら選択が解除される |
| インタラクティブでなくても完了を待つ | インタラクティブでない戻りでは遷移の途中で選択が解除される |
| 取り消しを見ない | インタラクティブな戻りが取り消されたら選択が残る |
| 完了時に解除しない | インタラクティブな戻りでは完了してから選択が解除される |
| 差し替え口の既定値を常に nil にする | **無し** (指摘 1) |

**仕様充足**

- 決定事項の 4 分岐 (隠れ始め・nil・インタラクティブでない・インタラクティブ) の順序と中身が一致。Task の捕捉は `[weak self]` だけ
- `returnDeselectDelay` は 0.08 のまま。足したメンバーは internal で、公開 API は変わらない
- `isDisappearing` と他の経路: 待つ間の再表示は Task の取り消し、待つ間のタップは `didSelectItemAt` の `pendingDeselectTask` の張り直しで外れ、古い Task が走る経路は無い
- ios/ADR-0005 (通常の戻りは途中で解除、エッジスワイプは完了して戻ったときだけ解除) に反しない
- deviation の 2 件: 差し替え口は自律決定の前倒しの判断の範囲、iOS 17.5 の 2 操作の欠けは記録あり。どちらも合意済みの差分として扱った。`exploration.md` の決定事項は変わっていない

**テスト**

- 追加は同じ対象の既存のファイルに置かれ、既存のテストとの重なり・旧い表明の残りは無い
- 収束待ちは条件ベース、「解除されないこと」は `waitForNegativeVerification` で、規約どおり。遷移の状態の差し替えは RunLoop を回す前に終わるため、実行機の速さに左右されない

**証跡**

- `evidence/crash-ab.txt` を数え直し、`evidence/evidence.md` の表 (落ちた 28 回・修正後 0 回、FREED の件数) と一致。修正後にも FREED が 23 回あり、落ちる条件に当たったうえで落ちていない
- `evidence/press-color.txt` と 3 枚の画像で、通常の戻る・エッジスワイプの完了・取り消しの修正前後が同じ
- 絶対パス・識別子の lint の検出は無い

**設計・品質**

- coordinator を取って後で使う箇所は `ios/Sources/`・`maui/` に残っていない
- `animate(alongsideTransition:completion:)` の登録は取り直した直後に同期で行われ、待ちをまたがない
- 付随修正・スコープ外の変更・過剰な抽象化は無い

## 指摘事項

### [🟡 Minor] 差し替え口の既定値 (本番の配線) をどのテストも通らない

**該当箇所**: `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:586-587`、`ios/Tests/KsSettingsViewUITests/CellTouchFeedbackTimingTests.swift:409`

**問題点**: 追加した 6 件はすべて `resolveTransitionCoordinator` を差し替えるので、本番で動く `{ $0.transitionCoordinator }` は検証されない。既定値を `{ _ in nil }` に変えても `CellTouchFeedbackTimingTests` は 14 件すべて通った (実測)。この退行が入ると、戻り始めに即座に解除され、エッジスワイプを取り消しても押下色が残らない。差し替え口はこの変更で入ったものなので、継ぎ目の本番側もここで押さえておきたい。

**推奨修正**: 差し替えずに、本物の `UINavigationController` で戻るテストを 1 件足す。作りを写しで試し、今の実装で通り、既定値を nil にすると落ちることを確かめた。

1. `controller` を `UINavigationController` の根に置いて選択を付け、`pushViewController(_:animated: false)` する
2. `popViewController(animated: true)` と `layoutIfNeeded()` の直後 (RunLoop を回す前) に、選択が残っていることを表明する。既定値が nil だと `viewWillAppear` の中で即座に解除されるので、ここで落ちる
3. `awaitDeselection` で、その後に解除されることを表明する

### [🔵 Suggestion] `isDisappearing` の説明が、増えた用途を含んでいない

**該当箇所**: `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:589`

**問題点**: コメントは「タップで遷移が起きたかの判定に使う」だけだが、この変更で戻り際の解除 (`:557`) の判定にも使うようになった。片方の用途だけを読んで代入の位置を動かすと、戻り際の判定が崩れる。

**推奨修正**: 「タップで遷移が起きたかと、戻り際の待ちの間に隠れ始めたかの判定に使う」のように、両方の用途を書く。

### [🔵 Suggestion] 差し替え口の修飾子の書き方が、同じ型の他のメンバーと違う

**該当箇所**: `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:586`

**問題点**: この型の internal の格納プロパティは `internal var` と明示されている (`:170-193`)。修飾子の無い `var` はここだけで、公開型の中では意図した可視性が読み取りにくい。

**推奨修正**: `internal var resolveTransitionCoordinator` とする。

## 所見 (指摘ではない)

- 実装のコミットは `exploration.md` の調査の 1 行 (親の override が使えるという誤った記述) を、実測に合わせて直している。合意の本体である決定事項は変わらず、乖離は `deviation.md` に記録されているので違反としない。ただし、決定事項には「テスト用の親画面が偽の遷移情報を返す形」が残っており、読むときは `deviation.md` と合わせる必要がある
- `returnDeselectDelay` の待ちそのものを外す改変では、どのテストも落ちない。待ちの有無は従来からテストが固定しておらず、この変更が持ち込んだ穴ではない
- 実機での 3 操作の確認は残っている (自律決定で報告の「確かめてほしいこと」へ送る扱い)

## アクションプラン

1. (Minor) 本物の `UINavigationController` で戻るテストを 1 件足し、差し替え口の既定値を押さえる
2. (Suggestion) `isDisappearing` のコメントに戻り際の用途を足す
3. (Suggestion) `resolveTransitionCoordinator` に `internal` を明示する
