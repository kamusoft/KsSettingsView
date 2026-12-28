# 自律判断ログ: backlog-20261228

開始: 2026-12-28 / 起点 `develop` `b6e6a62`

- 2026-12-28 — [点検] 事前点検 OK (レーン 2、iOS シミュレータ 27.3・26.0・18.6・17.5 と Android エミュレータ API 36 を各レーンに 1 台、統合確認 3 分 52 秒 / 上限 6 分。担当の worktree でも iOS 1314・Android 3408・MAUI 643 件が全件成功。見張りの知らせ・送信・ワーカーだけの停止も確かめた)。標準スクリプト `doc-structure-lint.py` を配布元に揃えた — 根拠: preflight.md 1〜8 / 覆すコスト: 低 (点検の記録) / 記録: —
- 2026-12-28 — [点検] 統合確認の 3 本 (iOS・Android・MAUI) は、委任状と同じコマンドを並べて流す (互いに依存しないため。流すテストは同じ) — 根拠: オーナー側の設定からの指示 (遅いコマンドを分けて同時に流す) / 覆すコスト: 低 / 記録: —
- 2026-12-28 — [点検] iOS Simulator の操作ツールは担当の経路で許可されず使えない。画面の確認は mobile-mcp と `simctl` で行う (確認済み) — 根拠: preflight.md 7 / 覆すコスト: 低 / 記録: —
- 2026-12-28 — [点検] MAUI の検証ホスト (iOS) は iOS 27.3 で起動直後に落ちる (既存の起票 `maui-ios-apps-crash-on-ios27-without-scene` と同じ症状。IntegrationHost も落ちると分かった)。ビルドには Xcode 27.0 の指定が要る。MAUI の iOS の確認は 26.0 で行う — 根拠: preflight.md 7 / 覆すコスト: 低 / 記録: —
- 2026-12-28 — [点検] 起点で `doc-structure-lint.py` に既存の違反が 4 件ある (`kasane/concepts/core/styling/cell-row-layout.md` と `kasane/roadmaps/maui-support/`)。蒸留では自分が書いた文書の違反だけを見る — 根拠: preflight.md 7 / 覆すコスト: 低 / 記録: —
- 2026-12-28 android-content-update-lost-on-successive-submit [起動] 担当を起動 (レーン 1) — 根拠: — / 覆すコスト: — / 記録: —
- 2026-12-28 picker-action-text-override [起動] 担当を起動 (レーン 2) — 根拠: — / 覆すコスト: — / 記録: —
