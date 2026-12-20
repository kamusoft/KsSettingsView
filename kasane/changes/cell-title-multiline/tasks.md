# Tasks: cell-title-multiline

`ios/Sources/KsSettingsViewUI/` と `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/` を、以下ではそれぞれ「iOS UI」「Android UI」と書く。

## 0. 両 OS での成立の確認 (スパイク)

- [x] 0.1 iOS: 本実装の前に、行の幅が決まってから title と `valueText` の幅を決め、折り返した高さが self-sizing に反映される組み方を試す。確認する経路は、単体の `systemLayoutSizeFitting`、collection view の `preferredLayoutAttributesFitting`、`Theme` の差し替えと幅の変更による測り直し。前提が成り立たない (高さが食い違う・制約の競合が出る・測り直されない) ときは、本実装に進まずに止めて報告する (→ Requirement: iOS の title と valueText の幅の分け方と折り返し / iOS の折り返した行の高さの追随)
- [x] 0.2 Android: 同じく、`ConstraintLayout` の中の本体行 (`contentRow`) が、測る時点の幅から title と値の幅を決められ、`MinHeightConstraintLayout` の測り直しと `RecyclerView` の中でも高さが合うことを試す。止める条件は 0.1 と同じ (→ Requirement: Android の title と valueText の幅の分け方と折り返し / Android の折り返した行の高さの追随)

## 1. iOS core

- [x] 1.1 `Theme` に `cellTitleWrapRatio` (`Double?`、既定 `nil`) を足し、init と `==` に含める。公開の説明は、先頭で「title と valueText が 1 行に並ばない行で、title に割り当てる幅の比率。指定すると title も valueText も折り返す」ことを書き、値のない行は比率に関わらず行の幅を全部使うこと、入力欄の行の扱い、0.1〜0.9 に丸めること、固定の高さでは行が伸びないことを書く (→ Requirement: iOS の title の折り返しの指定)
- [x] 1.2 `EffectiveStyle` で正規化した比率を解決し、幅の分け方の計算を、View に依存しない関数として切り出す (入力は分ける幅・title と値の自然な幅・比率) (→ Requirement: iOS の title の折り返しの指定 / iOS の title と valueText の幅の分け方と折り返し)
- [x] 1.3 `KsListCellBase` と `applyCellBaseLayout` で、比率の指定があるときだけ title と value label を折り返し、計算した幅を当てる。指定がないときは今の行数・優先度・省略のしかたのまま。`prepareForReuse` と再 render で前の状態を残さない。先頭のコメントの構造の説明も合わせる (→ Requirement: iOS の値のない行の title の折り返し / iOS の title と valueText の幅の分け方と折り返し / iOS の比率を指定しない行の描画の維持 / iOS の折り返した行の高さの追随)
- [x] 1.4 `EntryCellView` の行で、title の上限だけを比率で決め、入力欄に残りの幅を渡す。入力中の再 render の扱い (文字の反映とフォーカス) は今のまま変えない (→ Requirement: iOS の入力欄の行の title の折り返し)
- [x] 1.5 `ButtonCellView` の `titleAlignment` が、折り返した各行に効くことを確認し、必要なら直す (→ Scenario: ボタンの行の長い title が折り返す)
- [x] 1.6 iOS のテストを足す。各 Scenario に加えて次を見る
  - 幅の分け方の計算の境目 (ちょうど収まる・片方だけ余る・両方余らない・比率 0 / 1 / 範囲の外 / 非有限値)
  - 全文が描かれていること (省略されていないこと) を、行数だけでなく必要な高さと比べて確かめる
  - 幅の分け方の計算は、両 OS で同じ入力と期待値の表を使う
  - collection view に載せた状態での、`Theme` の差し替え・幅の変更・再利用・同じ ID の行の内容の更新 (長くする・短くする・値を外す) のあとの幅と高さ
  - 末尾の文字まで描かれていること (必要な高さと、描画範囲に入った文字の範囲の両方)
  - 既存の `CellRowWidthAllocationTests` が、期待値を変えずに通ること (指定しない行の維持)
  - (→ iOS の全 Requirement)

## 2. Android core

