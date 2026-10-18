# Exploration: pr-template-guidance-as-comment

## 課題 / 動機

起票元: ../KsDialogs/.github/pull_request_template.md

**PR 雛形の「記入の仕方」を HTML コメントにして、リリース PR の本文に案内の節が残らないようにした**

### 何が起きたか / 何を変えたか

KsDialogs の PR 雛形では「記入の仕方」(`## Changes` の書式・種別・記入例の案内) が見出しの節だった。リリース PR の本文を雛形から始めると毎回この節を消す必要があり、消し忘れると PR にそのまま表示された (0.1.0-beta.3 のリリース PR で発生。オーナーから「毎回発生する」との指摘)。

直し方 (commit `022c3fa`):

- 案内を見出しの節から、`## 概要` の後ろの HTML コメント (`<!-- 記入の仕方 ... -->`) へ移した。コメントは PR に表示されず、本文から消さなくてよい
- Release ノートの組み立て (`scripts/release/build-release-notes.py`) は `## Changes` の見出しの直後から次の見出しまでしか読まないので、`## Changes` より後ろの節にあるコメントは影響しない。案内のコメントを `## Changes` の範囲に置くと、認識できない行として release が止まるため、置き場所は後ろの節に限る
- リリース手順 (`kasane/handbook/cross/release-procedure.md` の「2. リリース PR」) に「本文は雛形から始め、`## Changes` と `## 概要` の中身だけを書く。案内を見出しの節として本文に書き写さない」を、release スキル (`.agents/skills/release/SKILL.md`) に「雛形に無い節を本文に足さない」を加えた

### 相手に関係する理由

`.github` は overlap に入っており、KsSettingsView の `.github/pull_request_template.md` も同じ形 (`## 記入の仕方` が見出しの節) を持つ。同じ Release ノートの組み立ての仕組みを使っていれば、リリース PR で同じ消し忘れが起きる。

### 提案する対応

KsSettingsView の雛形でも「記入の仕方」を `## Changes` より後ろの節の HTML コメントへ移すことを検討してほしい。組み立てのスクリプトが `## Changes` の範囲だけを読む作りであることは、KsSettingsView 側の実装で確かめてから適用するのがよい。リリース手順・リリース用スキルを持っていれば、参照箇所の言い回しも合わせて見直す。

調査 (ksn-sweep 2026-10-18、起点 d3dba0e): KsSettingsView の雛形も「記入の仕方」が `## Changes` と `## 概要` の間の見出しの節 (`.github/pull_request_template.md:5`) で、リリース PR を雛形から始めると同じ消し忘れが起きる形だった。組み立て側は `## Changes` の見出しの直後から次の見出し (`^#{1,6}[ \t]`) までだけを範囲にする (`scripts/release/build-release-notes.py:86-100`) ので、`## 概要` より後ろに置いた HTML コメントは読まれない。一方で自己テスト「pull request テンプレートの未編集状態を受理する」(`scripts/release/build-release-notes.py:482-491`) が雛形そのものを `parse_items` に通しており、雛形の構成を変えるとここで検出される。参照箇所の言い回し `kasane/handbook/cross/release-procedure.md:164` と `.agents/skills/release/SKILL.md:75` は「雛形の『記入の仕方』」を指しており、コメントの先頭も「記入の仕方」で始まるので、指す先としては直さずに成り立つ。

## 検討した選択肢 (却下案と理由を含む)

- (採用) 案内を `## 概要` の後ろの HTML コメントへ移す — KsDialogs の直し方と同じ形。コメントは PR に表示されず、`## Changes` の範囲の外なので組み立てに影響しない
- (却下) 案内を `## Changes` の直下に HTML コメントで置く — 範囲内のコメント行は「認識できない行」として release が止まる (`scripts/release/build-release-notes.py:113-118`)。スクリプト側でコメントを読み飛ばす案は ADR-0030 の閉じた文法を広げる判断になるため採らない
- (却下) 案内を雛形から外し handbook だけに置く — 記入する場所で書式が見えなくなる (`kasane/changes/archive/2026-09-12-install-examples-and-release-notes/deviation.md:9` で雛形に置いた理由と同じ)
- (却下) release スキル `.agents/skills/release/SKILL.md` に KsDialogs と同じ「雛形に無い節を本文に足さない」を足す — 参照の言い回しは今のままで成り立ち、足すと文言追加の判断になる。必要なら蒸留時に handbook 側と合わせて検討する

## 決定事項

ksn-sweep のゲートで決定 (オーナー未確認)

- `.github/pull_request_template.md` の `## 記入の仕方` の節を、`## 概要` の後ろの HTML コメント (`<!-- 記入の仕方 ... -->`) へ移す。記入例のコードフェンスはコメント内では不要なので外し、置き場所の注意 (`## Changes` の範囲に入れると止まる) を 1 文足す
- 確認: `build-release-notes.py --selftest` (雛形の未編集状態の受理を含む) と、雛形に項目を書いた本文の抽出
- 蒸留時に反映: handbook・`kasane/handbook/cross/release-procedure.md` の「2. リリース PR」 — 「本文は雛形から始め、`## Changes` と `## 概要` の中身だけを書く。案内を見出しの節として本文に書き写さない」(KsDialogs と同じ追記)。「雛形の『記入の仕方』」の言い回しは、雛形のコメントを指すものとしてそのまま成り立つ

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- なし

## 変更級の推奨

S (ksn-sweep のゲート通過)
