---
name: kssettingsview-maui
description: KsSettingsView で .NET MAUI の設定画面 (settings screen) を作る - XAML / C# の公開 API (SettingsView, Section, CellBase) が iOS / Android の Native 設定 list を描画し、組み込みの Cell (Label, Command, Button, Switch, Checkbox, Radio, SimpleCheck, Entry, Picker, NumberPicker, TimePicker, DatePicker) と任意の MAUI View を置ける CustomCell、ユーザー操作の双方向バインド (two-way binding)、ItemsSource / ItemTemplate、Header / Footer への View 配置、Classic / Modern の list 外観、ViewModel から Cell・Section・両端へのスクロールを扱う。KsSettingsView.Maui を参照する .NET MAUI アプリで設定ページを追加・変更・レビューするときに使う。
license: MIT
metadata:
  language: ja
  source: https://github.com/kamusoft/KsSettingsView
---

# KsSettingsView for .NET MAUI

KsSettingsView は、iOS の設定アプリのようなリスト形式の設定画面を組み立てる UI ライブラリ。画面は Cell を Section にまとめたツリーとして宣言し、そのツリーがそのまま画面になる。この Skill が扱うのは .NET MAUI 版で、XAML と C# から使えるコントロール一式 (`SettingsView`・`Section`・各 Cell) として提供される。記述は XAML でも C# でもよい。Cell を描くのは各 platform の Native 設定 list で、MAUI 側の型はそこへ渡すデータにあたる。Section と Cell は所有者の論理子として生き続け、Header / Footer の View と `CustomCell.Content` は最初の表示から組み込まれ、View インスタンスを差し替えるまで内部状態を保つ。

## できること

| やりたいこと | 参照先 |
|---|---|
| Cell を置く: ラベル、操作、ボタン、スイッチ、チェックボックス、ラジオ、テキスト入力、リスト選択、数値、時刻、日付 | [references/cells.md](references/cells.md) |
| Cell を Section にまとめる、アイコン・説明・ヒントを付ける、Cell を無効化・非表示にする | [references/cells.md](references/cells.md) |
| 選択面が閉じ切った後に Command を実行する (`PickerCell.SelectedCommand`) | [references/cells.md](references/cells.md) |
| 表示中の画面を変える: Cell と Section の追加・削除・移動・差し替え | [references/updates.md](references/updates.md) |
| ユーザーの操作を ViewModel で受け取る、コレクションから Cell を生成する、ページを離れて戻っても状態を保つ | [references/updates.md](references/updates.md) |
| コードから Cell・Section・先頭・末尾へスクロールさせる (画面を開いた直後や項目を足した直後を含む) | [references/updates.md](references/updates.md) |
| 色・フォント・Cell の高さ、list のスクロールバー、Classic / Modern の list 外観、Section の Container | [references/styling.md](references/styling.md) |
| 長い title と値を省略せずに折り返す (`CellTitleWrapRatio`) | [references/styling.md](references/styling.md) |
| 選択面 (Picker 系) の取消・確定の字と確定ボタンの色を変える (`PickerAccentTextColor`、`PickerConfirmButtonColor`、`AndroidPickerConfirmButtonTextColor`) | [references/styling.md](references/styling.md) |
| 選択面 (Picker 系) の取消・確定の文字をアプリの表示言語に合わせる (`PickerCancelText`、`PickerConfirmText`) | [references/styling.md](references/styling.md) |
| 端末のライト / ダーク外観に追随させる、両外観の色を自分で決める、Cell 1 つの色を外観に合わせて切り替える | [references/styling.md](references/styling.md) |
| スタイルプロパティの一覧を引く (画面全体の既定と Cell ごとの上書き) | [references/styling.md](references/styling.md) |
| Section と画面全体の Header / Footer (任意の View も置ける)、ページ上での配置場所 | [references/styling.md](references/styling.md) |
| 任意の MAUI View を Cell として表示する、再利用できる独自 Cell 型にまとめる | [references/custom-cells.md](references/custom-cells.md) |

## 導入

### ライブラリをビルドに取り込む

アプリの `.csproj` にパッケージ参照を足す。

```xml
<ItemGroup>
  <PackageReference Include="KsSettingsView.Maui" Version="{version}" />
</ItemGroup>
```

