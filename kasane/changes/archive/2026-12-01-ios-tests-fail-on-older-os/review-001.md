# レビュー結果: ios-tests-fail-on-older-os (001 回目)

**日付**: 2026-12-01
**判定**: NEEDS_DISCUSSION

レビューの対象は `de17385..03bfb5d`。級は S で、基準は exploration.md の決定事項と handbook の規約。

## サマリー

全テストは 17.5 / 18.6 / 26.0 / 27.0 (3x) と 17.5 (2x) で失敗 0 で、skip や緩和による隠しは無い。B〜E の直し方は妥当で、検出力も改変して確かめた。B は 18.6 と同じ動きになる。

問題は A にある。17.5 では、再計測を要求した領域だけは正しく測られるが、**要求していないほかの Root / Section の Header・Footer が推定値 20pt に潰れ、戻らない**。index path の形は原因の一部でしかなく、「対象を限定できる」ことを理由に選んだ採用案の前提が 17.5 では成り立たない。直すには無効化する範囲を広げる必要があり、exploration.md の採用案と却下案、maui/ADR-0018 の記述に触れるので、オーナーの判断を求める。修正前より悪くなった場面は見つからなかった。

## 照合した規約

- handbook: `cross/comment-policy.md` (always)、`cross/test-execution.md` (テストの実行と報告)、`cross/runtime-behavior-verification.md` (実行時挙動の修正の完了判定)、`cross/bridge-doc-comments.md` (Bridge)、`ios/swift6-language-mode-check.md` (ios/Sources)
- decisions: maui/ADR-0018、maui/ADR-0020、ios/ADR-0002。concepts: maui の view-materialization / native-bridge、core の store-and-update-streams (再計測の要求の節)
- lessons: `code-review.md` L-001 (改変の実測)、`process.md` L-003 (視覚の証跡)、`impl.md` L-003 (網羅)
- ロードしたスキル: ksn-review (code-review / domain の解決結果は空)
- 相手の拠り所: 節なし

## テストの実行

`03bfb5d` の写しで、専用の Simulator に対して実行した。件数は 5 バンドルの合算。

| 環境 | 結果 |
|---|---|
| iOS 17.5 3x | 1231 tests / 0 failures (skip 1) |
| iOS 17.5 2x | 1231 tests / 0 failures (skip 1) |
| iOS 18.6 3x | 1231 tests / 0 failures (skip 1) |
| iOS 26.0 3x | 1231 tests / 0 failures (skip 0) |
| iOS 27.0 3x | 1231 tests / 0 failures (skip 0) |

- skip 1 件は既存の `test_更新中に現れる区切り線の出現属性も1物理px`。この差分で足した skip・しきい値の緩和・待ち時間の延長は無い
- Swift 6 言語モードの一時設定ビルド (写し): error 0
- 18.6 2x は実行していない

改変の実測 (UI の 5 クラスと Bridge のバンドル、351 tests。改変なしは 17.5 / 18.6 とも 0 failures):

| 改変 | 17.5 | 18.6 |
|---|---|---|
| A: Root Header の index path を `[0, 0]` に戻す | root_header の 2 テストが失敗 | 未実行 |
| A: Root **Footer** だけ `[0, 0]` に戻す | **0 failures (検出されない)** | 0 failures |
| B: 遷移なしの指定を外す | 差し替えの 2 テストが失敗 | 未実行 |
| C: 行き先を命令の時点で固定する (最後の詰めは残す) | C の 2 テストだけが失敗 | 同左 |
| D: Section の間隔から下余白を落とす | D を含む 3 テストが失敗 | 同左 |
| E: 行が伸びるだけ / 縮むだけにする | 「縮む」だけ / 「伸びる」だけが失敗 | 同左 |

## 確認した観点

