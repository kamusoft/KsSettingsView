# レビュー結果: bridge-dto-doc-audit (001 回目)

**日付**: 2026-10-18
**判定**: NEEDS_DISCUSSION

## サマリー
コードの差分は決定事項どおり。lint が bridge 本体で出していた要確認 35 件 (27 ファイル) のそれぞれに同じ文面のマーカーが 1 つずつ付き、bridge 以外の要確認は 1 件も増減しておらず、禁止は 0 件。マーカーは独立した行に置かれているので、同じ doc の他の行に対する禁止の検査と hook はそのまま効いている (実測で確認)。両 platform の全件テストと Swift 6 言語モードでのビルドも通った。実装の差分はこのまま承認できる。ただ、決定事項の「蒸留時に反映」の行が指す反映先が配布物 (`managed-by: ksn-update`) で、そのとおりに蒸留すると反映した内容が次の ksn-update の同期で上書きされて消える。これは実装側では直せず、蒸留の前にオーナーが反映先を決める必要があるので NEEDS_DISCUSSION とする。

## 照合した規約
- kasane/handbook/cross/comment-policy.md (always。全節を照合: 許容する外部参照 / 禁止する参照 / 禁止する記述類型 / 公開メンバーの doc コメント / 書き換え時の判断基準 / 適用範囲と機械検査)
- kasane/handbook/cross/test-execution.md (テストを実行するとき・テスト結果を報告するとき)
- kasane/handbook/ios/swift6-language-mode-check.md (`ios/Sources/` を触る変更の完了判定)
- 照合の基準: exploration.md の決定事項 (S 級。オーナー決定 2026-10-18)、ksn-core references/change-scope.md (蒸留送りの行の扱い)

ロードしたスキル: ksn-review, kotlin-impl-skill (iOS の .swift は追加スキルなし。パッケージの指定どおり)

## 確認した観点
- 仕様充足 (合意スコープ): 要確認のある doc すべてに同じ形のマーカーが付いているか — 付いている。lint の要確認 35 件 (起点 d3dba0e で計測) と、差分で足されたマーカー 35 行が 1 対 1 で対応する (Android 19 / iOS 16)。マーカーの文面は 35 行とも同じ
- 完了条件: `python3 scripts/comment-policy-lint.py --advisory` の結果。起点 (git archive で取り出した写し) は 174 件 / 132 ファイル、現在は 139 件 / 105 ファイルで、どちらも禁止 0 件。bridge 本体の要確認は 35 → 0。bridge 以外の要確認は、行番号まで含めて差分なし (並べて比べた)。`--selftest` は全件 OK
- 範囲外を触っていないか: `maui/macios/KsSettingsView.Binding.iOS/ApiDefinition.cs`・bridge のテスト・`scripts/comment-policy-lint.py`・`kasane/config.yaml` は変更なし。削除された行は `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeSection.kt` の 1 行 doc を複数行に開いた 1 行だけで、その文面は一字も変わらずに残っている。コードの中身は変わっていない
- 禁止の混入の検査が bridge でも生きているか (lint の仕組みとの照合): `scan_text` はコメントを 1 行ずつ見て、`comment-policy:allow` を含む行だけを飛ばす (`scripts/comment-policy-lint.py:228`)。doc ブロック単位で飛ばすのは公開 doc の ADR 判定だけ (`scripts/comment-policy-lint.py:284`)。マーカーは決まった文言だけの独立した行に置かれているため、検査から外れるのはマーカーの行そのものだけになる。作業用の写しで次の 2 つを実測した: (1) マーカー付きの doc の別の行に `kasane/changes/x/design.md` や `MUST` を足すと、lint で禁止 2 件が出た (Kotlin の KDoc と Swift の `///` の両方)。(2) Swift のマーカー付き doc に `review-001` を足す Edit を hook に渡すと deny が返った
- doc の構造: Kotlin では、マーカーの段落がどれも `@property` / `@param` タグより前の説明部に入っていて、タグの説明に取り込まれていない。Swift では `- Parameter(s):` の直前に置かれているが、空の `///` 行の有無は元の構造 (説明の段落のすぐ後に `- Parameter` が来る形) と揃っている。1 行 doc の展開 (`KsBridgeSection.kt:58-62`) はほかの複数行 doc と同じ形
- テスト: Android `./gradlew test --rerun-tasks` で 3188 tests / 0 failures / 0 errors (TEST-*.xml を合計)。iOS は Simulator で全件実行して 1201 tests / 0 failures (バンドル集計行で数えた)
- Swift 6 言語モード: `ios/` を scratchpad に写し、写しの `Package.swift` に `swiftLanguageVersions: [.version("6")]` を足してビルドした。BUILD SUCCEEDED / error 0 件。リポジトリの `ios/Package.swift` には触れていない。実装側の報告にはこの確認の結果が書かれていなかったため、レビュー側で代わりに取った
- 設計品質: accepted ADR (maui/ADR-0004 の「interop DTO は非公開の輸送表現」) と矛盾しない。過剰な実装もない。マーカーの文面は、そのファイルだけを読む人にも意味が通る (理由が書かれている)
- Kotlin 観点 (kotlin-impl-skill): 変更はコメントだけで、null 安全・coroutines・公開 API・KDoc の書式に影響はない。KDoc のタグ構造が保たれていることは上で確認した
- 入力検証・機密情報: 該当なし (コメントだけの変更)
- tasks.md / deviation.md: S 級のため無い。決定事項の外に逸れた変更はない

