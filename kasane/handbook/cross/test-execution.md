---
kind: rule
applies-when:
  always: false
  tasks: [テスト実行, テスト結果の報告, Android の Robolectric テストの作成]
title: テスト実行規約
description: iOS / Android / MAUI のテストの正しい実行コマンドと、黙って検証にならない範囲 (macOS 上の swift test で失われるテスト・Robolectric の描画検証限界・MAUI facade テストが触らない platform TFM)。収束を待つアサーションの書き方は platform 共通
timestamp: 2026-10-08
---

# テスト実行規約

この文書は、各 platform のテストを「実際に全件走らせる」ための実行方法と、**実行や検証が黙って空振りする範囲**を定める。読むと、どのコマンドで何が実行され、何が黙って検証にならないかが分かる。

テストが 1 件も実行されなくてもコマンド自体は成功で終わるため、終了コードだけでは検証したことにならない。**実行件数を確認するところまでが検証**であり、テスト結果を報告するときは platform を問わず実行件数 (`N tests / M failures`) を併記する。件数の得方は各 platform の節に示す。

iOS / Android / MAUI の 3 platform を記載する。いずれも実際に実行して確かめた手順である (未検証の手順は書かない)。

## 収束を待つアサーション (platform 共通)

非同期に反映される状態を検証するテストは、待ちたい**完了条件そのもの**を観測する条件ベース待機で書く。固定時間の待機を繰り返して「静止した」ことにしない。通常時は無駄に待ち、実行機が混んでいるときは待ち足りずに落ちる。

待機は次の 3 つをすべて満たす形で書く。いずれを欠いても「待ったつもり」になる:

- 上限は**実時間の deadline** で区切る。反復回数で区切ると、対象がバックグラウンドにある間にループが燃え尽きる
- ループ内で待機対象へ実行機会を譲る (`Thread.sleep(1)` 等)。`Thread.yield()` は OS へのヒントに留まり、CPU が飽和した状況では譲れる保証がない
- deadline 超過時は黙って戻らず、その時点の実測値をメッセージに載せて `fail()` で落とす。黙って戻る待機は収束前の状態を検証したことにされ、「実装が壊れた」と「待機が足りない」も区別できなくなる

この誤りは CPU が競合したときだけ落ちるため、手元では常に緑で、並列実行や CI の混雑時に間欠的に落ちる flaky として表面化する。**手元で通ることは、この形で書けている根拠にならない。** 各 platform で何が非同期に反映されるかは以下の節に示す。
**例外は負の検証だけ** — 「何も起きないこと」を確かめるアサーション (未知 ID や範囲外指定の更新が表示に影響しないことの確認、dispose・購読解除・Host 解放の後に更新が届かないことの確認) には、待つべき遷移が存在しない。この用途に限り、意図を明示した固定時間待機を使う ([cross/ADR-0027](../../decisions/cross/0027-negative-verification-fixed-wait-exception.md))。**呼び出し名から「不変性を確かめるための待機」と判別できる形にする** — 名前で区別できないと、後から読む人がその固定待機を「条件ベース化の直し漏れ」と見分けられない。収束待ちの用途にこの待機を使ってはならない。

### 何を待機条件に選ぶか

上の 3 つは待ち方の作法であり、**何の成立を待つか**は別に選ぶ。条件には検証したい意味を直接表す値を選び、framework が内部の都合で切り替える値をその意味の代理に使わない。代理は「いつそう見えるか」の決定権を framework に預けることであり、実行機が遅いほど成立が遅れる。作法を 3 つとも満たした待機でも、条件の選び方だけで手元では常に緑・CI でだけ落ちる形になる。

迷ったら「この値が変わる時期を決めているのは誰か」を問う。自分のコードが決めているなら条件に使える。framework が決めているなら、その値ではなく framework が表現している意味のほう (位置・寸法・可視性・値そのもの) を条件にする。

