# API mapping: AiForms.SettingsView to KsSettingsView

Old-to-new tables grouped by what you are migrating. In every table the first column is the AiForms member and the second is the KsSettingsView member. "Not provided" means the member has no counterpart; the notes column then gives the replacement approach. "Not provided yet" means it is planned for a later phase rather than dropped on purpose. Names given without a type are unchanged in type as well as in name; a default is shown only where it changes what unannotated code does.

## Change the namespace and the startup registration

Everything you reference from XAML or C# moves to one namespace, and registration collapses to a single call.

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `AiForms.Settings` namespace | `KsSettingsView` | XAML: `clr-namespace:KsSettingsView;assembly=KsSettingsView.Maui` (was `clr-namespace:AiForms.Settings;assembly=SettingsView`). The namespace is `KsSettingsView`; the assembly and the package are `KsSettingsView.Maui` - the asymmetry is deliberate, so do not write the package ID into `using` or `clr-namespace` |
| `AiForms.Maui.SettingsView` NuGet package | `KsSettingsView.Maui` NuGet package | The package name is the whole change; the binding packages come in transitively |
| `MauiAppBuilder.UseSettingsView(bool)` | `MauiAppBuilder.AddKsSettingsView()` | The `bool` selected the leak workaround, which no longer exists |
| `IMauiHandlersCollection.AddSettingsViewHandler()` | Not provided | `AddKsSettingsView()` registers the one handler there is |
| Per-cell handler registrations | Not provided | Cells are data converted to native cells, not handler-backed views |

One thing the new namespace brings that `AiForms.Settings` did not: `KsSettingsView.SwitchCell` and `KsSettingsView.EntryCell` share their names with types in `Microsoft.Maui.Controls`. XAML is unaffected, because the `ks:` prefix names the namespace. In C# - the place where an AiForms port builds cells by hand - a file with `using KsSettingsView;` next to the implicit MAUI usings cannot resolve the bare names and the compiler reports CS0104 (ambiguous reference). Write `KsSettingsView.SwitchCell` / `KsSettingsView.EntryCell` in full, or declare a using alias such as `using SwitchCell = KsSettingsView.SwitchCell;` in that file. The kssettingsview-maui Skill covers this under "Name collisions with MAUI's own cells" in its SKILL.md.

## Rebuild the screen skeleton

The container types keep their names. The section header string is the one rename to watch for.

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `SettingsView` | `SettingsView` | Content property is `Root`; sections are written directly inside it |
| `SettingsRoot` | `SettingsRoot` | `ObservableCollection<Section>`, the default value of `SettingsView.Root` |
| `Section` | `Section` | Content property is `Cells` (`IList<CellBase>`). The old `Section` derived from `SectionBase : Element, IList<CellBase>`, so it *was* the collection: C# such as `section.Add(cell)`, `section[0]`, `section.Count` and `section.CollectionChanged` becomes `section.Cells.Add(cell)` and so on. XAML is unaffected |
| `SettingsModel` | Not provided | Bind `ItemsSource` / `ItemTemplate` on `SettingsView` or `Section` directly |
| `Section.Title` (`string`) | `Section.HeaderText` (`string?`) | Declared on `SectionBase` in AiForms |
| `Section.TextColor` (`Color`, `Colors.Black`) | `SettingsView.HeaderTextColor` (`Color?`) | The header text color is a screen-wide setting now; there is no per-section override |
| `Section.FooterText` | `Section.FooterText` | |
| `Section.HeaderView` / `FooterView` | `Section.HeaderView` / `FooterView` (`View?`) | A view wins over the text while both are set; clearing the view falls back to the text |
| `Section.HeaderHeight` (`double`, -1) | `Section.HeaderHeight` (`double?`) | null defers to the platform default |
| `Section.IsVisible` | `Section.IsVisible` | |
| `Section.FooterVisible` | `Section.IsFooterVisible` | `Section.IsHeaderVisible` is the new counterpart for the header |
| `Section.UseDragSort` | Not provided yet | Reordering by drag is on the roadmap, not in this release |
| The tree-change events on `Section`, `SettingsRoot` and `SettingsView`: `SectionCollectionChanged`, `SectionPropertyChanged`, `CellPropertyChanged`, `CollectionChanged`, `ModelChanged` | Not provided | They reported tree changes to the renderer. Observe your own collections and cell properties instead |
| `Section.MoveCellWithoutNotify()` and the other `*WithoutNotify` methods | Not provided | They existed to support drag reordering |
| `CellBase.Section` | Not provided | A cell holds no back-reference to its section |
| `CellBase.Reload()` | Not provided | Property changes reach the screen on their own; there is no forced redraw |
| `CellBase.SetEnabledAppearance(bool)` | `CellBase.IsEnabled` | Appearance follows the property |
| `CellBase.Tapped` (public event on every cell) | `Tapped` event on `CommandCell`, `ButtonCell` and `CustomCell` only | Narrower than before: fires before `Command`. A `LabelCell`, `SwitchCell` or other cell whose `Tapped` you subscribed to has to become a `CommandCell` or a `CustomCell` |
| `CellBase.OnTapped()` (internal) | Not provided | Only reachable if you derived from `CellBase` and called or overrode it; raise taps through `Command` or `Tapped` |

A `Section` and a cell are logical children of what they belong to (`SettingsView` and `Section`). `{Binding}` resolves through the inherited `BindingContext`, and `DynamicResource` and `AppThemeBinding` are re-evaluated on any bindable property you set - they follow a swap of an ancestor's resources (page or app) and a change of the app's appearance. A section or cell taken out of its owner (`Parent` is null) no longer follows the old owner's resources. `x:Reference` is a separate mechanism that goes through the namescope: the one-time initial resolution reaches the cell, nothing after it does. Header / footer views and `CustomCell.Content` are logical children in the same way and inherit their owner's `BindingContext`.

`Section` and `CellBase` are `Element`s rather than `View`s, so MAUI's `Style` mechanism cannot target them; use their bindable properties or resources for shared values. `SettingsView` itself is a `View`, so implicit and keyed `Style`s still apply there. In a multi-window app, an `AppThemeBinding` on a section or cell follows `Application.Current` rather than the individual window; put per-window appearance values on `SettingsView`'s screen-wide properties when that distinction matters.

## Translate the fields every cell shares

The 22 shared `CellBase` properties all survive. The systematic change is the sentinel: AiForms used `-1.0` and `KnownColor.Default` to mean "fall back to the screen default", KsSettingsView uses a nullable type with `null`. A color that is null at every level lands on the library default for the current appearance (see "Decide the colors for light and dark").

