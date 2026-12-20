# セカンドオピニオン: picker-sheet-text-color (spec-001)
**相方**: codex / **label**: so-spec-picker-sheet-text-color-001 / **日付**: 2026-12-20 / **対象**: 提案一式 (proposal.md / specs/ / tasks.md / ui/brief.md)

---
**判定は修正要求です。** 実装前に、表示中の iOS ホイールの扱い、Android カレンダーの無効色、MAUI の Theme 更新契約を確定してください。

1. **Major — iOS のホイールを開いたまま Theme を更新すると、未確定の選択までリセットされ得ます。** 共通仕様は開いた時点の配色を保持するとしていますが、現行の `applyTheme` は可視セルを再構成します。NumberPickerCell の `render` は選択位置をモデル値から設定し直し、Toolbar も再生成します。TimePickerCell と DatePickerCell の `wheels` でも、再描画時に picker の値と Toolbar を設定し直します。**推奨修正**　色だけの Theme 更新では、開いているホイールの配色と未確定値を保持し、新しい色は次の提示から使うと明記してください。ホイールで値を動かし、Theme の適用後もその値を確定でき、開き直すと新しい色になるところまで iOS の検証に含めてください。  
   tasks.md:27 (`kasane/changes/picker-sheet-text-color/tasks.md:27`) · KsSettingsViewController.swift:467 (`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:467`) · NumberPickerCellView.swift:87 (`ios/Sources/KsSettingsViewUI/NumberPickerCellView.swift:87`)

2. **Major — Android カレンダーの無効な確定ラベルと、無効な選択日の塗りで別の色が必要です。** 現行の `disabledAccent` は無効な確定ラベル、選択日の塗り、選択中の年の塗りで共有されています。これを新しい字の色から導くと塗りまで変わり、選択日と選択中の年の塗りを維持する要件に反します。**推奨修正**　確定ラベル専用の無効色を設け、ダイアログ背景に対する既存の合成規則を使うとタスクに明記してください。新しい字色を指定しても、無効な選択日と年の塗りが従来のアクセントから解決されることを検証してください。  
   Android デルタスペック:43 (`kasane/changes/picker-sheet-text-color/specs/settings-view-android-ui/spec.md:43`) · tasks.md:12 (`kasane/changes/picker-sheet-text-color/tasks.md:12`) · DateCalendarDialog.kt:361 (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:361`) · DateCalendarDialog.kt:444 (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:444`)

3. **Major — 共通および MAUI の Scenario が、プラットフォーム別の要件と両立しません。** 共通仕様の「確定の塗りの項目は字を変えない」は、`androidButtonColor` を指定した Spinner でも塗りが Theme の指定色になると読めます。また「字の色の項目は字だけを変える」には OS と形式の指定がなく、承認モックでは従来色を保つ iOS ホイールの選択行まで色 B の対象になります。MAUI の色適用 Scenario にも OS の前提がなく、iOS 25 以前の完了に適用する色を判定できません。**推奨修正**　Scenario ごとに OS、形式、上書きの有無を前提に置いてください。MAUI では iOS 25 以前の完了が `PickerAccentTextColor` で描かれるケースも追加してください。  
   共通デルタスペック:33 (`kasane/changes/picker-sheet-text-color/specs/cell-types-input/spec.md:33`) · 共通デルタスペック:48 (`kasane/changes/picker-sheet-text-color/specs/cell-types-input/spec.md:48`) · MAUI デルタスペック:22 (`kasane/changes/picker-sheet-text-color/specs/maui-core/spec.md:22`)