行や header / footer が画面外へ出たことを `UICollectionView.cellForItem(at:)` / `supplementaryView(forElementKind:at:)` が `nil` を返すことで判定するのは代理にあたる。UIKit は可視矩形の外へ出た行や supplementary をしばらく返し続けることがあり、手放す時期は実行機の速さで変わる。行は frame、supplementary はレイアウト上の frame (`layoutAttributesForSupplementaryElement(ofKind:at:)`) が可視矩形と交わらないことを条件にすれば、UIKit が保持し続けても判定の意味は変わらない (出典: fix-ios-cell-recycle-test-flaky / ios26-5-supplementary-recycle-test-timeout)。

条件や検査対象を絞り込みで狭めたときは、**絞り込んだ結果が空でないこと**もあわせて確かめる。対象が 0 件のループは、何も検証しないまま成功する。

この節は、同じ誤りが 3 つの変更で platform をまたいで再発したことを受けて platform 共通へ引き上げた (出典: clarify-host-attach-order-contract / fix-compose-dsl-double-update-flaky-test / add-verification-ci)。当初は Android の `AsyncListDiffer` を入口に書かれており、iOS のテストを書くときに読まれなかった。

#### 代理をやめたときに通らなくなる経路

代理の待機を意味の条件へ置き換えると、条件が操作の直後に成立し、待機がすぐ抜けるようになることがある。旧い待機が待つ間に起きていた出来事 (RunLoop の周回に伴う UIKit の回収・再利用) にテストの後段が頼っていた場合、置き換えた途端に後段はその経路を通らなくなる。全件は緑のまま、検出力だけが失われる。

後段が通るはずの経路 (再利用・作り直しの後の再設定など) は、テスト自身の操作で起こして確定させる。置き換えた後は、その経路を壊す改変 (ミューテーション) でテストが落ちることを実測する。

スクロール前と別の実体になったことを遷移の証拠に使うときは、再利用プールから同じ実体が戻る可能性を考える。入れ替えを起こす時点で旧い実体が保持されていることを前提として確かめておけば、UIKit の保持方針が変わったときに原因の読みにくい timeout ではなく前提の失敗として落ちる (出典: ios26-5-supplementary-recycle-test-timeout)。

## iOS

### iOS の実行方法

```
cd ios
xcodebuild test -scheme KsSettingsView -destination 'platform=iOS Simulator,name=<機種名>'
```

- Swift Package のルートは `ios/` であり、**リポジトリルートで実行すると `does not contain an Xcode project` で失敗する**
- scheme は `KsSettingsView` を使う。公開 product は umbrella 1 本のみで、Xcode が自動生成する scheme もこれ 1 つであり、パッケージの全テストターゲットを含む
- `<機種名>` は手元で利用可能な Simulator の機種名に置き換える。一覧は `xcrun simctl list devices available` で得られる
- 実行件数は `xcodebuild` 出力の `Executed N tests, with M failures` で確認する
- **出力末尾の 1 行だけを見ない** — この行はテストバンドル単位の集計であり、バンドルが複数あるパッケージでは最後に実行されたバンドルの値しか映らない
- 全体件数は**バンドル集計行** (`Test Suite '<名>.xctest' passed/failed` の直後の `Executed` 行) だけを拾って合算する。クラス・スイート単位の `Executed` 行まで含めると多重集計になる (2026-10-04 実測: 全件 1201 件。件数は変動する)
- 失敗を見込む実行 (改変して落ちることの確認など) には `-collect-test-diagnostics never` を付ける。Xcode 27.0 はテストが失敗すると Simulator からの診断収集を約 10 分待つためで、CI の実行にも同じ指定を置いている

### `swift test` では検証にならない

`ios/Tests/` の 3 テストターゲットはいずれも `#if canImport(UIKit)` でガードされたテストを含む。macOS 上で `swift test` を実行すると、これらは**コンパイル対象から外れ、失敗ではなく最初から存在しないものとして扱われる**。

ガードの及ぶ範囲はターゲットによって大きく異なる:

