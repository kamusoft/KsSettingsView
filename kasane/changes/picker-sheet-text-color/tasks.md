# Tasks: picker-sheet-text-color

## 0. iOS の描画の確認

- [x] 0.1 iOS 18.6 / 26.0 / 27.0 の Simulator で、ナビゲーションバーとツールバー (`inputAccessoryView` を含む) の `.done` の描き方、✓ の色を指定できるか、ツールバー全体の tint とボタンごとの tint の効き方を確認する — 実測済み (2026-12-20、依頼元。`evidence/spike-ios-18-light.png`・`evidence/spike-ios-18-dark.png`・`evidence/spike-ios-26-light.png`・`evidence/spike-ios-26-dark.png`・`evidence/spike-ios-27-light.png`・`evidence/spike-ios-27-dark.png`、結果は `ui/brief.md`「iOS の描画の実測」)。結果で仕様の iOS の効く所を確定した: 完了は iOS 26 以降が塗り (`pickerConfirmButtonColor`)、iOS 25 以前が字だけ (`pickerAccentTextColor`)。iOS は `pickerConfirmButtonTextColor` を持たず、MAUI での名前は `AndroidPickerConfirmButtonTextColor` (→ Requirement: iOS の PickerCell の選択面のボタンの色 / iOS のホイール型のツールバーのボタンの色 / iOS の Theme の 2 項目の同値判定と Bridge の輸送)

## 1. Android core

- [ ] 1.1 `Theme` に `pickerAccentTextColor`・`pickerConfirmButtonColor`・`pickerConfirmButtonTextColor` (Compose `Color`、既定 `Color.Unspecified`) を足し、KDoc を書く。外観に合わせて未指定の色を埋める解決済みの Theme の処理と、`KsSettingsViewDefaults` の factory が 3 項目を埋めずに未指定のまま残すことを確かめ、必要なら直す (→ Requirement: Android の Theme の 3 項目の未指定と同値判定、選択面の字と確定ボタンの色の Theme 項目)
- [ ] 1.2 シート型の選択面のスタイル (`PickerSheetStyle`) に、取消・「今日」・ホイールで選択中の行の字の色、確定の塗り、確定の上の字を、アクセントの色 (選択の印・帯・「今日」の枠に使う) と別の値として持たせ、PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の 4 つの解決で Theme の 3 項目 → 今の解決の順に埋める。`SheetHeaderView`・`KsWheelView`・`DateSelectionSheet` の「今日」と各ホイールがそれぞれの値を読むようにする (→ Requirement: Android のシート型の選択面の字と確定ボタンの色)
- [ ] 1.3 `Spinner` 形式の DatePickerCell で、`androidButtonColor` がヘッダーの取消の字と確定の塗りだけで最優先し、「今日」の字・ホイールの字・確定の上の字には効かないようにする (今の `sheetStyle.copy(accentColor = actionColor)` はアクセントの色ごと差し替えているので、差し替える値を取消の字と確定の塗りに絞る) (→ Scenario: androidButtonColor は Spinner 形式のヘッダーで最優先する)
- [ ] 1.4 カレンダー型 (`Material` 形式) の色の束 (`PickerDialogColors` と `resolveDatePickerDialogColors`) に操作行の字の色を足し、`Theme.pickerAccentTextColor` → アクセントの色の 3 段解決で埋める。操作行の取消・今日・確定と年の選択の「今年」の字はこの値を使う。確定できない状態の確定の字には、この値をダイアログの地に重ねて今と同じ規則 (`DISABLED_ALPHA`) で減光した、確定の字だけの無効色を新しく持たせる。今の `disabledAccent` は無効な選択日・無効な選択中の年の塗りと共有されているので、そちらはアクセントの色から導いたまま残す。「今年」が選択中の年でもあるときは、選択中の年の字の色 (今と同じ) のまま。選択日・選択中の年の塗り・今日の枠・入力欄の枠とキャレットはアクセントの色のまま。Activity の再生成のあとの再提示 (`KsSettingsView.restoreCalendarDialogIfPending`) も同じ解決を通す (→ Requirement: Android のカレンダー型の選択面の字の色)
- [ ] 1.5 Android のテストを足す (`ThemeTest`・`ThemeAppearanceResolutionTest`・`KsSettingsViewDefaultsTest`・`PickerSelectionSheetTest`・`NumberSelectionSheetTest`・`TimeSelectionSheetTest`・`DateSelectionSheetTest`・`DateCalendarDialogTest`・`PickerDialogColorRolesTest` など)
  - 3 項目を指定しないとき、解決される色が変更前と同じこと。全形式で、各部位を変更前の解決 (アクセントの色の 3 段解決 / `Theme.backgroundColor` / `androidButtonColor`) と比べる。形式は単一選択と複数選択の PickerCell、NumberPickerCell、12 時間制と 24 時間制の TimePickerCell、`todayText` があるときと無いときの `Spinner` 形式の DatePickerCell (`androidButtonColor` があるときと無いとき)、`Material` 形式の DatePickerCell (確定できない状態を含む)
  - 各項目を指定したときの効く所と、アクセントの色のまま残す部位
  - 3 項目が独立していること (1 つだけ指定したとき、ほかの部位が変わらない)
  - Cell の `accentColor` と `CellStyle.accentColor` より Theme の項目が優先すること
  - 3 項目の 1 つだけが違う Theme が等しくないこと
  - 解決済みの Theme と既定の factory で 3 項目が未指定のまま残ること
  - 表示中の選択面が Theme の変更で変わらず、開き直すと新しい値になること
  - カレンダー型で、字の色を指定しても無効な選択日・無効な選択中の年の塗りがアクセントの色から導いたまま変わらないこと。「今年」が選択中の年でもあるときに選択中の年の字の色で描かれること。Activity の再生成のあとに提示し直したカレンダーが、提示し直した時点の Theme の色で描かれること (`DateCalendarRecreationTest`)
  - (→ Requirement: Android のシート型の選択面の字と確定ボタンの色 / Android のカレンダー型の選択面の字の色 / Android の Theme の 3 項目の未指定と同値判定 / 選択面の字と確定ボタンの色の Theme 項目)