| AiForms `CellBase` | KsSettingsView `CellBase` | Notes |
|---|---|---|
| `Title` (`string`) | `Title` (`string`) | Non-nullable, defaults to the empty string |
| `TitleColor` (`Color`) | `TitleColor` (`Color?`) | null inherits the screen default |
| `TitleFontSize` (`double`, -1) | `TitleFontSize` (`double?`) | null instead of -1 |
| `TitleFontFamily` | `TitleFontFamily` | |
| `TitleFontAttributes` (`FontAttributes?`) | `TitleFontAttributes` (`FontAttributes?`) | |
| `Description` | `Description` | |
| `DescriptionColor` (`Color`) | `DescriptionColor` (`Color?`) | |
| `DescriptionFontSize` (`double`, -1) | `DescriptionFontSize` (`double?`) | |
| `DescriptionFontFamily` | `DescriptionFontFamily` | |
| `DescriptionFontAttributes` | `DescriptionFontAttributes` | |
| `HintText` | `HintText` | |
| `HintTextColor` (`Color`) | `HintTextColor` (`Color?`) | |
| `HintFontSize` (`double`, -1) | `HintFontSize` (`double?`) | |
| `HintFontFamily` | `HintFontFamily` | |
| `HintFontAttributes` | `HintFontAttributes` | |
| `BackgroundColor` (`Color`) | `BackgroundColor` (`Color?`) | |
| `IconSource` (`ImageSource`) | `IconSource` (`ImageSource?`) | Still resolved through the MAUI image source service, asynchronously |
| `IconSize` (`Size`) | `IconSize` (`double?`) | One number, used as the side of a square |
| `IconRadius` (`double`, -1) | `IconRadius` (`double?`) | |
| `IsVisible` | `IsVisible` | |
| `Height` (`double`, -1) | `Height` (`double?`) | |
| `IsEnabled` | `IsEnabled` | |

`ValueTextColor`, `ValueTextFontSize`, `ValueTextFontFamily` and `ValueTextFontAttributes` were declared on `LabelCell` (and again on `EntryCell`) in AiForms. They now sit on `CellBase`, so they apply to every cell that shows a value string.

## Show a read-only value (LabelCell)

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `LabelCell.ValueText` | `LabelCell.ValueText` | Each cell type now declares its own `ValueText` instead of inheriting it. `CommandCell` and `PickerCell` already had a usable one; `NumberPickerCell`, `TimePickerCell` and `DatePickerCell` inherited one but hid it with `private new`, and now expose it again; `ButtonCell`, `SwitchCell`, `CheckboxCell`, `SimpleCheckCell` and `RadioCell` gain one they never had. `CustomCell` is the only cell without a `ValueText` |
| `LabelCell.ValueTextColor` and the value-text font properties | `CellBase.ValueTextColor` and the same font properties | Moved up to the base type |
| `LabelCell.IgnoreUseDescriptionAsValue` | Not provided | `UseDescriptionAsValue` is gone, so there is nothing to opt out of; set `Description` and `ValueText` separately |

## Run an action from a cell (CommandCell / ButtonCell)

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `CommandCell.Command` / `CommandParameter` | `CommandCell.Command` / `CommandParameter` | Effective enabled state is `IsEnabled && Command.CanExecute(CommandParameter)` and follows `CanExecuteChanged`; `Tapped` fires before `Command` |
| `CommandCell.HideArrowIndicator` (`bool`) | `CommandCell.HideArrow` (`bool`) | |
| `CommandCell.KeepSelectedUntilBack` | Not provided | The selection highlight follows the platform default |
| `ButtonCell.TitleAlignment` (`TextAlignment`, `Center`) | `ButtonCell.TitleAlignment` (`TextAlignment?`) | null takes the platform default. Visible on cells without a `ValueText`, since a value string leaves the title only the width it needs |
| `ButtonCell.Command` / `CommandParameter` | `ButtonCell.Command` / `CommandParameter` | |
| `SettingsView.ShowArrowIndicatorForAndroid` | Not provided | The indicator behaves the same on both platforms; hide it per cell with `HideArrow` |

AiForms hid `Description` and its font properties on `ButtonCell` with `private new`, and KsSettingsView keeps `Description` out of that cell for the same reason: it is accepted and silently ignored. `HintText` is the difference - a `ButtonCell` does show it.

## Toggle a value (SwitchCell / CheckboxCell / SimpleCheckCell)

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `SwitchCell.On` | `SwitchCell.On` | Two-way by default, as before. In C# write the type as `KsSettingsView.SwitchCell` or through a using alias - the bare name collides with `Microsoft.Maui.Controls.SwitchCell` (see the namespace section) |
| `SwitchCell.AccentColor` (`Color`) | `SwitchCell.AccentColor` (`Color?`) | |
| `CheckboxCell.Checked` | `CheckboxCell.Checked` | Two-way by default, as before |
| `CheckboxCell.AccentColor` (`Color`) | `CheckboxCell.AccentColor` (`Color?`) | |
| `SimpleCheckCell.Checked` (one-way) | `SimpleCheckCell.Checked` (two-way) | The binding mode changed; a one-way binding in your XAML keeps working, a plain `{Binding}` now also writes back |
| `SimpleCheckCell.Value` (`object`) | Not provided | Keep the payload in the view model; `ValueText` covers the text shown on the right |
| `SimpleCheckCell.AccentColor` (`Color`) | `SimpleCheckCell.AccentColor` (`Color?`) | |

## Pick one option in a group (RadioCell)

The selected value keeps its name but changes shape: it was an attached property you set once on the `Section`, and it is now an ordinary property that every member of the group carries. Group membership, which the section used to imply, is stated per cell as a string.

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `RadioCell.SelectedValue` (attached, `object`, two-way, set on the `Section` or another parent) | `RadioCell.SelectedValue` (`string`, two-way, set on each cell) | Same name, different shape. Accessors were `RadioCell.GetSelectedValue` / `SetSelectedValue`; there is no attached property now. Picking a cell writes the value on every cell with the same `GroupId` |
| (implied by the section the cells sat in) | `RadioCell.GroupId` (`string`) | Identifies the group; cells in different sections may share one |
| `RadioCell.Value` (`object`) | `RadioCell.Value` (`string`) | Strings only; map your enum or id to a string |
| `RadioCell.AccentColor` (`Color`) | `RadioCell.AccentColor` (`Color?`) | |

