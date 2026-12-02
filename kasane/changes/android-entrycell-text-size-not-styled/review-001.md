# レビュー結果: android-entrycell-text-size-not-styled (001 回目)

**日付**: 2026-12-02
**判定**: APPROVED

## サマリー
Android の `EntryCell` の入力欄に、色に加えて valueText の書体 (`valueTextTypeface`) と大きさ (`valueTextSizeSp`) を bind のたびに渡す実装で、exploration.md の決定事項 (解決順・未指定時 17sp・placeholder も同じ値・公開 API 不変・再利用で残らないことのテスト) を満たしている。伏せ字の行の等幅の例外は deviation.md の合意どおりに実装され、判定はフレームワークの `TextView` の伏せ字の判定と同じ組み合わせになっている。全テスト成功、evidence/ の修正前後の画像は提出コードの見た目と対応しており、Critical / Major の指摘は無い。

## 照合した規約
- comment-policy.md (always)
- test-execution.md (テストを実行するとき・テスト結果を報告するとき・Android の Robolectric のテストを書くとき)
- lessons: code-review.md (重点観点 L-001)・process.md (L-003 証跡の実在と提出コードとの対応、L-009 付随修正の記録、L-010 作業ツリーの扱い)・test.md (L-001 往復の遷移)
- 照合した決定: android/ADR-0001 (`setInputType` は変化時のみ代入)・android/ADR-0004 (光学中央)・android/ADR-0014 (フォーカス中の入力欄が値の正)
- 照合した概念: `kasane/concepts/core/styling/style-resolution.md` (valueText の解決順と Android の font の写し)

ロードしたスキル: ksn-review (パッケージの指定どおり。code-review / domain の追加スキルは無し)
相手の拠り所: 節なし

## 確認した観点

**仕様充足 (合意スコープ)**
- 入力欄に `effective.valueTextTypeface` / `effective.valueTextSizeSp` を渡している (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EntryCellViewHolder.kt:243-248`)。解決順は既存の `EffectiveStyle.from` (CellStyle → Theme の valueText → Theme の title → 既定) をそのまま使い、未指定なら `titleTypeface` と `titleSizeSp` (既定 17sp) に落ちる (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt:156-163`)
- placeholder (hint) は `EditText` の paint で描かれるため、同じ書体・大きさに従う。別の項目は作っていない
- 公開 API の変更なし (KDoc の書き換えのみ)。iOS・MAUI は未変更
- bind のたびに代入しており、再利用で前の行の値が残らない。`setTypeface` / `setTextSize` は同値なら TextView 側で再レイアウトしないため、打鍵ごとの再 bind でも負担にならない。`setInputType` は呼ばないので IME の再起動 (android/ADR-0001) にも触れない
- 伏せ字の例外 (deviation.md の [乖離]): `isMaskedPasswordInputType` (`EntryCellViewHolder.kt:437-445`) は文字・Web・数字のパスワードの 3 通りで、フレームワークの伏せ字の判定と同じ組み合わせ。`inputType` の代入のあとで書体を決めるので、パスワード → 通常の行へ切り替えるとき、フレームワークが既定の書体に戻したあとで valueText の書体が載る。大きさは伏せ字の行でも valueText に従う
- 足場 (exploration.md) は範囲 `7687a65..HEAD` で書き換えられていない
- 無断の仕様逸脱は無い。diff のファイルはすべて、決定事項が挙げた範囲か deviation.md の行に挙がっている (L-009)

**付随修正**
- `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellStyle.kt:25-27` の型の KDoc と `CellStyle.kt:33` の `@property valueTextColor` は、同じファイルの公開 KDoc を、この change で変わった契約に合わせる数行の修正で、同梱の条件に収まる。内容は実装と一致する (伏せ字の行の扱いも書かれている)
- 旧い記述「入力欄には効かない」の残り: android の本体・bridge・MAUI のソースを検索し、ほかに残っていないことを確かめた。concepts の記述 (`kasane/concepts/core/styling/style-resolution.md:69`) は「蒸留時に反映」として送られており範囲外

