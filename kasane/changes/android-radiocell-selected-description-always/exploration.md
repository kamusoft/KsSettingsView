# Exploration: android-radiocell-selected-description-always

## 課題 / 動機

起票元: ../ColorAnalyzer/kasane/changes/sighter-area-average-color/

- ColorAnalyzer の照準設定の画面 (形の「円」「四角」の 2 行を Android の `RadioCell` で並べた画面) を、実機 (Pixel 4a・Android) の要素の一覧 (`uiautomator dump`) で見たとき、選んでいる行と選んでいない行の両方のチェックの印に、読み上げの名前 `Selected` が付いていた (2026-12-12)
- 出どころは `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/RadioCellViewHolder.kt:78` で、チェックの印 (`KsSimpleCheckView`) を作るときに `contentDescription = "Selected"` を常に付けている。選んでいない行は印を見えなくするだけで、名前はそのまま残っているように見える
- 見立て (未確認): TalkBack などの読み上げで、選んでいない行も「Selected」と読まれる・選んでいる行と区別できない。また名前が英語の固定の文字列で、アプリの表示言語に合わない。TalkBack で実際にどう読み上げられるかは確かめていない (要素の一覧で見えたことからの見立て)
- 影響: Android 版の `RadioCell` を使うすべての画面
- 提案する対応 (判断は KsSettingsView 側に委ねる): 選んでいない行の印には読み上げの名前を付けない (または印を読み上げの対象から外す)、行の選択の状態は `RadioButton` 相当の役割と選択の状態 (Compose なら `Role.RadioButton` と `selected`、View なら `AccessibilityNodeInfo` の checkable / checked) で伝える、固定の英語の文字列をやめる。iOS 版 (`ios/Sources/KsSettingsViewUI/RadioCellView.swift`) も同じ観点で確かめる

調査 (ksn-autopilot 2026-12-28、起点 e7d3023):

- 原因: 行の右端の印が、作るときに固定の英語の名前を 1 度だけ付けられ、選択の状態に関係なく持ち続ける。`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/RadioCellViewHolder.kt:78` が `"Selected"`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SimpleCheckCellViewHolder.kt:76` と `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CheckboxCellViewHolder.kt:100` が `"Checked"`。印は行の中の操作できない部品なので、読み上げでは行の文字と一緒に集められる
- 行そのものは状態を公開していない。`RadioCell` と `SimpleCheckCell` の印 (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSimpleCheckView.kt`) は `View` を直接継承した描画だけの部品で、checkable / checked を持たないため、選んでいない行が「選択済み」の名前を持つうえに、正しい状態を知る手段が無い。`CheckboxCell` の印 (`MaterialCheckBox`) は自分の checked を持つが、名前の `"Checked"` と食い違う
- `CheckboxCell` の印は `isClickable = false`・`isFocusable = false` (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CheckboxCellViewHolder.kt:98-99`) で、タップは行が受けて `toggle()` する。印を読み上げの対象から外しても、操作の手段は減らない
- 手本の `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/PickerSelectionSheet.kt:464-473` は、行の `AccessibilityDelegate` で checkable / checked を公開し、印を対象から外す (同 518)。状態の持ち主は行の `isSelected` で、変化の通知も `isSelected` の代入が兼ねる
- 状態の変化は自動では伝わらない。印を対象から外し、`KsSimpleCheckView` の再描画は読み上げに何も知らせないため、行の側から知らせないと、ほかの行を選んで印が消えた `RadioCell` の行に古い状態が残り得る
- 無効の行は `isClickable = false` になる (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/RadioCellViewHolder.kt` の `bind`)。Android は、操作できず名前も無い入れ物を読み上げの対象として扱わないことがあるので、行を対象に含めると明示しないと、無効の行だけ状態が伝わらない恐れがある

## 検討した選択肢 (却下案と理由を含む)

- 印の名前を、選んでいるときだけ付ける: 選んでいない行は「選んでいない」と伝わらず、英語の固定の文字列も残る。前倒しの判断 (行に checkable / checked を持たせる) とも違うので採らない
- 行の `isSelected` を状態の持ち主にする (手本の候補行のまま写す): 変化の通知も兼ねられるが、行に checked と selected の 2 つの状態が付き、選択した行からは選択の出来事 (`TYPE_VIEW_SELECTED`) も送られる。独立した二値の `CheckboxCell`・`SimpleCheckCell` に「選択」は意味が合わないので採らない。checkable / checked の公開と印の除外は手本と同じにする
- 行にラジオボタン / チェックボックスの役割 (className) を付ける: 手本の候補行は付けておらず、前倒しの判断も checkable / checked だけを挙げているので付けない。後から 1 か所で足せる
- 行の `stateDescription` に状態の文を入れる: 文字列をライブラリが訳して持つことになり、API 29 では使えない。checked なら読み上げの側が利用者の言語で読むので採らない

## 決定事項

- 自律決定 (ksn-autopilot、根拠: 優先順 1・「対象」の表の前倒しの判断): `RadioCell`・`SimpleCheckCell`・`CheckboxCell` の印から固定の英語の名前を外し、印を読み上げの対象から外す。行が checkable / checked を公開する
- 自律決定 (ksn-autopilot、根拠: 優先順 1・前倒しの判断の「候補行と同じ作り」): 行に役割 (className) は付けない
- 自律決定 (ksn-autopilot、根拠: 優先順 2・picker-selection-surface の「トグル後は公開状態も更新する」): 表示中の行の状態が、タップ・値の更新・ほかの `RadioCell` の選択で変わったら、行から状態の変化を読み上げへ知らせる。公開する状態は印の状態をそのつど読み、行の再利用で前の状態を残さない
- 自律決定 (ksn-autopilot、根拠: 優先順 1): 無効の行も状態を公開する。そのために行を読み上げの対象に含めると明示する
- 自律決定 (ksn-autopilot、根拠: 優先順 4): 3 種に同じ処理を書かずに、ライブラリの中だけで使う部品 1 つにまとめる (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/` に 1 ファイル)。公開 API は変えない。見た目・タップの動き・callback は変えない。行の title / description / valueText / hintText の読まれ方も変えない (行に名前を付けて上書きしない)
- テストは `android/kssettingsview/src/test/` の `BasicCellsTest.kt` に、実際の一覧に載せた更新の経路を含めて足す
- 蒸留時に反映: concepts・`core/cells/basic-cells.md` — Android の `CheckboxCell`・`RadioCell`・`SimpleCheckCell` は、行が状態 (checkable / checked) を読み上げへ公開し、変化も知らせる。印は対象から外れ、固定の文字列は持たない

## ADR 候補 (作成済み: なし / 未起票: なし)

## 未決の論点

なし (TalkBack の実際の発話は実装の確認で扱う。iOS は前倒しの判断で範囲の外)

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S (Android の 1 能力の中で閉じ、公開 API・見た目・データの形を変えない。取り消しやすい)
