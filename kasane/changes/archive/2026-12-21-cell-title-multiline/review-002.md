# レビュー結果: cell-title-multiline (002 回目)

**日付**: 2026-12-21
**判定**: APPROVED

レビューの範囲: `d0ae26f..c2f18c5` (中心は修正の範囲 `0b5a6d5..c2f18c5`)

## サマリー

前回の指摘 3 件はすべて解消した。NaN で画面が固まる問題も、同じ形の画面を動かして止まらなくなる現象が消えたことを確認した。折り返した値のそろえ方の変更は、両 OS とも `deviation.md` の決定どおりに描かれ、文字の欠けや、指定の付け外しでの描画の残りはない。残るのは iOS の Minor 2 件で、どちらも限られた値でだけ見える位置の差なので、承認を妨げない。

## 照合した規約

- cross: comment-policy (always)、test-execution、bridge-doc-comments
- ios: swift6-language-mode-check
- 決定: core/ADR-0026、core/ADR-0039 (proposed)、android/ADR-0002
- 概念: `kasane/concepts/core/styling/cell-row-layout.md`
- 教訓: `kasane/lessons/code-review.md` の L-001 (壊して落ちることの実測)

ロードしたスキル: ksn-review、ksn-verify、maui-native-binding-skill、dotnet-test-skill
相手の拠り所: 節なし (M 級)

## 確認した観点

### 前回の指摘の解消

| 前回の指摘 | 結果 |
|---|---|
| 🟠 iOS で NaN を渡すと画面が固まる | 解消。`store` を監視する親の View で、body の評価は NaN でも 2 回 (0.7・∞ と同じ)。比較を元に戻すとテスト 2 件が落ちる |
| 🟡 5.3 と 5.4 の結果の記録がない | 解消。`ui/brief.md` に端末・画面・結果がある |
| 🔵 `ButtonCellView` のコメント | 解消 |

### テストの実行 (リポジトリの写しで、このレビューが実行した結果)

| 対象 | 結果 |
|---|---|
| iOS (iPhone 17 / iOS 27.0、全件) | 1311 tests / 0 failures (UI 888・SwiftUI 134・Core 88・Bridge 194・TestSupport 7)。制約の競合の警告 0 件 |
| Android (全件) | debug 1703 / release 1703、失敗 0、スキップ 0 |
| Android lint | BUILD SUCCESSFUL |
| MAUI (`net10.0`) | 643 tests / 0 failures |
| Swift 6 言語モードのビルド | error 0 件 |
| コメント規約の機械検査 | 禁止 0 件 |

iOS 27.0 以外の OS と、MAUI の `net10.0-ios` / `net10.0-android` のビルドは実行していない (`tasks.md` の 6.1 の記録による)。

### 壊して落ちるかの実測 (修正の範囲)

次の変更では、対応するテストが落ちた。

- iOS: 寄せる処理を外す / 右から左の画面でも右へ寄せる / 揃えを常に左にする / 揃えを更新しない / NaN の比較を戻す
- Android: 寄せる処理を外す / 右から左の分岐を外す / 揃えを END のままにする / 指定を外しても揃えを戻さない

落ちなかった変更が 2 つある。今のコードは正しいので指摘にはしない。

- Android で、指定を外しても `gathersAtEnd` を残す変更。左から右に書く値では、寄せる量が 0 になり見た目が変わらない
- iOS で、指定しない行にも `WrappedValueLabel` を使う変更

### 足して確認した条件 (問題なし)

- 文字の欠け: 改行・連続する空白・全角の空白・タブ・空白のない長い URL・絵文字・斜体を含む値を比率 0.3 / 0.6 / 0.9 で描き、寄せない素の label と文字の画素数を比べた (iOS はタイ語と飾り書体も)。差は 2% 以内。超えたのは、1 文字分の幅しかない列の斜体 (Android で 2.3%) と、字形が枠からはみ出す飾り書体 (iOS) だけ
- 固定の高さで、最も長い行が枠の外にある値。見えている文字は素の label と同じ量が描かれる
- Android で、表示中の行に指定を付ける・外す (可変と固定の高さ、逆向きに書く値を含む 24 通り)。初めからその指定で描いた画像と画素まで一致

