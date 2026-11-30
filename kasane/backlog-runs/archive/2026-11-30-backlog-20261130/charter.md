# 委任状: backlog-20261130

承認: 2026-11-30 オーナー

## 種類
起票消化

## 対象 (起票消化のみ)
| 項目 (change-id) | 推定級 | 触る範囲の見当 | 前倒しの判断 | 承認済みモック |
|---|---|---|---|---|
| ios-transition-coordinator-use-after-free | S | `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift`・`ios/Tests/KsSettingsViewUITests/CellTouchFeedbackTimingTests.swift` | 推奨どおり (2026-11-30)。exploration.md の決定事項 (案 A) のとおり直す。実機の確認はシミュレータの証跡で代え、実機の 3 操作 (戻る・スワイプ完了・スワイプ取り消し) は完了報告の確かめてほしいことに残す。テストは、テスト用の親画面が偽の遷移情報を返す形で、決定の 4 分岐と取り消しを固定する (できなければ本体に internal の差し替え口を足す)。クラッシュは Sample に一時的に遷移先を足し、シミュレータで修正前後を比べて、確認後に戻す (本体での再現が取れなければ、試した条件を記録してテストの証跡で進める) | |
| ios-customcell-arrow-not-restored-after-enable | S | `ios/Sources/KsSettingsViewUI/CustomCellHostedContent.swift`・`ios/Sources/KsSettingsViewUI/CustomCellView.swift`・`ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift`・`ios/Tests/` | 推奨どおり (2026-11-30)。使い捨ての最小アプリをシミュレータで動かして再現を取ってから直す。再現できなければ直さずに、試した条件を記録して保留。矢印の出し入れに閉じて直し、全 Cell の更新の仕組み (`applyReplaceCell`) を変えないと直らなければ保留。矢印の出入りは即時でよく、モックは要らない (不具合の解消の範囲)。OS 側の不具合だったときはライブラリの中で回避し、原因と OS の範囲を記録する。iOS 26.0 と 27.0 で再現と解消、17.5 と 18.6 は解消を確かめる | |
| android-cellstyle-font-family-ignored | S | `android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/`・`android/kssettingsview/src/test/`・`android/kssettingsview-bridge/src/test/` | 推奨どおり (2026-11-30)。写す書体は汎用の 4 種 (Monospace / Serif / SansSerif / Cursive) と `FontFamily(Typeface)`。写せない書体は既定の書体に落とし、太さと斜体は効かせ、ログは出さず、範囲を KDoc に書く (concepts は蒸留)。`FontFamily(Typeface)` には太さと斜体を重ね、指定の無い側は元の Typeface の値を残す。斜体は写し、太字化で斜体を落とす 4 か所も直す。`fontSynthesis` は読まない。MAUI の書体名も効き出してよい (Android が知っている名前だけ)。リソースの書体・MAUI の登録名・EntryCell の入力欄は含めない (スコープ外の発見として報告)。何も書体を指定していない画面は変えない。モックは要らない (指定済みの書体が効くだけ) | |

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
| iOS の再現と解消の確認 | iOS シミュレータ (27.0・26.0・18.6・17.5 を各 1 台、専用に作る) | 4 | iOS の 2 項目 |
| Android の書体の目視 | Android エミュレータ (API 36、専用に作る) | 1 | android-cellstyle-font-family-ignored |
| 統合確認 | iOS シミュレータ (27.0、専用に作る) | 1 | 統合確認 |

統合確認: ビルド `テストのコマンドに含む` / テスト `(cd ios && xcodebuild test -scheme KsSettingsView -destination 'platform=iOS Simulator,id=<割当の識別子>' -collect-test-diagnostics never) && (cd android && ./gradlew --console=plain test --rerun-tasks) && dotnet test maui/KsSettingsView.Maui.Tests/KsSettingsView.Maui.Tests.csproj` / 所要時間の上限: 6 分
worktree の準備: `なし`

## 予算
- ksn-conductor の起動回数の上限 (1 回の実行あたり): 9 (フェーズ担当・蒸留担当・修正フェーズ・再起動を含む)
- 並列数: 2
- 止める条件: 同じ担当 (同じ起動) の停止報告が、同じ論点・同じ Requirement で 2 回続いたら、その項目を保留にする / 統合確認で同じテストが 2 回続けて落ちたら、全体を止める

## 禁止事項
- `skills/`・README・`openspec/` を触らない (利用者向け文書の追従は docs-refresh でオーナーが行う)
- Sample への恒久の画面追加をしない (一時の変更は確認後に戻す)
- 版の更新・リリース・push をしない
