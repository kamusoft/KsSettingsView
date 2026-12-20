# Proposal: picker-sheet-text-color

## Why

PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面では、取消・確定・「今日」・ホイールで選択中の行の字を、チェックボックス・ラジオ・スイッチと同じアクセントの色 (`cellAccentColor` の 3 段解決) で描いている。アプリがその色を替えると字以外の部品も一緒に変わるので、字だけを読みやすい色にすることができない。

復習帳 (Remorica) のリニューアルで、チェックボックスなどはメインカラー #DBA529、白・薄い地の字は #8F6500 (ダークは #DBA529)、塗りに文字を載せるボタンは #BE8B00 の塗りに白い字、と使い分けることが決まった (出典: `../Remorica/kasane/roadmaps/renewal/phases/phase-1-ui-foundation/agenda.md` の「メインカラーと使い分け」「ライブラリが決める字の色」)。今のままでは選択面の字が #DBA529 になり、ライトの白い地でのコントラスト比が 2.2 対 1 にとどまる。リニューアルの画面の実装を始める前に、指定の口が要る。

## What Changes

- `Theme` に次の 3 項目を足す (iOS / Android)。どれも既定は未指定で、未指定なら今の描画の結果と同じ色になる。指定されていれば `Cell.accentColor` と `CellStyle.accentColor` より優先する
  - `pickerAccentTextColor` — 選択面の地に直接載る、アクセントの色で描いていた字 (取消・「今日」・字だけの確定/完了・ホイールで選択中の行・カレンダーの「今年」)
  - `pickerConfirmButtonColor` — 塗りで描かれる確定ボタンの塗り (Android のシート型の確定、iOS 26 以降のナビゲーションバーとホイール型のツールバーの完了)
  - `pickerConfirmButtonTextColor` — 塗りで描かれる確定ボタンの字 (Android のシート型の確定だけ。Android の `Theme` だけが持ち、iOS の `Theme` と `KsBridgeTheme` は持たない — iOS 26 以降の ✓ の色は OS が決め、指定する公開 API が無い)
- iOS の完了は、iOS 26 以降はナビゲーションバー・ホイール型のツールバーとも塗り丸 + ✓ (`pickerConfirmButtonColor` が効く)、iOS 25 以前は両方とも字だけ (`pickerAccentTextColor` が効く)。iOS 18.6 / 26.0 / 27.0 の Simulator での実測による (`ui/brief.md`「iOS の描画の実測」)
- `DatePickerCell.androidButtonColor` は今までどおり、Android の `Spinner` のヘッダーの取消の字と確定の塗りで最優先する
- アクセントの色のまま残すもの: 選択の印、ホイールの帯、「今日」の枠、カレンダーの選択日・選択中の年の塗り、今日の日付の枠、入力欄の枠とキャレット、iOS の picker 本体の `tintColor`
- Bridge (iOS / Android の `KsBridgeTheme`) と MAUI (`SettingsView` の Theme 段のプロパティ・`KsThemeSnapshot`・Binding・両 OS の Gateway) にも通す。MAUI での名前は `PickerAccentTextColor` / `PickerConfirmButtonColor` / `AndroidPickerConfirmButtonTextColor` (Android だけの項目は maui/ADR-0004 の規則で platform の接頭辞を付ける)
- Sample は変えない。3 項目は Theme 段だけの項目で、画面の全部の選択面に効くため、前例 (`kasane/changes/archive/2026-08-28-add-entrycell-placeholder-color/`) と同じく Sample に含めず、自動テストと、撮影のときだけ Sample の Theme に一時的に足すスクリーンショットで確認する
- 影響する能力: cell-types-input / settings-view-android-ui / settings-view-ios-ui / maui-bridge / maui-core
- 蒸留時に反映: concepts `kasane/concepts/core/cells/` の選択面の 4 文書 (`picker-selection-surface.md` / `number-picker-selection-surface.md` / `time-picker-selection-surface.md` / `date-picker-selection-surface.md`) と `input-cells.md` — 選択面の字と確定ボタンの色の解決順と、アクセントの色のまま残す部位
- 蒸留時に反映: concepts `kasane/concepts/core/styling/style-resolution.md` — 「特殊な解決規則」に、Theme の段だけで解決し Cell 固有値・CellStyle のアクセントより優先する選択面の 3 項目
- 蒸留時に反映: concepts `kasane/concepts/maui/api/maui-styling.md` — 3 項目の MAUI での名前と、片方の OS だけに効く項目
- 蒸留時に反映: decisions (core) — 選択面だけで使う色は Theme の段だけに置き、Cell 固有値と CellStyle の段を持たせない (exploration.md の ADR 候補)

