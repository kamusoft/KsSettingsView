# Exploration: ios-footer-height-stays-after-width-grows

## 課題 / 動機

起票元: ../Remorica/kasane/changes/archive/2026-12-21-renewal-ui-foundation/deviation.md

iOS で、Section の Footer (文字の説明文) がある画面を開いたまま画面の幅が広がると、Footer の高さが狭い幅で折り返していたときのまま残り、説明文の下に余分な間隔ができる。画面を開き直すと直る。操作はできる。

- 見つけた場面: 復習帳のリニューアルで、設定の画面を広い画面に対応させたとき (2026-12-21、KsSettingsView 0.1.0-beta.15、iPad のシミュレータ)。「その他」の画面を縦から横に回すと起きる。Footer は `ksSection(footer:)` に文字列で渡している
- 復習帳は、幅が変わるたびに `Theme.sectionMargin` の左右の余白を計算し直し、新しい `Theme` を渡している

原因は特定していない。コードを読むと、Footer は `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift` の sectionProvider が `.estimated(20)` の高さで作っている。レイアウトを無効化しても、表示中の Footer が新しい幅で測り直されていないと見ているが、推測である。

画面を作り直せばアプリ側でも避けられるが、スクロール位置と入力の途中の内容を失うので、復習帳では入れていない。

## 検討した選択肢 (却下案と理由を含む)

なし (未検討)。幅が変わったときに、表示中の Header / Footer の測り直しを求める形が考えられる。同じファイルの `invalidateAccessoryMeasurement(target:)` は、指定した Header / Footer の高さを測り直す既存の公開メソッドである。

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- `Theme` を変えずに幅だけが変わったときにも起きるか。Header と、Root の Header / Footer でも起きるか
- 幅が狭くなったときは、逆に説明文の末尾が切れないか
- 行の `description` が幅の変化で測り直されない `ios-description-clipped-after-safe-area-narrows-row` と、まとめて直せるか
- 幅が変わると一覧が先頭に戻る `ios-scroll-position-lost-on-width-change` と同じ操作で起きる。直すときに、互いの動きを悪くしないか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
