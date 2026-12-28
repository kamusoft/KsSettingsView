---
scope: test
kind: pain
severity: normal
count: 1
first-seen: 2026-12-28
last-seen: 2026-12-28
evidence:
  - picker-action-text-override (カレンダー型の文字の折り返しを見るテストが、直す前の実装でも通った。`@GraphicsMode(GraphicsMode.Mode.NATIVE)` を付けると落ちた)
---

## ルール文 (候補)

Android の Robolectric で文字の折り返し (行数) を見るテストを書くときは、`@GraphicsMode(GraphicsMode.Mode.NATIVE)` を付け、**折り返しを防ぐ指定を外した実装でそのテストが落ちることを確かめてから**完了にする。既定の描画モードでは文字の折り返しが起きず、直す前の実装でも通る。

事後判定: 行数を見るテストに `GraphicsMode` の指定があり、報告に、指定を外した実装で落ちた結果がある。

## 関連

- `kasane/handbook/cross/test-execution.md` の「Robolectric で「検証したつもり」になる描画系アサーション」 — 同じ描画モードで末尾の省略が起きないことの表がある。昇格先の候補は、この表への 1 行の追加。

## 経緯

- 2026-12-28 picker-action-text-override: 幅 320dp で長い文字を渡し、1 行に収まることを見るテストを足したところ、直す前の実装でも通った。描画モードを `NATIVE` にすると、直す前の実装で落ちた。
