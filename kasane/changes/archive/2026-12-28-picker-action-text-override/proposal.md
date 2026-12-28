# Proposal: picker-action-text-override

## Why

アプリの中で表示言語を選べるアプリでは、選択面の取消と確定の文字だけが、アプリの表示言語と違う言語になる。iOS の月の暦は、アプリの翻訳に同じキーが無ければ日本語の端末でも「Cancel」「Done」のまま出る。ほかの選択面は OS が選んだ言語になり、アプリから文字を指定する方法が無い (`exploration.md`「課題 / 動機」)。

## What Changes

- `Theme` に文字列の 2 項目を足す (iOS / Android)。既定は未指定で、未指定と空文字は今の表示のまま
  - `pickerCancelText` — 選択面の取消の文字
  - `pickerConfirmText` — 選択面の確定 (iOS の完了・Android の OK) の文字
- 効く所は、PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面の、すべての形式の取消と確定
- iOS 26 以降で OS が記号 (✕ と ✓) で描く取消と完了は、記号のままにする。指定した文字は読み上げ (VoiceOver) の名前に使う
- Bridge (両 OS の `KsBridgeTheme`) と MAUI (`SettingsView` の `PickerCancelText` / `PickerConfirmText`・`KsThemeSnapshot`・iOS の Binding・両 OS の Gateway) にも通す
- 公開の doc コメントに、記号のときは読み上げに使うことと、月・曜日・午前と午後の言語はこの項目では変わらないことを書く
- Sample は変えない。`Theme` だけの項目を Sample に含めない前例 (`kasane/changes/archive/2026-12-20-picker-sheet-text-color/proposal.md`) と同じにする
- 影響する能力: cell-types-input / settings-view-android-ui / settings-view-ios-ui / maui-bridge / maui-core
- 蒸留時に反映: decisions (core) — 選択面の操作の文字は `Theme` だけに置き、未指定なら OS の文字、iOS の記号は記号のまま読み上げにだけ使う
- 蒸留時に反映: concepts `kasane/concepts/core/cells/` の選択面の 4 文書 (`picker-selection-surface.md` / `number-picker-selection-surface.md` / `time-picker-selection-surface.md` / `date-picker-selection-surface.md`) — 取消と確定の文字の決まり方
- 蒸留時に反映: concepts `kasane/concepts/core/styling/style-resolution.md` — `Theme` だけで指定する項目に、選択面の操作の文字を足す
- 蒸留時に反映: concepts `kasane/concepts/maui/api/maui-styling.md` — 2 項目の MAUI での名前

## Non-Goals

- 月・曜日・年月の並び・午前と午後の言語 — core/ADR-0035 の改訂が要る別の設計判断 (オーナーの決定で含めない)
- `EntryCell` のキーボードの上の完了 — 選択面ではない別の能力 (オーナーの決定で含めない)
- Cell 固有値と `CellStyle` の段 — Cell ごとに文字を変えたい利用者がいない。あとから互換を保って足せる
- 指定しないときの iOS の月の暦の英語の既定 — 今の表示を保つ (オーナーの決定)
- `skills/` と README の追従 — docs-refresh の責務

## Impact

- **ソース互換**: 通常の呼び出しは保たれる (追加だけで、既定は未指定)。`Theme.init` を古い引数の並びの関数の値として使うコードは対象外。Android の `Theme` は位置で渡す呼び出しと分解宣言を壊さないよう、末尾に足す
- **バイナリ互換**: `Theme` の init / コンストラクタに引数が増えるので、利用側の再コンパイルが要る (同じ形の前例と同じ)
- **挙動**: 2 項目を指定しないアプリの表示と読み上げは変わらない
- **リスク**: iOS が取消と完了を記号で描くかは OS の描画の観測で、契約ではない。判定は色の項目と同じ関数を使うので、OS の描き方が変わったときに直す所は 1 か所になる

## 級: M

公開 API の小さな追加。同じ通り道の `picker-sheet-text-color` をオーナーが M と確定している (`exploration.md`「変更級の推奨」)。

domain: cross
