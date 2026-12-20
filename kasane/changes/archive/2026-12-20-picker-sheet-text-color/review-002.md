# レビュー結果: picker-sheet-text-color (002 回目)

**日付**: 2026-12-20
**判定**: APPROVED

## サマリー

修正の範囲 `0598d49..abfd9ca` で、前回の指摘 5 件 (`review-001.md` と `second-opinion-code-001.md` の「突き合わせ結果」) は、どれも直っているか、deviation.md に合意済みの差分として記録されている。Major の 2 件は解消した。Android のカレンダー型の配色の組み立ては internal の拡張関数に切り出され、操作行の字と減光、「今年」の字の配線がテストで固定された。Store と宣言 DSL の両経路の反映テストも、Android の DSL・iOS の DSL・iOS の Store に揃った。修正で新しく持ち込まれた問題は見つからなかった。ただし、変更の全体の範囲に、前回見落としていた Minor が 1 件ある (Android の「複数選択」のテストが単一選択の Cell で動いている)。前回の Suggestion への対応テストにも検出力の弱さがある (Suggestion)。どちらも優先度は低く、判定は APPROVED とする。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always) — 修正の範囲で足したコメントと、MAUI の公開 doc コメントを照合した。`python3 scripts/comment-policy-lint.py --advisory --paths <修正の範囲のファイル 8 本>` は禁止 0 件。要確認は 6 件で、5 件は修正の範囲より前からある行。修正の範囲で足した 1 件は、`DSLPickerSheetColorTest.kt:34` のテストのクラスの KDoc の `core/ADR-0018` で、テストのクラスはライブラリの公開 API ではないため、規約に反しない。MAUI の 2 つの remarks に内部用語は無い
- `kasane/handbook/cross/test-execution.md` (テストを実行したため、Android の Robolectric のテストを足したため) — iOS はバンドル集計行を合算して件数を得た。Android のカレンダーの新しいテスト (`DateCalendarDialogTest` の 2 件) は選択面を提示せず、`ComposeFrameDriver` で配色の組み立てだけを評価している。`ThemeAppearanceResolutionTest` の新しいテストは提示後に looper を空にせず、`awaitMainLooperCondition` (条件、実時間の deadline、超過時の `fail`) で 1 件ずつ進めている。どちらも「カレンダーの選択面を提示した後に looper を空にしない」に従っている。DSL のテスト 2 本の待機も条件ベース (`awaitConvergence` / `awaitNonNil` / `awaitEqual`)
- `kasane/handbook/ios/swift6-language-mode-check.md` — 修正の範囲は `ios/Sources/` を触らない (テストだけ) ため、対象外
- `kasane/handbook/maui/integration-host-verification.md` — 修正の範囲の MAUI の変更は doc コメントだけで、Binding と facade の振る舞いは変わらないため、照合しない (tasks 5.2 の結果は `ui/brief.md`「照合の結果」にある)
- 決定: core/ADR-0018 (Store と DSL の両経路の対称テスト)、core/ADR-0009・core/ADR-0030・core/ADR-0031、maui/ADR-0004
- lessons: `kasane/lessons/code-review.md` (L-001)、`kasane/lessons/process.md` (L-003・L-005・L-006・L-007・L-009・L-010)、`kasane/lessons/rejected.md`

ロードしたスキル: ksn-review、ksn-verify (パッケージの指定どおり。追加のスキルなし)
相手の拠り所: 節なし (M 級)

## 前回の指摘の解消の状況

