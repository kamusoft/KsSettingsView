# レビュー結果: android-cellstyle-font-family-ignored (001 回目)

**日付**: 2026-11-30
**判定**: CHANGES_REQUESTED

## サマリー

書体の写し・太さと斜体の重ね方・例外の扱い・bridge の太字は決定事項どおりで、全件テストも通る (3230 件 / 失敗 0)。ただし `toBold()` の書き方が Android Lint の error になり、`./gradlew lint` が失敗する。lint の error はこの 1 件だけで、1 行の直しで 0 件になることを実測した。

## 照合した規約

- handbook `cross/comment-policy.md` (常時): 公開 KDoc (`CellStyle`・`Theme`)・内部 KDoc・テストのコメントを照合。`comment-policy-lint.py` は禁止 0 件
- handbook `cross/test-execution.md` (テストの実行・Robolectric のテスト): 全件を `--rerun-tasks` で実行し、件数を XML から集計
- handbook `cross/local-development-setup.md` (本体のビルド / lint): 「`./gradlew lint`」の手順を実行
- handbook `cross/bridge-doc-comments.md`: Bridge の本体は変わっていないので対象なし (確認のみ)
- handbook `maui/`: `maui/` の層に触れていないので対象なし

ロードしたスキル: ksn-review, kotlin-impl-skill, jetpack-compose-impl-skill
相手の拠り所: 節なし
lessons: `code-review.md` L-001、`test.md` L-001 / L-002、`impl.md` L-006 / L-010 を観点に加えた

## 確認した観点

**ビルドとテスト**
- `./gradlew test --rerun-tasks`: 3230 tests / 0 failures / 0 errors / 0 skipped (本体 1420 × 2、bridge 195 × 2)
- `./gradlew lint`: **失敗** (error 1 件。指摘 1)

**仕様充足 (決定事項との照合)**
- 汎用の 4 種と `FontFamily(Typeface)` が写る。`FontFamily.Default`・未指定・`Font` から作った `FontFamily` は既定の書体に落ち、太さと斜体は効く
- `FontFamily(Typeface)` は無指定なら同じ実体を返し、片方だけの指定では他方に元の値を残す。明示した標準の太さ・立体は元の値を上書きする
- `fontSynthesis` は読まない。ログは出さない
- 太字化の 4 か所はすべて `toBold()` に置き換わり、本体に `Typeface.create(<元>, Typeface.BOLD)` は残っていない
- 含めないもの (リソースの書体・MAUI の登録名・EntryCell の入力欄) に触れていない。Bridge の本体も変わっていない
- deviation の `[付随修正]` (`CellRowWidthAllocationTest` のコメント) は同梱条件に収まる。足場の変更は決定事項への照合結果の 1 行だけで、逆流修正は無い

**resolver を空の `Context` で作る手**
- ui-text 1.9.5 と NuGet の 1.11.4 のバイトコードを突き合わせた。両版とも、構築時に `Context` を使うのは `getApplicationContext()` (保持だけ) と `fontWeightAdjustment` の読み取りである。`LoadedFontFamily` の経路は `AndroidTypefaceWrapper.getNativeTypeface` が中の `Typeface` をそのまま返す。`resolveAsTypeface` の形も両版で同じ
- `FontListFontFamily` は `LoadedFontFamily` への絞り込みで resolver に届かないので、空の `Context` で `Font` を読みに行くことは無い
- 例外: 独自実装は内部の型変換で落ち、`TypefaceRequestCache.runCached` が `Exception` を `IllegalStateException` に包む。受ける型を絞っているのは妥当で、resolver の構築の失敗を黙って既定の書体にすることも無い (`getResources` を外す改変でテストが落ちる)
- `lazy(PUBLICATION)` とプロセス共有の resolver が持つ状態に、Activity の `Context` は含まれない (漏れは無い)

**bind のたびに呼ばれることの費用** (コードの読み取り。所要時間は未計測)
- 未指定・汎用の書体は、従来の `Typeface.create(base, weight, italic)` に名前の表引きが 1 回増えるだけ
- `FontFamily(Typeface)` は共有の LRU を引く 1 回が増える (指摘 3 に残した所見)

**何も書体を指定していない画面**
- 未指定の経路の引数は `Typeface.create(Typeface.DEFAULT, 400, false)` のまま。`toBold()` は、立体の書体では変更前の `Typeface.create(base, BOLD)` と同じ呼び出しになる
- `evidence/` の行の before / after と選択面の after を目で開き、Default の行に差が無いことと、他の要素に異常が無いことを確かめた

**テストの検出力 (改変して実測。復元は shasum の一致と作業ツリーの差分が空であることで確認)**

