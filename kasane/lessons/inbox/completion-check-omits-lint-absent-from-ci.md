---
scope: impl
kind: pain
severity: normal
count: 1
first-seen: 2026-11-30
last-seen: 2026-11-30
evidence:
  - android-cellstyle-font-family-ignored (review-001 Major — 実装の完了確認が `./gradlew test` だけで、`toBold()` が Android Lint の error `WrongConstant` になり `./gradlew lint` が失敗していた)
---

## ルール文 (候補)

`android/` の本体ソース (`src/main`) を変えたら、完了報告の前に `(cd android && ./gradlew lint)` を実行し、error 0 件を確かめて件数を報告に書く。CI と統合確認の Android は `test` だけを走らせるため、lint の error はテストが全件通っても見つからない。

事後判定: `android/` の `src/main` に差分がある change の完了報告か証跡に、`./gradlew lint` の error 件数がある。

## 関連

機械で判定できるので、昇格の判定では lessons より先に CI の Android job への `./gradlew lint` の追加を検討する。

## 経緯

- 2026-11-30 android-cellstyle-font-family-ignored: 全件テストは通っていたが、レビューが handbook `cross/local-development-setup.md` の「`./gradlew lint`」を実行して error 1 件を見つけた。本体の lint の error はこの差分が持ち込んだ 1 件だけで、1 行の直しで 0 件になった。
