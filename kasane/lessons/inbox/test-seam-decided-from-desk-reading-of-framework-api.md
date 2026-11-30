---
scope: spec-review
kind: pain
severity: normal
count: 1
first-seen: 2026-11-30
last-seen: 2026-11-30
evidence:
  - ios-transition-coordinator-use-after-free (探索の下調べが、親画面が `transitionCoordinator` を override すれば子の問い合わせへ偽の値を返せると机上で判断し、テストの作り方として決定事項に書いた。実装で試すと、子の `transitionCoordinator` は nil のままだった。前倒しの判断に「できなければ本体に internal の差し替え口を足す」があったため、止まらずに切り替えた)
---

## ルール文

探索・提案で、OS や framework の API を差し替える・override する形でテストを作ると決めるときは、決定の前に、最小のコードでその差し替えが問い合わせに届くことを実測し、試した OS と結果を exploration または proposal に書く。API の説明 (「既定では親に尋ねる」等) から届くと読めることは、実測の代わりにしない。実測しないなら「未確認」と書き、届かなかったときの代わりの作り方を同じ決定の中に書く。

事後判定: framework の差し替えに頼るテストの作り方を決めた change で、exploration または proposal に、実測の結果か「未確認」と代わりの作り方のどちらかが書かれている。

## 関連

- 昇格済み process L-004 (机上調査だけで確定した前提に依存する実装は、冒頭に実測のタスクを置く) — 同族。あちらは本体の実装の前提、こちらはテストの差し替え口の前提。
- [verification-condition-set-without-checking-footing-exists](verification-condition-set-without-checking-footing-exists.md) — 同族。あちらは端末での確かめに使う画面・経路の有無、こちらは差し替えが効くか。

## 経緯

- 2026-11-30 ios-transition-coordinator-use-after-free: 下調べは「`transitionCoordinator` は既定で親に尋ねるため、テスト用の親が偽の遷移情報を返せる」と書いた。iOS 27.0 の実測では、override した親に子を載せても子の `transitionCoordinator` は nil で、逆アセンブルでも公開の override を経ないことが分かった。internal の差し替え口 `resolveTransitionCoordinator` へ切り替え、deviation.md に記録した。
