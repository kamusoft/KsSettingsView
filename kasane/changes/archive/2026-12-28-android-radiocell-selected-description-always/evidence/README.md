# 証跡: TalkBack の発話と要素の一覧

撮り方: Android 16 (API 36) のエミュレータ・TalkBack 16.0 (表示言語は英語)。Sample の「共通フィールド統合デモ」で、キー操作で行へ焦点を移した。発話は TalkBack の開発者向け設定「Display speech output」(読み上げる文を画面の下に出す) で見えるようにし、連続して撮った画面の下の帯を、上から時刻の順に縦に並べている。各組の右側は、最後に撮った画面。

| ファイル | 操作 | 発話 |
|---|---|---|
| talkback-before-checkbox.png | 変更前。オフの「規約に同意」に焦点 | …全文を読みました / not checked / **Checked** / Check box |
| talkback-before-radio.png | 変更前。左 = 選んでいる「ライト」、右 = 選んでいない「ダーク」 | どちらも **Selected** |
| talkback-after-focus.png | 変更後。左から、オフの「規約に同意」・選んでいない「ライト」・選んでいる「ダーク」 | not checked, Check box, 規約に同意 / not checked, ライト / checked, ダーク。続けて説明・hint も読まれる |
| talkback-after-operate.png | 変更後。左上 = 「規約に同意」をオン、右上 = オフ、左下 = 「自動」を選んだ後の「ダーク」に焦点、右下 = 「通知 1」をオフ | checked / not checked / not checked, ダーク / not checked (どれも 1 回だけ) |
| accessibility-nodes.txt | 変更の前後の要素の一覧 | — |

- 見た目: 同じ画面の変更前と変更後の静止画は、時計のある帯を除いて画素の単位で一致した
- 確かめていないこと: 無効の行の実際の発話 (Sample に無効の行が無い。公開する状態はユニットテストで確かめた)、日本語の発話、実機
