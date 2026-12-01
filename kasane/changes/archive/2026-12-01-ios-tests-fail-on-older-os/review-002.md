# レビュー結果: ios-tests-fail-on-older-os (002 回目)

**日付**: 2026-12-01
**判定**: APPROVED

レビューの対象は修正の範囲 `03bfb5d..e5dd39f` (全体の範囲は `de17385..e5dd39f`。混ざっている fcb8e64 は対象外)。級は S で、基準は exploration.md の決定事項・deviation.md・handbook の規約。レビューの途中で、17.5 のジャンプ直後に行が動く症状が `ios17-rows-shift-on-remeasure-after-jump` に切り出された (ソースとテストは変わっていない)。

## サマリー

review-001 の Major は解消している。17.5 の実アプリで、どの要求でも対象の領域だけが変わり、ほかの領域の高さと行の位置は 18.6 と一致した。18 以降は対象限定のままで、テストは対象ごとの退行も範囲の退行も検出する。全テストは 17.5 / 18.6 / 27.0 で 1237 tests / 0 failures。

切り出された症状は前からあるもので、提出コードは悪化させていない。ただし、**起きる条件は記録より広い**。1 行ずつ表示しながら普通に送った一覧でも、要求が繰り返されると起きる。切り出しの判断の根拠に「起きる条件が狭く」があるので、オーナーに伝えて記録を直すことを勧める (🟡 1 件目。コードの修正は求めない)。

## 照合した規約

- handbook: `cross/comment-policy.md` (always)、`cross/test-execution.md` (テストの実行と報告・負の検証の待機)、`cross/runtime-behavior-verification.md` (実行時挙動の修正の完了判定)、`cross/bridge-doc-comments.md` (Bridge の doc)、`ios/swift6-language-mode-check.md` (ios/Sources)
- decisions: maui/ADR-0018 (改訂は deviation.md に蒸留送りで記録済み)。concepts: core の store-and-update-streams、maui の view-materialization / native-bridge
- lessons: `code-review.md` L-001 (改変の実測)、`process.md` L-003 (視覚の証跡)
- ロードしたスキル: ksn-review (code-review / domain の解決結果は空)
- 相手の拠り所: 節なし

## テストの実行

`e5dd39f` の写しで、専用の Simulator に対して実行した。件数は 5 バンドルの合算。

| 環境 | 結果 |
|---|---|
| iOS 17.5 3x | 1237 tests / 0 failures (skip 1) |
| iOS 18.6 3x | 1237 tests / 0 failures (skip 1) |
| iOS 27.0 3x | 1237 tests / 0 failures (skip 0) |

- skip 1 件は既存の `test_更新中に現れる区切り線の出現属性も1物理px`。この差分で足した skip・しきい値の緩和・待ち時間の延長は無い
- Swift 6 言語モードの一時設定ビルド (写し): error 0
- `AccessoryMeasureInvalidationTests` の 10 回反復 (同じプロセス): 17.5 / 18.6 とも 130 tests / 0 failures
- 26.0 と 2x は今回実行していない (実装側の記録は 26.0 3x・17.5 2x・18.6 2x とも 1237 tests / 0 failures)

### 改変の実測

`AccessoryMeasureInvalidationTests` と `AccessoryViewLiveProbeTests` (観測の後始末を確かめるテスト 1 件を足した 20 tests)。「範囲」は無効化の範囲のテスト、`-` は未実行。

