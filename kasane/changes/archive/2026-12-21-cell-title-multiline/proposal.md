# Proposal: cell-title-multiline

## Why

行の title は両 OS とも 1 行で描き、収まらない分は末尾を省略する。復習帳 (Remorica) のリニューアルで行の文字を 12 から 16 に大きくすると、端末の文字の大きさが標準のままでも、日本語で 2 行、英語で 4 行の title が切れる。対応する言語も 5 つに増えるため、文言を短くする対応では足りず、オーナーがライブラリで折り返せるようにすると決めた (2026-12-20。出典: `../Remorica/kasane/changes/renewal-ui-foundation/design.md` の Decision 11)。

title を折り返せるようにするだけだと、`valueText` や入力欄のある行では、長い title が主行の幅を全部取り、値や入力欄が見えなくなる。値のある行の幅の分け方も一緒に決める必要がある。

## What Changes

- `Theme` に `cellTitleWrapRatio` を足す (iOS / Android)。主行のうち title に割り当てる幅の比率 (0〜1)。既定は未指定で、未指定なら今の描画のまま (title と `valueText` は 1 行で、収まらない分を末尾省略)
- 指定すると、title と `valueText` を省略せずに折り返す
  - `valueText` も入力欄もない行: title が主行の全幅 (スイッチや矢印の手前まで) で折り返す。比率の値は使わず、折り返す位置は比率で変わらない
  - title と `valueText` が 1 行に並ぶ行: 今と同じ
  - 1 行に並ばない行: 主行の幅を比率で title と `valueText` に分け、それぞれ折り返す。片方が使い切らない幅はもう片方が使う
  - 入力欄の行 (`EntryCell`): title の幅の上限を比率とし、入力欄に残りの幅を渡す。入力欄の行数と Enter の扱いは変えない
- 比率は 0.1〜0.9 に丸めて使い (0 や 1 を指定しても、title と値・入力欄のどちらかの取り分が無くならないように)、非有限値は未指定として扱う
- 折り返した行の高さは、可変高さ (`hasUnevenRows` が true) なら内容に合わせて伸びる。表示中に文字の大きさ・幅・内容・`Theme` が変わったときも合い直す
- Bridge (iOS / Android の `KsBridgeTheme`) と MAUI (`SettingsView.CellTitleWrapRatio`・`KsThemeSnapshot`・Binding・両 OS の Gateway) にも通す
- 影響する能力: settings-view-android-ui / settings-view-ios-ui / maui-bridge / maui-core
- 蒸留時に反映: concepts `kasane/concepts/core/styling/cell-row-layout.md` — 比率を指定したときの主行の幅配分と、「title は単一行 + 末尾省略」の記述
- 蒸留時に反映: concepts `kasane/concepts/core/styling/style-resolution.md` と `kasane/concepts/maui/api/maui-styling.md` — Theme の段だけの項目と、MAUI での名前
- 蒸留時に反映: decisions core/ADR-0039 の昇格と、core/ADR-0026 の `amended-by`・index の注記

## Non-Goals

- `CellStyle` への項目の追加 — 画面全体の指定で足り、必要になれば互換を保って足せる (core/ADR-0038 と同じ考え方)
- 選択のシートの行・シートの題・補足の文字 (hint)・`CustomCell` — 主行の幅配分とは別の描画で、起票の条件にも無い
- 入力欄の文字の折り返し — 入力の挙動 (Enter の扱いなど) が変わる別の設計判断になる
- `ios-short-value-title-expands` (iOS で値の短い行の title が広がる) — 直すと、比率を指定しないアプリの見た目が変わるため、この change では直さない
- Sample への利用例の追加 — `Theme` の段だけの項目で、前例 (picker-sheet-text-color・add-entrycell-placeholder-color) と同じく、自動テストと、撮影のときだけ Sample の `Theme` に一時的に足す画面で確認する
- 利用者向け Skill と README の追従 — docs-refresh の責務 (蒸留の後に、ユーザーが依頼する)

## Impact

- **ソース互換**: 保たれる (追加だけ。既定は未指定)
- **バイナリ互換**: `Theme` の init / data class のコンストラクタと `KsBridgeTheme` に項目が増えるため、利用側の再コンパイルが前提 (3 platform を同じバージョンで同時にリリースする今の運用では実害なし)
- **挙動**: 比率を指定しないアプリの見た目は変わらない。両 OS とも、変更前の画面との画素の比較で確認する
- **リスク**: 行の高さは幅が決まってから決まるため、iOS の collection view の self-sizing と、Android の RecyclerView の measure の両方で、折り返しと高さが食い違わないことを確認する必要がある。実装の最初に両 OS で試す
- **見た目の注意**: 文字を最大にすると、比率の小さい側が 1〜2 文字の幅になり、行が高くなる (`ui/references/value-row-ratio.png`)。比率は利用者が選ぶ

## 級: M

公開 API の小さな追加 (`Theme`・Bridge・MAUI に 1 項目) と、主行の幅配分の追加。先例 picker-sheet-text-color と同じ配り方で、データ形式とアーキテクチャは変わらない。

domain: cross
