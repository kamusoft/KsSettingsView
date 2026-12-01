# Exploration: ios-separator-thickness-differs-by-os

## 課題 / 動機

利用アプリの設定画面 (Modern) で、Section 内の区切り線が iOS 18 より iOS 27 の方が濃く見える (オーナー報告、2026-12-01)。

調査 (2026-12-01、起点 3efe3a5):

- **色は同じで、太さが違う。** 添付画像の線の中心の色はどちらも約 `#B6B6B6` (アプリの指定は `#B7B7B7`、OS による分岐なし)。iOS 18 (2x 端末) は 1 物理 px = 0.5pt、iOS 27 (3x 端末、画像は縮小済み) は濃さの合計から逆算して約 1pt = 3 物理 px
- **原因は UIKit の list separator の太さが 1 物理 px から 1pt に変わったこと。** iOS 26 以降の OS と iOS 26 以降の SDK でのビルドが揃ったときに変わる (Liquid Glass の外観の適用条件と一致)
- 本体は太さを指定していない。設定 list は `ios/Sources/KsSettingsViewUI/KsSettingsViewController.swift` の `separatorConfiguration(for:base:)` で色・可視性・inset だけを決め、線の描画は UIKit に任せている。`UIListSeparatorConfiguration` には iOS 27 SDK でも太さの API が無い

素の UIKit の検証アプリ (使い捨て。bundle ID を SDK 条件ごとに分けて計測) の線の太さ。`UICollectionView` の list (`.plain`) と `UITableView` (`.plain` / `.insetGrouped`) はどの条件でも同じ値になった:

| OS (Simulator) | SDK 18 | SDK 26 | SDK 27 | SDK 27 + `UIDesignRequiresCompatibility` |
|---|---|---|---|---|
| iOS 18.6 (3x) | 1px | 1px | 1px | 1px |
| iOS 26.0 (3x) | 1px | **1pt** | **1pt** | 1px |
| iOS 27.0 (3x) | 1px | **1pt** | **1pt** | **1pt** |
| iOS 27.0 (2x) | 1px | **1pt** | **1pt** | **1pt** |

SDK 18 / 26 の列はビルド済みバイナリの SDK 版の記録を `vtool` で書き換えた代用であり、実際の旧 SDK でビルドしたものではない。

Sample (SDK 27 でビルド) でも再現した: Modern は iOS 18.6 で 1px、iOS 26.0 / 27.0 で 1pt。Classic も iOS 27.0 で 1pt。SwiftUI 標準の `List` も iOS 26 / 27 で 1pt になるため、ライブラリ固有の描画の誤りではない。

## 検討した選択肢 (却下案と理由を含む)

区切り線の太さの方針:

- A: 全 OS で 1 物理 px に固定する — **採用** (2026-12-01 オーナー)
- B: OS に任せる — 不採用。iOS 18 と 26 以降で見た目が違うままになり、Android の契約 (1 物理 px) とも 26 以降で食い違う
- C: 全 OS で 1pt に揃える — 不採用。iOS 同士は揃うが Android と違う太さになる
- D: 太さを Theme の属性として公開する — 不採用。3 platform の公開 API の追加になり作業が大きい

実現手段の裏取り: compositional layout の派生クラスで、separator の decoration の layout attributes の高さを `1 / displayScale` に、bottom separator の下端を保って補正する方式を検証アプリで試し、iOS 18.6 / 26.0 / 27.0 (3x) と iOS 27.0 (2x) で 1px になることを確認した (iOS 18.6 / 26.0 の 2x と本体への組み込みは未確認)。本体には layout の派生クラス (`SectionBoxLayout`) が既にあり、同じ上書き点に載る。

実装時の注意:

- separator の decoration の kind 名 (`UICollectionViewListLayoutElementKindBottomSeparator` / `…TopSeparator`) は公開されていない文字列。同じ decoration カテゴリに swipe actions と Section 背景も流れるため、対象の見分け方 (名前に頼るか、高さと自前 kind の除外で見分けるか) を決める必要がある
- 見分けに失敗したときは OS の太さのまま描かれる形にすれば、線が消える・ずれる壊れ方はしない
- Classic の Section 先頭の上端の線は、下端ではなく上端を保って縮める
- 挿入・削除アニメーションの出現・消滅属性にも同じ補正が要る

Picker の選択画面の線の実現手段: 実装と同じ `.plain` + subtitle の行を検証アプリで作り、iOS 18.6 / 26.0 / 27.0 (3x) で行の選択中と reload 後も含めて測った。次の 2 つはどちらも 1px になった:

- UIKit の線を行の `layoutSubviews` で縮める: 行の高さが変わらない。公開されていない View を名前ではなく高さ (1pt 以下) と既知の subview の除外で見分けられ、見分けられなければ OS の太さのまま描かれる。先頭の行の上端の線は上端を保って縮める必要がある
- UIKit の線を消して行に自前の線を置く: 公開 API だけで済むが、副表示のある行の高さが 1pt 縮み、先頭の行の上端の線が無くなる

## 決定事項

- 設定 list の区切り線は、iOS の全バージョン・Classic / Modern の両方で 1 物理 px (`1 / displayScale`) に固定する。色・inset・出す位置は変えない
- Picker の選択画面の候補リストの線も、同じく 1 物理 px に固定する (2026-12-01 オーナー)。UIKit の線を行の側で縮める方法を採り、行の高さと線を出す位置は変えない。自前の線に置き換える方法は、行の高さと先頭の行の上端の線が変わるため採らない
- 見分けに失敗したときは OS の太さのまま描く (線が消える・ずれる壊れ方をさせない)
- 完了の確認: iOS 18.6 / 26.0 / 27.0 の Simulator で、Classic・Modern の設定 list と Picker の選択画面の線が 1 物理 px で描かれることを before/after で確かめる。3x に加えて 2x の端末でも確かめる
- 見た目の最終承認: 2026-12-01 オーナー (evidence/ の before/after のうち、Modern の iOS 27 の前後と iOS 18.6 の修正後、Picker の iOS 27 の前後を提示)。合意済みの妥協・トークン候補は無し
- 蒸留時に反映: concepts `core/cells/picker-selection-surface.md` の「スタイル継承」— iOS の候補行の区切り線も OS のバージョンによらず 1 物理 px で描く
- 蒸留時に反映: concepts `core/styling/list-appearance.md` の「背景と separator」— iOS の main list の separator も OS のバージョンによらず 1 物理 px で描く

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

なし。1 物理 px への固定は iOS の描画に閉じた可逆な判断で、公開 API も変えないため選別基準に当たらない。契約としては concepts に残す。自動追従より自前の制御を優先する向きは ios/ADR-0003 と同じで、衝突する ADR は無い。

## 未決の論点

なし

## UI 素材 (ui/references/ の一覧と注釈)

個人情報 (2 枚目のメールアドレス) とステータスバーを避け、「設定」Section だけを切り抜いて保存した。見るべき箇所は Section 内の区切り線の太さのみ。

- `ui/references/ios18-section-separator.png` — iOS 18 (2x 端末)。線は 1 物理 px
- `ui/references/ios27-section-separator.png` — iOS 27 (3x 端末、縮小された画像)。線は約 1pt

## 変更級の推奨: S (2026-12-01 オーナー確定)

iOS の描画 2 箇所 (設定 list・Picker の選択画面) のバグ修正で、公開 API・データモデル・Bridge を変えず、戻すのも容易。見た目の正 (1 物理 px) が決まっていて、モックも調整の往復も要らない。
