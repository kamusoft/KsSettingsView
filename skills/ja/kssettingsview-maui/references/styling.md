# スタイル

画面の見た目にかかわるレシピ: 画面全体の既定値、Cell ごとの上書き、list の外観、Section 装飾、Header / Footer、配置場所。XAML の断片は [SKILL.md](../SKILL.md) の最小動作コードにある `ks` 名前空間宣言を前提とする。

描画値は次の順で解決される: Cell 種別が意味として持つ値 (ButtonCell のタイトル色など) → Cell ごとの上書き → `SettingsView` の画面全体の既定値 → 現在の外観 (ライト / ダーク) のライブラリ既定または platform 既定。未指定は「次の段から継承する」意思であって「何も使わない」ではない。

## 画面全体の既定値を決める

画面全体の値は `SettingsView` の個別プロパティとして並んでいる。

```xml
<ks:SettingsView BackgroundColor="#F2EFE6"
                 CellBackgroundColor="#FFFFFF"
                 SeparatorColor="#E6DAB9"
                 SelectedColor="#50FFBF00"
                 CellAccentColor="#FFBF00"
                 DisabledTextColor="#999999"
                 CellTitleColor="#555555"
                 CellPlaceholderColor="#B0A98F"
                 HeaderTextColor="#CC9900"
                 HeaderBackgroundColor="#FBF3DA"
                 FooterTextColor="#999999"
                 FooterBackgroundColor="#FBF3DA"
                 ScrollIndicatorVisible="True">
  <ks:Section HeaderText="General">
    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
</ks:SettingsView>
```

`BackgroundColor` は list 全体の下地、`CellBackgroundColor` は Cell の既定背景で、一方から他方を推論しない。`HeaderBackgroundColor` / `FooterBackgroundColor` は両 platform の text 形式の Section / Root Header / Footer 領域を塗る。既定は透明なので、未指定なら list の下地が見える。Header / Footer に View を置いた場合、その見た目は View 自身が持ち、これらのプロパティから背景を塗らない。`CellPlaceholderColor` は全 `EntryCell` のプレースホルダ文字色の既定で、Cell ごとには `PlaceholderColor` で上書きする。どちらも未指定なら OS 既定のプレースホルダ色のままで、ダークモードにも自動で追従する。`SeparatorColor` は区切り線の色で、線の太さは iOS・Android とも 1 物理 pixel に揃う (iOS で、ライブラリが見分けられない線は OS の太さのまま描かれる)。

`ScrollIndicatorVisible` は設定 list と `PickerCell` の候補 list の縦スクロールバーを制御する。未指定時は表示され、表示中の Theme 変更でも行を作り直さず、スクロール位置を動かさずに反映される。回転ホイールの選択面、`CustomCell` の内容、Header / Footer の View 内の list は別の内容なので対象外。

## Cell 1 つの見た目を上書きする

同じ値が Cell ごとにも用意されていて、指定した Cell だけがその値で描かれる。

```xml
<ks:LabelCell Title="Danger zone"
              ValueText="enabled"
              TitleColor="#CC3333"
              ValueTextColor="#CC3333"
              BackgroundColor="#FFF3F3" />
```

操作系の Cell はさらに `AccentColor` を持ち、スイッチのつまみ・チェック印・Picker の強調表示の色になる。

```xml
<ks:SwitchCell Title="Push notifications" On="True" AccentColor="#34C759" />
```

## 選択面の字と確定ボタンの色を決める

`PickerCell`・`NumberPickerCell`・`TimePickerCell`・`DatePickerCell` の選択面の取消・確定まわりの色は、`SettingsView` の 3 つのプロパティで決める。Cell 単位や `CellStyle` に当たるプロパティは無い。ここで指定した色は、Cell 固有の `AccentColor` と `CellAccentColor` より先に効く。

```xml
<ks:SettingsView PickerAccentTextColor="#0A7E5A"
                 PickerConfirmButtonColor="#0A7E5A"
                 AndroidPickerConfirmButtonTextColor="#FFFFFF">
  <ks:Section HeaderText="General">
    <ks:PickerCell Title="Theme"
                   ItemsSource="{Binding Themes}"
                   SelectedIndex="{Binding ThemeIndex}"
                   PageTitle="Select a theme" />
  </ks:Section>
</ks:SettingsView>
```

