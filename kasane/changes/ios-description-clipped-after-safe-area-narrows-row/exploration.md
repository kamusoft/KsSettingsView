# Exploration: ios-description-clipped-after-safe-area-narrows-row

## 課題 / 動機

iOS の可変高さの行で、`description` の末尾が切れることがある。横向きなどで左右のセーフエリアの分が、行の高さを測った後に届くと、行の高さが広い幅で測ったときのまま残るためである。

- 見つけた場面: `cell-title-multiline` の iOS の実装中 (2026-12-20)。比率を指定しない行で、左右 50pt のセーフエリアを与えると、必要な高さ 159.7pt に対して行は 144pt しかなかった (iOS 27.0、テストでの実測)
- 比率 (`Theme.cellTitleWrapRatio`) を指定した画面では起きない。`ios/Sources/KsSettingsViewUI/KsListCellBase.swift` の `layoutSubviews()` が呼ぶ `remeasureIfMainRowWidthChanged()` が、測ったときと幅が違う行の測り直しを求めるためである
- 指定しない画面の見た目を変えない約束があったため、その change では触らなかった。前からある不具合で、`cell-title-multiline` が持ち込んだものではない

## 検討した選択肢 (却下案と理由を含む)

なし (未検討)。比率を指定した行が使う測り直しを、指定しない行にも広げる形が考えられる。

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- 実際の画面 (iPhone の横向き・iPad の分割表示) で、どの条件で起きるか。実測はテストで与えたセーフエリアだけで、画面では確かめていない
- 直すと、比率を指定しないアプリの行の高さが変わる。切れていた文字が見えるようになるだけか、ほかの行に影響しないか
- iOS 16〜26 でも同じか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
