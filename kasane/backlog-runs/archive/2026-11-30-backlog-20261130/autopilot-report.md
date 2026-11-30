# 自律実行の報告: backlog-20261130 (2026-11-30)

起点: `develop` の `06e08c5` / 統合ブランチ: `autopilot/backlog-20261130` / 止めた理由: 全項目完了
項目: 完了 3 / 保留 0 / ksn-conductor の起動 6 回 / 予算の上限 9 回

## 完了条件
| # | 条件 | 判定 | 根拠 |
|---|---|---|---|
| 1 | 対象の各項目の状態表の行が `完了` か `保留` | 満たす | 状態表の 3 行とも `完了` |
| 2 | 統合確認のビルドとテストが統合ブランチの先頭で通り、所要時間の上限に収まる | 満たす | `c4926cf` で iOS 1210 件・Android 3230 件・MAUI 624 件、失敗 0。3 分 10 秒 / 上限 6 分 (この後のコミットは報告書だけ) |

## 項目ごとの結果
| 項目 (change-id) | 級 | 結果 | 原因と直し方 | レビュー / verify | マージの SHA |
|---|---|---|---|---|---|
| ios-transition-coordinator-use-after-free | S | 完了 | 戻る遷移の終わり際に現れた画面が、終わった遷移の情報へ 0.08 秒後に問い合わせて落ちていた。待ちの後に取り直すようにした。iOS 4 版のシミュレータで各 10 回起こし、落ちた回数は修正前が 27.0 で 9・26.0 で 8・18.6 で 6・17.5 で 5、修正後はどれも 0 | APPROVED (2 回目) / 対象外 (S 級) | `b8eddc0` |
| ios-customcell-arrow-not-restored-after-enable | S | 完了 | SwiftUI の更新の中から行を更新すると、フェードで挿入された矢印が遷移の出発点 (透明) に留まる OS 側の挙動が原因。矢印の出し入れから遷移を外した (1 行)。自動の 72 手順のうち、4 版とも修正前 54・修正後 0 | APPROVED (1 回目) / 対象外 (S 級) | `2cb3480` |
| android-cellstyle-font-family-ignored | S | 完了 | 書体と斜体が変換で捨てられていた。汎用 4 種・Typeface から作った書体・斜体が、行・Header / Footer・選択面の文字に効くようにした | APPROVED (2 回目。1 回目の指摘は lint の error と、テストの不足) / 対象外 (S 級) | `ce788cb` |

## オーナーに判断してほしいこと

### 私設フィードのアクセストークンを再発行するか
- 位置: Android の書体の項目。実装と 2 回のレビューは済み、蒸留も終わっている
- 発見: 1 回目のレビューのワーカーが、Gradle のキャッシュの場所を調べる途中で `~/.gradle/gradle.properties` を表示し、私設フィードのアクセストークン (`kamusoftFeedPat`) の値がツールの出力 (この Mac の会話の記録) に残った。委任にもパッケージにも無い操作だった
- 既知の材料: ワーカーの報告では、値は使わず、成果物・コマンド・外部への送信に含めていない。メインは、この項目の差分とコミットメッセージにトークンらしい形の値が無いことを確かめた (値そのものは見ていないので、値との突き合わせはしていない)。2 回目のレビューと以後の担当には、リポジトリの外の設定ファイルを開くことを禁じた
- 選択肢と推奨: 再発行する (推奨。手間は小さく、記録に残った値が無効になる) / そのまま使う (会話の記録を見られる人がいれば、フィードにアクセスされ得る)
- 決めないとどうなるか: 止まっている作業は無い。会話の記録にある値が有効なまま残る

### CustomCell の content の中で後から現れる View が描かれない件を起票するか
- 位置: iOS の矢印の項目。矢印は直っていて、この件は前倒しの判断 (矢印に閉じて直す) の外
- 発見: 利用者の content の中の `if` で後から現れる View も、矢印と同じ原因で、場所だけ取って描かれないまま残る。修正後の最小アプリで、iOS 17.5・18.6・26.0・27.0 で 18 手順中 15 再現した (`ios/Sources/KsSettingsViewUI/CustomCellView.swift:75`)
- 既知の材料: 利用側で、その View に `.transition(.identity)` を付ければ避けられる見込み (矢印では確認済み、content では未確認)。ライブラリで直すには、全 Cell の更新の仕組みを変える必要がある見込み。concepts に今の挙動を書いた
- 選択肢と推奨: 起票して探索する (推奨。利用者に見える不具合で、直し方の設計が要る) / 文書で回避策を案内するだけにする (回避策の確認は要る) / 見送る
- 決めないとどうなるか: 今の挙動のまま残る

