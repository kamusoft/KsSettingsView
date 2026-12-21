# セカンドオピニオン: cell-title-multiline (spec-001)
**相方**: codex / **label**: so-spec-cell-title-multiline-001 / **日付**: 2026-12-20 / **対象**: 提案一式 (92c54c3)
---
**判定は修正要求です。** 両 OS のデルタスペックで、改行、幅の下限、固定行高の条件が衝突しています。Android の複数行入力と iOS の変換中の再描画にも、現行実装との不整合があります。

1. **Major — 明示改行がある行に「1 行で描く」と「改行を保つ」の両方を要求している。** たとえば title が `A\nB`、値が `ON` なら、最長行の自然幅の和は収まっても、両方を 1 行で描く条件と改行を保つ条件が同時に成立します。`EntryCell` でも、title の自然幅が上限内なら 1 行とされ、改行の扱いが決まっていません。**推奨修正**は、明示改行の保持を幅の判定から独立させ、各段落の幅が収まる場合の配分と縦揃えを定義することです。title と値のそれぞれに改行がある場合と `EntryCell` を Scenario に加えてください。 [iOS spec.md:91](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:91) · [Android spec.md:91](kasane/changes/cell-title-multiline/specs/settings-view-android-ui/spec.md:91) · [EntryCell の要件:132](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:132)

2. **Major — 1 割の下限と余りの再配分で、最終的な幅が一意に決まらない。** 分ける幅が 100、比率が 0.5、値の自然幅が 5、title の自然幅が 100 を超える場合、余りをすべて渡す Scenario では `95 / 5`、最終幅にも 1 割の下限を適用すると `90 / 10` です。また、icon とアクセサリの幅を維持した結果、分ける幅が 0 になる場合や、割り当てた幅に 1 字も収まらない場合の挙動がありません。**推奨修正**は、下限を初回配分と最終配分のどこに適用するか、余りの移譲順、幅が足りない場合の表示を明文化することです。値が空文字の場合に列と間隔を確保するかも決め、両 OS で同じ入力と期待幅を使ってください。 [iOS spec.md:15](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:15) · [Android spec.md:110](kasane/changes/cell-title-multiline/specs/settings-view-android-ui/spec.md:110) · [core ADR-0039:23](kasane/decisions/core/0039-title-value-split-by-ratio-when-not-fitting.md:23)

3. **Major — Android の既存の複数行入力が、変更後の `EntryCell` 契約と衝突する。** 提案は入力挙動を対象外としていますが、Android の要件は入力文字を 1 行に保ち、入力中の行高も変わらないとしています。現行は `TYPE_TEXT_FLAG_MULTI_LINE` を受け付け、Enter で改行する既存テストがあります。**推奨修正**は、入力欄の行数と Enter の挙動を現行の入力設定に従わせ、入力文字列から独立させる対象を title の配分と折り返しに限定することです。比率を指定した複数行 `EntryCell` でも Enter が改行になり、title の幅が変わらない Scenario を追加してください。 [Android spec.md:132](kasane/changes/cell-title-multiline/specs/settings-view-android-ui/spec.md:132) · [proposal.md:29](kasane/changes/cell-title-multiline/proposal.md:29) · [InputCellsTest.kt:535](android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/InputCellsTest.kt:535)

4. **Major — iOS の変換中テキストの保持は、現行の再描画をそのまま使うと保証できない。** 現行の `EntryCellView.render` は、入力欄とモデルの文字列が異なると `textField.text` にモデル値を代入します。IME の未確定文字列とモデル値が異なる状態で比率だけを変えても、Theme の再構成がこの経路を通ります。現在の Scenario は長い文字の入力後に幅とフォーカスを見るため、この上書きを検出できません。**推奨修正**は、同じ Cell の変換中に比率・幅だけが変わる場合の保持を明記し、既存のモデル値更新との優先関係を決めることです。未確定文字列、フォーカス、確定後の入力結果を確認する Scenario と検証タスクを追加してください。 [iOS spec.md:134](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:134) · [EntryCellView.swift:124](ios/Sources/KsSettingsViewUI/EntryCellView.swift:124) · [KsSettingsViewController.swift:468](ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:468)

5. **Major — 端末の文字サイズ変更と Theme の差し替えが、同じ受け入れ条件として扱われている。** タスク 5.2 は表示中の端末文字サイズ変更への追随を求めますが、両 OS の Scenario はフォントを変えた `Theme` の再適用を操作にしています。iOS の title フォント解決には固定の point size を使う経路があり、Android の `onConfigurationChanged` は夜間モードとロケールだけを判定します。**推奨修正**は、同じ Theme のまま端末設定を変える場合と、アプリが Theme を差し替える場合を別々に定義することです。対象のフォント指定と、Android でホストが構成変更を自前処理する場合の期待を決め、既存ホスト上での測り直しをスパイクに含めてください。 [tasks.md:47](kasane/changes/cell-title-multiline/tasks.md:47) · [iOS spec.md:156](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:156) · [EffectiveStyle.swift:123](ios/Sources/KsSettingsViewUI/EffectiveStyle.swift:123) · [KsSettingsView.kt:533](android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:533)

