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

撮影: 2026-12-28。Sample と MAUI の検証ホストに一時の画面を足して撮り、撮影後に元のファイルへ戻した (shasum の一致で確認)。指定した文字は、取消が「やめる」、確定が「決める」。

| 画像 | 内容 | 結果 |
|---|---|---|
| `ui/verification/android-off-on.png` | Android (API 36)。上が指定なし、下が指定あり。左から一覧 (複数)・一覧 (単一)・数・時刻・日付のホイール・日付のカレンダー | 変わったのは取消と確定の文字と、それに伴うボタンの幅だけ。月と曜日は端末の言語 (英語) のまま |
| `ui/verification/android-calendar-after-rotation.png` | カレンダーを開いたまま画面を回し、提示し直されたところ | 指定した文字のまま |
| `ui/verification/ios-18-off-on.png` | iOS 18.6 (文字で描く)。上が指定なし、下が指定あり。左から一覧・数のホイール・カレンダー | 変わったのは文字だけ。色と太さは指定なしと同じ |
| `ui/verification/ios-26-off-on.png` | iOS 26.0 (記号で描く)。並びは同じ | 一覧とホイールは記号のまま。カレンダーは指定した文字 |
| `ui/verification/ios-27-on.png` | iOS 27.3、指定あり。一覧と「今日」つきの日付のホイール | 記号のまま |
| `ui/verification/maui-android-ja-en-null.png` | MAUI の Android。左から日本語の指定・英語へ変えたあとの数とカレンダー・`null` に戻したあとの一覧 | 変えたあとに開いた選択面から新しい文字になり、`null` で OS の文字に戻る |
| `ui/verification/maui-ios-18-ja-en.png` | MAUI の iOS 18.6。日本語の指定の一覧と、英語へ変えたあとのカレンダー | 同上 |

読み上げの名前 (画面の要素の一覧の label)。TalkBack と VoiceOver の実際の発話は聞いていない。

| 環境 | 指定なし | 指定あり |
|---|---|---|
| iOS 26.0 の一覧 | `Cancel` / `Done` | `やめる` / `決める` |
| iOS 26.0 の数のホイール | 未採取 | `やめる` / `決める` |
| iOS 27.3 の一覧・日付のホイール | 未採取 | `やめる` / `決める` (「今日」は変わらない) |
| iOS 18.6 の一覧・数のホイール | 未採取 | `やめる` / `決める` |
| MAUI の iOS 26.0 の一覧 | `null` に戻したあと `Cancel` / `Done` | `やめる` / `決める`、英語へ変えたあと `Dismiss` / `Apply` |

最終承認: verification/ の各画像を、同じ画面の指定なしの表示と照合し 2026-12-28 自動照合 (ksn-autopilot、オーナー未確認)
