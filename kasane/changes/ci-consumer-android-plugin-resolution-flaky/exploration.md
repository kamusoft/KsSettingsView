# Exploration: ci-consumer-android-plugin-resolution-flaky

## 課題 / 動機

0.1.0-beta.14 のリリース (2026-12-20) で、リリース PR の必須 check `consumer-android / verify` が 2 回続けて失敗し、失敗した job だけの再実行 3 回目で通った。対象の commit は 3 回とも同じ `e66dd33`。原因は確定していない。

- **失敗した位置**: `verification/android/prepare-feed.sh` の `./gradlew ... :kssettingsview:publishToMavenLocal`。`android/kssettingsview/build.gradle.kts:16` の `plugins` ブロックの解決で、Gradle の起動から約 20 秒で止まる
- **エラー**: `Plugin [id: 'org.jetbrains.kotlin.android', version: '2.4.10'] was not found in any of the following sources` (Google / MavenRepo / Gradle Central Plugin Repository を検索したと出る)
- **run**: https://github.com/kamusoft/KsSettingsView/actions/runs/50606362875 (attempt 1・2 が失敗、3 が成功)

あわせて、`kasane/handbook/cross/release-procedure.md` の「失敗したとき」は release workflow の validate と publish だけを扱い、リリース PR の必須 check が失敗したときの対応を持たないと分かった。今回はその都度オーナーに再実行の可否を確かめて進めた。

### 調査済みの内容 (同じ調査を繰り返さないための記録)

同じ日の実行と、キャッシュの有無:

| 実行 | Gradle のキャッシュ | 結果 |
|---|---|---|
| リリース PR の `consumer-android` 1 回目 (09:15 UTC) | 無し | 失敗 |
| 同 2 回目 (09:51 UTC) | 無し | 失敗 |
| 同 3 回目 (09:57 UTC) | 無し | 成功 |
| リリース PR の `android / verify` (09:15 UTC) | 無し | 成功 |
| release workflow の `consumer-android` (10:03 UTC。準備済みの配布物を使うので `prepare-feed.sh` は通らない) | 無し | 成功 |
| release workflow の `smoke-android` (10:46 UTC) | 有り | 成功 |

- 前回のリリース PR (2026-12-02) の `consumer-android` は、キャッシュを復元して成功していた
- `main` との差分に、`android/` のビルド設定・`verification/`・`.github/`・`scripts/` の変更は無かった
- 2 回目の失敗の直後に、手元 (macOS) で `e66dd33` の一時コピーを空の `GRADLE_USER_HOME` から `--info -m` 付きで動かすと、同じ plugin を Maven Central から解決できた (タスクの実行は省いた)
- 失敗の後に照会すると、plugin の POM は Maven Central と Gradle Plugin Portal の両方が 200 を返した

分かること: キャッシュが無くても成功する実行があるので、キャッシュが無いことだけでは失敗しない。同じ commit で結果が変わるので、リポジトリの設定の誤りとも考えにくい。

未確認: 失敗したときに各リポジトリが何を返したか (応答コード・タイムアウト)。今の Gradle の呼び出しは `--info` も `--stacktrace` も付けていないため、ログに残っていない。

## 検討した選択肢 (却下案と理由を含む)

## 決定事項

## ADR 候補 (作成済み: なし / 未起票: なし)

## 未決の論点

- 未探索 (簡易起票)
- 次に失敗したとき原因が分かるよう、`prepare-feed.sh` と `build-consumer.sh` の Gradle 呼び出しに `--stacktrace` や `--info` を付けるか。常に付けるとログが長くなるので、失敗したときだけ残す形にするか
- 解決の失敗を自動でやり直すか (Gradle の HTTP の再試行の設定、またはスクリプト側の再試行)。本当に無い version を指定したときの失敗を遅らせたり隠したりしないか
- キャッシュが無い状態を減らすか。リリースの間隔が空くと、`consumer-android` のキャッシュは毎回無い見込み (`develop` への push では消費者検証が走らない)
- release workflow の `consumer-android` や `smoke-android` で同じ失敗が起きたときの扱い。smoke は公開した後に走る
- 手順書の「失敗したとき」に、リリース PR の必須 check が失敗したときの節を足すか。足すなら、失敗した job だけの再実行 (`gh run rerun <run-id> --failed`) をしてよい条件と、何回で原因の調査に切り替えるかを決める

## UI 素材 (ui/references/ の一覧と注釈)

なし

## 変更級の推奨: 未判定 (ログの追加と手順書の追記だけなら S 級の見込み)
