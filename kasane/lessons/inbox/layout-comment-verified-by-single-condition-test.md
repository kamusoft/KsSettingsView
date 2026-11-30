---
scope: code-review
kind: pain
severity: normal
count: 1
first-seen: 2026-10-18
last-seen: 2026-10-18
evidence:
  - stale-code-comments-and-dead-constraint (調査と review-001 が、ButtonCell の幅の配分を述べる新しいコメントを値の長い行のテストだけで実装と一致すると判定した。review-002 の実測で、値の短い行では iOS の title が残り幅を吸っていて合わないと分かった)
---

## ルール文

レイアウトの配分 (どの要素が残り幅・残り高さを吸うか、どの要素が内容の寸法に留まるか) を述べるコメントや契約の説明を、実装と一致すると判定する前に、根拠にするテストや実測がどの条件を測っているかを確かめる。配分は内容の長さで結果が変わるため、内容が領域より長い場合と短い場合の両方で、述べた要素の寸法を測った結果があるときだけ一致と判定する。片方しか無ければ、無い側をテストか作業用の写しでの実測で確かめるか、未確認として報告に書く。事後判定: 一致の判定の根拠に、内容の長い場合と短い場合の両方の寸法が挙がっている。

## 経緯

- 2026-10-18 stale-code-comments-and-dead-constraint: iOS の ButtonCell のコメントを core/ADR-0026 どおり「`valueText` がある行では title はコンテンツ幅に留まり、残り幅は value label が吸う」に直した。調査も review-001 も、実装との一致の根拠に `CellRowWidthAllocationTests` を挙げたが、このテストが測っていたのは値が長い行だけだった。review-002 のレビュアーが作業用の写しで値の短い行 (title "通知"・value "オン"・幅 320) を測ると、title が 250 まで広がっていた (title と value label の水平 Hugging がどちらも `.defaultLow`)。コメントは ADR どおりで残し、実装のずれは簡易起票 ios-short-value-title-expands に分けた。