## Non-Goals

- Cell 固有値・CellStyle の段の追加 — 探索で却下済み (Cell ごとに色を変えたい利用者が今いない。必要になれば互換を保って足せる)
- 選択面の地の色 (`picker-sheet-background-color`) — 別の change。復習帳のリニューアルに要らず、対象の Cell など未決の論点が別にある
- iOS のホイール型のツールバーが Theme のアクセントの色を見ていない件 — `ios-picker-surface-contract-gaps` の 2 で起票済み。直すと指定しないアプリの見た目が変わるため、この change では直さない (決定事項)。カレンダー型のボタンも同じく `Cell.accentColor` だけを見ているが、同じ理由で直さない (起票の 2 はツールバーだけを挙げているので、蒸留のときに起票へ書き足すかを確かめる)
- iOS のカレンダー型の「今日」が `Cell.accentColor` で着色されない件 — 同じく今の見た目を保つ。`pickerAccentTextColor` を指定したときだけ着色する
- iOS のホイール型を開いている間に Theme を適用すると、表示中の行の再構成でツールバーと picker の状態が組み直され、選びかけの値がモデルの値に戻る件 — 変更前からの挙動で、決定事項は色の指定だけ (挙動は変えない)。仕様は「Theme を変えたあとに開いた選択面は新しい値で描く」までにし、表示中の扱いは変更前と同じとした。選びかけの値が戻る件は依頼元が起票する
- Sample への利用例の追加 — 上の What Changes のとおり
- 利用者向け Skill (`skills/`) と README の追従 — docs-refresh スキルの責務 (蒸留後にユーザーが明示的に依頼する)

## Impact

- **ソース互換**: 保たれる (追加 API のみ。既定は未指定)
- **バイナリ互換**: iOS の `Theme` の init、Android の `Theme` (data class) のコンストラクタ、Bridge の `KsBridgeTheme` への項目の追加は、コンパイル済みのバイナリとは非互換になり得る (利用側の再コンパイルが前提。3 platform を同じバージョンで同時にリリースする今の運用では実害なし)
- **挙動**: 3 項目を指定しないアプリの見た目は両 OS とも変わらない。テストで全形式について、変更前と同じ色に解決されることを固定する
- **iOS の描画 (実測済み)**: iOS 26 以降はツールバー全体の tint が完了の塗りにだけ効き、取消と今日には効かない。そのため `pickerAccentTextColor` はボタンごとに指定する。指定しない部位は変更前と同じ指定のしかた (ツールバー全体の tint) のまま残す (`ui/brief.md`「iOS の描画の実測」)
- **リスク**: iOS 26 の記号ボタン (✕ / 塗り丸 + ✓) は OS の描画の観測で契約ではない。将来の iOS で描き方が変わると、`pickerConfirmButtonColor` と `pickerAccentTextColor` の効く所が入れ替わり得る

## 級: M

公開 API が増える (iOS / Android の Theme・Bridge・MAUI)。設計は既存の色の項目の追加 (前例 add-entrycell-placeholder-color) にならい、レイアウト・挙動・データ形式は変わらない (2026-12-20 オーナー確定)。

domain: cross
