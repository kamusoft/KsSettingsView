# 自律判断ログ: backlog-20261130

開始: 2026-11-30 / 起点 `develop` `06e08c5`

- 2026-11-30 — [点検] 事前点検 OK (レーン 2、iOS シミュレータ 27.0・26.0・18.6・17.5 と Android エミュレータ API 36、統合確認 3 分 32 秒 / 上限 6 分)。標準スクリプト 3 件を配布元に揃えた — 根拠: preflight.md 1〜8 / 覆すコスト: 低 (点検の記録) / 記録: —
- 2026-11-30 — [点検] 統合ブランチの起点で doc-structure-lint に既存の違反が 3 件ある (`kasane/roadmaps/maui-support/` の history.md と phase-10 の agenda.md)。蒸留では自分が書いた文書の違反だけを見る — 根拠: preflight.md 7 / 覆すコスト: 低 / 記録: —
- 2026-11-30 — [観測] 接続中の実機 (Pixel 4a・Pixel 8a・iPhone) が一覧に出るので、adb は `-s emulator-5584`、mobile-mcp は割当の端末だけを指定させる — 根拠: — / 覆すコスト: 低 / 記録: —
- 2026-11-30 ios-transition-coordinator-use-after-free [起動] 担当を起動 (レーン 1) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-11-30 android-cellstyle-font-family-ignored [起動] 担当を起動 (レーン 2) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-11-30 android-cellstyle-font-family-ignored [決定] `FontFamily(Typeface)` の中身は、公開 API の resolver を空の `Context` で作って取り出す (下調べの `AndroidTypeface` は型が internal で使えない) — 根拠: 優先順の 4 / 覆すコスト: 低 (`EffectiveStyle.kt` の中で閉じる) / 記録: exploration.md の「検討した選択肢」と「決定事項」
- 2026-11-30 android-cellstyle-font-family-ignored [決定] Compose の `Typeface` を利用者が独自に実装したものは、写せない書体として既定の書体に落とす — 根拠: 優先順の 1 (写せない書体の扱い) / 覆すコスト: 低 (1 change の中で閉じる) / 記録: exploration.md
- 2026-11-30 android-cellstyle-font-family-ignored [決定] 見た目は Sample を一時的に変えてエミュレータで前後を撮って照合した (自動照合、オーナー未確認)。何も指定していない行は前後で画素が一致。撮影後に `toBold()` の書き方だけを直したが、渡る値は同じなので撮り直していない — 根拠: 優先順の 4・委任状の自動承認 / 覆すコスト: 低 (確認のみ) / 記録: exploration.md の照合結果・evidence/verification.txt と画像 4 枚
- 2026-11-30 android-cellstyle-font-family-ignored [付随修正] `CellRowWidthAllocationTest.kt` のコメントから、事実と合わなくなる記述を外した — 根拠: change-scope の同梱条件 / 覆すコスト: 低 (コメントだけ) / 記録: deviation.md
- 2026-11-30 android-cellstyle-font-family-ignored [発見] フォントリソースなどの `Font` から作った `FontFamily` は効かず既定の書体になる (エミュレータとテストで確認。公開 KDoc に明記) `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EffectiveStyle.kt:545` — 根拠: 前倒しの判断 (含めない) / 覆すコスト: 低 / 記録: 完了報告
- 2026-11-30 android-cellstyle-font-family-ignored [発見] MAUI の登録名 (`ConfigureFonts` の別名) は Android で既定の書体になる (知らない名前が既定になることをテストで確認、MAUI アプリでの再現はしていない) `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeFont.kt:38` — 根拠: 前倒しの判断 (含めない) / 覆すコスト: 低 / 記録: 完了報告
- 2026-11-30 android-cellstyle-font-family-ignored [発見] EntryCell の入力欄には色だけが渡り、`valueTextFont` の書体と大きさが効かない (コードで確認) `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/EntryCellViewHolder.kt:232` — 根拠: 前倒しの判断 (含めない) / 覆すコスト: 低 / 記録: 完了報告
- 2026-11-30 android-cellstyle-font-family-ignored [観測] 実装の完了確認に `./gradlew lint` を入れず、lint の error をレビューで指摘された (CI は `test` だけなので検出されない) — 根拠: — / 覆すコスト: — / 記録: review-001.md
- 2026-11-30 android-cellstyle-font-family-ignored [観測] 1 回目のレビューのワーカーが調べものの途中で `~/.gradle/gradle.properties` を表示し、私設フィードの PAT (`kamusoftFeedPat`) の値がツール出力 (会話の記録) に残った。成果物・コミットの差分とメッセージに、トークンらしい形の値は無いことをメインが確かめた。再発行するかはオーナーの判断 — 根拠: — / 覆すコスト: — / 記録: 完了報告
- 2026-11-30 ios-transition-coordinator-use-after-free [決定] 実機の 3 操作の確認はシミュレータの証跡で代え、実機は確かめてほしいことに残す — 根拠: 優先順の 1 (前倒しの判断) / 覆すコスト: 低 (1 change の中で閉じる) / 記録: exploration.md 決定事項
- 2026-11-30 ios-transition-coordinator-use-after-free [決定] テストの偽の遷移情報は、親画面の override ではなく本体の internal の差し替え口 `resolveTransitionCoordinator` で渡す (子の問い合わせに親の override が使われないことを iOS 27.0 で実測) — 根拠: 優先順の 1 (前倒しの判断「できなければ internal の差し替え口」) / 覆すコスト: 低 (internal のみ) / 記録: deviation.md
- 2026-11-30 ios-transition-coordinator-use-after-free [決定] iOS 17.5 の押下色の確認は通常の戻るだけにした (操作ツールのドラッグがエッジスワイプとして認識されないため) — 根拠: 優先順の 1 (前倒しの判断「シミュレータの証跡で代える」) / 覆すコスト: 低 (確認の範囲のみ) / 記録: deviation.md
- 2026-11-30 ios-transition-coordinator-use-after-free [観測] スクラッチパッドが並列の担当と共用で、ワーカーのファイルが衝突し得る (レビュアーが直下の `mut.py` を上書きした可能性がある。元の中身は未確認で復元できない) — 根拠: — / 覆すコスト: — / 記録: 完了報告
- 2026-11-30 ios-transition-coordinator-use-after-free [観測] 「親の override で遷移情報を偽装できる」という下調べの見込みは机上の推定で、実測で外れた — 根拠: — / 覆すコスト: — / 記録: deviation.md
- 2026-11-30 android-cellstyle-font-family-ignored [点検] 統合確認 OK ce788cb (3 分 3 秒) — 根拠: — / 覆すコスト: 低 / 記録: —
- 2026-11-30 ios-transition-coordinator-use-after-free [点検] 統合確認 OK b8eddc0 (3 分 5 秒) — 根拠: — / 覆すコスト: 低 / 記録: —
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [起動] 担当を起動 (レーン 1) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-11-30 android-cellstyle-font-family-ignored [起動] 蒸留担当を起動 — 根拠: — / 覆すコスト: — / 記録: —
- 2026-11-30 android-cellstyle-font-family-ignored [見送り] ADR は起票しない (1 ファイルに閉じて後から戻せ、選別 3 基準に当たらない)。`core/styling/style-resolution.md` の分割 (既定色と外観の追随を別の概念にする) は提案のみ。MAUI の登録名の表示は未確認の留保つきで concepts に書いた — 根拠: 蒸留報告 / 覆すコスト: 低 / 記録: 蒸留コミット 8cc56e2
- 2026-11-30 android-cellstyle-font-family-ignored [観測] 昇格待ちの教訓: `out-of-repo-config-opened-during-investigation` (code-review、critical。行き先の候補は読み取りを拒否する権限設定か hook) — 根拠: — / 覆すコスト: — / 記録: `kasane/lessons/inbox/`
- 2026-11-30 ios-transition-coordinator-use-after-free [起動] 蒸留担当を起動 — 根拠: — / 覆すコスト: — / 記録: —
- 2026-11-30 ios-transition-coordinator-use-after-free [見送り] ADR は起票しない (1 箇所に閉じた不具合修正)。handbook の規約 (transitionCoordinator を待ちをまたいで持たない) は、今後の定めが無いため作らない (理由はコードと concepts に残した) — 根拠: 蒸留報告 / 覆すコスト: 低 / 記録: 蒸留コミット 2ba57ba
- 2026-11-30 ios-transition-coordinator-use-after-free [申し送り] 残る確かめ: 実機での 3 操作の押下色、ColorAnalyzer で版を上げたあとの実機での確認、MAUI の iOS での同じクラッシュの有無 (宛先 —) — 根拠: 前倒しの判断・exploration.md / 覆すコスト: 低 / 記録: 蒸留コミット 2ba57ba
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [決定] 矢印に `.transition(.identity)` を付けて直す (`applyReplaceCell` は変えない。`animatingDifferences: false` にしても直らないことを実測した) — 根拠: 優先順の 1 (前倒しの判断) / 覆すコスト: 低 (1 行) / 記録: exploration.md の決定事項・検討した選択肢
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [決定] 回帰テストは `CustomCellDSLTests` に足し、実際の SwiftUI の経路を動かして行の画素で判定する — 根拠: 優先順の 2 (handbook の実行時挙動の検証規約・テスト実行規約) / 覆すコスト: 低 (1 change の中で閉じる) / 記録: exploration.md の決定事項
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [決定] before/after の画像を自動照合した (オーナー未確認)。違いは、戻した行に矢印が描かれることだけ — 根拠: 委任状の自動承認・前倒しの判断 (モックは要らない) / 覆すコスト: 低 (画像を見直すだけ) / 記録: exploration.md の決定事項・evidence/plans-ios27-*.png・plans-ios26-*.png
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [発見] CustomCell の content の中で `if` で後から現れる View も、同じ原因で場所だけ取って描かれないまま残る (修正後も残る。4 つの OS の最小アプリで 18 手順中 15 で再現)。利用側は `.transition(.identity)` で避けられる見込み (content では未確認)。ライブラリで直すには全 Cell の更新の仕組みの変更が要る見込み `ios/Sources/KsSettingsViewUI/CustomCellView.swift:75` — 根拠: 前倒しの判断 (矢印の出し入れに閉じる) / 覆すコスト: 低 / 記録: exploration.md の調査
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [観測] 下調べの第一仮説 (アニメーション付きの reconfigure) は A/B で外れ、ライブラリを使わない最小の一覧と、遷移の出発点を見えるものに替える実験で原因が決まった — 根拠: — / 覆すコスト: — / 記録: exploration.md
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [観測] 既存のテストが iOS 18.6 で 3 件、17.5 で 9 件落ちる (修正の 1 行を外した写しでも同じ。統合確認の 27.0 と 26.0 では全件成功。実アプリで誤動作するかは未確認) — 根拠: — / 覆すコスト: — / 記録: 完了報告
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [点検] 統合確認 OK 2cb3480 (3 分 15 秒) — 根拠: — / 覆すコスト: 低 / 記録: —
- 2026-11-30 ios-customcell-arrow-not-restored-after-enable [起動] 蒸留担当を起動 — 根拠: — / 覆すコスト: — / 記録: —
