# UI Brief: picker-action-text-override

## 画面と状態

- 対象: PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面の、取消と確定の操作
- 状態: 2 項目を指定しない / 指定した。操作を文字で描く OS と、記号で描く OS (iOS 26 以降)
- 変わるのは文字の中身だけ。色・書体・位置・記号は変えない

## リファレンス注釈

なし

## デザイントークン参照

なし (新しい色・寸法を足さない)

## 承認モック

モックは作らない。委任状 (`kasane/backlog-runs/backlog-20261228/charter.md`「対象」の表の `picker-action-text-override` の行) の前倒しの判断「指定したときに変わるのは文字の中身だけなので、モックは要らない」による。2026-12-28 オーナー承認。

照合の基準は、同じ画面の指定なしの表示 (変更前の見た目) とする。指定ありの画面で、取消と確定の文字の中身と、それに伴う幅のほかに違いが無いことを確かめる。

## 照合記録

未実施
