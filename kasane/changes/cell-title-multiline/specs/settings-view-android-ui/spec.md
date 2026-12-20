# Delta: settings-view-android-ui (cell-title-multiline)

以下で「主行」は、行から icon と Cell 級アクセサリを除いた領域のうち title と行内の値 (`valueText`・入力欄) が横に並ぶ部分、「自然な幅」は折り返さずに描いたときの幅、「分ける幅」は主行の幅から title と行内の値の間の余白を引いた幅を指す。幅の値は、画素への丸めの差を許す。幅の分け方の決定は core/ADR-0039。

## ADDED Requirements

### Requirement: Android の title の折り返しの指定

Android の `Theme` は、title の折り返しを指定する項目 `cellTitleWrapRatio` (`Double?`、既定 `null`) を持つ (SHALL)。値は、主行のうち title に割り当てる幅の比率である。`null` は未指定を表す。`CellStyle` と各 Cell はこの項目を持たない (SHALL NOT)。

描画に使う値は次のとおり正規化する (SHALL)。`Theme` の構築では値を拒否せず、渡された値をそのまま保持する (SHALL)。

- 非有限値 (NaN・±∞) は未指定として扱う
- 0 より小さい値は 0、1 より大きい値は 1 として扱う
- 主行の幅を分けるときは、0 や 1 に近い値でも、title と行内の値のどちらの取り分も分ける幅の 1 割を下回らない

`Theme` の同値判定はこの項目を含み、この項目だけが違う 2 つの `Theme` は等しくない (SHALL)。

**Side Effects**: なし

#### Scenario: 既定の Theme は折り返しを指定しない
- **GIVEN** 引数を指定せずに作った `Theme`
- **WHEN** `cellTitleWrapRatio` を読む
- **THEN** 未指定 (`null`) である

#### Scenario: 比率だけが違う Theme は等しくない
- **GIVEN** `cellTitleWrapRatio` だけが違う 2 つの `Theme` (片方が未指定の場合を含む)
- **WHEN** 同値かを比べる
- **THEN** 等しくない

#### Scenario: 非有限値は未指定と同じに描かれる
- **GIVEN** `cellTitleWrapRatio` に NaN を指定した `Theme` と、1 行に収まらない長い title の行
- **WHEN** 行を描く
- **THEN** 指定しないときと同じく、title は 1 行で描かれ末尾が省略される

#### Scenario: 0 と 1 を指定しても title と値のどちらも消えない
- **GIVEN** `cellTitleWrapRatio` に 0 (または 1、または範囲の外の値) を指定した `Theme` と、title も `valueText` も自然な幅が分ける幅を超える行
- **WHEN** 行を描く
- **THEN** title と `valueText` のどちらにも、分ける幅の 1 割以上の幅がある

### Requirement: Android の比率を指定しない行の描画の維持

`cellTitleWrapRatio` が未指定のとき、共通の行はこの項目が無かったときと同じに描く (SHALL)。title と `valueText` は 1 行で描き、主行の幅の分け方 (core/ADR-0026)・末尾の省略・行の高さ・縦のそろえ方は変わらない (SHALL)。

**Side Effects**: なし

#### Scenario: 指定しない Theme の長い title は 1 行で末尾が省略される
- **GIVEN** `cellTitleWrapRatio` を指定しない `Theme` と、主行の幅を超える title の行 (値のない行・`valueText` のある行・入力欄の行)
- **WHEN** 行を描く
- **THEN** title は 1 行で末尾が省略され、行の高さと行内の値の幅は、この項目が無かったときと同じである

#### Scenario: 指定を外すと元の描画に戻る
- **GIVEN** `cellTitleWrapRatio` を指定して、折り返した行を表示している画面
- **WHEN** `cellTitleWrapRatio` だけを未指定にした `Theme` に替える
- **THEN** 表示中の行の title と `valueText` は 1 行に戻り、行の高さは指定しないときと同じになる

### Requirement: Android の値のない行の title の折り返し

`cellTitleWrapRatio` を指定した `Theme` では、行内の値 (`valueText`・入力欄) を持たない行の title を、主行の全幅を使い、省略せずに必要な行数で折り返す (SHALL)。この行は比率の値を使わず、折り返す位置は比率によって変わらない (SHALL — 主行は スイッチ・チェックボックス・矢印などの Cell 級アクセサリの手前まで)。行内の値の有無は Cell の種類ではなく行ごとに判定する (SHALL)。title に改行が含まれるときは、改行の位置でも行を分ける (SHALL)。

icon と Cell 級アクセサリは、折り返して高くなった行の縦の中央に置く (SHALL)。description は折り返した title の下に続ける (SHALL)。`ButtonCell` の `titleAlignment` は、折り返した各行に効く (SHALL)。