Before, in AiForms:

```xml
<sv:Section sv:RadioCell.SelectedValue="{Binding SelectedTheme}">
  <sv:RadioCell Title="Light" Value="light" />
  <sv:RadioCell Title="Dark" Value="dark" />
</sv:Section>
```

After, in KsSettingsView:

```xml
<ks:Section>
  <ks:RadioCell Title="Light" GroupId="theme" Value="light" SelectedValue="{Binding SelectedTheme}" />
  <ks:RadioCell Title="Dark" GroupId="theme" Value="dark" SelectedValue="{Binding SelectedTheme}" />
</ks:Section>
```

Cells generated from a collection need one more step. Each generated cell takes the item as its `BindingContext`, so the group's selected value has to be reachable from the item: give the item view model a property that reads and writes the value on its owner, and bind `SelectedValue` to that.

```xml
<ks:Section ItemsSource="{Binding ThemeOptions}">
  <ks:Section.ItemTemplate>
    <DataTemplate>
      <ks:RadioCell Title="{Binding Label}"
                    GroupId="theme"
                    Value="{Binding Id}"
                    SelectedValue="{Binding Owner.SelectedTheme}" />
    </DataTemplate>
  </ks:Section.ItemTemplate>
</ks:Section>
```

## Take text input (EntryCell)

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `EntryCell.ValueText` | `EntryCell.ValueText` (`string`) | Two-way by default; non-nullable. In C# write the type as `KsSettingsView.EntryCell` or through a using alias - the bare name collides with `Microsoft.Maui.Controls.EntryCell` (see the namespace section) |
| `EntryCell.MaxLength` (`int`, -1) | `EntryCell.MaxLength` (`int?`) | -1 meant no limit; null means no limit |
| `EntryCell.Keyboard` | `EntryCell.Keyboard` (`Keyboard?`) | Still `Microsoft.Maui.Keyboard` |
| `EntryCell.Placeholder` | `EntryCell.Placeholder` | |
| `EntryCell.PlaceholderColor` | `EntryCell.PlaceholderColor` (`Color?`) | Resolved as this value, then `SettingsView.CellPlaceholderColor`, then the platform default. That last step is the `UITextField` default placeholder color on iOS and the hint color of the theme the library bundles (derived from Material3 DayNight) on Android; both follow the appearance (dark mode). The Android default is not read from the host app's XML theme, so declaring a dark theme there does not move the placeholder color; it switches with the device night mode and the app's own uiMode control (`AppCompatDelegate.setDefaultNightMode` and the like) instead |
| `EntryCell.TextAlignment` (`TextAlignment`, `End`) | `EntryCell.TextAlignment` (`TextAlignment?`) | The old default was `End`; null now takes the platform default |
| `EntryCell.AccentColor` (`Color`) | `EntryCell.AccentColor` (`Color?`) | |
| `EntryCell.IsPassword` | `EntryCell.IsPassword` | |
| `EntryCell.Completed` (public event) and `CompletedCommand` | Not provided | Both are gone, so delete the handler as well as the command. The two-way `ValueText` binding is the only path out; react in the property setter behind it |
| `EntryCell.SendCompleted()` | Not provided | It raised `Completed` and ran `CompletedCommand` |
| `EntryCell.SetFocus()` | Not provided | Focus cannot be driven from MAUI; the cell takes focus when the user taps it |
| `EntryCell.ShowDoneButtonOnIOS` (`bool`) | Not provided | The iOS keyboard accessory is the platform default |
| `EntryCell.ValueTextColor` and the value-text font properties | `CellBase.ValueTextColor` and the same font properties | On Android the input field follows the value-text font family and size too; with none set it takes the title's family and size. A password row (dots) keeps its monospace typeface and follows only the size |

## Pick from a list (PickerCell)

The shape survives: an untyped list of objects, a display property named as a string, and a two-way `SelectedItem`. What changed is underneath - the authoritative selection is now an index, the items are snapshotted when you set them, and the multi-select default flipped.

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `PickerCell.ItemsSource` (`IList`) | `PickerCell.ItemsSource` (`IList?`) | Still any objects. Null elements are rejected with `ArgumentException` - allowing them would make `SelectedItem == null` ambiguous with "no selection". Setting the property snapshots the elements and their display strings; in-place changes to the collection are not observed, so replace the list to update it |
| `PickerCell.DisplayMember` (property name) | `PickerCell.DisplayMember` (`string?`) | Same idea: a public instance parameterless readable property of the element's runtime type, resolved by reflection - a dot-separated path is not supported. Unset or unresolved falls back to `ToString()`. Under trimming, a property referenced only by this string has to be preserved by you, or the `ToString()` fallback kicks in |
| `PickerCell.SubDisplayMember` | `PickerCell.SubDisplayMember` (`string?`) | Secondary line on the selection surface. Null, an unresolved name, a null value or an empty string all mean no secondary text; it never enters the cell's `ValueText` |
| `PickerCell.SelectedItem` (`object`, two-way) | `PickerCell.SelectedItem` (`object?`, two-way) | Still two-way, but derived: the authoritative single selection is `SelectedIndex` (`int?`, two-way). Setting `SelectedItem` reverse-looks-up the first value-equal element; a value not among the items means no selection. A value set before `ItemsSource` arrives is held and resolved once the items arrive, so XAML attribute order does not lose the initial selection |
| `PickerCell.SelectedItems` (`IList`, two-way) | `PickerCell.SelectedItems` (`IList?`, two-way) | Derived from `SelectedIndices` (`IList<int>?`, two-way; ascending and de-duplicated). Elements not among the items are dropped, duplicates collapse to one index, and null means no selection - the list you set is not guaranteed to come back as-is |
| `PickerCell.SelectionMode` (`Microsoft.Maui.Controls.SelectionMode`, `Multiple`) | `PickerCell.SelectionMode` (`PickerSelectionMode`, `Single`) | **The default flipped**: a cell that never set `SelectionMode` becomes single-select. The old type was the MAUI one, whose `None` member has no counterpart; `Single` and `Multiple` carry over by name |
| `PickerCell.MaxSelectedNumber` | `PickerCell.MaxSelectedNumber` | 0 still means no limit |
| `PickerCell.PageTitle` | `PickerCell.PageTitle` (`string?`) | |
| `PickerCell.AccentColor` (`Color`) | `PickerCell.AccentColor` (`Color?`) | |
| `PickerCell.SelectedCommand` | `PickerCell.SelectedCommand` (`ICommand?`, one-way, null) | Restored under the same name. Fires only after the native selection surface has completely closed following a confirmed selection - not when you set a selection property from code, and not on cancel or a non-confirming dismiss. The selection values are written back and cross-derived at confirmation, before the surface closes; the command then runs after closure, so it observes the new selection and can open another dialog or navigate without a timing delay. Its argument is `SelectedItem` for a single-selection notification and `SelectedItems` for a multiple-selection notification, as in AiForms; the value is whatever the Cell holds when the close notification arrives, so a change during dismissal is visible. Re-confirming the same selection executes it again. `Execute` is called without checking `CanExecute` (AiForms-compatible); there is no `CommandParameter` |
| `PickerCell.SelectedItemsOrderKey` | Not provided | Order `ItemsSource` yourself before binding |
| `PickerCell.UseNaturalSort` | Not provided | Sort the strings yourself before binding. The public `NaturalComparer` / `NaturalSortOrder` / `NaturalComparerOptions` types that backed it are not carried over either |
| `PickerCell.UseAutoValueText` | Not provided | While `ValueText` is null the cell shows the current selection; set `ValueText` to take over |
| `PickerCell.UsePickToClose` (`bool`) | Not provided | The selection surface closes on the platform's own rule |
| `PickerCell.Padding` (`Thickness`) | Not provided | The selection surface uses the native layout |
| `PickerCell.ShowCommand` (`Command`, get only) | Not provided | It opened the selection surface from code; the cell opens it when tapped |

