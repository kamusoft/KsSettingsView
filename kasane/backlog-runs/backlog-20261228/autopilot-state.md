# 自律実行の状態: backlog-20261228

実行: 1 回目 (開始 2026-12-28 / 起点 `develop` `b6e6a62`)

| 項目 | 状態 | ブランチ | マージの SHA | 備考 |
|---|---|---|---|---|
| android-content-update-lost-on-successive-submit | 完了 | `autopilot/backlog-20261228--android-content-update-lost-on-successive-submit` | `cc0e92c` | まだ通知していない Cell をためておき、最後の反映のあとにまとめて通知するように直した |
| picker-action-text-override | 完了 | `autopilot/backlog-20261228--picker-action-text-override` | `cf84148` | `Theme` に `pickerCancelText` と `pickerConfirmText` (MAUI は `PickerCancelText` と `PickerConfirmText`) を足し、選択面すべてでアプリの文字を出せるようにした |
| ios-description-clipped-after-safe-area-narrows-row | 完了 | `autopilot/backlog-20261228--ios-description-clipped-after-safe-area-narrows-row` | `3ae8857` | 測ったときと幅が違えば 1 回だけ測り直すようにし、後からセーフエリアが変わっても全文が見えるようにした |
| ios-customcell-content-inserted-view-not-drawn | 完了 | `autopilot/backlog-20261228--ios-customcell-content-inserted-view-not-drawn` | `8956d7f` | 現れる View に `.transition(.identity)` を付ければ描かれると 4 つの OS で確かめ、`CustomCell` の doc コメントで案内した |
| android-radiocell-selected-description-always | 蒸留中 | `autopilot/backlog-20261228--android-radiocell-selected-description-always` | `f6e3a0c` | 印を読み上げの対象から外し、行が選択の状態を伝え、変わったときも知らせるようにした (Radio・SimpleCheck・Checkbox) |
