# Exploration: ios-customcell-content-inserted-view-not-drawn

## 課題 / 動機

- 何が起きたか: iOS の CustomCell で、利用者の content の中の `if` などで後から現れる View が、場所だけ取って描かれないまま残る。SwiftUI の DSL (`KsSettingsView`) で状態を変えて行を更新したときに起きる。同じ更新で content のほかの見た目も大きく変わる行では、現れることがある
- 見つけた文脈: `kasane/changes/archive/2026-11-30-ios-customcell-arrow-not-restored-after-enable/` (矢印が戻らない不具合の修正)。同じ原因だが、その change の範囲 (矢印の出し入れ) の外なので直していない。起票消化 backlog-20261130 の報告でオーナーが起票を決めた
- 再現 (担当の報告): 修正後のライブラリで、content に `if` の文字を足した使い捨ての最小アプリを iOS 17.5・18.6・26.0・27.0 のシミュレータで動かし、18 手順中 15 で再現した。アプリは残していない。実機では試していない
- 原因: SwiftUI の `updateUIViewController` (`ios/Sources/KsSettingsViewSwiftUI/KsSettingsView.swift:422`) の中から `UIHostingConfiguration` を更新すると (`ios/Sources/KsSettingsViewUI/CustomCellView.swift:75`)、その更新で挿入された View が、既定の遷移 (フェード) の出発点 (不透明度 0) のまま進まない。ライブラリを使わない最小の一覧でも 4 つの OS で同じになり、UIKit から更新すると起きない。OS (SwiftUI) 側の挙動と見ている
- 効かなかった手 (矢印での実測、18 手順中 15 で再現のまま): 矢印か hosting のルートに `.transaction` でアニメーションを切る / 代入を `UIView.performWithoutAnimation` で囲む / `applyReplaceCell` の `animatingDifferences` を false にする。詳しくは上の archive の exploration.md と evidence/repro-matrix.txt
- いまの記述: `kasane/concepts/core/cells/custom-cell.md`「更新で現れる View の描画 (iOS)」に、未手当てであることを書いてある

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- 差分の適用を SwiftUI の更新の外へ遅らせれば直るか (試していない)。全 Cell の更新の仕組みを変えることになり、表示の同期の決定 (core/ADR-0010) や、更新の順序・表示が 1 拍遅れることへの影響を確かめる必要がある
- 利用者が content の側で `.transition(.identity)` を付ければ避けられるか (矢印と最小の一覧では確認済み、content では未確認)。避けられるなら、ライブラリで直さずに文書で案内する手もある
- 同じく `UIHostingConfiguration` を使う Header / Footer の View でも起きるか (未確認)
- MAUI の iOS など、SwiftUI の更新を経ない経路では起きないか (未確認。最小の一覧では、UIKit からの更新で起きなかった)

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S / M / L (理由)

未判定 (ライブラリで直すなら全 Cell の更新の仕組みに触れる見込みで、矢印の修正より重い)
