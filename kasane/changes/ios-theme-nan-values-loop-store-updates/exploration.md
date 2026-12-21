# Exploration: ios-theme-nan-values-loop-store-updates

## 課題 / 動機

iOS で `Theme` の数値の項目に NaN を渡すと、`SettingsRootStore` を監視する SwiftUI の画面で、更新と再評価が止まらなくなる。

- 見つけた場面: `cell-title-multiline` の独立レビュー (`kasane/changes/archive/2026-12-21-cell-title-multiline/review-001.md`、2026-12-20)。`cellTitleWrapRatio` で見つかり、`cellIconSize` でも同じ循環になることをレビューが確かめた
- 仕組み: `ios/Sources/KsSettingsViewUI/Theme.swift` の `==` が数値をそのまま比べるので、NaN を持つ `Theme` は自分自身とも等しくない。`ios/Sources/KsSettingsViewSwiftUI/KsSettingsView.swift` の「`store.theme != theme` なら適用」と、`ios/Sources/KsSettingsViewUI/SettingsRootStore.swift` の `applyTheme` の「同値なら何もしない」がどちらも効かず、適用 → 通知 → 親の View の再評価、が繰り返される
- 起きる条件: 親の View が `@ObservedObject` などで store を監視し、`KsSettingsView(store:).theme(_:)` に NaN を含む `Theme` を渡したとき。親が監視しない画面と DSL 方式では循環しない。Android と MAUI は NaN どうしを等しいとみなす比較なので起きない
- `cellTitleWrapRatio` だけは、`titleWrapRatioEqual` で NaN どうしを等しいとみなす形に直してある。ほかの数値の項目は前からの動きのまま残っている
- icon size の NaN は「未指定として扱う」のが公開の契約 (`kasane/concepts/core/styling/style-resolution.md` の「icon size / radius」) で、描画は契約どおりになるが、更新が止まらない

## 検討した選択肢 (却下案と理由を含む)

なし (未検討)。`cellTitleWrapRatio` と同じく、NaN どうしを等しいとみなす比較をほかの数値の項目にも使う形が考えられる。

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- どの項目を直すか。`==` で数値をそのまま比べているのは `rowHeight`・`headerFontSize`・`headerHeight`・`footerFontSize`・`cellTitleFontSize`・`cellIconSize`・`cellIconRadius`・`sectionMargin`・`sectionCornerRadius`・`sectionBorderWidth`。循環を実測したのは `cellIconSize` だけ
- `CellStyle` や Cell の値にも同じ比較があるか。あれば、差分の計算で毎回「変わった」と判定されないか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
