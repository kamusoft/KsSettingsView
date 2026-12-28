---
id: 0040
title: 選択面の取消と確定の文字は Theme だけでアプリに指定させ、OS が記号で描く操作は記号のまま読み上げに使う
status: accepted
date: 2026-12-28
---

## Context

PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面 (行のタップで開く選択の UI) の取消と確定の文字は、ほとんどの選択面で OS が選んだ言語になり、アプリから指定する方法が無かった。iOS のカレンダー形式だけはアプリの翻訳から引き、同じキーが無ければ英語になる。このため、アプリの中で表示言語を選べるアプリでは、選択面の取消と確定だけがアプリの表示言語と違う言語になる。利用者アプリ (KsAppKMP のリファレンスアプリ) では、日本語の表示なのに iOS のカレンダーを閉じる操作が「Cancel」「Done」と出た。

選択面の中の文字のうち、「今日」は `DatePickerCell.todayText` でアプリが渡せる。月・曜日・午前と午後の言語は OS の言語と地域に従うと決まっている (core/ADR-0035)。iOS 26 以降は、OS が取消と完了を文字でなく記号 (✕ と ✓) で描く場合がある。

前提: アプリの表示言語は全部の Cell で同じで、Cell ごとに取消と確定の文字を変えたい利用者は今いない。Cell の項目は、必要になれば互換を保って後から足せる。

## Decision

選択面の取消と確定の文字は、`Theme` の項目としてだけアプリに指定させる。日付・時刻・数・一覧の選択面すべてに同じ指定を効かせ、Cell 固有値と `CellStyle` には持たせない。Native の Bridge と MAUI にも `Theme` の項目としてだけ通す。選択面だけで使う色を `Theme` だけに置いた決定 (core/ADR-0038) と同じ置き場である。

既定は未指定とし、未指定の操作は、項目が無かったときと同じ文字で表示する。ライブラリは翻訳した文字を持たず、言語を切り替えて新しい文字を渡すのはアプリの役目とする。

OS が取消と完了を記号で描くときは記号のまま残し、指定した文字は読み上げの名前に使う。指定で変わるのは文字の中身だけで、操作の見た目は OS に任せるためである。

月・曜日・午前と午後の言語は対象にしない。これらは core/ADR-0035 のとおり OS の言語と地域に従う。

## Alternatives Considered

- **Cell ごとの項目も足す**: 却下。アプリの表示言語は全部の Cell で同じで、Cell ごとに変えたい利用者がいない。あとから互換を保って足せる
- **月・曜日・午前と午後の言語も指定できるようにする**: 却下。core/ADR-0035 (アプリ独自の言語設定は参照しない) の改訂になる。文字の数が多く、文字列の指定にも向かない
- **対象を日付と時刻の選択面だけにする**: 却下。数と一覧の選択面も同じ操作を持ち、同じ画面の中で言語が混ざる
- **OS が記号で描く操作を、指定があれば文字のボタンに替える**: 却下。OS の見た目から外れ、指定で変わるのが文字の中身だけではなくなる

## Consequences

- 正: アプリの中で表示言語を選べるアプリが、選択面の取消と確定をアプリの表示言語に揃えられる
- 正: 公開 API の増分が `Theme` (と Bridge・MAUI の Theme のプロパティ) の項目だけで済み、Cell と `CellStyle` の型は変わらない
- 正: 指定しないアプリの表示と読み上げは変わらない
- 負: 月・曜日・午前と午後は OS の言語のままなので、アプリの表示言語が OS と違うと、1 つの選択面の中で言語が混ざる
- 負: OS が記号で描く環境では、指定した文字は画面に出ず、アプリから文字のボタンに変えることもできない
- 負: 表示言語を切り替えるアプリは、切り替えのたびに新しい文字の `Theme` を渡し直す必要がある
- 負: 同じ画面の中で、Cell ごとに取消と確定の文字を変えられない

## Revisit When

- Cell ごとに取消と確定の文字を変えたい利用者が現れたとき (Cell の項目を追加的に足す)
- 月・曜日・午前と午後の言語もアプリが指定できるようにするとき (core/ADR-0035 の改訂とあわせて決め直す)

---
関連: core/ADR-0038 (選択面だけで使う色を Theme だけに置く決定。置き場の前例) / core/ADR-0035 (月・曜日・午前と午後の言語の決まり) / android/ADR-0005 (Android の操作の文字は OS のリソースを使う。指定しないときの既定として残る)
出典: kasane/changes/archive/2026-12-28-picker-action-text-override/exploration.md (課題 / 動機・検討した選択肢・決定事項・ADR 候補) / kasane/changes/archive/2026-12-28-picker-action-text-override/proposal.md (What Changes・Non-Goals)
現行照合: 2026-12-28 確認。両 OS の `Theme` (`ios/Sources/KsSettingsViewUI/Theme.swift`・`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt`) と MAUI の `SettingsView` だけが 2 項目を持つ。記号のまま読み上げの名前だけを替える分岐は `ios/Sources/KsSettingsViewUI/PickerActionBarButton.swift`、未指定と空文字を OS の文字に戻す分岐は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SheetChrome.kt` にある。判定: 維持
自動承認: ksn-autopilot backlog-20261228 (2026-12-28、オーナー未確認)
