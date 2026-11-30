# レビュー結果: ios-customcell-arrow-not-restored-after-enable (001 回目)

**日付**: 2026-11-30
**判定**: APPROVED

## サマリー

矢印に `.transition(.identity)` を付ける 1 行の修正で、委任状の前倒しの判断と exploration.md の決定事項に収まっている。足した 2 件のテストは iOS 27.0・26.0・18.6・17.5 で成功し、修正を外すと 27.0・18.6・17.5 で落ちることを実測した。指摘は無い。

## 照合した規約

| handbook の文書 | 適用のきっかけ | 結果 |
|---|---|---|
| cross/comment-policy.md | always | 適合。足したコメントは現在形で、外部識別子を使わず単独で読める。`comment-policy-lint.py` は禁止 0 件 |
| cross/test-execution.md | テストの実行・報告、収束を待つアサーション | 適合。共有の条件ベース待機 (`awaitNonNil` / `awaitEqual`) を使い、待つ値は描画された画素の有無 (検証したい意味そのもの)。固定時間の待機は無い |
| cross/runtime-behavior-verification.md (「規約」の節) | 実行時挙動の不具合の完了判定 | 適合。修正前の再現・同一手順での解消・A/B・証跡が `evidence/repro-matrix.txt` と `evidence/plans-*.png` にある。原因は実測で裏付けている |
| ios/swift6-language-mode-check.md | `ios/Sources/**` を触る変更の完了判定 | 適合。レビュー側の写しで Swift 6 言語モードのビルドを行い error 0 件 (作業ツリーの `ios/Package.swift` に差分なし) |

ロードしたスキル: ksn-review のみ (パッケージの指定どおり追加なし)
相手の拠り所: 節なし
そのほかに読んだもの: core/ADR-0010・core/ADR-0022・ios/ADR-0002、`kasane/concepts/core/cells/custom-cell.md`、`kasane/lessons/` の code-review・test・process

## 確認した観点

### 仕様充足

- 合意スコープ: 本体の変更は `ios/Sources/KsSettingsViewUI/CustomCellHostedContent.swift` だけ。`applyReplaceCell` など全 Cell の更新の仕組みに触れていない。再現を取ってから直す・OS 側の不具合はライブラリの中で回避・原因と OS の範囲の記録・4 つの OS での確認、のいずれも満たす
- 足場: 実装のコミットでの exploration.md の変更は、原因の裏付けの追記・content の中の `if` の記載・見た目の照合の記録で、決定事項の中身は変わっていない。deviation.md は無く、無断の乖離・付随修正も見当たらない
- 長命層の追随は「蒸留時に反映」の行で申し送られている

### テストの実行 (レビュー側で実行。作業ツリーの写しを使用)

| OS | 全件 | 失敗 | 足した 2 件 |
|---|---|---|---|
| 27.0 | 1210 件 | 0 | 成功 |
| 26.0 | 1210 件 | 0 | 成功 |
| 18.6 | 1210 件 | 3 (テスト 3 件) | 成功 |
| 17.5 | 1210 件 | 13 (テスト 9 件) | 成功 |

- 18.6 と 17.5 の失敗は、修正行だけを外した写しの全件実行でも同じテスト・同じ行で出る (差は、修正を外すと足した 2 件が加わって落ちることだけ)。この diff が持ち込んだ失敗は無いため、判定を下げる理由にしない
- 18.6 の既存の失敗: `ScrollControlTests` 2 件 (`test_スクロール中に内容が短くなっても末尾を越えずに一方向で止まる`・`test_スクロール中に表示範囲が伸びても末尾を越えずに一方向で止まる`)、`SectionBoxDecorationTests` 1 件 (`test_可視Cellが0件のSectionは箱を生成しない`)
- 17.5 の既存の失敗: 上の 3 件に加えて、`AccessoryMeasureInvalidationTests` 1 件、`AccessoryViewLiveProbeTests` 1 件、`CustomCellTests` 1 件 (切り出し済みのもの)、`KsBridgeAccessoryViewTests` 1 件、`KsBridgeCustomCellTests` 2 件
- 安定性: `CustomCellDSLTests` の 20 回反復 (200 件) が 27.0 と 17.5 でともに失敗 0

### 足したテストの検出力 (27.0 での改変の実測)

| 改変 | 結果 |
|---|---|
| `.transition(.identity)` を外す | 2 件とも、矢印を戻す 2 回の表明で失敗 (18.6・17.5 でも同じ) |
| `.transition(.opacity)` にする | 2 件とも失敗 |
| `.transaction { $0.animation = nil }` に替える | 2 件とも失敗 (却下案の実測と一致) |
| 矢印を常に出す | 2 件とも、矢印が消える 2 回の表明で失敗 |
| 矢印を常に出さない | 2 件とも失敗 |
| 場所だけ取って描かない (`.opacity(0)`) | 2 件とも失敗 (幅ではなく画素で見ていることの確認) |
| 無効のときは矢印を残す | `isEnabled` と同時の 1 件だけが失敗 (2 件が重複でないことの確認) |

### テストの書き方

- 実経路 (`UIHostingController` + `UIWindow` + `@Published` の往復) で、状態の両方向を見ている。行の同一性 (`===`) の表明があり、行の作り直しで偶然通る形を除いている
- 同じ振る舞いを確かめる既存のテストは無い。`CustomCellTests` の `showArrow` のテストは新しい行への描画と占有幅を見るもので、状態変化での描き直しは見ていない。旧い振る舞いの表明も残っていない
- 置き場は同じ対象の既存のファイルで、change ごとのクラスを作っていない。window の後始末もある

### 設計品質

- core/ADR-0010 (同一 ID の内容更新は `reconfigureItems`)・core/ADR-0022 (chevron は hosted content の中で合成)・ios/ADR-0002 (hosting 階層の扱い) のいずれにも触れない。新しい抽象や分岐も無い
- 公開 API・concepts の契約 (`showArrow` の表示と占有領域) は変わらない。出入りが即時になることは委任状で承認済み
- `withAnimation` での更新・警告画面をはさむ経路・更新の分割・押した行と押していない行は `evidence/repro-matrix.txt` の 24 条件に含まれ、修正後は 4 つの OS とも 0 / 72
- 機密・識別子: change の成果物に端末の識別子・ローカル絶対パスは無い

### 見た目

`evidence/` の before 2 枚・after 4 枚を開いて確認した。27.0・26.0 の before は B・C の矢印だけが無く、幅は取られている。after は 4 つの OS とも 3 行の矢印が描かれ、位置・大きさ・色は組み込みの行と揃う。

## 指摘事項

なし

## アクションプラン

この change で直すことは無い。

参考 (この change の外。指摘ではない): 18.6 の 3 件と、17.5 の 9 件のうち切り出し済みの 1 件を除く 8 件の既存の失敗は、パッケージの「既知の切り出し済みの問題」に挙がっていない。完了報告でオーナーに上げる材料になる。