| # | 前回の指摘 | 重大度 | 状況 | 根拠 |
|---|---|---|---|---|
| 1 | Android のカレンダー型の「今年」と操作行の字・減光の配線にテストが無い | Major | 解消 | 組み立てを `PickerDialogColors.toActionButtonColors()` / `PickerDialogColors.toDatePickerColors()` (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:468`・`:486`) に切り出した。渡す色は切り出し前と 1 項目ずつ同じであることを diff で確認した。`DateCalendarDialogTest` の 2 件 (`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialogTest.kt:717`・`:733`) が、`contentColor == actionText`・`disabledContentColor == disabledActionText`・`currentYearContentColor == actionText`・`selectedYearContentColor == onAccent`・`selectedYearContainerColor == accent` を表明する。前提として `accent` / `actionText` / `onAccent` が互いに違う値であることと、`disabledAccent != disabledActionText` であることを先に表明している (`:701`)。そのため、どの配線をアクセントの色の側へ戻しても期待値が外れる (依頼元のミューテーションの実測と一致する)。「今年が選択中の年でもあるとき」の優先順位は、deviation.md の行と `ui/verification/android-calendar-states-light.png` (今年 2026 が選択中の年。字の色を指定しても選択中の年の字の色のまま) で合意済みの差分になっている。画像が実在し、記述と一致することを確認した |
| 2 | core/ADR-0018 の Store と宣言 DSL の両経路の反映テストが揃っていない | Major | 解消 | Android の DSL: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/compose/DSLPickerSheetColorTest.kt:241` (選択面の 3 色だけを変えた Theme を `mutableStateOf` の再評価で渡し、本当に `PickerSelectionMode.Multiple` の PickerCell を開いて、取消の字・確定の塗り・確定の字を実描画の値で見る)。Android の Store: 既存の `ThemeAppearanceResolutionTest.kt:678`。iOS の DSL: `ios/Tests/KsSettingsViewSwiftUITests/DSLPickerSheetColorTests.swift` (PickerCell の取消・完了・選択の印と、NumberPickerCell のツールバーの取消・完了)。iOS の Store: `ios/Tests/KsSettingsViewUITests/InputCellsTests.swift:1895`。iOS の 2 件は、2 項目以外が同じ Theme で比べているので、`Theme.==` から項目が抜けると Store の同値判定で適用が捨てられて落ちる。置き場は、Theme の項目ごとの DSL テストの先例 (`DSLScrollIndicatorVisibleTest.kt` / `DSLScrollIndicatorVisibleTests.swift`) と同じ形で、deviation.md の `[付随修正]` に記録されている |
| 3 | MAUI の remarks に iOS 26 の `UIDesignRequiresCompatibility` の扱いが無い | Minor | 解消 | `maui/KsSettingsView.Maui/SettingsView.cs:955`・`:977`。Native の `ios/Sources/KsSettingsViewUI/Theme.swift` の doc と同じ内容 (互換の設定を true にしたアプリの iOS 26 は文字だけの完了で `PickerAccentTextColor` が効き、iOS 27 以降は設定に関係なく塗り) になっている |
| 4 | 足したテスト 5 件が既存のテストと重なる | Minor | 解消 | 消した 5 件の表明は、どれも残るテストにある。`ThemeTest` の既定 → `KsSettingsViewDefaultsTest.kt:23` (3 項目を列挙している)。`PickerSelectionSheetTest` の未指定 → `:621` (確定の字) と `:638` (取消・確定の塗り・選択の印。確定の塗りを足した)。`DateSelectionSheetTest` の今日なし → `:733` (今日が無いこと、確定の字、選択中の行を足した)。`androidButtonColor` → `:695` (`todayText`・確定の字・「今日」の字と枠を足した)。iOS → `PickerSelectionScreenTests.swift:342`・`:356` (3 段階の解決のどこで決まる場合も表で回し、複数選択の選択の印を足した)。単一選択の選択の印は、既存の `:125`〜`:158` と `_resolvedAccentColor` の表明で覆われている。落ちた表明は無い |
| 5 | Android のカレンダー型を開いたまま Theme を変えても色が変わらないことのテストが無い | Suggestion | 形の上では解消、検出力は弱い | `ThemeAppearanceResolutionTest.kt:713` を足した。ただし表明の対象の `dialog.colors` は、変更できない data class (`PickerDialogColors`) の `val` で、同じ `dialog` を参照し続ける限り必ず成り立つ (下の指摘 2) |

## 確認した観点

**仕様充足**
- [x] デルタスペックの Requirement / Scenario を満たしているか — 満たしている。対応表は `verify-002.md`
- [x] tasks.md に虚偽のチェックが無いか — 修正の範囲で変わったのは 5.1・5.2 の `[ ]` → `[x]` だけ。証跡 (`ui/verification/` の 4 枚) と `ui/brief.md`「照合の結果」が実在する。1.5 の「今年」の項目は、配線のテストと deviation.md の行と証跡の画像で扱いが決まった
- [x] 足場が実装中に書き換えられていないか — `848a066..abfd9ca` で proposal・exploration・specs・`ui/mock/` は変わっていない。`tasks.md` はチェックボックスだけ。`ui/brief.md` は末尾に「照合の結果」を足しただけ (tasks 5.1 の指示どおり)
- [x] deviation.md に無い仕様の逸脱が無いか — 見つからなかった
- [x] 修正の範囲の `[付随修正]` 3 行が同梱条件に収まっているか — `DateCalendarDialog.kt` の切り出しは、本務で触るファイルの中の internal の関数への移動で、公開 API に触れず、テストで担保されている。DSL のテスト 2 本は ADR-0018 が求めるテストで、本体を変えない
- [x] L-003 (画面の証跡) — `ui/verification/` に Native のライトとダーク、Android のカレンダーの 2 つの状態、MAUI の画像がある。修正の範囲の本体の変更は、配色の組み立ての移動だけで、渡す色は変わらない (diff で 1 項目ずつ照合した)。撮り直していないことは、判定の理由にならない

**テスト**
- [x] 全テストが成功しているか — このレビューで iOS 18.6 (`ksn-kssettingsview-pickertext-18-6`) と iOS 27.0 (`ksn-kssettingsview-pickertext-27-0`) の全件と、MAUI の `dotnet test` を実行し、すべて成功した (件数は `verify-002.md` の 2.5)。Android (`./gradlew` は禁止) と iOS 26.0 は、依頼元の実行結果 (失敗 0) を採った
- [x] Scenario に対応するテストがあるか — ある。「今年が選択中の年でもあるとき」は deviation として合意済み
- [x] テストの手抜きが無いか — 言い訳コメントによる実質的なスキップは無い。ただし Android の「複数選択」のテストの Cell の作り方 (指摘 1) と、開いたままのカレンダーのテストの表明 (指摘 2) に弱さがある
- [x] 足したテストが既存のテストと重ならないか — 前回の 5 件は解消した。修正の範囲で足した 5 件 (カレンダーの配線 2 件、開いたままのカレンダー 1 件、DSL 2 本、iOS の Store 1 件) は、どれも既存のテストに無い経路を見ている
- [x] handbook のテストの規約に従っているか — 従っている (上の「照合した規約」の test-execution.md)

**設計品質**
- [x] accepted ADR・handbook に反していないか — core/ADR-0018 の対称テストの義務は、修正で満たされた。ADR-0018 は DSL の側を `DSLDiffCalculatorTest` に置くと書いているが、Theme は構造の差分を通らないため、Theme の項目の DSL テストを別ファイルに置く先例に従った形で妥当
- [x] オーバーエンジニアリング — 切り出しは、テストから配色を観測するのに要る最小の形 (同じファイルの internal の拡張関数 2 つ)
- [x] コメントが単独で理解できるか — できる。`DateCalendarDialogTest` のクラスの KDoc と `evaluateInComposition` の KDoc は、選択面を提示しない理由をファイルの中で説明している
- [x] 公開 doc コメント — MAUI の 2 つの remarks は利用者の言葉だけで書かれている
- [x] 入力検証・認証認可・機密情報 — 該当しない
- [x] 汎用品質 — 切り出した 2 つの関数は `@Composable` で、呼び出し元の composition の中で呼ばれる (`DateCalendarDialog.kt:334`・`:363`)。`toDatePickerColors()` の `@OptIn(ExperimentalMaterial3Api::class)` は、元の private 関数が受けていた opt-in と同じ範囲

## 指摘事項

### 🟡 Minor Android の「複数選択」の PickerCell のテストが、単一選択の Cell で動いている

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheetTest.kt:659`、`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheetTest.kt:638`

**問題点**:
- テスト用の `multiColorCell()` (`:659`) は、KDoc で「複数選択の PickerCell（確定ボタンを持つ）」と書いているが、`selectionMode` を渡していない。`PickerCell.selectionMode` の既定は `PickerSelectionMode.Single` (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerCell.kt:44`) で、単一選択の選択面では確定ボタンが `View.GONE` になる (`PickerSelectionSheet.kt:282`、`SheetChrome.kt:247`)
- そのため、`multiColorCell()` を使う 6 件 (`:677`〜`:769`) は、表示されていない確定ボタンの塗りと字を見ている。修正の範囲で確定の塗りの表明を移した `:638` も、`selectionMode` を渡さない単一選択の Cell で、表示されない確定ボタンを見ている
- 色は `PickerSheetStyle.from` が選択のモードに関係なく決めて (`PickerCellViewHolder.kt:72`)、`SheetHeaderView` が表示の有無に関係なく付けるので、今の実装では観測値は同じになる。Scenario「指定した 3 項目がシート型の各部位に効く」「3 項目を指定しないシート型は変更前と同じ色になる」の複数選択の GIVEN は、本当に `Multiple` で開く `DSLPickerSheetColorTest.kt:241` が取消・確定の塗り・確定の字を受け持っているので、Scenario の欠落にはならない。ただし、モードによって確定ボタンの色の付け方が分かれる変更が将来入ると、このファイルの 7 件は複数選択の退行を検出できない
- 変更の全体の範囲 (`d51ec52`) で入ったもので、前回のレビューは見落としていた。修正の範囲 (`:638` への移動) は同じ形を広げた