| 改変 | 17.5 | 18.6 | 27.0 |
|---|---|---|---|
| 改変なし | 0 failures | 0 failures | 0 failures |
| すべて対象限定にする (= 03bfb5d) | 高さの 4 テスト + 範囲が失敗 | 通る (今の動き) | 通る (今の動き) |
| Root Header / Root Footer / Section Header / Section Footer の 1 つだけ対象限定にする | それぞれ該当する 1 テスト + 範囲が失敗 | - | 通る (今の動き) |
| どの OS でも全体を無効化する | 通る (今の動き) | 範囲が失敗 | 範囲が失敗 |
| OS の境目を 18 から 26 へずらす | 通る | 範囲が失敗 | 通る (今の動き) |
| 4 つの要求のうち 1 つを捨てる | 該当するテスト + 範囲が失敗 | Root Footer で同左 (ほかは -) | 同左 |
| Root Header / Root Footer の index path を片方ずつ `[0, 0]` に戻す | 通る (使わない) | 範囲が失敗 | 範囲が失敗 |
| Section の番号を取り違える | 通る (使わない) | - | 範囲が失敗 |
| 対象の無い要求で無効化する (全体) | 3 テストが失敗 | 同左 | 同左 |
| 対象の無い要求で無効化する (対象限定) | 3 テストが失敗 | - | 同左 |
| 17 で無効化せずレイアウトだけ求める | 追従の 4 テストを含む 9 テストが失敗 | - | 通る (通らない経路) |
| 無効化を次の処理へ遅らせる | 9 テストが失敗 | 同左 | 同左 |
| `reloadData()` に替える | 範囲が失敗 | 範囲が失敗 | 範囲が失敗 |
| 17 で全体に加えて対象限定も出す | 範囲が失敗 | - | 通る (通らない経路) |
| 18 以降でほかの Section Header も指す | 通る (通らない経路) | 範囲が失敗 | 範囲が失敗 |
| 18 以降で表示中の**行**も指す | 通る (通らない経路) | **通る** | **通る** |

## 確認した観点

- **review-001 の指摘の解消**
  - 🟠 (ほかの領域が潰れる): 解消。検証用アプリを自作し、17.5 / 18.6 で 15 種の要求 × Classic / Modern (Root・Section の Header / Footer のそれぞれ、text、複数行の text、固定高さ、非表示の Section、大きさを変えない要求、4 つ同時、続けて 2 回、など) の高さ・行の位置・内容の高さを比べ、全行一致。27.0 とも高さは 30 通りすべて一致
  - 🟡 (Root Footer のテスト): 解消。Root Footer だけを壊す 3 種の改変がそれぞれ検出される
  - 🟡 (公開 doc): Controller の doc は実測と合う。Store の doc に不足が残る (下の 🟡 2 件目)
  - 🔵 (B の症状): deviation.md と `evidence/bridge-content-blank-rows-ios17.5.txt` に記録された
- **17.5 の全体の無効化の副作用**: 実アプリで 18.6・03bfb5d と比べた
  - 行の実体・SwiftUI の `onAppear`: 80 回の要求で作り直し 0、増加 0。本体の再評価は 200 回 (18.6 は 400 回)
  - 挿入・削除・置換・Section の非表示・Theme・`UIView.animate` の中・UIKit のスクロール・スクロール命令 (2 回の要求と毎フレームの要求) の最中: 途中の行の位置・不透明度に異常は無く、最終の高さに潰れは無い。行の重なりは全観測で 0。挿入・削除・置換・Theme・Section の非表示の最終の位置は 18.6 と一致
  - レイアウトの最中の同期的な要求: 繰り返しに陥らない。window から外れた間の要求・幅の変化・位置の控えと戻し: 18.6 と一致
  - 一覧の途中での要求 (行の種類 3 × 送り方 7 × 対象 5): 03bfb5d で動いていた 1 回目の要求の多くが動かなくなり、LabelCell の一覧は 18.6 と同じ (推定高さの揺れ 1 組を除く)。CustomCell の一覧に残る動きは下の 🟡 1 件目