Before, in AiForms:

```xml
<sv:PickerCell Title="Country"
               ItemsSource="{Binding Countries}"
               DisplayMember="Name"
               SelectedItem="{Binding SelectedCountry}" />
```

After, in KsSettingsView:

```xml
<ks:PickerCell Title="Country"
               ItemsSource="{Binding Countries}"
               DisplayMember="Name"
               SelectedItem="{Binding SelectedCountry}" />
```

Only the namespace prefix changes. One behavioral nuance: when the user picks a cell, the instance written back to your view model is the element from the items snapshot, which is value-equal to - but not necessarily the same instance as - what you once set.

## Replace TextPickerCell

There is no `TextPickerCell`. A `PickerCell` in `Single` mode does the same job - a plain string list is just the simplest thing to put in its `ItemsSource`.

| AiForms `TextPickerCell` | KsSettingsView | Notes |
|---|---|---|
| `Items` (`IList`) | `PickerCell.ItemsSource` (`IList?`) | Bind the same string list; null elements are rejected |
| `SelectedItem` (`object`, two-way) | `PickerCell.SelectedItem` (`object?`, two-way) or `PickerCell.SelectedIndex` (`int?`, two-way) | The index is authoritative; bind whichever your view model holds |
| `PageTitle` / `PickerTitle` | `PickerCell.PageTitle` | One title property instead of two |
| `AccentColor` (`Color`) | `PickerCell.AccentColor` (`Color?`) | |
| `SelectedCommand` | `PickerCell.SelectedCommand` (`ICommand?`, one-way) | Fires after the selection surface has completely closed following a user confirmation; in `Single` mode the argument is the current `SelectedItem` |
| `IsCircularPicker` | Not provided | The selection surface does not wrap around |

## Pick a number, a time, or a date

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `NumberPickerCell.Number` (`int?`, null) | `NumberPickerCell.Number` (`int`, 0) | Two-way on both sides, but nullable no longer. A `int?` view model property no longer binds; decide what "unset" should show and seed the number with it |
| `NumberPickerCell.Min` (`int`, 0) / `Max` (`int`, 9999) | `NumberPickerCell.Min` (`int`, 0) / `Max` (`int`, 100) | **The `Max` default changed**: a cell that never set `Max` is capped at 100 instead of 9999 |
| `NumberPickerCell.Unit` (`string`, empty) | `NumberPickerCell.Unit` (`string`) | Suffix shown with the value; unchanged |
| `NumberPickerCell.PickerTitle` | `NumberPickerCell.PickerTitle` (`string?`) | |
| `NumberPickerCell.SelectedCommand` | Not provided | React in the setter behind the two-way `Number` binding |
| (new) | `NumberPickerCell.Step` (`int`, 1) | Step width between selectable numbers |
| `TimePickerCell.Time` (`TimeSpan`) | `TimePickerCell.Time` (`TimeSpan`) | Two-way by default |
| `TimePickerCell.Format` | `TimePickerCell.Format` (`string?`) | Display only. With no explicit `ValueText`, the native side formats the row value with this pattern (or its native default when null) using the OS-selected locale; it has no effect on the selection surface |
| (the device settings decided the hour cycle) | `TimePickerCell.Is24Hour` (`bool`, true) | The sole decider of the selection surface's 12/24-hour cycle. The OS-selected locale still supplies the language and AM/PM presentation, but neither the locale nor the device's 24-hour setting chooses the hour cycle. **The default is 24-hour**, so a cell that used to follow the device needs `Is24Hour="False"` to offer 12-hour selection |
| `TimePickerCell.PickerTitle` | `TimePickerCell.PickerTitle` (`string?`) | |
| `DatePickerCell.Date` (`DateTime?`, null) | `DatePickerCell.Date` (`DateTime`, 1970-01-01) | Two-way on both sides, but nullable no longer. A `DateTime?` view model property no longer binds; pick the date an unset cell should show and seed it. Only the date part carries meaning |
| `DatePickerCell.MinimumDate` (`DateTime`, 1900-01-01) / `MaximumDate` (`DateTime`, 2100-12-31) | `DatePickerCell.MinimumDate` / `MaximumDate` (`DateTime?`) | null means unbounded, replacing the two fixed sentinel dates |
| `DatePickerCell.Format` | `DatePickerCell.Format` (`string?`) | Display only. With no explicit `ValueText`, the native side formats the row value with this pattern (or its native default when null) using the OS-selected locale; the selection surface uses that same locale for its language and date-field order |
| `DatePickerCell.TodayText` | `DatePickerCell.TodayText` (`string?`) | |
| `DatePickerCell.InitialDate` (`DateTime`) | Not provided | It seeded the surface while `Date` was null, which cannot happen now; seed `Date` itself |
| `DatePickerCell.IsAndroidSpinnerStyle` (`bool`, Android only) | `DatePickerCell.UIStyle` (`DatePickerUIStyle?`, both platforms) | `Wheels` is the old spinner, `Calendar` the calendar surface, null the platform default. On Android `Calendar` brings the Material date picker behaviors with it, including its text-entry mode; it puts no requirement on the host activity type or theme |
| `DatePickerCell.AndroidButtonColor` (`Color`) | `DatePickerCell.AndroidButtonColor` (`Color?`) | Android `Wheels` surface only: the header's cancel text and the confirm button's fill. It takes priority over `SettingsView.PickerAccentTextColor` and `SettingsView.PickerConfirmButtonColor`; it does not reach the confirm button's text, the Today text, the wheel text or the `Calendar` surface |