6. **Major — 全文表示と行高の Scenario に必要な前提がない。** MAUI の初回表示と両 OS の `SwitchCell` の Scenario は、固定行高でも「全文が見えるまで伸びる」と読めます。可変行高でも、必要な高さが解決済みの最低行高を超えなければ、折り返しが起きても行は伸びません。**推奨修正**は、伸びる・縮むことを検証する Scenario の GIVEN に、可変行高と最低行高をまたぐテスト条件を明記することです。固定行高で全文が入らない場合は、どこまで表示し、隣の行やアクセサリへのはみ出しをどう扱うかを定めてください。 [maui-core spec.md:15](kasane/changes/cell-title-multiline/specs/maui-core/spec.md:15) · [iOS spec.md:67](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:67) · [Android spec.md:148](kasane/changes/cell-title-multiline/specs/settings-view-android-ui/spec.md:148)

7. **Major — native の Theme 差し替え Scenario に対応する状態更新が `Side Effects` にない。** 両 OS で、未指定へ戻す Scenario は Theme の差し替えを操作にしています。既存の適用経路では Store が現在の Theme を保持・配信し、直接適用の経路では Controller / View が現在値を保持します。その値は操作後も残り、後続の描画や接続時に読まれます。**推奨修正**は、Theme の適用を扱う要件で現在値の更新を宣言し、Scenario で更新後の値と再描画を確認することです。MAUI 側にある snapshot と native Theme の更新宣言は、この契約と対応づけてください。 [iOS spec.md:45](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:45) · [Android spec.md:45](kasane/changes/cell-title-multiline/specs/settings-view-android-ui/spec.md:45) · [SettingsRootStore.swift:332](ios/Sources/KsSettingsViewUI/SettingsRootStore.swift:332) · [SettingsRootStore.kt:319](android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SettingsRootStore.kt:319)

8. **Minor — 高さの追随に、同じ表示行の内容更新を検証する Scenario がない。** 要件は title・値・アクセサリの変化を列挙していますが、Scenario は Theme、幅、スクロールによる再利用が中心です。既存の幅配分テストを維持しても、比率指定中に Picker の値が長くなった後、同じ行で短い値や値なしへ戻したときの古い幅制約や高さの残留は検出できません。**推奨修正**は、表示中の同一 ID の行を通常の更新経路で変更し、幅・行数・高さが増減する Scenario を両 OS に追加することです。全文表示の判定では、必要高に加え、実際の描画範囲と末尾の文字まで表示されていることを確認してください。 [iOS spec.md:150](kasane/changes/cell-title-multiline/specs/settings-view-ios-ui/spec.md:150) · [Android spec.md:150](kasane/changes/cell-title-multiline/specs/settings-view-android-ui/spec.md:150) · [tasks.md:17](kasane/changes/cell-title-multiline/tasks.md:17)

有限の範囲外値は丸め、非有限値には未指定としての描画を定義しているため、`Requires` の追記は不要と判断しました。`tasks.md` に `decisions/`・`handbook/`・`concepts/` の書き換えタスクはありません。`ios-short-value-title-expands` は別 change として扱いました。レビューは静的確認のみで、ビルド・テストの実行やファイル変更は行っていません。

## 突き合わせ結果

ホスト側の自己レビューは 1 周目で 2 点 (1 割の基準になる幅・端数の丸め) を直しており、下の 8 件はどれも相方だけが挙げた。根拠が特定されているので、すべて採用して提案に反映した。オーナーの判断が要るものは無い (今の契約か決定済みの内容から答えが決まるため)。

| # | 採否 | 反映 |
|---|---|---|
| 1 | 採用 | 改行は幅の判定と独立に保つ。自然な幅は最も長い行の幅。改行を含む Scenario を追加 |
| 2 | 採用 | 比率を 0.1〜0.9 に丸めるだけにし、余った幅はすべてもう片方へ渡す。空文字の値は値のない行として扱う。1 文字も入らない幅の扱いを追加 |
| 3 | 採用 | 入力欄の行数と Enter の扱いは今の設定のまま。Android の複数行の入力の Scenario を追加 |
| 4 | 採用 | 変換中の文字の保持という新しい保証は置かず、入力中の描き直しの扱いを変えないことに改めた |
| 5 | 採用 | 端末の文字の大きさが届く経路は今のままと書き、`Theme` の差し替えと分けた。タスク 5.2 に経路ごとの確認を書いた |
| 6 | 採用 | Scenario の前提に可変高さと最低の高さを書いた。固定の高さでは隣の行へはみ出さないことを追加 |
| 7 | 採用 | `Theme` の差し替えを操作にする 2 つの Requirement に、保持する `Theme` の更新を書いた |
| 8 | 採用 | 同じ ID の行の値を長く・短く・なしにする Scenario と、末尾の文字まで描かれていることの確認を追加 |
