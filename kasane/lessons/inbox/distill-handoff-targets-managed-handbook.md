---
scope: process
kind: pain
severity: normal
count: 1
first-seen: 2026-10-19
last-seen: 2026-10-19
evidence:
  - bridge-dto-doc-audit (指揮側が決めた「蒸留時に反映」の行の反映先が、配布物の kasane/handbook/cross/comment-policy.md だった。review-001 が Major で指摘し、オーナーがプロジェクト固有の handbook 文書の新設に変えた)
---

## ルール文

「蒸留時に反映」の行 (exploration.md の決定事項・proposal.md・deviation.md) に、反映先として既存の handbook / concepts の文書を書くときは、その文書の frontmatter に `managed-by:` があるかを確かめる。あれば、その文書は配布元が同期のたびに上書きするので反映先にせず、プロジェクト固有の文書 (新設か既存) を反映先に書き、配布物を編集しない理由を同じ行に添える。事後判定: 「蒸留時に反映」の行が名指す既存の文書に、`managed-by:` を持つものが無い。

## 経緯

- 2026-10-19 bridge-dto-doc-audit: オーナーが「bridge の公開 doc は comment-policy の対象外」と決めたとき、指揮側はその決まりの反映先をソースコメント規約 `kasane/handbook/cross/comment-policy.md` にしてワーカーへ渡した。この文書は `managed-by: ksn-update` の配布物で、本文にもプロジェクト側で編集しないとある。実装したワーカーが報告で気づき、review-001 が Major として「書かれたとおりに蒸留すると次の同期で消える」と指摘した。オーナーの決定で、反映先をプロジェクト固有の新しい規約文書 `kasane/handbook/cross/bridge-doc-comments.md` に変えた。
