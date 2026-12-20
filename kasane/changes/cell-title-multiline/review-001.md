# レビュー結果: cell-title-multiline (001 回目)

**日付**: 2026-12-20
**判定**: CHANGES_REQUESTED

レビューの範囲: `d0ae26f..0b5a6d5`

## サマリー

幅の分け方・折り返し・高さの追随は両 OS とも仕様どおりで、全テストが通り、実装を壊すとテストが落ちることも実測できた。ただし iOS で `cellTitleWrapRatio` に NaN を渡すと、SwiftUI の Store 方式で画面の更新が無限に続き、画面が固まる経路がある。公開の説明は「NaN は未指定として扱う」と約束しているので、直してから通したい。直す範囲は `Theme` の `==` の 1 行で、写しの中で有効なことを確認した。

## 照合した規約

- cross: comment-policy (always)、bridge-doc-comments、test-execution、public-identifiers、diagnostic-message-language (該当する文字列の追加なし)
- ios: swift6-language-mode-check
- maui: integration-host-verification
- 決定: core/ADR-0026、core/ADR-0039 (proposed)、android/ADR-0002、android/ADR-0004
- 概念: `kasane/concepts/core/styling/cell-row-layout.md`
- 教訓: `kasane/lessons/code-review.md` の L-001 (壊して落ちることの実測)

ロードしたスキル: ksn-review、ksn-verify、maui-native-binding-skill、dotnet-test-skill
相手の拠り所: 節なし (M 級)

## 確認した観点

### テストの実行 (リポジトリの写しで、このレビューが実行した結果)

| 対象 | 結果 |
|---|---|
| iOS (iPhone 17 / iOS 27.0、全件) | 1307 tests / 0 failures (UI 884・SwiftUI 134・Core 88・Bridge 194・TestSupport 7) |
| Android (全件) | debug 1699 / release 1699、失敗 0、スキップ 0 |
| Android lint | BUILD SUCCESSFUL |
| MAUI (`net10.0`) | 643 tests / 0 failures |
| Swift 6 言語モードのビルド | error 0 件 |
| コメント規約の機械検査 | 禁止 0 件。Bridge の要確認 0 件 |

iOS 27.0 以外の OS と、MAUI の `net10.0-ios` / `net10.0-android` のビルドは実行していない (`tasks.md` の 6.1 の記録による)。

### 壊して落ちるかの実測

`TitleWrappingTests` / `TitleWrappingTest` は、次のどの変更でも落ちた。

- iOS: 測り直しの要求を外す / `layoutSubviews` で幅を決めない / アクセサリの整列矩形を見ない / 並ぶ行の余りの付け先を変える / 再利用で戻さない / 指定を外しても幅の制約を残す
- Android: `forceLayout` を外す / 測った後に幅を戻さない / 揃え方を戻さない / 中央揃えをしない / 空文字を値ありとして扱う / ボタンスタイルに当てない / 1 行の設定へ戻さない

### 足して確認した条件 (問題なし)

- iOS: Modern の箱の余白 3 通りとセーフエリア 4 通りの組み合わせ、幅とセーフエリアを同時に変える往復。どの行も全文が描かれ、折り返しを測った幅と実際の幅が一致した
- iOS: 固定の高さで icon・description・値・入力欄を持つ行。文字の枠は行の中に収まる
- iOS: UI のテストと足した条件のログに、制約の競合の警告は 0 件
- Android: title と値の書体の大きさが違う行 (16 と 30、30 と 16、16 と 60)。余計な高さは出ない

### そのほか

- 仕様充足: Scenario の対応は `verify-001.md`。足場 (proposal・specs・モック) の書き換えなし。`[付随修正]` の行なし
- テスト: 既存の `CellRowWidthAllocationTests` / `CellRowWidthAllocationTest` は変更なしで通る。待機は条件ベースで、規約に合う
- 設計: core/ADR-0026 の配分は比率が未指定の行で維持されている。分け方は両 OS で同じ規則・同じ期待値の表
- 互換: `Theme` の追加は既定が未指定で、ソース互換を保つ。Android の `isSingleLine` の読み取りは API 29 以上が要るが、`minSdk` は 29
- 画面: `ui/verification/` の画像を承認済みのモックと見比べ、分け方・縦のそろえ方・省略の有無に食い違いなし