- **18 以降**: コードの経路は 03bfb5d と同じで、テストでも対象限定であることを確かめた。18.6 の実アプリの前後は、起動ごとに揺れる推定高さに由来する差のほかは一致
- **動的サブクラスによる観測**: 差し替えは layout の 1 個の実体だけに及ぶ。別の layout への要求は記録されず、別の layout のクラスも変わらない。`stop()` の後はクラスが元へ戻り、その後の要求は記録されず、layout も解放される (足したテストで 17.5 / 18.6 / 27.0 とも確認)。差し替えの中に投げる処理や表明は無く、戻し忘れる経路は無い。登録した動的クラスは解放されないが、1 回の全件実行で 10 個で、名前は毎回違い影響は無い。「何も記録されない」の表明は、対象の無い要求で無効化する改変 2 種で落ちるので空振りしていない
- **テスト**: 高さの表明は 1 個の値の全体比較で、対象の追従と対象以外の保持を同時に見る。既存のテストと重なる部分 (対象の追従) はあるが、対象以外の保持が新しい。旧い表明の残りは無い。未設定の Root Footer のテストは表明が強くなった
- **証跡と提出コードの対応 (L-003)**: `accessory-all-heights.txt` の before / after の値は自作のアプリの実測と合い、画像 2 枚も一致する。性能は比較としてだけ読めるという注記も妥当
- **コメント**: 禁止する参照 0 件。Bridge の doc に ADR ID の追加は無く、マーカーは不要
- **無関係**: 入力検証・認証・機密情報は対象なし

## 指摘事項

### [🟡 Minor] 17.5 で行が動く症状の、起きる条件の記録が実際より狭い

**該当箇所**: `evidence/accessory-request-side-effects.txt:148-153` (「5. 未解決」の説明)、`deviation.md` の切り出しの行、`kasane/changes/ios17-rows-shift-on-remeasure-after-jump/exploration.md` の「起きる条件」

**問題点**: 申告された症状を独立に確かめた。まず、提出コードは悪化させていない。

- Header / Footer が Root Header だけの構成と、Section の Header / Footer の高さが推定値と同じ 20pt の構成 (どちらも潰れの影響を受けない) では、90 通り × 14 回の要求で、提出コード・03bfb5d・de17385 の「動く / 動かない」が **1 か所も違わない**。動いた量も揺れ (数 pt。大きい 1 件で 44pt) を除いて同じ
- Header / Footer に別々の高さを持たせた構成では、提出コードだけで動く要求が 35、03bfb5d だけで動く要求が 52 (630 回中)。領域が潰れないぶん行の並びが変わったためで、仕組みの差ではない。1 回目の要求で動いた通り数は、命令で送る 3 種の送り方のそれぞれで 9 通り中 9 → 0 に減った。一方、その 3 種の動きの合計は 9503pt → 11087pt に増えた

一方、記録の「跳び越えた行が一度も表示されていない」「間の行を表示しながら送った場合は動かない」は、**1 回目の要求に限れば**正しいが、要求が繰り返されると成り立たない。

- 高さの違う CustomCell の一覧を 250pt ずつ、**全行を表示しながら**送り、「要求 → 60〜170pt 送る」を繰り返すと、2 回目以降の要求で画面の行が 14〜115pt、向きを変えて下へ送ったところでは最大 400〜600pt 動く。アニメーション付きのスクロール命令で送った場合・アニメーション付きで少しずつ送った場合も同じ
- 要求のたびに画面外の行の高さが推定値へ戻り、次に送って現れた行の差のぶん動くと見られる (仕組みは推測)
- Root の要求でも Section の要求でも起き、対象が画面外でよい。18.6 では 1 度も動かない。LabelCell だけの一覧 (説明文で高さが違うものを含む) では 17.5 でも 1 度も動かない

Header の大きさが変わり続ける画面で一覧をスクロールする、という普通の使い方が当たる。切り出しの判断の理由は「起きる条件が狭く」なので、前提が変わる。

**推奨修正**: コードの修正はこの change では求めない (前からの症状で、扱いはオーナーが決めた)。オーナーに条件が広いことを伝え、`ios17-rows-shift-on-remeasure-after-jump` の「起きる条件」と再現手順、deviation.md の切り出しの行、証跡の説明を直す。切り出し先の change の検証では「要求を繰り返しながら送る」手順を使う (`performBatchUpdates(nil)` などの候補が 1 回目だけで判断されないように)。

### [🟡 Minor] Store の公開 doc が Controller の doc・実測と食い違う

**該当箇所**: `ios/Sources/KsSettingsViewUI/SettingsRootStore.swift:312-322`

**問題点**: Controller の doc は実測と合うが、利用者の主な入口である Store の doc は次の 3 点で違う。