- **仕様充足**: A〜E が採用案どおりか。足場の書き換えなし (コミットが触ったのは ios/ と evidence/)。決定事項の「蒸留時に反映」は実装範囲外として扱った
- **A の場面**: 検証用アプリを修正前 (de17385) と提出コードの両方で 4 OS に載せ、内容の変化・Header だけ / Footer だけ / 両方・nil の出入り・style 切替・回転・Section 0 件・Theme・全体差し替え・画面外・一部だけ見える位置・window から外れた間・SwiftUI の内容・スクロール命令の途中、を比べた。18.6 / 26.0 / 27.0 は修正の前後で差が無い (画面外の推定高さの合計が起動ごとに 4pt 揺れる行を除く)。17.5 で修正前より悪くなった場面も無いが、🟠 の問題が残る
- **index path の食い違い**: `IndexPath(item: 0, section: 0)` の形・Root の elementKind・無効化と属性取得の API の 3 つの軸で `ios/Sources` を洗った。Root を長さ 2 の index path で指す箇所は残っていない
- **B の副作用**: 同じ行の連続差し替え・同一処理内の差し替え・行の間の入れ替え (一括 / 個別 / 3 行の回し)・奪い取り・移動 / 削除 / 挿入・nil の出入り・同一トークンの再バインド・差し替え後の高さの変化・`UIView.animate` / `withAnimation` の中・24 行の再利用を 4 OS で比べた。提出コードの 17.5 は 18.6 と全行一致。18.6 以降は修正の前後で差が無い
- **テスト**: C は変化の直前と直後の前提を変化のフレームの中で表明しており、空振りしない。D は許容誤差を変えていない。E は 1 行で伸び縮みを続ける確認が無くなるが、向きごとの検出力は実測で残り、前提と収束値はむしろ厳しくなった。既存テストとの重複・旧い表明の残りは無い
- **証跡と提出コードの対応 (L-003)**: A の前後の画像・フレームの記録、B の前後の画素と階層の記録があり、提出コードと対応する。before に使った 6d64c10 と de17385 の差は `SeparatorHairline.swift` だけで、記載と合う。A の記録は Header だけ / Footer だけの構成に限られ、両方・Section との組み合わせが無い
- **スクロール制御の観測点**: 該当しないという判断でよい。差分は定数の可視性だけで、命令・位置の計算・控えと戻しの経路は変わらない
- **コメント**: 禁止する参照 0 件。Bridge の doc に変更は無い
- **無関係**: 入力検証・認証・機密情報は対象なし

## 指摘事項

### [🟠 Major] 17.5 では、再計測を要求していないほかの Header / Footer が 20pt に潰れて戻らない

**該当箇所**: `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:398-425`、`exploration.md` の A の仕組みと採用案

**問題点**:

iOS 17.5 の `invalidateSupplementaryElements(ofKind:at:)` は、指定した要素だけでなく推定高さの supplementary **すべて**を推定値へ戻し、指定した要素だけを測り直す。index path を `[0]` にすると「指定した Root」は測り直されるが、ほかは潰れたままになる。

実アプリの実測 (17.5、提出コード。表示中の view の高さだけを読んだ。SH = Section Header、SF = Section Footer):

| 要求 | Root Header | SH 0 | SH 1 | SF 1 | Root Footer |
|---|---|---|---|---|---|
| 要求前 | 82 | 40 | 45 | 35 | 50 |
| Root Header (60 → 130) | 152 | **20** | **20** | **20** | **20** |
| Root Footer (50 → 120) | **20** | **20** | **20** | **20** | 120 |
| Section Header 0 (40 → 90) | **20** | 90 | **20** | **20** | **20** |
| Section Footer 1 (35 → 80) | **20** | **20** | **20** | 80 | **20** |
| Root Header (大きさは変えず要求だけ) | 82 | **20** | **20** | **20** | **20** |
| Section だけの画面で Section Header 0 | - | 90 | **20** | **20** | - |

- 18.6 / 26.0 / 27.0 では、どの要求でも対象以外は変わらない
- 潰れた領域は、その後のレイアウト要求・1pt のスクロール・Theme の再適用・時間の経過では戻らない。画面でも中身が切れて下の行がせり上がることを静止画で確かめた
- text の Section Header でも起きる (21.7 → 20pt)
- 修正前も同じ範囲が潰れる (修正前は Root を要求するとその Root も潰れる)。退行ではないが、この change の目的である「Root Header / Footer が再計測で潰れる」は、Root が 2 つあるとき・Section の再計測が走ったときに残っている。MAUI では `MeasureInvalidated` のたびにこの要求が届く (コードからの読み取りで、MAUI アプリでは動かしていない)
- 直前の doc の「他の領域の再計算を巻き込まずに当該領域の高さだけを追従させる」に反する。新しい doc コメント (409-412 行) の「`[0, 0]` で指定すると推定値に戻ったまま測り直されない」も、現象の一部だけを原因として説明している
- 全テストが通るのは、再計測のテストが「対象の高さ」しか見ていないため。写しに「対象以外の高さが保たれる」テストを足すと、17.5 で Root Header・Root Footer・Section Header の 3 つの要求ともそこで落ちる (27.0 では通る)

**判断が要る理由**: 決定事項は A を「対象を限定できる」ことを理由に採り、layout 全体の無効化と併記を採らなかった。17.5 では限定した無効化そのものが対象外を壊すので、採用案の範囲では直せない。maui/ADR-0018 (accepted) も「対象限定の invalidation context」と書いている。Section の再計測の経路は、決定事項に挙がっていない。

**選択肢**:

