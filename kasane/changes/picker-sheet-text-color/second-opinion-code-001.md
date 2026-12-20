# セカンドオピニオン: picker-sheet-text-color (code-001)
**相方**: codex / **label**: so-code-picker-sheet-text-color-001 / **日付**: 2026-12-20 / **対象**: `848a066..d51ec52`

---
# レビュー結果: picker-sheet-text-color (001 回目)

**日付** 2026-12-20  
**判定** CHANGES_REQUESTED  
**対象** `848a066..d51ec52`  
**保存先** `kasane/changes/picker-sheet-text-color/review-001.md`

## サマリー

指摘は Major 1 件、Minor 2 件、Suggestion 1 件です。色の優先順位、未指定時のフォールバック、Bridge と MAUI の配線は、コード上で仕様と整合しています。修正を求める主な理由は、`core/ADR-0018` が必須とする Store と宣言 DSL の反映テストが揃っていないことです。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` — 常時適用。ソースとテストのコメント、公開 API の説明を確認。
- `kasane/handbook/cross/bridge-doc-comments.md` — 両 OS の Bridge DTO に追加した公開メンバーのコメントを確認。
- `kasane/handbook/cross/test-execution.md` — ホストのテスト結果、Robolectric でのカレンダー再生成と待機方法を確認。
- `kasane/handbook/ios/swift6-language-mode-check.md` と `kasane/handbook/maui/integration-host-verification.md` — iOS ソースと MAUI Binding・facade の変更に適用される検証条件を参照。
- `core/ADR-0009`・`core/ADR-0018`・`core/ADR-0030`・`core/ADR-0031`、Android の各選択面の ADR、`maui/ADR-0004`・`maui/ADR-0009` — Theme の責務、更新経路、外観別の色解決、選択面の構成、プラットフォーム固有項目の輸送を確認。

**ロードしたスキル** `ksn-review`。追加のコードレビュースキルは指定なし。  
**相手の拠り所** 該当節なし。

## 確認した観点

- 各選択面の色の優先順位、未指定時の互換性、色の役割の独立性、`androidButtonColor` の優先範囲、iOS の互換設定による完了ボタンの分岐を照合した。
- Theme の同値判定、更新後の再提示と Android の Activity 再生成、Bridge の ARGB と未指定値の変換、MAUI の Android 専用項目の扱いを確認した。
- `proposal.md`、デルタスペック、`ui/brief.md` は指定差分で変更されていない。`deviation.md` の記録は合意済み差分として照合した。
- ホスト報告では、Android は debug・release 各 1,659 件で失敗 0、iOS は 18.6・26.0 各 1,268 件で失敗 0（18.6 は 1 件スキップ）、MAUI は 633 件で失敗 0。MAUI の `net10.0-android`・`net10.0-ios` ビルドは警告・エラーともに 0。レビューは静的読解で行い、Swift 6 言語モードでの一時設定ビルドの結果は提供情報から確認できていない。

## 指摘事項

### [🟠 Major] 選択面の色を更新する Store と宣言 DSL の対称テストが揃っていない

**該当箇所** `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeAppearanceResolutionTest.kt:678`、`ios/Tests/KsSettingsViewUITests/InputCellsTests.swift:1834`、`ios/Tests/KsSettingsViewUITests/PickerSelectionScreenTests.swift:513`

**問題点** `core/ADR-0018` は、動的に反映されるプロパティに Store と宣言 DSL の両経路のテストを求めている。Android の追加テストは `store.applyTheme` から選択面の開き直しまでを確認する。iOS の追加テストは Cell View の `render` を直接呼んでおり、Store から表示中の行へ Theme が届く経路を通らない。今回の色だけを変えたとき、Compose・SwiftUI の再評価から次に開く選択面まで届くことを確かめるテストは両 OS とも見当たらない。既存のスクロールバーや背景色の Theme 更新テストでは、この色の更新が途中で落ちても検出できない。

**推奨修正** 既存の Theme 更新テストを拡張し、Android の Compose DSL と iOS の SwiftUI DSL で選択面の色だけを変え、次に開いた選択面のボタン色を確認する。iOS は Store 経由でも同じ結果を確かめる。Theme は構造差分を通らないため、DSL の再評価から `applyTheme` へ渡る経路で検証する。

### [🟡 Minor] Android のカレンダーで「今年」と選択中の年の色を使い分けるテストがない

**該当箇所** `tasks.md:21`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:449`、`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialogTest.kt:658`