共通の行を使うすべての組み込みの Cell (Label・Command・Button・Switch・Checkbox・Radio・SimpleCheck・Picker・NumberPicker・TimePicker・DatePicker・Entry) に適用し、`CustomCell` には適用しない (SHALL)。

**Side Effects**: なし

#### Scenario: スイッチの行の長い title が折り返す
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、主行の幅を超える title を持つ、icon 付きの `SwitchCell` (`valueText` なし)
- **WHEN** 行を描く
- **THEN** title は省略されずに複数行で全文が描かれ、行の高さは中身に合わせて伸び、icon とスイッチは行の縦の中央にある

#### Scenario: 値のない行の折り返す位置は比率で変わらない
- **GIVEN** 主行の幅を超える title を持つ、行内の値のない行
- **WHEN** `cellTitleWrapRatio` を 0.3 にした `Theme` と 0.7 にした `Theme` で描く
- **THEN** どちらも title の幅は主行の全幅で、行数と行の高さが同じである

#### Scenario: ボタンの行の長い title が折り返す
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、行の幅を超える title を持ち、`valueText`・icon・hint を持たない `ButtonCell`
- **WHEN** 行を描く
- **THEN** title は全文が複数行で描かれ、各行が `titleAlignment` のとおりにそろう

#### Scenario: description のある行では title の下に description が続く
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、主行の幅を超える title と description を持つ行
- **WHEN** 行を描く
- **THEN** title と description はどちらも全文が描かれ、重ならない

### Requirement: Android の title と valueText の幅の分け方と折り返し

`cellTitleWrapRatio` を指定した `Theme` では、`valueText` を持つ行を次のとおり描く (SHALL)。

- title と `valueText` の自然な幅の和が、分ける幅に収まる行は、`cellTitleWrapRatio` を指定しないときと同じ配分で 1 行に描く
- 収まらない行は、分ける幅を、title の取り分 (分ける幅 × 比率) と `valueText` の取り分 (残り) に分ける。片方の自然な幅が取り分より小さいときは、余った幅をもう片方が使う。title と `valueText` は、それぞれの幅の中で省略せずに必要な行数で折り返す
- `valueText` は trailing 側にそろえ、折り返した各行も trailing 側にそろえる
- 折り返した行の title と `valueText` は、互いの縦の中央でそろえる

title か `valueText` に改行が含まれるときは、改行の位置でも行を分け、自然な幅には最も長い行の幅を使う (SHALL)。icon と Cell 級アクセサリの幅は主行より先に譲らない (SHALL)。

**Side Effects**: なし

#### Scenario: 1 行に並ぶ行は比率を使わない
- **GIVEN** `cellTitleWrapRatio` が 0.3 の `Theme` と、自然な幅の和が分ける幅に収まり、title の自然な幅が分ける幅の 3 割を超える行
- **WHEN** 行を描く
- **THEN** title と `valueText` はどちらも 1 行で全文が描かれ、行の高さは指定しないときと同じである

#### Scenario: どちらも長い行は比率で分けて折り返す
- **GIVEN** `cellTitleWrapRatio` が 0.7 の `Theme` と、title も `valueText` も自然な幅が分ける幅を超える行
- **WHEN** 行を描く
- **THEN** title の幅は分ける幅の 7 割、`valueText` の幅は残りの 3 割で、どちらも全文が複数行で描かれる

#### Scenario: 値が短い行では余った幅を title が使う
- **GIVEN** `cellTitleWrapRatio` が 0.5 の `Theme` と、自然な幅が分ける幅の 5 割より小さい `valueText` と、分ける幅を超える title の行
- **WHEN** 行を描く
- **THEN** `valueText` は 1 行で全文が描かれ、title は分ける幅から `valueText` の自然な幅を引いた幅で折り返す

#### Scenario: title が短い行では余った幅を値が使う
- **GIVEN** `cellTitleWrapRatio` が 0.7 の `Theme` と、自然な幅が分ける幅の 7 割より小さい title と、分ける幅を超える `valueText` の行
- **WHEN** 行を描く
- **THEN** title は 1 行で全文が描かれ、`valueText` は残りの幅で折り返す

#### Scenario: Picker 系の Cell の自動の値も同じに分かれる
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、選択中の項目から作られた値と title が 1 行に並ばない `PickerCell`・`TimePickerCell`
- **WHEN** 行を描く
- **THEN** title と値はどちらも全文が描かれ、矢印は行の縦の中央にある

