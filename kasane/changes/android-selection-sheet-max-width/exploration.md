# Exploration: android-selection-sheet-max-width

## 課題 / 動機

起票元: ../Remorica/kasane/changes/archive/2026-12-21-renewal-ui-foundation/deviation.md

Android の広い画面で `PickerCell` の選択シートを開くと、幅が 640dp になる。アプリが決めた幅の上限に合わせる方法が無い。

- 見つけた場面: 復習帳のリニューアルで、広い画面に対応させたとき (2026-12-21、KsSettingsView 0.1.0-beta.15、Android のタブレットのエミュレータ)。復習帳は、設定の画面の中身と下から出るシートの幅を 600dp までにそろえている。設定の画面の選択シートだけが 640dp で、ほかより広い
- 640dp は、Material の `BottomSheetDialog` の標準の最大幅である。`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheet.kt` は、`BottomSheetBehavior.maxWidth` を読むだけで、設定していない
- 数・時刻・日付の選択シート (同じフォルダーの `NumberSelectionSheet.kt`・`TimeSelectionSheet.kt`・`DateSelectionSheet.kt`) も `BottomSheetDialog` を使っているので、同じ幅になると見ている (画面では見ていない)

表示の崩れは無く、操作もできる。復習帳は、この 1 か所だけを 640dp のまま受け入れている。

## 検討した選択肢 (却下案と理由を含む)

なし (未検討)。`Theme` にシートの最大幅の指定を足し、指定が無ければ今の 640dp のままにする形が考えられる。

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- 指定を `Theme` に置くか、Cell ごとにも置くか。4 種類のシート全部に効かせるか
- iOS の選択面にも同じ指定を置くか。iPad での幅は OS が決めていて、復習帳では困っていない
- 選択シートの地の色の指定 (`picker-sheet-background-color`) と、まとめて扱うか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
