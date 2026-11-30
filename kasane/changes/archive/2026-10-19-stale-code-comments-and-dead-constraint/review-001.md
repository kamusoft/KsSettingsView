# レビュー結果: stale-code-comments-and-dead-constraint (001 回目)

**日付**: 2026-10-18
**判定**: APPROVED

## サマリー
exploration.md の決定事項 (オーナー決定 2026-10-18、選択肢 A) にある 3 ファイルの直しが、指定どおりの範囲と趣旨で入っている。コメント 2 か所の書き換えはコード・テスト・concepts の記述と一致し、削除した `stackHMinHeightConstraint` はリポジトリのどこからも参照されていない。iOS / Android の全件テストと Swift 6 言語モードの一時ビルドはいずれも通過した。指摘は文面の読みやすさについての Suggestion 2 件だけ。

## 照合した規約
- ソースコメント規約 (always)
- テスト実行規約 (テストを実行するとき・テスト結果を報告するとき)
- iOS source の Swift 6 言語モード適合確認 (`ios/Sources/` を触る変更の完了判定をするとき)

ロードしたスキル: kotlin-impl-skill (android の .kt。iOS の .swift は code-review の用途キーが空で追加スキルなし)

## 確認した観点
- 仕様充足 (S 級の合意スコープ): 決定事項の 3 項目がそれぞれ実装されている
  1. `ios/Sources/KsSettingsViewUI/ButtonCellView.swift:54-56` の括弧書きが「`valueText` がある行では title はコンテンツ幅、余りは value label が吸うので、alignment が見えるのは `valueText` の無い行に限る (core/ADR-0026)」の趣旨になっている。実装 (`ios/Sources/KsSettingsViewUI/CellBaseLayout.swift:143-147` で value label が残り幅を吸う)・テスト (`ios/Tests/KsSettingsViewUITests/CellRowWidthAllocationTests.swift:8-9` と `:49` の「title はコンテンツ幅を保つ」)・concepts (`kasane/concepts/core/cells/basic-cells.md` の titleAlignment の段落) と食い違いがない
  2. `ios/Sources/KsSettingsViewUI/KsListCellBase.swift` から private プロパティとそのコメントの 3 行が消えている。`stackHMinHeightConstraint` / `applyMinHeight` を ios/・android/・maui/ で検索して 0 件。最小行高は `KsCellViewSupport.applyEffectiveHeight` の経路で守られていることを exploration.md の調査が示し、既存テストで担保されている
  3. `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt:29-30` (`KsWheelStyle`) と `:75-77` (`KsWheelView`) が現在形になり、「将来〜展開する前提」は消えている。`KsWheelView(` の呼び出し元は `NumberSelectionSheet.kt`・`DateSelectionSheet.kt`・`TimeSelectionSheet.kt` で記述と一致する。引用した android/ADR-0007・0009・0018 はいずれも実在する accepted の ADR で、ADR-0018 は TimePicker の時・分ホイールを既存の自作ホイール部品系で組むと決めている
- 決定事項外の変更が無いこと: diff は上記 3 ファイルと exploration.md (調査結果と決定事項の記録) だけ。公開 API・挙動の変更なし
- tasks.md の虚偽チェック / 足場の書き換え / deviation: S 級で tasks.md・proposal・specs は無い。deviation.md も無く、記録の要る乖離・付随修正も見当たらない
- 長命層の申し送り: concepts (`number-picker-selection-surface.md`・`basic-cells.md`) は既に現状どおりで、「蒸留時に反映」の行が要る書き換えは無い
- テスト: 自分で全件を回して確認した (下の「実行した検証」)。コメントと未使用 private プロパティの削除だけなので、新しいテストは要らない
- ADR / handbook 適合: ソースコメント規約を節ごとに照合した。許容参照 (ADR ID はドメイン付き `core/ADR-0026`・`android/ADR-NNNN` の形)、禁止参照 (作業文書のパス・ローカル通番なし)、禁止する記述類型 (「将来」の履歴的な記述が消えて現在形になった)、公開 doc コメント (`ButtonCellView`・`KsWheelStyle`・`KsWheelView` はいずれも internal なので、ADR ID を書いてよい)。`scripts/comment-policy-lint.py` は禁止 0 件で、`--advisory` でも対象の 3 ファイルは出ない
- コメントの自己完結性: 書き換えた 2 か所は、ファイル単体で読んで意味が通る
- オーバーエンジニアリング・入力検証・機密情報・リソースリーク: 該当なし (コメントと未使用宣言の削除のみ)
- kotlin-impl-skill の観点 (KDoc の衛生): internal な宣言の KDoc で、内容は実装と一致する。コードの変更は無い
- lessons/code-review.md: 重点観点 L-001 (アサーションの検出力の争点) はこの change に当たらない。「指摘しないこと」は未登録