## 指摘事項

### 🟠 Major iOS で比率に NaN を渡すと、SwiftUI の Store 方式で画面が固まる

**該当箇所**: `ios/Sources/KsSettingsViewUI/Theme.swift:301` (発生する経路は `ios/Sources/KsSettingsViewSwiftUI/KsSettingsView.swift:290`、`ios/Sources/KsSettingsViewUI/SettingsRootStore.swift:341`)

**問題点**: `==` が `Double?` をそのまま比べるため、NaN を持つ `Theme` は自分自身とも等しくない。`updateUIViewController` の「`store.theme != theme` なら適用」と `applyTheme` の「同値なら何もしない」がどちらも効かず、次の循環が止まらない。

1. 画面の更新のたびに `store.applyTheme` が呼ばれ、`@Published` の `theme` が通知を出す
2. `store` を `@ObservedObject` で監視する親の View が、もう一度評価される
3. 1 へ戻る

実測 (親が `@ObservedObject` で `store` を監視し、`KsSettingsView(store:).theme(_:)` を置く画面):

| 比率 | body の評価回数 |
|---|---|
| 0.7 / ∞ | 2 回 |
| NaN | 打ち切りの上限 (3000 回) に達した。上限なしでは、1 秒の待ちが約 3 分たっても戻らなかった |

親が `store` を監視しない画面と DSL 方式では、循環は起きない。DSL 方式も、比較が毎回不一致になるので `Theme` は評価のたびに当て直される。Android と MAUI は、NaN どうしを等しいとみなす比較なので対象外。

`cellIconSize` に NaN を渡したときも同じ循環になり、仕組みはこの change の前からある。この項目で直すべきと考えるのは、公開の説明 (`Theme.swift:140`) と仕様が「NaN は未指定として扱う」と明記した入力で起きるため。

**推奨修正**: `cellTitleWrapRatio` の比較で、両方が NaN のときは等しいとみなす。保持する値は変えないので、「渡された値をそのまま保持する」と「この項目だけが違う `Theme` は等しくない」の両方を保てる。写しの中でこの形に直すと、NaN でも評価は 2 回で止まり、`EffectiveStyleResolutionTests` も通った。テストは、NaN を持つ 2 つの `Theme` が等しいことの確認を 1 件足せばよい。ほかの数値の項目 (`cellIconSize` など) をまとめて直すかは、別に判断してよい。

### 🟡 Minor 画素の比較 (5.3) と MAUI の画面の確認 (5.4) の結果が、どこにも書かれていない

**該当箇所**: `tasks.md:50`、`ui/brief.md:37`

**問題点**: 5.3 はチェック済みだが、比べた画面・端末・違いの件数の記録が `tasks.md`・`ui/brief.md`・コミットのどこにもなく、結果を後から確認できない。proposal の「比率を指定しないアプリの見た目は変わらない」は、この比較を根拠にしている。5.4 は画像 (`ui/verification/maui-*.png`) だけがあり、`ui/brief.md` に説明がない。

**推奨修正**: `ui/brief.md` に、5.3 で比べた画面と端末と結果、5.4 の画像の対応と確認した内容を数行で足す。

### 🔵 Suggestion `ButtonCellView` のコメントが、比率を指定した行に合わない

**該当箇所**: `ios/Sources/KsSettingsViewUI/ButtonCellView.swift:55`

**問題点**: 「`valueText` がある行では title はコンテンツ幅に留まり、alignment が視覚に出るのは `valueText` の無い行に限る」とある。比率を指定して title が折り返した行では、`valueText` があっても各行が `titleAlignment` にそろうため、揃え方が見える。

**推奨修正**: 比率を指定しないときの説明であることを添え、折り返した行では各行に効くことを足す。

## アクションプラン

1. `Theme` の `==` で NaN どうしを等しくし、テストを 1 件足す (Major)
2. 5.3 と 5.4 の結果を `ui/brief.md` に書く (Minor)
3. `ButtonCellView` のコメントを合わせる (Suggestion)
