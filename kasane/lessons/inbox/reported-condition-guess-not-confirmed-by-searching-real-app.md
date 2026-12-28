---
scope: process
kind: success
severity: normal
count: 1
first-seen: 2026-12-28
last-seen: 2026-12-28
evidence:
  - ios-description-clipped-after-safe-area-narrows-row (起票の「横向きなどで起きる」は推測で、iPhone の横向きだけでは再現しなかった。実アプリで条件を探し、本当に起きる画面 (iPad のサイドバーの開閉) と、同じ症状を出す別の原因 (iOS 17.5 の回転) を見つけた)
---

## ルール文

起票に書かれた「起きる条件」が実アプリで観測したものでなければ (テストでの実測や推測なら)、修正を決める前に実アプリで条件を探す。書かれた条件で再現しないときも、起きないと結論する前に、同じ値を変える別の操作 (画面の分割・表示中の変更・往復) と、対応する OS のバージョンごとに試す。症状が同じで原因の違うものが見つかったら、原因ごとに再現手順と直し方を分けて書く。

事後判定: exploration に「起きる画面」と「起きない画面」が、試した OS とともに書かれ、起票の条件が正しかったか違っていたかが分かる。

## 関連

- handbook の [実行時挙動の検証規約](../../handbook/cross/runtime-behavior-verification.md) — 修正前に実環境で症状を再現することを求める規約。こちらは、起票の条件で再現しないときの探し方。
- [occurrence-condition-generalized-from-single-trial](occurrence-condition-generalized-from-single-trial.md) — 同族。あちらは、観測の少ない条件をオーナーの判断の材料として言い切った失敗。

## 経緯

- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row: 起票の根拠は、テストで左右 50pt のセーフエリアを与えた実測だけだった。Sample に一時の画面を作り、4 つの OS で横向き・表示中のセーフエリアの変更・横向きからの復帰を、iPad (27.3) で `NavigationSplitView` のサイドバーの開閉を試した。横向きだけなら、測る前にセーフエリアが届いていて切れない。サイドバーを出すと、見えている行のほとんどで title が潰れた。iOS 17.5 で横向きから縦に戻したときの切れは、幅の判定では直らない別の原因だったため、付随修正で直した。
