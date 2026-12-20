# レビュー結果: picker-sheet-text-color (001 回目)

**日付**: 2026-12-20
**判定**: CHANGES_REQUESTED

## サマリー

対象は `848a066..d51ec52` (tasks の 0〜4)。3 項目 (iOS は 2 項目) の追加・解決順・Bridge と MAUI への輸送は、デルタスペックと deviation.md の記録どおりに実装されている。3 項目を指定しないときの色が変更前と同じに解決されることは、両 OS の全形式で確認できた。iOS の完了の描き分けの具体化 (`UIDesignRequiresCompatibility`) も、記録済みの deviation の範囲に収まっている。

ただし Android のカレンダー型には、Scenario「今年が選択中の年でもあるときは選択中の年の字で描かれる」に対応するテストが無い。tasks 1.5 はこの項目を含めて完了になっている。あわせて、操作行と「今年」に新しく付けた色の配線を固定するテストも無い。この 2 点を Major として差し戻す。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always) — 追加・変更したコメントと公開 doc コメントを照合
- `kasane/handbook/cross/bridge-doc-comments.md` (Bridge の doc コメントを追加したため) — `comment-policy-lint.py --advisory --paths android/kssettingsview-bridge/src/main ios/Sources/KsSettingsViewBridge` で要確認が 0 件。新しい doc に ADR ID は無い
- `kasane/handbook/cross/test-execution.md` (テストを実行したため) — iOS は `ios/` で `xcodebuild test -scheme KsSettingsView` を実行し、件数はバンドル集計行を合算した
- `kasane/handbook/ios/swift6-language-mode-check.md` (`ios/Sources/` を触る変更のため) — 作業ツリーを書き換えずに確認するため、`ios/Package.swift` は編集しなかった。代わりに `xcodebuild build ... SWIFT_VERSION=6` で全ターゲットを `-swift-version 6` でビルドし、error は 0 件、BUILD SUCCEEDED だった
- `kasane/handbook/maui/integration-host-verification.md` は tasks 5.2 の担当範囲なので、このレビューでは照合しない
- 決定: core/ADR-0009 (スタイルは UI 層に置き、Native 型で表現する)、core/ADR-0030・core/ADR-0031 (未指定色は描画時に解決し、明示色は外観で置き換えない)、maui/ADR-0004 (MAUI 慣例型で公開し、platform 固有の項目は接頭辞付きの nullable にする)
- lessons: `kasane/lessons/code-review.md` (L-001)、`kasane/lessons/process.md` (L-003・L-005・L-006・L-007・L-009・L-010)、`kasane/lessons/rejected.md`

ロードしたスキル: ksn-review、ksn-verify (パッケージの指定どおり。`skills.code-review` は空)
相手の拠り所: 節なし (M 級)

## 確認した観点

**仕様充足**
- [x] デルタスペックの Requirement / Scenario を満たしているか — 下の指摘 1 を除いて満たしている。対応表は `verify-001.md`
- [x] tasks.md に虚偽のチェックが無いか — 1.5 の「今年」の項目が該当する (指摘 1)。5.1・5.2 は未チェックで実態と一致している
- [x] 足場が実装中に書き換えられていないか — `848a066..d51ec52` で変わった足場は `tasks.md` のチェックボックス (`[ ]` → `[x]`) だけ。proposal・specs・`ui/brief.md` は変わっていない
- [x] deviation.md に無い仕様の逸脱が無いか — 見つからなかった
- [x] `[付随修正]` 4 行が同梱条件に収まっているか — どれも本務で触るファイルか同じ能力の中の doc コメント・テストで、公開 API の形は変えていない。`KsWheelViewTest.kt` の修正は `selectedTextColor` を帯の色と別の値にして取り違えを検出できるようにしたもので、テストで担保されている
- [x] `[具体化]` (`Theme.drawsFilledConfirmButton`) は、依頼元が決定事項の範囲内の具体化として指示したものとして扱った。判定の分岐 (iOS 25 以前・26 で設定あり/なし・27 以降・Info.plist の真偽値と文字列) は `PickerSelectionScreenTests.swift` の 8 件で固定されている

