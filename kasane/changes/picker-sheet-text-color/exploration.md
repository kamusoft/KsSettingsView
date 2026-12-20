# Exploration: picker-sheet-text-color

## 課題 / 動機

起票元: ../Remorica/kasane/changes/archive/2026-12-08-kmp-text-contrast-help-link/exploration.md

**選択シートの字の色を、チェックボックス・ラジオ・スイッチの色 (`cellAccentColor`) と別に指定したい**

### 何が起きたか

復習帳 (Remorica) の KMP 版で、白・薄い地に載せたアクセントの色 (黄色 #FFBF00) の字が読みにくい (白い地の上での明るさの差が目安 1.7 対 1) ので、オーナーの決定 (2026-12-08) で、その字をタイトルの色 (#CC9900) にそろえた。アプリで色を指定している字はすべて直したが、KsSettingsView の選択シートの字は直せなかった:

- 対象の字: PickerCell・TimePickerCell・DatePickerCell のシートの見出しの取消・確定、「今日」のボタン、ホイールで選んでいる行の文字 (Android は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateSelectionSheet.kt`・`KsWheelView.kt`、iOS は `ios/Sources/KsSettingsViewUI/PickerListViewController.swift` のバーのボタンの tint)
- これらは `Theme.cellAccentColor` (3 段解決: `PickerCell.accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor`) で描かれる。同じ色がチェックボックス・ラジオ・スイッチ・入力の挿入位置にも使われるので、アプリが替えると字以外も変わる

### 相手に関係する理由

Remorica は KsSettingsView に依存している (設定画面・間隔の編集・教材の登録・ご意見で PickerCell 系を使う)。アプリの規約 (`../Remorica/kasane/handbook/text-color.md`) では、選択シートの字はライブラリに口ができるまで今のまま (アクセントの色) にしている。

### 提案する対応 (判断は KsSettingsView に委ねる)

選択シートの字 (見出しの操作・「今日」・選んでいる行) の色を指定できる Theme の項目を足す (例: `selectionSheetTextColor`。既定は今の解決結果のアクセントの色で、今の利用者の見た目は変わらない)。DatePicker には Cell ごとの `androidButtonColor` があるので、それとの関係も整理する。

### 復習帳のリニューアルで必要になった (2026-12-20)

復習帳のリニューアルの配色が決まり、この指定が要ることが確定した (オーナーの決定)。チェックボックス・ラジオ・スイッチはメインカラー #DBA529、白・薄い地の字は #8F6500 (ダークは #DBA529) に分ける。今のままだと、選択シートの字が #DBA529 になり、ライトの白い地での明るさの差が 2.2 対 1 にとどまる。

- 要る時期: リニューアルの画面の実装を始める前。モックはこれを待たずに進める
- 復習帳が当てたい形: 選択シートの字だけを #8F6500 にし、チェックボックスなどは `cellAccentColor` のままにする。指定しないアプリの見た目は変えない
- 決定の出典: ../Remorica/kasane/roadmaps/renewal/phases/phase-1-ui-foundation/agenda.md (決定事項「メインカラーと使い分け」「ライブラリが決める字の色」)

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

未探索 (簡易起票)

- 項目を Theme だけに足すか、CellStyle・Cell の 3 段解決にも載せるか
- 既存の change `picker-sheet-background-color` (選択面の地の色) と一緒に扱うか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: S / M / L (理由)

未判定