| テストターゲット | macOS 上の `swift test` での扱い |
|---|---|
| `KsSettingsViewUITests` | 全ファイルがガード対象。**1 件も実行されない** |
| `KsSettingsViewSwiftUITests` | ほぼ全ファイルがガード対象。**ほとんど実行されない** |
| `KsSettingsViewCoreTests` | 大半は実行される (一部のみガード) |

つまり `swift test` で実質的に走るのは Core のロジックだけである。UIKit の Cell レイアウト・Renderer に関わる変更も、SwiftUI Bridge に関わる変更も、検証の中心はガードされた側にある。`swift test` だけで完了と判断すると、**変更の中核が 1 件も検証されないまま「テスト全 pass」と報告される**ことになる。

`swift test` で走るのは全体の一部にすぎない (2026-08-01 実測: `swift test` 88 件 / Simulator 全件 338 件)。件数は変動するため、重要なのは**差の大きさ**であって値そのものではない。

したがって iOS の変更では、タスクリストや依頼文に「`swift test` を通す」としか書かれていない場合も Simulator 実行に読み替える。テスト結果を報告するときは実行件数 (`N tests / M failures`) を併記する。

### 一部のテストだけ回したいとき

反復中に特定ターゲットだけ回したい場合も、`swift test` に戻らず Simulator 実行のまま絞り込む:

```
cd ios
xcodebuild test -scheme KsSettingsView -destination 'platform=iOS Simulator,name=<機種名>' -only-testing:KsSettingsViewCoreTests
```

こうすればガードの穴を作らずに実行範囲だけを狭められる。ただし**完了判定には絞り込みなしの全件実行を使う**。

### 収束を待つときに何が起きているか

`UICollectionView` の行の生成・再利用と、レイアウトに伴う内容の反映は、`setNeedsLayout()` / `layoutIfNeeded()` を呼んだ時点では完了しない。`contentOffset` を書き換えて画面外へ送った行が実際に再利用されるまでには RunLoop が数回まわる。

このため RunLoop を固定秒数まわす待機 (`RunLoop.current.run(until:)` を秒数指定で呼ぶ形) は、「収束を待つアサーション」の 1 つ目と 3 つ目の条件を満たさない。指定時間が経てば収束していなくても戻り、戻ったことと収束したことが区別できない。実行機が混んでいると収束前に assert へ進んで落ちる。

適用実例: iOS テストの待機は用途別に 3 つへ分離済みで、共有ターゲット `KsSettingsViewTestSupport` が単一の定義を持ち、3 つのテストターゲットが依存する:

| 用途 | 使うもの |
|---|---|
| 非同期反映の収束待ち | 条件ベース待機 (述語 + 実時間 deadline + ループ内で RunLoop を短く回す + 超過時は実測値付き fail) |
| レイアウトの確定だけが要る | 待機なしのレイアウト実行 |
| 負の検証 (no-op・不達の確認) | 意図明示の固定待機 (cross/ADR-0027) |

固定秒数で RunLoop をまわす待機は、3 つ目 (負の検証) 以外に定義・呼び出しとも `ios/Tests/` に存在しない。新しいテストを書くときも、収束を待つ場面で固定秒数の待機を持ち込まない。

### 入力面の通知はテストランナーに届かない

Xcode 27.0 / iOS 27.0 の、ホストアプリを持たないテストランナーでは、入力面の開閉の通知 (`keyboardWillShow` / `keyboardDidHide` など) が 1 件も届かない (2026-10-04 実測。日付ホイールでも通常のキーボードでも同じ)。実アプリでは届く。

入力面の通知を受けて動く処理をテストするときは、通知の到着を UIKit 任せで待たず、テスト自身が通知を出して配線を確かめる。書いた後は、本体の通知処理を外す改変でテストが落ちることを実測する。本体が持つ打ち切り (通知が来ないときの時間切れ) で偶然通る待ち方にしない。

### hosted View の大きさの変化は、行に 1〜2 回までしか伝わらない

ホストアプリを持たないテストランナーでは、CustomCell の内容 (SwiftUI) の大きさが変わっても、行の高さへ伝わるのは最初の 1〜2 回までである。2026-12-01 実測で、iOS 17.5 は 1 回目だけ、18.6 / 26.0 は 2 回まで。ライブラリを使わない一覧でも同じで、待ち時間を延ばしても変わらない。実アプリでは続けて追従する。

