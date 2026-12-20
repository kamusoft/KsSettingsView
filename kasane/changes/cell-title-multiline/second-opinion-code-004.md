# セカンドオピニオン: cell-title-multiline (code-004)
**相方**: codex / **label**: so-code-cell-title-multiline-004 / **日付**: 2026-12-21 / **対象**: ae56ee7..d047f16 (全体は d0ae26f..d047f16)
---
# レビュー結果 `cell-title-multiline`（004 回目）

**日付**　2026-12-21  
**判定**　APPROVED  
**対象**　`ae56ee7..d047f16` と、`d0ae26f..d047f16` の関連箇所  
**保存先**　`kasane/changes/cell-title-multiline/review-004.md`  
**指摘件数**　Critical 0 / Major 0 / Minor 1 / Suggestion 1

## サマリー

前回の Major で指摘した、Android で右から左へ書く単一行の値が列の反対側へ移る問題は解消されています。iOS は `UILabel` の `lineBreakStrategy` を幅の再計算にも渡すようになり、前回の韓国語の指摘に対応しています。Android の単一行には、OS の描画経路によって 1 px の位置差が残る条件があります。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md`（常時、ソースとテストのコメント）
- `kasane/handbook/cross/test-execution.md`（テスト結果の報告、Robolectric の描画前補正）
- `kasane/handbook/ios/swift6-language-mode-check.md`（iOS ソース変更の完了判定）
- 共通行の構造と幅配分は core/ADR-0011・0026、Android の行構造と縦位置は android/ADR-0002・0004、iOS のアクセサリ列は ios/ADR-0001 と照合しました。core/ADR-0039 は設計背景として参照し、判定にはデルタスペックと `deviation.md` を使いました。

**ロードしたスキル**　`ksn-review`、`maui-native-binding-skill`、`dotnet-test-skill`  
**相手の拠り所**　該当節なし

## 確認した観点

- Android の単一行は、段落の書字方向に応じて `Gravity.END` と同じ側へ移動します。画素比較には、LTR・RTL 両方の画面、ヘブライ文字で始まる値、単一行かつ列に余白があることの確認が加わっています。
- iOS の変更は、折り返した値の描画位置を決める幅の計算に入っています。韓国語の回帰テストは実際の描画を比較しています。RTL 画面に残る空白分の差と、折り返した値の行頭のそろえ方には `deviation.md` の合意を適用しました。`ios-short-value-title-expands` は別 change として扱いました。
- 変更された描画処理を、幅配分、複数行への切り替え、比率を未指定に戻す経路と照合しました。MAUI は `SettingsView` から snapshot、Gateway、Bridge、Native `Theme` までの比率の受け渡しを確認しました。提案とデルタスペックは修正差分の前後で同一で、画面照合の承認は `ui/brief.md` に記録されています。
- ビルドとテストはホストの実行結果を参照しました。失敗は iOS 27.0 の 1,314 件、iOS 17.5・18.6・26.0 の UI 各 891 件、Android の debug・release 各 1,704 件、MAUI の 643 件でいずれも 0 件です。`tasks.md:56` に旧 OS でのスキップ 1 件の記載があります。Swift 6 言語モード、Android lint、MAUI の両 platform TFM のビルドはエラー 0 件です。

## 指摘事項

### [🟡 Minor] Android の単一行で `BoringLayout` の丸めにより描画位置が 1 px ずれる

**該当箇所**　`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/WrappedValueTextView.kt:53`

**問題点**　左から右へ書く単一行に `BoringLayout` が選ばれ、行幅に端数がある場合、`getLineMax(0)` が返す幅は既に切り上げられています。一方、比率未指定時の `ALIGN_OPPOSITE` の描画は、描画原点の計算で行幅の端数を切り捨てます。例えば行幅が 40.4 px、値の列が 100 px なら、現在の処理は 59 px 移動し、OS の末尾揃えでは描画原点が 60 px になります。`specs/settings-view-android-ui/spec.md:93` の同一描画に対する 1 px の差です。列をまたぐ前回の問題は解消しており、この差は AOSP のソースから確認したものです。 [AOSP の `BoringLayout`](https://android.googlesource.com/platform/frameworks/base/+/refs/heads/master/core/java/android/text/BoringLayout.java#605) · [AOSP の `Layout` の描画原点](https://android.googlesource.com/platform/frameworks/base/+/HEAD/core/java/android/text/Layout.java#911)

**推奨修正**　単一行の描画を OS の末尾揃えに委ねるか、丸め前の行幅を使って OS と同じ描画原点を求めてください。画素比較に、`BoringLayout` が選ばれ、丸め前の幅に端数があることを確認できる値を加えてください。

### [🔵 Suggestion] iOS の韓国語テストで折り返しの前提を確認する

**該当箇所**　`ios/Tests/KsSettingsViewUITests/TitleWrappingTests.swift:261`

**問題点**　テストは描画の前後で右端を比較します。最初から `blockEdge` が `nil` の場合、263 行目の代入で揃え方が変わらず、同じ描画同士の比較で成功します。韓国語の値が複数行になり、補正を通っていることをテスト内で確認できると、失敗時に組版条件と補正処理を切り分けられます。

**推奨修正**　画像を取得する前に、既存の `assertWrapped` と `blockEdge == .maxXEdge` の確認を加えてください。

## アクションプラン

1. Android の `BoringLayout` で 1 px の差が出る条件を画素比較に加え、単一行の描画原点をそろえる。
2. iOS の韓国語の回帰テストに、複数行と右端への補正の前提を加える。

## 突き合わせ結果

ホスト側は `review-004.md` (APPROVED、Suggestion 1) と `verify-004.md` (VALID)。レビューの上限 (3 回) を超えた 4 回目で、オーナーの了承を得て回した。

| 指摘 | 出典 | 採否 | 対応 |
|---|---|---|---|
| Android の 1 行の値が、幅に端数があると 1 画素ずれうる | 相方だけ (Minor) | 降格 | ソースからの推定で、実測では出ていない (ホスト側の 1152 通りの描画と、API 36 の画面で画素まで一致)。出ても 1 画素で、見て分からない |
| 韓国語のテストに、折り返していることの前提を足す | 相方だけ (Suggestion) | 降格 | 直しを外すとテストが落ちることを両方で実測してある |
| iOS の右から左の画面で、空の行を含む値が端へ寄らない。離れる幅は書体の大きさで変わる | ホストだけ (Suggestion) | 記録だけ | `deviation.md` の蒸留送りに 2 点を足した |