## 確かめてほしい自動の決定 (覆すコストの高い順)
- 覆すコストが高・中の決定は無い。低の決定が 9 件 (自律判断ログの `[決定]` の行)
- 自動承認した ADR: なし
- 自動照合した画面 (オーナー未確認。媒体は蒸留で消したので、マージのコミットから取り出す):
  - android-cellstyle-font-family-ignored: 行と日付シートの書体・斜体の前後 (`git show ce788cb:kasane/changes/android-cellstyle-font-family-ignored/evidence/cell-rows-fonts-after.png` ほか 3 枚)
  - ios-customcell-arrow-not-restored-after-enable: 矢印の前後 (`git show 2cb3480:kasane/changes/ios-customcell-arrow-not-restored-after-enable/evidence/plans-ios27-after.png` ほか 5 枚)
- 実機で確かめてほしいこと (前倒しの判断で報告の後に回したもの): 通常の戻る・エッジスワイプの完了・エッジスワイプの取り消しで、押下色の消え方が今までと変わらないこと。シミュレータでは 27.0 で前後が同じ、26.0 は修正後に 3 操作とも想定どおり、17.5 は通常の戻るだけ、18.6 は見ていない。前後の画像は `git show b8eddc0:kasane/changes/ios-transition-coordinator-use-after-free/evidence/pop-before-after.png` ほか 2 枚
- クラッシュのテストは、下調べの案 (テスト用の親画面が偽の遷移情報を返す) が実測で使えないと分かり、本体に internal の差し替え口 (`resolveTransitionCoordinator`) を足す案に替えた

## 次にやること
- 統合ブランチをレビューし、`develop` へマージする。起点は手元の `develop` で、`origin/develop` の 5 コミット (撮影用の画面) は入っていない (手元の `develop` は `origin/develop` より 16 コミット先行・5 コミット遅れ)
- 実機での押下色の確認 (上の 3 操作)
- 修正版を出した後: ColorAnalyzer で版を上げ、ログイン → アカウントの画面 → その他へ戻る流れを実機で確かめる。KsAppKMP のリファレンスアプリで矢印を確かめる。MAUI 版の iOS などで同じクラッシュが出ていたかは確かめていない
- 昇格待ちの教訓: `out-of-repo-config-opened-during-investigation` (調べものの途中でリポジトリの外の設定ファイルを開いた。critical。行き先の候補は読み取りを拒否する権限設定か hook) → ksn-lesson の昇格モード
- 関連リポジトリへの起票の候補: なし
- 担当が見つけた問題 (起票していない。起票するならオーナーが ksn-explore の簡易起票で):
  - 上の「判断してほしいこと」の、CustomCell の content の中で後から現れる View の件
  - Android: `Font(R.font.x)` などのリソースの書体が効かず、既定の書体になる (`EffectiveStyle.kt:545`。前倒しの判断で対象外にしたもの。KDoc に明記済み)
  - Android: MAUI の登録名 (`ConfigureFonts` の別名) の書体が既定の書体になる (`KsBridgeFont.kt:38`。MAUI アプリでの再現はしていない)
  - Android: EntryCell の入力欄に `valueTextFont` の書体と大きさが効かない (`EntryCellViewHolder.kt:232`)
  - iOS: 既存のテストが 18.6 で 3 件、17.5 で 9 件落ちる (今回の修正を外しても同じ。27.0 と 26.0 は全件成功。実アプリで誤動作するかは未確認。テスト名は archive の review-001.md)
- 見送り: ADR は 3 件とも選別の基準に当たらず起票していない。`concepts/core/styling/style-resolution.md` は散文が 1 万字を超えていて、分けるなら「既定色と外観の追随」を別の概念にする
- 標準スクリプトの更新 (`f1894b3`: `identity-lint.py`・`doc-structure-lint.py`・`.githooks/pre-commit`) が統合ブランチに入っている。config の欠落キー (`autopilot`・`second-opinion.fallback`) は ksn-update で追記できる
- `doc-structure-lint.py` は起点から 3 件の違反で落ちる (`kasane/roadmaps/maui-support/`)。今回書いた文書の違反は 0
- concepts が変わったので、利用者向け文書 (`skills/`・README) の追従は docs-refresh を依頼したときに行う
- 項目を個別に取り消すなら、統合ブランチで実装のマージ (`git revert -m 1 <マージの SHA>`) と、その項目の蒸留コミット (クラッシュ `2ba57ba` / 矢印 `694fc32` / 書体 `8cc56e2`) の両方を revert する
- 片付け: 統合ブランチを `develop` へマージした後、ksn-autopilot に「起票消化の記録をアーカイブして」
