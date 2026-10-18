# Exploration: bridge-dto-doc-audit

## 課題 / 動機

cell-style-dark-appearance-parity (2026-09-06) の実装・レビューで見つかった、bridge DTO 群の doc コメントの既存債務 2 点。

1. bridge DTO 全体 (`android/kssettingsview-bridge/.../KsBridgeCell.kt` / `KsBridgeTheme.kt` / `KsBridgeCellStyle.kt` ほか、および `ios/Sources/KsSettingsViewBridge/` の対応ファイル) の公開 doc コメントに `maui/ADR-0004` 参照が残り、`comment-policy-lint.py --advisory` の要確認に出る。両 platform に一様な債務で、cell-style-dark-appearance-parity では触ったファイル (`KsBridgeCellStyle.*`) でも「2 platform で揃った状態」を優先して据え置いた
2. `ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift` (と Android の対応 DTO) の「項目は Native の `Theme` の公開項目と 1 対 1 で対応する」という記述。同 change で `KsBridgeCellStyle` の「1 対 1」が実態 (accent / placeholder の CellStyle 段は MAUI から設定されない) と違うと判明したため、Theme DTO 側も同じ検証が要る

規約: `kasane/handbook/cross/comment-policy.md`。関連 concepts: `kasane/concepts/maui/api/native-bridge.md`。

調査 (ksn-sweep 2026-10-18、起点 d3dba0e):

- 課題 1 (ADR 参照) は起票の想定より広い。`python3 scripts/comment-policy-lint.py --advisory` が bridge 本体で出す要確認は両 platform の 27 ファイル・35 行で、参照先は maui/ADR-0004 に限らず maui/ADR-0001・0003・0005・0007・0011・0012・0013・0017・0020・0023・0030、core/ADR-0020・0023 に及ぶ (例: `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsSettingsBridge.kt:21`、`ios/Sources/KsSettingsViewBridge/KsSettingsBridge.swift:15`、`ios/Sources/KsSettingsViewBridge/KsBridgeSection.swift:46`)。maui/ADR-0004 に絞っても公開 doc に出るのは 6 ファイル (`KsBridgeCellStyle` / `KsBridgeFont` / `KsBridgeTheme` × 2 platform。例 `ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:15`) で、`KsBridgeColor` は両 platform とも internal (`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeColor.kt:12`、`ios/Sources/KsSettingsViewBridge/KsBridgeColor.swift:14`) のため規約上すでに適合している。lint の対象外だが、同じ DTO の C# 側の写し `maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs` の doc にも ADR 参照が 12 行ある (例 `:16`)。テスト側の 3 行 (`KsBridgeUpdateTest.kt:308`・`KsBridgeUpdateTests.swift:293`・`maui/tests/shared/KsBridgeScenario.cs:15` ほか) は公開 doc ではなく lint の推定の誤検知寄り
- bridge の「公開」の実態: bridge 自体は配布しない (iOS は SwiftPM の product にしない `ios/Package.swift:38`、Android は Maven に発行しない `android/kssettingsview-bridge/build.gradle.kts:6`)。一方で binding の 2 project は `IsPackable=true` (`maui/macios/KsSettingsView.Binding.iOS/KsSettingsView.Binding.iOS.csproj:25`・`maui/android/KsSettingsView.Binding.Android/KsSettingsView.Binding.Android.csproj:23`) で、`KsSettingsView.Maui` から ProjectReference される (`maui/KsSettingsView.Maui/KsSettingsView.Maui.csproj:69,74`) ため、`KsBridgeTheme` 等の bound 型は NuGet の依存として MAUI アプリから public な型で見える。ただし binding 側は `GenerateDocumentationFile` を設定しておらず (grep で該当なし)、doc の文面は利用者の IDE には届かない (推定 — パッケージの中身は未確認)。設計上の位置付けは maui/ADR-0004 が「interop DTO は非公開の輸送表現」と決め、concepts も Binding を「アプリ利用者向けの公開契約ではない」と書いている (`kasane/concepts/maui/api/native-bridge.md:27`)。comment-policy の「公開メンバーの doc コメント」は「ライブラリ利用者から見える」ものを対象にしており、bridge にそのまま当てるかは規約の読み方の判断になる
- 課題 2 (Theme DTO の「1 対 1」) は実態どおりで、直す箇所はない。native `Theme` の公開インスタンス項目は iOS 34 個 (`ios/Sources/KsSettingsViewUI/Theme.swift:44-143`)・Android 34 個 (`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/Theme.kt:89-122`) で、DTO はその全項目を持ち、`sectionMargin` だけを 4 成分 (top / leading / bottom / trailing) に分けて 37 個で運ぶ (分け方は項目の doc に書いてある `ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:97`)。`resolve()` は全項目を `Theme` へ渡し (`ios/Sources/KsSettingsViewBridge/KsBridgeTheme.swift:118-155`・`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeTheme.kt:151-189`)、MAUI の gateway も両 platform で 37 個すべてを設定する (`maui/KsSettingsView.Maui/Platforms/iOS/KsBridgeGateway.cs:490-529`・`maui/KsSettingsView.Maui/Platforms/Android/KsBridgeGateway.cs:495-534`)。CellStyle で起きた「DTO に枠があるが MAUI から設定されない」項目は Theme には無い

