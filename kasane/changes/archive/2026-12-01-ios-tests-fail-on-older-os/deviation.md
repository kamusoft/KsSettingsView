# Deviation: ios-tests-fail-on-older-os

- A の直し方: 決定事項では「無効化を、layout が実際に使う長さ 1 の index path に合わせる」(対象を限定する。layout 全体の無効化は採らない) → オーナーの判断により、iOS 17 以前では Header / Footer の再計測の要求で layout 全体を無効化する。18 以降は対象限定のまま (index path の修正は残す)。Section Header / Footer の要求も同じ扱いにする。理由: 17.5 の対象限定の無効化は、要求していない Root / Section の Header・Footer を推定値の 20pt に潰して戻さず、対象を限定できるという採用の前提が成り立たないため (review-001 の Major) (2026-12-01)
- A の原因の説明: 探索の「index path の食い違いで高さが推定値に戻る」は現象の一部。17.5 では、対象限定の無効化そのものが、指定していない推定高さの supplementary をすべて推定値へ戻す (review-001) (2026-12-01)
- 範囲の追加: Root Footer の追従を守るテストと、公開 doc「Root は無効化しなくても次の表示更新で測り直される」の訂正 (挙動は変えない) をこの change で行う。理由: review-001 の Minor 2 件。今回直すメソッドの doc とテストの中で閉じる (2026-12-01)
- 蒸留時に反映: decisions/maui — maui/ADR-0018 の「iOS Controller は対象限定の invalidation context で無効化する」を、iOS 17 以前では layout 全体の無効化に置き換える ADR (amends: 0018)。18 以降と、ほかの決定は維持する
- 蒸留時に反映: concepts の再計測の要求の記述 (core/architecture/store-and-update-streams.md、maui/architecture/view-materialization.md) に対象限定の説明があれば、17 以前の例外を加える
- B の分類: 探索では「画面には見えない」→ 17.5 の修正前は、CustomCell の内容を一括で差し替えてから往復スクロールすると、表示中の行が空になる (画素でも確認)。直し方は変わらない。理由: 修正サイクル 1 の画素の実測 (evidence/bridge-content-blank-rows-ios17.5.txt) (2026-12-01)
- 切り出し: 17.5 で、アニメーションなしで途中へ跳んだ直後に再計測を要求すると画面の行が動く症状は、この change で直さず `ios17-rows-shift-on-remeasure-after-jump` に起票した。理由: 前からある症状で、直すとスクロール位置の制御に触れるため (2026-12-01 オーナー)。判断のとき伝えた「起きる条件が狭い」は review-002 で誤りと分かった: 高さの違う CustomCell の一覧では、全行を表示しながら送っても、要求が繰り返されると 2 回目以降で行が動く
- 切り出しの再確認: 起きる条件が広いことを伝えたうえで、オーナーが「起票のまま閉じる」と判断した。理由: 前からある別の症状で、直すとスクロール位置の制御に触れるため。起票の優先度を上げて次に扱うことを推奨 (2026-12-01 オーナー)
