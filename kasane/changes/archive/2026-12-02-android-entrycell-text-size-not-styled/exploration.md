# Exploration: android-entrycell-text-size-not-styled

## 課題 / 動機

起票元: ../ReviewNote/kasane/concepts/features/kmp-books-and-learning.md

Android の `EntryCell` の入力欄の字の大きさを、利用者が指定する口が無い。

- 入力欄は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EntryCellViewHolder.kt` の `create` で `EditText(ctx)` として作られ、字の大きさを設定していない。そのため、同梱テーマの `EditText` の既定の大きさ (18sp) で描かれる
- `Theme`・`CellStyle`・Cell のどれにも、入力欄の字の大きさの項目が無い。`EffectiveStyle` の `valueTextSizeSp` は `valueText` の字の大きさで、`EntryCell` は `valueText` を持たない
- placeholder (hint) は色だけを解決していて、字の大きさは入力欄と同じになる

利用側で起きていること (復習帳の KMP 版。KsSettingsView 0.1.0-beta.10、KsAppKMP 1.0.20 経由):

- カテゴリー・マイスケジュール・学習の登録の画面で、Android の入力欄の字が、題名の行や iOS の同じ画面より大きく見える。オーナーが画面テストの画像の確認で指摘した (2026-12-02)
- 学習の登録のメモでは、入力例 (placeholder) が長く、末尾が切れる
- 復習帳は回避策を入れていない (`../ReviewNote/kasane/roadmaps/kmp-migration/autopilot-log.md` の `[関連]` の行)

提案する対応 (起票時。判断は KsSettingsView に委ねる):

- 入力欄の字の大きさを、ほかの字と同じく Cell 固有値 → `CellStyle` → `Theme` → 同梱の既定の順で解決する項目を足す。既定は今の見た目を変えない値か、iOS の `EntryCell` と同じ段階に合わせる値か
- placeholder の字の大きさも同じ値に従うか、別の項目にするか

### 探索で確かめた現状 (2026-12-02、HEAD 9a09003)

| | 入力欄の字の色 | 入力欄の字の書体・大きさ | placeholder の字 |
|---|---|---|---|
| iOS | valueText の解決順 | valueText の解決順 (`CellStyle.valueTextFont` → `Theme.cellValueTextFont` → `Theme.cellTitleFont` → body) | 入力欄と同じ font |
| Android | valueText の解決順 | `EditText` の既定のまま (18sp・既定の書体) | 入力欄と同じ大きさ |

- iOS: `ios/Sources/KsSettingsViewUI/EntryCellView.swift` の render が `textField.font = effective.valueTextFont` とし、色付きの placeholder (`attributedPlaceholder`) にも同じ font を載せる
- Android: `EntryCellViewHolder.kt` の bind は `effective.valueTextColor` だけを `setTextColor` で渡し、`effective.valueTextTypeface`・`effective.valueTextSizeSp` を使っていない。`valueTextSizeSp` は未指定なら `titleSizeSp` (既定 17sp) に落ちる (`EffectiveStyle.kt` の `from`)
- 記述: `kasane/concepts/core/styling/style-resolution.md`「Android の font の写し」の末尾に「`EntryCell` の入力欄には色だけが渡り、valueText の font は効かない」とある。決定ではなく、前の change が範囲の外に残した現状の記述
- 経緯: `archive/2026-08-28-add-entrycell-placeholder-color` が入力欄の字の色を valueText の解決順にそろえた。`archive/2026-11-30-android-cellstyle-font-family-ignored` が書体を写す修正で「EntryCell の入力欄」を範囲の外に置いた。この change はその残り
- MAUI: `CellBase.ValueTextFontSize` / `SettingsView.CellValueTextFontSize` は Android の `CellStyle` / `Theme` の valueText の font に渡っている。Android 側を直せば MAUI Android でも効き、MAUI の公開 API は変わらない
- 似た起票: 進行中の change (KsSettingsView) と relations の相手 (KsDialogs)、起票元の周辺 (ReviewNote・KsAppKMP・ColorAnalyzer) に同じ課題の起票は無い (2026-12-02 確認)。ReviewNote の autopilot-log の同じ行にある近い症状 (Android の行の高さの下限が 60dp、押せない行の字の色、`DatePickerCell` の「今日」に時計を渡せない) は課題が別で、KsSettingsView には起票されていない。この change には含めない

## 検討した選択肢 (却下案と理由を含む)

- **A (採用): Android の入力欄も valueText の書体・大きさの解決順に従わせ、未指定の既定は題名の字の大きさ (17sp) にする** — iOS と同じ決まり方になり、公開 API を増やさない。何も指定していない利用側 (復習帳) も直る。代わりに、未指定の画面の入力欄の字が 18sp → 17sp に変わる
- C (却下): 指定があるときだけ valueText の書体・大きさを効かせ、未指定なら `EditText` の既定 (18sp) を残す — 今の見た目は変わらないが、既定だけ両 OS で違うまま残り、入力欄だけ未指定時の例外が残る。復習帳は自分で大きさを指定しないと直らない
- B (却下): `EntryCell` 専用の字の大きさの項目 (Cell 固有値・`CellStyle`・`Theme`) を足す — iOS は既に valueText の font に従っているので、Android だけ別の口を作ると両 OS で指定の仕方が分かれる。起票時の提案はこの形だったが、valueText の契約で足りると分かった
- placeholder の字の大きさを別の項目にする案 (却下): iOS も入力欄と同じ font で描いていて、Android の hint も `EditText` の字の大きさに従う。分ける要望も無い

## 決定事項

- Android の `EntryCell` の入力欄に、色に加えて valueText の書体 (`valueTextTypeface`) と大きさ (`valueTextSizeSp`) を渡す。解決順は今の valueText と同じ (`CellStyle` → Theme の valueText 既定 → Theme の title 既定 → 既定)。未指定なら題名の字の大きさ (既定 17sp) になる
- placeholder (hint) は入力欄と同じ書体・大きさに従う (別の項目は作らない)
- 公開 API (Android・iOS・MAUI) は変えない。iOS は変えない
- Cell の再利用で前の行の書体・大きさが残らないこと (bind で毎回適用する) と、書体を指定していない行・指定した行の両方をテストで固定する
- 見た目が変わるのは、valueText の font を指定していない画面の Android の入力欄 (18sp → 17sp、書体は題名の字と同じ) と、valueText の font を指定していた画面の入力欄 (指定が効くようになる)。リリースノートに挙げる対象
- 蒸留時に反映: concepts・`core/styling/style-resolution.md` — 「`EntryCell` の入力欄には色だけが渡り、valueText の font は効かない」を、入力欄の書体・大きさも valueText の解決順に従う (iOS / Android 共通) に書き換える。valueText の色の節の「EntryCell の入力中テキストの色もこの解決順に従う」も font を含めた形にそろえる
- 蒸留時に反映: concepts・`core/cells/input-cells.md` — `EntryCell` の入力中テキストが valueText の解決順に従う記述に、書体・大きさと placeholder を含める

## ADR 候補 (作成済み: なし / 未起票: なし)

既存の valueText の契約 (`core/styling/style-resolution.md`) に Android の実装を合わせる局所的で可逆な修正のため、選別基準に当たらない。

## 未決の論点

- README の画像 (`assets/android-*.png`・`screenshots/`) に EntryCell の行が写っていれば、字の大きさが 1sp 変わる。撮り直すかは docs-refresh の依頼のときに判断する (この change の範囲外)
- 利用側の追随: 復習帳 (ReviewNote) は KsSettingsView の版を上げたときに、Android の入力欄とメモの入力例の切れが直ったかを確かめる。知らせるかはオーナーが決める

## UI 素材 (ui/references/ の一覧と注釈)

なし

## 変更級の推奨: S (Android の UI 層の 1 Cell の修正。公開 API の変更なし、既存の valueText の契約に合わせる是正で可逆。見た目の変化は字の大きさ 1sp と書体の継承だけで、モックは要らない)
