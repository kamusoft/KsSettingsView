# Exploration: ios17-rows-shift-on-remeasure-after-jump

## 課題 / 動機

iOS 17.5 で、一覧の途中へアニメーションなしで跳んだ直後に Header / Footer の再計測を要求する (`invalidateAccessoryMeasurement(target:)`) と、画面に見えている行が大きく動く。

`ios-tests-fail-on-older-os` の修正サイクル 1 で、17.5 の実アプリの副作用を調べていて見つかった (同 change の `evidence/accessory-request-side-effects.txt`)。

- 再現: 高さの違う CustomCell を含む 200 行の一覧を `scrollToItem(animated: false)` で途中へ送り、要求を 1 回出す。画面上の行が 510 → -26 へ動き、スクロール位置は変わらない。Root の要求でも Section の要求でも起きる
- 起きる条件: 跳び越えた行が一度も表示されておらず、推定高さのままであること。間の行を表示しながら送った場合は動かない。1200 行の LabelCell だけの一覧でも動かない
- 18.6 / 26.0 / 27.0 では行の位置が保たれる
- 前からある症状: 区切り線の change の後 (6d64c10)・旧 OS の change の最初の実装 (03bfb5d)・修正サイクル 1 の提出コードで、同じ値だけ動く。17 以前で layout 全体を無効化する修正が持ち込んだものではない
- 影響の推測 (未確認): アニメーションなしのスクロール命令や位置の復元の後に、MAUI の `MeasureInvalidated` で要求が届く画面が当たる

## 検討した選択肢 (却下案と理由を含む)

写しで試した形 (採否は未決):

| 形 | 跳んだ後の行 |
|---|---|
| layout 全体の無効化 (提出コード) | 動く |
| 対象と表示中の Header / Footer を並べて無効化する (表示中の行を加えても同じ) | 動く |
| `performBatchUpdates(nil)` (アニメーションなし) | 動かない。高さの追従は確かめていない |
| 要求の前に位置を控え、後に戻す (`captureScrollAnchor` / `restoreScrollAnchor`) | 動かない。位置の合わせ直しが命令の待ち行列に入り、副作用を読めていない |

## 決定事項

- `ios-tests-fail-on-older-os` には含めず、この change で扱う (2026-12-01 オーナー)。前からあり、起きる条件が狭く、直すとスクロール位置の制御に触れるため

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

未探索 (簡易起票)

- 直し方。スクロール制御の経路に触れるなら、handbook の runtime-behavior-verification のスクロール制御の観測点を確かめる必要がある
- MAUI のアプリで実際に起きるか (未確認)
- iOS 16 と 17.0〜17.4 で起きるか (runtime が無く未確認)

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
