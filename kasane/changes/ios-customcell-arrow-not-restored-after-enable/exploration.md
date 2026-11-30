# Exploration: ios-customcell-arrow-not-restored-after-enable

## 課題 / 動機

起票元: ../KsAppKMP/kasane/changes/archive/2026-11-14-billing-module/

- 何が起きたか: iOS の CustomCell を `isEnabled: false`・`showArrow: false` で描いたあと、同じセル (同じ `cellID`) を `isEnabled: true`・`showArrow: true` に戻しても、右の矢印 (chevron) が描かれないまま残る。セルは押せる (タップの処理は届く) ので、見た目だけが「押せない行」になる。`isEnabled: true` のまま `showArrow` だけを false → true に戻したセルは、矢印が戻る
- 見つけた文脈: KsAppKMP のリファレンスアプリ (iOS) の課金のデモ。購入の途中にほかのプランの行を押せなくし (`isEnabled: false`・`showArrow: false`)、購入を取り消して戻すと、その行の矢印だけが消えたままになった。版は 0.1.0-beta.10 (KsSettingsView-SPM)。iOS シミュレータで再現。Android 版のデモでは起きていない
- 読んだ範囲 (タグ 0.1.0-beta.10、実行での確かめはしていない):
  - `ios/Sources/KsSettingsViewUI/CustomCell.swift` の `==` は `showArrow`・`isEnabled` を比べていて、変化として拾われる
  - `ios/Sources/KsSettingsViewSwiftUI/DSLDiffCalculator.swift` が `.replaceCell` を出し、`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift` の applyReplaceCell が `reconfigureItems` から `render` を呼ぶ。ここまでの取りこぼしは見当たらない
  - `ios/Sources/KsSettingsViewUI/CustomCellView.swift` の render は、`setRenderState` (`ios/Sources/KsSettingsViewUI/KsCellViewSupport.swift` で `isUserInteractionEnabled = isEnabled`) のあとに新しい `UIHostingConfiguration` を入れる
  - `ios/Sources/KsSettingsViewUI/CustomCellHostedContent.swift` は、矢印を `if showArrow { chevron }` で足し、content に `.opacity(isEnabled ? 1 : 0.38)`、行全体に `.disabled(!isEnabled)` を掛ける。`isEnabled` が変わるセルでは、矢印の追加・`.disabled` と `.opacity` の変化・`isUserInteractionEnabled` の変化が同時に起きる。この組み合わせと `UIHostingConfiguration` の更新 (configuration state 経由の更新、または reconfigure のアニメーション) が疑わしいが、仕組みは特定できていない
  - 「`isEnabled` と `showArrow` を一緒に false から true に戻す」場合のテストは無い (`ios/Tests/KsSettingsViewUITests/CustomCellTests.swift`・`ios/Tests/KsSettingsViewSwiftUITests/CustomCellDSLTests.swift`)
- 追加の観察 (2026-11-13、同じ日のうちに): 利用側でセルを `isEnabled: true` のまま `onTap: nil`・`showArrow: false` にし、淡色は content 側に不透明度 0.38 を掛けて出す形に変えても、矢印は戻らなかった。購入を始めた (押した) 行は矢印が戻り、押していないほうの行は戻らない。押していない行の content の淡色は元に戻るので、content の変化は描き直されていて、`showArrow` を false → true に戻した変化だけが描かれない。上の「`isEnabled` と `showArrow` が同時に変わるとき」という見立ては外れで、端末で 2 回の取り消しを観察した範囲では「`showArrow` を false → true に戻すと、押していない CustomCell では矢印が描き直されない」(押した行は content の文面も変わる) と見ている。ライブラリのコードでは確かめていない
- 利用側の扱い: KsAppKMP はアプリの側で回避せず (上の淡色の回避は取り下げた)、この修正を待つ。リファレンスアプリの既知の不具合として残している
- 提案する対応 (判断は KsSettingsView に委ねる): 再現テスト (`isEnabled`・`showArrow` を同時に false → true) を足して原因を特定し、iOS の CustomCell の描き直しで矢印が戻るようにする

調査 (ksn-autopilot 2026-11-30、起点 fe9ec18):

