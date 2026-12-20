# セカンドオピニオン: cell-title-multiline (code-001)
**相方**: codex / **label**: so-code-cell-title-multiline-001 / **日付**: 2026-12-20 / **対象**: d0ae26f..0b5a6d5
---
# レビュー結果: cell-title-multiline (001 回目)

**日付**: 2026-12-20  
**判定**: CHANGES_REQUESTED  
**対象**: `d0ae26f..0b5a6d5`  
**保存先**: `kasane/changes/cell-title-multiline/review-001.md`  
**指摘件数**: Critical 0 / Major 1 / Minor 2 / Suggestion 0

## サマリー

iOS では `cellTitleWrapRatio` が `NaN` のとき、同じ `Theme` を渡すたびに一覧の再構成とレイアウトの無効化が発生するため、修正を求めます。両 OS で、折り返した値の各行が画面の読み方向に応じた末尾にそろわないケースもあります。

静的レビューとして実施しました。テストとビルドの結果はホスト報告に基づきます。iOS 27.0 は 1307 件、iOS 17.5・18.6・26.0 の UI は各 884 件（`tasks.md` にスキップ 1 件の記録あり）、Android は debug・release 各 1699 件、MAUI は 643 件で、いずれも失敗 0 件です。Swift 6 言語モード、Android lint、MAUI の両 TFM のビルドもエラー 0 件です。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時）、`kasane/handbook/cross/bridge-doc-comments.md`（Bridge の公開メンバーの doc コメント）
- `kasane/handbook/cross/test-execution.md`（テストの追加と結果報告）、`kasane/handbook/ios/swift6-language-mode-check.md`（iOS ソース変更）
- `kasane/handbook/maui/integration-host-verification.md`（C# から Native 表示までの疎通確認）
- 共通行の構造と幅配分は core/ADR-0011・0026、ios/ADR-0001、android/ADR-0002・0004 と照合。core/ADR-0039 は proposed のため、判定にはデルタスペックを適用。

適用したスキルは `ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill`。相手の拠り所の節はありません。

## 確認した観点

- 未指定・非有限値・範囲外の解決、`Theme` の同値判定、値の有無・明示改行・入力欄に応じた幅配分。
- 可変高と固定高、表示中の幅・内容・`Theme` の変更、再利用時の状態復元、入力欄のフォーカス維持。
- MAUI の BindableProperty から snapshot、Gateway、両 OS の Bridge への nullable 値の受け渡し。
- 実装とテストの対応、承認済み仕様の差分、タスクの完了記録。`deviation.md` の合意済み差分、別 change の `ios-short-value-title-expands`、UI の最終承認は判定対象から除外。

## 指摘事項

### [🟠 Major] iOS で `NaN` を含む同じ `Theme` が毎回再適用される

**該当箇所** `ios/Sources/KsSettingsViewUI/Theme.swift:301`、`ios/Sources/KsSettingsViewUI/SettingsRootStore.swift:341`、`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:470`

**問題点** `Double.nan` は自分自身との `==` が `false` になるため、`Theme(cellTitleWrapRatio: .nan)` も自分自身と等しくなりません。SwiftUI の更新時に同じ `Theme` が渡ると、Store の同値スキップを通過し、描画上の指定が変わっていないのに一覧の項目が再構成され、レイアウトも無効化されます。追加テストは `NaN` が描画時に未指定へ解決されることを確認していますが、同じ値の再適用による通知は検査していません。

**推奨修正** 入力値の保持はそのままにし、`cellTitleWrapRatio` の比較では両辺が `NaN` の場合も同値として扱ってください。同じ `Theme` の再適用で `store.$theme` が通知されず、`NaN` から有限値や `nil` への変更は通知されることを回帰テストで確認してください。

### [🟡 Minor] 折り返した値が画面の末尾側にそろわない

**該当箇所** `ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:143`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellBaseLayout.kt:265`

**問題点** デルタスペックは、折り返した `valueText` の各行を trailing 側にそろえると定めています。iOS の `.right` は物理的な右寄せなので、RTL 画面で値の列が左に来ても、短い行は列の右端に付きます。Android の `Gravity.END` は段落の書字方向で解決されるため、LTR 画面にアラビア語などの RTL の値を表示すると、行が列の左端に付きます。既存の揃え方のテストはこの組み合わせを検出できません。[Apple の RTL ガイド](https://developer.apple.com/videos/play/wwdc2022/10107/)、[AOSP の TextView 実装](https://raw.githubusercontent.com/aosp-mirror/platform_frameworks_base/android-14.0.0_r1/core/java/android/widget/TextView.java)、[AOSP の Layout 実装](https://android.googlesource.com/platform/frameworks/base/+/master/core/java/android/text/Layout.java)

**推奨修正** 複数行になる値は、段落ではなく View のレイアウト方向から揃える辺を決めてください。iOS では実効レイアウト方向に応じて `.left` と `.right` を切り替え、Android では `TEXT_ALIGNMENT_VIEW_END` を使えます。RTL の画面と、画面とは逆方向の文字列を含む値で、短い最終行の位置を確認してください。

### [🟡 Minor] 完了済みの画面検証を照合記録から追えない

**該当箇所** `tasks.md:50`、`tasks.md:51`、`ui/brief.md:41`

**問題点** タスクには未指定の Sample の変更前後の画素比較と、MAUI の両 OS での表示中の変更・解除が完了済みとあります。`ui/brief.md` には未指定の Sample の比較結果がなく、収録済みの MAUI の画像 8 枚も照合記録から参照されていません。このため、タスクのチェックから比較条件と結果を追えません。

**推奨修正** 未指定の Sample は両 OS の比較対象コミット、画面、画素差の結果を記録してください。MAUI は既存の画像を指定前・指定・変更・解除の順に参照し、両 OS で観測した結果を添えてください。

## アクションプラン

1. iOS の `NaN` の同値判定を修正し、Store の通知抑制を回帰テストで確認する。
2. 両 OS で折り返した値の末尾揃えを修正し、レイアウト方向と段落方向が異なる場合も検証する。
3. 未指定の Sample と MAUI の照合記録を補う。

## 突き合わせ結果

ホスト側は `review-001.md` (CHANGES_REQUESTED) と `verify-001.md` (INVALID、❌ 1 件)。

| 指摘 | 出典 | 採否 | 対応 |
|---|---|---|---|
| iOS で NaN を持つ `Theme` が自分自身と等しくない | 両方 (Major) | 確定 | `Theme` の `==` で NaN どうしを等しいとみなし、`Theme` の等価と Store の通知のテストを足した |
| 折り返した値が画面の末尾側にそろわない組み合わせがある | 相方だけ (Minor) | 採用 | 同じ日にオーナーが行のそろえ方を変えた (`deviation.md`)。行の始まりをそろえてかたまりを trailing の端に付ける形にし、画面と逆向きの文字・右から左へ並べる画面のテストを足した |
| 5.3 と 5.4 の結果の記録がない | 両方 (Minor) | 確定 | `ui/brief.md` に書いた |
| `ButtonCellView` のコメントが折り返した行に合わない | ホストだけ (Suggestion) | 採用 | コメントを直した |
| ほかの数値の項目 (`cellIconSize` など) の NaN も同じ循環になる | ホストだけ (補足) | この change では直さない | この change の前からある問題で、描画での NaN の扱いも決まっていないため、別の起票にするかをオーナーに諮る |