- [x] 2.1 `Theme` に `cellTitleWrapRatio` (`Double?`、既定 `null`) を末尾に足し、KDoc を 1.1 と同じ内容で書く。`KsSettingsViewDefaults` の factory と解決済みの `Theme` の処理が、値を落とさないことを確認する (→ Requirement: Android の title の折り返しの指定)
- [x] 2.2 `EffectiveStyle` で正規化した比率を解決し、幅の分け方の計算を 1.2 と同じ規則の関数として切り出す (→ Requirement: Android の title の折り返しの指定 / Android の title と valueText の幅の分け方と折り返し)
- [x] 2.3 `CellBaseLayout.kt` の本体行で、比率の指定があるときだけ title と `valueTextView` を折り返し、測る時点の幅から計算した幅を当てる。折り返した行の縦のそろえ方は中央、1 行に並ぶ行と指定のない行は今のベースラインのまま。bind のたびに再評価し、値が変わらないときは `requestLayout()` を呼ばない。KDoc の構造と幅配分の説明も合わせる (→ Requirement: Android の値のない行の title の折り返し / Android の title と valueText の幅の分け方と折り返し / Android の比率を指定しない行の描画の維持 / Android の折り返した行の高さの追随)
- [x] 2.4 `EntryCellViewHolder` の行 (`addFillingInlineTrailing`) で、title の上限だけを比率で決める (→ Requirement: Android の入力欄の行の title の折り返し)
- [x] 2.5 `ButtonCellViewHolder` のボタンスタイル (`applyCellBaseLayout` を通らない経路) でも折り返しを当て、`titleAlignment` が各行に効くようにする (→ Scenario: ボタンの行の長い title が折り返す)
- [x] 2.6 Android のテストを足す。観点は 1.6 と同じで、既存の `CellRowWidthAllocationTest` が期待値を変えずに通ることを含む。`RecyclerView` に載せた状態の高さの追随は、新しい ViewHolder への直接の bind で代用しない (→ Android の全 Requirement)

## 3. Bridge

- [x] 3.1 iOS の `KsBridgeTheme` に `cellTitleWrapRatio` (`NSNumber?`) を足して native へ写し、`KsBridgeThemeTests` に値と `nil` のテストを足す (→ Requirement: iOS の Bridge の title の折り返しの指定の輸送)
- [x] 3.2 Android の `KsBridgeTheme` に `cellTitleWrapRatio` (`Double?`) を足して native へ写し、`KsBridgeThemeTest` に値と `null` のテストを足す。doc コメントは handbook の bridge-doc-comments に従う (→ Requirement: Android の Bridge の title の折り返しの指定の輸送)

## 4. MAUI facade

- [x] 4.1 `SettingsView.CellTitleWrapRatio` (BindableProperty、`double?`、既定 `null`) を足し、`KsThemeSnapshot` へ写す (→ Requirement: SettingsView の title の折り返しの指定 (Theme 段))
- [x] 4.2 `maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs` の `KsBridgeTheme` と、両 OS の `KsBridgeGateway` に項目を足す (→ Requirement: title の折り返しの指定の輸送)
- [x] 4.3 MAUI のテストを足す: snapshot への写しと `null`、表示中の変更と戻し、接続前の指定が、値を持つ snapshot として fake Gateway に渡ること (→ maui-core / maui-bridge の全 Requirement)

## 5. 画面での照合

- [x] 5.1 両 OS の Simulator / Emulator で、モック (`ui/mock/approved.png`・`approved-row-large.png`・`approved-row-max.png`) と照合する。折り返す文字の位置は照合の対象にせず、幅の分け方・縦のそろえ方・余白・省略の有無を見る。Sample は変えず、撮影のときだけリポジトリの写しで行を差し替える。画像は `ui/verification/` に置き、結果を `ui/brief.md` に記録する (→ 両 OS の幅の分け方と折り返しの Requirement)
- [x] 5.2 起票の「復習帳が取り込むときの条件」を、両 OS の実際の画面で確認する: `SwitchCell`・`CommandCell`・`PickerCell`・`TimePickerCell`・`ButtonCell` の title が折り返す / icon とアクセサリが縦の中央にある / 端末の文字の大きさが最大でも title が最後まで読める / 表示中に画面の幅 (回転) を変える、端末の文字の大きさを変えてアプリが新しい大きさの `Theme` を渡す (iOS)・画面が作り直される (Android) と高さが合い直す (→ 両 OS の折り返した行の高さの追随)
- [x] 5.3 比率を指定しない Sample の画面を、変更前のコードの画面と画素で比べ、違いがないことを両 OS で確認する (→ 両 OS の比率を指定しない行の描画の維持)
- [x] 5.4 MAUI の検証ホストの写しで、両 OS で `CellTitleWrapRatio` の指定・表示中の変更・`null` への戻しが画面に届くことを確認する。手順は handbook の maui の規約に従う (→ Requirement: SettingsView の title の折り返しの指定 (Theme 段))

## 6. 完了の確認

- [x] 6.1 handbook の test-execution・swift6-language-mode-check に従い、両 OS と MAUI の全テスト・Swift 6 言語モードの確認・lint を通し、実行件数を記録する
  - iOS (iPhone 17 / iOS 27.0): 1313 tests / 0 failures。UI のテストターゲットだけを iOS 17.5・18.6 (890 件、スキップ 1、失敗 0)・26.0 (890 件、失敗 0) でも実行
  - Swift 6 言語モード: error 0 件
  - Android: debug 1704 件 / release 1704 件、失敗 0。lint のエラー 0
  - MAUI: 643 tests / 0 failures。`net10.0-ios`・`net10.0-android` のビルドは error 0
