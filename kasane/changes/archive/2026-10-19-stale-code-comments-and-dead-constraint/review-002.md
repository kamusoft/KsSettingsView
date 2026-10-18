# レビュー結果: stale-code-comments-and-dead-constraint (002 回目)

**日付**: 2026-10-18
**判定**: NEEDS_DISCUSSION

## サマリー
review-001 の Suggestion 2 件への対応 (KsWheelView.kt の KDoc のつなぎ方、KsListCellBase.swift の優先度コメントの付随修正) は、どちらも推奨どおりに入っている。iOS 1201 件・Android 3188 件のテストはすべて通過し、comment-policy-lint の禁止は 0 件。ただし、iOS の 2 か所のコメントが述べる「`valueText` がある行では title はコンテンツ幅に留まり、残り幅は value label が吸う」は、`valueText` が短い行では iOS の実装と合わない。一時的なテストで測ったところ、title が残り幅を吸い、value label のほうがコンテンツ幅になっていた。書き換えの文面は決定事項で指定されたもので、決定事項は調査の前提 (旧コメントは実装と逆) に基づいている。前提が一部崩れるので、どう直すかはオーナーの判断が要る。

## 照合した規約
- ソースコメント規約 (always)
- テスト実行規約 (テストを実行するとき・テスト結果を報告するとき)
- iOS source の Swift 6 言語モード適合確認 (`ios/Sources/` を触る変更の完了判定をするとき)

ロードしたスキル: kotlin-impl-skill (android の .kt。iOS の .swift は code-review の用途キーが空で追加スキルなし)

## 確認した観点
- 仕様充足 (S 級の合意スコープ):
  - 決定事項 2 (`stackHMinHeightConstraint` の削除): review-001 から変わらず、問題なし
  - 決定事項 3 (KsWheelView の KDoc): `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt:29-30` と `:75-78` が現在形になっている。review-001 の Suggestion 1 のとおり、理由が主文に戻り「〜で共有する汎用部品のため、候補の件数と…だけを受け取り、…関知しない（android/ADR-0007）。」の 1 文になった。呼び出し元 (`NumberSelectionSheet.kt`・`DateSelectionSheet.kt`・`TimeSelectionSheet.kt`) と一致する
  - 決定事項 1 (ButtonCellView のコメント): 決定事項の文面どおりに書き換わっている。ただし iOS の実装とは合わない (下の指摘 1)
- 付随修正 (deviation.md の 1 行): `ios/Sources/KsSettingsViewUI/KsListCellBase.swift:163-166`。本務で触るファイル内のコメントだけで、公開 API・ADR・テストに触れず、同梱条件 ① 〜 ⑤ に収まる。記録の形も change-scope の行の形どおり。ただし内容が指摘 1 と同じ不一致を持つ
- 決定事項外の変更: diff は 3 ファイルと exploration.md・deviation.md だけ。挙動・公開 API の変更なし
- tasks.md の虚偽チェック / 足場の書き換え: S 級で tasks.md・proposal・specs は無い
- テスト: 自分で全件を回した (下の「実行した検証」)。コメントだけの差分なので新しいテストは要らない。ただし、指摘 1 で述べる「`valueText` が短い行の title 幅」を確かめる既存テストは無い
- ADR / handbook 適合: ソースコメント規約を節ごとに照合した。許容参照 (`core/ADR-0026`・`android/ADR-0007/0009/0018` のドメイン付き ID)、禁止参照 (作業文書のパス・ローカル通番なし)、禁止する記述類型 (履歴記述・仕様キーワードなし)、公開 doc コメント (対象はいずれも internal)。lint の禁止は 0 件で、`--advisory` でも対象の 3 ファイルは出ない (出るのは diff 外の `KsWheelViewTest.kt:27`)
- コメントの自己完結性: 3 か所ともファイル単体で意味は通る。正しさについては指摘 1
- kotlin-impl-skill の観点 (KDoc の衛生): internal な宣言の KDoc で、内容は実装と一致する
- lessons/code-review.md: 重点観点 L-001 に倣い、コメントの主張が実装と合うかを読解で済ませず、一時的なテストで測った (指摘 1)。「指摘しないこと」は未登録
- オーバーエンジニアリング・入力検証・機密情報・リソースリーク: 該当なし

### 実行した検証
- iOS: 指定のスクリプトで `xcodebuild test -scheme KsSettingsView` (Simulator) を実行し、バンドル集計行の合計で 1201 tests / 0 failures、`** TEST SUCCEEDED **`
- Android: `./gradlew test --rerun-tasks` を `build/test-results/test*UnitTest/TEST-*.xml` の合計で 3188 tests / 0 failures / 0 errors、`BUILD SUCCESSFUL`
- comment-policy-lint: 対象 3 ファイルで禁止 0 件
- Swift 6 言語モード: review-001 で確かめた状態から、このサイクルで変わったのはコメントだけなので、今回は再実行していない
- 一時的なテストによる測定 (指摘 1 の根拠): 作業用ディレクトリに `ios/` を写し、`CellRowWidthAllocationTests` に「title "通知" / valueText "オン" / 幅 320 で、title の幅がコンテンツ幅に等しい」ことを確かめるテストを 1 件足して、そのクラスだけを実行した。結果は失敗で、測った値は `title=250.0 natural=32.0 value=32.0 stack=288.0`。リポジトリのファイルには触れていない

