# 委任状: backlog-20261228

承認: 2026-12-28 オーナー

## 種類
起票消化

## 対象 (起票消化のみ)
| 項目 (change-id) | 推定級 | 触る範囲の見当 | 前倒しの判断 | 承認済みモック |
|---|---|---|---|---|
| android-content-update-lost-on-successive-submit | S | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/KsSettingsListAdapter.kt`・`android/kssettingsview/src/test/` | 推奨どおり (2026-12-28)。先に失敗するテストで再現を取る。直す場所は `KsSettingsListAdapter` の 1 か所で、まだ通知していない Cell の id をためておき、最新の世代の commit でまとめて通知する。DSL・Store・MAUI に同時に効かせる。`areContentsTheSame` で内容を比べる案は採らない (android/ADR-0012 で却下済み)。通知はスクロール命令の再開より前に済ませる今の順序を保つ。公開 API は変えない | |
| picker-action-text-override | M | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/` の Theme・選択面 4 種・暦、`ios/Sources/KsSettingsViewUI/` の Theme・ツールバー・一覧・月の暦、両 OS の Bridge、`maui/KsSettingsView.Maui/`・`maui/macios/`・`maui/KsSettingsView.Maui.Tests/` | 推奨どおり (2026-12-28)。`Theme` だけに `pickerCancelText` / `pickerConfirmText` (未指定が既定) を足し、日付・時刻・数・一覧の選択面すべてに効かせる。MAUI は `PickerCancelText` / `PickerConfirmText`。未指定なら今の表示のまま (iOS の月の暦の英語の既定も変えない)。空文字は未指定と同じに扱う。iOS 26 以降の記号 (✕ と ✓) は記号のままにし、指定した文字は読み上げに使う。月・曜日・午前午後の言語は含めない (core/ADR-0035 は改訂しない)。`EntryCell` のキーボードの完了も含めない。指定したときに変わるのは文字の中身だけなので、モックは要らない | |
| ios-description-clipped-after-safe-area-narrows-row | S | `ios/Sources/KsSettingsViewUI/KsListCellBase.swift`・`ios/Tests/KsSettingsViewUITests/` | 推奨どおり (2026-12-28)。比率を指定した行で働く測り直しを、指定の無い行にも広げる。対象は全部の行。測ったときと配置したときの幅が違うときに 1 回だけ測り直す。幅の配分と折り返しは変えない。モックは要らない (切れていた行が必要な高さになるだけ) | |
| ios-customcell-content-inserted-view-not-drawn | S | `ios/Sources/KsSettingsViewUI/CustomCell.swift` の doc コメント・`ios/Tests/KsSettingsViewSwiftUITests/`・`kasane/concepts/core/cells/custom-cell.md` (蒸留) | 推奨どおり (2026-12-28)。content の中の View に `.transition(.identity)` を付けると避けられるかを確かめ、避けられれば doc コメントと concepts で案内する。ライブラリの更新の仕組みは変えない。iOS 17.5・18.6・26.0・27 系のどれかで避けられなければ、試した条件を記録して保留にする | |
| android-radiocell-selected-description-always | S | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/` の `RadioCellViewHolder.kt`・`SimpleCheckCellViewHolder.kt`・`CheckboxCellViewHolder.kt`、`android/kssettingsview/src/test/` | 推奨どおり (2026-12-28)。3 種の Cell とも、印を読み上げの対象から外し、行に checkable / checked を持たせる (`PickerSelectionSheet` の候補行と同じ作り)。見た目は変えない。iOS は含めない。TalkBack の実際の発話を確かめられなければ、確かめてほしいことに残す | |

## 完了条件
| # | 条件 | 確かめ方 |
|---|---|---|
| 1 | 対象の各項目の状態表の行が `完了` か `保留` | 状態表 |
| 2 | 統合確認のビルドとテストが統合ブランチの先頭で通り、所要時間の上限に収まる | 下の統合確認のコマンド |

## 判断の優先順
1. この委任状に書いた方針 (「対象」の表の前倒しの判断を含む) と、exploration.md の決定事項のうち「自律決定」の印の無いもの
2. accepted の ADR・handbook の規約・concepts の記述
4. 元に戻しやすく、触るファイルが少ない案
5. 1〜4 で案が並んだら ksn-advise の助言を材料に決める

プロジェクト固有の方針: Android のコードを触る項目は、完了の前に `./gradlew lint` も通す (前回の起票消化で、CI に無い lint の error がレビューで見つかったため)。

## 任せない判断
- ゴール / 非ゴール・前提の変更
- 取り消せない操作 (データの削除・本番環境への適用・外部への公開や送信・課金)
- 秘密情報 (認証情報・鍵・トークン) の作成と入力
- 公開 API・データ形式の破壊的変更
- accepted の ADR の改訂 (supersede・amends)
- 関連リポジトリ (`relations` の相手) への書き込み
- 1 変更に収まらない・進行中のロードマップのゴールと重なる (ロードマップの議論が要る)
- 正解を結果を見ながら決める調整型 (ksn-live の領分)

## 自動承認
蒸留での ADR の accepted 化と、UI の最終承認 (自動照合) の記録を、ksn-autopilot の担当が行うことを許可する。権限の判定に拒否されたものは承認待ちとして残し、報告の後にオーナーが承認する。

## 検証手段と端末
| 用途 | 端末の種類 | 台数 | 使うフェーズ |
|---|---|---|---|
| iOS の再現・解消・目視 | iOS シミュレータ (27.3・26.0・18.6・17.5 を、レーンごとに各 1 台、専用に作る。起動は使うときだけ) | 8 | iOS を触る 3 項目 |
| Android の目視・読み上げの情報 | Android エミュレータ (API 36、レーンごとに 1 台、専用に作る) | 2 | Android を触る 3 項目 |
| 統合確認 | iOS シミュレータ (27.3、専用に作る) | 1 | 統合確認 |

統合確認: ビルド `テストのコマンドに含む` / テスト `(cd ios && xcodebuild test -scheme KsSettingsView -destination 'platform=iOS Simulator,id=<割当の識別子>' -collect-test-diagnostics never) && (cd android && ./gradlew --console=plain test --rerun-tasks) && dotnet test maui/KsSettingsView.Maui.Tests/KsSettingsView.Maui.Tests.csproj` / 所要時間の上限: 6 分
worktree の準備: `なし`

## 予算
- ksn-conductor の起動回数の上限 (1 回の実行あたり): 15 (フェーズ担当・蒸留担当・修正フェーズ・再起動を含む)
- 並列数: 2
- 止める条件: 同じ担当 (同じ起動) の停止報告が、同じ論点・同じ Requirement で 2 回続いたら、その項目を保留にする / 統合確認で同じテストが 2 回続けて落ちたら、全体を止める

## 禁止事項
- `skills/`・README・`openspec/` を触らない (利用者向け文書の追従は docs-refresh でオーナーが行う)
- Sample への恒久の画面追加をしない (一時の変更は確認後に戻す)
- 版の更新・リリース・push をしない
- リポジトリの外の、資格情報を持つ設定ファイルを開かない
- 割当の無い端末 (起動中のほかのエミュレータ・シミュレータ・実機) を操作しない