1. (推奨) この change で無効化の範囲を広げる。どちらの形も、写しに入れて 17.5 / 27.0 の全テスト + 上の追加テストで 1232 tests / 0 failures、実アプリの上の 5 要求では 4 OS とも対象だけが変わり 18.6 以降の現在の結果と一致した。長い一覧の途中での要求でも、4 OS とも画面上の行の位置が動かず、17.5 のスクロール位置は 18.6 の現在の結果と一致した
   - 1a. `collectionViewLayout.invalidateLayout()` (layout 全体)
   - 1b. 対象に加えて、表示中の Root / Section の Header・Footer を同じ context に並べる。ADR の「invalidation context」に近いが、対象限定ではなくなる
   - 採る場合は「対象以外の高さが保たれる」テスト (Root Header・Root Footer・Section Header のそれぞれを要求する) を足し、doc コメントと証跡 (両方 + Section の構成の前後) を直す。18 以降も同じ扱いにするか 17 以前に限るか、Section の経路も含めるかを合わせて決める。長命層との食い違いは蒸留時の反映として申し送る
2. この change は「指定した Root が潰れる」までで閉じ、残りを別の change に起こす。その場合は、exploration.md の原因の説明が不完全なこと、17.5 で Root が 2 つある画面・Section の再計測のある画面では潰れが残ることを、決定として記録する
3. 既知の制限として受け入れる

### [🟡 Minor] Root Footer の修正を検出するテストが無い

**該当箇所**: `ios/Tests/KsSettingsViewUITests/AccessoryMeasureInvalidationTests.swift`、`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:423-425`
**問題点**: Root Footer だけを `[0, 0]` に戻しても 17.5 / 18.6 とも 351 tests / 0 failures で、修正した 2 行のうち 1 行が回帰テストで守られていない。既存の Footer のテストは「未設定なら変わらない」だけを見る。証跡のフレーム記録では Footer の修正は確認できている。
**推奨修正**: Root Header のテストと対になる Root Footer の追従のテストを足す。🟠 の 1 を採るなら、その追加テストの中で確かめてもよい。

### [🟡 Minor] 「Root は無効化しなくても次の表示更新で測り直される」という公開 doc が実アプリの挙動と合わない

**該当箇所**: `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:386-389`、`ios/Tests/KsSettingsViewUITests/AccessoryViewLiveProbeTests.swift:328-339`
**問題点**: 報告されている件を独立に確かめた。UIKit の view を Root Header / Footer に置き、内在サイズの無効化と親のレイアウト要求だけを行うと、実アプリでは 4 OS とも 0.9 秒後も高さが変わらず、一覧のレイアウトを求め直しても変わらない。SwiftUI の内容を置いた場合は、要求なしで追従した (17.5 で 98 → 178)。公開 doc は「Root に対してこの API が与えるのは即時性」と読者に伝えており、UIKit の view では要求を省くと高さが変わらない。挙動はこの change の前後で同じ。
**推奨修正**: 範囲に入れるのがよい。この change が直すメソッドの doc で、🟠 の対応で同じ段落を書き直すことになる。doc は「UIKit の view の大きさが変わったら要求が要る」と実測に合わせ、テスト側の説明は「ホストアプリの無いテストプロセスでは」と条件を添える。挙動の変更は要らない。

### [🔵 Suggestion] B の症状の記述を実測に合わせる

**該当箇所**: `exploration.md` の表の B (「画面には見えない」)
**問題点**: 17.5 の修正前のコードで、24 行の CustomCell の内容を一括で入れ替えてから往復スクロールすると、表示中の行の下にその行の view が無い状態が起きた (3 回の観測で複数行。提出コードでは 0 行)。view の階層での観測で、画素までは見ていない。B の修正は旧 view の残留だけでなく、空の行も防いでいる可能性がある。
**推奨修正**: 対応は任意。記録するなら蒸留のときに、17.5 の B の影響として残す。

## アクションプラン

1. オーナーに 🟠 の選択肢 (1a / 1b / 2 / 3) の判断を求める
2. 1 を採るなら、実装・「対象以外の高さが保たれる」テスト・Root Footer のテスト・doc コメント・証跡を直して再レビューする
3. 2 か 3 を採るなら、判断を記録したうえで Root Footer のテストと doc コメントの Minor を直す
4. exploration.md の「未決の論点」の 3 件は範囲外のままでよい。「画面外の Root Header の再計測で位置が動く」は、Section Header・Root Footer の要求でも起きる (4 OS とも。一覧の途中で要求するとスクロール位置と Root Header の高さの値が推定値に基づいて変わるが、画面上の行の位置は動かず、先頭に戻ると正しい高さになる)
