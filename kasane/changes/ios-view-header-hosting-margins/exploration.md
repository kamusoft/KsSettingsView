# Exploration: ios-view-header-hosting-margins

## 課題 / 動機

起票元: ../ColorAnalyzer/kasane/changes/archive/2026-11-06-kmp-others-news-section-no-header/

- 何が起きたか: iOS で Section の Header に SwiftUI の View を置くと、`headerHeight` を指定しない (自動高さの) ときに、View の高さより上下で計約 20pt 高い行になる。ColorAnalyzer (KMP 版) の「その他」の画面で、中身の無い View の見出し (`Color.clear.frame(height: 14)`) で 14pt の余白を取ろうとした。iPhone 18 Pro シミュレータで測ると、見出しなしのときより約 34pt 下がっていた。Android (`Section(headerContent = { Spacer(Modifier.height(14.dp)) })`) では 14dp どおりだった
- 見込みの原因: `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift` の `applyAccessoryToListCell` の `case .swiftUI` (2499〜2507 行付近) は、`UIHostingConfiguration { factory().padding(.top, top).padding(.bottom, bottom) }` で包む。そのとき `.margins(...)` で `UIHostingConfiguration` の既定の余白を消していない。Cell 側の `ios/Sources/KsSettingsViewUI/CustomCellView.swift:76` は `.margins(.all, 0)` を付けているので、Header / Footer の View の経路だけ OS 既定の余白が残っている。余白の大きさ (上下で計約 20pt) は利用側の実測から逆算した値で、ライブラリ側では測っていない
- 利用側の該当箇所: `../ColorAnalyzer/kmp/iosApp/iosApp/Others/OthersRootView.swift` (お知らせの節)。今は `ksSection(headerHeight: 14) { … }.sectionHeader { Color.clear.accessibilityHidden(true) }` と、行の高さを `headerHeight` で固定して決めている。ライブラリが直っても、この書き方で高さは 14 のまま変わらない
- 相手に関係する理由: Android 版と iOS 版で、View の見出し (と、同じ経路なら Footer) の自動高さが揃わない。Root の Header / Footer に View を置いたときも、同じ経路を通っていれば同じ差が出る (未確認)

## 検討した選択肢 (却下案と理由を含む)
## 決定事項
## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)
## 未決の論点

- 未探索 (簡易起票)
- View の Header / Footer の `UIHostingConfiguration` に `.margins(.all, 0)` を付けて Android と揃えるか。既存の利用者の見た目が変わるため、互換性の扱い (破壊的変更とするか) を決める
- Root の Header / Footer、Footer の View など、同じ包み方をしている経路がほかにあるか

## UI 素材 (ui/references/ の一覧と注釈)
## 変更級の推奨: 未判定