`{version}` はプレースホルダで、使う version に置き換える (そのままでは復元に失敗する)。現在の version は、常に最新のリリースへ解決される [latest release](https://github.com/kamusoft/KsSettingsView/releases/latest) のページで確認できる。

足す参照はこの 1 本だけでよく、platform の Binding 層は NuGet の推移参照で入る。そのうえで起動時に 1 度だけ登録する。登録される Handler は 1 件だけで、Cell 種別ごとに足す Handler はない。

```csharp
using KsSettingsView;
using Microsoft.Maui.Hosting;

public static class MauiProgram
{
    public static MauiApp CreateMauiApp()
    {
        MauiAppBuilder builder = MauiApp.CreateBuilder();

        builder
            .UseMauiApp<App>()
            .AddKsSettingsView();

        return builder.Build();
    }
}
```

### バージョン

| 要件 | 最低バージョン |
|---|---|
| .NET SDK | 10.0.401 |
| ターゲットフレームワーク | net10.0-ios, net10.0-android |
| Microsoft.Maui.Controls | 10.0.71 |
| iOS | 16.0 |
| Android | API 29 |

`Microsoft.Maui.Controls` の下限は restore 時に効く: `MauiVersion` が 10.0.71 より低い版 (SDK 10.0.300 のプロジェクトテンプレートが書く 10.0.20 や、10.0.70) のままだと restore が NU1605 (パッケージのダウングレード) で失敗するので、`MauiVersion` は 10.0.71 以上にする。NU1605 を抑止して 10.0.70 に留めてはいけない — パッケージが依存する Android の Binding が `Xamarin.AndroidX.Core` を引き上げ、その版には 10.0.70 の `Microsoft.Maui.dll` が呼ぶメンバーが無いため、TalkBack などのアクセシビリティサービスが画面を問い合わせた時点で Android アプリが `MissingMethodException` で落ちる。10.0.71 はこの呼び出しを持たない。OS の下限はビルド時に効く: パッケージが利用側プロジェクトへ持ち込む検査が、その TFM の `SupportedOSPlatformVersion` が iOS 16.0 / Android API 29 を下回ると `net10.0-ios` / `net10.0-android` のビルドをエラー `KSSV0001` で止める。Android は未設定でも SDK 既定値が下限を下回るため同じく止まるので、両方の値を明示的に宣言しておく。

ターゲットフレームワークは上表の API 版なしを推奨する。この形なら platform asset と推移依存の Binding が選ばれる。TFM に API 版を固定する場合は `net10.0-android36.0` / `net10.0-ios26.0` 以上にする。`net10.0-android35.0` / `net10.0-ios18.0` など古い版を固定すると、restore が警告なく成功しても platform 中立の `lib/net10.0` asset へ静かにフォールバックし、Native Binding 2 件が依存グラフに入らない。パッケージの TFM group には SDK がライブラリに与える既定の platform 版が付いており、その値は .NET SDK 10.0.300 と 10.0.401 で同じである。

```xml
<PropertyGroup>
  <MauiVersion>10.0.71</MauiVersion>
</PropertyGroup>

<PropertyGroup Condition=" $([MSBuild]::GetTargetPlatformIdentifier('$(TargetFramework)')) == 'ios' ">
  <SupportedOSPlatformVersion>16.0</SupportedOSPlatformVersion>
</PropertyGroup>

<PropertyGroup Condition=" $([MSBuild]::GetTargetPlatformIdentifier('$(TargetFramework)')) == 'android' ">
  <SupportedOSPlatformVersion>29</SupportedOSPlatformVersion>
</PropertyGroup>
```

### MAUI 本体の Cell との名前衝突

`SwitchCell` と `EntryCell` は `Microsoft.Maui.Controls` にも同名の型があり、ライブラリの公開型のうち同名になるのはこの 2 型。XAML は `ks:` prefix が名前空間を示すので影響しない。C# では、`using KsSettingsView;` と MAUI の暗黙 using が同居するファイルで型名だけを書くと解決できず、コンパイラが CS0104 (あいまい参照) を報告する。完全修飾 (`KsSettingsView.SwitchCell`) で書くか、そのファイルに using alias を宣言する。

```csharp
using KsSettingsView;
using SwitchCell = KsSettingsView.SwitchCell;

Section account = new() { HeaderText = "Account" };
account.Cells.Add(new SwitchCell { Title = "Push notifications", On = true });
account.Cells.Add(new KsSettingsView.EntryCell { Title = "Name", Placeholder = "Taro Yamada" });
```

### Android のテーマ

Android の Cell はライブラリが同梱する Material3 テーマの中で描画されるので、ホストアプリ側に用意するものはない — 最小テーマの素の `ComponentActivity` を含め、どの Activity 型・XML テーマでも動く。裏返すと隔離でもあり、ホストテーマの色 (dynamic color を含む) はライブラリの Cell には届かないため、見た目の調整は `SettingsView` のスタイル系プロパティで行う ([references/styling.md](references/styling.md))。ライト / ダークは端末の夜間モードとアプリ自身の uiMode 制御に従い、ホストテーマでは決まらない。

## 最小動作コード

```xml
<ContentPage xmlns="http://schemas.microsoft.com/dotnet/2021/maui"
             xmlns:x="http://schemas.microsoft.com/winfx/2009/xaml"
             xmlns:ks="clr-namespace:KsSettingsView;assembly=KsSettingsView.Maui"
             x:Class="MyApp.SettingsPage">
  <ks:SettingsView>
    <ks:Section HeaderText="General">
      <ks:LabelCell Title="Version" ValueText="1.0.0" />
      <ks:SwitchCell Title="Push notifications" On="True" />
    </ks:Section>
  </ks:SettingsView>
</ContentPage>
```

`Root` は `SettingsView` の content property なので Section を直下に並べて書き、`Cells` も `Section` の content property になっている。`SettingsView` は大きさがレイアウト側で決まる場所 — ページ直下・Grid の `*` 行・明示サイズ指定 — に置く。

## リファレンス

- [references/cells.md](references/cells.md) - 組み込み Cell ごとのレシピと、Section・アイコン・全 Cell 共通フィールド。
- [references/updates.md](references/updates.md) - 表示中の画面の更新、双方向バインド、`ItemsSource`、コードからのスクロール、ページを離れても残るもの。
- [references/styling.md](references/styling.md) - 画面全体の既定値、Cell ごとの上書き、list の外観、Section 装飾、Header / Footer、配置。
- [references/custom-cells.md](references/custom-cells.md) - `CustomCell`、再利用のための派生クラス、CustomCell に効かないプロパティ。