大きさの変化への行高さの追従をテストするときは、1 つのテストで続けて変化させず、変化 1 回ごとに別のテスト (別の行) で確かめる。書いた後は、追従の片方の向きだけを止める改変で、対応するテストだけが落ちることを実測する。

### `swift test` を案内している文書は無い

リポジトリ内のどの文書も `swift test` をテスト手順として案内していない。ルート README は利用者の入口に純化されており開発者向けのビルド / テスト手順を持たず ([cross/ADR-0023](../../decisions/cross/0023-readme-root-only-and-developer-knowledge-in-concepts.md))、利用者向けドキュメント (`skills/` の Agent Skills) もテスト実行手順を案内していない。**完了判定に使うのは上の Simulator 実行だけ**であり、他所で見かけた `swift test` を代替に使わない。

## Android

### Android の実行方法

```
cd android
./gradlew test
```

- Gradle ビルドルートは `android/`。テストは Robolectric を含む JVM 単体テストで、debug / release の両 variant が実行される (2026-10-07 実測: 1594 件 × 2 = 3188 件。件数は変動する)。instrumented test (`androidTest/`) は現状存在しない
- Gradle は up-to-date なテストタスクをスキップするため、**差分なしの再実行は「テスト 0 件で BUILD SUCCESSFUL」になり得る**。全件を確実に回し直して件数を確認するときは `--rerun-tasks` を付ける
- `--rerun-tasks` も `clean` も付けない実行では、Gradle が前回失敗したテストクラスを先に走らせ、クラスの実行順が変わる。実行順に依存する失敗を切り分けるときは、この性質で順序を入れ替えられる
- 反復中に絞り込むときは `./gradlew :kssettingsview:testDebugUnitTest --tests '<クラス名のパターン>'` を使えるが、**完了判定には絞り込みなしの全件実行を使う** (iOS と同じ規律)

実行件数はコンソールに出ない。各モジュールの `build/test-results/testDebugUnitTest/TEST-*.xml` (release は `testReleaseUnitTest/`) の `tests` / `failures` 属性の合計、または `build/reports/tests/testDebugUnitTest/index.html` で確認する。**ディレクトリ名は variant 名 (`debug` / `release`) ではなくタスク名**であり、`debugUnitTest` 等と読み替えると集計対象が 0 件になる。

Gradle を動かす JDK は `JAVA_HOME` で選ぶ。コンパイルとテストは JDK 21 で走る指定のため、どの JDK で Gradle を動かす場合も JDK 21 がローカルにインストールされている必要がある ([Android ビルドツールチェーンの契約](../../concepts/android/architecture/build-toolchain.md))。

Robolectric を多く含むモジュールのテストワーカーは、Gradle 既定の heap (512m) では結果ファイルを書き切れずに基盤エラー (`EOFException` / 結果ファイル欠落) で落ちることがある。本体と bridge のテストタスクは `maxHeapSize = "2g"` を明示しており、新しいモジュールにテストを足すときも同じ設定を置く。この形の失敗はテストの失敗ではなく実行環境の問題で、`build/` を捨てての再実行と heap 設定で切り分ける。

### Robolectric で「検証したつもり」になる描画系アサーション

Robolectric の既定 (legacy graphics モード) では一部の描画処理が実行されず、描画結果を見るアサーションが空振りする。実測で確認済みの 2 点 (適用実例: `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/CellRowWidthAllocationTest.kt`):

