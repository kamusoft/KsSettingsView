---
scope: code-review
kind: pain
severity: normal
count: 1
first-seen: 2026-12-20
last-seen: 2026-12-20
evidence:
  - picker-sheet-text-color (ホスト側 review-002 の Minor「Android の複数選択のテストが単一選択の Cell で動いている」は誤りだった。レビューは `PickerCell` の data class の `selectionMode` の既定値 (`Single`) だけを見て判定したが、テストが呼ぶ `PickerCell(items = listOf(...), selectedIndices = ...)` は文字列のリストと `selectedIndices` を受けるオーバーロード (`PickerCellItemProjection.kt`) に解決され、その中で `PickerSelectionMode.Multiple` が設定されていた。相方 second-opinion-code-003 が反証し、依頼元がコードで確認した。誤りは verify-002 の対応表・申し送り、second-opinion-code-002 の突き合わせ、c496d49 のコミットメッセージにも写っていた)
---

## ルール文

テストがどの構成 (選択のモード・形式・有効 / 無効など) で動いているかを根拠に指摘を書くとき、または「問題なし」と判定するときは、テストが呼んでいる構築関数・factory の呼び出しから実際に解決される定義 (オーバーロードと委譲先) を辿り、その中で設定される値を確認してから書く。型の宣言の既定値だけで構成を判定しない。指摘文には、辿った呼び出しの解決先 (ファイルと行) を併記する。事後判定: テストの構成を根拠にした指摘に、型の既定値ではなく、呼び出しの解決先で値が決まる箇所の参照が添えられている。

## 経緯

- 2026-12-20 picker-sheet-text-color: review-002 は `multiColorCell()` の KDoc (「複数選択の PickerCell」) とデータクラスの既定値の食い違いを見つけて Minor にしたが、Kotlin のオーバーロード解決を辿らなかった。依頼元 (オーケストレーター) も確認しないまま採用し、verify-002 と second-opinion-code-002 に誤りが写った。c496d49 の変更 (モードの明示と確定ボタンの表示の表明) はテストとして正しいので残したが、修正の 1 周分の作業と、記録 4 か所の訂正が要った。近い既存パターンは `reviewer-asserts-framework-api-internals-from-memory` (platform / framework の API の内部挙動を記憶で根拠にする) で、こちらは自分のリポジトリのコードを読んだうえで、読む場所 (呼び出しの解決先) を誤った型。
