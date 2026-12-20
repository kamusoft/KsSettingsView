---
scope: code-review
kind: pain
severity: normal
count: 1
first-seen: 2026-12-20
last-seen: 2026-12-20
evidence:
  - picker-sheet-text-color (ホスト側 review-001 は、Theme に動的に反映する色の項目を足す差分を CHANGES_REQUESTED にしたが、core/ADR-0018 が「動的に反映する項目を足すときは Store と宣言 DSL の両経路の反映テストを置く」と義務にしている点を照合せず、Android の Compose DSL・iOS の SwiftUI DSL・iOS の Store の 3 経路のテストの不足を見逃した。相方コードレビュー (second-opinion-code-001 Major) が検出し、依頼元がホスト側の見逃しとして採用。abfd9ca で 3 経路のテストを追加)
---

## ルール文

レビューの開始時に、diff が足す・変える要素の種類 (Theme や CellStyle の項目、動的に反映する公開プロパティ、Bridge の項目など) を書き出し、decisions の index から、その種類の変更に義務 (置くべきテスト・経路・ファイル) を課す ADR を探す。見つかった ADR の義務ごとに、diff 内の該当テストのパスを対応付けてから判定を書く。対応するテストが無い義務は Major として指摘する。事後判定: review-NNN.md の「照合した規約」に、変更の種類ごとに当たった ADR の ID と、義務ごとの該当テストのパス (または「該当なし」とその理由) が書かれている。

## 経緯

- 2026-12-20 picker-sheet-text-color: ホスト側のレビューは spec の Scenario と tasks を基準に照合し、Android のカレンダー型のテストの欠落 (Major) は検出した。一方、spec と tasks が名指ししていない core/ADR-0018 の両経路の義務は照合の対象に入らず、Store の経路のテストが Android にだけあり、DSL の経路のテストが両 OS とも無いことを見逃した。相方は ADR を読んで、変更の種類 (動的に反映する Theme の項目の追加) に当たる義務を diff に当てていた。spec と tasks がそれぞれの ADR の義務を写していないと、Scenario 基準の照合では見えない種類の欠落になる。
