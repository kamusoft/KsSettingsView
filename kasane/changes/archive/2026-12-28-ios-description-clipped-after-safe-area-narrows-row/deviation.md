# Deviation: ios-description-clipped-after-safe-area-narrows-row

- [付随修正] `ios/Sources/KsSettingsViewUI/KsListCellBase.swift` の `setArrangedViewHidden(_:_:)` (新設) と、それを使う icon・Cell 級アクセサリ・description の出し入れ (`CellBaseLayout.swift` の description を含む): stack に並ぶ View の `isHidden` をアニメーションなしで切り替える。テストは `UnifyCellCommonFieldsTests` に 1 件足した。理由: iOS 17.5 で画面を回すと、回転のアニメーションの中で描いた行の高さに description が入らず、title が見えず description が切れたまま残る。この change が直す「横向きの画面で行の文字が切れる」と同じ症状が、幅の判定だけでは残るため (2026-12-28)
