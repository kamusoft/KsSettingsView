---
kind: rule
applies-when:
  always: false
  paths: ["android/kssettingsview-bridge/src/main/**", "ios/Sources/KsSettingsViewBridge/**"]
  tasks: [Bridge の型・メンバーの doc コメントの追加・変更]
title: Bridge の doc コメント
description: MAUI binding 専用の Bridge (Android / iOS) の公開可視の宣言の doc コメントは、ソースコメント規約の「公開メンバーの doc コメント」の対象外とし、ADR 参照を設計根拠として残してよい。その代わり、ADR ID を含む doc には comment-policy:allow の行を独立して書き添え、Android と iOS で揃える
timestamp: 2026-10-19
---

# Bridge の doc コメント

この文書は、Bridge (`android/kssettingsview-bridge` と `ios/Sources/KsSettingsViewBridge`) の公開可視の宣言に付ける doc コメントの書き方を定める。読むと、Bridge でソースコメント規約のどこが適用されず、代わりに何をするかが分かる。

Bridge は、.NET MAUI の binding が C# から Native の設定画面を操作するための層で、C# と Native のあいだで値を運ぶだけの「輸送面」にあたる。アプリの利用者が直接使う公開 API ではない ([Native Bridge の公開契約](../../concepts/maui/api/native-bridge.md)。決定は [maui/ADR-0004](../../decisions/maui/0004-maui-idiomatic-types-for-styling.md))。Bridge の型は binding から参照するために公開可視になっているが、その doc を読むのは binding を保守する開発者だけである。

## 用語

| 語 | この文書での意味 |
|---|---|
| 公開可視の宣言 | モジュールの外から参照できる宣言。Kotlin では修飾子の無い宣言と `public` の宣言 (`internal` / `private` の型の中にあるメンバーは含まない)。Swift では `public` / `open` の宣言 (注釈付きの `@objc public var` なども含む) |
| ADR ID | `ADR-` に 4 桁の番号が続く文字列。`maui/ADR-0004` のようにドメインを前に付けた形も、Markdown のリンクの中に書いた形も含む |
| マーカー | 下の「マーカーを書き添える」で書く `comment-policy:allow` の行 |
| 機械検査 | ソースコメント規約の検査スクリプト `scripts/comment-policy-lint.py` |
| 禁止 | 機械検査が機械的に判定できる違反。エディタからの書き込み時に動く hook が、新しい混入を止める |
| 要確認 | 機械検査が文脈によって誤検知しうるとして報告する類型。`--advisory` を付けたときに一覧に出るだけで、書き込みは止めない。公開可視の doc の ADR ID はここに入る |

## 決まり

### ADR ID を残してよい

Bridge の公開可視の宣言の doc コメントは、[ソースコメント規約](comment-policy.md)の「公開メンバーの doc コメント」(公開 doc に ADR ID などの内部用語を書かない) の対象外とする。設計根拠としての ADR ID を doc に残してよい。

規約のそれ以外の節は Bridge でもそのまま適用する。たとえば、`kasane/` 配下の作業文書への参照や、修正の経緯を語る履歴の記述は Bridge でも書かない。

### マーカーを書き添える

ADR ID を含む公開可視の宣言の doc コメントには、マーカーとして次の 1 行を、ほかの文と分けた独立した行で書き添える:

- Kotlin: ` * comment-policy:allow — bridge は MAUI binding 専用の非公開の輸送面であり、ADR 参照を設計根拠として残す。`
- Swift: `/// comment-policy:allow — bridge は MAUI binding 専用の非公開の輸送面であり、ADR 参照を設計根拠として残す。`

置く位置は説明文の末尾で、`@param` / `@property` / `- Parameter(s):` などのタグより前にする。1 行の `/** ... */` の doc は、文面を変えずに複数行へ展開してから置く。

### 付ける対象の決め方

マーカーを付けるかは、機械検査が要確認に出すかではなく、宣言が公開可視で doc に ADR ID を含むかで決める。機械検査は公開かどうかを宣言の修飾子から推定するため、判定に 2 つのずれがある:

- `@objc public var` のように注釈で始まる宣言を見落とす。公開可視なので、要確認に出なくてもマーカーを付ける
- `internal` の型の中にある修飾子なしのメンバーを、外側の型を見ないため公開可視と誤って要確認に出す。この誤検知にもマーカーを付けて、要確認を 0 件に保つ (マーカーの文面は内部の宣言でも事実に反しない)

Android と iOS で同じ名前の型・メンバー (Bridge の契約で対になるもの) は、マーカーを両方に付けるか両方に付けないかのどちらかに揃える。片方の platform にしか無いメンバーは、その platform の判定だけで決める。

事後判定: 次の 2 つが両方とも成り立てば適合。

- `python3 scripts/comment-policy-lint.py --advisory --paths android/kssettingsview-bridge/src/main ios/Sources/KsSettingsViewBridge` の要確認が 0 件
- `grep -rn "ADR-[0-9]" android/kssettingsview-bridge/src/main ios/Sources/KsSettingsViewBridge` で見つかる doc コメントのうち、公開可視の宣言のものにはすべてマーカーがある (機械検査の見落としはこちらで拾う)

## マーカーを独立した行に置く理由

機械検査は、マーカーの効き方が検査の種類で違う:

| 検査 | マーカーの効く範囲 |
|---|---|
| 公開可視の doc の ADR ID (要確認) | マーカーを含む doc コメント全体 |
| 禁止する参照・禁止する記述 (禁止。hook が書き込みを止める) | マーカーを書いた行だけ |

マーカーを ADR ID の行に書くと、その行が禁止の検査からも外れる。独立した行に置けば、doc の本文の行はすべて禁止の検査の対象に残り、Bridge でも作業文書への参照などの混入を書き込みの時点で止められる。

## 関連

- 機械検査からパスごと Bridge を外す (`kasane/config.yaml` の `lint.comment-policy.exclude`) 方法は採らない。外すと Bridge では禁止の検査と hook も止まる
- ソースコメント規約 `comment-policy.md` は配布元の Kasane が管理する文書 (`managed-by: ksn-update`) で、同期のたびに上書きされる。Bridge の例外はこの文書に置き、規約側は書き換えない
- 出典: [bridge-dto-doc-audit](../../changes/archive/2026-10-19-bridge-dto-doc-audit/exploration.md)