| 検証したいこと | 空振りする形 | 正しい測り方 |
|---|---|---|
| 実 ellipsize (末尾省略の発生) | legacy graphics では `TextUtils.ellipsize` が動作せず、`Layout.getEllipsisCount` が**常に 0 を返す** | クラスへ `@GraphicsMode(GraphicsMode.Mode.NATIVE)` を付けて実 Skia を動かす (Robolectric nativeruntime の取得を伴い、起動コストと CI の環境依存が増える) |
| singleLine な TextView の実描画位置 | `isSingleLine = true` の TextView は内部 `Layout` の幅が `VERY_WIDE` (約 100 万 px) になり、`Layout` 座標は View 座標と一致しない。`root.draw(Canvas)` を呼ぶだけでは補正が入らない | `viewTreeObserver.dispatchOnPreDraw()` で `TextView.bringTextIntoView()` の `scrollX` 補正を発火させてから `layout.getLineLeft(0) - scrollX` で測る。得られる値は **content box (padding を除いた領域) の左端起点**。この経路は実機で毎フレーム描画前に走る補正そのものなので Robolectric 固有の抜け道ではない |

### カレンダーの選択面を提示した後に looper を空にしない

Compose の `DatePicker` を載せたカレンダーの選択面 (`DateCalendarDialog`) を提示した後に main looper を空にすると、テストが無言で固まる。選択面の中の Compose の `Popup` が毎フレーム次のフレームを要求し (`PopupLayout.pollForLocationOnScreenChange`)、Robolectric は要求のたびにその場でフレームを配るので、キューが空にならない。

固まるのは、テストが自分で呼ぶ `shadowOf(Looper.getMainLooper()).idle()` だけではない。Robolectric の `ActivityController` は `setup()` / `visible()` / `recreate()` の中で同じ処理を呼ぶ。選択面が提示されている状態でこれらを通るテストは、次のどちらかで書く。

