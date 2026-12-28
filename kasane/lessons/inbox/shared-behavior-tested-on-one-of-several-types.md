---
scope: test
kind: pain
severity: normal
count: 1
first-seen: 2026-12-28
last-seen: 2026-12-28
evidence:
  - android-radiocell-selected-description-always (review-001 の指摘 1。状態の変化を知らせる処理を 3 種の Cell に入れたのに、テストは `RadioCell` の Store からの更新だけで、ほかの 2 種の処理を全部消しても通った)
---

## ルール文 (候補)

同じ処理を複数の種別 (Cell の種類・ViewHolder など) に入れたら、**種別と、処理を呼ぶ経路 (タップ・値の更新など) の組ごとに、その呼び出しを 1 か所ずつ消してテストが落ちるかを確かめてから**完了にする。落ちない組があれば、その組のテストを足す。共通の関数を通る種別が落ちても、個別に呼ぶ種別が守られていることの証明にはならない。

事後判定: 報告に、呼び出しの箇所 (ファイルと行) ごとの「消したら落ちた」の結果があり、diff にある呼び出しの数と合う。

## 関連

- `lessons/test.md` の L-002 — 両 OS で対称なテストの片側の空振り。こちらは 1 つの OS の中で、種別と経路の一部にテストが無い場合を扱う。

## 経緯

- 2026-12-28 android-radiocell-selected-description-always: 決定事項は「タップ・値の更新・ほかの `RadioCell` の選択で変わったら知らせる」だったが、確かめるテストは 1 種の 1 経路だけだった。レビューが `CheckboxCell` と `SimpleCheckCell` の知らせを消しても `BasicCellsTest` の 84 件が通ることを示した。3 種のタップと値の更新を確かめるテストを足し、review-002 で 1 か所ずつ消すと落ちることを確かめた。実装そのものに不具合は無かった。
