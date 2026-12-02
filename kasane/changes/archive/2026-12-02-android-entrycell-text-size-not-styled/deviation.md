# Deviation: android-entrycell-text-size-not-styled

- [付随修正] android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellStyle.kt の型の KDoc: 「`EntryCell` の入力欄の文字には効かない」を、入力欄の文字と placeholder が `valueTextFont` の書体・大きさで描かれる記述に直した。理由: 入力欄が valueText の書体・大きさに従うようになり、公開 KDoc が旧い契約を案内したままになるため (2026-12-02)
- [付随修正] android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellStyle.kt の `@property valueTextColor` の KDoc: 使う箇所の列挙に EntryCell の入力欄の文字を足した。理由: 入力欄の色は既に valueTextColor に従っていて、同じファイルの同じ契約の記述を直したため (2026-12-02)
- [乖離] 決定事項「入力欄に valueText の書体と大きさを渡す」の例外: inputType がパスワード (伏せ字) の行は、書体を Android が設定する等幅のまま残し、大きさだけ valueText に従わせる。その行の placeholder も等幅のまま。理由: 書体を上書きすると伏せ字の点が詰まって数えにくくなるため。オーナー判断 (2026-12-02)。蒸留時に反映: concepts・`core/cells/input-cells.md` — Android のパスワードの行の書体の例外