| テストの形 | 書き方 | 適用実例 |
|---|---|---|
| 提示した後に looper を空にする必要が無い | 提示後の `idle()` を避け、観測したい状態を条件ベース待機か、提示前に済ませる | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarDialogTest.kt` |
| 提示したまま Activity を作り直す (`recreate()` を通る) | テストクラスに公式の Compose テスト用 rule (`createEmptyComposeRule()`) を足す。フレームが rule の時計で進むので、キューが空になる | `android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/ui/DateCalendarRecreationTest.kt` |

終わらないアニメーションを含む Compose を Activity の中身にして `setup()` を呼ぶ形も、同じ理由で固まる (2026-10-08 実測)。ボトムシート系の選択面 (`PickerSelectionSheet` 等) にはこの制約は無い。テストの終わりに選択面を表示したままにするのは構わない (次の節の片付けが閉じる)。

### テストの終わりの片付け (`kssettingsview` モジュール)

`kssettingsview` の Robolectric のテストは、テストごとの終わりに共通の片付けが走る。テスト用の Application (`android/kssettingsview/src/test/kotlin/jp/kamusoft/kssettingsview/MainLooperDrainingApplication.kt`) が、表示中のダイアログを閉じ、残る window を取り外してから、main looper を空にする。`src/test/resources/robolectric.properties` の `application=` で全テストに掛かる。

片付けが要るのは、Compose のプロセス共有の dispatcher (`AndroidUiDispatcher.Main`) が Robolectric のテストごとの初期化をまたいで残るためである。テストが消化されない予約を残して終わると、Robolectric はキューだけを捨て、dispatcher の「予約済み」の印が JVM の終わりまで残る。印が残った JVM では、後続のテストで rule も `ComposeFrameDriver` も通さない Compose が最初の合成だけで止まり、rule を使うテストも順序が狂って落ちる ([出典](../../changes/archive/2026-10-08-android-test-hang-calendar-then-compose-scroll-control/exploration.md))。

テストを書く側が知っておくこと:

- 選択面やダイアログを表示したままテストを終えてよい。表示したまま終えたダイアログの dismiss リスナーは、テストの終わりに呼ばれる
- テストの終わりにキューへ残っていた処理は、捨てられずに実行される。その処理が例外を投げると、そのテストが失敗する (本体が既に失敗しているときは本体の失敗が報告される)
- window に載っていない発生源 (フレームを待ち続けるコルーチン、自分を登録し直し続ける callback) を残すと、片付けが 100,000 件で打ち切られ、そのテストが失敗する。この失敗が出た実行では、後続のテストの結果を当てにしない
- この片付けを外さない。`robolectric.properties` を消す・別の Application に差し替えるときは、実行順を入れ替えた全件実行 (「Android の実行方法」) で `ComposeScrollControlTest` が通ることを確かめる

片付けは既知の漏れ方を防ぐもので、プロセス共有の状態そのものは初期化しない。次の使い方は、片付けでは守れない (2026-10-08 実測。該当するテストは現状存在しない):

| 使い方 | 起きること |
|---|---|
| 仮想の時計を約 100 秒以上進めて終える | 後続のテストの終わりの片付けが打ち切りに達して、後続のテストが落ちうる。遅れは同じ JVM のそれ以降のテストに残る (現状の最大は約 6 秒) |
| フレームの配信を止める API (`ShadowChoreographer.setPaused`) と Compose を併用する | 同じ JVM の後続のテストで Compose の再合成が届かない。先に Compose を使ったテストがあるときは、そのテストの中でも届かない |
| `@Config(application = ...)` で別の Application を指定する | そのテストには片付けが掛からない |
| ダイアログ以外の window を外す処理をキューに残して終える | 終わりにその処理が実行され、外す相手が無いので例外でそのテストが落ちる |

片付けや同種の後始末を書き換えるときは、次の 2 点を守る。表示した直後の window は `isAttachedToWindow` が偽のままなので、表示中かどうかの判定に使わない。main looper を流した後にキューを見直して空かを判定しない (他スレッドの投稿と競合する。流している間の観測で決める)。

### 非同期反映を待たないアサーション

`RecyclerView` の `ListAdapter` (`AsyncListDiffer`) は差分計算を**バックグラウンドスレッド**で行い、結果を main looper へ post して `currentList` / `itemCount` を更新する。post 前は main looper のキューが空であり、`shadowOf(Looper.getMainLooper()).idle()` も Compose の `waitForIdle()` も**即座に戻る**。idle 系の呼び出しを何度重ねても差分計算の完了は待てない。

待機は「収束を待つアサーション」の 3 条件で書く。全モジュール並列実行 (`android/gradle.properties` の `org.gradle.parallel=true`) で CPU が競合したときだけ落ちるため、単体実行では気づけない。適用実例: `jp.kamusoft.kssettingsview.compose` の `KsSettingsViewComposeTest.waitForAdapterItemCount` / `DSLAccessoryVisibilityRenderingTest.awaitRows`、`jp.kamusoft.kssettingsview.ui` の `KsSettingsViewTestSupport.awaitConvergence`。

## MAUI

### MAUI の実行方法

```
dotnet test maui/KsSettingsView.Maui.Tests/KsSettingsView.Maui.Tests.csproj
```

- facade (`KsSettingsView.Maui`) の純ロジックを素の `net10.0` で検証する。Simulator / Emulator は不要 (2026-08-29 実測: 516 件 / 0 失敗、約 0.3 秒)
- 実行件数はコンソール末尾の `失敗: N、合格: M、スキップ: K、合計: T` (英語ロケールでは `Failed: N, Passed: M, Skipped: K, Total: T`) で確認する
- Binding assembly は platform TFM でしか参照できないため、facade は Bridge 呼び出しを internal な gateway 抽象越しに行い、gateway の実体だけを platform TFM が持つ ([maui/ADR-0009](../../decisions/maui/0009-net10-tfm-and-gateway-seam.md))

### 黙って検証にならない範囲

**このコマンドは platform TFM (`net10.0-ios` / `net10.0-android`) のコードを 1 行も実行しない**。gateway の実体・binding 経由の native 呼び出し・実際の描画は対象外であり、facade のテストが全件通っても native まで届いているかは分からない。C# から native 表示までの end-to-end 疎通は検証ホストアプリで確認する ([MAUI 検証ホストの実行規約](../maui/integration-host-verification.md))。

## 関連

- [リポジトリと platform build の責務分担](../../concepts/cross/architecture/repository-boundaries.md) — `ios/` / `android/` が独立したビルドルートである理由