## 指摘事項

### 🟠 Major 「蒸留時に反映」の行の反映先が配布物で、蒸留しても残らない
**該当箇所**: `exploration.md:33`、`kasane/handbook/cross/comment-policy.md:8`、`kasane/handbook/cross/comment-policy.md:13`
**問題点**: 決定事項の蒸留送りの行は、反映先を `kasane/handbook/cross/comment-policy.md` にしている。しかしこの文書は frontmatter に `managed-by: ksn-update` を持つ Kasane の配布物で、本文に「プロジェクト側では編集せず、直したいことは配布元へ反映して ksn-update で配り直す」とある。ksn-update は印の付いた handbook の配布文書を配布元が正の生成物として同期する (~/.claude/skills/ksn-update/SKILL.md の原則)。このため ksn-distill が書かれたとおりに反映すると、次の同期で上書きされて消えるか、プロジェクト固有版として報告され続ける。決定事項の 2 つ目 (lint は配布物なので書き換えない) と同じ理由が規約文書にも当てはまるのに、反映先だけがその扱いから漏れている。実装の差分では直せない。
**推奨修正** (オーナーが選ぶ。足場は書き換えず、蒸留の前に決める):
- 案 1 (推奨): プロジェクト固有の handbook 文書を新しく作る (例 `kasane/handbook/cross/bridge-doc-comments.md`。applies-when の paths は `android/kssettingsview-bridge/**` と `ios/Sources/KsSettingsViewBridge/**`)。中身は「bridge の doc は comment-policy の公開 doc とみなさない / lint の要確認には同じ文面の `comment-policy:allow` を独立した行で書き添える」。cross/index.md に行を足す。配布物に触れずに済み、bridge を触る作業で確実に読まれる
- 案 2: 規約の側に「利用者向けの公開契約ではないモジュールを除く」という一般的な定めを入れる提案を、配布元 (../Kasane の `skills/ksn-init/templates/comment-policy.md`) へ出し、ksn-update で配り直す。プロジェクト固有の適用範囲 (bridge の 2 ディレクトリ) は案 1 と同じく固有の文書か concepts に置く
- 案 3: handbook には置かず、`kasane/concepts/maui/api/native-bridge.md` の Bridge の行に「doc は公開契約ではない」と記述として足すだけにする (規範としては弱く、マーカーを置く手順が残らない)

