# 自律実行の状態: backlog-20261130

実行: 1 回目 (開始 2026-11-30 / 起点 `develop` `06e08c5`)

| フェーズ | 状態 | ブランチ | マージの SHA | 備考 |
|---|---|---|---|---|
| ios-transition-coordinator-use-after-free | 完了 | autopilot/backlog-20261130--ios-transition-coordinator-use-after-free | b8eddc0 | 戻る遷移の終わり際に現れた画面が、終わった遷移の情報へ 0.08 秒後に問い合わせて落ちていた。待ちの後に取り直すようにした |
| android-cellstyle-font-family-ignored | 完了 | autopilot/backlog-20261130--android-cellstyle-font-family-ignored | ce788cb | CellStyle と Theme の書体と斜体が変換で捨てられていたのを、汎用 4 種・Typeface から作った書体・斜体が効くようにした |
| ios-customcell-arrow-not-restored-after-enable | 蒸留中 | autopilot/backlog-20261130--ios-customcell-arrow-not-restored-after-enable | 2cb3480 | SwiftUI の更新の中から行を更新すると、フェードで挿入された矢印が遷移の出発点に留まる OS 側の挙動が原因。矢印の出し入れから遷移を外した |
