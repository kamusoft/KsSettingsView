# Deviation: stale-code-comments-and-dead-constraint

- [付随修正] `ios/Sources/KsSettingsViewUI/KsListCellBase.swift` の Hugging / CCR 優先度コメント: `titleLabel` を「残り領域を吸って広がる」とまとめていた説明を、行内 trailing が無い行では title が主行の全幅を使い、`valueText` がある行では title はコンテンツ幅に留まって残り幅は value label が吸う (core/ADR-0026) の趣旨に書き直した。理由: ButtonCellView.swift で直したのと同じ一般化が同じ層の数行先に残っており、レビュー (review-001 の Suggestion) で指摘されたため (2026-10-18)
