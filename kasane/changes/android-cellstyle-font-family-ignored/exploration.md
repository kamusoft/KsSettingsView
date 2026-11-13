# Exploration: android-cellstyle-font-family-ignored

## 課題 / 動機

起票元: ../KsAppKMP/kasane/changes/archive/2026-11-14-billing-module/

- 何が起きたか: Android で `CellStyle` (と Theme) の `titleFont`・`descriptionFont`・`valueTextFont` などに渡した Compose の `TextStyle` のうち、`fontFamily` が反映されない。太さ (`fontWeight`) と大きさ (`fontSize`) だけが効き、書体はいつも既定の書体になる。斜体 (`fontStyle`) も同じく反映されない
- 見つけた文脈: KsAppKMP のリファレンスアプリ (Android) の課金のデモで、「渡している ID」の行の説明を等幅の書体 (`FontFamily.Monospace`) で出そうとしたが、等幅にならなかった。版は 0.1.0-beta.10。利用側は今、その行を CustomCell で自前で描いて回避している
- 原因の箇所 (タグ 0.1.0-beta.10。HEAD でも同じファイルに差分なし): `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt` の `TextStyle.toTypeface()` が `Typeface.create(Typeface.DEFAULT, numericWeight, /* italic = */ false)` を返し、`fontFamily` と `fontStyle` を読んでいない
- iOS との違い: iOS の `CellStyle.descriptionFont` などは `UIFont` を受け取り、等幅の書体がそのまま効く (KsAppKMP の iOS の同じ行は組み込みの `LabelCell` に等幅の `UIFont` を渡して描けている)。同じ指定で両 OS の見た目がそろわない
- 提案する対応 (判断は KsSettingsView に委ねる): `TextStyle` の `fontFamily` (少なくとも `FontFamily.Monospace`・`Serif`・`SansSerif` などの汎用の書体) と `fontStyle` を `Typeface` に写す。写せない書体 (Compose の `Font` から作った `FontFamily` など) の扱いを決め、文書に書く

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- Compose の `FontFamily` を Android View 系の `Typeface` へ写す範囲 (汎用の書体だけか、リソースやファイルの書体も含めるか)
- 写せない書体を受け取ったときの扱い (既定の書体に落とす・警告を出す・文書で範囲を示す)

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S / M / L (理由)

未判定 (暫定 S: Android の書体の写しの不具合修正で、公開 API は変わらない見込み)
