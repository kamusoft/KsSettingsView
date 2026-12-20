# レビュー結果: picker-sheet-text-color (003 回目)

**日付**: 2026-12-20
**判定**: APPROVED

## サマリー

修正の範囲 `abfd9ca..c496d49` で、`review-002.md` と `second-opinion-code-002.md` の「突き合わせ結果」で直すことになった 3 点 (Minor 2 件、Suggestion 1 件) は、どれも解消した。修正で新しく入った問題 (表明の取りこぼし、テストの前提の誤り、doc と事実の食い違い) は見つからなかった。テストの手順の重複を 1 件、Suggestion として挙げる。判定は APPROVED とする。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always) — 修正の範囲で足した KDoc・行コメントと、Android の `Theme` と MAUI の `PickerAccentTextColor` の公開 doc を照合した。`python3 scripts/comment-policy-lint.py --advisory --paths <修正の範囲のソース 4 本>` は禁止 0 件、要確認 4 件。4 件 (`ThemeAppearanceResolutionTest.kt:848`、`SettingsView.cs:72`・`:136`・`:904`) は、どれも修正の範囲の外にある既存の行。足した 2 つの公開 doc の文に内部用語は無い
- `kasane/handbook/cross/test-execution.md` (テストを実行したため。Android の Robolectric のテストを直したため) — 「カレンダーの選択面を提示した後に looper を空にしない」に照らした。開き直しのテストは、提示後に `idle()` を呼ばず、Theme が届くのを `awaitMainLooperCondition` で待ち、行の bind し直しは `idle()` を含む `layout()` の代わりに measure / layout を直接呼んで起こしている。テストの終わりに選択面を開いたままにしないよう、`reopened.cancel()` で閉じている (開いたままでも共通の片付けが閉じる)
- `kasane/handbook/cross/bridge-doc-comments.md` — 修正の範囲は Bridge のソースを触らないため対象外。Bridge の `pickerAccentTextColor` (`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeTheme.kt:148`、`ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:117`) と `ios/Sources/` の doc に「今年」の説明が無いことを検索で確認した。そのため、Bridge と iOS に同じ追記は要らない
- `kasane/handbook/maui/integration-host-verification.md` — MAUI の変更は doc コメントだけで、Binding と facade の振る舞いは変わらないため照合しない
- lessons: `kasane/lessons/code-review.md` (L-001)、`kasane/lessons/process.md` (L-003・L-005・L-006・L-009・L-010)、`kasane/lessons/rejected.md`

ロードしたスキル: ksn-review (パッケージの指定どおり。追加のスキルなし)
相手の拠り所: 節なし (M 級)

## 前回の指摘の解消の状況