For both pickers, the automatic row value and the selection surface use the same OS-selected locale: an app-level language chosen by the OS takes priority, otherwise the device language and region are used. The library does not consult an app-specific language setting or restrict the result to localizations in the app bundle. That locale supplies the language, date-field order and AM/PM presentation; it does not override `TimePickerCell.Is24Hour`. An explicit `ValueText` is not regenerated when the locale changes.

## Put your own view in a cell (CustomCell)

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `CustomCell.Content` (`View`) | `CustomCell.Content` (`View?`) | Still the content property, so the view is written directly inside the cell in XAML |
| `CustomCell.ShowArrowIndicator` | `CustomCell.ShowArrowIndicator` | |
| `CustomCell.Command` / `CommandParameter` | `CustomCell.Command` / `CommandParameter` | A cell with neither these nor a `Tapped` handler has no tap behavior at all, so controls inside the content keep their gestures |
| `CustomCell.IsSelectable` | Not provided | Tappability follows from having a `Command` or a `Tapped` handler |
| `CustomCell.IsMeasureOnce` | Not provided | Cell height follows the content, including size changes while it is on screen |
| `CustomCell.UseFullSize` | Not provided | The content area is already the whole cell except the disclosure indicator |
| `CustomCell.LongCommand` | Not provided | There is no long-press hook. Its argument came from `SendLongCommand()`, which passed the `BindingContext`; there was never a `LongCommandParameter` |
| (inherited from `CommandCell` / `LabelCell` in AiForms) | No `ValueText` on `CustomCell` | The old `CustomCell` derived from `CommandCell` and so had `ValueText`; the new one derives straight from `CellBase` and has none |

On a `CustomCell`, `Title`, `Description`, `HintText`, `IconSource` and the text style properties inherited from `CellBase` are accepted and silently ignored. The properties that do have an effect are `Content`, `Command`, `CommandParameter`, `Tapped` and `ShowArrowIndicator`, plus the cell-level `IsEnabled`, `IsVisible`, `BackgroundColor` and `Height`. Registering a cell type of your own, as the native SDKs allow, is not exposed in MAUI: build reusable cells as a `CustomCell` subclass or a factory method.

## Move the screen-wide styling

The `Cell*` defaults keep their names one for one. As on the cells, the sentinel values became nullable types.

| AiForms `SettingsView` | KsSettingsView `SettingsView` | Notes |
|---|---|---|
| `BackgroundColor` | `BackgroundColor` | The standard `VisualElement` property |
| `SeparatorColor` (`Color`) | `SeparatorColor` (`Color?`) | |
| `SelectedColor` (`Color`) | `SelectedColor` (`Color?`) | |
| `CellTitleColor` / `CellTitleFontSize` / `CellTitleFontFamily` / `CellTitleFontAttributes` | same names, nullable | The old `Cell*FontAttributes` were non-nullable `FontAttributes`; the new ones are `FontAttributes?`, where null inherits |
| `CellDescriptionColor` / `CellDescriptionFontSize` / `CellDescriptionFontFamily` / `CellDescriptionFontAttributes` | same names, nullable | |
| `CellValueTextColor` / `CellValueTextFontSize` / `CellValueTextFontFamily` / `CellValueTextFontAttributes` | same names, nullable | |
| `CellHintTextColor` / `CellHintFontSize` / `CellHintFontFamily` / `CellHintFontAttributes` | same names, nullable | |
| (new) | `CellPlaceholderColor` (`Color?`) | Screen-wide default for the entry placeholder color; `EntryCell.PlaceholderColor` overrides it per cell, and null falls through to the platform default (see the `EntryCell.PlaceholderColor` row for where that comes from) |
| `CellBackgroundColor` (`Color`) | `CellBackgroundColor` (`Color?`) | |
| `CellAccentColor` (`Color`) | `CellAccentColor` (`Color?`) | |
| `CellIconSize` (`Size`) | `CellIconSize` (`double?`) | One number, as on the cell |
| `CellIconRadius` (`double`) | `CellIconRadius` (`double?`) | |
| `RowHeight` (`int`, -1) | `RowHeight` (`int?`) | -1 meant automatic; null means automatic |
| `HasUnevenRows` (`bool`) | `HasUnevenRows` (`bool?`) | |
| `ShowSectionTopBottomBorder` (`bool`, true, Android only) | `ListStyle` (`SettingsViewStyle`) plus `SectionMargin` / `SectionCornerRadius` / `SectionBorderWidth` / `SectionBorderColor` | Section decoration is now part of the list style and applies on both platforms: `Classic` is the flat grouped list, `Modern` draws sections as inset boxes you can shape with the four properties |
| `SettingsView.ClearCache()` (public static) | Not provided | It emptied the renderer's icon cache. Icons go through the MAUI image source service, and there is no library-level cache to clear |
| (new) | `DisabledTextColor` (`Color?`) | Text color for disabled cells |
| (new) | `ScrollIndicatorVisible` (`bool?`) | Controls the vertical scrollbar of the settings list and the `PickerCell` candidate list; null (or true) leaves it visible and false hides it. Wheel surfaces are not affected |
| (new) | `PickerAccentTextColor` (`Color?`) | Text color of the actions drawn directly on the selection surface of the four picker cells (cancel, Today, text-only confirm); on Android it also colors the selected wheel row. There is no per-cell or per-style counterpart, and it takes priority over `AccentColor` for those parts. The selection mark and similar "is selected" parts keep the accent color |
| (new) | `PickerConfirmButtonColor` (`Color?`) | Fill of a confirm button drawn as a filled button. Independent of `PickerAccentTextColor` |
| (new) | `AndroidPickerConfirmButtonTextColor` (`Color?`, Android only) | Text color on the filled confirm button; null uses the screen background color. Setting it on iOS has no effect |
| (new) | `PickerCancelText` / `PickerConfirmText` (`string?`) | Screen-wide cancel and confirm (Done on iOS) text on the selection surfaces of the four picker cells. There is no per-cell setting. null and the empty string mean unset and leave the text as it is without them. On iOS 26 and later, when cancel and Done are drawn as symbols (✕ and ✓), they stay symbols and the text you set is used only for VoiceOver. The language of month names, weekdays, and AM / PM does not change. A change takes effect from the next surface you open. Pass short words, since long text is not guaranteed to fit. For working code and the text shown when unset, see "Match the cancel and confirm text of selection surfaces to the app language" in the style reference of the kssettingsview-maui Skill |
| (new) | `CellTitleWrapRatio` (`double?`) | Sets the share of the row width given to the title for the whole screen; rows where the title and value text do not fit side by side then wrap instead of truncating. null (unset) keeps both on one line and truncates the overflow. It is a Theme-only property with no per-Cell setting. For working code and the detailed behavior, see "Wrap a long title and value" in the style reference of the kssettingsview-maui Skill |