## 2. iOS core

- [ ] 2.1 `Theme` に `pickerAccentTextColor`・`pickerConfirmButtonColor` (`UIColor?`、既定 `nil`) を足し、init と `==` に含める (`Theme` は `Equatable` だけで `Hashable` ではないので、ハッシュは作らない)。`pickerConfirmButtonTextColor` は足さない (→ Requirement: iOS の Theme の 2 項目の同値判定と Bridge の輸送)
- [ ] 2.2 `PickerListViewController` の取消の tint を `pickerAccentTextColor` → 3 段解決のアクセントの色にする。完了の tint は、iOS 26 以降が `pickerConfirmButtonColor` → 3 段解決のアクセントの色、iOS 25 以前が `pickerAccentTextColor` → 3 段解決のアクセントの色にする (`#available(iOS 26, *)` で分ける)。選択の印は 3 段解決のアクセントの色のまま (→ Requirement: iOS の PickerCell の選択面のボタンの色)
- [ ] 2.3 `EmbeddedPickerToolbar.build` が Theme の 2 項目を受け取り、NumberPickerCell・TimePickerCell・`wheels` 形式の DatePickerCell の 3 つの呼び出し元から渡す (→ Requirement: iOS のホイール型のツールバーのボタンの色)
  - **実装の注意**: iOS 26 以降では、ツールバー全体の tint (`UIToolbar.tintColor`) は完了の塗りにしか効かず、取消 (✕) と「今日」には色が付かない (`evidence/spike-ios-26-*.png`・`evidence/spike-ios-27-*.png` の A と B)
  - `pickerAccentTextColor` を指定したときだけ、取消と「今日」 (と iOS 25 以前の完了) のボタンごとに `tintColor` を付ける
  - `pickerConfirmButtonColor` を指定したときだけ、iOS 26 以降の完了にボタンごとの `tintColor` を付ける
  - 指定しないときは、変更前と同じ指定のしかた (Cell の `accentColor` をツールバー全体の tint にし、`nil` なら指定しない。ボタンごとの `tintColor` は付けない) のままにする
  - ホイールを開いている間に Theme を適用したときの扱い (表示中の行の再構成で `render` がツールバーと picker の値を組み直す) は変えない。この変更では色の解決だけを足し、再構成の流れには手を入れない (選びかけの値が戻る件はこの change の範囲外。依頼元が起票する)。Theme を変えたあとに開いたホイールが新しい値で描かれることを確かめる
- [ ] 2.4 `DatePickerCalendarSheetController` の取消・完了を `pickerAccentTextColor` → Cell の `accentColor` → OS 既定、今日を `pickerAccentTextColor` → OS 既定で描く。指定しないときの今日には tint を付けない。カレンダー本体の `tintColor` は Cell の `accentColor` のまま (→ Requirement: iOS のカレンダー型のボタンの色)
- [ ] 2.5 iOS のテストを足す (`InputCellsTests`・`PickerSelectionScreenTests`・`ThemeDefaultColorAppearanceTests` など)
  - 2 項目を指定しないとき、変更前と同じであること。全形式で、PickerCell の単一選択と複数選択、NumberPickerCell・TimePickerCell・`wheels` 形式の DatePickerCell (`todayText` があるときと無いとき、`accentColor` があるときと無いとき)、`calendar` 形式の DatePickerCell。ツールバーは、ツールバー全体の tint とボタンごとの `tintColor` が変更前と同じ (ボタンごとの `tintColor` が付かない) ことを比べる
  - 各項目を指定したときの効く所 (iOS 26 以降と iOS 25 以前の完了の分け方は、テストを動かす OS のバージョンで当たる方)
  - Cell の `accentColor` と `CellStyle.accentColor` より Theme の項目が優先すること
  - 2 項目の 1 つだけが違う Theme が等しくないこと
  - Theme を変えたあとに開いたホイールのツールバーが、新しい値で描かれること
  - (→ Requirement: iOS の PickerCell の選択面のボタンの色 / iOS のホイール型のツールバーのボタンの色 / iOS のカレンダー型のボタンの色 / iOS の Theme の 2 項目の同値判定と Bridge の輸送)

