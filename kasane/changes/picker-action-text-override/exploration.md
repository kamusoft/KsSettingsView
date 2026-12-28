# Exploration: picker-action-text-override

## 課題 / 動機

起票元: ../KsAppKMP/kasane/changes/archive/2026-12-28-reference-sync-demo/ui/brief.md

アプリの中で表示言語を選べるアプリで、日付と時刻の選択面の文字だけが、アプリの表示言語と違う言語になる。アプリから文字を指定する方法が無い。

- 見つけた場面: KsAppKMP のリファレンスアプリの、同期のデモの項目の編集 (2026-12-27、KsSettingsView 0.1.0-beta.15)。日本語の表示なのに、iOS の月の暦を閉じる操作が「Cancel」「Done」と出た。Android も、暦と時刻の選択の文字が端末の言語になった
- 今の扱い: リファレンスアプリは、iOS の日付の選択を回して選ぶ形に替えて避けている。Android は許容差異にしている

文字の出どころは 2 種類ある (コードで確かめた)。

| 文字 | 出どころ | 場所 |
|---|---|---|
| iOS の月の暦の「Cancel」「Done」 | `NSLocalizedString`。アプリの翻訳に同じキーが無ければ、英語のまま出る | `ios/Sources/KsSettingsViewUI/DatePickerCalendarSheetController.swift` |
| iOS のツールバーと一覧の選択面の、キャンセルと完了 | `UIBarButtonItem` の標準の項目。言語は UIKit が決める | `ios/Sources/KsSettingsViewUI/EmbeddedPickerToolbar.swift`・`PickerListViewController.swift` |
| Android のキャンセルと OK | `android.R.string.cancel`・`android.R.string.ok` | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SheetChrome.kt`・`DateCalendarDialog.kt` |
| 月・曜日・年月の並び・午前と午後 | OS の言語と地域 (core/ADR-0035) | iOS は `UserInterfaceLocale`、Android は `primaryLocale()` |

「今日」の操作は、`DatePickerCell.todayText` でアプリが文字を渡せるので、この問題は無い。

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

- アプリが指定した文字列で上書きできるプロパティを用意するなどして対応する (2026-12-28、オーナー)

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

- 未起票: 月・曜日などの言語もアプリが指定できるようにするなら、core/ADR-0035 (アプリ独自の言語設定は参照しない) の改訂が要る

## 未決の論点

- 未探索 (簡易起票)
- キャンセルと確定の文字は文字列で上書きできるが、月・曜日・午前と午後は数が多く、文字列の指定には向かない。言語 (Locale) を指定するプロパティも足すか、今の決まりのまま端末の言語にするか
- プロパティを `Theme` に置くか、Cell ごとにも置くか。アプリの表示言語は全部の Cell で同じなので、`Theme` に 1 回書けば済む形が合いそうに見える
- 対象を日付と時刻だけにするか、同じ操作を持つ数の選択と一覧の選択にも効かせるか
- iOS 26 以降で、標準の項目が文字でなく記号で出る所 (`PickerListViewController`) に文字列を指定したとき、文字で出すか、読み上げだけに使うか
- 指定が無いときは、今の表示のままにする。iOS の月の暦だけは、日本語の端末でも英語になりうるので、既定も直すか
- MAUI のプロパティにも足すか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