**テスト**
- [x] 全テストが成功しているか — iOS 27.0 (`ksn-kssettingsview-pickertext-27-0`) はこのレビューで全件を実行し、1268 件中 失敗 0 件 (UI 848・TestSupport 7・SwiftUI 133・Core 88・Bridge 192)。MAUI の `dotnet test` も実行し、633 件中 失敗 0 件。Android (`./gradlew` は禁止) と iOS 18.6 / 26.0 は依頼元の実行結果 (失敗 0) を採った。18.6 と 26.0 の Simulator は依頼元が tasks 5 で起動中だったため、テストの実行で画面を乱さないように使わなかった
- [x] Scenario に対応するテストがあるか — Android のカレンダー型の 1 件が欠けている (指摘 1)
- [x] テストの手抜きが無いか — 言い訳コメントによる実質的なスキップは無い。iOS のテストは `Theme.drawsFilledConfirmButton` で期待値を分けていて、18.6 と 26.0/27.0 の両方で走らせて初めて両方の分岐が実行される。依頼元の 18.6 の実行がその前提になっている
- [x] 足したテストが diff の外の既存テストと同じ振る舞いを確かめ直していないか — いくつか重複がある (指摘 2)。この change で変わった振る舞いの旧い表明 (`KsWheelViewTest` の選択中の行の色が帯の色と同じこと) は直されている
- [x] handbook のテストの規約に従っているか — Robolectric・XCTest・NUnit の既存の置き場に足していて、change ごとのファイル・クラスは作っていない