| プロパティ | 効く所 | 持つ platform |
|---|---|---|
| `PickerAccentTextColor` | 選択面の地に直接載る字 — 取消 (記号の ✕ で描かれる場合を含む)・「今日」・字だけで描かれる完了 / OK。Android はさらに、ホイールで選択中の行の字と、カレンダーの年の一覧の「今年」の字 | iOS / Android |
| `PickerConfirmButtonColor` | 塗りで描かれる確定ボタンの塗り — Android のシート型の OK と、iOS で塗り丸 + ✓ で描かれる完了 | iOS / Android |
| `AndroidPickerConfirmButtonTextColor` | Android の塗りの確定ボタンに載る字。未指定なら画面の `BackgroundColor` の色 | Android だけ (iOS は無視する) |

3 つは互いに独立で、`PickerAccentTextColor` だけを指定しても確定の塗りは変わらない。未指定の部位は既定の色で描かれる — 多くはアクセントの色 (Cell の `AccentColor`、無ければ `CellAccentColor`) で、iOS のホイール型とカレンダー型は Cell の `AccentColor`、無ければ OS の tint を使う。「選ばれていること」を示す部位はアクセントの色のまま変わらない: 選択の印、ホイールの選択中の帯、カレンダーの選択日の塗りと今日の枠、選択中の年の塗り、日付の入力欄の枠、iOS の picker 本体の tint。

iOS の完了は描き方を OS が決めるので、効くプロパティもそれで決まる。字だけで描かれるとき — iOS 26 より前、`DatePickerCell` のカレンダー型、Info.plist の `UIDesignRequiresCompatibility` を true にしたアプリの iOS 26 — は `PickerAccentTextColor`。塗り丸 + ✓ で描かれるとき — 上記以外の iOS 26 と、その設定によらない iOS 27 以降 — は `PickerConfirmButtonColor`。古い SDK でビルドしたアプリは iOS 26 では塗りの場合として扱われ、完了が字だけで描かれても効くのは `PickerConfirmButtonColor` になる。iOS 26 以降のホイール型の ✕ と「今日」は、`PickerAccentTextColor` を指定するまで OS 既定の字の色で描かれる。

Android では、`DatePickerCell.AndroidButtonColor` が `Wheels` 形式のヘッダーの取消の字と OK の塗りに限って 2 つのプロパティより先に効く。OK の上の字・「今日」・ホイールの字・`Calendar` のダイアログには届かない。`Calendar` の年の一覧で今年が選択中の年でもあるときは、`PickerAccentTextColor` ではなく選択中の年の字の色で描かれる。

`null` は未指定で、`AppThemeBinding` はほかの色プロパティと同じく使え、値を変えると、そのあとにユーザーが開く選択面から新しい色になる。

## 選択面の取消と確定の文字をアプリの表示言語に合わせる

`PickerCell`・`NumberPickerCell`・`TimePickerCell`・`DatePickerCell` の選択面の取消と確定 (iOS の完了) の文字は、`SettingsView` の `PickerCancelText` / `PickerConfirmText` で指定する。Cell 単位の指定は無い。アプリの中で表示言語を選べる場合は、アプリの文字をバインドして、言語を切り替えたときに値を差し替える。

```xml
<ks:SettingsView PickerCancelText="{Binding CancelText}"
                 PickerConfirmText="{Binding ConfirmText}">
  <ks:Section HeaderText="General">
    <ks:PickerCell Title="Theme"
                   SelectionMode="Multiple"
                   ItemsSource="{Binding Themes}"
                   SelectedIndices="{Binding ThemeSelection}"
                   PageTitle="Select themes" />
  </ks:Section>
</ks:SettingsView>
```

```csharp
using System.ComponentModel;

public class SettingsViewModel : INotifyPropertyChanged
{
    public event PropertyChangedEventHandler? PropertyChanged;

    public string CancelText { get; private set; } = "Cancel";

    public string ConfirmText { get; private set; } = "Done";

    public void UseJapanese()
    {
        CancelText = "取消";
        ConfirmText = "完了";
        PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(CancelText)));
        PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(ConfirmText)));
    }

    public IList<string> Themes { get; } = ["Light", "Dark"];

    public IList<int> ThemeSelection { get; set; } = [];
}
```