4. **Major — MAUI の `Side Effects` に、接続前から保持する Theme の更新が抜けています。** `KsSettingsController.SetTheme` は Native 接続の有無にかかわらず `_theme` を更新し、接続時にその値を Gateway へ配信します。現状の契約欄は Native 側の更新だけを列挙しています。また、snapshot の値が異なれば配信を抑止しないという説明がありますが、現行の MAUI 側は snapshot の同値判定で配信を制御していません。**推奨修正**　MAUI 側で保持する snapshot の更新を列挙し、接続済みなら現在の Gateway に届け、未接続なら接続時に届けると定義してください。iOS で Android 専用項目だけを変えた場合は、共通 snapshot の変更と Native の実効 Theme の変更を区別して期待結果を書いてください。  
   MAUI デルタスペック:17 (`kasane/changes/picker-sheet-text-color/specs/maui-core/spec.md:17`) · MAUI Bridge デルタスペック:22 (`kasane/changes/picker-sheet-text-color/specs/maui-bridge/spec.md:22`) · KsSettingsController.cs:201 (`maui/KsSettingsView.Maui/Internals/KsSettingsController.cs:201`) · KsSettingsController.cs:427 (`maui/KsSettingsView.Maui/Internals/KsSettingsController.cs:427`)

5. **Minor — Android カレンダーで「今年」が選択中の年でもある場合と、Activity 再生成時の配色が未定義です。** 現行コードは「今年」の字と選択中の年の字に別の色を渡しています。また、Activity 再生成後の再提示では、復元時の Theme から配色を解決し直します。承認モックは「今年」と選択中の年が異なるケースを示し、共通仕様は開いた時点の配色を保持するとしています。**推奨修正**　「今年」の新しい字色は選択中の年の文字色に優先するかを決めてください。再提示では復元時点の Theme を使う現行ルールも明記し、開いたままの Theme 更新と Activity 再生成を別々に検証してください。  
   Android デルタスペック:43 (`kasane/changes/picker-sheet-text-color/specs/settings-view-android-ui/spec.md:43`) · DateCalendarDialog.kt:444 (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:444`) · KsSettingsView.kt:1440 (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:1440`)

6. **Minor — iOS の `Theme` に現行 API にない `hash` を要求しています。** `Theme` は `Equatable` で、ハッシュ実装はありません。タスクどおり進めると、新しい色の比較に加えて、公開型のハッシュ契約まで設計することになります。**推奨修正**　同値判定の要件とタスクを `==` に揃え、各色だけを変えた Theme が非同値になることを検証してください。  
   iOS デルタスペック:84 (`kasane/changes/picker-sheet-text-color/specs/settings-view-ios-ui/spec.md:84`) · tasks.md:25 (`kasane/changes/picker-sheet-text-color/tasks.md:25`) · Theme.swift:40 (`ios/Sources/KsSettingsViewUI/Theme.swift:40`)

7. **Minor — 検証計画に、実 Gateway と外観変更を観測できる手順がありません。** タスク 4.4 が挙げる MAUI の単体テスト環境は仮の Gateway を使うため、iOS の実 Gateway で Android 専用項目が輸送されないことは直接確認できません。タスク 5.2 の一時指定だけでは、`AppThemeBinding` が表示中の外観変更で再評価され、次の選択面に届くという要件も判定できません。また、タスク 5.1 が照合対象に含める iOS カレンダーは承認モックに掲載されていません。**推奨修正**　実 Binding と facade の確認を検証ホストに割り当て、外観切り替え、選択面の開き直し、指定値から `null` に戻す手順と期待色を追加してください。iOS カレンダーの照合基準は `ui/brief.md` に部位ごとに記載してください。  
   tasks.md:52 (`kasane/changes/picker-sheet-text-color/tasks.md:52`) · tasks.md:60 (`kasane/changes/picker-sheet-text-color/tasks.md:60`) · MAUI テストプロジェクト:3 (`maui/KsSettingsView.Maui.Tests/KsSettingsView.Maui.Tests.csproj:3`) · ui/brief.md:11 (`kasane/changes/picker-sheet-text-color/ui/brief.md:11`)

静的レビューのみ実施しました。`tasks.md` に長命層を書き換えるタスクはありません。色入力そのものを拒否する条件も見当たらず、色指定に関する `Requires` の追加は不要と判断しました。

## 突き合わせ結果

