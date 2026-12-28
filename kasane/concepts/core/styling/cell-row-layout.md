---
type: design-tokens
title: Cell 共通行のレイアウト
description: Cell 種別をまたいで共有する視覚文法と platform 別の行寸法
tags: [styling, layout, cell, design-tokens]
timestamp: 2026-12-21
---

# Cell 共通行のレイアウト

この文書は、基本 Cell と入力 Cell が共有する行構造と platform 別の高さ規則を説明する。読むと、共通要素、trailing 2 系統 (Cell 級アクセサリと行内 trailing) の責務、主行の幅配分 (title の折り返しの比率を指定した画面を含む)、icon 枠、可変高・固定高、iOS / Android の最低行高が分かる。

適用範囲は**共通行構造を持つ Cell** (標準の基本・入力 Cell 群および同型の利用者定義 Cell)。full-bleed 宣言 UI ホスティング型の [CustomCell](../cells/custom-cell.md) は適用除外で ([core/ADR-0022](../../../decisions/core/0022-customcell-lifecycle-delegated-to-platform-adr.md))、共通の視覚文法・主行の幅配分は適用されない (「高さの解決」の契約には CustomCell も従う)。

## 共通の視覚文法

設定行は、任意の icon、title と任意の description、trailing 側の要素 (下記 2 系統)、任意の hintText から構成する。

- title と valueText は同じ**主行**へ置き、description は title の下へ置く。主行とは、行から icon と Cell 級アクセサリを除いた領域のうち、title と行内 trailing が横に並ぶ 1 行を指す。
- trailing 側は 2 系統 (Cell 級アクセサリ / 行内 trailing) に区別する (下表)。
- description の表示幅は Cell 級アクセサリの領域と重ねない。description はアクセサリより leading 側で折り返す。
- hintText は trailing 側の要素の有無に依存せず、行の右上を基準にする。
- 任意要素がない場合は対応 View を隠し、そのための空領域を残さない。

| 系統 | 含む要素 | 置き方 |
|---|---|---|
| **Cell 級アクセサリ** | Cell 種別固有の操作・状態コントロール (SwitchCell の Switch、CheckboxCell の checkbox、RadioCell / SimpleCheckCell の checkmark、CommandCell / Picker 系の chevron) | セル全体 (title + description) に対して垂直センターへ置く |
| **行内 trailing** | valueText と、EntryCell の入力フィールド (両 platform) | title と同じ主行内に置く |

この配置は原典 AiForms がアクセサリを `AccessoryView` / `Accessory` (ContentView の外側) としてセル縦センターに置く構造を、両 platform で踏襲したものである (iOS 側の決定の経緯は [ios/ADR-0001](../../../decisions/ios/0001-accessory-column-outside-content-stack.md))。

移植初期の Android は EntryCell の入力フィールドを accessory 領域に置いていたが、これは原典 [AiForms](../../../handbook/cross/aiforms-origin-reference.md) と乖離した配置であり、行内配置へ訂正済み ([android/ADR-0002](../../../decisions/android/0002-cell-row-width-allocation-linearlayout-weight.md))。

垂直センターは幾何配置だけでは見た目が揃わない場合があり、**光学中央への補正**を許容する。Android では chevron drawable (`ic_navigate_next`) のパスを viewport 縦中央へ補正し (原典からの意図的 deviation)、フォントメトリクス由来のテキストの沈み (約 1dp) を contentRow の `translationY` で打ち消している ([android/ADR-0004](../../../decisions/android/0004-cell-row-optical-vertical-centering.md))。iOS はこの補正を必要としていない。

共通行は要素配置と実効 style の反映を担う。Switch、Checkbox、checkmark、chevron、picker などの生成と操作は各 Cell の Renderer / ViewHolder が担い、共通行へは 2 系統の受け口 (iOS は `applyCellBaseLayout` の `accessoryView` / `trailingViews`、Android は accessory 領域と行内 slot) を通して渡す。

## 主行の幅配分

title と行内 trailing は同じ主行で行幅を分け合い、互いの表示領域に重ならない。「残り幅を誰に割り当てるか」が構造として表現されていないと、行内 trailing が固定最低幅 (旧 Android の `minWidth = 160dp` ハック) のような帳尻合わせに頼ることになる。