**問題点** タスク 1.5 は「今年」が選択中の年でもあるときに、選択中の年の文字色が使われることのテストを求めている。追加テストが確認するのは `PickerDialogColors` の値までで、年の一覧は開いていない。たとえば `currentYearContentColor` に強調色を渡し続けたり、`selectedYearContentColor` に操作の文字色を誤って渡したりしても、追加テストの期待値はすべて成立する。

**推奨修正** 操作の文字色と選択中の年の文字色に異なる値を使い、年一覧で「今年」が未選択の場合と選択中の場合の両方を回帰テストで確認する。

### [🟡 Minor] MAUI の公開 API の説明に iOS 26 の互換設定が反映されていない

**該当箇所** `maui/KsSettingsView.Maui/SettingsView.cs:954`、`maui/KsSettingsView.Maui/SettingsView.cs:973`

**問題点** `PickerConfirmButtonColor` の XML コメントでは、iOS 26 以降の PickerCell とホイールの完了にこの色が効くと説明している。実装では、`UIDesignRequiresCompatibility` を `true` にした iOS 26 のアプリでは完了が文字で描かれ、`PickerAccentTextColor` が適用される。MAUI 利用者が補完や API リファレンスだけを読むと、設定先を誤る。

**推奨修正** 両プロパティの説明を iOS の `Theme` と揃え、iOS 26 の互換設定で完了が文字になる場合に効くプロパティを明記する。

### [🔵 Suggestion] iOS の未指定時の色を確認するテストを既存ケースにまとめる

**該当箇所** `ios/Tests/KsSettingsViewUITests/PickerSelectionScreenTests.swift:332`、`ios/Tests/KsSettingsViewUITests/PickerSelectionScreenTests.swift:341`、`ios/Tests/KsSettingsViewUITests/PickerSelectionScreenTests.swift:357`

**問題点** 追加した表形式のテストは、Cell 固有色を使う単一選択の取消と、Theme の強調色を使う複数選択の取消・完了を、既存テストと同じ入口から再度確認している。追加分には、CellStyle を含む各段と選択印についての確認もある。

**推奨修正** 既存のナビゲーションバーのテストに各段のケースと選択印の表明を取り込み、タイトル色の表明も維持する。

## アクションプラン

1. Android と iOS の Store・宣言 DSL 経路で、Theme の色を変更してから開いた選択面を確認する回帰テストを揃える。
2. Android カレンダーで「今年」の選択状態による文字色の切り替えをテストする。
3. MAUI の公開コメントを修正し、iOS の未指定時テストの重複を整理する。

---

## 突き合わせ結果

ホスト側の `review-001.md` (CHANGES_REQUESTED) と突き合わせた。矛盾する指摘は無い。

| 採否 | 指摘 | 重大度 | 理由 |
|---|---|---|---|
| 確定 (双方一致) | Android のカレンダー型の「今年」と選択中の年の字、操作行の字の配線にテストが無い | Major | 相方は Minor、ホスト側は Major。高い方を採る (Scenario に対応するテストが無く、tasks 1.5 のチェックが実態と合わない) |
| 採用 (相方のみ) | Theme の色だけを変えたときに、次に開く選択面へ届くことのテストが、宣言 DSL の経路 (両 OS) と iOS の Store の経路に無い | Major | `kasane/decisions/core/0018-store-dsl-path-result-symmetry.md` が、動的に反映する項目を足すときに Store と DSL の両経路の反映テストを義務にしている。ホスト側の見逃しとして扱う |
| 確定 (双方一致) | MAUI の公開 doc に、iOS 26 で `UIDesignRequiresCompatibility` を true にしたアプリの完了の扱いが無い | Minor | 該当箇所も推奨修正も同じ |
| 確定 (双方一致) | 足したテストの一部が既存のテストと重なる | Minor | 相方は iOS の 1 件を Suggestion、ホスト側は両 OS の 5 件を Minor。高い方と広い方を採る |

降格: 0 件 / 未解決: 0 件