## 指摘事項

### [🟠 Major] iOS で `valueText` が短い行は title が残り幅を吸う。新しいコメント 2 か所はこの場合に実装と合わない
**該当箇所**: `ios/Sources/KsSettingsViewUI/ButtonCellView.swift:53-56`、`ios/Sources/KsSettingsViewUI/KsListCellBase.swift:163-166` (付随修正)
**問題点**:
- 新しいコメントは「`valueText` がある行では title はコンテンツ幅に留まり、余りは value label が吸う」「alignment が視覚に出るのは `valueText` の無い行に限る」と書いている。iOS の実装では、`titleLabel` (`KsListCellBase.swift:180`) と value label (`CellBaseLayout.swift:145`) の水平の Hugging がどちらも `.defaultLow` で同じ値になっている。この場合 `contentStack` (`.fill`) は index が小さい `titleLabel` のほうを広げる。上の測定では、幅 320 の行で title が 250pt、value label がコンテンツ幅の 32pt になった。title が value label より先に縮むことがないのは CCR (`title=.required` / `value=.defaultLow`) の働きで、その確認は値が長い行に限られる
- このため iOS では、`valueText` が短い ButtonCell の既定 `titleAlignment = .center` が、250pt の title 領域の中央揃えとして見える。新しいコメントはそれを否定している。旧コメント (「`titleLabel` 自体は title 列で残り領域を吸って広がるため、内側で alignment が効く」) は、この場合の iOS の挙動とは合っていた
- 調査 (exploration.md の調査 1) と review-001 が根拠にしたテストは `CellRowWidthAllocationTests.swift:49` で、これは値が長く省略される行の確認だった。値が短い行を扱う `test_同じ行でvalueTextの有無が切り替わっても配分が追随する` (`:124-163`) は、value label の右端が主行の右端にあることしか確かめていない。title がどちらの幅でもこの確認は通る
- コメントの記述は core/ADR-0026 (「valueText は主行の残り幅を占め」) と concepts (`kasane/concepts/core/cells/basic-cells.md:41`、`kasane/concepts/core/styling/cell-row-layout.md:50`) とは一致しており、Android の実装 (`CellBaseLayout.kt:33-34` で title `wrap_content` / valueText `0dp + weight=1`) とも一致する。合わないのは、値が短い行での iOS の実装のほう。つまり、この change の差分が入る前から、iOS の実装が ADR・concepts から外れていた (ButtonCell の title 揃えが両 platform で見た目が違う)。diff の外にある `CellBaseLayout.swift:143-144` の「value label は行内の残り領域を吸って広がる」も、同じ理由で値が短い行では実装と合わない
- 実装側は決定事項の文面どおりに書いており、実装の落ち度ではない。決定事項は、調査の前提 (旧コメントは実装と逆) を条件付きでしか正しくないまま採っている。そのため、決定事項の範囲内の実装では解決できない
**推奨修正** (オーナーが選ぶ):
- A. コメントは ADR・concepts に合わせた今の文面のまま残す。iOS の実装のずれ (値が短い行で title が残り幅を吸う → ButtonCell の title 揃えが Android と違って見える) は簡易起票に積み、別の change で直す (例: value label の水平 Hugging を `titleLabel` より下げる。値が短い行の title 幅を確かめるテストを足す)。この change は「コメントは契約を述べ、実装はまだ追いついていない」状態で閉じることになるので、起票と対で進める
- B. この change の中で iOS 実装を ADR に合わせる (優先度 1 行の変更 + テスト 1 件)。ただし「挙動・公開 API は変えない」という S 級の決定事項から外れ、見た目が変わる (ButtonCell の値付き行で title 揃えが効かなくなる)。決定事項を改めることになる
- C. コメントを iOS の今の挙動に合わせる (値が長い行は CCR で title を守り、値が短い行は title が残り幅を吸う、の形)。ADR・concepts との食い違いが残り、コメントがそれを固定化する。この場合もずれは起票する

レビューとしては A を勧める。コメントを書き戻すと、ADR から外れた実装を正しいものとして書くことになるため。

## アクションプラン
1. (要判断) 指摘 1 の扱いを A / B / C から選ぶ。A なら、iOS の幅配分のずれ (値が短い行で title が残り幅を吸い、ButtonCell の title 揃えが Android と違って見える) と、diff 外の `CellBaseLayout.swift:143-144` のコメントをまとめて簡易起票する
2. 選んだ案に応じて、exploration.md の調査 1 の記述 (「コメントが実装と逆であることを確認した」) を、値が長い行に限った話として記録を直す (記録の主体が判断する)