Font family names are passed to the native side as written. On Android, names the device knows (such as `monospace` or `serif`) take effect, and an unknown name falls back to the default typeface; a name registered through MAUI `ConfigureFonts` is not known to Android, so a font name you used with AiForms may not work as is. How a `ConfigureFonts` name is drawn in a running MAUI app on Android has not been confirmed. `FontAttributes` bold and italic and `FontSize` apply on top of whichever typeface is drawn.

`SectionMargin` is a `Thickness?` whose `Left` and `Right` are read as leading and trailing, so right-to-left layouts resolve on the native side. In `Classic` only its vertical components apply.

## Decide the colors for light and dark

An unset color meant a fixed value in AiForms - `Section.TextColor` defaulted to `Colors.Black`, and the screen-wide defaults behind the other properties were fixed values too. In KsSettingsView a color left null resolves to the library default for the appearance the device is in - light and dark on iOS, night mode on Android - so a migrated screen that sets no colors is drawn readably in dark without you adding anything. A color you do set is drawn as you gave it in both appearances; the library does not swap your value for a default of its own.

That is what to watch for in a screen carrying a light palette in its XAML - `Cell*` and per-cell colors copied in to pin the AiForms look. Those values now apply in dark as well, where they read as a light screen. Delete the property to take the appearance-following default, or state both appearances yourself. The screen-wide color properties of `SettingsView` (`Cell*` and the rest) take `AppThemeBinding`, which works here as it did on the AiForms properties of the same names - a screen that used it for the screen-wide colors moves over on the prefix change alone. The library defaults are not the AiForms palette, so reproducing the old look means setting the colors explicitly, and then deciding what dark should show.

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

The color properties on a cell are written the same way - the `CellBase` colors such as `TitleColor`, and the colors a cell type owns by meaning such as `AccentColor`, `PlaceholderColor` and `AndroidButtonColor` all take `AppThemeBinding` directly. A `Section` and a cell are logical children of what they belong to, so a binding written there is re-evaluated when the appearance changes. The re-evaluated value reaches the row on display through the same path as a direct assignment to that property - a content update for that cell - and the row is redrawn rather than rebuilt. No subscription that reassigns the colors is needed. A screen that used `AppThemeBinding` on AiForms cells moves over on the prefix and member renames alone.

```xml
<ks:Section HeaderText="Account">
  <ks:ButtonCell Title="Sign out"
                 TitleColor="{AppThemeBinding Light=#FF3B30, Dark=#FF453A}" />
</ks:Section>
```

Of the colors that arrive, the ones that change what you see are those the cell draws with on that platform (`AndroidButtonColor` has no effect on iOS, and the text colors of a `CustomCell` arrive without changing its look).

Working code, including the `DynamicResource` form alongside it, is in the kssettingsview-maui Skill's styling reference under "Change the colors of one cell with the appearance"; the screen-wide side of the same ground, for a screen written from scratch, is under "Follow the light and dark appearance" there.

## Move the header and footer settings

| AiForms `SettingsView` | KsSettingsView | Notes |
|---|---|---|
| `HeaderTextColor` / `HeaderFontSize` / `HeaderFontFamily` / `HeaderFontAttributes` | same names, nullable | `HeaderFontAttributes` was a non-nullable `FontAttributes`; it is `FontAttributes?` now |
| `HeaderBackgroundColor` (`Color`) | `HeaderBackgroundColor` (`Color?`) | null defaults to transparent, so the list background shows through. It fills text-form Section / Root headers only; a `HeaderView` owns its own background |
| `HeaderHeight` (`double`, -1) | `HeaderHeight` (`double?`) | `Section.HeaderHeight` overrides it for one section |
| `HeaderPadding` (`Thickness`) | Not provided | Use a `HeaderView` when you need your own spacing |
| `HeaderTextVerticalAlign` (`LayoutAlignment`) | Not provided | The platform's own header alignment applies |
| `FooterTextColor` / `FooterFontSize` / `FooterFontFamily` / `FooterFontAttributes` | same names, nullable | Same nullability change on `FooterFontAttributes` |
| `FooterBackgroundColor` (`Color`) | `FooterBackgroundColor` (`Color?`) | null defaults to transparent, so the list background shows through. It fills text-form Section / Root footers only; a `FooterView` owns its own background |
| `FooterPadding` (`Thickness`) | Not provided | Use a `FooterView` |
| (new) | `RootHeaderText` / `RootFooterText` | Text above the first section and below the last |
| (new) | `RootHeaderView` / `RootFooterView` (`View?`) | Arbitrary views in the same two places; a view wins over the text while both are set |

## Generate cells from a collection

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `SettingsView.ItemsSource` (`IEnumerable`) / `ItemTemplate` / `TemplateStartIndex` | same names (`IEnumerable?` / `DataTemplate?` / `int`) | On `SettingsView` the template produces sections |
| `Section.ItemsSource` (`IList`) / `ItemTemplate` / `TemplateStartIndex` | same names, but `ItemsSource` is `IEnumerable?` | On a `Section` it produces cells. The accepted type widened, so an `IList` you already bind keeps working |
| `DataTemplateSelector` in `ItemTemplate` | Supported | Resolved just before the cell is built; returning null, a nested selector, or a type that cannot be templated raises `InvalidOperationException` |

An observable source mirrors add, remove, replace and move. A reset, or setting the source to null, removes only the generated part and leaves hand-written sections and cells in place.

## Scroll from code (ScrollToTop / ScrollToBottom)

