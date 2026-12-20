# UI Brief: cell-title-multiline

## 画面と状態

対象は共通の行 (icon・title・`valueText`・description・Cell 級アクセサリ) の主行だけ。色・文字の大きさと書体・余白・icon の枠・行の最低の高さは変えない。

- **比率を指定しない**: 今の描画のまま。モックの左の列に、比べるために並べる
- **値のない行** (スイッチ・矢印・ボタン): title が主行の全幅で折り返す。icon と Cell 級アクセサリは行の縦の中央
- **1 行に並ぶ行**: 比率を指定しないときと同じ
- **1 行に並ばない行**: title と値を比率で分けてそれぞれ折り返す。値は右寄せのまま
- **入力欄の行**: title だけが折り返し、入力欄は残りの幅を使う
- **description のある行**: 折り返した title の下に description が続く
- **文字の大きさ**: 標準・大・最大。モックの操作で切り替える
- **OS**: iPhone (幅 390) と Android (幅 360)

## リファレンス注釈

- `references/value-row-ratio.png`: 中央の列 (並ばないときだけ 7:3) の決まりを採用。左の列 (いつも 7:3) は採用しない
- `references/value-row-options.png`: 検討の途中の図。どの列も採用しない
- `../Remorica/kasane/changes/renewal-ui-foundation/ui/mock/approved-settings-light.png`: スイッチの行の 2 行の題の見え方の例

## デザイントークン参照

色・文字・余白はすべて今の `Theme` と共通の行の値を使い、新しい値を足さない。モックの色と文字の大きさ 16 は、復習帳が指定する予定の例示の値で、ライブラリの既定ではない。

モックの余白と寸法は、今の実装 (`ios/Sources/KsSettingsViewUI/KsListCellBase.swift`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellBaseLayout.kt`) と照合して描いた: iOS は行の余白が上下 6・左右 16、icon との間隔 16、行内の間隔 6、最低の高さ 48。Android は上下 4・左右 16、icon との間隔 16、title の右の余白 6、最低の高さ 60。icon の枠は両 OS とも 24。

## 承認モック
mock/center.html を採用 (approved.png) — 2026-12-20 オーナー承認

- `approved.png`: 文字の大きさ 標準 / `approved-row-large.png`: 大 / `approved-row-max.png`: 最大。どれも比率 0.7 で、左から iPhone の指定なし・iPhone の指定あり・Android の指定あり
- 承認のときにオーナーと確認した点: 値のない行 (スイッチなど) は比率を使わず、Cell 級アクセサリの手前までの幅を全部使って折り返す。比率を変えても折り返す位置は変わらない
- モックはブラウザの文字組みで描いている。折り返す文字の位置と、単語が幅に収まらないときの切れ方は、OS の文字組みに従う (照合の対象にしない)
- 現行との照合 (lessons spec-review L-003): 左の列 (指定なし) の余白・間隔・最低の高さ・icon の枠・省略のしかたを、上の「デザイントークン参照」に挙げたソースと照合した
- 採らなかった案: `first-line` (題と値を 1 行目でそろえる)
