# Styling

Recipes for the look of the screen: screen-wide defaults, per-cell overrides, list appearance, section decoration, headers and footers, and where to place the control. XAML fragments assume the `ks` namespace declaration from the minimal example in [SKILL.md](../SKILL.md).

Each drawn value is resolved in this order: a value the cell type owns by meaning (such as a button title color), then the override on the cell, then the screen-wide default on `SettingsView`, then the library default for the current appearance (light or dark) or the platform default. Leaving a property unset means "inherit the next level", not "use nothing".

## Set the defaults for the whole screen

The screen-wide values live on `SettingsView` as individual properties.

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

`BackgroundColor` is the backdrop of the list, `CellBackgroundColor` is the default background of a cell - one is never derived from the other. `HeaderBackgroundColor` and `FooterBackgroundColor` fill the text-form section and root header and footer areas on both platforms. They default to transparent, so an unset value lets the list backdrop show through; a header or footer view is styled by that view and is not painted by these properties. `CellPlaceholderColor` is the default placeholder text color of every `EntryCell`; a cell overrides it with `PlaceholderColor`, and leaving both unset keeps the OS default placeholder color, which adapts to dark mode on its own. `SeparatorColor` colors the separators, which are drawn one physical pixel thick on both iOS and Android (on iOS, a line the library cannot identify keeps the OS thickness).

`ScrollIndicatorVisible` controls the vertical scrollbar of the settings list and the candidate list opened by `PickerCell`. It defaults to visible when left unset, and a theme change applies while the screen is shown without rebuilding rows or moving the scroll position. Wheel surfaces and lists inside `CustomCell` or a header/footer view are separate content and are not affected.

## Override the look of one cell

The same values exist per cell, and only the cells that set them are drawn differently.

```xml
<ks:LabelCell Title="Danger zone"
              ValueText="enabled"
              TitleColor="#CC3333"
              ValueTextColor="#CC3333"
              BackgroundColor="#FFF3F3" />
```

Interactive cells add `AccentColor` for the color of their control - the switch knob, the checkmark, the picker highlight.

```xml
<ks:SwitchCell Title="Push notifications" On="True" AccentColor="#34C759" />
```

## Color the text and confirm button of the picker surfaces

The selection surfaces of `PickerCell`, `NumberPickerCell`, `TimePickerCell`, and `DatePickerCell` take their cancel / confirm colors from three `SettingsView` properties. There is no per-cell or `CellStyle`-level counterpart. A color you set here wins over the cell's own `AccentColor` and over `CellAccentColor`.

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

| Property | Colors | Platforms |
|---|---|---|
| `PickerAccentTextColor` | Text drawn directly on the surface: Cancel (including when it is drawn as the ✕ symbol), Today, and a Done / OK drawn as text only. On Android also the text of the selected wheel row and "this year" in the calendar year list | iOS, Android |
| `PickerConfirmButtonColor` | The fill of a confirm button drawn as a filled shape: the Android sheet OK and the iOS Done drawn as a filled circle with a check | iOS, Android |
| `AndroidPickerConfirmButtonTextColor` | The text on that filled Android confirm button; unset, it uses the screen's `BackgroundColor` | Android only (iOS ignores it) |

