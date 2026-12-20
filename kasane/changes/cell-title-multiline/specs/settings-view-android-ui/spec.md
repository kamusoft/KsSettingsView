# Delta: settings-view-android-ui (cell-title-multiline)

以下で「主行」は、行から icon と Cell 級アクセサリを除いた領域のうち title と行内の値 (`valueText`・入力欄) が横に並ぶ部分、「自然な幅」は折り返さずに描いたときの幅、「分ける幅」は主行の幅から title と行内の値の間の余白を引いた幅を指す。文字列に改行を含むときの自然な幅は、改行で分けた各行のうち最も長い行の幅とする。幅の値は、画素への丸めの差を許す。

`valueText` が未指定か空文字の行は、行内の値のない行として扱う (`cellTitleWrapRatio` を指定したときだけ。指定しないときの扱いは今のまま)。幅の分け方の決定は core/ADR-0039。

## ADDED Requirements

### Requirement: Android の title の折り返しの指定

Android の `Theme` は、title の折り返しを指定する項目 `cellTitleWrapRatio` (`Double?`、既定 `null`) を持つ (SHALL)。値は、主行のうち title に割り当てる幅の比率である。`null` は未指定を表す。`CellStyle` と各 Cell はこの項目を持たない (SHALL NOT)。

描画に使う値は次のとおり正規化する (SHALL)。`Theme` の構築では値を拒否せず、渡された値をそのまま保持する (SHALL)。

- 非有限値 (NaN・±∞) は未指定として扱う
- 0.1 より小さい値は 0.1、0.9 より大きい値は 0.9 として使う (0 や 1 を指定しても、title と行内の値のどちらかの取り分が無くならないようにするため)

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
- **THEN** title と `valueText` のどちらも 0 でない幅で描かれ、狭い側の幅は分ける幅の 1 割である

### Requirement: Android の比率を指定しない行の描画の維持

`cellTitleWrapRatio` が未指定のとき、共通の行はこの項目が無かったときと同じに描く (SHALL)。title と `valueText` は 1 行で描き、主行の幅の分け方 (core/ADR-0026)・末尾の省略・行の高さ・縦のそろえ方は変わらない (SHALL)。

**Side Effects**:
- Store と Host が保持する現在の `Theme`: 更新 (`Theme` を差し替えたとき。今の適用の経路のまま)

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
- **GIVEN** 可変高さで `cellTitleWrapRatio` を指定した `Theme` と、折り返した高さが最低の高さを超える長さの title を持つ、icon 付きの `SwitchCell` (`valueText` なし)
- **WHEN** 行を描く
- **THEN** title は省略されずに複数行で末尾の文字まで描かれ、行の高さは最低の高さより高く、icon とスイッチは行の縦の中央にある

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

- title と `valueText` の自然な幅の和が、分ける幅に収まる行は、`cellTitleWrapRatio` を指定しないときと同じ配分で描く。改行を含まなければどちらも 1 行になり、見た目は指定しないときと同じである。改行を含むときは、この配分のまま改行の位置で行を分ける
- 収まらない行は、分ける幅を、title の取り分 (分ける幅 × 比率) と `valueText` の取り分 (残り) に分ける。片方の自然な幅が取り分より小さいときは、その側の幅を自然な幅にし、余った幅をすべてもう片方が使う (この結果、短い側の幅は分ける幅の 1 割より小さくなってよい)。title と `valueText` は、それぞれの幅の中で省略せずに必要な行数で折り返す
- `valueText` は trailing 側にそろえ、折り返した各行も trailing 側にそろえる
- title と `valueText` のどちらかが複数行になった行では、互いの縦の中央でそろえる

icon と Cell 級アクセサリの幅は主行より先に譲らない (SHALL)。その結果、分ける幅が 1 文字の幅より狭くなった行では、文字の見え方は保証しないが、クラッシュや終わらない測り直しを起こさない (SHALL)。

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

#### Scenario: 改行を含む title は幅に余裕があっても行を分ける
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、改行を 1 つ含む title と 1 行の `valueText` を持ち、自然な幅の和が分ける幅に収まる行
- **WHEN** 行を描く
- **THEN** title は改行の位置で 2 行になり、`valueText` は 1 行のまま title と縦の中央でそろう

#### Scenario: 空文字の値の行は値のない行として折り返す
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、主行の幅を超える title と空文字の `valueText` を持つ行
- **WHEN** 行を描く
- **THEN** title は主行の全幅で折り返す

#### Scenario: Picker 系の Cell の自動の値も同じに分かれる
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、選択中の項目から作られた値と title が 1 行に並ばない `PickerCell`・`TimePickerCell`
- **WHEN** 行を描く
- **THEN** title と値はどちらも全文が描かれ、矢印は行の縦の中央にある

#### Scenario: 値を持つスイッチの行は値のある行として分かれる
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、`valueText` を持ち、title と `valueText` が 1 行に並ばない `SwitchCell`
- **WHEN** 行を描く
- **THEN** title と `valueText` は比率で分けた幅でそれぞれ折り返し、スイッチの幅は縮まない

### Requirement: Android の入力欄の行の title の折り返し