- `null` (既定) と空文字は指定なしで、下の表の文字になる。
- 渡した文字は翻訳も加工もされず 1 行で表示され、読み上げにも使われる。長い文字の表示は保証されないので、短い語を渡す。
- 値を変えると、そのあとに開く選択面から新しい文字になる。
- 確定の操作を持たない単一選択の `PickerCell` には `PickerConfirmText` が効かない。
- 月・曜日・午前と午後の言語は変わらず、OS の言語と地域に従う。「今日」の文字は `DatePickerCell.TodayText` で指定する。

| 選択面 | 指定しないときの文字 |
|---|---|
| Android | OS の取消と OK の文字 |
| iOS の `PickerCell` の一覧、ホイール型 (`NumberPickerCell`・`TimePickerCell`・`Wheels` 形式の `DatePickerCell`) | OS の標準の取消と完了 (記号の場合がある) |
| iOS の `Calendar` 形式の `DatePickerCell` | アプリの翻訳にある `Cancel` / `Done` の文字。無ければ英語 |

iOS 26 以降で取消と完了が記号 (✕ と ✓) で描かれるときは、記号のまま変わらず、指定した文字は読み上げ (VoiceOver) にだけ使われる。`Calendar` 形式の `DatePickerCell` は文字で描かれる。

## ライト / ダーク外観に追随させる

未指定の色はライブラリ既定で描かれ、その既定は端末の外観 — iOS のライト / ダーク、Android の夜間モード — に追随する。そのため色を 1 つも設定していない画面も、ダーク端末で判読できる配色で描かれる。設定した色は両方の外観でそのまま描かれ、ライブラリが別の既定値へ置き換えることはない。外観が切り替わったとき描き直されるのは、未指定のままにした色だけになる。色を null に戻すと次の段 — 画面全体の既定、その先は現在の外観のライブラリ既定 — へ継承が戻る。

両方の外観の色を自分で決めるなら、`SettingsView` の色プロパティを `AppThemeBinding` で書く。外観が切り替わると新しい値がプロパティへ供給され、表示中の画面まで届く。

```xml
<ks:SettingsView BackgroundColor="{AppThemeBinding Light=#F2F2F7, Dark=#000000}"
                 CellBackgroundColor="{AppThemeBinding Light=#FFFFFF, Dark=#1C1C1E}"
                 CellTitleColor="{AppThemeBinding Light=#000000, Dark=#FFFFFF}"
                 SeparatorColor="{AppThemeBinding Light=#C8C7CC, Dark=#38383A}">
  <ks:Section HeaderText="General">
    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
</ks:SettingsView>
```

## Cell 1 つの色を外観に合わせて変える

`AppThemeBinding` の書き方は Section でも Cell でも同じ。Section は置いた `SettingsView` の、Cell は所属する Section の論理子なので、そのプロパティに書いたバインドは外観が切り替わると評価し直される。新しい値はその Cell の内容更新として届き、行は作り直されずにその場で描き直される。購読するコードは要らない。

```xml
<ks:SettingsView CellTitleColor="{AppThemeBinding Light=#000000, Dark=#FFFFFF}">
  <ks:Section HeaderText="Account">
    <ks:ButtonCell Title="Log out"
                   TitleColor="{AppThemeBinding Light=Green, Dark=Magenta}" />
    <ks:EntryCell Title="Name"
                  Placeholder="Taro Yamada"
                  PlaceholderColor="{AppThemeBinding Light=#B0A98F, Dark=#636366}" />
  </ks:Section>
</ks:SettingsView>
```

Cell に載る他の色も書き方は同じ — `CellBase` のテキスト系の色と `BackgroundColor`、それに `AccentColor` / `AndroidButtonColor` のように Cell 種別が意味として持つ色。再評価は色に限らず、この書き方をした bindable property で起きる。`Section.HeaderText` もそうで、この場合は Header の更新として届く。

`DynamicResource` も同じ経路に乗る。Section と Cell はキーを上位のページとアプリの Resources に対して解決するので、そこへ次の値を入れれば追従する。