### 🟡 Minor iOS の `isHeaderVisible` / `isFooterVisible` だけマーカーが無く、Android と揃っていない
**該当箇所**: `ios/Sources/KsSettingsViewBridge/KsBridgeSection.swift:48`、`ios/Sources/KsSettingsViewBridge/KsBridgeSection.swift:53` (対応する Android 側 `android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeSection.kt:54`・`:61` にはマーカーがある)
**問題点**: iOS の 2 メンバーは public で、doc に `core/ADR-0023` がある。それでも lint に要確認として出ないため、決定事項の「lint が出す要確認すべて」という範囲の書き方どおりにすると、マーカーが付かない。lint に出ない理由は、宣言の判定で `@` から始まる行を注釈として読み飛ばすこと (`scripts/comment-policy-lint.py:290`)。`@objc public var ...` は宣言そのものの行なのに飛ばされ、その先で最初に当たる `internal let identifier` で「非公開」と判定されている。実装は決定事項の字面に沿っているので違反ではない。ただ、同じ DTO の同じメンバーで platform ごとに印の有無が分かれる。さらに配布元で lint の判定が直れば、iOS 側にだけ新しい要確認が 2 件出る。
**推奨修正**: オーナーの選択。(a) 2 platform で揃えるため iOS の 2 か所にも同じマーカーを足す (決定事項の範囲を「lint の要確認と、その Android / iOS の対応メンバー」と読む)。(b) 字面どおりこのままにし、lint が直って要確認が出たときに足す。どちらにしても、蒸留する handbook (上の指摘の案 1) に「lint の検出は推定なので、出ない対応メンバーもある」と書いておくと、次の作業者が迷わない

### 🔵 Suggestion lint の可視性の推定の穴を配布元へ伝える
**該当箇所**: `scripts/comment-policy-lint.py:290`、`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeCellContentView.kt:50`、`android/kssettingsview-bridge/src/main/kotlin/jp/kamusoft/kssettingsview/bridge/KsBridgeValueTransport.kt:139`、`ios/Sources/KsSettingsViewBridge/KsBridgeValueTransport.swift:108`
**問題点**: 今回の 35 件のうち 3 件は `internal object` / `internal enum` (`KsBridgeCellContentView.kt:21`・`KsBridgeValueTransport.kt:27`・`KsBridgeValueTransport.swift:21`) のメンバーで、もともと公開 doc ではない。lint が、外側の型の可視性を見ずに宣言の行だけで判定しているための誤検知。上の Minor と合わせて、lint の推定には「属性が宣言と同じ行にあると見逃す」「外側の型が internal でも拾う」の 2 つの穴がある。マーカーの文面 (「非公開の輸送面」) はこの 3 件でも事実に反しないので、直す必要はない。
**推奨修正**: 実装の変更は不要。lint は配布物で書き換えない決定なので、2 つの穴を ../Kasane への改善提案として出すか、ksn-lesson の inbox に積むかをオーナーが判断する

## アクションプラン
1. (蒸留の前・オーナー判断) Major: 蒸留送りの反映先を、配布物の comment-policy.md から別の置き場 (推奨は案 1 のプロジェクト固有の handbook 文書) に移すか決める。決めた内容は ksn-distill の Step 4 の入力として申し送る (足場の exploration.md は書き換えず、蒸留で読み替えるか deviation.md に蒸留送りの行で残す)
2. (任意・オーナー判断) Minor: iOS の `KsBridgeSection.swift:48`・`:53` に揃えのマーカーを足すかどうか決める。足すなら付随修正の範囲 (同じファイル内の 2 行・コメントだけ) で済む
3. (任意) Suggestion: lint の推定の 2 つの穴を配布元に伝える
4. 上記のどれにも実装コードの修正は要らない。今の差分はこのままマージしてよい状態にある