**設計品質**
- [x] accepted ADR・handbook に反していないか — core/ADR-0009・0030・0031、maui/ADR-0004 と矛盾しない。MAUI の Android 専用の項目は `AndroidPickerConfirmButtonTextColor` と接頭辞付きで、iOS の Gateway と Binding には載せていない (`maui/KsSettingsView.Maui/Platforms/iOS/KsBridgeGateway.cs:529`、`maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs:1060`)
- [x] ADR に合わせるために複雑になっていないか — なっていない
- [x] オーバーエンジニアリング — `PickerSheetStyle` は部位ごとの色を持つが (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheet.kt:53`)、`androidButtonColor` の差し替えを取消の字と確定の塗りに限るのに必要な分だけで、過剰ではない
- [x] コメントが単独で理解できるか — できる。作業文書への参照・履歴の記述・デルタスペックのキーワードは見つからなかった。`comment-policy-lint.py` の禁止は 0 件
- [x] 公開 doc コメントに内部用語が無いか — 無い。ただし MAUI の doc に、Native の doc にある iOS 26 の互換設定の扱いが無い (指摘 3)
- [x] 入力検証・認証認可・機密情報 — 該当しない
- [x] 汎用品質 — 3 項目を指定しないときの描画が変更前と同じになることを、実装でも確認した。Android では、取消の字・確定の塗り・確定の字 (`Theme.backgroundColor`)・「今日」・ホイールの選択中の行・カレンダーの操作の字と減光 (`disabledActionText` は `actionText == accent` のとき `disabledAccent` と一致する)・「今年」がアクセントの色に倒れる。iOS では、ツールバーにボタンごとの tint を付けず、カレンダーの今日にも tint を付けない。Theme の適用で表示中の全行を組み直す既存の経路 (`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift:467`) により、閉じているホイールのツールバーは次に開くときに新しい値になる。`Theme` を全項目で組み直す補助 (項目を落とす経路) は iOS・Android とも無い

**画面での照合 (L-003)**
- tasks 5 (5.1 画面での照合、5.2 MAUI の検証ホスト) は依頼元が並行して進めていて、まだ終わっていない。パッケージの指示どおり、これだけを理由に差し戻さない。L-003 の証跡の条件は 5 の完了で満たす扱いとし、蒸留前に `ui/verification/` と brief.md の照合結果を確認すること

## 指摘事項

### 🟠 Major Android のカレンダー型で「今年」と操作行の色の配線にテストが無く、tasks 1.5 の 1 項目が未実装のまま完了になっている

**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:362`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:449`、`tasks.md:21`、`specs/settings-view-android-ui/spec.md:62`

**問題点**:
- Scenario「今年が選択中の年でもあるときは選択中の年の字で描かれる」に対応するテストが無い。tasks 1.5 の「「今年」が選択中の年でもあるときに選択中の年の字の色で描かれること」も、テストが無いままチェックされている。テストのコードには「今年」「currentYear」「selectedYear」を扱う表明が 1 つも無い (検索して確認した)
- Android のカレンダー型のテストは、色の束 `PickerDialogColors` の `actionText` / `disabledActionText` の値だけを見ている (`DateCalendarDialogTest`・`PickerDialogColorRolesTest`・`DateCalendarRecreationTest`)。この change が新しく足した配線は次の 2 つで、どちらもどのテストからも観測されない
  - `ActionRow()` の `contentColor = colors.actionText` / `disabledContentColor = colors.disabledActionText`
  - `datePickerColors()` の `currentYearContentColor = actionText`
- そのため、配線をアクセントの色に戻すような退行が入っても全件のテストが通る。テストのディレクトリに `ActionRow` `textButtonColors` `yearContentColor` `DatePickerColors` を参照する箇所が無く、画面のスクリーンショットテストの仕組み (roborazzi・paparazzi・captureToImage) も無いことを検索で確認したので、ミューテーションを入れて実測しなくてもこの結論は変わらない (L-001 の実測は Gradle を使えないため行っていない)
- 「今年が選択中の年でもあるとき」の描画は、Material3 が選択中の年の字の色を「今年」の字の色より優先することに頼っている。その前提が成り立つことをこの change の中で一度も観測していない

**推奨修正**:
- `datePickerColors()` と、操作行のボタンの色 (`ButtonDefaults.textButtonColors(...)` の結果) を internal で取り出せる形にする。`@VisibleForTesting` を付けた internal 関数への切り出しなど
- 既存の `createComposeRule` (`testImplementation("androidx.compose.ui:ui-test-junit4")`) で、次を表明するテストを `DateCalendarDialogTest` に足す
  - `currentYearContentColor == actionText`、`selectedYearContentColor == onAccent`、`selectedYearContainerColor == accent`
  - 操作行のボタンの `contentColor == actionText`、`disabledContentColor == disabledActionText`
- 選択中の年の字が「今年」の字より優先されることを単体テストで観測できないなら、5.1 の撮影に年の一覧の 2 つの状態 (今年を選択している状態と、ほかの年を選択している状態) を含めて証跡にし、テストが無いことを deviation.md に記録する。tasks 1.5 の該当項目の扱いは、依頼元とオーナーが決める

### 🟡 Minor 足したテストの一部が、diff の外の既存テストと同じ振る舞いを確かめ直している

**該当箇所**:
- `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/ThemeTest.kt:103`
- `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheetTest.kt:676`
- `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateSelectionSheetTest.kt:791`
- `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateSelectionSheetTest.kt:805`
- `ios/Tests/KsSettingsViewUITests/PickerSelectionScreenTests.swift:357`

**問題点**: ksn-core の references/test-writing.md「既存のテストを使い回す」では、同じ振る舞いを確かめる既存のテストがあれば新しく書かず、足りない表明をそのテストに足すことになっている。次の 5 件がこれに当たる。

| 足したテスト | 重なる既存のテスト | 重なる表明 |
|---|---|---|
| `ThemeTest` の「選択面の 3 色は既定で未指定」 | 同じ diff で 3 項目を足した `KsSettingsViewDefaultsTest.kt:23`「引数なしの Theme は全ての色フィールドが未指定」 | 3 項目の既定 |
| `PickerSelectionSheetTest` の「3 項目を指定しない複数選択の…」 | `PickerSelectionSheetTest.kt:621`・`:638` | 確定の字が `backgroundColor`、取消と選択の印が強調色 |
| `DateSelectionSheetTest` の「3 項目を指定しない今日なしの…」 | `DateSelectionSheetTest.kt:712`・`:729` | 取消と確定の塗りが強調色 |
| `DateSelectionSheetTest` の「androidButtonColor は取消の字と確定の塗りだけを変え…」 | `DateSelectionSheetTest.kt:695` | 取消と確定の塗りが `androidButtonColor`、選択中の行が強調色 |
| `PickerSelectionScreenTests` の「2項目を指定しないと取消と完了は3段解決の強調色になる」 | `PickerSelectionScreenTests.swift:332`・`:341` | 単一選択の取消、複数選択の取消・完了が解決済みの強調色 |

**推奨修正**: 新しい表明 (確定の塗り・確定の字・「今日」・帯など) だけを既存のテストに移し、重なる新しいテストを消す。どれも件数が少なく、優先度は低い。

### 🟡 Minor MAUI の公開 doc に、iOS 26 で互換の設定を true にしたアプリの完了の扱いが書かれていない

**該当箇所**: `maui/KsSettingsView.Maui/SettingsView.cs:954`、`maui/KsSettingsView.Maui/SettingsView.cs:973`

**問題点**:
- deviation.md の `[具体化]` で、Info.plist の `UIDesignRequiresCompatibility` を true にしたアプリの iOS 26 では、完了を文字だけとして扱う (効くのは `pickerAccentTextColor`) ことになった。Native の iOS の doc (`ios/Sources/KsSettingsViewUI/Theme.swift:153`、`:163`) はこの扱いを書いている
- MAUI の `PickerConfirmButtonColor` の doc は「iOS 26 以降の PickerCell とホイールの完了 (塗りの丸) に効き」としか書いていない。`PickerAccentTextColor` の doc も、文字だけで描く確定として「iOS 25 以前の完了と iOS のカレンダー形式の完了」しか挙げていない
- MAUI のアプリも Info.plist でこの設定を使えるので、設定を true にしたアプリでは doc と挙動が食い違う

**推奨修正**: 2 つのプロパティの remarks に、Native の doc と同じ 1 文 (Info.plist の `UIDesignRequiresCompatibility` を true にしたアプリの iOS 26 では、完了は文字だけで描かれ `PickerAccentTextColor` が効く) を足す。

### 🔵 Suggestion Android のカレンダー型で、開いたままの選択面が Theme の変更で変わらないことは構造だけで担保されている

**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:199`、`specs/cell-types-input/spec.md:59`

**問題点**: Scenario「Android とモーダルで出る iOS の選択面は開いた時点の配色のまま」は、Android のシート型 (`ThemeAppearanceResolutionTest` の「開いたままの選択面は字の色の変更で描き直されず…」)、iOS の PickerCell、iOS のカレンダー型ではテストされている。Android のカレンダー型だけは、`colors` を構築時の値として持つ構造が根拠で、テストは無い。変更前からの挙動で、退行の危険は小さい。

**推奨修正**: 指摘 1 で `DateCalendarDialogTest` にテストを足すときに、開いたまま `applyTheme` で `pickerAccentTextColor` を変えても `dialog.colors.actionText` が変わらないことを 1 件足すと、Scenario の 4 つの形式がすべてテストで揃う。

## アクションプラン

1. (Major) Android のカレンダー型の `datePickerColors()` と操作行のボタンの色をテストから観測できるようにし、「今年」(選択中であるとき・ないとき) と操作行の字・減光の配線を固定するテストを `DateCalendarDialogTest` に足す。足せない部分は 5.1 の証跡と deviation.md の記録で扱いを決める
2. (Minor) MAUI の `PickerAccentTextColor` / `PickerConfirmButtonColor` の remarks に、iOS 26 で互換の設定を true にしたアプリの扱いを足す
3. (Minor) 重なるテスト 5 件の表明を既存のテストに移す
4. (Suggestion) 1 と一緒に、Android のカレンダー型を開いたまま Theme を変えたときのテストを足す
5. tasks 5 (5.1・5.2) を終え、`ui/verification/` の証跡と brief.md の照合結果を残す (L-003)。1 で証跡に頼る部分があれば、年の一覧の撮影を含める