**テスト**
- `./gradlew test --rerun-tasks` (JDK 21): BUILD SUCCESSFUL。kssettingsview 1427 件 × 2 variant、kssettingsview-bridge 195 件 × 2 variant、計 3244 tests / 0 failures / 0 errors。追加の 7 件 (`TextStyleTypefaceTest` の「EntryCell の…」) が debug の結果に含まれることを確かめた
- 決定事項が求めるテスト (書体を指定しない行・指定した行・再利用) がそろっている。CellStyle / Theme の valueText / Theme の title の 3 段の解決、指定あり → なし → あり の往復 (test.md L-001)、伏せ字 ↔ 通常の行の往復、`isPassword` と数字のパスワードの `keyboardType` の 2 経路を固定している (`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/TextStyleTypefaceTest.kt:265-387`)
- 回帰の検出力: 修正前は入力欄に大きさを渡さないので 17sp の表明が落ち、伏せ字の判定を常に偽・常に真にするとそれぞれ伏せ字の行・通常の行のテストが落ちる組み立てになっている (静的に読んで確認。争点ではないためミューテーションの実測はしていない)
- 置き場: 書体の写しを扱う既存の `TextStyleTypefaceTest` に足しており、change ごとのクラスを作っていない。旧い振る舞い (入力欄に font が効かない・18sp) を表明する既存のテストは無い (`editText.typeface` / `editText.textSize` を検索して確認)
- Robolectric の描画の限界: 表明は `Typeface` の字幅と `textSize` の値で、描画結果の画素には頼っていない

**証跡 (process.md L-003)**
- `evidence/inputcells-entry-before.png` / `evidence/inputcells-entry-after.png` が実在し、撮影条件は `evidence/conditions.txt` にある
- 提出コードとの対応: 修正後の画像で、題名「ニックネーム (callback)」の "callback" と placeholder「callback 経路で更新」の "callback" の幅がほぼ同じ (約 165px と約 162px)。修正前は placeholder の側が約 172px で、18/17 の比に合う。入力済みの値 (名前・メール・電話) も修正後は小さくなっている
- 伏せ字の行: 修正後も点の間が空いている (10 個の点の間隔は約 24px、修正前は約 26px)。等幅を残した結果と合う
- valueText の font を指定した行は Sample に無く、画像に写っていない。conditions.txt がそのことと、ユニットテストで確かめたことを明記しており、証跡の範囲は明示されている

**設計品質**
- accepted ADR・handbook の規約に反していない。android/ADR-0014 (フォーカス中の値の扱い) の経路には触れていない
- オーバーエンジニアリングなし (公開 API を増やさず既存の解決結果を流しただけ)
- コメントは単独で読める。外部文書の ID への依存なし。現在形で書かれている (comment-policy)
- 入力検証・機密情報: 伏せ字の行の見た目を保つ配慮があり、伏せ字の扱い自体 (`PasswordTransformationMethod`) は変えていない

## 指摘事項

### 🔵 Suggestion 蒸留時の記述で「伏せ字」と「見えるパスワード」を区別する
**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EntryCellViewHolder.kt:437-445`、`deviation.md:5`
**問題点**: フレームワークは `TYPE_TEXT_VARIATION_VISIBLE_PASSWORD` (伏せ字にしないパスワード) にも等幅の書体を付けるが、実装はこの組み合わせを伏せ字として扱わず、valueText の書体で上書きする。点が出ない入力なので合意 (「伏せ字の行だけ等幅」) どおりで、実装の不備ではない。ただし deviation.md の「inputType がパスワード (伏せ字) の行」を蒸留で concepts に写すとき「パスワードの行は等幅」と縮めると、見えるパスワードの行の実際の挙動とずれる。あわせて、伏せ字の行では valueTextFont の太さ・斜体も効かない (`Typeface.MONOSPACE` の標準のまま) ことも記述に含めると正確になる
**推奨修正**: 蒸留で `core/cells/input-cells.md` に書くとき、例外の対象を「点で伏せる 3 通り (文字・Web・数字のパスワード)」とし、見えるパスワードは valueText の書体に従うこと、伏せ字の行で効くのは大きさだけであることを書く。コードの修正は要らない

## アクションプラン
1. (蒸留時、任意) 上の Suggestion を concepts の記述に反映する。実装側の修正は不要