| # | 前回の指摘 | 重大度 | 状況 | 根拠 |
|---|---|---|---|---|
| 1 | `PickerSelectionSheetTest` の複数選択のテストが単一選択の Cell で動いている | Minor | 解消 | `multiColorCell()` (`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheetTest.kt:660`) と `:638` のテストの Cell に `selectionMode = PickerSelectionMode.Multiple` を足した。`items` は `PickerItem` の一覧に直してある。`:691` で `View.VISIBLE` を 1 か所で表明していて、`multiColorCell()` が単一選択に戻ると落ちる。単一選択の側 (確定ボタンが `View.GONE`、選択の印が強調色) は `:776` が引き続き見ている。`multiColorCell()` を使う 6 件は、どれも表示されている確定ボタンの塗りと字を見るようになった |
| 2 | 「今年」が選択中の年でもあるときの字の色が、Android の `Theme` と MAUI の公開 doc に無い | Minor | 解消 | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt:96`、`maui/KsSettingsView.Maui/SettingsView.cs:960`。記述は事実と一致する。年の一覧の選択中の年の字は `selectedYearContentColor = onAccent` (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:506`) で、`onAccent` は `ColorRoles.contrastingBlackOrWhite(accentSurface)` (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerDialogColors.kt:38`) なので、「アクセントの色の塗りの上の黒か白」と合う。選択中の年が勝つことは、deviation.md の該当の行と `ui/verification/android-calendar-states-light.png` で合意済み。MAUI の文は「Android のカレンダーの年の一覧で」と platform を限っているので、iOS の利用者が誤読することもない |
| 3 | Android のカレンダー型の Theme 更新のテストの検出力が弱い | Suggestion | 解消 | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeAppearanceResolutionTest.kt:734`・`:735` で、Theme が届いたあとも同じ選択面が表示されたままであること (`assertSame`・`isShowing`) を表明している。選択面を閉じて出し直す形の退行は、ここで検出できる。`:750`〜`:752` は、閉じて行をタップし直した選択面が別のインスタンスであること (`assertNotSame`) と、その `colors.actionText` が新しい色であることを表明している。`assertNotSame` があるので、後半の表明が古いインスタンスを読んで通ってしまうことはない。依頼元は、`DatePickerCellViewHolder` が最初に開いたときの色を使い回すように壊すと `:752` で落ちることを確認している (L-001 の実測)。前回のレビューで足した、組み立て直した色ロールを直接見る表明は、開き直しの表明に置き換わった。開き直しの表明のほうが、行の bind からの経路まで含めて見ているので、検出力は落ちていない |

## 確認した観点

**仕様充足**
- [x] Requirement / Scenario を満たしているか — 修正の範囲は本体の振る舞いを変えない (doc の追記とテストだけ)。全体の対応は `verify-002.md` で VALID のまま
- [x] tasks.md に虚偽のチェックが無いか — 修正の範囲で tasks.md は変わっていない
- [x] 足場が書き換えられていないか — 修正の範囲で proposal・specs・tasks・`ui/` は変わっていない (`git diff --stat abfd9ca..c496d49`)
- [x] deviation.md に無い仕様の逸脱が無いか — 無い。修正の範囲で触ったソースは、どれも change の本務で触っているファイル (L-009 の事後判定の対象になる名指し外のファイルは無い)
- [x] L-003 (画面の証跡) — 修正の範囲は画面に見える変更を含まない。doc の追記の根拠になる画像 `ui/verification/android-calendar-states-light.png` は実在する (`review-002.md` で照合済み)

**テスト**
- [x] 全テストが成功しているか — このレビューで MAUI の `dotnet test maui/KsSettingsView.Maui.Tests` を実行し、633 / 633 件成功した。Android (`./gradlew` は禁止) は依頼元の実行結果 (debug / release 1659 / 1659 件、失敗 0) を採った。iOS は `abfd9ca` から変更が無い
- [x] 表明の取りこぼしが無いか — 前回のレビューで足した、組み立て直した色ロールの表明の削除は、上の表の 3 に書いたとおり取りこぼしにならない。`PickerSelectionSheetTest` の 6 件と `:638` の表明は、モードを変えたあとも同じ項目を見ている
- [x] テストの前提に誤りが無いか — `:691` の前提の表明と、`ThemeAppearanceResolutionTest` の `:739` (`assertFalse(dialog.isShowing)`) は、どちらも次の表明の前提を確認している。行の bind し直しを measure / layout で起こすことのコメント (`:740`) は、Theme の適用が `notifyItemRangeChanged(0, mainCount, PAYLOAD_THEME)` (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:1227`) で通知するだけであることと合う
- [x] 足したテストが既存のテストと重ならないか — 重ならない。カレンダー型を開き直したときの色を見る既存のテストは無い (同じファイルの `:681` はシート型の選択面を見ている)
- [x] handbook のテストの規約に従っているか — 従っている (上の「照合した規約」の test-execution.md)
- 修正の範囲の外の観察 (指摘にしない): `PickerSelectionSheetTest.kt:621` (`確定ボタンの文字色は Theme の backgroundColor で描画される`) も、`selectionMode` を渡さない単一選択の Cell で、表示されない確定ボタンの字を見ている。このテストは change より前 (2026-08-30) からある。複数選択で確定の字が `backgroundColor` に倒れることは `:710`・`:726` が表示されている確定ボタンで見ているので、検出力の欠けにはならない

**設計品質**
- [x] accepted ADR・handbook に反していないか — 反していない
- [x] オーバーエンジニアリング — 無い。追加は表明 4 つと小さな補助関数 `tapCalendarRow` だけ
- [x] コメントが単独で理解できるか — できる。テストの KDoc (`:708`〜`:715`) が、提示後にキューを流さない理由と、measure / layout を直接呼ぶ理由をファイルの中で説明している
- [x] 公開 doc コメント — 2 つの追記は利用者の言葉だけで書かれている
- [x] 入力検証・認証認可・機密情報 — 該当しない
- [x] 汎用品質 — 下の Suggestion 1 件のほかに問題は無い

## 指摘事項

### 🔵 Suggestion 開き直しの前の measure / layout が、既存の補助関数 `layout()` の本体の写しになっている

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeAppearanceResolutionTest.kt:742`

**問題点**: `:742`〜`:748` の 7 行は、同じファイルの `layout()` (`:109`) から最後の `idle()` を除いた部分と同じ。`idle()` を避ける理由は KDoc に書かれていて妥当だが、測る高さの決め方などを `layout()` だけ直すと、2 か所の手順が食い違う。

**推奨修正**: `idle()` を含まない `measureAndLayout(view)` を切り出し、`layout()` はそれを呼んでから `idle()` する形にすると、写しが無くなる。任意の修正で、直さなくても判定は変わらない。

## アクションプラン

1. (Suggestion、任意) `ThemeAppearanceResolutionTest` の measure / layout の手順を補助関数にまとめる
2. オーナーの最終確認 (`ui/brief.md`「照合の結果」の末尾) を経て蒸留へ進む
