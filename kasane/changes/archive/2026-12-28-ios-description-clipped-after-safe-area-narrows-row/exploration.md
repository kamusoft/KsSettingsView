# Exploration: ios-description-clipped-after-safe-area-narrows-row

## 課題 / 動機

iOS の可変高さの行で、`description` の末尾が切れることがある。横向きなどで左右のセーフエリアの分が、行の高さを測った後に届くと、行の高さが広い幅で測ったときのまま残るためである。

- 見つけた場面: `cell-title-multiline` の iOS の実装中 (2026-12-20)。比率を指定しない行で、左右 50pt のセーフエリアを与えると、必要な高さ 159.7pt に対して行は 144pt しかなかった (iOS 27.0、テストでの実測)
- 比率 (`Theme.cellTitleWrapRatio`) を指定した画面では起きない。`ios/Sources/KsSettingsViewUI/KsListCellBase.swift` の `layoutSubviews()` が呼ぶ `remeasureIfMainRowWidthChanged()` が、測ったときと幅が違う行の測り直しを求めるためである
- 指定しない画面の見た目を変えない約束があったため、その change では触らなかった。前からある不具合で、`cell-title-multiline` が持ち込んだものではない

調査 (ksn-autopilot 2026-12-28、起点 b06bc1a):

- 原因: 測り直しの判定は、比率の指定がある行でだけ求める「主行の幅」を比べていた。指定の無い行では `updateTitleWrapping(rowWidth:)` が最初に戻る (`ios/Sources/KsSettingsViewUI/KsListCellBase.swift:352`) ので、測ったときの幅が記録されず、`remeasureIfMainRowWidthChanged()` (同 408) が何もしない
- 症状: 切れるのは `description` だけではない。行の高さが足りない分だけ、title が潰れて読めなくなることもある (`evidence/landscape-inset-before-ios17.5.png`)
- 起きる画面: 行の幅は同じままセーフエリアの左右だけが変わるとき。iOS 17.5・18.6・26.0・27.3 のどれでも起きる
  - iPad (27.3) の `NavigationSplitView` で、隠していたサイドバーを出すと、見えている行のほとんどで title が潰れる (`evidence/ipad-sidebar-before-ios27.3.png`)
  - UIKit のホストで、表示中に `additionalSafeAreaInsets` の左右を変えたとき
- 起きない画面: iPhone を横向きに回す・横向きのまま画面を開くだけなら、4 つの OS とも、測る前にセーフエリアが届いていて切れない
- 別の原因の切れ (17.5 だけ): 横向きで末尾まで送ってから縦に戻すと、多くの行が 48pt のまま残り、title が見えず `description` が 1 行で切れる。幅は測ったときと同じで、回転のアニメーションの中で `descriptionLabel.isHidden` を変えると (`ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:87`)、続けて測った高さに `description` が入らないためである。切り替えをアニメーションなしにすると直ることを実アプリで確かめた。`deviation.md` の付随修正で扱う
- 測定の記録: `evidence/measurements.txt`

## 検討した選択肢 (却下案と理由を含む)

- **測ったときと並べるときの、左右のセーフエリアを除いた行の幅を比べて、違えば 1 回だけ測り直しを求める (採用)**: 比率の指定に関わらず同じ判定になり、既存の仕組みを置き換えるだけで済む
- 比率の指定が無い行でも主行の幅 (icon 枠・アクセサリ・余白を除いた幅) を求めて比べる: 却下。icon とアクセサリは描き直しのときにしか変わらず、描き直せば測り直されるので、比べる値としては行の幅とセーフエリアで足りる。並べ直しのたびにアクセサリを測る分が無駄になる
- `description` の折り返す幅を `preferredMaxLayoutWidth` で明示する: 却下。測った後に幅が変わったことは行の高さに伝わらず、測り直しは別に要る。17.5 の回転中に作られた行の高さが 48pt になることにも効かなかった (実アプリで確認)
- 並べた後に label の高さが足りるかを見て測り直す: 却下。17.5 の回転中に作られた行は、測り直しても 48pt のままだった (実アプリで確認)

## 決定事項

- 自律決定 (ksn-autopilot、根拠: 優先順の 1・委任状の前倒しの判断「推奨どおり」): 比率を指定した行で働く測り直しを、指定の無い行にも広げる。対象は共通の行 (`KsListCellBase`) を使う全部の Cell。測ったときと並べるときで、左右のセーフエリアを除いた行の幅が違うときに、1 回だけ測り直しを求める。幅の配分と折り返しは変えない
- 自律決定 (ksn-autopilot、根拠: 優先順の 1・4): 固定の高さの行 (`Theme.hasUnevenRows == false`) は高さが変わらない契約なので、伸ばさない。判定は分けない (測り直しても同じ高さになるだけのため)
- 自律決定 (ksn-autopilot、根拠: 優先順の 1): CustomCell は含めない。iPad のサイドバーの開閉で確かめ、CustomCell の行は自分で測り直されて内容の高さが変わる
- 蒸留時に反映: concepts・`core/styling/cell-row-layout.md` — 「幅を決める時点」の表の「幅が後から変わるとき」は比率の指定に関わらず全部の行に当てはまること、iOS の共通の行で stack に並ぶ View の出し入れをアニメーションなしで行う理由 (回転のアニメーションの中で描いた行の高さに切り替えが入らない)

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

なし

## 未決の論点

なし

## UI 素材 (ui/references/ の一覧と注釈)

なし

## 変更級の推奨: S (バグ修正で、共通の行の 1 つの能力に閉じ、公開 API を変えず、戻しやすい)
