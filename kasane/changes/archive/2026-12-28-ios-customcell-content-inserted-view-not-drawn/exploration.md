# Exploration: ios-customcell-content-inserted-view-not-drawn

## 課題 / 動機

- 何が起きたか: iOS の CustomCell で、利用者の content の中の `if` などで後から現れる View が、場所だけ取って描かれないまま残る。SwiftUI の DSL (`KsSettingsView`) で状態を変えて行を更新したときに起きる。同じ更新で content のほかの見た目も大きく変わる行では、現れることがある
- 見つけた文脈: `kasane/changes/archive/2026-11-30-ios-customcell-arrow-not-restored-after-enable/` (矢印が戻らない不具合の修正)。同じ原因だが、その change の範囲 (矢印の出し入れ) の外なので直していない。起票消化 backlog-20261130 の報告でオーナーが起票を決めた
- 再現 (担当の報告): 修正後のライブラリで、content に `if` の文字を足した使い捨ての最小アプリを iOS 17.5・18.6・26.0・27.0 のシミュレータで動かし、18 手順中 15 で再現した。アプリは残していない。実機では試していない
- 原因: SwiftUI の `updateUIViewController` (`ios/Sources/KsSettingsViewSwiftUI/KsSettingsView.swift:422`) の中から `UIHostingConfiguration` を更新すると (`ios/Sources/KsSettingsViewUI/CustomCellView.swift:75`)、その更新で挿入された View が、既定の遷移 (フェード) の出発点 (不透明度 0) のまま進まない。ライブラリを使わない最小の一覧でも 4 つの OS で同じになり、UIKit から更新すると起きない。OS (SwiftUI) 側の挙動と見ている
- 効かなかった手 (矢印での実測、18 手順中 15 で再現のまま): 矢印か hosting のルートに `.transaction` でアニメーションを切る / 代入を `UIView.performWithoutAnimation` で囲む / `applyReplaceCell` の `animatingDifferences` を false にする。詳しくは上の archive の exploration.md と evidence/repro-matrix.txt
- いまの記述: `kasane/concepts/core/cells/custom-cell.md`「更新で現れる View の描画 (iOS)」に、未手当てであることを書いてある

調査 (ksn-autopilot 2026-12-28、起点 b2dce63):

- 再現: 使い捨ての最小アプリで、content の `if`・`ForEach` の追加・まとめて出し入れする箱が、iOS 17.5・18.6・26.0・27.3 のすべてで場所だけ取って描かれずに残った (evidence/transition-matrix.txt、evidence/forms-ios27-on.png)。1 画面に 1 行だけでも同じ。17.5 だけは 1 回目に描かれ、2 回目から残ることがある
- 避け方: 出し入れされる View そのものに `.transition(.identity)` を付けると、試した形のすべて (`if`、`if` / `else` の両方、`ForEach` の追加と入れ替え、箱ごと、`.id` の変更) が 4 つの OS の全手順で描かれた。`withAnimation` の有無、content の側の `.animation` 修飾の有無でも変わらない
- 付ける場所を外すと効かない: 囲む `HStack` に付ける・出し入れする箱の中身だけに付ける・`if` / `else` の片方だけに付ける、はどれも残る (evidence/placement-ios27-on.png)。`.opacity`・`.scale` の遷移を明示しても残る
- 起きない経路: `SettingsRootStore` を UIKit から直接更新したときと、content の値は変えずに content の中の View が自分で状態を監視して出し入れするときは、既定の遷移のままでも描かれた (4 つの OS)
- 原因の箇所は起票時の見立てのまま (`ios/Sources/KsSettingsViewSwiftUI/KsSettingsView.swift` の `updateUIViewController` の中から `ios/Sources/KsSettingsViewUI/CustomCellView.swift:75` の `contentConfiguration` を更新する)
- 公開の doc コメント (`ios/Sources/KsSettingsViewUI/CustomCell.swift`) には、この挙動も避け方も書かれていなかった

## 検討した選択肢 (却下案と理由を含む)

| 案 | 採否 |
|---|---|
| 利用者が現れる View に `.transition(.identity)` を付ける、と案内する | 採用 (委任状の前倒しの判断)。4 つの OS で避けられた |
| 差分の適用を SwiftUI の更新の外へ遅らせる | 却下 (試していない)。ライブラリの更新の仕組みを変えないという委任状の判断に反する |
| ライブラリが content 全体に `.transition(.identity)` を付ける | 却下。囲む側に付けても、中で現れる View には効かない (実測) |

## 決定事項

- 自律決定 (ksn-autopilot、根拠: 優先順 1 — 委任状の前倒しの判断「避けられれば doc コメントと concepts で案内する。ライブラリの更新の仕組みは変えない」): `ios/Sources/KsSettingsViewUI/CustomCell.swift` の型の doc コメントに節を足し、症状・避け方・付ける場所・フェードなどの演出が付かないことを利用者の言葉で書く。書くのは 4 つの OS で確かめた範囲だけにする。本体の動くコードは変えない
- 自律決定 (ksn-autopilot、根拠: 優先順 4): 案内した書き方で描かれることを、`ios/Tests/KsSettingsViewSwiftUITests/CustomCellDSLTests.swift` の 3 件 (`if`、`if` / `else`、`ForEach` の追加) で押さえる。矢印のテストの足場を content にも使える形に広げて使い回す
- 蒸留時に反映: concepts・core/cells/custom-cell.md「更新で現れる View の描画 (iOS)」— content の行の「ライブラリは手当てしていない」を、現れる View に `.transition(.identity)` を付ければ描かれる (17.5・18.6・26.0・27.3 で確認) に改め、「見込みだが確かめていない」の段落を、付ける場所 (出し入れされる View そのもの。`if` / `else` は両方。囲む `HStack` や中身だけでは効かない)・フェードなどの演出が付かないこと・起きない経路 (UIKit からの更新、content の中の View が自分で状態を監視する出し入れ) に置き換える

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

なし (OS の挙動の避け方の案内で、設計の選択を拘束しない)

## 未決の論点

なし。起票時の論点のうち、Header / Footer の View は、再現の足場では状態を変えても作り直されず、同じ症状が出るかを確かめられなかった (委任の範囲では任意の確認)

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S / M / L (理由)

S (決定: ksn-autopilot)。doc コメントとテストだけで、公開 API・本体の動き・ADR の決定に触れない
