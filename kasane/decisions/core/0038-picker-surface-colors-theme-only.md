---
id: 0038
title: 選択面だけで使う色は Theme だけに置き、指定されれば Cell 固有と CellStyle のアクセントの色より優先させる
status: accepted
date: 2026-12-20
---

## Context

PickerCell・NumberPickerCell・TimePickerCell・DatePickerCell の選択面 (行のタップで開く選択の UI) は、取消・確定・「今日」・ホイールで選択中の行の字を、チェックボックス・ラジオ・スイッチと同じアクセントの色で描いていた。アクセントの色は Cell 固有の `accentColor` → `CellStyle.accentColor` → `Theme.cellAccentColor` の順で解決するため、アプリがその色を替えると字以外の部品も一緒に変わり、選択面の字だけを読みやすい色にできなかった。利用者アプリ (復習帳) の配色の見直しで、チェックボックスなどはメインカラー、白い地に載る字は別の濃い色、と分けることが決まり、選択面の字と確定ボタンの色を別に指定する手段が必要になった。

ライブラリの通常の描画属性は、Cell 固有値 → CellStyle → Theme → ライブラリ既定の順で解決する (core/ADR-0009)。選択面の色をこの順に載せると、Picker 系 4 種の Cell すべてと CellStyle に公開 API が増える。

前提: Cell ごとに選択面の色を変えたい利用者は今いない。Cell と CellStyle の項目は、必要になれば既存の呼び出しを壊さずに後から足せる。

## Decision

選択面だけで使う色 (選択面の地に直接載る字・塗りで描く確定ボタンの塗りとその上の字) は `Theme` の項目としてだけ持ち、Cell 固有値と `CellStyle` には持たせない。Native の Bridge と MAUI にも、`Theme` の項目としてだけ通す。

これらの項目は既定を未指定とし、未指定の部位はこの項目が無かったときと同じ色に解決する。指定されたときは、その部位で Cell 固有の `accentColor` と `CellStyle.accentColor` より優先する。標準の解決順では Cell 固有値が Theme より先に効くが、これらの項目はアクセントの色の上書きではなく、役割の別な色の指定だからである。既存の Cell 固有の指定のうち、効く部位を名指しした色 (Android の `DatePickerCell.androidButtonColor`) は今までどおり最優先する。

選択の印・ホイールの帯・カレンダーの選択日の塗りなど、アクセントの色で「選ばれていること」を示す部位はアクセントの色のまま残し、これらの項目の対象にしない。

この決定は、選択面の色を Theme に足すときの置き場の前例になる。選択面の地の色など、後から足す選択面の色も同じ形で置く。

## Alternatives Considered

- **選択面の色の項目を Cell 固有値・`CellStyle`・`Theme` のそれぞれに持たせ、標準の順 (Cell 固有値 → CellStyle → Theme) で解決する**: 却下。Picker 系 4 種の Cell すべてと CellStyle に公開 API が増えるが、Cell ごとに色を変えたい利用者が今いない。必要になれば互換を保って足せる

## Consequences

- 正: 公開 API の増分が `Theme` (と Bridge・MAUI の Theme のプロパティ) の項目だけで済み、Cell と CellStyle の型・DTO は変わらない
- 正: 項目を指定しないアプリの選択面の見た目は変わらない
- 正: 選択面の色を後から足すときに、置き場と優先の規則を決め直さずに済む
- 負: 標準の解決順 (Cell 固有値が Theme より先に効く) と逆向きの規則が style の解決に 1 つ増え、Cell の `accentColor` を指定しても選択面の字がその色にならない場合があることを説明する必要がある
- 負: 同じ画面の中で、Cell ごとに選択面の字や確定ボタンの色を変えられない
- 負: 後から Cell と CellStyle に項目を足すときは、Theme の項目が Cell 固有値より先に効く今の規則との関係を決め直す必要がある

## Revisit When

- Cell ごとに選択面の色を変えたい利用者が現れたとき (Cell と CellStyle に項目を追加的に足す)

---
関連: core/ADR-0009 (Theme と CellStyle を UI 層に置く通常の解決順) / maui/ADR-0004 (片方の OS だけの項目の MAUI での名前)
出典: kasane/changes/archive/2026-12-20-picker-sheet-text-color/exploration.md (課題 / 動機・検討した選択肢の 1・決定事項・ADR 候補) / kasane/changes/archive/2026-12-20-picker-sheet-text-color/proposal.md (What Changes・Non-Goals)
