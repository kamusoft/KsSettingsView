# Exploration: android-content-update-lost-on-successive-submit

## 課題 / 動機

起票元: ../KsAppKMP/kasane/changes/archive/2026-12-28-reference-sync-demo/deviation.md

Android で、Cell の内容が短い間に続けて変わると、先に変わった Cell の表示が古いまま残る。画面を開き直すと正しくなる。

- 見つけた場面: KsAppKMP のリファレンスアプリの「同期の状態」の画面を、本物のサーバーにつないで動かしたとき (2026-12-27、KsSettingsView 0.1.0-beta.15、Compose の DSL、Android 16 (API 36) のエミュレータ)。同じ画面の iOS では起きていない
- 見えた症状は 4 つ。どれも、画面に渡している値は正しい

| 操作 | 残った表示 |
|---|---|
| 項目の一括削除が終わる (進み具合の行が消えて、操作の行がまた押せるようになる) | 4 つの操作の行が、押せない見た目のままで、押しても反応しない |
| 画面を開いた直後に、状態の値が続けて届く | `LabelCell` の値が、初めの「なし」「0 件」のまま |
| スイッチで同期をオンに戻す | `LabelCell` の値が「同期オフ」のまま。Section の Footer は変わった |
| 同期が終わる | `CustomCell` の待ちの印が回り続ける |

### 原因の見立て

コードを読んで立てた見立てで、テストでは再現させていない。症状とは合う。

- `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsListAdapter.kt` の `submitListAndNotifyContent` は、`submitList` の commit callback の中で、変わった Cell の行に `notifyItemChanged` を発行する
- `AsyncListDiffer` は、差分の計算が終わる前に次の `submitList` が来ると、先の commit callback を呼ばずに捨てる
- 次の提出は、自分の対象の Cell だけを通知する。先の提出の対象は引き継がれない。`CellRow` の `areContentsTheSame` は常に true なので、差分にも出ない

同じメソッドの KDoc は、この捨てられる動きに触れていて、1 回の更新の中の複数の Cell をまとめて提出することで避けている。更新が 2 回に分かれた場合と、内容の更新のすぐ後に構造の更新 (行の追加・削除や Footer の変更) が来た場合は守られていない。

## 検討した選択肢 (却下案と理由を含む)

なし (未検討)。まだ通知していない Cell の id をためておき、最新の世代の commit でまとめて通知する形が考えられる。

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- 見立てをテストで再現できるか (差分の計算が終わる前に、別の Cell の内容を続けて更新する)
- Theme・Locale の変更など、commit を待って通知するほかの処理にも同じ取りこぼしがあるか
- Store を使う方式と MAUI でも起きるか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
