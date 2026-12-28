# セカンドオピニオン: picker-action-text-override (spec-001)
**相方**: codex / **label**: so-spec-picker-action-text-override-001 / **日付**: 2026-12-28 / **対象**: 提案一式 (exploration.md・proposal.md・specs/・tasks.md・ui/brief.md)

---

**実装前に解消すべき指摘は Major 3 件、Minor 3 件です。** コミット済みの実装・テストを基準に静的レビューしました。ビルド・テストの実行とファイルへの書き込みは行っていません。

### Major

1. **幅に収まらない文言の扱いが未定義です。** 共通仕様は渡された文字列をそのまま表示すると定め、UI Brief は文言とそれに伴う幅の変化だけを許容しています。既存の Android シートは操作ラベルを一行で描き、左右の固有幅の合計が利用可能幅を超えた場合の配分を定めていません。長い翻訳や大きい文字サイズで、片方の操作が見切れても合否を判定できません。**推奨修正**　表示領域を超えた場合の省略・折り返しの扱い、両操作を引き続き使えること、読み上げに渡す文字列を明記し、狭い画面で長い文言を両方指定する確認を追加してください。 [cell-types-input/spec.md:17](kasane/changes/picker-action-text-override/specs/cell-types-input/spec.md#L17) · [ui/brief.md:21](kasane/changes/picker-action-text-override/ui/brief.md#L21) · [SheetChrome.kt の幅配分](android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SheetChrome.kt#L301)

2. **表示中の iOS ホイールの合否が決まりません。** `exploration.md` は新しい文字が次回の提示から効くと説明します。共通仕様は表示中の行を再構成してツールバーを組み直すと記載しますが、既存の実装は `inputAccessoryView` を差し替えるだけで、組み直したツールバーがその場で見えるかまでは定まりません。現行 Scenario は Theme 適用後に開くため、この差を検出できません。**推奨修正**　開いているホイールの表示に対して何を保証するかを揃え、開いたまま Theme を変更した時点と、閉じて開き直した時点をそれぞれ確認してください。 [exploration.md:54](kasane/changes/picker-action-text-override/exploration.md#L54) · [cell-types-input/spec.md:21](kasane/changes/picker-action-text-override/specs/cell-types-input/spec.md#L21) · [NumberPickerCellView.swift:126](ios/Sources/KsSettingsViewUI/NumberPickerCellView.swift#L126)

3. **`Side Effects` が、同じ Requirement で約束する Theme 更新を取りこぼしています。** 共通仕様は Store 経由で新しい Theme を適用する Scenario を含みながら、副作用を「なし」としています。実際には Store が後続の画面で参照する `theme` を更新します。MAUI 側も snapshot と native Theme の更新を列挙していますが、変更操作で保存される `SettingsView` の BindableProperty 値が抜けています。**推奨修正**　表示時の文字解決と Theme 適用を別の Requirement にし、適用側に保持される状態の更新を列挙してください。MAUI 側には BindableProperty 値の更新を追記してください。 [cell-types-input/spec.md:25](kasane/changes/picker-action-text-override/specs/cell-types-input/spec.md#L25) · [SettingsRootStore.swift:339](ios/Sources/KsSettingsViewUI/SettingsRootStore.swift#L339) · [maui-core/spec.md:16](kasane/changes/picker-action-text-override/specs/maui-core/spec.md#L16)

### Minor

4. **Android の再提示 Scenario では、古い Theme を使う実装も合格します。** 再提示時点の Theme を使う契約に対し、Scenario は再生成の前後で同じ文字を使っています。**推奨修正**　文言 A で開き、再生成後の Host に文言 B を適用して復元し、B が表示されることを確認してください。既存の色の復元テストがこの区別を検証しています。 [settings-view-android-ui/spec.md:33](kasane/changes/picker-action-text-override/specs/settings-view-android-ui/spec.md#L33) · [DateCalendarRecreationTest.kt:295](android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt#L295)

5. **確定時に「1 回だけ」届く通知の対象が曖昧です。** iOS の複数選択とカレンダーでは、確定直後と閉じ切った後に同じ値を別々の callback で通知します。現行 Scenario では、一方が失われても、どちらかが 1 回届けば合格と読めます。**推奨修正**　即時の値通知と閉じ切り通知を個別に数え、対象の形式ではそれぞれ 1 回かつ既存順序で届くこと、取消ではどちらも発火せず閉じることを明記してください。 [cell-types-input/spec.md:47](kasane/changes/picker-action-text-override/specs/cell-types-input/spec.md#L47) · [PickerListViewController.swift:344](ios/Sources/KsSettingsViewUI/PickerListViewController.swift#L344) · [DatePickerCalendarSheetController.swift:207](ios/Sources/KsSettingsViewUI/DatePickerCalendarSheetController.swift#L207)

6. **ソース互換性の記述が広すぎます。** 末尾の既定引数追加は通常の初期化呼び出しを維持できますが、Swift で既存の `Theme.init` を旧シグネチャの関数値として利用するコードには影響します。**推奨修正**　互換性を維持する呼び出し方を Impact に明記し、旧シグネチャの関数参照まで維持する要件がある場合は互換経路を受け入れ条件に加えてください。 [proposal.md:33](kasane/changes/picker-action-text-override/proposal.md#L33) · [Theme.swift:227](ios/Sources/KsSettingsViewUI/Theme.swift#L227)

現行の `Requires` には範囲外 Scenario を追加すべき項目はありません。幅を超える入力を拒否または無視する仕様に決めた場合は、その条件と範囲外 Scenario が必要です。`tasks.md` に `kasane/decisions/`、`handbook/`、`concepts/` を書き換える実装タスクはありません。

## 突き合わせ結果

ホスト側の自己レビュー (2 周) の指摘は無し。相方の指摘の採否:

- 1 (幅に収まらない文言): 採用。1 行で表示し、幅が足りないときはタイトルが先に縮む今の配分のままにすること、取消と確定が並ばない長さは保証しないことを cell-types-input に足した。doc コメントで短い語を渡すよう案内する
- 2 (表示中の iOS のホイール): 採用。開いているホイールにその場で見えるかは保証しない、と cell-types-input に足した
- 3 (Side Effects): 降格。cell-types-input の Requirement は表示時の文字の決め方で、Theme の適用 (Store の更新) は既存の能力の操作が起こす。前例 (`kasane/changes/archive/2026-12-20-picker-sheet-text-color/`) と同じ数え方。BindableProperty の値は、呼び出し側が代入した値そのもので、実装が起こす変更に数えない
- 4 (Android の提示し直しの Scenario): 採用。作り直しの前後で違う文字を使う Scenario に直した
- 5 (確定の通知の数え方): 採用。値の通知と閉じ切りの通知が、変更前と同じ回数と順序で届くと書いた
- 6 (ソース互換の書き方): 採用。proposal.md の Impact に、`Theme.init` を関数の値として使うコードは対象外と書いた
