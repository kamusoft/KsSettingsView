# Exploration: docs-refresh-scribe-unfilled-report

## 課題 / 動機

起票元: ../KsDialogs/kasane/changes/switch-docs-refresh-worker-to-scribe/review-001.md

- KsDialogs で docs-refresh のサブエージェントの器を `ksn-scribe` に差し替えた (本リポジトリの commit `458aa23` と同じ差し替え)。その独立レビューの Suggestion で、器と受け取り側の噛み合わせの空白が見つかった
- 器 `ksn-scribe` の定義 (3 項) は「テンプレート・書式・既存資料から埋められない箇所は自分で決めずに未記入のまま残し、その箇所と理由を報告に列挙する」と定める
- 本リポジトリの docs-refresh にも同じ空白がある: `.agents/skills/docs-refresh/references/prompt-skill.md` / `references/prompt-readme.md` の報告項目は「変更要約と drift 所見」だけで、`.agents/skills/docs-refresh/SKILL.md` Step 5 はバッチが返れば完了にマークし、Step 8 (完了サマリ) にも未記入の欄が無い。scribe が一部を未記入で返しても、メインが拾えず完了扱いにする余地がある
- 相手に関係する理由: docs-refresh は両リポジトリで同じ構成を持ち (KsDialogs 側は本リポジトリからの翻案)、skills/ の運用を共有している (relations の overlap: skills)
- 提案する対応: 報告項目と Step 5 / Step 8 に未記入の受け取りを足すかの判断を委ねる。KsDialogs 側でも同名の change で起票済みなので、揃えるなら形を合わせるとよい

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: なし / 未起票: なし)

## 未決の論点

**未探索 (簡易起票)**。分かっている疑問点:

- テンプレートの報告項目に「未記入の箇所と理由」を足すか
- 未記入があったバッチを Step 5 で完了にせず保留として扱うか
- Step 8 の完了サマリと Step 7 の manifest 更新で、未記入が残る Skill をどう扱うか
- KsDialogs 側と同じ形で揃えるか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
