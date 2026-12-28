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

調査 (ksn-autopilot 2026-12-28、起点 c87b7fe):

- 上の表の文字の出どころは、今のコードでも同じ。Android のシート型 4 種は 1 つのヘッダーを共有する (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SheetChrome.kt:197`・`:226`)。カレンダー型は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialog.kt:379`・`:387` で、作る所は行のタップ (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/DatePickerCellViewHolder.kt:101`) と、画面の作り直しのあとの提示し直し (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:1447`) の 2 か所
- iOS は、ツールバー (`ios/Sources/KsSettingsViewUI/EmbeddedPickerToolbar.swift:74`)・一覧 (`ios/Sources/KsSettingsViewUI/PickerListViewController.swift:141`)・月の暦 (`ios/Sources/KsSettingsViewUI/DatePickerCalendarSheetController.swift:136`) の 3 か所
- iOS の標準の項目に文字を足したときの出方を、使い捨てのアプリで実測した (iOS 18.6 / 26.0 / 27.3 の Simulator、ナビゲーションバーと `UIToolbar` の両方。iOS 26.0 と 27.3 は Info.plist の `UIDesignRequiresCompatibility` が true の場合も)。読み上げの名前は 18.6 と 27.3 で要素の一覧から読んだ

| 作り方 | 文字で描く OS (18.6、設定が true の 26.0) | 記号で描く OS (26.0、27.3) |
|---|---|---|
| 標準の項目に `title` を入れる | 無視される (OS の「Cancel」「Done」のまま) | 無視される (記号も読み上げも変わらない) |
| 標準の項目に `accessibilityLabel` を入れる | 見た目は OS の文字のまま、読み上げの名前だけが変わる | 記号のまま、読み上げの名前だけが変わる |
| 文字の項目 (`.plain` / `.done`) にする | 指定した文字が、標準の項目と同じ書体と太さで出る | 記号でなく文字入りのボタンになる |

## 検討した選択肢 (却下案と理由を含む)

- 月・曜日・午前と午後の言語 (Locale) も指定できるようにする: 却下。core/ADR-0035 (アプリ独自の言語設定は参照しない) の改訂になる。文字の数が多く、文字列の指定にも向かない
- Cell ごとの項目も足す: 却下。アプリの表示言語は全部の Cell で同じで、Cell ごとに変えたい利用者がいない。あとから互換を保って足せる
- 対象を日付と時刻だけにする: 却下。数と一覧の選択面も同じ操作を持ち、同じ画面の中で言語が混ざる
- iOS 26 以降の記号を、指定があれば文字のボタンに替える: 却下。OS の見た目から外れ、指定で変わるのが文字の中身だけではなくなる
- iOS の標準の項目に `title` を入れて済ませる: 却下。どの OS でも無視される (上の実測)
- 指定が無いときの iOS の月の暦の英語も直す: 却下。未指定なら今の表示のままにする

## 決定事項

- アプリが指定した文字列で上書きできるプロパティを用意するなどして対応する (2026-12-28、オーナー)
- `Theme` だけに `pickerCancelText` / `pickerConfirmText` (未指定が既定) を足し、日付・時刻・数・一覧の選択面すべてに効かせる。MAUI は `PickerCancelText` / `PickerConfirmText` (2026-12-28、オーナー — 委任状の前倒しの判断)。ADR 候補
- 未指定なら今の表示のまま (iOS の月の暦の英語の既定も変えない)。空文字は未指定と同じに扱う (2026-12-28、オーナー — 同上)
- iOS 26 以降の記号 (✕ と ✓) は記号のままにし、指定した文字は読み上げに使う (2026-12-28、オーナー — 同上)
- 月・曜日・午前と午後の言語と、`EntryCell` のキーボードの完了は含めない (2026-12-28、オーナー — 同上)
- モックは要らない。指定したときに変わるのは文字の中身だけ (2026-12-28、オーナー — 同上)
- 自律決定 (ksn-autopilot、根拠: 優先順の 1・4 — 記号は記号のまま、触る所を少なく): iOS のツールバーと一覧は、記号で描かれるなら標準の項目に読み上げの名前を付け、文字で描かれるなら指定した文字の項目に替える。どちらで描かれるかは、色の項目で使っている今の判定 (`ios/Sources/KsSettingsViewUI/Theme.swift:465`) を使い回す
- 自律決定 (ksn-autopilot、根拠: 優先順の 2 — `DatePickerCell.todayText` の前例): 空文字を未指定とみなすのは選択面を組み立てるときで、`Theme`・Bridge・MAUI は指定された値をそのまま運ぶ。空白だけの文字は指定として扱う
- 自律決定 (ksn-autopilot、根拠: 優先順の 2 — core/ADR-0038): 表示中の選択面に `Theme` の変更が届くかは、色の項目と同じで変えない (次に開いた選択面から新しい文字になる)
- 蒸留時に反映: decisions (core) — 選択面の操作の文字は `Theme` だけに置く (下の ADR 候補)

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

- 未起票: 選択面の操作 (取消・確定) の文字は `Theme` だけに置き、未指定なら OS の文字のまま、iOS の記号は記号のまま読み上げにだけ使う (色の core/ADR-0038 と同じ置き場)。android/ADR-0005 の「操作の文字は OS のリソース」は、未指定のときの既定としてそのまま残る
- 今回は要らない: 月・曜日などの言語もアプリが指定できるようにするなら、core/ADR-0035 (アプリ独自の言語設定は参照しない) の改訂が要る

## 未決の論点

なし

## UI 素材 (ui/references/ の一覧と注釈)

なし

## 変更級の推奨: M

公開 API の小さな追加 (iOS / Android の `Theme`・Bridge・MAUI に文字列 2 項目)。触る能力の数だけを見れば L の「複数能力横断」にも見えるが、同じ通り道・同じ能力の数の `picker-sheet-text-color` (2026-12-20) をオーナーが M と確定しており、委任状の推定級も M。アーキテクチャ・データ形式・外部連携には触れず、未指定なら何も変わらない。
