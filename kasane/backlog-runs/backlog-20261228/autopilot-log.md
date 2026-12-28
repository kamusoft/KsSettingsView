# 自律判断ログ: backlog-20261228

開始: 2026-12-28 / 起点 `develop` `b6e6a62`

- 2026-12-28 — [点検] 事前点検 OK (レーン 2、iOS シミュレータ 27.3・26.0・18.6・17.5 と Android エミュレータ API 36 を各レーンに 1 台、統合確認 3 分 52 秒 / 上限 6 分。担当の worktree でも iOS 1314・Android 3408・MAUI 643 件が全件成功。見張りの知らせ・送信・ワーカーだけの停止も確かめた)。標準スクリプト `doc-structure-lint.py` を配布元に揃えた — 根拠: preflight.md 1〜8 / 覆すコスト: 低 (点検の記録) / 記録: —
- 2026-12-28 — [点検] 統合確認の 3 本 (iOS・Android・MAUI) は、委任状と同じコマンドを並べて流す (互いに依存しないため。流すテストは同じ) — 根拠: 実行環境からの指示 (遅いコマンドを分けて同時に流す) / 覆すコスト: 低 / 記録: —
- 2026-12-28 — [点検] iOS Simulator の操作ツールは担当の経路で許可されず使えない。画面の確認は mobile-mcp と `simctl` で行う (確認済み) — 根拠: preflight.md 7 / 覆すコスト: 低 / 記録: —
- 2026-12-28 — [点検] MAUI の検証ホスト (iOS) は iOS 27.3 で起動直後に落ちる (既存の起票 `maui-ios-apps-crash-on-ios27-without-scene` と同じ症状。IntegrationHost も落ちると分かった)。ビルドには Xcode 27.0 の指定が要る。MAUI の iOS の確認は 26.0 で行う — 根拠: preflight.md 7 / 覆すコスト: 低 / 記録: —
- 2026-12-28 — [点検] 起点で `doc-structure-lint.py` に既存の違反が 4 件ある (`kasane/concepts/core/styling/cell-row-layout.md` と `kasane/roadmaps/maui-support/`)。蒸留では自分が書いた文書の違反だけを見る — 根拠: preflight.md 7 / 覆すコスト: 低 / 記録: —
- 2026-12-28 android-content-update-lost-on-successive-submit [起動] 担当を起動 (レーン 1) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-12-28 picker-action-text-override [起動] 担当を起動 (レーン 2) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-12-28 android-content-update-lost-on-successive-submit [決定] 表示中の Cell を削除してすぐ同じ id で入れ直すと古い中身が残る、同じ仕組みの穴も一緒に直した (起票には無かったが、テストと画面で再現した) — 根拠: 優先順の 4 (同じファイルの同じ仕組みの中で数行で閉じる) / 覆すコスト: 低 (1 change の中で閉じる) / 記録: exploration.md の決定事項
- 2026-12-28 android-content-update-lost-on-successive-submit [決定] ためるのは表示中の Cell の id だけにした。挿入した直後に内容を更新した行には、今まで重ねて出ていた内容の通知が出なくなる (挿入のときに最新の内容で表示される) — 根拠: 優先順の 2 (android/ADR-0012) / 覆すコスト: 低 (1 change の中で閉じる) / 記録: exploration.md の決定事項
- 2026-12-28 android-content-update-lost-on-successive-submit [決定] レビューの任意の指摘 (`ContentUpdatePayloadTest` のクラスの説明に、足したテストの範囲を 1 文足す) は入れていない — 根拠: 優先順の 4 (説明文だけで、動作に関わらない) / 覆すコスト: 低 (1 文) / 記録: review-001.md
- 2026-12-28 android-content-update-lost-on-successive-submit [発見] メインスレッド以外から `SettingsRootStore.replaceCells` と `insertCell` を続けて呼ぶと、足した行が画面に二重に出る (以前からある問題。レビュアーが一時のテストで 1 回再現。メインスレッドからは起きない。別スレッドから呼んでよいかは公開の説明に書かれていない) `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsView.kt:846` — 根拠: 完了報告 / 覆すコスト: 低 / 記録: review-001.md
- 2026-12-28 android-content-update-lost-on-successive-submit [点検] 所要 18 分 (最長のワーカー: ksn-reviewer 6 分) — 根拠: 完了報告 / 覆すコスト: — / 記録: —
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [起動] 担当を起動 (レーン 1) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-12-28 android-content-update-lost-on-successive-submit [点検] 統合確認 OK cc0e92c (3 分 8 秒) — 根拠: — / 覆すコスト: 低 / 記録: —
- 2026-12-28 android-content-update-lost-on-successive-submit [起動] 蒸留担当を起動 — 根拠: — / 覆すコスト: — / 記録: —
- 2026-12-28 android-content-update-lost-on-successive-submit [見送り] ADR は起票しない (`android/ADR-0012` の範囲の中の、1 ファイルに閉じた可逆な修正)。`ContentUpdatePayloadTest` のクラスの説明への 1 文の追記は、蒸留ではコードを変えないため入れていない — 根拠: 蒸留報告 / 覆すコスト: 低 / 記録: 蒸留コミット 20e230f
- 2026-12-28 android-content-update-lost-on-successive-submit [観測] 以前から昇格待ちの教訓: `out-of-repo-config-opened-during-investigation` (critical) が inbox に残っている — 根拠: 蒸留報告 / 覆すコスト: — / 記録: `kasane/lessons/inbox/`
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [決定] 比べる値を、主行の幅から「左右のセーフエリアを除いた行の幅」に替え、比率の指定に関わらず同じ判定にした — 根拠: 優先順の 1 (前倒しの判断「推奨どおり」)・4 / 覆すコスト: 低 (1 ファイルの内部の判定) / 記録: exploration.md
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [決定] 固定の高さの行は判定を分けない (測り直しても高さは変わらない) — 根拠: 優先順の 1・4 / 覆すコスト: 低 (条件を 1 つ足すだけ) / 記録: exploration.md
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [付随修正] iOS 17.5 で、横向きで末尾まで送ってから縦に戻すと、多くの行で title が見えず description も切れたまま残る不具合を直した — 根拠: 優先順の 4・change-scope.md の同梱条件 (原因は幅の違いとは別だが、症状と触るファイルが同じ) / 覆すコスト: 低 (補助の関数 1 つ) / 記録: deviation.md
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [観測] 起票の「横向きなどで起きる」は推測で、iPhone の横向きだけでは再現しなかった。実アプリで条件を探したことで、本当の発生画面 (iPad のサイドバーの開閉) と、別の原因の iOS 17.5 の不具合が見つかった — 根拠: 完了報告 / 覆すコスト: — / 記録: evidence/measurements.txt
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [点検] 所要 33 分 (最長のワーカー: ksn-reviewer 5 分) — 根拠: 完了報告 / 覆すコスト: — / 記録: —
- 2026-12-28 ios-customcell-content-inserted-view-not-drawn [起動] 担当を起動 (レーン 1) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [点検] 統合確認 OK 3ae8857 (3 分 4 秒) — 根拠: — / 覆すコスト: 低 / 記録: —
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [起動] 蒸留担当を起動 — 根拠: — / 覆すコスト: — / 記録: —
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [見送り] ADR は起票しない (1 ファイルの内部の判定に閉じた可逆な修正)。`TitleWrappingTests.swift` の冒頭の説明への 1 文の追記は、蒸留ではコードを変えないため入れていない。`cell-row-layout.md` のこの change と関わらない節の用語と補足は直していない (ksn-concept の手入れの候補) — 根拠: 蒸留報告 / 覆すコスト: 低 / 記録: 蒸留コミット c0dacd0
- 2026-12-28 ios-description-clipped-after-safe-area-narrows-row [申し送り] 宛先 —: 起票済みの `ios-footer-height-stays-after-width-grows` が、この change と「まとめて直せるか」を未決の論点に挙げている。この change が効くのは `KsListCellBase` を使う Cell の行だけで、Footer には効かない — 根拠: 蒸留報告 / 覆すコスト: 低 / 記録: 蒸留コミット c0dacd0