## 3. Bridge

- [ ] 3.1 Android の `KsBridgeTheme` に 3 項目 (`Int?`) を足し、native の `Theme` へ変換する (`null` は `Color.Unspecified`)。doc コメントは handbook の bridge-doc-comments に従う (→ Requirement: Android の Bridge の Theme の 3 項目の輸送)
- [ ] 3.2 iOS の `KsBridgeTheme` に 2 項目 (`NSNumber?`) を足し、native の `Theme` へ変換する (`nil` は未指定) (→ Requirement: iOS の Theme の 2 項目の同値判定と Bridge の輸送)
- [ ] 3.3 Bridge のテストを足す (`KsBridgeThemeTest.kt`・`KsBridgeThemeTests.swift`): 値が写ること、null / nil が未指定として写ること (→ Scenario: Bridge の Theme の値が native の Theme へ写る / null は未指定として写る / nil は未指定として写る)

## 4. MAUI facade

- [ ] 4.1 `SettingsView` に `PickerAccentTextColor`・`PickerConfirmButtonColor`・`AndroidPickerConfirmButtonTextColor` (BindableProperty、`Color?`、既定 `null`) を足し、`KsThemeSnapshot` (`int?`) へ写す (→ Requirement: SettingsView の選択面の字と確定ボタンの色 (Theme 段))
- [ ] 4.2 `maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs` の `KsBridgeTheme` に 2 項目を足す (`AndroidPickerConfirmButtonTextColor` に当たる項目は足さない) (→ Requirement: 選択面の字と確定ボタンの色の輸送)
- [ ] 4.3 両 OS の `KsBridgeGateway` で Theme の変換に項目を足す。Android は 3 項目、iOS は 2 項目 (→ Requirement: 選択面の字と確定ボタンの色の輸送)
- [ ] 4.4 MAUI のテストを足す (`ThemeAndCellStyleTests`・`ConversionPathTests` など)
  - snapshot への写しと、null が未指定として写ること
  - 1 つのプロパティだけの変更が、変えた値を持つ snapshot として fake Gateway の Theme の適用に渡ること
  - 接続前に指定した値が、接続したときに Gateway へ渡ること
  - 単体テストは fake Gateway なので、実際の iOS の Gateway と Binding に `AndroidPickerConfirmButtonTextColor` が載らないことは 4.2・4.3 のビルドと 5.2 の検証ホストで確認する
  - (→ Requirement: SettingsView の選択面の字と確定ボタンの色 (Theme 段) / 選択面の字と確定ボタンの色の輸送)

## 5. 画面での照合

- [ ] 5.1 実装後の画面で、モック (`ui/mock/approved.png`) と照合する。対象はライトとダークの全形式で、3 項目を指定しないときと復習帳の値を指定したとき
  - Android: シート型のリスト・ホイール・「今日」つき、カレンダー型
  - iOS: PickerCell・ホイール型のツールバー・カレンダー型を、iOS 26 以降と iOS 25 以前の Simulator で。カレンダー型はモックに描いていないので、`ui/brief.md`「iOS のカレンダー型の照合の基準」の部位ごとの基準で照合する
  - Sample は変えない (proposal.md の What Changes)。撮影のときだけ Sample の Theme に一時的に値を足し、撮影後に元へ戻す
  - スクリーンショットは `ui/verification/` に置き、照合の結果を brief.md に記録する
  - (→ Requirement: Android のシート型の選択面の字と確定ボタンの色 / Android のカレンダー型の選択面の字の色 / iOS の PickerCell の選択面のボタンの色 / iOS のホイール型のツールバーのボタンの色 / iOS のカレンダー型のボタンの色)
- [ ] 5.2 MAUI の実際の Binding と Gateway で、両 OS の選択面に届くことを確認する。実行の手順は handbook の maui の検証ホストの規約に従い、一時的な変更は残さない。手順と期待:
  - 3 つのプロパティを指定して開くと、Android では 3 つとも、iOS では `PickerAccentTextColor` と `PickerConfirmButtonColor` が効く (iOS 26 以降は完了の塗り、iOS 25 以前は完了の字が `PickerAccentTextColor`)
  - iOS で `AndroidPickerConfirmButtonTextColor` だけを指定しても、見た目が変わらない
  - `AppThemeBinding` でライトとダークに別の色を書き、表示中に外観を切り替えてから選択面を開き直すと、切り替えたあとの外観の色で描かれる
  - 指定した値を `null` に戻してから開き直すと、指定しないときと同じ色に戻る
  - (→ Requirement: SettingsView の選択面の字と確定ボタンの色 (Theme 段) / 選択面の字と確定ボタンの色の輸送)
