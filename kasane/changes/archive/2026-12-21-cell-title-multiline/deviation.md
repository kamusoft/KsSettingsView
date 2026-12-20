# Deviation: cell-title-multiline

- iOS / Android の title と valueText の幅の分け方と折り返し: spec では「`valueText` は trailing 側にそろえ、折り返した各行も trailing 側にそろえる」→ 指示により、折り返した値は行の始まりをそろえ、文字のかたまり (最も長い行) を trailing の端に付ける。1 行に収まる値は spec のとおり trailing 側にそろえる。理由: 折り返す値は長い文が多く、行の始まりがそろうほうが読みやすい。比較の図は `ui/references/value-line-alignment.png` (2026-12-20)
- 蒸留時に反映: concepts の iOS の Cell の描画 — 主行の折り返しでは、label が自動で決める折り返しの幅に頼らず、幅を明示する (前回の幅が残り、行の幅が戻った後に文字が切れるため)
- 蒸留時に反映: concepts の iOS の Cell の描画 — 横向きなどのセーフエリアの分は、行の高さを測った後に届くことがある。折り返す行は、測ったときと幅が違えば測り直しを求める
- 蒸留時に反映: concepts/core/styling/cell-row-layout.md — Android で比率を指定した行の幅は、bind ではなく測る時点で決める (主行の幅は icon とアクセサリで変わり、bind の時点では決まらないため)
- 蒸留時に反映: concepts/core/styling/cell-row-layout.md — Android の比率で分ける行は、title の代入が毎回測り直しを求める動きに頼っている。title の同値の代入を省くと、値だけの変更で幅が合わなくなる
- 蒸留時に反映: concepts/maui/api/maui-styling.md — 比率は丸めずに native へ渡し、範囲の外の値と非有限値の扱いは native が決める
- 蒸留時に反映: handbook/maui/integration-host-verification.md — Info.plist だけを変えた差分ビルドでは、アプリの中の Info.plist が更新されないことがある。bin と obj を捨てて作り直す
- 蒸留時に反映: concepts/core/styling/cell-row-layout.md — 折り返した値の行の始まりの側は、iOS は画面の向き、Android は段落の書字方向で決まる。画面と逆向きに書く文字の値 (右から左の画面の英語、左から右の画面のヘブライ語など) では、そろう側が両 OS で違う。画面と同じ向きの文字では同じになる
- 蒸留時に反映: concepts/core/styling/cell-row-layout.md — 折り返した値は、label の幅を縮めずに描く位置だけを trailing 側へ寄せる (幅を縮めると折り返しが計算し直され、行の分かれ方と高さが測ったときと変わりうるため)
- 蒸留時に反映: concepts/core/styling/cell-row-layout.md — iOS の右から左へ並べる画面では、折り返した値の最も長い行が空白の位置で折れると、かたまりが空白 1 つ分 (標準の書体で最大 5pt、大きさ 53 で最大 15pt) だけ端から離れる。空の行 (改行が 2 つ続く所) を含む値は、端へ寄らない。どちらも文字は欠けず、行の始まりはそろう (label が返す幅が空白を含み、組み直した幅と食い違うため)
