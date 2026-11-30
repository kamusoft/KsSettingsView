# Exploration: ios-short-value-title-expands

## 課題 / 動機

iOS で `valueText` を持つ行のうち値が短い行では、title label が残り幅を吸って広がる。core/ADR-0026 と concepts の basic-cells は「`valueText` がある行では title はコンテンツ幅に留まり、残り幅は value label が吸う」と定めており、Android (title が `wrap_content`) はそのとおりに動く。

- 発見の文脈: stale-code-comments-and-dead-constraint の review-002 (2026-10-18)。レビュアーが作業用ディレクトリの写しにテストを足して実測した。title "通知"・valueText "オン"・幅 320 の行で、title=250.0 / natural=32.0 / value=32.0 だった
- 原因の見当 (レビュアーの所見): `titleLabel` と value label の水平の Content Hugging がどちらも `.defaultLow` で、`contentStack` (`.fill`) が index の小さい title 側を広げている。箇所は `ios/Sources/KsSettingsViewUI/KsListCellBase.swift` の優先度の設定と `ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:143-147`
- 利用者に見える影響: 値付きの ButtonCell で既定の `titleAlignment = .center` が見えてしまい、iOS と Android で見た目がずれる
- 既存テストの穴: `CellRowWidthAllocationTests.swift` (:49 付近) が確かめているのは値が長い行で、値が短い行の title 幅を確かめるテストが無い
- stale-code-comments-and-dead-constraint で、ButtonCellView.swift と KsListCellBase.swift のコメントは ADR-0026 どおりの文面に直してある (実装がそれに追いついていない状態)。`CellBaseLayout.swift:143-144` のコメントも同じ理由で実装と合わないため、この change で扱う

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- 値の短い行だけでなく、Label / Picker など valueText を持つ他の Cell でも同じ広がり方をしているか
- 見た目が変わる修正なので、Simulator での前後の証跡 (L-003) と、値の短い行の title 幅を確かめるテストの追加が要る

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