幅の決まりは、`Theme.cellTitleWrapRatio` (title の折り返しの比率) を指定した画面と、指定しない画面で分かれる。指定しない画面 (`Theme` の既定) では、行幅が足りないとき **title を守り、行内 trailing が譲る** ([core/ADR-0026](../../../decisions/core/0026-main-row-protects-title-truncates-value.md))。配分は次の 3 通りである。指定した画面の決まりは [後の小節](#title-の折り返しの比率を指定した画面) に書く。

- **valueText 系**: title はコンテンツ幅 (主行幅を上限とし、超過分は末尾省略)。valueText が主行の残り幅を占め、収まらない場合は末尾省略で切り詰める。
- **EntryCell**: valueText 系と同型。title はコンテンツ幅、入力フィールドが主行の残り幅全体を占める。title が主行幅を使い切ると入力フィールドの表示幅は 0 まで縮む — これは原典と同じ挙動として許容する。
- **行内 trailing がない場合** (valueText を持たない・空にした Cell): title が主行の全幅を使える。

この配分は、Android では本体行の水平 LinearLayout + weight で実現し ([android/ADR-0002](../../../decisions/android/0002-cell-row-width-allocation-linearlayout-weight.md)。配分の向きは core/ADR-0026 が置き換えた)、iOS では `UIStackView` 階層の優先度が満たしている。移植元 AiForms の時点で iOS と Android の配分は逆で、それぞれ忠実に移植した結果生じていた platform 差を iOS 側へ統一した。

比率を指定しない画面では、title は行内 trailing の有無にかかわらず**単一行 + 末尾省略**で描画し、description は複数行折り返しを維持する (原典 AiForms の `CellTitle` と iOS の `titleLabel` がともに単一行であり、両 platform で揃えた)。

title と行内 trailing の間には最小クリアランスを確保する (Android は原典を踏襲した title の `paddingEnd` 6dp。iOS は既存実装のスタック間隔を正とする)。Android の padding は title の View 幅に含まれるため「title 幅 + 行内 trailing 幅 = 主行幅」の等式は保たれるが、text の gravity / alignment は content box (padding を除いた領域) の中で働くため、Android の `ButtonCell` の全幅中央揃えは厳密な中央より 3dp (= `paddingEnd` 6dp の半分) leading 側に寄る。これは原典 AiForms でも同じ構造で生じており、ずれではなく仕様である。

`ButtonCell.titleAlignment` などの title alignment は、title に配分された領域の中で働く ([基本 Cell](../cells/basic-cells.md) の契約)。行内 trailing がない行では title 領域 = 主行全幅なので alignment がそのまま視覚に出る。行内 trailing があり title が 1 行の行では、title 領域はコンテンツ幅になるため配る余白がなく、CENTER / END を指定しても視覚に出ない (icon / hintText は主行の幅配分に参加しないため、これらだけを持つ行の alignment は主行全幅の中で働く)。比率を指定した画面で title が複数行になった行では、行内 trailing の有無にかかわらず各行に効く。

### title の折り返しの比率を指定した画面

`Theme.cellTitleWrapRatio` に title の取り分の比率を指定した画面では、title と valueText が横に並んで収まらない行を、省略せずに複数行へ折り返す ([core/ADR-0039](../../../decisions/core/0039-title-value-split-by-ratio-when-not-fitting.md))。比率で分けるのは、主行の幅から title と行内 trailing の間の余白を引いた幅 (以下「分ける幅」) で、title の取り分に余白は含まない。分け方は Cell の種類ではなく、行の内容で決まる。

| 行の内容 | 幅の決まり方 |
|---|---|
| title と valueText を折り返さずに並べても、分ける幅に収まる | 比率を使わない。配分も描く位置も、指定しない画面と同じ |
| title と valueText を折り返さずに並べると、分ける幅に収まらない | 分ける幅を比率で分け、それぞれ折り返す。片方が取り分を使い切らなければ、余った幅をもう片方が使う |
| 入力フィールドを持つ (EntryCell) | 比率は title の幅の上限になり、上限を超える title は折り返す。残りの幅を入力フィールドが使う。入力フィールドの中の字は折り返さない |
| 行内 trailing がない (空文字の valueText を含む) | 比率の値によらず、title が主行の全幅で折り返す |

title か valueText が複数行になった行では、title と行内 trailing (valueText / 入力フィールド) を互いの縦の中央でそろえる。icon と Cell 級アクセサリの縦の位置の決まりは変わらない。

可変高さの行は、折り返した文字が全文見える高さに伸びる。固定高の行も折り返すが高さは伸びず、収まらない分の表示は保証しない (「[高さの解決](#高さの解決)」)。

選択面 (行のタップで開く選択の UI) の中の行・hintText・CustomCell は対象にしない。比率の未指定と範囲外の値の扱いは [スタイルの所有と実効値解決](style-resolution.md#title-の折り返しの比率) を参照する。

#### 折り返した valueText のそろえ方

折り返した valueText は各行の始まりをそろえ、文字のかたまり (最も長い行) を trailing の端へ付ける。長い文は行の始まりがそろうほうが読みやすいためである。1 行に収まる valueText は、指定しない画面と同じく trailing の端にそろえる。

かたまりを端へ付けるときは、label の幅を縮めずに描く位置だけを寄せる (iOS は `WrappedValueLabel`、Android は `WrappedValueTextView`)。幅を縮めると折り返しが計算し直され、行の分かれ方と高さが測ったときと変わりうる。

右から左へ書く言語 (ヘブライ語・アラビア語など) が関わると、折り返した valueText の位置が上の決まりから外れることがある。どれも文字は欠けない。

| OS | 条件 | 起きること |
|---|---|---|
| 両 OS | 画面と逆向きに書く値 (左から右の画面のヘブライ語、右から左の画面の英語など) | そろえる側が両 OS で違う。行の始まりの側を、iOS は画面の向き、Android は段落の書字方向で決めるため |
| iOS だけ | 右から左の画面で、最も長い行が空白の位置で折れる値 | かたまりが空白 1 つ分だけ端から離れる。label が返す幅が空白を含むため |
| iOS だけ | 右から左の画面で、空の行を含む値 | かたまりが端へ寄らない |

#### 幅を決める時点

主行の幅は表示中にも変わる (回転・セーフエリア・icon とアクセサリの有無) ため、両 platform とも bind ではなく行を測る時点で幅を決める。

| | iOS | Android |
|---|---|---|
| 決める場所 | `KsListCellBase.updateTitleWrapping(rowWidth:)`。行を測るときと並べるときに呼び、比率を指定しない画面では何もしない | `MainRowLayout.onMeasure`。`MainRowLayout` は本体行の LinearLayout の派生で、比率を指定しない画面では weight の配分のまま測る |
| 守ること | 折り返す幅を、title と valueText の label へ毎回明示する。label が自動で決める幅に頼ると前の幅が残り、行の幅が戻った後に文字が切れる | bind のたびに、同じ文字でも title を代入する。この代入が主行の測り直しのきっかけになっていて、省くと valueText だけの変更で幅が合わなくなる |
| 幅が後から変わるとき | 行を測り直して合い直す。比率の指定に関わらず働く仕組みで、「[高さを測った後に幅が変わるとき](#高さを測った後に幅が変わるとき)」に書く | 行の幅が変わると OS が測り直すため、再 bind なしで合い直す |

## platform 別の実装

| 境界 | iOS | Android |
|---|---|---|
| 共通行 | `KsListCellBase` の自前 `UIStackView` 階層と `applyCellBaseLayout` | `CellBaseViews` と `applyCellBaseLayout` |
| root view | `UICollectionViewListCell` 系 | `MinHeightConstraintLayout` |
| 最低行高 | 48pt | 60dp |
| 標準 icon 枠 | 24pt | 24dp |

最低行高は各 platform の互換性と慣例に基づくため、数値を機械的に揃えない。

## icon 枠

icon は解決済み icon size (`CellStyle.iconSize` → `Theme.cellIconSize` → 標準 24pt / 24dp — [スタイルの所有と実効値解決](style-resolution.md)) の**正方形枠**に aspect fit で収める。枠の寸法は画像の intrinsic size に依存しない — SF Symbols のように字形ごとに幅が異なる画像を並べても icon 列の幅は揃い、title の開始位置がずれない。行幅の取り合いで icon 枠は譲らない (幅が足りない分は、主行の中の title と行内 trailing が「主行の幅配分」の決まりで引き受ける)。

`cellIconRadius` / `CellStyle.iconRadius` の角丸はこの正方形枠に対して適用し、aspect fit 後の画像の描画矩形には追従しない ([core/ADR-0025](../../../decisions/core/0025-cell-icon-radius-applies-to-square-frame.md))。非正方形画像では画像の実描画域が枠に満たず角丸が視覚に出ないことがあるが、これは契約どおりの挙動である。

## 高さの解決

CellStyle の正の Cell 高さ、Theme の正の row height、platform の最低行高の順で解決する。最終値は platform の最低行高を下回らない。

CellStyle の高さを指定しない場合は Theme へ継承し、Theme の row height が正でなければ platform の最低行高を使う。非正値の CellStyle 高さは platform 間で同じ意味を保証しないため指定しない。

可変高さを既定とし、`Theme.hasUnevenRows == true` では解決済み高さを minimum として内容に応じて伸ばす。`false` の場合だけ、内容の自然高にかかわらず解決済み高さへ固定する。

固定高では内容が自動的に行を伸ばすことを保証しない。複数行 text や大きい trailing 側の control を使う場合は、内容が収まる高さを利用者が指定する。

### 高さを測った後に幅が変わるとき

可変高さの行は、高さを測った後に内容を並べる幅が狭くなると、折り返しの行数が増えた分だけ高さが足りなくなり、title や description が切れる。そのため、title の折り返しの比率を指定したかどうかに関わらず、両 platform とも行を測り直して高さを合わせる。

| platform | 測り直しのきっかけ |
|---|---|
| Android | 行の幅が変わると OS が測り直す |
| iOS | 行の幅が同じまま左右のセーフエリアだけが変わったときは、OS は測り直さない。`KsListCellBase` が、行の幅から左右のセーフエリアを除いた幅を、測ったときと並べるときで比べ、違えば (狭くなっても広くなっても) 測り直しを求める。求めるのは、幅が変わるたびに 1 回だけ |

iOS でこの測り直しが要るのは、行を表示している間に左右のセーフエリアが変わる画面である。iPad の `NavigationSplitView` でサイドバーを開閉したときや、UIKit のホストで `additionalSafeAreaInsets` の左右を変えたときに起きる。iPhone を横向きに回すだけ、または横向きのまま画面を開くだけなら、高さを測る前にセーフエリアが届いているので起きない。

対象は `KsListCellBase` を使う全部の Cell である。icon や Cell 級アクセサリの有無が変わるのは Cell の内容を反映し直す (bind する) ときだけで、そのときは行も測り直されるため、比べる幅には含めない。CustomCell は `KsListCellBase` を使わないので対象外である。内容を描く `UIHostingConfiguration` の側で測り直され、サイドバーの開閉でも高さが内容に合う。固定高の行は、測り直しても高さが変わらない。

### iOS で行の要素を出し入れするとき

iOS の共通行は、icon・description・Cell 級アクセサリの領域を stack に並べておき、`isHidden` で出し入れする。アニメーションの中で `isHidden` を変えると、続けて測った行の高さに切り替えが入らず、出した要素の分だけ低い行がアニメーションの後も残ることがある。低い行の中では title と description が高さを取り合うので、出し入れしていない title まで潰れる。

画面の回転のアニメーションの中では、新しく見える行に別の Cell の内容が入り、この切り替えが起きる。横向きで一覧の末尾まで送ってから縦に戻す操作で確かめたところ、iOS 17.5 では多くの行が低いまま残り、18.6・26.0・27.3 では残らなかった。

このため、切り替えは OS のバージョンに関わらず `KsListCellBase.setArrangedViewHidden` を通してアニメーションなしで行う。原因は幅の変化ではないので、「[高さを測った後に幅が変わるとき](#高さを測った後に幅が変わるとき)」の測り直しでは直らない。

## 保証すること

### 共通行の構造と配置

- 全組み込み Cell が共通行へ共通フィールドと実効 style を渡す。
- trailing 側の要素の種類が変わっても title、description、valueText、icon、hintText の基本配置を揃える。
- icon 枠は解決済み icon size の正方形で、画像の intrinsic size と行幅の取り合いに影響されない (core/ADR-0025)。
- Cell 級アクセサリはセル全体に対して垂直センターに置かれ、description はアクセサリの領域と重ならない幅で折り返す。
- 任意要素がないときに空の layout 領域を残さない。

### 主行の幅と折り返し

- title と行内 trailing は主行の幅を重なりなく分け合い、固定の最低幅には依存しない。
- 比率を指定しない画面では、title がコンテンツ幅を確保し、行内 trailing (valueText / 入力フィールド) が残り幅を占める (core/ADR-0026)。
- 比率を指定した画面では、可変高さの行の title と valueText を省略せず、入力フィールドの幅を必ず残す (core/ADR-0039)。
- 比率を指定しても、title と valueText を折り返さずに並べて収まる行の見た目は、指定しない画面と同じになる。
- 比率を指定しない画面の title は単一行 + 末尾省略。description は指定によらず複数行折り返し。

### 高さ

- 可変高さでは内容を最低行高に切り詰めない。
- 可変高さの行は、高さを測った後に行やセーフエリアの幅が変わっても、内容が収まる高さに合わせ直す。

## してはいけないこと

- Cell ごとに共通フィールドの layout と style 解決を重複実装しない。
- trailing 側の control (Switch・checkbox・checkmark・chevron・入力フィールドなど) の生成と操作を共通行へ持ち込まない。
- Cell 級アクセサリを行内 trailing の受け口へ渡さない (title の主行に同居させると description がセル全幅で折り返し、アクセサリの下へ回り込む)。
- 行内 trailing (EntryCell の入力フィールドを含む) を Cell 級アクセサリの受け口へ渡さない (主行の幅配分の対象外になり、固定最低幅のような帳尻合わせが必要になる)。
- iOS と Android の最低行高を同じ数値へ揃えない。
- 固定高を既定として複数行内容を切り詰めない。
- iOS の共通行の icon・description・Cell 級アクセサリの領域を、`isHidden` の直接の書き換えで出し入れしない。`KsListCellBase.setArrangedViewHidden` を使う (アニメーションの中で描いた行の高さが足りなくなるため)。

## 関連

### 概念・規約

- [スタイルの所有と実効値解決](style-resolution.md)
- [Cell の視覚状態](cell-visual-states.md)
- [基本 Cell](../cells/basic-cells.md)
- [入力 Cell](../cells/input-cells.md)
- [Cell Renderer Registry](../architecture/cell-renderer-registry.md)
- [移植元 AiForms の在り処と参照ルール](../../../handbook/cross/aiforms-origin-reference.md)

### 決定記録

- [android/ADR-0002](../../../decisions/android/0002-cell-row-width-allocation-linearlayout-weight.md) — 主行の幅配分を LinearLayout + weight で行う決定
- [android/ADR-0004](../../../decisions/android/0004-cell-row-optical-vertical-centering.md) — テキストとアクセサリを光学中央で揃える決定
- [ios/ADR-0001](../../../decisions/ios/0001-accessory-column-outside-content-stack.md) — Cell 級アクセサリを contentStack 外の列に置く決定
- [core/ADR-0025](../../../decisions/core/0025-cell-icon-radius-applies-to-square-frame.md) — icon の角丸を正方形枠に対して適用する決定
- [core/ADR-0026](../../../decisions/core/0026-main-row-protects-title-truncates-value.md) — 主行の幅配分を「title を守り valueText を省略」へ両 platform で統一する決定
- [core/ADR-0039](../../../decisions/core/0039-title-value-split-by-ratio-when-not-fitting.md) — 比率を指定した画面で、1 行に並ばない title と valueText を比率で分けて折り返す決定 (core/ADR-0026 の一部改訂)
