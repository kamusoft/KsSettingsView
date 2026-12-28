---
name: kssettingsview-ios
description: KsSettingsView で iOS の設定画面 (settings screen) を作る - SwiftUI の宣言的 DSL (KsSettingsView) または UIKit ホスト (KsSettingsViewController) で、組み込みの Cell (Label, Command, Button, Switch, Checkbox, Radio, SimpleCheck, Entry, Picker, NumberPicker, TimePicker, DatePicker)、任意の SwiftUI View を Cell として表示する CustomCell、SettingsRootStore による表示中の更新、KsScrollController によるプログラムからのスクロール、Theme / CellStyle のスタイル指定、respectsSafeArea(_:) による親のセーフエリア配置切替を扱う。KsSettingsViewCore / KsSettingsViewUI / KsSettingsViewSwiftUI に依存する Swift アプリで設定画面を追加・変更・レビューするときに使う。
license: MIT
metadata:
  language: ja
  source: https://github.com/kamusoft/KsSettingsView
---

# KsSettingsView for iOS

KsSettingsView は、iOS の設定アプリのようなリスト形式の設定画面を組み立てる UI ライブラリ。画面は Cell を Section にまとめたツリーとして宣言し、そのツリーがそのまま画面になる。この Skill が扱うのは iOS 版で、SwiftUI の宣言的 DSL と UIKit ホスト (`KsSettingsViewController`) の 2 つの形で提供される。宣言ツリーとして書いても、Store から命令的に操作する形でも書ける。

## できること

| やりたいこと | 参照先 |
|---|---|
| Cell を置く: ラベル、操作、ボタン、スイッチ、チェックボックス、ラジオ、テキスト入力、リスト選択、数値、時刻、日付。選択面の閉じ切りも受け取る | [references/cells.md](references/cells.md) |
| Cell を Section にまとめる、アイコン・説明・ヒントを付ける、Cell を無効化・非表示にする | [references/cells.md](references/cells.md) |
| 表示中の画面を変える: Cell の挿入・削除・移動・差し替え、複数 Cell のバッチ更新 | [references/updates.md](references/updates.md) |
| 再評価をまたいで Cell を追跡する、状態から表示・非表示を切り替える、UIKit から画面を組み込む | [references/updates.md](references/updates.md) |
| 変更を `SettingsRootDiff` として表す、Diff や Theme を Controller へ直接適用する | [references/updates.md](references/updates.md) |
| コードから Cell・Section・先頭・末尾へスクロールさせる、UIKit ホストを作り直すときにスクロール位置を引き継ぐ | [references/updates.md](references/updates.md) |
| 色・フォント・Cell の高さ、Classic / Modern の list 外観、Section の Container | [references/styling.md](references/styling.md) |
| 選択面の取消と完了の文字をアプリの表示言語に揃える | [references/styling.md](references/styling.md) |
| ライブラリ既定色・自分の Theme・Cell 1 つに指定した色をライト / ダーク外観に追随させる | [references/styling.md](references/styling.md) |
| SwiftUI ラッパを親の全面に広げるか、親の container セーフエリア内へ収める | [references/styling.md](references/styling.md) |
| Section と画面全体の Header / Footer (任意の SwiftUI View も置ける) | [references/styling.md](references/styling.md) |
| 任意の SwiftUI View を Cell として表示する、独自の Cell 型と Renderer を定義する | [references/custom-cells.md](references/custom-cells.md) |

## 導入

ライブラリは `https://github.com/kamusoft/KsSettingsView-SPM` から Swift パッケージとして配布している。Xcode のアプリプロジェクトなら *File > Add Package Dependencies...* でその URL を指定し、`KsSettingsView` product を追加する。SwiftPM パッケージならマニフェストで依存を宣言する:

```swift
// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "MyApp",
    platforms: [.iOS(.v16)],
    dependencies: [
        .package(url: "https://github.com/kamusoft/KsSettingsView-SPM", exact: "{version}")
    ],
    targets: [
        .target(
            name: "MyApp",
            dependencies: [
                .product(name: "KsSettingsView", package: "KsSettingsView-SPM")
            ]
        )
    ]
)
```

`{version}` はプレースホルダで、使う version に置き換える (そのままでは依存解決に失敗する)。現在の version は、常に最新のリリースへ解決される [latest release](https://github.com/kamusoft/KsSettingsView/releases/latest) のページで確認できる。

依存宣言は `exact:` で書く。prerelease かどうかに関わらず、書いた version ちょうどに解決されるためである。`from:` も下限が prerelease であれば prerelease を解決するが、上限が次のメジャー version まで開いたままなので、特定の版には固定されない。

リンクするのはこの 1 product だが、`import` はモジュール名で書く。含まれるモジュールは 3 つ: `KsSettingsViewCore` (設定ツリー)、`KsSettingsViewUI` (Cell・`Theme`・`CellStyle`・UIKit ホスト)、`KsSettingsViewSwiftUI` (SwiftUI View と宣言的 DSL)。`KsSettingsView` のクロージャは公開の `KsSettingsViewBuilder` で構築される。`import SwiftUI` で `Section` が曖昧になるときは、公開の `KsSection` typealias または `ksSection(...)` ファクトリを使う。組み込みの Cell は [references/cells.md](references/cells.md) で 1 種ずつ扱い、`CustomCell` と独自 Cell 型は [references/custom-cells.md](references/custom-cells.md) で扱う。

| 要件 | 最低バージョン |
|---|---|
| Swift tools version | 5.10 |
| iOS deployment target | 16.0 |

## 最小動作コード

```swift
import SwiftUI
import KsSettingsViewCore
import KsSettingsViewUI
import KsSettingsViewSwiftUI

struct SettingsScreen: View {
    @State private var notifications = true

    var body: some View {
        KsSettingsView {
            ksSection("General") {
                LabelCell(title: "Version", valueText: "1.0.0")
                SwitchCell(
                    title: "Push notifications",
                    isOn: notifications,
                    onValueChanged: { isOn in
                        MainActor.assumeIsolated { notifications = isOn }
                    }
                )
            }
        }
    }
}
```

`Section` ではなく `ksSection` を使うのは、Cell の builder が `SwiftUI.Section` と衝突しないようにするため。Section の値を直接名前付けするときは対応する `KsSection` typealias を使う。

Cell の通知の閉包は型としては `@Sendable` だがメインスレッドから呼ばれるため、`@State` の書き換えを `MainActor.assumeIsolated` の中に置いている ([references/cells.md](references/cells.md) を参照)。

## リファレンス

- [references/cells.md](references/cells.md) - 組み込み Cell ごとのレシピと、Section・アイコン・全 Cell 共通フィールド。
- [references/updates.md](references/updates.md) - 表示中の画面の更新、Cell の同一性、可視性、UIKit からの利用、コードからのスクロール。
- [references/styling.md](references/styling.md) - `Theme`、`CellStyle`、style modifier、list 外観、Header / Footer。
- [references/custom-cells.md](references/custom-cells.md) - `CustomCell`、再利用のためのラップ関数、独自 Cell 型と Renderer。
