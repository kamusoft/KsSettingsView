# Exploration: stale-code-comments-and-dead-constraint

## 課題 / 動機

2026-09-26 の ksn-drift ディープ検証で、概念ドキュメントとコードを照合する途中に、挙動には影響しないコード側の古いコメントと死にコードが 3 件見つかった。drift はコードを修正しないため、ここに積む。

1. **ButtonCell の title 幅についてのコメントが実装と逆**: `ios/Sources/KsSettingsViewUI/ButtonCellView.swift` の `titleAlignment` 反映部のコメントは「`titleLabel` 自体は title 列で残り領域を吸って広がるため、内側で alignment が効く」と書いている。一方で core/ADR-0026 と `ios/Tests/KsSettingsViewUITests/CellRowWidthAllocationTests.swift` (「title はコンテンツ幅を保つ」) は、`valueText` がある行の title はコンテンツ幅になり、余りは value label が吸うと定めている。`ios/Sources/KsSettingsViewUI/CellBaseLayout.swift` の value label のコメントもそちらと一致する。概念ドキュメント `kasane/concepts/core/cells/basic-cells.md` の「alignment が視覚に出るのは `valueText` を持たない行に限る」もテストと一致している
2. **使われていない制約プロパティ**: `ios/Sources/KsSettingsViewUI/KsListCellBase.swift` の `stackHMinHeightConstraint` は宣言だけで、どこからも参照されない。コメントが指す `applyMinHeight(_:)` も存在しない
3. **KsWheelView の KDoc が古い**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt` の `KsWheelStyle` と `KsWheelView` の KDoc が「将来 DatePicker のホイール版へ再利用する / 展開する前提」と書いている。実際には DatePicker の Spinner 3連ホイール (android/ADR-0009) と TimePicker の時・分ホイール (android/ADR-0018) で既に使われており、同じファイルの別の KDoc は ADR-0009 での利用に触れている。概念ドキュメント `kasane/concepts/core/cells/number-picker-selection-surface.md` は 2026-09-26 に現状へ更新済み

調査 (ksn-sweep 2026-10-18、起点 d3dba0e): 3 件とも記述どおりで、いずれも挙動に影響しない。

1. コメントが実装と逆であることを確認した。`ios/Sources/KsSettingsViewUI/ButtonCellView.swift:53-56` は「`titleLabel` 自体は title 列で残り領域を吸って広がる」と書くが、残り領域を吸うのは value label である (`ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:143`)。テストも title をコンテンツ幅として確かめている (`ios/Tests/KsSettingsViewUITests/CellRowWidthAllocationTests.swift:8-9`, `:49`)。概念側の記述は `kasane/concepts/core/cells/basic-cells.md:41` (core/ADR-0026)
2. `ios/Sources/KsSettingsViewUI/KsListCellBase.swift:117-119` の `stackHMinHeightConstraint` は private で、参照は宣言だけ (ios/・android/・maui/ を名前で検索して宣言行以外に 0 件)。コメントが指す `applyMinHeight(_:)` もリポジトリに無い。最小行高の意図は別の経路で満たされている: `applyCellBaseLayout` が `KsCellViewSupport.applyEffectiveHeight` を呼び (`ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:128`)、contentView に `>=` 実効高さ (可変行) か `==` 実効高さ (固定行) の制約を priority 999 で張る (`ios/Sources/KsSettingsViewUI/KsCellViewSupport.swift:264-292`)。実効高さは `minRowHeight` (48pt) で下限が守られる (`ios/Sources/KsSettingsViewUI/EffectiveStyle.swift:268-279`)。stackH は contentView の四辺に貼られている (`ios/Sources/KsSettingsViewUI/KsListCellBase.swift:194-201`) ので、contentView の最小高さがそのまま stackH の最小高さになる。既存テスト `ios/Tests/KsSettingsViewUITests/KsCellViewSupportTests.swift:114-136` がこの経路を確かめている
3. `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt:29-30` (`KsWheelStyle`) と `:76` (`KsWheelView`) が「将来 DatePicker のホイール版へ再利用する / 展開する前提」と書く。実際には `KsWheelView(` を `DateSelectionSheet.kt`・`TimeSelectionSheet.kt`・`NumberSelectionSheet.kt` が呼んでおり、同じ KDoc の `:79-80` は ADR-0009 での利用に触れている。android/ADR-0007 の「将来 DatePicker へ展開する前提」は決定時点の方針で、展開は android/ADR-0009 (DatePicker 3連ホイール)・android/ADR-0018 (TimePicker) で済んでいる

## 検討した選択肢 (却下案と理由を含む)

- 3 件を 1 つの change でまとめて直す (採りたい直し方): 1 は括弧書きを「`valueText` がある行では title はコンテンツ幅で余りは value label が吸うため、alignment が見えるのは `valueText` の無い行に限る (core/ADR-0026)」の趣旨へ書き換え、2 は private プロパティとコメントの 3 行を削除し、3 は 2 か所の KDoc を「NumberPicker の単独ホイール・DatePicker の3連ホイール (android/ADR-0009)・TimePicker の時・分ホイール (android/ADR-0018) で共有する汎用部品のため」の現在形へ書き換える。触るファイルは 3 つ、公開 API・挙動は変わらず、既存テストの通過で担保できる。ただし 3 件はそれぞれ別の能力 (concepts の basic-cells / cell-row-layout、cell-row-layout、number-picker-selection-surface) に属し、ksn-sweep のゲートの同梱条件 ①「単一の能力内に閉じる」を満たさないため、実装せずに止めた
- 能力ごとに change を分ける (iOS の 1・2 は cell-row-layout にまとめられる、3 は Android の選択面): ゲートは満たすが、コメント 2 か所と未使用プロパティ 1 つのために change を 2 つ回すことになり、手間に見合わない
- 2 の制約を「生かす」(stackH 自体に最小高さ制約を張る): contentView 側の制約と二重になり、CustomCell 等の高さ補正 (`preferredLayoutAttributesFitting`) との相互作用を新たに確かめる必要が出る。意図は既に満たされているので採らない

## 決定事項

- オーナー決定 (2026-10-18): 選択肢 A。3 件を 1 つの change で直す。直す範囲は次の 3 ファイル (公開 API・挙動は変えず、既存テストの通過で担保する)
  1. `ios/Sources/KsSettingsViewUI/ButtonCellView.swift`: `titleAlignment` 反映部のコメントの括弧書きを「`valueText` がある行では title はコンテンツ幅で余りは value label が吸うため、alignment が見えるのは `valueText` の無い行に限る (core/ADR-0026)」の趣旨へ書き換える
  2. `ios/Sources/KsSettingsViewUI/KsListCellBase.swift`: 未使用の private プロパティ `stackHMinHeightConstraint` とそのコメントの 3 行を削除する
  3. `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt`: `KsWheelStyle` と `KsWheelView` の 2 か所の KDoc を「NumberPicker の単独ホイール・DatePicker の3連ホイール (android/ADR-0009)・TimePicker の時・分ホイール (android/ADR-0018) で共有する汎用部品のため」の現在形へ書き換える
- オーナー決定 (2026-10-18、review-002 の NEEDS_DISCUSSION への回答): 書き換えた 1・2 のコメントは core/ADR-0026 どおりの今の文面で残す。iOS では値の短い行で title が残り幅を吸っており (title と value label の水平 Hugging がどちらも `.defaultLow`)、コメントと実装が合わない。このずれは本 change の前からあり、直すと見た目が変わるため、本 change では直さず簡易起票した change `ios-short-value-title-expands` で扱う。同じ理由で実装と合わない `ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:143-144` のコメントもそちらで扱う

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

なし

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 暫定 S (コメントと未使用 private プロパティの整理で、挙動・公開 API は変わらないことを確認した。ゲートは同梱条件 ① で不通過)
