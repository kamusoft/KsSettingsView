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

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

未探索 (簡易起票)

- 値のある行 (`valueText`) での幅の配分。今は題が中身の幅を先に取り、値が残りの幅を使う (core/ADR-0026)。題を折り返せるようにすると、長い題が主行の幅を全部取り、値が表示されなくなる
- 指定の名前と形 (行数の上限か、折り返しの有無か)、Theme だけに置くか `CellStyle` にも置くか
- `EntryCell` の題、選択のシートの行、値と補足の文字 (hint) も対象にするか
- `hasUnevenRows` が false の固定の高さの行での扱い

## UI 素材 (ui/references/ の一覧と注釈)

見た目の例: `../Remorica/kasane/changes/renewal-ui-foundation/ui/mock/approved-settings-light.png` (2 行に折り返した行がある)

## 変更級の推奨: S / M / L (理由)

未判定