- 「view accessory の中身が自分の計測結果を変えても、Host は領域の高さを自動では測り直さない。Root も Section も同じ」は、UIKit の view だけに当てはまる。SwiftUI の内容を置いた Root / Section の Header・Footer は、要求なしで追従する (17.5 / 18.6 で 4 つの領域とも実測。27.0 でも 4 つとも確認)。Controller の doc は「UIKit の view」と限定している
- `intrinsicContentSize` で大きさを返す view は、`invalidateIntrinsicContentSize()` を呼ばずに要求だけを出すと、17.5 / 18.6 / 27.0 とも追従しない。Store の doc にはこの条件が無く、doc どおりに呼んだ利用者の画面が変わらない (制約・UILabel・UIStackView で大きさが決まる view は要求だけで追従する)
- 「要求を出していないほかの領域も一緒に測り直されることがある」「領域ごとに要求を出す」が無い

Bridge の doc は UIView だけを扱うので、1 点目は当てはまらない。

**推奨修正**: Store の doc を Controller の doc に揃える (UIKit の view に限定し、内在サイズの無効化と、領域ごとに要求することを書く)。挙動の変更は要らない。優先度は低く、承認の妨げにしない。

### [🔵 Suggestion] 18 以降の範囲のテストは、行の無効化を見ていない

**該当箇所**: `ios/Tests/KsSettingsViewUITests/AccessoryMeasureInvalidationTests.swift:475-482` (`record`)

**問題点**: 18 以降の context に表示中の行 (`invalidateItems(at:)`) を足す改変が、18.6 / 27.0 とも通る。テスト名の「要求した領域だけ」のうち、行と装飾の無効化は確かめていない。
**推奨修正**: 対応は任意。`invalidatedItemIndexPaths` と `invalidatedDecorationIndexPaths` も記録し、無いことを表明する。

### [🔵 Suggestion] 利用者向け Skill の記述も次の docs-refresh で合わせる

**該当箇所**: `skills/ja/kssettingsview-ios/references/styling.md:302`
**問題点**: 「その領域だけ測り直される」は iOS 17 以前では当たらない (en は「その領域を測り直す」で問題ない)。`skills/` の更新は docs-refresh の経路に限られるので、この change では触らないのが正しい。
**推奨修正**: 蒸留で concepts に 17 以前の例外を書くときに、docs-refresh の対象として申し送る。

## アクションプラン

1. オーナーに、17.5 で行が動く症状の条件が記録より広いことを伝え、切り出し先の記録・deviation.md・証跡の説明を直す (コードの修正は不要)
2. Store の doc を Controller の doc に揃える (任意の時点でよい。doc だけの修正なので再レビューは不要)
3. 🔵 の 2 件は任意

## 追確認

review-002 の指摘の修正 `8afbdca` の差分だけを確かめた (2026-12-01)。**問題なし。判定は変わらない。**

- Store の doc: 3 点の食い違いは解消し、Controller の doc・実測と合う。ソースの差分は doc コメントだけ
- 範囲のテスト: 既存の表明は残っており、弱まっていない。`AccessoryMeasureInvalidationTests` は 17.5 / 18.6 / 27.0 とも 13 tests / 0 failures。18.6 / 27.0 で、対象限定の context に行を足す・decoration を足す・ほかの Section Header を足す・全体の無効化に替える改変は、いずれも範囲のテストが検出する。対象の無い要求で行を無効化する改変は、3 つの OS とも 3 テストが検出する。全件は再実行していない (実装側の記録は 17.5 / 18.6 / 27.0 とも 1237 tests / 0 failures)
- 条件の記録 (切り出し先の exploration.md・deviation.md・証跡の説明): review-002 の実測と合う。補足として、要求を繰り返しながら送る手順で「動かない」ことを review-002 で確かめたのは 18.6 だけで、26.0 / 27.0 は実装側の 1 回の跳び送りの記録による。切り出し先の「18.6 / 26.0 / 27.0 では行の位置が保たれる」を繰り返しの要求にも当てはめるなら、切り出し先の change で 26.0 / 27.0 を確かめる
