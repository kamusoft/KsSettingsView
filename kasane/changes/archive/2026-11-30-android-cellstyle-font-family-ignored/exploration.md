# Exploration: android-cellstyle-font-family-ignored

## 課題 / 動機

起票元: ../KsAppKMP/kasane/changes/archive/2026-11-14-billing-module/

- 何が起きたか: Android で `CellStyle` (と Theme) の `titleFont`・`descriptionFont`・`valueTextFont` などに渡した Compose の `TextStyle` のうち、`fontFamily` が反映されない。太さ (`fontWeight`) と大きさ (`fontSize`) だけが効き、書体はいつも既定の書体になる。斜体 (`fontStyle`) も同じく反映されない
- 見つけた文脈: KsAppKMP のリファレンスアプリ (Android) の課金のデモで、「渡している ID」の行の説明を等幅の書体 (`FontFamily.Monospace`) で出そうとしたが、等幅にならなかった。版は 0.1.0-beta.10。利用側は今、その行を CustomCell で自前で描いて回避している
- 原因の箇所 (タグ 0.1.0-beta.10。HEAD でも同じファイルに差分なし): `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt` の `TextStyle.toTypeface()` が `Typeface.create(Typeface.DEFAULT, numericWeight, /* italic = */ false)` を返し、`fontFamily` と `fontStyle` を読んでいない
- iOS との違い: iOS の `CellStyle.descriptionFont` などは `UIFont` を受け取り、等幅の書体がそのまま効く (KsAppKMP の iOS の同じ行は組み込みの `LabelCell` に等幅の `UIFont` を渡して描けている)。同じ指定で両 OS の見た目がそろわない
- 提案する対応 (判断は KsSettingsView に委ねる): `TextStyle` の `fontFamily` (少なくとも `FontFamily.Monospace`・`Serif`・`SansSerif` などの汎用の書体) と `fontStyle` を `Typeface` に写す。写せない書体 (Compose の `Font` から作った `FontFamily` など) の扱いを決め、文書に書く

調査 (ksn-autopilot 2026-11-30、起点 606becf):