| 改変 | 落ちたテスト |
|---|---|
| `LoadedFontFamily` は太さ・斜体を重ねず中身を返す | `TextStyleTypefaceTest` 3 件、`KsBridgeThemeTest` 2 件 |
| `LoadedFontFamily` を取り出さない | `TextStyleTypefaceTest` 4 件、`KsBridgeThemeTest` 1 件 |
| 汎用の書体をすべて等幅にする | 2 件 |
| 明示した立体 / 標準の太さより元の値を優先する | 各 1 件 |
| 行の title / description / value / hint を 1 か所ずつ既定の書体に戻す | 各 1 件以上 |
| 空の `Context` から `getResources` を外す | 本体 6 件、bridge 2 件 |
| 太字化の 4 か所 (ホイール・Today・シートのタイトル・確定) を 1 か所ずつ戻す | 各 1 件 |
| Section の Header / Footer を既定の書体に戻す | 1 件 |
| **Root の Header / Footer を既定の書体に戻す** | **0 件 (本体と bridge の debug 全件でも通る。指摘 2)** |
| `DateSelectionSheetTest` の native graphics の指定を外す | 1 件 (コメントの「legacy では斜体を反映しない」と合う) |

**設計品質**
- 変換は 1 か所に閉じ、公開 API・accepted ADR に触れていない。過剰な抽象は無い
- 公開 KDoc に内部用語は無く、効く範囲の記述は実装と一致する。`FontFamily` まわりの旧い契約を語る記述は、リポジトリ内の Kotlin / C# に残っていない

## 指摘事項

### [🟠 Major] `toBold()` が Android Lint の error になり `./gradlew lint` が失敗する

**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt:608`

**問題点**: `Typeface.create(this, style or Typeface.BOLD)` を、Lint は `Flag not allowed here [WrongConstant]` (error) と判定する。`:kssettingsview:lintDebug` が失敗し、handbook の手順にある `./gradlew lint` が通らない (lint を含む `./gradlew build` も同じ理由で止まるはずだが、こちらは未実行)。本体の lint の error はこの 1 件だけで、この差分が持ち込んだ行である。CI は `test` しか走らせないので、CI では見つからない。

**推奨修正** (lint の error 0 件と、`TextStyleTypefaceTest`・`DateSelectionSheetTest`・`PickerSelectionSheetTest`・`KsWheelViewTest` の通過を実測済み。確認後に元へ戻した):

```kotlin
// before
internal fun Typeface.toBold(): Typeface = Typeface.create(this, style or Typeface.BOLD)

// after
internal fun Typeface.toBold(): Typeface =
    Typeface.create(this, if (style and Typeface.ITALIC != 0) Typeface.BOLD_ITALIC else Typeface.BOLD)
```

条件を `isItalic` にすると、`KsWheelViewTest` (legacy graphics) の「斜体の書体では選択中行が斜体のまま太字になる」が落ちる (実測)。`style` で判定する。`@Suppress` や baseline での黙殺は要らない。

### [🟡 Minor] Root の Header / Footer への書体の反映を検出するテストが無い

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/TextStyleTypefaceTest.kt:243` (対象の実装は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SectionAccessoryViewHolders.kt:228`)

**問題点**: exploration は書体が届く経路に Root / Section の Header / Footer の両方を挙げている。しかしテストが bind するのは `SectionTextAccessoryViewHolder` だけで、Root 側の適用を外しても全件が通る。配線そのものはこの差分より前からあるので優先度は低い。

**推奨修正**: 同じテストに Root の Text 用 ViewHolder の bind を足す (同じループで Section と Root の両方を見る)。

### [🔵 Suggestion] (対応不要の所見) `FontFamily(Typeface)` の取り出しはプロセス共有の LRU (16 件) を使う

**該当箇所**: `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt:575-585`

**問題点**: `AndroidTypefaceWrapper` は値の等価を持たず、`createFontFamilyResolver(context)` の resolver はアプリの Compose と同じ `TypefaceRequestCache` を共有する。MAUI のように記述子ごとに `FontFamily(Typeface)` を作る経路で、相異なる指定が 16 を超えると、アプリ側の Compose の解決結果も追い出す。独自実装の `Typeface` では bind のたびに例外が作られる。どちらも表示は変わらず、起きる条件も限られるので、この change で手当てする必要は無い (所要時間は未計測)。描画性能の問題が実測されたときの候補として残す。

**推奨修正**: なし

## アクションプラン

1. 指摘 1 を直し、`./gradlew lint` と `./gradlew test --rerun-tasks` が通ることを確かめる (必須)
2. 指摘 2 の表明を足し、Root 側の適用を外す改変で落ちることを確かめる (推奨)
3. 指摘 3 は対応不要