AiForms' `ScrollToTop` / `ScrollToBottom` were `bool` properties: setting the view model value to true scrolled to the top or bottom once. KsSettingsView issues scrolling as commands rather than properties. `SettingsView` creates one command handle, an `IScrollController`, and hands it to your view model through a binding on `SettingsView.ScrollController` (whose default binding direction is `OneWayToSource`); the view model then calls its methods. There is no flag left for anyone to reset, and cells and sections can be targeted too.

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `SettingsView.ScrollToTop` (`bool`) | `IScrollController.ScrollToStart(bool animated = true)` | Goes to the very top of the content, root header included. Delete the view model `bool` property and its binding |
| `SettingsView.ScrollToBottom` (`bool`) | `IScrollController.ScrollToEnd(bool animated = true)` | Goes to the very bottom of the content, root footer included |
| (new) | `SettingsView.ScrollController` (`IScrollController`) | `SettingsView` creates the handle itself; assigning another value does not replace it. The view model holds it as `IScrollController`, so a test can substitute an implementation that only records the calls |
| (new) | `SettingsView.ScrollControllerReadyCommand` (`ICommand?`) | The signal that commands now work. Each time the native list is created and attached to the screen, `Execute(null)` is called if `CanExecute(null)` is true |
| (new) | `IScrollController.ScrollTo(object target, ScrollPosition position = ScrollPosition.Start, bool animated = true)` | Goes to a cell's row. `target` is a `CellBase.CellId` string or an item of a section's `ItemsSource` |
| (new) | `IScrollController.ScrollToSection(object target, ScrollPosition position = ScrollPosition.Start, bool animated = true)` | Brings a section into view together with its header. `target` is a `Section.SectionId` string or an item of `SettingsView.ItemsSource` |
| (new) | `CellBase.CellId` / `Section.SectionId` (`string?`) | Explicit IDs for pointing a command at hand-written cells and sections. They change nothing on screen |
| (new) | `ScrollPosition` (`Start` / `Center` / `End`, default `Start`) | Where the target lines up in the visible area: top, center, or bottom. It is the library's own enum, not MAUI's `ScrollToPosition`, which is not used because its `MakeVisible` has no native counterpart |

Before, in AiForms:

```xml
<sv:SettingsView ScrollToTop="{Binding ScrollToTop}"
                 ScrollToBottom="{Binding ScrollToBottom}">
  <sv:Section Title="General">
    <sv:LabelCell Title="Version" ValueText="1.0.0" />
  </sv:Section>
</sv:SettingsView>
```

After, in KsSettingsView:

```xml
<ks:SettingsView ScrollController="{Binding Scroll}"
                 ScrollControllerReadyCommand="{Binding ScrollReadyCommand}">
  <ks:Section HeaderText="General">
    <ks:LabelCell Title="Version" ValueText="1.0.0" />
  </ks:Section>
  <ks:Section HeaderText="Notifications" SectionId="notifications">
    <ks:SwitchCell Title="Push notifications" CellId="push" On="{Binding NotificationsEnabled}" />
  </ks:Section>
</ks:SettingsView>
```

```csharp
using System.Windows.Input;
using KsSettingsView;

public class SettingsViewModel
{
    private bool _scrolledOnOpen;

    public SettingsViewModel()
    {
        ScrollReadyCommand = new Command(() =>
        {
            if (_scrolledOnOpen)
            {
                return;
            }

            _scrolledOnOpen = true;
            Scroll?.ScrollToSection("notifications");
        });
    }

    public IScrollController? Scroll { get; set; }

    public ICommand ScrollReadyCommand { get; }

    public bool NotificationsEnabled { get; set; }

    public void GoToTop() => Scroll?.ScrollToStart();

    public void GoToBottom() => Scroll?.ScrollToEnd();

    public void ShowPush() => Scroll?.ScrollTo("push", ScrollPosition.Center);
}
```

The differences to watch for while migrating:

- A command issued before the native list has been created does nothing and is not replayed later. Where AiForms set `ScrollToTop` to true as the page appeared, issue the command inside `ScrollControllerReadyCommand` instead.
- `ScrollControllerReadyCommand` runs again whenever the list is recreated - when a popped page is pushed again, or when Android recreates the activity. Keep a flag, as in the example above, if you want to scroll only on the first opening. On recreation the previous scroll position is restored first, and commands issued inside this command run after that, so they decide the final position.
- A command runs after the tree changes made earlier in the same pass have reached the screen, so `ScrollToEnd` right after adding an item lands on the end that includes the new item. Commands issued one after another run in order, and the final position is set by the last one whose target was found.
- A command whose target is not found (no matching ID or item) and a command aimed at a hidden element do nothing. An element whose explicit ID matches wins over one generated from an `ItemsSource` item, and when several match, the first in display order is used.
- Call the commands from the UI thread.

## Delete the Handler and PropertyMapper customizations

AiForms exposed a handler per cell type, which was the seam for customizing rendering. KsSettingsView draws cells natively from cell data, so none of this survives and none of it is needed.

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `SettingsViewHandler` and its platform partials | `SettingsViewHandler` (public, in `KsSettingsView.Handlers`) | Registered by `AddKsSettingsView()`. It creates and releases the native host only; the settings tree reaches the screen through the conversion path inside the `KsSettingsView.Maui` assembly, so this is not the seam for cell rendering. Its `Mapper` and the `SettingsViewHandler(IPropertyMapper?)` constructor let you replace the view-level property mapping, nothing cell-level |
| `CellBaseHandler<TCell, TNativeCell>` | Not provided | |
| `LabelCellBaseHandler` / `EntryCellBaseHandler` and the per-cell handlers | Not provided | |
| `BasePropertyMapper` and the per-cell `PropertyMapper` entries | Not provided | Add a property to a cell only if the native cell already carries the matching state |
| `handler.IsDisconnect` guards in `MapXxx` | Not provided | There is no per-cell mapper to guard |
| `UpdateXxx()` platform-view extension methods | Not provided | |

If you customized rendering through these, rebuild it as a `CustomCell` (see above) or file it as a gap in the built-in cells at https://github.com/kamusoft/KsSettingsView/issues.

## Delete the memory-leak workaround

| AiForms | KsSettingsView | Notes |
|---|---|---|
| `UseSettingsView(true)` | Not provided | `AddKsSettingsView()` takes no options |
| `HandlerCleanUpHelper` | Not provided | |
| `Page.Unloaded` / `Page.NavigatedFrom` hooks that force a disconnect | Not provided | Delete them |
| `SettingsViewConfiguration.ShouldAutoDisconnect` | Not provided | Both the class and the member were internal, so this never appeared in your own code; the flag it held came from `UseSettingsView(bool)` above |