```xml
<ks:LabelCell Title="Storage" TitleColor="{DynamicResource CellTitleColor}" />
```

追従が止まるところ: コレクションから外した Section / Cell は元の所属先の Resources に追従しなくなるので、値の変更は置かれている間に行う。また `Style` は `Section` にも Cell にも設定できない — どちらも View ではないため。Cell 間で値を共有する手段は Resources 側になる (`SettingsView` 自体には `Style` が効く)。

## MAUI の Style を適用する

`SettingsView` は `View` なので、暗黙 Style と key 付きの XAML `Style` を適用できる。`Section` と `CellBase` は View ではなく論理 `Element` なので、Cell 間で共有する値は一覧にある bindable property または Resources で指定する。Native list の外観を切り替える `ListStyle` は MAUI の `Style` 機構とは別の指定である。

## スタイルプロパティの一覧

画面全体の既定値は `SettingsView` に、Cell ごとの上書きは `CellBase` (全 Cell 共通の基底) に、次のプロパティとして並んでいる。個々の使い方はこのファイルの各レシピが扱う。いずれも bindable property で、対応する `FooProperty` という名前の `BindableProperty` フィールド (例: `CellTitleColorProperty`) を持つ。

`SettingsView` (画面全体の既定):

| 分類 | プロパティ |
|---|---|
| 色・挙動 | `SeparatorColor`、`SelectedColor`、`CellBackgroundColor`、`CellAccentColor`、`DisabledTextColor`、`CellPlaceholderColor`、`ScrollIndicatorVisible`、`RowHeight`、`HasUnevenRows` |
| 選択面の色 | `PickerAccentTextColor`、`PickerConfirmButtonColor`、`AndroidPickerConfirmButtonTextColor` |
| 選択面の文字 | `PickerCancelText`、`PickerConfirmText` |
| Header 書式 | `HeaderTextColor`、`HeaderBackgroundColor`、`HeaderFontFamily`、`HeaderFontSize`、`HeaderFontAttributes`、`HeaderHeight` |
| Footer 書式 | `FooterTextColor`、`FooterBackgroundColor`、`FooterFontFamily`、`FooterFontSize`、`FooterFontAttributes` |
| Cell タイトル既定 | `CellTitleColor`、`CellTitleFontFamily`、`CellTitleFontSize`、`CellTitleFontAttributes` |
| title の折り返し | `CellTitleWrapRatio` (`double?`) |
| Cell 値テキスト既定 | `CellValueTextColor`、`CellValueTextFontFamily`、`CellValueTextFontSize`、`CellValueTextFontAttributes` |
| Cell 説明文既定 | `CellDescriptionColor`、`CellDescriptionFontFamily`、`CellDescriptionFontSize`、`CellDescriptionFontAttributes` |
| Cell ヒント既定 | `CellHintTextColor`、`CellHintFontFamily`、`CellHintFontSize`、`CellHintFontAttributes` |
| アイコン | `CellIconSize`、`CellIconRadius` |
| Section 装飾 | `SectionMargin`、`SectionCornerRadius`、`SectionBorderWidth`、`SectionBorderColor` |

`CellBase` (Cell ごとの上書き):

| 分類 | プロパティ |
|---|---|
| タイトル | `TitleColor`、`TitleFontFamily`、`TitleFontSize`、`TitleFontAttributes` |
| 値テキスト | `ValueTextColor`、`ValueTextFontFamily`、`ValueTextFontSize`、`ValueTextFontAttributes` |
| 説明文 | `DescriptionColor`、`DescriptionFontFamily`、`DescriptionFontSize`、`DescriptionFontAttributes` |
| ヒント | `HintTextColor`、`HintFontFamily`、`HintFontSize`、`HintFontAttributes` |
| Cell・アイコン | `BackgroundColor`、`IconSize`、`IconRadius`、`Height` |
| Cell 固有の操作色 (操作系 Cell) | `AccentColor` |

## フォントを変える

フォントはテキストのスロットごとに 3 つのプロパティに分けて公開されていて、画面全体にも Cell ごとにも指定できる。

