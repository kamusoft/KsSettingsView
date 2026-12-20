# Exploration: android-radiocell-selected-description-always

## 課題 / 動機

起票元: ../ColorAnalyzer/kasane/changes/sighter-area-average-color/

- ColorAnalyzer の照準設定の画面 (形の「円」「四角」の 2 行を Android の `RadioCell` で並べた画面) を、実機 (Pixel 4a・Android) の要素の一覧 (`uiautomator dump`) で見たとき、選んでいる行と選んでいない行の両方のチェックの印に、読み上げの名前 `Selected` が付いていた (2026-12-12)
- 出どころは `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/RadioCellViewHolder.kt:78` で、チェックの印 (`KsSimpleCheckView`) を作るときに `contentDescription = "Selected"` を常に付けている。選んでいない行は印を見えなくするだけで、名前はそのまま残っているように見える
- 見立て (未確認): TalkBack などの読み上げで、選んでいない行も「Selected」と読まれる・選んでいる行と区別できない。また名前が英語の固定の文字列で、アプリの表示言語に合わない。TalkBack で実際にどう読み上げられるかは確かめていない (要素の一覧で見えたことからの見立て)
- 影響: Android 版の `RadioCell` を使うすべての画面
- 提案する対応 (判断は KsSettingsView 側に委ねる): 選んでいない行の印には読み上げの名前を付けない (または印を読み上げの対象から外す)、行の選択の状態は `RadioButton` 相当の役割と選択の状態 (Compose なら `Role.RadioButton` と `selected`、View なら `AccessibilityNodeInfo` の checkable / checked) で伝える、固定の英語の文字列をやめる。iOS 版 (`ios/Sources/KsSettingsViewUI/RadioCellView.swift`) も同じ観点で確かめる

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: なし / 未起票: なし)

## 未決の論点

未探索 (簡易起票)

- TalkBack で実際にどう読み上げられるか (選んでいない行の印の名前が読まれるか・行の名前と一緒に読まれるか)
- iOS 版に同じ問題があるか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定 (暫定 S — 単一の部品の読み上げの扱いの修正)