突き合わせの相手はホスト側の自己レビュー (2 周、指摘 1 件を修正済み)。7 件とも自己レビューでは挙がっていない相方だけの指摘で、どれも該当箇所と実害の筋道が示されていた。依頼元がコードで確かめた材料 (2026-12-20) と、このセッションでのコードの確認 (`maui/KsSettingsView.Maui/Internals/KsSettingsController.cs` の `SetTheme` と接続時の `gateway.SetTheme(_theme)`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt` の `restoreCalendarDialogIfPending`、`DateCalendarDialog.kt` の `disabledAccent` の共有) で根拠を確かめた。

| # | 重要度 | 採否 | 反映 |
|---|---|---|---|
| 1 | Major | 採用 (推奨修正とは違う形) | 指摘の事実 (iOS のホイール型は表示中の行の再構成でツールバーと picker の値を組み直す) は依頼元のコードの確認と一致し、共通の仕様の「開いた時点の配色を保つ」は iOS のホイール型の今の挙動と食い違っていた。推奨修正の「開いているホイールの配色と未確定値を保持する」は挙動の変更で、決定事項 (色の指定だけで、挙動は変えない) の範囲を越えるので採らない。仕様の契約を「Theme を変えたあとに開いた選択面は新しい値で描く」までに絞り、表示中の扱いは変更前と同じとした (cell-types-input、settings-view-ios-ui、maui-core、brief.md、tasks.md 2.3・2.5)。選びかけの値が戻る件は変更前からの問題として proposal の Non-Goals に書き、起票は依頼元に任せた |
| 2 | Major | 採用 | `disabledAccent` が無効な確定の字と無効な選択日・選択中の年の塗りで共有されていることをコードで確認した。確定の字だけの無効色を分け、塗りはアクセントの色から導いたまま残すことを仕様・Scenario・tasks.md 1.4・1.5 に書いた |
| 3 | Major | 採用 | cell-types-input の Scenario に OS・形式・`androidButtonColor` を指定しない前提を置いた。iOS のホイールの選択中の行は変更前からアクセントの色で描かないことを THEN に添えた。maui-core に OS ごとの Scenario (Android / iOS 26 以降 / iOS 25 以前) を分けて書いた |
| 4 | Major | 採用 | `SetTheme` が接続の有無に関わらず snapshot を控え、接続時に配信することを確認した。maui-core と maui-bridge の Side Effects に「facade が控える Theme の snapshot: 更新」を足し、接続前の指定が接続時に届く Scenario を足した。「snapshot が等しくないので配信を捨てない」という理由は事実と違っていたので消し、同じ値の再適用を止めるのは native の Theme の同値判定だと書き直した。iOS で Android だけの項目を変えたときの、snapshot と native の実効の Theme の区別も書いた |
| 5 | Minor | 採用 | 「今年」が選択中の年でもあるときは選択中の年の字の色 (変更前と同じ) とした (依頼元の材料。決定事項で選択中の年の塗りはアクセントの色のまま残すため)。Activity の再生成のあとの再提示は提示し直した時点の Theme で描く (変更前と同じ) ことを、仕様と Scenario とテストのタスクに書いた |
| 6 | Minor | 採用 | iOS の `Theme` は `Equatable` だけで、`Hashable` の適合も `hash(into:)` も無い (依頼元が確認)。仕様と tasks.md 2.1 を `==` だけにした |
| 7 | Minor | 採用 | tasks.md 4.4 で、fake Gateway の単体テストで確かめられる範囲を絞り、実際の Gateway と Binding はビルドと 5.2 の検証ホストに回した。5.2 に外観の切り替え・開き直し・`null` に戻す手順と期待を書いた。iOS のカレンダー型の部位ごとの照合の基準を brief.md に足し、5.1 から参照した |

- 確定: 0 件 (ホスト側の自己レビューと一致した指摘は無い)
- 採用: 7 件 (Major 4・Minor 3)
- 降格: 0 件
- 未解決 (NEEDS_DISCUSSION): 0 件
- オーナーの決定事項を変える必要が出た指摘は無い (1 は決定事項の範囲に合わせて、推奨修正と違う形で反映した)
