# Exploration: ios-tests-fail-on-older-os

## 課題 / 動機

iOS の全テストは iOS 26.0 / 27.0 では失敗 0 だが、古い OS の Simulator では失敗がある。`ios-separator-thickness-differs-by-os` の実装と独立レビューで見つかった (同 change の `review-001.md`「テストの実行」)。その change の修正前 (053ea57) でも同じテストが失敗しており、区切り線の修正が原因ではない。オーナーが「これも直す」と判断した (2026-12-01)。

- iOS 18.6 (3x): 3 件 — `ScrollControlTests.test_スクロール中に内容が短くなっても末尾を越えずに一方向で止まる`、`ScrollControlTests.test_スクロール中に表示範囲が伸びても末尾を越えずに一方向で止まる`、`SectionBoxDecorationTests.test_可視Cellが0件のSectionは箱を生成しない`
- iOS 17.5 (3x): 9 テスト (13 failures。UI 6・Bridge 3)

CI (`.github/workflows/verify-ios.yml`) は最も新しいランタイムの iPhone だけでテストするため、検出されていない。

調査 (2026-12-01、起点 6d64c10、17.5 / 18.6 / 26.0 / 27.0 の Simulator): 失敗は毎回同じで揺れは無く、9 テストの原因は 5 つに分かれる。

| 原因 | テスト | 出る OS | 分類 |
|---|---|---|---|
| A. Root Header / Footer の再計測の要求が効かず、領域が推定値の 20pt に潰れたまま戻らない | `AccessoryMeasureInvalidationTests` の Store 経由の root_header、`AccessoryViewLiveProbeTests` の Root ヘッダ、`KsBridgeAccessoryViewTests` の root_header | 17.5 | 本体の不具合 (利用者に見える) |
| B. Bridge の CustomCell の内容を差し替えると、旧 view が透明のまま行の階層に残る | `KsBridgeCustomCellTests` の replaceCells・トークン変更 | 17.5 | OS の挙動。画面には見えないが、旧 view が外れない |
| C. 末尾の位置を、画面外の行の推定高さが確定する前後で比べている | `ScrollControlTests` の「末尾を越えずに一方向で止まる」2 件 | 17.5 / 18.6 | テストの前提の誤り。本体はアプリで行き過ぎない |
| D. 行の無い Section の領域を、26 より前の UIKit が整数 pt に切り詰める | `SectionBoxDecorationTests` の可視 Cell が 0 件の Section | 17.5 / 18.6 (3x) | テストの前提の誤り。画面での差は 1pt 未満 |
| E. ホストアプリの無いテストプロセスでは、hosted View の大きさの変化が行に伝わるのは最初の 1〜2 回まで | `CustomCellTests` の builder 内部の状態変化 | 17.5 | テスト環境の制約。実アプリでは追従する |

A の仕組み: 再計測の無効化が Root の accessory を `IndexPath(item: 0, section: 0)` で指しているが、Root の boundary supplementary は長さ 1 の index path で置かれる。17.5 では食い違った無効化で高さが推定値に戻り、測り直されない。18 以降は動く。利用者の画面では、Root Header の下の行が 82pt から 20pt の位置へせり上がり、その後の再計測要求でも戻らない。

## 検討した選択肢 (却下案と理由を含む)

- A: 無効化を、layout が実際に使う長さ 1 の index path に合わせる — **採用**。layout 全体の無効化や 2 つの index path の併記でも直るが、対象を限定でき、スクロール制御が持つ定数を共用できる
- B: Bridge の内容に遷移なし (`.transition(.identity)`) を付ける — **採用**。テストの側を「表示中の view を探す」に変える案は、旧 view の残留を許して「旧 view は行の描画から外れる」を弱めるため採らない
- C: 命令の前に全行を一度表示して高さを確定させる — **採用**。しきい値を緩める案は採らない
- D: Header を固定高にして余白だけを測る — **採用**。許容誤差は据え置く
- E: 「伸びる」「縮む」を 1 変化ずつの 2 テストに分ける — **採用**。待ち時間を延ばしても効かない

## 決定事項

- 区切り線の change とは別の change で直す。触る機構 (スクロール制御・Section の箱・Bridge) が独立しているため
- 対象は iOS 18.6 の 3 件と iOS 17.5 の 9 テスト。失敗がライブラリの不具合なら本体を、テストの前提の誤りならテストを直す。OS による skip・しきい値の緩和・待ち時間の延長で失敗を隠さない
- A〜E を上の採用案で直す。公開 API・concepts の契約・ADR は変えない (本体の変更は 17.5 で契約どおりに戻すものだけ)
- 完了の確認: 全テストが 17.5 / 18.6 / 26.0 / 27.0 (3x) と 17.5 / 18.6 (2x) で失敗 0。A・B は修正前後を 17.5 の実アプリで比べ、A は画面の前後の画像を残す
- 蒸留時に反映: handbook `cross/test-execution.md` — ホストアプリの無いテストプロセスでは、hosted View の大きさの変化が行に伝わるのは最初の 1〜2 回までで、連続した変化を 1 テストで確かめられない

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

なし。iOS の本体の局所的な修正で、公開 API も決定も変えない。

## 未決の論点

次の 3 つは、この change の範囲に入れず、オーナーの判断を待つ:

- Root Header が画面外のとき再計測を要求すると、先頭の行の位置とスクロール位置が動く (17.5 / 18.6 / 26.0 / 27.0 で起き、A の修正の前後で同じ)
- CI は最新のランタイムだけでテストするため、A と B の退行を検出できない
- 17.5 のネイティブの CustomCell で、利用者の content から `if` / `.id` で外れる View にも B と同じ残留が及ぶ可能性がある (ライブラリの利用者経路では未確認。`ios-customcell-content-inserted-view-not-drawn` に関係)

iOS 16 は runtime が無く未確認。A は 16 でも起きている可能性がある (推測)。MAUI での A の症状 (Root Header の内容サイズが変わると再計測が呼ばれる) もコードからの推測で、動かしての確認はしていない。

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S

本体の変更は数行 (17.5 だけで挙動が変わる)、残りはテスト。公開 API・データ形式・Bridge の契約は変わらず、戻すのも容易。