**推奨修正**: `multiColorCell()` に `selectionMode = PickerSelectionMode.Multiple` を足す。`:638` の Cell にも同じ指定を足すか、確定の塗りの表明を `multiColorCell()` を使うテストへ移す。足したあとに、確定ボタンが `View.VISIBLE` であることを 1 か所で表明すると、取り違えを検出できる。

### 🔵 Suggestion 開いたままのカレンダーのテストの表明は、構造上必ず成り立つ

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeAppearanceResolutionTest.kt:730`

**問題点**:
- `assertEquals(colorB, dialog.colors.actionText)` は、提示した `dialog` の参照を持ち続けて、変更できない data class の `val` を読んでいる。この表明は、実装がどう変わっても落ちない
- 退行の形として考えられるのは、Theme の適用で選択面を閉じて新しい色で出し直す実装と、Compose が Theme を直接読む実装の 2 つ。この表明はどちらも検出しない (L-001 の「トートロジーではないか」の観点)
- 後半の表明 (届いた Theme から組み立て直した色ロールが新しい色になる) は、Theme が届いたことの確認として意味がある。Scenario の対象が変更前からの挙動で退行の危険が小さいことは前回と同じなので、Suggestion にとどめる

**推奨修正**: Theme が届いたあとに `assertSame(dialog, ShadowDialog.getLatestDialog())` と `assertTrue(dialog.isShowing)` を足すと、出し直す形の退行を検出できる。Compose が読む値まで見るなら、`evaluateInComposition` と同じ方法で、提示中の `dialog.colors` から組み立てた `toActionButtonColors().contentColor` を見る形もある。

## アクションプラン

1. (Minor、優先度は低い) `PickerSelectionSheetTest` の `multiColorCell()` と `:638` の Cell を、本当に複数選択の Cell にする
2. (Suggestion) 開いたままのカレンダーのテストに、同じ選択面が表示されたままであることの表明を足す
3. オーナーの最終確認 (`ui/brief.md`「照合の結果」の末尾) を経て蒸留へ進む
