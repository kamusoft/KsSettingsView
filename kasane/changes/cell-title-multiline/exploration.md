# Exploration: cell-title-multiline

## 課題 / 動機

起票元: ../Remorica/kasane/changes/renewal-ui-foundation/design.md (Decision 11)

復習帳 (Remorica) のリニューアルで、設定画面の行の題の文字を 12 から 16 に大きくする。今の行の題は、両 OS とも 1 行で、収まらない分は末尾が省略される。16 にすると、端末の文字の大きさが標準のままでも題が切れる行が出る。

- iOS: `ios/Sources/KsSettingsViewUI/KsListCellBase.swift` の `titleLabel` (`numberOfLines = 1`)
- Android: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellBaseLayout.kt` の `titleView` (`isSingleLine = true`)

### 切れる行 (2026-12-20 に、ブラウザで文字の幅を計測)

題に使える幅は、カードの左右の余白 16・行の左右の余白 16・スイッチの幅を引いた値。

| 題 | 幅 | iPhone (390) で使える幅 | Android (360) で使える幅 |
|---|---|---|---|
| クラッシュレポートと利用状況の自動送信 | 304 | 265 | 235 |
| 同一学習の後続スケジュールを連動 | 254 | 265 | 235 |
| Send crash reports and usage data automatically | 401 | 265 | 235 |
| In postpone case,abide by the setting? | 315 | 265 | 235 |

端末の文字を大きくすると、ほかの行も切れる。リニューアルでは対応する言語も 5 つに増えるので、文言を短くするだけでは足りない。オーナーが、ライブラリで折り返せるようにすると決めた (2026-12-20)。

### 提案する対応 (判断は KsSettingsView に委ねる)

- 題の行数の上限を、両 OS で指定できるようにする。アプリが使うのは画面全体の指定 (Theme) だけで足りる
- 指定しないアプリの見た目は変えない (1 行で末尾を省略)
- 折り返したら、行の高さが中身に合わせて伸びる (`Theme.hasUnevenRows` が true のとき)

### 復習帳が取り込むときの条件

- `SwitchCell`・`CommandCell`・`PickerCell`・`TimePickerCell`・`ButtonCell` の題が、両 OS で折り返す
- 折り返した行で、題の左のアイコンと右のスイッチ・矢印が、行の縦の中央にある
- 端末の文字の大きさを最大にしても、題が最後まで読める
- 表示中に文字の大きさや画面の幅が変わっても、行の高さが合い直す

KsAppKMP の次のリリース (字の色の指定を含む) に、この指定を含むバージョンを載せられると、復習帳の取り込みが 1 回で済む。

## 検討した選択肢 (却下案と理由を含む)

### 値のある行の並べ方

比較図は `ui/references/value-row-options.png` (最初の 3 案) と `ui/references/value-row-ratio.png` (割合の案)。どちらもブラウザで描いた図で、実機の描画ではない。題の幅もブラウザで測った。

- 採用: 題の幅の割合 (0〜1) をプロパティで指定し、1 行に並ばない行だけ、題と値を割合で分けてそれぞれ折り返す (2026-12-20、オーナーの案)
- 却下: 並ばないときだけ、値を題の下の段に移す。文字を最大にしたときの読みやすさは一番良いが、横に並ぶ形が行によって崩れる
- 却下: 横に並べたまま、値が自分の幅 (上限は行の半分) を先に取り、題だけが折り返す。文字を最大にすると題が細切れになり、値も切れる
- 却下: 題が折り返す行では値を出さない (排他)。画面全体の指定にすると「18時00分」などの値も出せない
- 却下: 並ぶかどうかに関係なく、いつも割合で分ける。標準の文字でも「スキップする曜日」「外観の設定」の値が 2 行に折れ、「メモ」のような短い題の行で幅が余る

図から分かったこと: iPhone の文字を最大 (約 50) にすると、0.7 では値の列が 1〜2 文字の幅になり「端末の設定に従う」が 8 行、0.5 では 4 行になる。

## 決定事項

- 題の幅の割合を 0〜1 で指定するプロパティを新しく作る。割合は固定せず、アプリが決める (2026-12-20)
- 割合は、題と値が 1 行に並ばない行だけに効く。1 行に並ぶ行は今と同じに描く (2026-12-20)
- 並ばない行では、題と値をそれぞれ折り返す。片方が余らせた幅は、もう片方が使う (2026-12-20)
- 指定しないアプリの見た目は変えない (起票の条件)
- 値のない行は、題が行の幅いっぱいで折り返す。分け方は Cell の種類ではなく、値や入力欄があるかで決める (Switch・Checkbox・Radio も `valueText` を持てるため)
- 名前は `cellTitleWrapRatio` (MAUI は `CellTitleWrapRatio`)。0.7 なら題の取り分が 7 割 (2026-12-20、オーナー)。KsDialogs の `proportionalWidth` にそろえる案は、KsDialogs を使わない利用者に伝わらないため採らない。`valueText` も折り返すことは名前では伝えず、説明文の先頭に書く (`cellTitleValueWrapRatio` は「題の値」とも読め、どちらの取り分か迷うため採らない)

次の項目は、起票の条件と今の契約から決めた (2026-12-20。提案とモックを見せるときにオーナーに伝える)。

- 値のない行の折り返しも、この 1 つの指定で有効にする。指定しないアプリの見た目を変えないために何かの指定が要り、名前に Wrap が入るので題が折り返すことは想像できる。別の指定を足すと、値のある行でどちらが効くかの説明が要る
- `Theme` だけに置き、`CellStyle` には置かない。起票のとおりアプリが使うのは画面全体の指定だけで、`CellStyle` は必要になれば互換を保って足せる (core/ADR-0038 と同じ考え方)
- 未指定は `nil` / `null`。比率は 0.1〜0.9 に丸めて使い、非有限値は未指定として扱う (0 や 1 を指定した画面で、題か値のどちらかが消えたり、1 文字ずつ縦に並んだりしないようにする)
- 固定の高さの行 (`hasUnevenRows` が false) でも折り返す。行は伸びないので、収まる高さを利用者が指定する。今の `description` と同じ契約
- 入力欄の行 (`EntryCell`) も対象にする。題の上限を割合とし、入力欄に残りの幅を渡す。入力欄の文字は 1 行のまま
- 選択のシートの行・シートの題・補足の文字 (hint)・`CustomCell` は対象にしない。起票の条件に無く、主行の幅配分とは別の描画のため
- 折り返した行では、題と値を互いの縦の中央でそろえるかどうかをモックで決める

- 蒸留時に反映: concepts `kasane/concepts/core/styling/cell-row-layout.md` — 主行の幅配分と、題の「単一行 + 末尾省略」の記述に、割合を指定したときの決まりを足す
- 蒸留時に反映: decisions core/ADR-0026 — `amended-by: 0039` と index の一部改訂の注記

### 別の change のままにするもの

- `ios-short-value-title-expands` (iOS で値の短い行の題が広がる): 直すと、指定しないアプリの見た目が変わるため、この change に含めない

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

- 作成済み: core/ADR-0039 (proposed、core/ADR-0026 の一部改訂)

## 未決の論点

なし (題と値の縦のそろえ方はモックで決める)

## UI 素材 (ui/references/ の一覧と注釈)

- `ui/references/value-row-options.png`・`ui/references/value-row-ratio.png`: 値のある行の並べ方の比較図 (ブラウザで作成。見た目の正ではなく、決め方の材料)

見た目の例: `../Remorica/kasane/changes/renewal-ui-foundation/ui/mock/approved-settings-light.png` (2 行に折り返した行がある)

## 変更級の推奨: M

公開 API の小さな追加 (iOS / Android の `Theme`、Bridge、MAUI に 1 項目) と、主行の幅配分の追加。見た目が変わるのでモックの承認を取る。先例 `kasane/changes/archive/2026-12-20-picker-sheet-text-color/` (Theme の項目を両 OS・Bridge・MAUI に通す) も M。
