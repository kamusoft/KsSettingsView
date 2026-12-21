# Exploration: maui-ios-apps-crash-on-ios27-without-scene

## 課題 / 動機

MAUI の検証ホスト `maui/tests/KsSettingsView.MauiHost` が、iOS 27.0 の Simulator で起動直後に落ちる。iOS 27 は scene 方式 (画面のライフサイクルを `UIScene` で受け取る方式) に対応しないアプリを起動させず、MauiHost にその設定が無いためである。

- 見つけた場面: `cell-title-multiline` の MAUI の画面の確認 (2026-12-20)。クラッシュの記録の先頭は UIKit の `UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption`
- リポジトリの写しで、`Info.plist` に `UIApplicationSceneManifest` を、コードに `MauiUISceneDelegate` の派生を足すと起動した。リポジトリ側は直していない

同じ設定が無いアプリはほかに 3 つある。どれも起動しての確認はしていない。

| アプリ | `Info.plist` | iOS 27 での起動 |
|---|---|---|
| MauiHost | `maui/tests/KsSettingsView.MauiHost/Platforms/iOS/Info.plist` | 落ちる (確認済み) |
| MAUI の Sample | `samples/maui/KsSettingsView.Sample.Maui/Platforms/iOS/Info.plist` | 未確認 |
| 消費者検証のアプリ | `verification/maui/Platforms/iOS/Info.plist` | 未確認 |
| IntegrationHost (iOS) | `maui/tests/KsSettingsView.IntegrationHost.iOS/Info.plist` | 未確認 |

姉妹リポジトリの KsDialogs も、MAUI の iOS アプリ 3 つ (`../KsDialogs/maui/KsDialogs.Maui.PlacementHost`・`../KsDialogs/samples/maui/KsDialogs.Sample.Maui`・`../KsDialogs/verification/maui`) の `Info.plist` に同じ設定が無い。起動しての確認も、相手側への起票もしていない。

## 検討した選択肢 (却下案と理由を含む)

なし (未検討)。

## 決定事項

## ADR 候補 (作成済み: ADR-NNNN / 未起票: ...)

## 未決の論点

- 未探索 (簡易起票)
- 残り 3 つのアプリも iOS 27 で落ちるか
- IntegrationHost は MAUI を使わない .NET for iOS のアプリなので、`MauiUISceneDelegate` ではない書き方が要るか
- scene 方式にすると、最低対応の iOS 16 やほかの OS のバージョンで動きが変わらないか
- `kasane/handbook/maui/integration-host-verification.md` に、iOS 27 で要る設定を書くか
- 利用者のアプリにも同じ設定が要ることを、公開向けの Skill で案内するか (MAUI のプロジェクトテンプレートが設定を含むかを先に調べる)
- KsDialogs にも起票するか

## UI 素材 (ui/references/ の一覧と注釈)

## 変更級の推奨: 未判定