```xml
<ks:SettingsView CellTitleFontFamily="OpenSansRegular"
                 CellTitleFontSize="16"
                 CellDescriptionFontSize="12"
                 HeaderFontAttributes="Bold">
  <ks:Section HeaderText="General">
    <ks:LabelCell Title="Highlighted" TitleFontAttributes="Bold" TitleFontSize="18" />
  </ks:Section>
</ks:SettingsView>
```

Android では、`FontFamily` は端末が知っている書体名 (`monospace`・`serif` など) だけが効き、知らない名前は警告なしに既定の書体で描かれる。`ConfigureFonts` で付けた登録名も Android は知らないので、Android ではあてにしない (知らない名前が既定の書体になることは確認済みで、登録名を使う MAUI アプリでの表示は未確認)。`FontAttributes` (太字・斜体) と `FontSize` はどの書体にも重なる。Android で書体が届くのは、行の文字 (title / description / valueText / hintText)、text 形式の Header / Footer、行の値を引き継ぐ選択面。

## Cell の高さを決める

`RowHeight` が画面全体の基準で、`Height` が Cell ごとの上書き。`HasUnevenRows="True"` なら高さは最低値として働き各 Cell が内容に応じて伸び、`False` なら固定される。`RowHeight` は正値だけが有効なので「自動」を意味する数値は無い — どの Cell も内容に合わせたいときは `RowHeight` を指定せず、`HasUnevenRows="True"` に任せる。

```xml
<ks:SettingsView HasUnevenRows="True">
  <ks:Section HeaderText="Account">
    <ks:CommandCell Title="Tanaka Taro" Description="tanaka.taro@example.com" Height="80" />
  </ks:Section>
</ks:SettingsView>
```

## 長い title と値を折り返す

既定では title と値テキストはそれぞれ 1 行で、収まらない分は末尾を省略する。`SettingsView` の `CellTitleWrapRatio` に title が使う幅の比率を指定すると、title と値テキストが横に並んで収まらない行を、省略せずに折り返す。画面全体だけの指定で、Cell ごとの指定は無い。

```xml
<ks:SettingsView CellTitleWrapRatio="0.7">
  <ks:Section HeaderText="Account">
    <ks:LabelCell Title="Email address used for sign-in and account recovery"
                  ValueText="tanaka.taro@example.com" />
  </ks:Section>
</ks:SettingsView>
```

- 横に並んで収まる行は、比率を指定しても見た目が変わらない。
- 収まらない行は、アイコンとスイッチ・矢印などを除いた幅を比率で分ける。片方が使い切らない幅は、もう片方が使う。値テキストのない行は、比率の値によらず title が全幅で折り返す。
- `EntryCell` では比率が title の幅の上限になり、入力欄の幅が残る。
- 折り返した値は、各行の始まりがそろう。
- 0.1 未満は 0.1、0.9 を超える値は 0.9 として扱う。NaN と無限大は未指定になる。
- 行が折り返した文字の分だけ伸びるのは、高さが可変のとき (既定。`HasUnevenRows` が未指定か `True`) だけ。`False` の固定の高さでは折り返しても行は伸びないので、収まる高さを `RowHeight` か Cell の `Height` に指定する。
- 選択面の中の行、`HintText`、`CustomCell` には効かない。

## Section の区切り方を切り替える (Classic の罫線 / Modern の角丸 Container)

`ListStyle` (`SettingsViewStyle` 型) は Section の区切り方を選ぶ。`Classic` は Cell と Section の境界を罫線で引くだけで、Cell は画面の全幅に並ぶ。`Modern` は Section の Cell だけを角丸の Container にまとめ、Section Header / Footer はその Container の外側に置く。切り替えても内容と identity は変わらない。

```xml
<ks:SettingsView ListStyle="Modern">
  <ks:Section HeaderText="General">
    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
</ks:SettingsView>
```

## Modern の Section Container を調整する

Container と Section 周りの余白は 4 つのプロパティで表す。指定は画面内の全 Section に効く。`SectionMargin` の左右は leading / trailing の意味なので文字の流れる向きに従い、`Classic` では上下成分だけが効く。

```xml
<ks:SettingsView ListStyle="Modern"
                 SectionMargin="16,22,16,0"
                 SectionCornerRadius="12"
                 SectionBorderWidth="1"
                 SectionBorderColor="#C7C7CC">
  <ks:Section HeaderText="General">
    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
</ks:SettingsView>
```

