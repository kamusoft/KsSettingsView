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
- **承認の後の変更 (2026-12-20 オーナー)**: 折り返した値は、右寄せをやめて行の始まりを左でそろえる。文字のかたまりは右端に置いたままにし、1 行に収まる値は変えない。`references/value-line-alignment.png` の右の列を採用し、`approved*.png` とモックの値の行のそろえ方は、この決まりで読み替える

## 実装の画面との照合 (iOS / Android)

2026-12-21、コミット c2f18c5 で照合 (折り返した値のそろえ方を変えた後に、画像をすべて撮り直した)。**オーナーの最終承認は未了**。撮影用の行は Sample の写しだけに置いた。端末は iPhone 17e (iOS 27.0、幅 390) と API 36 の Emulator (幅 360dp に設定)。比率 0.7。

| 画面 | 画像 | 照合する承認済みのモック |
|---|---|---|
| 標準 | `verification/ios-rows-standard.png`・`android-rows-standard.png` | `approved.png` |
| 大 (iOS XXXL・Android 1.3 倍) | `verification/ios-rows-large.png`・`android-rows-large.png` | `approved-row-large.png` |
| 最大 (iOS AX5・Android 2.0 倍。送りながら撮って横に並べた) | `verification/ios-rows-max.png`・`android-rows-max.png` | `approved-row-max.png` |
| 5 種の Cell の長い title (標準・最大・横向き) | `verification/{ios,android}-conditions-{standard,max,landscape}.png` | なし (起票の条件の確認) |

- 幅の分け方・縦のそろえ方・余白の決まり・省略の有無は、両 OS の 3 つの大きさで一致。title と値がどちらも長い行の title の幅は、分ける幅の 0.700。省略と切れは 0 件。行の寸法と行数は、そろえ方を変える前 (016843e) とすべて同じ
- 折り返した値のそろえ方 (画面の画素から測り、文字ごとの左右の余白を除いた値):
  - 行の始まりのずれは、両 OS とも最大 0.33 (1 画素)。1 行に収まる値は右端に付く
  - Android は、最も長い行と右端のすき間が 0.25 以内
  - **iOS は決まりと違う所がある (未解決)**: 最も長い行が空白の位置で折れると、行末の見えない空白まで幅に数えるため、文字のかたまりが空白 1 つ分だけ左へずれる。「スキップする曜日」「Appearance Setting」の行で、大では約 5、最大では約 11。`ios-rows-large.png`・`ios-rows-max.png` に写っている。行末が空白でない値では 0.7 以内
- icon とアクセサリの中心と、行の中心の差は最大 0.17 (画素の丸めの範囲)
- モックと違う所は、どれも今のコードか OS の部品による差で、比率を指定しない画面でも同じ
  - iOS のスイッチの幅は 63 (モックは 51)。このため title の幅が 12 狭い
  - Android の矢印はモックより小さく描かれ、値の文字と矢印の枠の間に余白がない
  - Android の入力欄の文字は、行の右端から少し内側に入る
  - Android の本体行は 1dp 上に寄る (android/ADR-0004)
  - 1 行の高さは OS の書体による。iOS はモックより低く、Android の日本語は高い
- 合意済みの妥協: なし。トークン候補: なし
- 画像に個人の情報が無いことを確認した

### 比率を指定しない画面の比較 (tasks 5.3)

変更前 (d0ae26f) と c2f18c5 を、上と同じ端末で、ライトとダークの両方、下まで送りながら撮って画素で比べた (ステータスバーを除く)。

| OS | 画面 | 結果 |
|---|---|---|
| iOS | 14 (Sample のデモ 9・検証 2・撮影用 2・モックの 9 行を比率なしで並べた画面) | 48 組すべて一致 |
| Android | 10 (Sample のデモ 9・モックの 9 行を比率なしで並べた画面) | 54 組すべて一致 (スクロールバーが消えるのを待って撮影) |

### MAUI の画面 (tasks 5.4)

検証ホストの写しで、画面を出したまま `CellTitleWrapRatio` を切り替えた。iPhone 17 (iOS 27.0) と API 36 の Emulator。撮影は 1a6c633 で行い、値の行のそろえ方はその後に変えた。

| 状態 | 画像 | 見えたこと (両 OS) |
|---|---|---|
| 指定なし | `verification/maui-ios-1-none.png`・`maui-android-1-none.png` | 4 行とも title は 1 行で末尾省略 |
| 0.7 | `verification/maui-ios-2-ratio-0.7.png`・`maui-android-2-ratio-0.7.png` | 4 行とも折り返し、行が伸びる |
| 0.4 | `verification/maui-ios-3-ratio-0.4.png`・`maui-android-3-ratio-0.4.png` | 値と入力欄のある行の title が狭まる。スイッチと矢印だけの行は 0.7 と同じ |
| 指定なしに戻す | `verification/maui-ios-4-reset-none.png`・`maui-android-4-reset-none.png` | 最初の画面と画素の差 0 |