- 再現: 使い捨ての最小アプリ (DSL・`.style(.modern)`・可変高の CustomCell 3 行) で、iOS 17.5・18.6・26.0・27.0 のすべてで再現した。戻しを 1 回の更新にまとめると押していない行だけ、content → `showArrow` の 2 回に分けると押した行も矢印が消えたままになる。`isEnabled` を変えなくても、戻すまでの時間が 0.1 秒でも 1.5 秒でも起きる。同じ更新で content の見た目も変わった行だけが戻る
- 症状の中身: 矢印は場所を取っているのに描かれない (content の幅は矢印の分だけ狭まり、矢印の layer が hosting の階層に無い)。待っても現れない
- 原因: SwiftUI の `updateUIViewController` (`ios/Sources/KsSettingsViewSwiftUI/KsSettingsView.swift:422`) の中から差分が届いて `UIHostingConfiguration` を更新すると (`ios/Sources/KsSettingsViewUI/CustomCellView.swift:75`)、`if showArrow` (`ios/Sources/KsSettingsViewUI/CustomCellHostedContent.swift:39`) で挿入された矢印が、既定の遷移 (フェード) の出発点 (不透明度 0) のまま進まない。出発点に留まることは、遷移を `.offset(x: -80)` に替えると矢印が 80pt ずれた位置に留まることで確かめた (evidence/repro-matrix.txt の 3)。更新元が UIKit (SwiftUI の更新の外) なら起きない
- 区分: OS (SwiftUI) 側の挙動。ライブラリを使わない `UICollectionView` + `UIHostingConfiguration` + `updateUIViewController` だけのアプリでも、17.5・18.6・26.0・27.0 で同じになった。UIKit から同じ更新をすると 4 つの OS とも起きない。挿入する View に `.transition(.identity)` を付けると、更新元によらず 4 つの OS とも起きない
- 起票時と下調べの見立ての判定: `animatingDifferences: true` (全 Cell の更新の仕組み) は原因でない (false にしても同じだけ再現)。`isEnabled`・`.disabled`・`isUserInteractionEnabled`・選択状態・更新の分割も、必要な条件ではない
- 同じ原因で、利用者の content の中の `if` で出し入れする View も、既定の遷移のままだと描かれずに残る (4 つの OS で再現。修正後のライブラリでも残る)。矢印の出し入れに閉じる委任状の範囲の外なので、この change では直さない
- 組み込みの Cell の矢印 (`ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:195` の `makeChevronView()`) は UIKit の `UIImageView` で、SwiftUI の遷移を通らない (実測は evidence/repro-matrix.txt)

## 検討した選択肢 (却下案と理由を含む)

最小アプリで、ライブラリの写しを 1 か所ずつ変えて 18 手順 (6 条件 × 3 回) を流した結果 (修正前は 15 手順で再現):

| 案 | 結果 | 採否 |
|---|---|---|
| 矢印に `.transition(.identity)` を付ける | 再現 0 / 18 | 採用。矢印の出し入れだけに閉じ、1 行で済む |
| 矢印を常に置き、不透明度と幅 0 で隠す | 再現 0 / 18 | 却下。矢印を出さない行にも矢印の View が残り、隠すための指定 (不透明度・幅・切り取り) が増える |
| 矢印に `.transaction { $0.animation = nil }` / `disablesAnimations` | 15 / 18 | 却下。遷移そのものが残る |
| hosting のルートに `.transaction { $0.animation = nil }` | 15 / 18 | 却下。同上 |
| `contentConfiguration` の代入を `UIView.performWithoutAnimation` で囲む | 15 / 18 | 却下。効かない |
| `applyReplaceCell` の `animatingDifferences` を false にする | 15 / 18 | 却下。効かない (委任状でも対象外) |
| 差分の適用を SwiftUI の更新の外へ遅らせる | 試していない | 却下。全 Cell の更新の仕組みを変えることになり、委任状の範囲を外れる |

## 決定事項

- 自律決定 (ksn-autopilot、根拠: 優先順 1 — 委任状の前倒しの判断「矢印の出し入れに閉じて直し、矢印の出入りは即時でよい・OS 側の不具合ならライブラリの中で回避」): `ios/Sources/KsSettingsViewUI/CustomCellHostedContent.swift` の矢印に `.transition(.identity)` を付け、理由をコメントに書く。他の本体コードは変えない
- 自律決定 (ksn-autopilot、根拠: 優先順 2 — handbook の実行時挙動の検証規約): 回帰テストは `ios/Tests/KsSettingsViewSwiftUITests/CustomCellDSLTests.swift` に足す。`KsSettingsView` を `UIHostingController` + `UIWindow` に載せて `@Published` の状態を往復させ、行の矢印の位置の画素で判定する (矢印だけ、`isEnabled` と同時、の 2 件)。シミュレータの前後の比較は 26.0・27.0 で再現と解消、17.5・18.6 で解消 (再現も取れた) を `evidence/` に残す
- 見た目の照合: before/after の画像 (evidence/plans-ios27-before.png・plans-ios27-after.png・plans-ios26-before.png・plans-ios26-after.png。17.5 と 18.6 は plans-ios17-after.png・plans-ios18-after.png) を照合し 2026-11-30 自動照合 (ksn-autopilot、オーナー未確認)。違いは、戻した行に矢印が描かれることだけで、矢印の位置・大きさ・色は描かれていた行と揃っている
- 蒸留時に反映: concepts・core/cells/custom-cell.md — iOS では `showArrow` の切り替えに遷移 (フェード) が付かず即時に切り替わる。理由は、SwiftUI の `updateUIViewController` の中から `UIHostingConfiguration` を更新すると、既定の遷移を伴って挿入された View が描かれないまま残る OS 側の挙動 (17.5・18.6・26.0・27.0 で確認) を避けるため

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

なし (OS の挙動の局所的な回避で、設計の選択を拘束しない)

## 未決の論点

なし (起票時の 2 点は「課題 / 動機」の調査で答えが出た)

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S / M / L (理由)

S (決定: ksn-autopilot)。本体は 1 ファイルの 1 行 (と理由のコメント)、公開 API・データ形式・ADR の決定に触れず、戻すのも 1 行で済む
