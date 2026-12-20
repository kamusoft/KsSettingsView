# セカンドオピニオン: picker-sheet-text-color (code-002)
**相方**: codex / **label**: so-code-picker-sheet-text-color-002 / **日付**: 2026-12-20 / **対象**: `848a066..abfd9ca` (修正の範囲は `0598d49..abfd9ca`)

---
# レビュー結果: picker-sheet-text-color (002 回目)

**日付** 2026-12-20  
**判定** APPROVED  
**対象** `848a066..abfd9ca`。修正サイクルは `0598d49..abfd9ca`。  
**指摘件数** Critical 0、Major 0、Minor 1、Suggestion 1

## サマリー

前回の採用指摘はすべて解消しています。Android カレンダーの配色テスト、両 OS の Store・宣言 DSL 経由の反映テスト、MAUI の iOS 26 互換設定の説明、重複テストの統合を確認しました。残る指摘は、Android カレンダーの公開 API の説明と、開き直しの回帰テストです。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`、`bridge-doc-comments.md`、`public-identifiers.md`。ソースコメント、Bridge の doc コメント、公開プロパティの追加に適用。
- `kasane/handbook/cross/test-execution.md`。Robolectric テストの待機と後片付け、各プラットフォームのテスト結果の扱いに適用。
- `kasane/handbook/ios/swift6-language-mode-check.md`、`kasane/handbook/maui/integration-host-verification.md`。iOS ソースと MAUI Binding・facade の変更に適用。
- `core/ADR-0018`、`core/ADR-0030`、`core/ADR-0031`、`android/ADR-0019`、`maui/ADR-0004`。Store と宣言 DSL の対称性、外観と未指定色の解決、Material3 の配色指定、MAUI の公開型と輸送を照合。

**ロードしたスキル** `ksn-review`。追加のコードレビュースキルは指定なし。  
**相手の拠り所** 該当節なし。

## 確認した観点

- **前回の Major 2 件**。Android カレンダーでは操作行の通常色・無効色と、年一覧の「今年」・選択中の年の配色をテストで確認しています。今年を選択しているときの優先順位は `deviation.md:8` の合意に従い、今年を選択している画面と、別の年を選択している画面の両方で確認しました。Android と iOS の宣言 DSL および iOS の Store に、Theme の選択面の色だけを更新して反映を確認するテストが加わっています。Android の Store 側にも更新テストがあります。
- **前回の Minor 2 件**。MAUI の公開説明に `UIDesignRequiresCompatibility` の扱いが追加されています。重複として挙がった 5 件は整理され、既定色やボタンの塗りなどの必要な表明は既存テストに残っています。
- **仕様とスコープ**。各部位の色の解決順、未指定時のフォールバック、Android の Activity 再生成、iOS の完了ボタンの描き分け、MAUI の nullable ARGB 輸送と iOS 側の同値判定を照合しました。`proposal.md` と `specs/` は実装期間中に変更されていません。
- **実行結果**。ホスト報告では、Android は debug・release 各 1,659 件、iOS は 18.6・26.0 各 1,269 件（18.6 は 1 件スキップ）、MAUI は 633 件で、いずれも失敗 0 件。MAUI の `net10.0-android` ビルドは警告・エラーともに 0 件です。本レビューは静的レビューで、ビルドとテストは再実行していません。Swift 6 ビルドは前回の記録を参照しました。修正範囲に `ios/Sources/` の差分はありません。

## 指摘事項

### [🟡 Minor] 公開 API の説明に、今年が選択中のときの文字色が抜けている

**該当箇所** `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt:92`、`maui/KsSettingsView.Maui/SettingsView.cs:956`  
**問題点** どちらの公開コメントも、年一覧の「今年」の文字に指定色が効くと説明しています。今年が選択中の年でもある場合、実際には選択中の年の文字色が優先されます。今年の日付を選んで動作を確認した利用者は、色の設定が反映されていないと判断し得ます。  
**推奨修正** 両方の公開コメントで「未選択の『今年』の文字」と明記し、選択中は選択中の年の文字色が優先される旨を添えてください。

### [🔵 Suggestion] Android カレンダーの Theme 更新テストで、開き直したダイアログの色まで確認する

**該当箇所** `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeAppearanceResolutionTest.kt:730`、`specs/cell-types-input/spec.md:62`  
**問題点** テストは開いているダイアログが旧色を保持することを確かめています。更新後の色は解決関数を直接呼んで確認しているため、行の再バインドで古い Theme を保持し、次に開いたダイアログにも旧色が渡る回帰は検出できません。現行コードでは提示時に更新後の Theme が渡ることを静的に確認しました。  
**推奨修正** 既存テストの後半で、ダイアログを閉じてから現在の行を再度タップし、新しく提示されたダイアログの `colors.actionText` が更新後の色になることを確認してください。

## アクションプラン

1. Android と MAUI の公開コメントに、今年が選択中の場合の文字色を追記する。
2. Android カレンダーの既存テストを、Theme 更新後の開き直しまで延ばす。

---

## 突き合わせ結果

ホスト側の `review-002.md` も APPROVED。前回の確定・採用した指摘は、双方が解消と判定した。矛盾する指摘は無い。新しい指摘はどれもテストとコメントの数行なので、この change の中で直す。

| 採否 | 指摘 | 重大度 | 理由 |
|---|---|---|---|
| 採用 (相方のみ) | 「今年」が選択中の年でもあるときは選択中の年の字の色になることが、Android の `Theme` と MAUI の公開 doc に無い | Minor | 画面の照合で確認した挙動と doc の説明が食い違って読める。該当箇所も特定されている |
| 採用 (ホスト側のみ) | `PickerSelectionSheetTest` の複数選択のテストが単一選択の Cell で動いている | Minor | 表示されない確定ボタンを見ている |
| 確定 (双方一致) | Android のカレンダー型の Theme 更新のテストの検出力が弱い | Suggestion | 双方が同じテストを指している。相方は開き直したあとの色、ホスト側は同じ選択面が出たままであることの表明を挙げていて、両方を足す |

降格: 0 件 / 未解決: 0 件
