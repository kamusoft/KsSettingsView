---
scope: impl
kind: success
severity: normal
count: 1
first-seen: 2026-11-30
last-seen: 2026-11-30
evidence:
  - ios-customcell-arrow-not-restored-after-enable (下調べの第一仮説「アニメーション付きの reconfigure」は A/B で外れた。ライブラリを使わない最小の一覧で同じ症状を出し、見えない出発点 (不透明度 0) を見える出発点 (80pt のずれ・不透明度 0.3) に替える実験で、挿入の遷移が出発点に留まることを確かめてから 1 行の修正を決めた)
---

## ルール文

描画・アニメーションの不具合で「OS (framework) 側の挙動が原因」と結論するときは、修正を決める前に次の 2 つを実測し、結果を exploration か evidence に書く。(1) ライブラリのコードを含まない最小のアプリで同じ症状が出るか (出なければ原因はライブラリの側に残る)。(2) 仮説が「ある値に留まっている」「ある段階で止まっている」という形なら、その値を画面で見分けられる別の値に替えたとき、症状もその値に合わせて変わるか。A/B で効かなかった仮説は、結果とともに却下案に残す。

事後判定: OS 側の挙動を原因とした change の exploration か evidence に、ライブラリを含まない再現の結果と、値を見えるものに替えた実験の結果 (値の形の仮説でなければその旨) がある。

## 関連

- handbook の [実行時挙動の検証規約](../../handbook/cross/runtime-behavior-verification.md) — 原因仮説を実環境で裏取りすることを求める規約。こちらは、OS 側の挙動と結論するときの裏取りの仕方。
- [pixel-measurement-before-ui-alignment-fix](pixel-measurement-before-ui-alignment-fix.md) — 同族。あちらは位置・配色のずれの裏取りで、こちらは原因が OS 側かライブラリ側かの切り分け。

## 経緯

- 2026-11-30 ios-customcell-arrow-not-restored-after-enable: CustomCell の矢印を出し直したとき、場所だけ取って描かれない症状。`isEnabled` と `showArrow` の同時の変化、`applyReplaceCell` のアニメーションという 2 つの見立ては、条件を 1 つずつ変える実測でどちらも外れた。`UICollectionView` と `UIHostingConfiguration` だけの一覧で、更新元を UIKit と SwiftUI に分けると、SwiftUI の更新の中からのときだけ症状が出た。矢印の遷移を `.offset(x: -80)` に替えると矢印が 80pt ずれた位置に留まり、遷移の出発点で止まっていることが決まった。