## 検討した選択肢 (却下案と理由を含む)

- A: bridge の DTO と API を「輸送用の非公開面」と扱い、ADR 参照を残す。lint の要確認は bridge のディレクトリを公開 doc の判定から外す (config の `lint.comment-policy` か行ごとの `comment-policy:allow`) ことで消す。コードの doc は変えない
- B: 規約どおり公開 doc と扱い、27 ファイル・35 行 (+ 必要なら `ApiDefinition.cs` の 12 行) の ADR 参照を、doc から非公開の実装側コメントへ移すか、自己完結の説明に書き直す。機械的だが件数が多い
- C: 起票どおり maui/ADR-0004 の 6 ファイルだけを直す — 同じモジュールに他の ADR 参照が 29 行残り、「2 platform で揃った状態」も「規約適合」もどちらも得られないため採らない
- 課題 2 の Theme DTO の記述に「`sectionMargin` は 4 成分で運ぶ」を足す案 — 項目の doc に既に書かれていて、クラス doc の「1 対 1」を誤りにする差ではないため採らない
- ksn-sweep のゲートで A / B を自動で選ぶこと自体を採らない: A は規約の適用範囲の解釈 (と lint 設定の変更) でオーナーの選択が要り (同梱条件 ⑤)、B は 3 ファイルの目安を大きく超える (同梱条件 ③)

## 決定事項

- オーナーの決定 (2026-10-18): 推奨 A を採る。bridge (`android/kssettingsview-bridge`・`ios/Sources/KsSettingsViewBridge`) の DTO と API の doc は comment-policy の「公開メンバーの doc コメント」とみなさない。ADR 参照は doc に残し、doc の本文とコードの中身は変えない
- lint の判定から外すやり方は、doc コメントごとの `comment-policy:allow` マーカーとする。パスごとの除外 (`kasane/config.yaml` の `lint.comment-policy.exclude`) は使わない — bridge でも禁止参照・禁止記述の混入の検査と書き込み時の hook を残すため。`scripts/comment-policy-lint.py` は Kasane の配布物なので書き換えない
- 直す範囲: `python3 scripts/comment-policy-lint.py --advisory` が bridge 本体 (テストを除く) で出す「公開 doc コメント内の ADR 参照」の要確認すべて (両 platform で 27 ファイル・35 件の doc コメント) にマーカーを書き添える。lint の対象外の `maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs` と、bridge のテスト側の要確認は触らない
- 完了条件: `--advisory` で bridge 本体の要確認 0 件・禁止 0 件、bridge 以外の要確認の件数は変えない。コメントだけの変更でも両 platform のビルドと全件テストを通す
- 課題 2 (Theme DTO の「1 対 1」) は調査で解決済み — 実態どおりで修正不要 (課題 / 動機の調査を参照)
- 蒸留時に反映: handbook / kasane/handbook/cross/ に新しいプロジェクト固有の規約文書 (例: bridge-doc-comments.md、当てるパスは android/kssettingsview-bridge・ios/Sources/KsSettingsViewBridge) — bridge の公開 doc は利用者向けの公開契約ではないため comment-policy の「公開 doc の ADR 参照」の対象外とし、要確認には comment-policy:allow を独立した行で書き添える。配布物の comment-policy.md は managed-by: ksn-update で同期のたびに上書きされるため編集しない (オーナー決定 2026-10-19)

## ADR 候補 (作成済み: なし / 未起票: なし)

## 未決の論点

なし

## UI 素材 (ui/references/ の一覧と注釈)

なし

## 変更級の推奨: S (暫定)

A ならコードの変更は無く lint 設定か allow 行だけ、B でも doc コメントだけの機械的な書き換えで設計判断を持ち込まない。ただし B は 27 ファイルを超えるため、S で進めるならオーナー合意のうえで ksn-explore からスコープを確定する。
