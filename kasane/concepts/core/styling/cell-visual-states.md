---
type: concept
title: Cell の視覚状態
description: 通常・押下または選択・無効状態を実効 style へ重ねる描画契約
tags: [styling, cell, interaction, disabled]
timestamp: 2026-09-18
---

この文書は、Cell の通常、押下または選択、無効状態を iOS / Android でどう表すかを説明する。読むと、背景 feedback、disabled text、Native control、Cell 固有の意味色の優先関係が分かる。

## 状態の重ね方

Theme と CellStyle から解決した通常 style の上へ、現在の操作状態を重ねる。状態が解除されたら、その Cell の実効背景へ戻す。無効状態は押下・選択状態より優先する。

| 状態 | iOS | Android |
|---|---|---|
| 押下・選択 | 操作可能な Cell の highlighted / selected 背景に `Theme.selectedColor` | enabled 行の `RippleDrawable` に `Theme.selectedColor` |
| 無効 text | `Theme.disabledTextColor` | `Theme.disabledTextColor` |
| Native control | `isEnabled` を control へ反映 | `isEnabled` を Material / Android control へ反映 |

Android の現行共通行は、handler を持たない LabelCell なども enabled なら ripple 表示のために clickable flag を持つ。これは視覚 feedback の実装上の状態であり、callback や利用者向け action が存在することを意味しない。iOS は操作可能な Cell だけが選択 feedback を持つ。この違いを共通化のために隠さない。

## 押下 feedback の出方 (iOS)

iOS の押下色は UIKit のタッチ遅延に任せず、ライブラリが出すタイミングと消すタイミングを決める ([ios/ADR-0005](../../../decisions/ios/0005-cell-press-feedback-library-controlled-timing.md))。利用者から見える挙動は次のとおり。

| 操作 | 見え方 |
|---|---|
| Cell を速くタップする | 指を置いた直後に押下色が立ち上がる (長押しを要しない) |
| スクロールを始める | 押下色は出ない |
| タップで画面が push 遷移する | 遷移中は押下色が残り、戻るときに下の表のとおり解除する |
| その場で完結するタップ (Radio / Checkbox / Picker 系のシート提示を含む) | 短い猶予の後にフェードアウトする。値の変更で Cell が再構成されても押下色は途中で消えない |
| Switch / Slider の上から始めたタッチ | コントロールが優先され、縦にドラッグしてもリストはスクロールしない |

遷移した先から戻るときの解除は、画面が現れ始めて短い待ちが明けた時点の遷移の状態で決まる (`KsSettingsViewController`)。現れ始めの時点で遷移が無ければ、待たずに解除する。

| 待ちが明けた時点の状態 | 押下色 |
|---|---|
| 指で操作していない戻りの遷移の途中 | 遷移の途中でフェードアウトを始める |
| 指で操作しているエッジスワイプの途中 | 戻り切ってから解除する。取り消して遷移先に留まった場合は残る |
| 遷移がすでに終わっている (遷移の終わり際に現れた画面) | その時点でフェードアウトを始める |
| 画面がまた隠れ始めている (エッジスワイプの取り消し・次の遷移) | 残る |

状態は待ちが明けた時点で取り直したものを使う。UIKit の遷移の情報 (`transitionCoordinator`) は遷移の本体を保持しない (iOS 26.7.1 で確認) ため、待つ前に取ったものへ待ちの後に問い合わせると、終わった遷移では解放済みの本体に届いてクラッシュする。

遅延・フェード・猶予の秒数はライブラリ内の定数であり公開 API ではない。Android のリップルは `RippleDrawable` の標準の出方に従い、この節の対象外。

## 無効状態

無効 Cell は操作 callback と内包 Native control の操作を抑止する。行全体の opacity / alpha を一律に下げず、text の意味色を disabled 色へ置き換え、Native control には platform の disabled 表現を使う。

無効化は各 Cell initializer の `isEnabled` で指定する。SwiftUI / Compose の `disabled` Cell modifier は現行では no-op であり、機能する無効化 API として扱わない。

**例外: CustomCell** — content が任意の宣言 UI であり、ライブラリ側から text 要素を特定して意味色を置換できないため、content 全体の淡色化 (alpha 0.38。`Theme.disabledTextColor` #999999 が白背景上で持つ濃度に合わせた値) で無効を表現する。行背景と Disclosure Indicator は対象外。iOS では SwiftUI 標準コントロールの `.disabled` による淡色化と重なり二重に薄くなるが、両プラットフォームで「無効に見える」ことを優先した合意済みの差分。無効時の accessibility はプラットフォーム非対称 (Android は TalkBack の読み上げ対象から外れる — [core/ADR-0017](../../../decisions/core/0017-customcell-disabled-suppression-over-a11y-symmetry.md))。詳細は [CustomCell](../cells/custom-cell.md) を参照。

## Cell 固有の意味色

ButtonCell の title 色や Switch / Checkbox の accent など、Cell 固有の意味色は CellStyle と Theme より先に解決できる。ただし無効時の text は最終的に disabled 色を優先する。

## 保証すること

- 状態解除後に Cell 固有の実効背景へ戻す。
- 無効状態で操作 callback と Native control の操作を抑止する。
- disabled 表現を text と Native control へ適用し、行全体を一律に薄くしない (CustomCell は無効状態の節の例外に従う)。
- Cell 固有の意味色を通常の style 解決より先に扱う。

## してはいけないこと

- 無効 Cell に押下・選択 feedback を残さない。
- 行全体の alpha だけで disabled 状態を表現しない (共通行構造を持つ Cell の規則。full-bleed の CustomCell は上記の例外に従う)。
- no-op の `disabled` modifier を有効な公開 API として案内しない。
- iOS と Android の押下対象の違いを同一契約として断定しない。

## 関連

- [スタイルの所有と実効値解決](style-resolution.md)
- [Cell 共通行のレイアウト](cell-row-layout.md)
- [基本 Cell](../cells/basic-cells.md)
- [入力 Cell](../cells/input-cells.md)
- [CustomCell](../cells/custom-cell.md)
