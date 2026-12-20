# セカンドオピニオン: picker-sheet-text-color (code-003)
**相方**: codex / **label**: so-code-picker-sheet-text-color-003 / **日付**: 2026-12-20 / **対象**: `abfd9ca..c496d49`

---
# レビュー結果 — picker-sheet-text-color（003 回目）

**日付** 2026-12-20  
**判定** APPROVED  
**対象** `abfd9ca..c496d49`  
**保存先** `kasane/changes/picker-sheet-text-color/review-003.md`

## サマリー

前回採用された3件を照合しました。「今年」が選択中の場合の公開コメントは Android と MAUI の両方に追記され、カレンダーのテストは同じダイアログの表示継続と開き直し後の新色を確認するようになりました。PickerCell のテストは修正前から複数選択で動いており、今回の差分で確定ボタンの表示を明示的に検証しています。実装の回帰は見つかりませんでした。指摘は検証記録の誤り1件です。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時適用）。公開 API コメントとテストコメントの記述を確認しました。
- `kasane/handbook/cross/test-execution.md`（Robolectric テストの変更、結果の報告）。カレンダー提示後の条件ベース待機と、メインルーパーを空にせず再レイアウトする手順を照合しました。
- `kasane/handbook/maui/integration-host-verification.md`（MAUI の疎通確認）。`ui/brief.md` にある tasks 5.2 の記録を参照しました。
- `android/ADR-0005` の複数選択時の確定ボタンと、`core/ADR-0018` の Store・宣言 DSL 両経路の反映テストを照合しました。

**ロードしたスキル** `ksn-review`。追加のコードレビュースキルは指定なし。  
**相手の拠り所** 該当なし。

## 確認した観点

| 前回の採用指摘 | 確認結果 |
|---|---|
| 選択中の「今年」の文字色が公開コメントにない | 解消。`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt:96` と `maui/KsSettingsView.Maui/SettingsView.cs:960` に、選択中の年の文字色が優先される旨が追記されています。`ui/verification/android-calendar-states-light.png` と一致します。 |
| PickerCell の複数選択テストの設定 | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheetTest.kt:647` と `:666` で複数選択を明示し、`:691` で確定ボタンの表示を表明しています。修正前の呼び出しも、文字列リストと `selectedIndices` を受けるオーバーロードにより複数選択でした。 |
| カレンダーの Theme 更新テストの検出力 | 解消。`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeAppearanceResolutionTest.kt:734` で同じダイアログが表示中であることを確認し、`:750` から行を再タップして、新しいダイアログに更新後の操作文字色が渡ることを確認しています。 |

- 仕様と作業範囲を照合しました。対象差分では proposal、デルタスペック、tasks、deviation、UI 証跡に差分がありません。対象のテスト修正と公開コメントに、未記録の仕様逸脱や新たな付随修正は見つかりませんでした。
- テストの観測点、待機、後片付けを静的に確認しました。カレンダーの開き直しは行タップを経由し、提示されたダイアログが保持する配色を観測します。このレビューでは描画結果の再計測やミューテーション検証は実施していません。
- 実行結果は依頼元の報告を使用しました。Android は debug・release 各 1,659 件、iOS は 18.6 で 1,269 件（1 件スキップ）と 26.0 で 1,269 件、MAUI は 633 件で、すべて失敗 0 件です。MAUI の `net10.0-android` ビルドは警告・エラーともに 0 件です。

## 指摘事項

### 🟡 Minor — 検証記録が修正前の PickerCell テストを単一選択と誤記している

**該当箇所** `verify-002.md:42`、`verify-002.md:43`、`verify-002.md:221`

**問題点** `abfd9ca` 時点の `PickerSelectionSheetTest` の該当ケースは、`items = listOf("A", "B")` と `selectedIndices` を渡しています。この組み合わせは `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerCellItemProjection.kt:168` の文字列リスト用オーバーロードを選び、委譲先の `:111` が `PickerSelectionMode.Multiple` を設定します。検証表と申し送りの記述は、当時のテストが確定ボタンのある経路を通っていたことを読み違えています。Scenario の判定は変わりません。

**推奨修正** 検証記録に訂正を追記し、修正前も複数選択だったことと、今回の差分で複数選択の明示と確定ボタンの表示アサーションが加わったことを記録してください。

## アクションプラン

- 検証記録の選択モードを訂正する。Critical 0件、Major 0件、Minor 1件、Suggestion 0件。

---

## 突き合わせ結果

ホスト側の `review-003.md` も APPROVED。前回の採用した指摘は、双方が解消と判定した。

| 採否 | 指摘 | 重大度 | 理由 |
|---|---|---|---|
| 採用 (相方のみ) | 検証記録が、修正前の PickerCell のテストを単一選択と誤記している | Minor | 依頼元がコードで確認した。下の「訂正」に記録する。コードの修正は要らない |
| 降格 (ホスト側のみ) | `ThemeAppearanceResolutionTest.kt:742` の measure / layout が既存の補助関数とほぼ重なる | Suggestion | テストのコードだけの重複で、待機の仕方が違う (キューを流さない) ため分けてある。直さない |

未解決: 0 件

### 訂正: 修正前の PickerCell のテストは複数選択で動いていた

`review-002.md` の Minor と、それを写した `verify-002.md` (サマリー・対応表・申し送り)・`second-opinion-code-002.md` の突き合わせ結果・`review-003.md` の範囲外の記述・`c496d49` のコミットメッセージは、`PickerSelectionSheetTest` の `multiColorCell()` などが単一選択の Cell で動き、表示されない確定ボタンを見ていたと書いている。これは誤り。

- `items` に文字列のリスト、`selectedIndices` に集合を渡す `PickerCell(...)` は、複数選択用の関数 (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerCellItemProjection.kt` の「文字列列から複数選択の PickerCell を構築する」) に解決され、その中で `PickerSelectionMode.Multiple` が設定される。修正前のテストも確定ボタンが表示される状態で動いていた
- ホスト側のレビューがデータクラスの `selectionMode` の既定値だけを見て判断し、依頼元が確認しないまま採用した
- `c496d49` の変更 (`selectionMode` の明示と、確定ボタンが表示されていることの表明) は、テストとして正しいので残す。Scenario の判定 (VALID) は変わらない