Leaving the page releases the native host while the cells, their state, and any embedded views stay alive; coming back restores the screen from the current state. References from a cell back to the `SettingsView` are weak, so a view model holding on to cells does not keep the screen alive.

## Members with no replacement

Collected here so a search finds them, with the reason and whatever you can do instead. "Not yet" marks the features that are planned for a later phase rather than dropped.

| AiForms | Reason | What to do instead |
|---|---|---|
| `SettingsView.ItemDroppedCommand`, the `ItemDropped` event and its `DropEventArgs`, `Section.UseDragSort` | Drag-and-drop reordering is not offered yet | Offer reordering outside the settings list, or leave that one screen on the old library until it lands |
| `SettingsView.VisibleContentHeight` | The content height is not reported back | Give the control a size the layout decides |
| `SettingsView.UseDescriptionAsValue` | Description and value are always distinct | Set `ValueText` explicitly on the cells that need it |
| `SettingsView.ClearCache()` | No library-level icon cache to clear | - |
| `SettingsView.Model`, `ModelChanged` and `SettingsModel` | The renderer-facing model layer is gone | Bind `ItemsSource` / `ItemTemplate` |
| `LabelCell.IgnoreUseDescriptionAsValue` | Follows from the above | - |
| `CellBase.Tapped` on cells other than `CommandCell` / `ButtonCell` / `CustomCell` | Only those three raise taps now | Change the cell to a `CommandCell` or a `CustomCell` |
| `CellBase.Section`, `Reload()`, `SetEnabledAppearance()` | Cells no longer drive the renderer | `IsEnabled` covers the appearance case |
| `CommandCell.KeepSelectedUntilBack` | Selection highlight follows the platform | - |
| `CustomCell.LongCommand` | No long-press hook | Handle the gesture inside the content view |
| `CustomCell.IsMeasureOnce` / `UseFullSize` / `IsSelectable` | Height, content area and tappability are decided natively | - |
| `EntryCell.Completed` / `CompletedCommand` / `SendCompleted()` / `SetFocus()` / `ShowDoneButtonOnIOS` | See the EntryCell section | React in the setter behind the two-way `ValueText` binding |
| `PickerCell.SelectedItemsOrderKey` / `UseNaturalSort` / `UseAutoValueText` / `UsePickToClose` / `Padding` / `ShowCommand` | See the PickerCell section | - |
| `NaturalComparer` / `NaturalSortOrder` / `NaturalComparerOptions` | The public sorting helpers behind `UseNaturalSort` are not carried over | Sort the display strings yourself, with your own comparer if the natural order matters |
| `TextPickerCell` and `IsCircularPicker` | Type removed | Use `PickerCell` in `Single` mode |
| `SimpleCheckCell.Value` | Not carried on the cell | Keep it in the view model |
| `Section.TextColor` | Per-section header color is not offered | `SettingsView.HeaderTextColor` for the whole screen |
| `CellBase.IsLoading` / `IsAnimationPlaying` / `UpdateIsLoading()`, `SettingsView.OnCollectionChanged()` / `OnSectionCollectionChanged()`, `SettingsModel`'s `GetCell()` and the rest of its query methods | Renderer plumbing that AiForms happened to expose as public | - |
| `Section.HeaderPadding` / `FooterPadding`, `HeaderTextVerticalAlign` | Header and footer layout is native | Use `HeaderView` / `FooterView` |
| Registering your own cell type | Not exposed in MAUI yet | Build the cell as a `CustomCell` |
| Mac Catalyst target | Only iOS and Android are supported | - |

## Check the platform requirements

| Item | AiForms | KsSettingsView |
|---|---|---|
| Target frameworks | net9.0-ios, net9.0-android, net9.0-maccatalyst | net10.0-ios, net10.0-android |
| API-versioned target frameworks, if specified | - | net10.0-android36.0, net10.0-ios26.0 or later |
| .NET SDK | 9.0.314 | 10.0.401 |
| Microsoft.Maui.Controls | 9.0.120 | 10.0.71 |
| iOS | 14.2 | 16.0 |
| Android | API 27 | API 29 |
| Android host theme | any | any - the library ships its own Material3 theme and draws its UI inside it |
| Placement | any layout | a layout that decides the size: a page, a `*` grid row, or an explicit size |

The `Microsoft.Maui.Controls` floor is enforced at restore: a `MauiVersion` below 10.0.71 (10.0.70 included) fails the restore with NU1605 (package downgrade). Suppressing NU1605 to stay on 10.0.70 leaves the Android app with a `Xamarin.AndroidX.Core`, raised by the Android bindings the package depends on, that lacks a member the 10.0.70 `Microsoft.Maui.dll` calls, so the app crashes with `MissingMethodException` as soon as an accessibility service such as TalkBack queries the screen. Raise it to 10.0.71 or later instead of suppressing the error. The OS floors are enforced at build: the package brings a check into your project that stops the `net10.0-ios` / `net10.0-android` build with error `KSSV0001` when that target framework's `SupportedOSPlatformVersion` is below the floor. On Android the check also fires when the value is unset, because the SDK default lies below API 29.

Prefer `net10.0-android` / `net10.0-ios` without an API version; they select the correct native binding packages. If you explicitly pin the API versions, use `net10.0-android36.0` / `net10.0-ios26.0` or later. Lower versions can restore without a warning while falling back to the platform-neutral `lib/net10.0` asset, silently omitting the iOS and Android native binding dependencies. The package's TFM groups carry the default platform versions the SDK assigns to a library, and those values are the same for .NET SDK 10.0.300 and 10.0.401.

On Android the cells, headers, and selection surfaces are visually isolated from the host theme: the library wraps them in its bundled Material3 (DayNight) theme, so the host theme's colors - dynamic color included - do not restyle them, and there is no requirement on the host activity type or theme. Where AiForms drew with the host theme, expect the default look to change; restyle through the `SettingsView` properties and per-cell overrides instead. Light or dark follows the device's night mode and the app's own uiMode control, not the host theme's declared parent. Views you embed (`CustomCell.Content`, header and footer views) still resolve against the host theme.

Every call into `SettingsView` and what it holds (sections and cells) must be made from the UI thread; the library does not marshal for you.

The types you bind do not change. iOS and Android represent images, times and dates with their own native value types, but none of those surface in MAUI: `ImageSource`, `TimeSpan` and `DateTime` remain what you bind, exactly as under AiForms.