### そのほか

- 仕様充足: Scenario の対応は `verify-002.md`。足場の書き換えなし
- 設計: 幅の分け方と高さの計算は修正の範囲で変わっていない。label の幅を縮めず描く位置だけをずらすので、折り返しと高さは測ったときのまま
- スコープ: 比率を指定しない行は、iOS では素の `UILabel` のまま、Android では寄せる処理を通らない

## 指摘事項

### 🟡 Minor iOS の 1 行に並ぶ行で、値の位置が指定しないときと少しずれる

**該当箇所**: `ios/Sources/KsSettingsViewUI/KsListCellBase.swift:380`、`ios/Sources/KsSettingsViewUI/WrappedValueLabel.swift:17`

**問題点**: 仕様は、1 行に並ぶ行の見た目を「指定しないときと同じ」と定め、`WrappedValueLabel` の説明も「trailing 側にそろえて描いたときと同じ位置になる」と書いている。1 行の値も左揃え + 寄せで描くようになったため、指定しないときと次の差が出る。

| 値 | 指定しないときとの差 (3 倍の画面) |
|---|---|
| 「オン」「Wi-Fi」「1,234.5 km」など | 1 画素 左 |
| 「12:30」「fjord」 | なし |
| 末尾に空白が 2 つある値 | 約 8pt 左 (末尾の空白を文字の幅に数えるため) |

1 画素の差は見て分からない。末尾の空白の差は見えるが、そういう値は少ない。Android も値によって 1 画素ずれるが、末尾の空白では差が出ない。

**推奨修正**: 値が 1 行に収まるときは、`textAlignment` を `.right` のままにする。写しの中でこの形に直すと、試した 9 種の値と 3 つの幅のすべてで指定しないときと画素まで一致し、`TitleWrappingTests` も通った。直さない場合は、`WrappedValueLabel` の説明を実際の動きに合わせる。

### 🟡 Minor 画面と逆向きに書く値を折り返したとき、そろう側が iOS と Android で違う

**該当箇所**: `ios/Sources/KsSettingsViewUI/KsListCellBase.swift:435`、`android/kssettingsview/src/main/kotlin/jp/kamusoft/kssettingsview/ui/CellBaseLayout.kt:535`

**問題点**: iOS は画面の向き、Android は文字の向きで、そろえる側を決めている。右から左へ並べる画面 (アラビア語など) に英語の長い値を出すと、次のようになる (実測)。

| OS | 行のそろい方 |
|---|---|
| iOS | 右端でそろい、英語の行の始まりはばらつく (左端から 25・3・7・39pt) |
| Android | 左端でそろい、英語の行の始まりがそろう |

左から右へ並べる画面にヘブライ語の値を出したときも、iOS だけ行の始まり (右端) がばらつく。`deviation.md` の理由「行の始まりがそろうほうが読みやすい」に合うのは Android の動き。日本語や英語の画面に日本語や英語の値を出す場合は、両 OS で同じになる。

`second-opinion-code-001.md` の突き合わせ結果には「画面と逆向きの文字のテストを足した」とあるが、足されたのは Android だけ。

**推奨修正**: どちらかを選ぶ。

1. iOS も文字の向きで決め、Android と同じテストを足す
2. 今の差を残し、`deviation.md` の蒸留送りの行に、iOS は画面の向き、Android は文字の向きでそろえることを書く

右から左に書く言語を使う予定の利用者がいなければ 2 で足りる。

## アクションプラン

1. iOS の 1 行の値を `.right` のまま描く (Minor)
2. 逆向きに書く値のそろえ方を、両 OS で合わせるか、差として記録するかを決める (Minor)