未指定のものは platform 既定へ落ちる — 既定の余白と角丸は両 platform で同じ値、Border は描かれない。`Classic` では Cell を全幅に保つため `SectionMargin` の左右成分を無視し、`Modern` では Cell だけを Container に含めて Section の Header / Footer は外側に置く。

## Header と Footer を付ける

Section は `HeaderText` / `FooterText`、画面全体は `RootHeaderText` / `RootFooterText` を持つ。`HeaderHeight` は Section の Header を固定高さにし、はみ出した内容は切り詰められる。

```xml
<ks:SettingsView RootHeaderText="Settings"
                 RootFooterText="Version 1.0.0">
  <ks:Section HeaderText="General"
              FooterText="Applies to this device only."
              HeaderHeight="60">
    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
</ks:SettingsView>
```

## Header と Footer に View を置く

テキストの代わりに任意の MAUI View を置ける。スロットは 4 つ — 画面全体の `RootHeaderView` / `RootFooterView` と Section の `HeaderView` / `FooterView`。View が設定されている間はテキストより優先され、View を null に戻すとテキストの表示に戻る。

```xml
<ks:SettingsView>
  <ks:SettingsView.RootHeaderView>
    <Border BackgroundColor="#DDEBFF" StrokeThickness="0" Padding="16,12">
      <Label TextColor="#1F4E9C" FontAttributes="Bold" Text="Account" />
    </Border>
  </ks:SettingsView.RootHeaderView>

  <ks:Section>
    <ks:Section.HeaderView>
      <Border BackgroundColor="#E4F3E6" StrokeThickness="0" Padding="16,12">
        <Label TextColor="#2E6B33" Text="{Binding SectionCaption}" />
      </Border>
    </ks:Section.HeaderView>

    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
</ks:SettingsView>
```

これらの View はページの logical tree に載り、所有者の `BindingContext` を継承するので、中のバインドは追加の配線なしに解決される。Host の再接続を含め、最初の表示フレームより前に実体化されて届く。View の中身が変わればその場で表示が更新され、`HeaderHeight` で高さを固定していない限り領域も追従する。

上の Header / Footer の書式プロパティが効くのはテキスト形式のときだけ。置いた View の見た目は View 自身が持ち、それらのプロパティを変えても View は作り直されない — 画面の他の部分が描き直される間も、View の中の状態 (入力途中の値・スクロール位置など) が保たれるのはこのため。

## アイコンの大きさを決める

アイコンのサイズと角丸は画面ごとにも Cell ごとにも解決される。

```xml
<ks:SettingsView CellIconSize="32" CellIconRadius="8">
  <ks:Section HeaderText="General">
    <ks:CommandCell Title="Wi-Fi" IconSource="ic_wifi.png" IconSize="24" IconRadius="0" />
  </ks:Section>
</ks:SettingsView>
```

## ページ上のどこに置くか

`SettingsView` は大きさがレイアウト側で決まる場所 — ページ直下・Grid の `*` 行・明示サイズ指定 — に置く。この置き方なら、内容がどれだけの高さになるかをコントロールに問い合わせる場面が生じない。

```xml
<Grid RowDefinitions="Auto,*">
  <Label Margin="16" Text="Settings" />
  <ks:SettingsView Grid.Row="1">
    <ks:Section HeaderText="General">
      <ks:LabelCell Title="Version" ValueText="1.0.0" />
    </ks:Section>
  </ks:SettingsView>
</Grid>
```

内容サイズを問われる配置 — `VerticalStackLayout` の直下、縦 `ScrollView` の content、Grid の `Auto` 行 — は避ける。表示自体は成立するが、Android では list の measure の途中で編集中の入力欄がフォーカスを失うことがある。

MAUI の外観に関する注意: `Section` と `CellBase` は `Element` なので、そこへ書いた `AppThemeBinding` は window ごとの外観ではなくアプリの外観を参照する。window ごとに異なる外観を使うマルチウィンドウ構成では、Cell / Section の色がその window と食い違うことがある。`SettingsView` は `View` なのでこの制約を受けない。
