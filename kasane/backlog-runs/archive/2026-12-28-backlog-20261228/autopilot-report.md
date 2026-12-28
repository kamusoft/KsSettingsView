# 自律実行の報告: backlog-20261228 (2026-12-28)

起点: `develop` の `b6e6a62` / 統合ブランチ: `autopilot/backlog-20261228` / 止めた理由: 全項目完了
項目: 完了 5 / 保留 0 / ksn-conductor の起動 10 回 / 予算の上限 15 回

## 完了条件
| # | 条件 | 判定 | 根拠 |
|---|---|---|---|
| 1 | 対象の各項目の状態表の行が `完了` か `保留` | 満たす | 状態表の 5 行とも `完了` |
| 2 | 統合確認のビルドとテストが統合ブランチの先頭で通り、所要時間の上限に収まる | 満たす | `dc16528` で iOS 1334 件・Android 3480 件・MAUI 648 件、失敗 0。3 分 20 秒 / 上限 6 分 (この後のコミットは記録と報告書だけ) |

## 項目ごとの結果
| 項目 (change-id) | 級 | 結果 | 原因と直し方 | レビュー / verify | マージの SHA |
|---|---|---|---|---|---|
| android-content-update-lost-on-successive-submit | S | 完了 | 反映が済む前に次の更新が届くと、先の更新の通知が捨てられていた。まだ通知していない Cell をためて、最後の反映のあとにまとめて通知するようにした。DSL・Store・MAUI が通る 1 か所で直した。消してすぐ同じ id で入れ直すと古い中身が残る、同じ仕組みの穴も直した | APPROVED (1 回目) / 対象外 (S 級) | `cc0e92c` |
| picker-action-text-override | M | 完了 | `Theme` に `pickerCancelText` / `pickerConfirmText` (MAUI は `PickerCancelText` / `PickerConfirmText`) を足し、一覧・数・時刻・日付の選択面でアプリの文字を出せるようにした。指定しなければ今の表示のまま。iOS 26 以降の記号は記号のままで、文字は読み上げに使う | APPROVED (4 回目。相方のレビューの指摘で 2 回直し、テストを 1 回足した) / VALID | `cf84148` |
| ios-description-clipped-after-safe-area-narrows-row | S | 完了 | 高さを測った後に左右のセーフエリアが変わっても、測り直していなかった。幅が違えば 1 回だけ測り直すようにした。iPad でサイドバーを出すと、見えている文字 26 個のうち 16 個が切れていたのが 0 個になった。iOS 17.5 で横向きから縦に戻すとタイトルが消える、別の原因の不具合も直した | APPROVED (1 回目) / 対象外 (S 級) | `3ae8857` |
| ios-customcell-content-inserted-view-not-drawn | S | 完了 | SwiftUI 側の挙動が原因。現れる View に `.transition(.identity)` を付ければ iOS 17.5・18.6・26.0・27.3 で描かれると確かめ、`CustomCell` の説明コメントで案内した。ライブラリの動きは変えていない | APPROVED (2 回目) / 対象外 (S 級) | `8956d7f` |
| android-radiocell-selected-description-always | S | 完了 | 選択の印に固定の英語の名前が常に付いていた。印を読み上げの対象から外し、行が選択の状態を伝えるようにした (`RadioCell`・`SimpleCheckCell`・`CheckboxCell`)。TalkBack の実際の発話で前後を確かめ、見た目は画素の単位で変わっていない | APPROVED (2 回目) / 対象外 (S 級) | `f6e3a0c` |

## 所要時間と見張り
| 項目 | 所要 | 最長のワーカー | 見張りの知らせ (続行 / 絞った / 止めた) | 何があったか |
|---|---|---|---|---|
| 5 項目 (順に 18・72・33・21・32 分) | 各 120 分以内 | ksn-reviewer 7 分 | なし | — |

見張りが効いていなかった区間: なし

## 片付け
- 残した worktree: この実行のものは無し (前からある `.claude/worktrees/autopilot-backlog-20261130` と `.claude/worktrees/ksn-drift-deep-6118e0` は、この実行のものではないので触っていない)
- ゴミ箱に入れた DerivedData: なし (worktree の中に作り、worktree と一緒に消えた)

## 確かめてほしい自動の決定 (覆すコストの高い順)
| 決定 | 項目 | 根拠 | 覆すコスト | 記録 |
|---|---|---|---|---|
| core/ADR-0040: 選択面の取消と確定の文字は `Theme` だけで指定させ、OS が記号で描く操作は記号のまま読み上げに使う | picker-action-text-override | 前倒しの判断・委任状の自動承認 | 高 (公開 API・ADR) | `kasane/decisions/core/0040-*.md` |
| 開いている選択面の文字は変えず、次に開いた選択面から効く。1 行に並ばない長い文字の表示は保証しない | picker-action-text-override | 今の `Theme` の扱いに揃えた | 中 (公開の説明に書いた) | `kasane/changes/archive/2026-12-28-picker-action-text-override/specs/cell-types-input/spec.md` |

