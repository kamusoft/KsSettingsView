# セカンドオピニオン: cell-title-multiline (code-002)
**相方**: codex / **label**: so-code-cell-title-multiline-002 / **日付**: 2026-12-20 / **対象**: 0b5a6d5..c2f18c5 (全体は d0ae26f..c2f18c5)
---
# レビュー結果: cell-title-multiline (002 回目)

**日付**: 2026-12-20  
**判定**: APPROVED  
**対象**: 修正差分 `0b5a6d5..c2f18c5`、関連箇所の全体差分 `d0ae26f..c2f18c5`  
**保存先**: `kasane/changes/cell-title-multiline/review-002.md`  
**指摘件数**: Critical 0 / Major 0 / Minor 1 / Suggestion 0

## サマリー

前回の Major は解消しています。iOS では折り返し比率の NaN 同士を同値として扱い、同じ `Theme` の再適用で Store が通知しないことを回帰テストで確認できるようになっています。Android では、左右の文字方向が混在する複数段落の値に限り、合意した行頭のそろえ方を満たさないケースが残ります。

静的レビューとして実施し、ビルドとテストはホスト報告を参照しました。iOS 27.0 は 1311 件、iOS 17.5・18.6・26.0 の UI は各 888 件、Android は debug・release 各 1703 件、MAUI は 643 件で、失敗はすべて 0 件です。Swift 6 言語モード、Android lint、MAUI の両プラットフォーム向けビルドもエラー 0 件です。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時）と `kasane/handbook/cross/bridge-doc-comments.md`（Bridge の doc コメント）
- `kasane/handbook/cross/test-execution.md`（回帰テストと結果報告）と `kasane/handbook/cross/runtime-behavior-verification.md`（入力中の再描画とフォーカスの確認）
- `kasane/handbook/ios/swift6-language-mode-check.md`（iOS ソースの変更）と `kasane/handbook/maui/integration-host-verification.md`（C# から Native 表示までの疎通確認）
- 共通行の構造と幅配分は core/ADR-0011・0026、Android の実装は android/ADR-0002・0004、MAUI の公開型と値の受け渡しは maui/ADR-0004 と照合しました。折り返し時の幅配分はデルタスペックを判定基準とし、proposed の core/ADR-0039 を設計背景として参照しました。

ロードしたスキルは `ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill` です。相手の拠り所の節はありません。

## 確認した観点

- 前回の確定指摘に対し、iOS の `Theme` の同値判定と Store 通知の回帰テスト、`ButtonCellView` のコメント修正、`ui/brief.md` へのタスク 5.3・5.4 の確認結果の追記を確認しました。
- 値のそろえ方は `deviation.md:3` と `ui/brief.md:36` の合意に沿って、単一行、複数行、LTR・RTL、比率を未指定へ戻す経路を確認しました。
- 折り返しの描画変更が、幅配分、可変高・固定高、再利用、入力欄のフォーカスを扱う既存経路に与える影響を確認しました。MAUI の nullable 値は `SettingsView` から snapshot、Gateway、両 OS の Bridge、Native の `Theme` まで追いました。
- 提案とデルタスペックの差分、タスクの完了記録、回帰テストの観測点を確認しました。別 change の `ios-short-value-title-expands`、差し替え中の照合画像、UI の最終承認は今回の判定から除外しました。

## 指摘事項

### [🟡 Minor] Android で文字方向が異なる段落の行頭がそろわない

**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellBaseLayout.kt:535`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/WrappedValueTextView.kt:44`

**問題点**: `Gravity.START` を指定した `TextView` は、段落ごとの文字方向に従って行をそろえます。たとえば LTR の画面で、値に英語の段落とヘブライ語の段落を改行で並べ、どちらも値の列より短い場合、英語の行は左端、ヘブライ語の行は右端に付きます。その後の描画では全行に同じ移動量を適用するため、行頭のずれは残り、最も長い行が trailing の端に届くとも限りません。現行の描画テストは値ごとに段落の文字方向がそろっているため、この組み合わせを検出できません。 [AOSP の `TextView.getLayoutAlignment()`](https://android.googlesource.com/platform/frameworks/base/+/refs/heads/main/core/java/android/widget/TextView.java#10850)

**推奨修正**: 折り返した値の各行を View の読み方向に応じた同じ側にそろえてから、文字全体を trailing 側へ移動してください。段落内の文字順を保てる `TEXT_ALIGNMENT_VIEW_START` を候補にし、英語とヘブライ語の段落が混在する値で、各行の開始位置と最長行の trailing 端を描画テストで確認してください。既存の単一行と比率未指定のテストも維持してください。

## アクションプラン

1. Android の複数段落の値で行頭をそろえ、文字方向が混在する値の描画テストを追加する。

## 突き合わせ結果

ホスト側は `review-002.md` (APPROVED、Minor 2) と `verify-002.md` (VALID)。

| 指摘 | 出典 | 採否 | 対応 |
|---|---|---|---|
| iOS の 1 行に並ぶ値の位置が、指定しないときと 1 画素ほどずれる | ホストだけ (Minor) | 採用 | 1 行に収まる値は寄せずに `.right` のまま描く。Android の端数の扱いも OS の計算とそろえ、両 OS に画素の一致を見るテストを足した |
| 画面と逆向きに書く値のそろう側が両 OS で違う | ホストだけ (Minor) | 記録だけ | 日本語・英語の画面では差が出ない。差を `deviation.md` の蒸留送りに書いた |
| Android で、書く向きの違う段落を混ぜた値の行の始まりがそろわない | 相方だけ (Minor) | 降格 | 段落ごとに、その文字の読み始めの側からそろう。無理に片側へそろえると、逆向きの段落の行の始まりがばらつく |