The three are independent: setting `PickerAccentTextColor` alone does not change the confirm fill. Each part keeps its own default while its property is unset - mostly the accent color (the cell's `AccentColor`, then `CellAccentColor`); the iOS wheel and calendar forms use the cell's `AccentColor` and otherwise the OS tint. The marks that show what is selected stay on the accent color: the check marks, the wheel selection band, the calendar's selected-day fill and today outline, the selected-year fill, the outline of the date input field, and the tint of the iOS picker itself.

On iOS, the OS decides how Done is drawn, so which property applies depends on it. It is text only - `PickerAccentTextColor` - before iOS 26, in the calendar form of `DatePickerCell`, and on iOS 26 for an app whose Info.plist sets `UIDesignRequiresCompatibility` to true. It is a filled circle with a check - `PickerConfirmButtonColor` - on iOS 26 otherwise and on iOS 27 and later regardless of that setting. An app built with an older SDK is treated as the filled case on iOS 26 even if Done is drawn as text, so `PickerConfirmButtonColor` is the property that applies there. On iOS 26 and later the ✕ and Today of the wheel forms use the OS default text color until you set `PickerAccentTextColor`.

On Android, `DatePickerCell.AndroidButtonColor` wins over both properties for the Cancel text and the OK fill in the header of the `Wheels` form only; it does not reach the text on OK, Today, the wheel text, or the `Calendar` dialog. In the `Calendar` year list, when this year is also the selected year, it is drawn in the selected-year text color instead of `PickerAccentTextColor`.

`null` means unset, `AppThemeBinding` works as on the other color properties, and a change applies from the next surface the user opens.

## Match the cancel and confirm text of selection surfaces to the app language

Set the cancel and confirm (Done on iOS) text on the selection surfaces of `PickerCell`, `NumberPickerCell`, `TimePickerCell`, and `DatePickerCell` with `PickerCancelText` / `PickerConfirmText` on `SettingsView`. There is no per-Cell setting. If users can choose the display language inside your app, bind your own strings and replace the values when the language changes.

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

- `null` (the default) and the empty string mean unset, which gives the text in the table below.
- The text you pass is shown as is on one line, without translation, and is also used by screen readers. Long text is not guaranteed to fit, so pass short words.
- A changed value applies to selection surfaces opened afterwards.
- `PickerConfirmText` has no effect on a single-selection `PickerCell`, which has no confirm action.
- The language of months, weekdays, and AM/PM does not change; it follows the OS language and region. Set the "today" text with `DatePickerCell.TodayText`.

| Selection surface | Text when unset |
|---|---|
| Android | The OS cancel and OK strings |
| iOS `PickerCell` list and wheel surfaces (`NumberPickerCell`, `TimePickerCell`, `Wheels` `DatePickerCell`) | The OS standard Cancel and Done (possibly symbols) |
| iOS `Calendar` `DatePickerCell` | The `Cancel` / `Done` strings in your app's localization, or English if there are none |

On iOS 26 and later, when cancel and Done are drawn as symbols (✕ and ✓), they stay symbols and the text you set is used only for VoiceOver. The `Calendar` `DatePickerCell` draws text.

## Follow the light and dark appearance

A color you leave unset is drawn from the library default, and those defaults follow the appearance of the device - light and dark on iOS, night mode on Android - so a screen that sets no colors at all stays readable in dark. A color you do set is drawn as you gave it in both appearances; the library does not swap your value for a default of its own, and when the appearance changes only the colors left unset are resolved again. Setting a color back to null hands it back to the next level - the screen-wide default, and then the library default for the current appearance.

To decide both appearances yourself, write the color properties of `SettingsView` with `AppThemeBinding`. Switching the appearance supplies the new value to the property, and it reaches the screen while the page is on display.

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

## Change the colors of one cell with the appearance

`AppThemeBinding` is written the same way on a section and on a cell. A section is a logical child of the `SettingsView` it sits in and a cell of its section, so a binding on their properties is re-evaluated when the appearance changes, and the new value arrives as a content update that redraws the row where it is instead of rebuilding it. No subscription code is involved.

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

The other colors that sit on a cell are written the same way - the text colors and `BackgroundColor` of `CellBase`, and the colors a cell type owns by meaning such as `AccentColor` and `AndroidButtonColor`. Re-evaluation is not limited to colors: it happens for any bindable property you write this way, `Section.HeaderText` included, where the new value arrives as a header update.

`DynamicResource` follows the same path. A section or a cell resolves the key against the resources of the page and the application above it, and picks up the value you put there next.

```xml
<ks:LabelCell Title="Storage" TitleColor="{DynamicResource CellTitleColor}" />
```

Where this stops: a section or a cell you take out of its collection no longer follows the resources of its former owner, so change its values while it is still placed. A `Style` cannot be set on a `Section` or a cell, because neither is a view - values shared across cells go through resources, while a `Style` still applies to the `SettingsView` itself.

## Apply a MAUI style

`SettingsView` is a `View`, so implicit and keyed XAML `Style` values can target it. `Section` and `CellBase` are logical `Element` children rather than views, so use their listed bindable properties or resources for shared cell values. `ListStyle` controls the native list appearance and is separate from MAUI's `Style` mechanism.

## Style property list

The screen-wide defaults live on `SettingsView` and the per-cell overrides on `CellBase` (the base shared by the cells), as the properties below; the recipes in this file show them in use. Each is a bindable property with a matching `BindableProperty` field named `FooProperty` (for example `CellTitleColorProperty`).

`SettingsView` (screen-wide defaults):

| Category | Properties |
|---|---|
| Colors and behavior | `SeparatorColor`, `SelectedColor`, `CellBackgroundColor`, `CellAccentColor`, `DisabledTextColor`, `CellPlaceholderColor`, `ScrollIndicatorVisible`, `RowHeight`, `HasUnevenRows` |
| Picker surface colors | `PickerAccentTextColor`, `PickerConfirmButtonColor`, `AndroidPickerConfirmButtonTextColor` |
| Picker surface text | `PickerCancelText`, `PickerConfirmText` |
| Header format | `HeaderTextColor`, `HeaderBackgroundColor`, `HeaderFontFamily`, `HeaderFontSize`, `HeaderFontAttributes`, `HeaderHeight` |
| Footer format | `FooterTextColor`, `FooterBackgroundColor`, `FooterFontFamily`, `FooterFontSize`, `FooterFontAttributes` |
| Cell title defaults | `CellTitleColor`, `CellTitleFontFamily`, `CellTitleFontSize`, `CellTitleFontAttributes` |
| Title wrapping | `CellTitleWrapRatio` (`double?`) |
| Cell value text defaults | `CellValueTextColor`, `CellValueTextFontFamily`, `CellValueTextFontSize`, `CellValueTextFontAttributes` |
| Cell description defaults | `CellDescriptionColor`, `CellDescriptionFontFamily`, `CellDescriptionFontSize`, `CellDescriptionFontAttributes` |
| Cell hint defaults | `CellHintTextColor`, `CellHintFontFamily`, `CellHintFontSize`, `CellHintFontAttributes` |
| Icons | `CellIconSize`, `CellIconRadius` |
| Section decoration | `SectionMargin`, `SectionCornerRadius`, `SectionBorderWidth`, `SectionBorderColor` |

`CellBase` (per-cell overrides):

| Category | Properties |
|---|---|
| Title | `TitleColor`, `TitleFontFamily`, `TitleFontSize`, `TitleFontAttributes` |
| Value text | `ValueTextColor`, `ValueTextFontFamily`, `ValueTextFontSize`, `ValueTextFontAttributes` |
| Description | `DescriptionColor`, `DescriptionFontFamily`, `DescriptionFontSize`, `DescriptionFontAttributes` |
| Hint | `HintTextColor`, `HintFontFamily`, `HintFontSize`, `HintFontAttributes` |
| Cell and icon | `BackgroundColor`, `IconSize`, `IconRadius`, `Height` |
| Cell-specific control color (interactive cells) | `AccentColor` |

## Change fonts

Fonts are exposed as three separate properties per text slot, screen-wide and per cell.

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

On Android, a `FontFamily` takes effect only for a name the device knows, such as `monospace` or `serif`; any other name is drawn in the default font without a warning. A name registered with `ConfigureFonts` is not known to Android either, so do not rely on it there (the fallback for unknown names is confirmed; how a registered name displays in a MAUI app is not). `FontAttributes` (bold, italic) and `FontSize` apply with any family. On Android the font reaches the row text (title, description, value text, hint), text-form headers and footers, and the selection surfaces that inherit the row's values.

## Control cell height

`RowHeight` is the screen-wide baseline and `Height` overrides it for one cell. With `HasUnevenRows="True"` the height acts as a minimum and each cell grows to fit its content; with `False` the height is fixed. Only a positive `RowHeight` counts, so there is no number that means "measure it": leave the property unset and let `HasUnevenRows="True"` give you cells that fit their content.

```xml
<ks:SettingsView HasUnevenRows="True">
  <ks:Section HeaderText="Account">
    <ks:CommandCell Title="Tanaka Taro" Description="tanaka.taro@example.com" Height="80" />
  </ks:Section>
</ks:SettingsView>
```

## Wrap a long title and value

By default the title and the value text each stay on one line, and whatever does not fit is cut off with an ellipsis. Set `CellTitleWrapRatio` on `SettingsView` to the share of the width the title gets, and rows whose title and value text do not fit side by side wrap instead of being cut off. It is a screen-wide property only; there is no per-cell setting.

```xml
<ks:SettingsView CellTitleWrapRatio="0.7">
  <ks:Section HeaderText="Account">
    <ks:LabelCell Title="Email address used for sign-in and account recovery"
                  ValueText="tanaka.taro@example.com" />
  </ks:Section>
</ks:SettingsView>
```

- A row whose title and value text fit side by side looks the same with or without the ratio.
- A row that does not fit splits the width that remains beside the icon and the switch, arrow or other accessory by the ratio. When one side does not use its share, the other side uses the rest. A row with no value text lets the title wrap across the full width, whatever the ratio is.
- On an `EntryCell` the ratio is the upper limit of the title width, and the input field keeps the remaining width.
- A wrapped value starts each line at the same position.
- A value below 0.1 is treated as 0.1 and a value above 0.9 as 0.9. NaN and infinity count as unset.
- A row grows to show the wrapped text only when the height is variable (the default: `HasUnevenRows` unset or `True`). With the fixed height of `False` the text wraps but the row does not grow, so set a height that fits through `RowHeight` or the cell's `Height`.
- Rows inside a selection surface, `HintText`, and `CustomCell` are not affected.

## Choose how sections are separated (Classic separators / Modern rounded boxes)

`ListStyle` (of type `SettingsViewStyle`) chooses how sections are separated. `Classic` only draws separator lines between cells and sections, and cells span the full width of the screen. `Modern` wraps just the cells of each section in a rounded box, with the section header and footer outside the box. Switching does not change the content or the identity of anything.

```xml
<ks:SettingsView ListStyle="Modern">
  <ks:Section HeaderText="General">
    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
</ks:SettingsView>
```

## Tune the Modern section box

Four properties describe the box and the spacing around each section. They apply to every section on the screen. Left and right of `SectionMargin` mean leading and trailing, so they follow the reading direction; in `Classic` only the vertical parts apply.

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

Leaving one unset falls back to the platform default: the default margin and corner radius are shared by both platforms, and no border is drawn. In `Classic`, the horizontal components of `SectionMargin` are ignored so cells remain full width; in `Modern`, the container covers the cells only, with section headers and footers outside it.

## Add headers and footers

Sections take `HeaderText` and `FooterText`; the screen takes `RootHeaderText` and `RootFooterText`. `HeaderHeight` fixes the height of one section header, and content that does not fit is clipped.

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

## Put a view in a header or footer

Any MAUI view can take the place of the text. There are four slots - `RootHeaderView` and `RootFooterView` on the screen, `HeaderView` and `FooterView` on a section. While a view is set it wins over the text, and setting the view back to null falls back to the text.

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

These views join the page's logical tree and inherit the `BindingContext` of their owner, so bindings inside them work without extra wiring. They are materialized before the host's first rendered frame, including after a reconnect. Changing what a view shows updates it in place, and the area grows with it unless `HeaderHeight` fixes the height.

The header and footer style properties above shape the text form only. A view you place is styled by the view itself, and a change to those properties does not rebuild it - which is also what keeps the state inside it (an entry being edited, a scroll position) while the rest of the screen is redrawn.

## Size the icons

Icon size and corner radius are resolved per screen and per cell.

```xml
<ks:SettingsView CellIconSize="32" CellIconRadius="8">
  <ks:Section HeaderText="General">
    <ks:CommandCell Title="Wi-Fi" IconSource="ic_wifi.png" IconSize="24" IconRadius="0" />
  </ks:Section>
</ks:SettingsView>
```

## Place the control on a page

Give `SettingsView` a placement whose size the layout decides: directly in a page, in a `*` grid row, or with an explicit size. In those placements the control is never asked how tall its content would be.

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

Avoid placements that ask the control for its content size - inside a `VerticalStackLayout`, as the content of a vertical `ScrollView`, or in an `Auto` grid row. The screen still renders, but on Android a field being edited can lose focus while the list is measured.

One MAUI appearance caveat: `Section` and `CellBase` are `Element` objects, so their `AppThemeBinding` resolves from the application appearance rather than a per-window appearance. In a multi-window app whose windows use different appearances, those bindings can therefore differ from the window containing the list. `SettingsView` is a `View` and does not have that limitation.
