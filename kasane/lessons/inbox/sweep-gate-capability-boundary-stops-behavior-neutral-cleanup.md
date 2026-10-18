---
scope: process
kind: pain
severity: normal
count: 1
first-seen: 2026-10-18
last-seen: 2026-10-18
evidence:
  - stale-code-comments-and-dead-constraint (ksn-sweep のゲートで判断待ちにしたが、オーナーが報告の後に「これくらい対応できるだろう」と実装を指示した)
---

## ルール文

ksn-sweep のゲートで、同梱条件 ①「単一の能力 (capability) 内に閉じる」だけを理由に判断待ちにしようとしたら、その前に直し方が実行時の挙動と公開 API を変えるかを確かめる。変えない直し方 (コメント・doc の訂正、どこからも参照されない宣言の削除) は、触るファイルが concepts の別々の能力に属していても ① を満たすとみなして実装に進む。① で止めてよいのは、挙動か契約を変える修正が複数の能力にまたがるときに限る。事後判定: 判断待ちの記録の理由が ① だけのとき、その change の直し方に実行時の挙動の変化が含まれている。

## 経緯

- 2026-10-18 stale-code-comments-and-dead-constraint: 直す 3 件は、iOS の ButtonCell の誤ったコメント・iOS の KsListCellBase の未使用の制約の宣言・Android の KsWheelView の古い KDoc で、どれも挙動を変えない 3 ファイルの整理だった。3 件が concepts の別々の能力 (cell-row-layout / basic-cells / number-picker-selection-surface) に属していたため、ワーカーは ① の読み替え「単一の能力内に閉じる」を満たさないと判定して判断待ちにした (② 〜 ⑤ はすべて満たしていた)。オーナーは報告の後に「これくらい対応できるだろう」と、まとめて直すよう指示した。① の読み替えが防ぎたいのは、1 つの change が複数の能力の挙動をまとめて変えてスコープが膨らむことで、挙動を変えない整理には当てはまらない。ゲートの文面は ksn-sweep の SKILL.md (配布元 Kasane) にあるため、昇格の行き先は ksn-evolve 経由のスキル本文の修正が候補になる。