- 原因: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt:531` の `TextStyle.toTypeface()` が `fontFamily` と `fontStyle` を読まず、常に `Typeface.DEFAULT` に太さだけを重ねて返す。起票の見立てどおり
- 届く経路: 変換の呼び出しは 6 か所 (`EffectiveStyle.kt:120,133,150,165` と `SectionAccessoryViewHolders.kt:93,228`) で、Cell 行のタイトル・説明・値・ヒント、Root / Section の Header / Footer、選択面 (`PickerSelectionSheet.kt:140,143` が Cell 行の実効値を引き継ぐ) の全部がここを通る。変換の 1 か所を直せば全部に効く
- 斜体を落とす箇所: `Typeface.create(<元>, Typeface.BOLD)` は元の斜体を落とす。`KsWheelView.kt:113`・`DateSelectionSheet.kt:541`・`SheetChrome.kt:219,229` の 4 か所
- MAUI の経路: `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeFont.kt:34` が書体名を `FontFamily(Typeface.create(名前, NORMAL))` に、太字と斜体を `fontWeight` / `fontStyle` に分けて渡す。書体だけを写して太さを重ねないと、今出ている太字が消える
- Compose の版: 本体のビルドで使う ui-text は 1.9.5、MAUI の消費側の NuGet は 1.11.4。どちらの版でも `LoadedFontFamily` の中身の型 (`AndroidTypeface`・`AndroidTypefaceWrapper`) は Kotlin の internal で、本体からは名前を参照できない (1.9.5 でコンパイルして確認)

## 検討した選択肢 (却下案と理由を含む)

`FontFamily(Typeface)` の中身の取り出し方 (中身の型が internal のため):

- 採用: 公開 API の `createFontFamilyResolver(...).resolveAsTypeface(...)` に取り出させる。resolver を作るには `Context` が要るが、読み込み済みの `Typeface` の取り出しでは使われない (1.9.5 と 1.11.4 のバイトコードで確認) ので、`EffectiveStyle.kt` の中でシステムの `Resources` だけを返す空の `Context` から 1 つ作る
- 却下: `AndroidTypefaceWrapper` を Java のファイルから参照する、または可視性エラーを抑制する。Compose の内部型に依存し、消費側の Compose の版が動くと実行時に壊れ得る (本体と MAUI の消費側で既に版が違う)
- 却下: リフレクション。消費側の R8 で名前が変わると、書体が黙って効かなくなる
- 却下: `EffectiveStyle.from` と `toTypeface` に本物の `Context` を引き回す。本体の約 17 か所とテストの約 70 か所の呼び出しを変えることになり、触るファイルが多い

## 決定事項

- 写す書体は、汎用の 4 種 (Monospace / Serif / SansSerif / Cursive) と `FontFamily(Typeface)`。委任状の前倒しの判断 (2026-11-30) のとおり
- 写せない書体 (`Font` から作った `FontFamily` など) は既定の書体に落とし、太さと斜体は効かせる。ログは出さない。範囲は公開の KDoc (`CellStyle`・`Theme`) に書く。委任状の前倒しの判断のとおり
- `FontFamily(Typeface)` には太さと斜体を重ね、指定の無い側は元の `Typeface` の値を残す。どちらも無指定なら元の `Typeface` をそのまま使う。`fontSynthesis` は読まない。委任状の前倒しの判断のとおり
- 斜体を写し、太字化で斜体を落とす 4 か所 (`KsWheelView.kt`・`DateSelectionSheet.kt`・`SheetChrome.kt` の 2 か所) も直す。委任状の前倒しの判断のとおり
- MAUI の書体名は Android が知っている名前だけが効く。bridge の本体は変えず、テストで固定する。委任状の前倒しの判断のとおり
- 含めないもの: フォントリソースの書体、MAUI の登録名、EntryCell の入力欄。何も書体を指定していない画面の見た目は変えない。委任状の前倒しの判断のとおり
- 自律決定 (ksn-autopilot、根拠: 優先順の 4): `FontFamily(Typeface)` の中身は、`EffectiveStyle.kt` の中に閉じた公開 API の resolver で取り出す (上の選択肢)。内部型に依存せず、触るファイルが 1 つで済むため
- 自律決定 (ksn-autopilot、根拠: 優先順の 1「写せない書体は既定の書体に落とす」): Compose の `Typeface` を利用者が独自に実装したものは resolver が例外を投げるので、写せない書体として既定の書体に落とす
- 自律決定 (ksn-autopilot、根拠: 優先順の 4): 見た目の確認は、Sample を一時的に変えてエミュレータで前後の画面を撮り、`evidence/` に置いて戻す
- 照合結果: `evidence/` の before / after を照合し 2026-11-30 自動照合 (ksn-autopilot、オーナー未確認)。指定した書体・太さ・斜体が効き、何も指定していない行は前後で画素が一致した (`evidence/verification.txt`)
- 蒸留時に反映: concepts・`core/styling/style-resolution.md` (Android の font の写し) — 効く書体の範囲 (汎用の 4 種と `FontFamily(Typeface)`)、太さと斜体の重ね方 (指定の無い側は元の値を残す)、写せない書体は既定の書体になること
- 蒸留時に反映: concepts・`maui/api/maui-styling.md` — Android では、端末が知っている書体名だけが効き、知らない名前 (MAUI の登録名を含む) は既定の書体になること

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

なし

## 未決の論点

なし

## UI 素材 (ui/references/ の一覧と注釈)

なし (モックは要らない — 委任状の前倒しの判断)

## 変更級の推奨: S / M / L (理由)

S (ksn-autopilot が判定): Android の書体の写しの不具合修正。公開 API の形は変わらず、直すのは内部の変換 1 か所と太字化の 4 か所に閉じ、元に戻しやすい
