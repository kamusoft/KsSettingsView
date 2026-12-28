# レビュー結果: android-radiocell-selected-description-always (001 回目)

**日付**: 2026-12-28
**判定**: CHANGES_REQUESTED

## サマリー

実装は決定事項と deviation.md のとおりで、動きの不具合は見つからなかった。行の再利用・Store からの更新・`RadioCell` の連動・無効の行のどれでも、公開する状態は表示と一致し、RecyclerView が自分の委譲を付けた後も行の委譲は生きている。
残るのはテストの穴が 1 件 (Minor・優先度は高い)。決定事項の「状態の変化を読み上げへ知らせる」が、`CheckboxCell` と `SimpleCheckCell` では知らせる処理を全部消してもテストが通る。

## 照合した規約

- `kasane/handbook/cross/comment-policy.md` (always)
- `kasane/handbook/cross/test-execution.md` (テストの実行と報告、Robolectric のテストの追加)
- `kasane/handbook/cross/runtime-behavior-verification.md` (端末の証跡の確認の参考)
- core・android の handbook の index は無い

ロードしたスキル: ksn-review (実装スキルの追加はなし)
相手の拠り所: 節なし

## 確認した観点

**仕様充足**

- 印から固定の英語の名前が外れ、印は読み上げの対象から外れている。`"Selected"`・`"Checked"` は Android の本体に残っていない
- 行が checkable / checked を公開する。役割は `CheckboxCell` だけが持ち、deviation.md の記録どおり
- 無効の行は、対象に含めると明示したうえで状態を公開する
- 実装のコミットは exploration.md を変えていない。公開 API の変更は無い (足した 2 つの関数は internal)
- 差分は `android/kssettingsview` と change のディレクトリの中に収まっている

**状態のずれ** (一時的な確認用のテストで、読み上げを有効にした実際の一覧に載せて確かめた。確認用のテストは削除済み)

- 80 行を往復でスクロールし、21 個の行の View が使い回される間、のべ 1,369 行で公開する状態が表示すべき値と一致した
- 3 種ともタップで状態の変化を 1 回だけ知らせる。Store からの更新では、`CheckboxCell` と `SimpleCheckCell` が 1 回ずつ知らせる
- 選択を外すのと同時に無効にした行も、無効・checkable・未チェックとして公開する
- 行に付いている委譲は RecyclerView のもの (AndroidX の包み) に替わっているが、元の委譲へ渡され、状態は正しく出る。View が再利用に回った後も同じ
- 変更アニメーションは切ってあり、更新は同じ ViewHolder への再 bind になるので、知らせる行が入れ替わらない

**テスト**

- 全件が成功 (件数は下の表)。足したテストは既存の `BasicCellsTest.kt` にあり、既存のテストとの重なりや、旧い名前を確かめる表明は残っていない
- 待ちは条件で待つ `awaitConvergence` を使い、`test-execution.md` の形に合う
- 改変して落ちるかを確かめた:

| 改変 | 結果 |
|---|---|
| 印を対象から外す処理を消す | 落ちる |
| 行を対象に含める明示を消す | 落ちる |
| `CheckboxCell` の役割を消す | 落ちる |
| 出来事に載せる状態を消す | 落ちる |
| 状態をそのつど読まず、作るときの値で固定する | 落ちる |
| `RadioCell` の変化の知らせを消す | 落ちる |
| `RadioCell` で、変わらないときも知らせる | 落ちる |
| `CheckboxCell` と `SimpleCheckCell` の変化の知らせを全部消す | **落ちない** (指摘 1) |

**見た目とタップの動き**

- 印の大きさ・色・描画と、callback を呼ぶ条件・順序は変わっていない。`CheckboxCell` は値が同じときに `isChecked` を代入しなくなったが、同じ値の代入は何も起こさないので動きは同じ

**設計品質**

- 3 種の共通の処理は 1 ファイルにまとまり、不要に凝った所は無い。accepted の ADR との衝突も無い
- コメントは単独で意味が通り、作業文書への参照や履歴の記述は無い。`comment-policy-lint.py` は禁止 0 件

**証跡**

- 画像と要素の一覧は `evidence/README.md` の説明と合っている。無効の行の発話と実機を確かめていないことも書かれている

**実行したテスト**

| 実行 | 件数 | 結果 |
|---|---|---|
| `test --rerun-tasks` (`lint` と同時に実行) | 3,442 件 (本体 1,522 × 2、bridge 199 × 2) | 失敗 0・エラー 0・スキップ 0 |
| `lint` | — | 成功。変更した 4 ファイルへの指摘は無い |

## 指摘事項

### 1. [🟡 Minor (優先度: 高)] `CheckboxCell` と `SimpleCheckCell` の「状態の変化を知らせる」処理が、テストで守られていない

**該当箇所**: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/BasicCellsTest.kt:1514` (知らせを確かめる唯一のテスト)。守られていない処理は `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CheckboxCellViewHolder.kt:50`・`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CheckboxCellViewHolder.kt:64`・`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/SimpleCheckCellViewHolder.kt:61`

**問題点**: 決定事項は、表示中の行の状態がタップ・値の更新・ほかの `RadioCell` の選択で変わったら知らせる、としている。知らせを確かめるテストは `RadioCell` の Store からの更新だけで、上の 3 か所をすべて消しても `BasicCellsTest` は 84 件とも成功した。`CheckboxCell` は共通の `setChecked` を通らず 2 か所で個別に知らせるので、片方だけ抜ける壊れ方が起きやすい。今の実装は 3 か所とも正しく動いている。タップで知らせることは、`RadioCell` を含む 3 種のどれも表明されていない。

**推奨修正**: 既にある `StateChangeRecordingParent` を使い、次の 2 つを表明に足す。

- 3 種それぞれ、タップで行が 1 回だけ知らせる
- `CheckboxCell` と `SimpleCheckCell` が、値の更新で行から 1 回だけ知らせる

今のテストの一覧に 2 種の行を足すか、`checkableRows()` の行を記録用の親に載せれば足りる。直した後は、上の 3 か所をそれぞれ消して落ちることを確かめる。

## アクションプラン

1. 指摘 1 のテストを足す (本体のコードの変更は要らない)
