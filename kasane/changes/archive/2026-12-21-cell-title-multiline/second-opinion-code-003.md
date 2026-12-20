# セカンドオピニオン: cell-title-multiline (code-003)
**相方**: codex / **label**: so-code-cell-title-multiline-003 / **日付**: 2026-12-21 / **対象**: c2f18c5..ae56ee7 (全体は d0ae26f..ae56ee7)
---
# レビュー結果 `cell-title-multiline`（003 回目）

**日付**　2026-12-21  
**判定**　CHANGES_REQUESTED  
**対象**　修正差分 `c2f18c5..ae56ee7` と、全体差分 `d0ae26f..ae56ee7` の関連箇所  
**保存先**　`kasane/changes/cell-title-multiline/review-003.md`  
**指摘件数**　Critical 0 / Major 1 / Minor 0 / Suggestion 0

## サマリー

iOS は、1 行に収まる値を従来と同じ右揃えで描くようになり、折り返した値の行末に空白が残る場合も、見える文字を右端に寄せる処理と回帰テストが入りました。Android は左から右へ書く単一行の値で端数処理を修正しましたが、右から左へ書く単一行の値では、比率を指定するだけで値が列の反対側へ移ります。1 行に並ぶときの見た目を維持する契約に関わるため、修正を求めます。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時）と `kasane/handbook/cross/bridge-doc-comments.md`（Bridge の公開コメント）
- `kasane/handbook/cross/test-execution.md`（テスト結果と Robolectric の描画アサーション）と `kasane/handbook/cross/runtime-behavior-verification.md`（入力中の再描画とフォーカス）
- `kasane/handbook/ios/swift6-language-mode-check.md`（iOS ソースの変更）と `kasane/handbook/maui/integration-host-verification.md`（C# から Native 表示までの疎通）
- 共通行の構造と幅配分は core/ADR-0011・0026、Android の行構造・縦揃え・入力欄は android/ADR-0002・0004・0014、MAUI の公開型と輸送は maui/ADR-0004・0009 と照合しました。比率指定時の判定にはデルタスペックと `deviation.md` を使い、proposed の core/ADR-0039 は設計背景として参照しました。

ロードしたスキルは `ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill` です。

## 確認した観点

- `second-opinion-code-002.md` の突き合わせ結果に沿って、単一行の画素一致と iOS の行末空白の修正を、描画経路と回帰テストで確認しました。折り返した値の行頭の揃え方には `deviation.md` の合意を適用しました。
- 描画位置の変更が、幅配分、可変高・固定高、再利用、比率を未指定に戻す経路に及ぼす影響を追いました。入力欄のフォーカスを扱う既存経路と、MAUI の `SettingsView` から snapshot、Gateway、Bridge、Native `Theme` までの値の受け渡しも確認しました。
- 提案とデルタスペックに実装期間中の差分がないことを確認し、`tasks.md` の完了記録をテストと照合しました。
- 静的レビューです。ホスト報告では iOS 27.0 が 1,313 件、iOS 17.5・18.6・26.0 の UI が各 890 件、Android が debug・release 各 1,704 件、MAUI が 643 件で、失敗は 0 件です。`tasks.md:56` にスキップ 1 件の記載があります。Swift 6 言語モード、Android lint、MAUI の両 platform TFM のビルドはエラー 0 件です。

## 指摘事項

### [🟠 Major] Android で右から左へ書く単一行の値が、比率の指定だけで列の反対側へ移る

**該当箇所**　`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellBaseLayout.kt:535`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/WrappedValueTextView.kt:54`、`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/TitleWrappingTest.kt:238`

**問題点**　RTL 対応を宣言したアプリの LTR 画面で、短い title `通信` と、列幅に余裕を残して 1 行に収まるヘブライ語の値 `שלום` を表示する場合です。比率未指定時の `Gravity.END` は、右から左へ書く段落を値の列の左側に置きます。比率を指定すると `Gravity.START` が同じ段落を右側に置き、`getLineRight(0)` は `layout.width` を返すので、描画時の移動量も 0 になります。位置の差は 1 画素の丸め誤差に収まらず、値の列の余白幅に相当します。これは `specs/settings-view-android-ui/spec.md:93` の、両方が 1 行に収まる場合は見た目が指定なしと同じという契約に反します。追加テストでヘブライ文字を含む値はいずれも `Wi-Fi` で始まるため、段落全体が右から左になるケースを検出できません。 [AOSP `TextView.getLayoutAlignment()`](https://android.googlesource.com/platform/frameworks/base/+/refs/heads/main/core/java/android/widget/TextView.java#10851) · [AOSP `Layout.getLineRight()`](https://android.googlesource.com/platform/frameworks/base/+/master/core/java/android/text/Layout.java#1967)

**推奨修正**　実際に 1 行に収まった値には、比率未指定時と同じ `Gravity.END` の描画を使い、複数行になった値に文字のかたまりを寄せる処理を適用してください。既存の画素比較に、RTL 対応を有効にした LTR 画面と、段落の先頭がヘブライ文字の短い値を加えてください。値が 1 行で、値の列に余白があることも前提として確認してください。

## アクションプラン

1. Android の単一行の値が、段落の書字方向にかかわらず比率未指定時と同じ位置に描かれるよう修正し、画素比較の回帰テストを拡張する。

## 突き合わせ結果

ホスト側は `review-003.md` (CHANGES_REQUESTED、Minor 2) と `verify-003.md` (INVALID、❌ 1 件)。1 件目は、ホスト側が途中で相方の指摘を目にしたと断っているため、完全に独立した一致とは数えない。

| 指摘 | 出典 | 採否 | 対応 |
|---|---|---|---|
| Android で、右から左へ書く 1 行の値が、比率の指定だけで列の反対側へ移る | 両方 (相方 Major・ホスト Minor、verify の ❌) | 確定 (Major) | 1 行の値は、段落の書字方向の終わりの側へ寄せる。画素の比較に、ヘブライ文字で始まる値と右から左へ並べる画面を足した |
| iOS の行末の空白の修正が韓国語で効かない | ホストだけ (Minor) | 採用 | 組み直しに label の `lineBreakStrategy` を渡し、韓国語の値のテストを足した |
| iOS の右から左の画面で、空白 1 つ分の離れが残る | ホストだけ (Minor) | 記録だけ | 文字は欠けず行の始まりもそろう。`deviation.md` の蒸留送りに書いた |