- 覆すコストが低の決定は、自律判断ログの `[決定]` の行
- 自動承認した ADR: core/ADR-0040 (上の表)
- 自動照合した画面 (オーナー未確認。媒体は蒸留で消したので、マージのコミットから取り出す):
  - 選択面の文字: `git show cf84148:kasane/changes/picker-action-text-override/ui/verification/ios-18-off-on.png` ほか 6 枚。Android の月の暦の 1 行化は撮影の後に入れたので、その分は撮り直していない (撮った文字は元から 1 行に収まっている)
- 実際の環境で確かめてほしいこと:
  - KsAppKMP のリファレンスアプリで、「同期の状態」の 4 つの症状が消えることと、選択面の文字を指定できること (修正版を入れた後。今回はライブラリ側だけで確かめた)
  - Android の読み上げ: 日本語の TalkBack・実機・無効の行
  - 選択面の文字の読み上げ (TalkBack・VoiceOver) の実際の発話

## 次にやること
- 統合ブランチをレビューし、`develop` へマージする。手元の `develop` は `origin/develop` より 10 コミット先行していて、push していない
- 担当が見つけた問題 (起票していない。起票するならオーナーが ksn-explore の簡易起票で):
  - iOS: `RadioCell`・`SimpleCheckCell`・`CheckboxCell` に、選択の状態を VoiceOver へ伝える指定が見当たらない (コードで確認、VoiceOver では未確認)
  - Android: メインスレッド以外から `SettingsRootStore.replaceCells` と `insertCell` を続けて呼ぶと、足した行が画面に二重に出る (一時のテストで 1 回再現。別スレッドから呼んでよいかは公開の説明に無い。`KsSettingsView.kt:846`)
  - Android: 幅 320dp・文字の拡大率 2.0・「今日」つきの月の暦で、「OK」がほぼ見えなくなる (一時のテストで測定。`DateCalendarDialog.kt:372`)
  - Android: 右端の矢印の印に固定の英語の名前「Disclosure indicator」が付く (コードで確認、発話は未確認。`CommandCellViewHolder.kt:74` ほか 5 か所)
  - Android: キーボードの上キーで焦点を戻すと 1 行飛ばすことがある (Sample で確認。原因は未調査)
- 既存の起票への追加の情報:
  - `maui-ios-apps-crash-on-ios27-without-scene`: IntegrationHost (iOS) も iOS 27.3 で起動直後に落ちると分かった (起票では未確認だった)
  - `ios-footer-height-stays-after-width-grows`: 今回の iOS の修正は Cell の行だけに効き、Footer には効かない
- 利用者向け文書 (`skills/`・README) の追従: 選択面の文字の 2 項目と、CustomCell の避け方がまだ無い。docs-refresh を依頼したときに行う
- KsAppKMP 由来の残り 1 件 (`android-ripple-alpha-differs-by-os-version`): 知識として残す件なので対象外にした。ksn-concept で concepts に書く
- 昇格待ちの教訓: `worker-scratch-dir-shared-across-workers` (count 3 で閾値に達した)・`out-of-repo-config-opened-during-investigation` (critical、以前からの持ち越し) → ksn-lesson の昇格モード
- 関連リポジトリへの起票の候補: なし
- 見送り: ADR は S 級の 4 件とも起票していない。`concepts/core/styling/style-resolution.md` (散文 14,779 字) の分割と、`handbook/cross/test-execution.md` の描画モードの表への文字の折り返しの 1 行は提案だけ
- `doc-structure-lint.py` は `kasane/roadmaps/maui-support/` の既存の違反 3 件で落ちる (起点の 4 件から 1 件減った)
- 標準スクリプト `scripts/doc-structure-lint.py` の更新 (`3b0a94c`) が統合ブランチに入っている。config の欠落キー (`autopilot`・`concepts`・`second-opinion.fallback`) は ksn-update で追記できる
- 項目を個別に取り消すなら、統合ブランチで実装のマージ (`git revert -m 1 <マージの SHA>`) と、その項目の蒸留コミットの両方を revert する。蒸留コミットは、上の表の順に `20e230f`・`3a2a602`・`c0dacd0`・`1e54220`・`c72c3fe`
- 片付け: 統合ブランチを `develop` へマージした後、ksn-autopilot に「起票消化の記録をアーカイブして」