#### Scenario: 値を持つスイッチの行は値のある行として分かれる
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、`valueText` を持ち、title と `valueText` が 1 行に並ばない `SwitchCell`
- **WHEN** 行を描く
- **THEN** title と `valueText` は比率で分けた幅でそれぞれ折り返し、スイッチの幅は縮まない

### Requirement: Android の入力欄の行の title の折り返し

`cellTitleWrapRatio` を指定した `Theme` では、`EntryCell` の title の幅の上限を、分ける幅 × 比率とする (SHALL)。title の自然な幅が上限に収まれば 1 行で描き、超えれば上限の幅で省略せずに折り返す (SHALL)。入力欄は残りの幅を占め、入力の文字は 1 行のまま変わらない (SHALL)。折り返した title と入力欄は、互いの縦の中央でそろえる (SHALL)。

title の幅は入力欄の文字の長さに影響されず、入力の途中で折り返しが変わらない (SHALL)。入力中に行が描き直されても、フォーカスと変換中の文字は失われない (SHALL)。

**Side Effects**: なし

#### Scenario: 長い title の入力欄の行で入力欄の幅が残る
- **GIVEN** `cellTitleWrapRatio` が 0.7 の `Theme` と、主行の幅を超える title の `EntryCell`
- **WHEN** 行を描く
- **THEN** title は全文が複数行で描かれ、入力欄の幅は分ける幅の 3 割である

#### Scenario: 入力しても title の折り返しは変わらない
- **GIVEN** title が折り返している `EntryCell` の入力欄にフォーカスがある
- **WHEN** 長い文字を入力する
- **THEN** title の幅・行数と行の高さは変わらず、フォーカスは入力欄に残る

### Requirement: Android の折り返した行の高さの追随

可変高さ (`Theme.hasUnevenRows` が true) の行は、折り返した title と `valueText` が全文見える高さに伸び、解決済みの最低の高さを下回らない (SHALL)。表示中に、`Theme` (文字の大きさ・比率)・行の幅・title・`valueText`・Cell 級アクセサリの有無のどれかが変わったときは、幅の分け方と行の高さを新しい内容に合わせ直す (SHALL)。再利用された行に、前の内容の折り返し・幅・高さを残さない (SHALL)。

固定の高さ (`hasUnevenRows` が false) の行でも title と `valueText` は折り返すが、行の高さは伸びない (SHALL — description と同じ契約で、収まる高さは利用者が指定する)。

**Side Effects**: なし

#### Scenario: 表示中に文字を大きくすると行が伸びる
- **GIVEN** `cellTitleWrapRatio` を指定し、title が 1 行に収まっている行を表示している画面
- **WHEN** title が収まらない大きさのフォントを持つ `Theme` に替える
- **THEN** 表示中の行の title は折り返し、行の高さは全文が見えるまで伸びる

#### Scenario: 表示中に幅が変わると折り返しと高さが合い直す
- **GIVEN** `cellTitleWrapRatio` を指定し、title が折り返している行を表示している画面
- **WHEN** 画面の幅を、title が 1 行に収まる幅まで広げ、その後に元の幅へ戻す
- **THEN** 広げると title は 1 行になり行の高さは縮み、戻すと元の行数と高さに戻る

#### Scenario: 再利用された行に前の折り返しが残らない
- **GIVEN** `cellTitleWrapRatio` を指定し、長い title の行と短い title の行が混ざった、画面より長い一覧
- **WHEN** 端まで送ってから先頭へ戻す
- **THEN** どの行も、自分の title と `valueText` に合った行数と高さで描かれる

#### Scenario: 固定の高さの行は折り返しても伸びない
- **GIVEN** `hasUnevenRows` が false で、`cellTitleWrapRatio` と行の高さを指定した `Theme` と、主行の幅を超える title の行
- **WHEN** 行を描く
- **THEN** title は折り返し、行の高さは指定した高さのままである

### Requirement: Android の Bridge の title の折り返しの指定の輸送

Android の `KsBridgeTheme` は `cellTitleWrapRatio` (`Double?`) を持ち、native の `Theme` の同じ項目へ値を変えずに写す (SHALL)。`null` は未指定として写す (SHALL)。

**Side Effects**: なし

#### Scenario: Bridge の Theme の値が native の Theme へ写る
- **GIVEN** `cellTitleWrapRatio` に 0.7 を指定した `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** native の `Theme` の `cellTitleWrapRatio` は 0.7 である

#### Scenario: null は未指定として写る
- **GIVEN** `cellTitleWrapRatio` を指定しない `KsBridgeTheme`
- **WHEN** native の `Theme` へ変換する
- **THEN** native の `Theme` の `cellTitleWrapRatio` は未指定である
