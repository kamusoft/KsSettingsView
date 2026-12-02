# Exploration: android-entrycell-text-size-not-styled

## 課題 / 動機

起票元: ../ReviewNote/kasane/concepts/features/kmp-books-and-learning.md

Android の `EntryCell` の入力欄の字の大きさを、利用者が指定する口が無い。

- 入力欄は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EntryCellViewHolder.kt` の `create` で `EditText(ctx)` として作られ、字の大きさを設定していない。そのため、同梱テーマの `EditText` の既定の大きさで描かれる
- `Theme`・`CellStyle`・Cell のどれにも、入力欄の字の大きさの項目が無い。`EffectiveStyle` の `valueTextSizeSp` は `valueText` の字の大きさで、`EntryCell` は `valueText` を持たない
- placeholder (hint) は色だけを解決していて、字の大きさは入力欄と同じになる

利用側で起きていること (復習帳の KMP 版。KsSettingsView 0.1.0-beta.10、KsAppKMP 1.0.20 経由):

- カテゴリー・マイスケジュール・学習の登録の画面で、Android の入力欄の字が、題名の行や iOS の同じ画面より大きく見える。オーナーが画面テストの画像の確認で指摘した (2026-12-02)
- 学習の登録のメモでは、入力例 (placeholder) が長く、末尾が切れる
- 復習帳は回避策を入れていない (`../ReviewNote/kasane/roadmaps/kmp-migration/autopilot-log.md` の `[関連]` の行)

提案する対応 (判断は KsSettingsView に委ねる):

- 入力欄の字の大きさを、ほかの字と同じく Cell 固有値 → `CellStyle` → `Theme` → 同梱の既定の順で解決する項目を足す。既定は今の見た目を変えない値か、iOS の `EntryCell` と同じ段階に合わせる値か
- placeholder の字の大きさも同じ値に従うか、別の項目にするか

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: なし / 未起票: なし)

## 未決の論点

- 未探索 (簡易起票)
- iOS の `EntryCell` の入力欄の字の大きさの決まり方と、そろえるべきか
- 既定を変えると、既存の利用者 (色しらべ・KsAppKMP のリファレンスアプリ・復習帳) の基準の画像が変わる

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
