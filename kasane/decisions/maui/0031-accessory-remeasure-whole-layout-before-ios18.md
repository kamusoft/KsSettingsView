---
id: 0031
title: iOS 17 以前では、accessory の再計測の要求で対象だけでなく layout 全体を無効化する
status: proposed
date: 2026-12-01
amends: 0018
---

## Context

maui/ADR-0018 は、view accessory のサイズ変化を領域の高さへ届けるために、iOS では対象の supplementary だけを指定した無効化を layout へ渡すと決めている。

iOS 17.5 では、この対象限定の無効化が、指定していない推定高さの Header / Footer を Root・Section とも推定値の高さへ戻し、測り直さない。1 つの領域の再計測を要求すると、要求していない領域の中身が切れ、下の行がせり上がったまま戻らない。iOS 18.6 / 26.0 / 27.0 では起きない。この症状は、再計測の対象を layout が使う index path に合わせても、指定した領域にしか効かない。

前提: 最低対応 OS が iOS 16 で、iOS 17 以前を対象に含む。iOS 18 以降の対象限定の無効化が、指定していない領域の高さを変えない (18.6 / 26.0 / 27.0 で確認。18.0〜18.5 と 17.0〜17.4、16 は未確認)。

## Decision

iOS 17 以前では、accessory の再計測の要求で layout 全体を無効化する。Root と Section の、Header と Footer のどの要求でも同じ扱いにする。対象が表示対象に存在しない要求は、OS によらず何も無効化しない。

iOS 18 以降は対象限定の無効化のままにする。対象限定で正しく動いている OS の測り直しの範囲を広げる理由が無いため。

maui/ADR-0018 の決定のうち「iOS Controller は対象限定の invalidation context で無効化する」を、iOS 17 以前について本決定で置き換える。他の決定は維持する。

## Alternatives Considered

- **全 OS で layout 全体を無効化する**: OS の分岐は無くなるが、正しく動いている 18 以降でも測り直しの範囲が広がる。却下。
- **この症状を別の change に分ける、または既知の制限として受け入れる**: 17.5 で潰れが残る。却下。

## Consequences

- 正: iOS 17.5 で、再計測を要求していない Header / Footer の高さが保たれる。
- 負: iOS 17 以前では、1 つの領域の要求で一覧全体を測り直す。計算量は対象限定より増える。
- 負: 無効化の範囲が OS で分かれる。OS の分岐を 1 つ持ち、片方の OS だけの退行があり得る。
- 負: 大きさを変えたまま要求を出していない領域は、iOS 17 以前では一緒に測り直される。利用者は、領域ごとに要求を出す前提で使う。

## Revisit When

- 最低対応 OS が iOS 18 以上になったとき (分岐が要らなくなる)
- iOS 18 以降でも、対象限定の無効化が要求していない領域の高さを変えると分かったとき

出典: kasane/changes/archive/2026-12-01-ios-tests-fail-on-older-os/deviation.md (A の直し方) / kasane/changes/archive/2026-12-01-ios-tests-fail-on-older-os/review-001.md (Major の指摘と選択肢)
