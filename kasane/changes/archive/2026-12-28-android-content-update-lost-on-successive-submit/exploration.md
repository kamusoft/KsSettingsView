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

調査 (ksn-autopilot 2026-12-28、起点 c87b7fe):

- 見立てのとおりだった。失敗するテストで再現した (直す前は 9 件が落ちる)。内容更新の通知は `submitList` の commit callback の中だけで出る (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsListAdapter.kt:127`)。commit の前に次の提出が来ると、先の callback は呼ばれない。`CellRow` の `areContentsTheSame` は常に true (同:377) なので、次の提出の差分にも現れない
- 取りこぼす順序は「内容更新 → 別の Cell の内容更新」「内容更新 → 行の追加・Footer の変更」「full 更新 → 内容更新」。どれもテストで確かめた
- 同じ仕組みの穴がもう 1 つあった。表示中の Cell を削除し、同じ id で中身の違う Cell をすぐ入れ直すと、削除だけの提出が捨てられる。差分には何も現れず、古い中身が残る (これもテストで再現した)
- Theme と Locale の変更に穴は無い。どちらも commit を待たずに、その場で全部の行へ通知する (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:1224`・`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:1240`)
- DSL・Store・MAUI のどれでも起きる。DSL は内部の Store の `replaceCells` へ流し (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/compose/KsSettingsViewComposable.kt:174`)、MAUI の Bridge も Store の `replaceCell` / `replaceCells` を呼ぶ (`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsSettingsBridge.kt:338`)。どちらも同じ Adapter に届く。DSL と MAUI はコードで確かめ、画面では Store で確かめた
- エミュレータ (API 36) でも、Sample の Store の画面に一時の操作を入れて再現した。直す前は 1 回のタップで出した 2 件の値がどちらも出ず、Footer だけが変わる (`evidence/store-successive-updates-before.png`)。直した後はすべて出る (`evidence/store-successive-updates-after.png`)。画像は左から、開いた直後・内容 2 件と Footer を続けて更新した後・同じ id で入れ直した後

## 検討した選択肢 (却下案と理由を含む)

- **採用: まだ通知していない Cell の id をためておき、commit に至った提出がまとめて通知する**。Adapter の 1 か所で済み、DSL・Store・MAUI に同時に効く
- 却下: `areContentsTheSame` で内容を比べる。`android/ADR-0012` で却下済み (Cell の等価比較に頼ると、全部の行が再 bind になりうる)
- 却下: 前の提出の commit を待ってから次を提出する。表示が遅れ、commit を待つスクロール命令の順序にも響く
- 却下: Store か DSL の側で更新をまとめる。経路ごとに同じ手当てが要り、別々の処理から届く更新はまとめられない

## 決定事項

- 自律決定 (ksn-autopilot、根拠: 1・委任状の「対象」の前倒しの判断): `KsSettingsListAdapter` で、まだ通知していない Cell の id をためておき、最新の世代の commit でまとめて通知する。素の `submitList` を含む全部の提出の経路に効かせる。公開 API は変えない
- 自律決定 (ksn-autopilot、根拠: 1・委任状の「対象」の前倒しの判断): 通知は、commit を待つスクロール命令の再開より前に済ませる (今の順序のまま)
- 自律決定 (ksn-autopilot、根拠: 2・`android/ADR-0012`): ためるのは表示中の Cell の id だけにする。新しく入った行へは内容の通知を重ねない。commit で消えていた行の id は捨て、次へ持ち越さない
- 自律決定 (ksn-autopilot、根拠: 4・同じファイルの同じ仕組みの中で閉じる): 表示中の Cell が、捨てられた提出の中で一度消えて同じ id で戻ったときも、その行へ通知する
- 自律決定 (ksn-autopilot、根拠: 2・`kasane/handbook/cross/test-execution.md`): 通知の順序と中身は `ContentUpdatePayloadTest`、画面に並ぶ行の文字は `FullUpdateContentSyncTest` で確かめる
- 蒸留時に反映: concepts・`kasane/concepts/core/architecture/display-state-synchronization.md` の「内容更新」 — Android は、先の更新が commit される前に次の更新が届いても、先の内容の通知を最後の commit でまとめて出すこと。同じ id の Cell を消してすぐ入れ直したときも最新の内容になること

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

なし (`android/ADR-0012` の範囲の中の修正で、あとで戻しやすい)

## 未決の論点

なし

## UI 素材 (ui/references/ の一覧と注釈)

なし

## 変更級の推奨: S

本体で触るのは `KsSettingsListAdapter.kt` の 1 ファイル。公開 API・データの形・ADR の決定は変えない。見た目の仕様も変えず、出るはずの内容が出るようになるだけ。
