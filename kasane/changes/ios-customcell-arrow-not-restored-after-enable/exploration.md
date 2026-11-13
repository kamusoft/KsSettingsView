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

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- 原因は `UIHostingConfiguration` の更新と `isUserInteractionEnabled`・`.disabled` の同時の変化か、reconfigure のアニメーションか (未確認)
- 同じ組み合わせで、組み込みの Cell (`LabelCell` など) の矢印・アクセサリにも同じことが起きるか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S / M / L (理由)

未判定 (暫定 S: iOS の CustomCell の描き直しの不具合修正で、公開 API は変わらない見込み)