### 実行した検証
- iOS: `xcodebuild test -scheme KsSettingsView` (Simulator、`-collect-test-diagnostics never`) をバンドル集計行で合算して 1201 tests / 0 failures、`** TEST SUCCEEDED **`
- iOS Swift 6 言語モード: 作業用ディレクトリに `ios/` を写し、`Package.swift` に `swiftLanguageVersions: [.version("6")]` を足して `xcodebuild build`。`-swift-version 6` で build されたことをログで確かめ、error 0 件・`** BUILD SUCCEEDED **`。リポジトリの `ios/Package.swift` には触れていない
- Android: `./gradlew test --rerun-tasks` (debug / release) を `build/test-results/test*UnitTest/TEST-*.xml` で合算して 3188 tests / 0 failures / 0 errors、`BUILD SUCCESSFUL`

## 指摘事項

### [🔵 Suggestion] KsWheelView の KDoc で、理由だけの文が主文から切り離されている
**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsWheelView.kt:75-77`
**問題点**: 「汎用部品として候補の件数と…関知しない。」の次の文が「NumberPicker の単独ホイール・…・TimePicker の時・分ホイール（android/ADR-0018）で共有する汎用部品のため（android/ADR-0007）。」となっていて、「〜のため」で終わる理由の部分だけが独立した文になっている。前の文と「汎用部品」の語も重なり、何の理由なのかを読み手が前の文へ戻って補う必要がある。意味は取れるので実害は小さい。
**推奨修正**: 理由を前の文に戻す。例:「NumberPicker の単独ホイール・DatePicker の3連ホイール（android/ADR-0009）・TimePicker の時・分ホイール（android/ADR-0018）で共有する汎用部品のため、候補の件数と「index → 表示文字列」の関数だけを受け取り、値の型やフォーマット規則は関知しない（android/ADR-0007）。」

### [🔵 Suggestion] KsListCellBase の優先度コメントにも「titleLabel は残り領域を吸う」という一般化が残る (決定事項の範囲外。記録だけ)
**該当箇所**: `ios/Sources/KsSettingsViewUI/KsListCellBase.swift:163-164`
**問題点**: Hugging / CCR 優先度の説明が `titleLabel` を「Hugging=低（残り領域を吸って広がる）」とまとめている。行内 trailing の無い行では title が主行の全幅を使うので誤りではないが、`valueText` がある行で余りを吸うのは value label の側 (core/ADR-0026、今回直した `ButtonCellView.swift` のコメントと同じ論点) で、この 1 行だけを読むと今回直した誤解をもう一度招きうる。決定事項は ButtonCellView の括弧書きに限っているので、この change で直さないことは違反ではない。
**推奨修正**: この change では直さない。気になるなら、今後このファイルに触れる変更か簡易起票で「行内 trailing が無い行では title が主行の全幅を使い、ある行では value label が残り幅を吸う (core/ADR-0026)」の趣旨に書き足す。

## アクションプラン
1. (任意) Suggestion 1 の文のつなぎを直す。コメントだけの直しなので、直した後に要るのは comment-policy-lint の確認くらい
2. (任意・範囲外) Suggestion 2 を簡易起票するかどうかをオーナーが判断する