`cellTitleWrapRatio` を指定した `Theme` では、`EntryCell` の title の幅の上限を、分ける幅 × 比率とする (SHALL)。title の自然な幅が上限に収まれば自然な幅で描き、超えれば上限の幅で省略せずに折り返す (SHALL)。title に改行が含まれるときは、改行の位置でも行を分ける (SHALL)。入力欄は残りの幅を占める (SHALL)。title が複数行になった行では、title と入力欄を互いの縦の中央でそろえる (SHALL)。

title の幅と行数は入力欄の文字の長さに影響されない (SHALL)。入力欄の行数・Enter の扱い (複数行の入力の設定では改行)・入力中に行が描き直されたときの文字とフォーカスの扱いは、この項目が無かったときと同じで、折り返しの指定によって変わらない (SHALL)。

**Side Effects**: なし

#### Scenario: 長い title の入力欄の行で入力欄の幅が残る
- **GIVEN** `cellTitleWrapRatio` が 0.7 の `Theme` と、主行の幅を超える title の `EntryCell`
- **WHEN** 行を描く
- **THEN** title は全文が複数行で描かれ、入力欄の幅は分ける幅の 3 割である

#### Scenario: 入力しても title の折り返しは変わらない
- **GIVEN** title が折り返している、1 行の入力の `EntryCell` の入力欄にフォーカスがある
- **WHEN** 長い文字を入力し、書き戻しで行が描き直される
- **THEN** title の幅・行数と行の高さは変わらず、フォーカスは入力欄に残る

#### Scenario: 複数行の入力の設定は折り返しを指定しても変わらない
- **GIVEN** `cellTitleWrapRatio` を指定した `Theme` と、折り返す title と、複数行の入力の設定 (`TYPE_TEXT_FLAG_MULTI_LINE`) を持つ `EntryCell`
- **WHEN** 入力欄で Enter を押す
- **THEN** 指定しないときと同じく改行が入り、title の幅と行数は変わらない

### Requirement: Android の折り返した行の高さの追随

可変高さ (`Theme.hasUnevenRows` が true) の行は、折り返した title と `valueText` が全文見える高さに伸び、解決済みの最低の高さを下回らない (SHALL)。表示中に、`Theme` (フォント・比率)・行の幅・title・`valueText`・Cell 級アクセサリの有無のどれかが変わったときは、幅の分け方と行の高さを新しい内容に合わせ直す (SHALL)。

端末の文字の大きさの変更が行のフォントに届く経路は、この項目が無かったときと同じとする (SHALL — アプリが新しい大きさの `Theme` を渡す、または画面が作り直される)。届いたときの折り返しと高さは、上のとおり合わせ直す。再利用された行に、前の内容の折り返し・幅・高さを残さない (SHALL)。

固定の高さ (`hasUnevenRows` が false) の行でも title と `valueText` は折り返すが、行の高さは伸びない (SHALL — description と同じ契約で、収まる高さは利用者が指定する)。収まらない分は全文の表示を保証しないが、隣の行へはみ出して描かない (SHALL)。

**Side Effects**:
- Store と Host が保持する現在の `Theme`: 更新 (`Theme` を差し替えたとき。今の適用の経路のまま)

#### Scenario: 表示中に文字を大きくすると行が伸びる
- **GIVEN** 可変高さで `cellTitleWrapRatio` を指定し、title が 1 行に収まっている行を表示している画面
- **WHEN** 折り返した高さが最低の高さを超える大きさのフォントを持つ `Theme` に替える
- **THEN** 表示中の行の title は折り返し、行の高さは末尾の文字まで見えるように伸びる

#### Scenario: 表示中の行の値が変わると幅と高さが合い直す
- **GIVEN** 可変高さで `cellTitleWrapRatio` を指定し、短い値を持つ行を表示している画面
- **WHEN** 同じ ID の行を通常の更新の経路で、折り返した高さが最低の高さを超える長い値に変え、次に短い値に、最後に値なしに変える
- **THEN** そのつど title と値の幅・行数と行の高さは、その内容で初めて描いたときと同じになる

#### Scenario: 表示中に幅が変わると折り返しと高さが合い直す
- **GIVEN** 可変高さで `cellTitleWrapRatio` を指定し、title が折り返して最低の高さを超えている行を表示している画面
- **WHEN** 画面の幅を、title が 1 行に収まる幅まで広げ、その後に元の幅へ戻す
- **THEN** 広げると title は 1 行になり行の高さは縮み、戻すと元の行数と高さに戻る

#### Scenario: 再利用された行に前の折り返しが残らない
- **GIVEN** `cellTitleWrapRatio` を指定し、長い title の行と短い title の行が混ざった、画面より長い一覧
- **WHEN** 端まで送ってから先頭へ戻す
- **THEN** どの行も、自分の title と `valueText` に合った行数と高さで描かれる

#### Scenario: 固定の高さの行は折り返しても伸びない
- **GIVEN** `hasUnevenRows` が false で、`cellTitleWrapRatio` と行の高さを指定した `Theme` と、主行の幅を超える title の行
- **WHEN** 行を描く
- **THEN** title は折り返し、行の高さは指定した高さのままで、文字は隣の行にはみ出さない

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
