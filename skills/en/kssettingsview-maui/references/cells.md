# Cells

Recipes for placing cells in a settings screen. Every XAML example assumes the `ks` namespace declaration from the minimal example in [SKILL.md](../SKILL.md). A fragment that starts with `<ks:Section>` goes directly inside a `<ks:SettingsView>` element; a fragment that is a bare cell goes inside a `<ks:Section>`, because `Root` - the content property of `SettingsView` - holds sections, not cells. Bindings resolve against the page `BindingContext`; the properties they name are yours to declare on a view model. Sections and cells are logical children of what they are placed in, so `{Binding}`, `{DynamicResource}`, and `{AppThemeBinding}` all work on them and are re-evaluated when the resources above them are swapped or the appearance changes. `{x:Reference}` is a different mechanism: it resolves once while the page is built and does not follow later changes.

## Group cells into a section

Cells always live inside a section. A section takes optional header and footer text.

```xml
<ks:Section HeaderText="Account" FooterText="Signing out keeps local data.">
  <ks:LabelCell Title="Signed in as" ValueText="taro" />
</ks:Section>
<ks:Section>
  <ks:LabelCell Title="App information" />
</ks:Section>
```

## Show a read-only value

`LabelCell` displays text and never reacts to taps.

```xml
<ks:LabelCell Title="Storage" ValueText="256 GB" />
```

## Run an action or navigate from a cell

`CommandCell` shows a disclosure indicator and runs a command when tapped. Set `HideArrow="True"` to drop the indicator.

```xml
<ks:CommandCell Title="License"
                ValueText="MIT"
                Command="{Binding ShowLicenseCommand}"
                CommandParameter="license" />
```

The cell is tappable while `IsEnabled` is true and `Command.CanExecute(CommandParameter)` returns true, and it follows `CanExecuteChanged`. The `Tapped` event fires first, then the command executes.

Subscribe to `Tapped` when the notification alone is what you want. The attribute names a method in the code-behind of the page; `ButtonCell` and `CustomCell` expose the same event.

```xml
<ks:CommandCell Title="Open the log" Tapped="OnOpenLogTapped" />
```

```csharp
private void OnOpenLogTapped(object? sender, EventArgs e)
{
    _logCount++;
}
```

## Put a button in a cell

`ButtonCell` never shows a disclosure indicator. `TitleAlignment` only shows visually on cells that carry no `ValueText`, because a cell with a value text gives the title only the width it needs. On a screen that sets `CellTitleWrapRatio`, a title that wraps onto several lines is aligned on each line; see [styling.md](styling.md#wrap-a-long-title-and-value).

```xml
<ks:ButtonCell Title="Sign out"
               TitleColor="#CC3333"
               TitleAlignment="Center"
               Command="{Binding SignOutCommand}" />
```

## Toggle a boolean value

`SwitchCell.On` is two-way by default, so a user flipping the switch writes straight back to the bound property. From C#, write the type as `KsSettingsView.SwitchCell` or through a using alias - the bare name collides with the MAUI type of the same name ([SKILL.md](../SKILL.md)).

```xml
<ks:SwitchCell Title="Push notifications"
               Description="Delivery may be delayed on metered networks."
               On="{Binding NotificationsEnabled}" />
```

## Check an independent option

`CheckboxCell` draws a checkbox, `SimpleCheckCell` draws a plain checkmark at the trailing edge. Both own an independent boolean; neither is a substitute for `RadioCell`.

```xml
<ks:CheckboxCell Title="Agree to the terms" Checked="{Binding AgreedTerms}" />
<ks:SimpleCheckCell Title="Send crash reports" Checked="{Binding SendReports}" />
```

## Pick one cell out of a group

Cells that share a `GroupId` form one selection. Each cell carries its own `Value`, and every cell in the group binds `SelectedValue` to the same property.

```xml
<ks:Section HeaderText="Theme">
  <ks:RadioCell Title="Light" GroupId="theme" Value="light" SelectedValue="{Binding Theme}" />
  <ks:RadioCell Title="Dark" GroupId="theme" Value="dark" SelectedValue="{Binding Theme}" />
</ks:Section>
```

On Android, the selection state of `CheckboxCell`, `SimpleCheckCell`, and `RadioCell` is announced to TalkBack and other accessibility services by the row, not by the mark at its end. Only a `CheckboxCell` row has the checkbox role.

## Edit text in a cell

`EntryCell` turns the cell itself into the editor, so `ValueText` is not a separate display slot here: it is the edited string, and it is two-way by default. From C#, write the type as `KsSettingsView.EntryCell` or through a using alias - the bare name collides with the MAUI type of the same name ([SKILL.md](../SKILL.md)).

```xml
<ks:EntryCell Title="Name"
              ValueText="{Binding UserName}"
              Placeholder="Taro Yamada"
              Keyboard="Default"
              MaxLength="20" />
<ks:EntryCell Title="Password"
              ValueText="{Binding Password}"
              Placeholder="8 characters or more"
              IsPassword="True" />
```

`Keyboard` takes the standard MAUI keyboards (`Default`, `Plain`, `Text`, `Chat`, `Url`, `Email`, `Numeric`, `Telephone`). `TextAlignment` sets the alignment of the input text; unset (null) it keeps the native default, trailing. There is no value-changed event: the two-way binding is the only way values come back. `PlaceholderColor` colors the placeholder of one cell; unset, it inherits `SettingsView.CellPlaceholderColor` and then the OS default, which adapts to dark mode on its own. On Android, the input field and its placeholder follow the value text font - family and size, falling back to the title's when unset (`CellValueTextFontFamily`, `ValueTextFontSize`, and the other value-text properties in [styling.md](styling.md)). A masked row (`IsPassword`) keeps its monospace font, so only the size follows; bold and italic do not apply there.

## Choose one item from a list

Tapping a `PickerCell` opens a selection surface. `SelectionMode` (of type `PickerSelectionMode`) decides how many items it takes: `Single` (the default) or `Multiple`. In `Single` mode `SelectedIndex` is the source of truth, and `SelectedItem` is derived from it and `ItemsSource`.

`ItemsSource` holds objects of any type, not just strings. A null element is rejected with `ArgumentException`, and the collection is read once when assigned - edits inside the same collection are not observed, so assign a new collection to change the candidates.

```xml
<ks:PickerCell Title="Theme"
               ItemsSource="{Binding Themes}"
               SelectedIndex="{Binding ThemeIndex}"
               PageTitle="Select a theme" />
```

## Choose several items from a list

Switch the mode to `Multiple` and bind `SelectedIndices` instead. `MaxSelectedNumber` caps the selection; `0` means no cap.

```xml
<ks:PickerCell Title="Notification types"
               SelectionMode="Multiple"
               ItemsSource="{Binding NotificationTypes}"
               SelectedIndices="{Binding NotificationSelection}"
               MaxSelectedNumber="3"
               PageTitle="Select notification types" />
```

## Show object items with a readable text

`DisplayMember` names the property whose value becomes the item text, on the cell and in the selection surface; leave it unset (or name a property that does not resolve) and the item's `ToString()` is shown instead. `SubDisplayMember` adds a second line under each candidate, in the selection surface only. Both resolve public instance properties by name through reflection - a plain property name, not a dotted path - so keep those properties preserved when trimming. The former `DisplayFormatter` delegate is gone - use `DisplayMember` instead.

```xml
<ks:PickerCell Title="Plan"
               ItemsSource="{Binding Plans}"
               DisplayMember="Name"
               SubDisplayMember="Detail"
               SelectedItem="{Binding SelectedPlan}"
               PageTitle="Select a plan" />
```

## Work in items instead of indices

`SelectedItem` (single selection) and `SelectedItems` (multiple selection) are two-way and kept in step with `SelectedIndex` / `SelectedIndices` and `ItemsSource`; the index side stays the source of truth. Setting an item that is not among the candidates leaves the cell unselected (in a multiple selection, elements that are not found are simply dropped) - the lookup uses value equality and takes the first match. An item bound before `ItemsSource` arrives is held and resolved once the candidates are set, so the order of XAML attributes and bindings does not matter. A null or empty `SelectedItems` means no selection. While `ItemsSource` is null or empty, a bound item is held instead of being coerced to no selection and is resolved when candidates arrive.

```xml
<ks:PickerCell Title="Theme"
               ItemsSource="{Binding Themes}"
               SelectedItem="{Binding Theme}" />
```

## Run a command after the selection surface closes

`SelectedCommand` runs after the selection surface has finished closing for a user selection. Reach for it when the two-way value binding alone cannot tell a user confirmation apart from initialization or a programmatic update. It executes only after a confirmed selection: setting the public properties (`SelectedIndex` and the rest) directly does not run it, and neither does cancelling or dismissing without confirming. Reconfirming the same selection does run it - it reports the user action, not a change of value.

The two-way selection write-back and item derivation happen when the surface confirms, before it closes. The command runs after the close notification, so it can open another dialog or navigate without a timing delay. Its argument follows the kind of confirmation: `SelectedItem` for a single-selection confirmation, `SelectedItems` for a multiple-selection one. The argument is the cell's current value when the close notification arrives, so changes made between confirmation and the end of dismissal are visible. `CanExecute` is never consulted, and there is no `CommandParameter` property.

```xml
<ks:PickerCell Title="Notification recipients"
               SelectionMode="Multiple"
               ItemsSource="{Binding Members}"
               DisplayMember="Name"
               SelectedIndices="{Binding MemberSelection}"
               SelectedCommand="{Binding MemberSelectionCompletedCommand}"
               PageTitle="Select recipients" />
```

```csharp
public ICommand MemberSelectionCompletedCommand { get; }

public SettingsViewModel()
{
    MemberSelectionCompletedCommand = new Command(parameter =>
    {
        IList members = parameter as IList ?? Array.Empty<object>();
        SaveRecipients(members);
    });
}
```

## Choose a number

`NumberPickerCell` offers `Min` to `Max` in `Step` increments. `Unit` is appended to the displayed value.

```xml
<ks:NumberPickerCell Title="Font size"
                     Min="10"
                     Max="30"
                     Step="1"
                     Number="{Binding FontSize}"
                     Unit="px"
                     PickerTitle="Select a size" />
```

A `Step` of zero or less falls back to 1, and a `Number` that is not one of the offered values opens the surface on the first candidate. `Unit` is appended to the candidates in the selection surface too, not only to the value on the cell. The surface is a bottom sheet with a wheel on Android, and a picker that slides up from the bottom edge on iOS.

## Choose a time

`Time` is a `TimeSpan`. The picker and an automatically generated `ValueText` use the same display locale. The OS-managed app language takes precedence; otherwise the device language and region are used. The app's own language setting and bundled localizations do not override this choice. On Android, the current locale from the host Context is used when the picker opens and when the cell binds. On iOS, a locale change while the picker is visible updates the picker and automatically generated `ValueText` without changing the pending time or firing a value callback. An explicitly set `ValueText` is left as written.

`Is24Hour` alone decides the hour cycle of the picker: `True` (the default) opens a 24-hour picker, `False` a 12-hour one with an AM/PM column - on every device, because neither the device's 24-hour setting nor `Format` takes part. In the 12-hour picker, the AM/PM labels and column order follow the display locale. `Format` only shapes the value text on the cell, and it is carried through to the platform date and time formatter that draws it - `DateFormatter` on iOS, `DateTimeFormatter` on Android - so write a pattern those accept, not a .NET format specifier, and keep it consistent with `Is24Hour` yourself (nothing validates the pair).

```xml
<ks:TimePickerCell Title="Alarm"
                   Time="{Binding AlarmTime}"
                   Format="h:mm a"
                   Is24Hour="False"
                   PickerTitle="Alarm time" />
```

On Android the picker is a bottom sheet with hour and minute wheels on every host; there is no keyboard input mode for the time.

## Choose a date

`Date` is a `DateTime` whose date part is meaningful, and `Format` goes to the same platform formatter as on `TimePickerCell`. `UIStyle` (of type `DatePickerUIStyle?`) picks the selection surface: `Calendar` or `Wheels`, and leaving it unset follows the platform default. `TodayText` opts into a jump-to-today action.

```xml
<ks:DatePickerCell Title="Birthday"
                   Date="{Binding Birthday}"
                   MinimumDate="{Binding BirthdayMinimum}"
                   MaximumDate="{Binding BirthdayMaximum}"
                   Format="yyyy/MM/dd"
                   UIStyle="Wheels"
                   TodayText="Today"
                   PickerTitle="Birthday" />
```

The picker and an automatically generated `ValueText` use the same display locale. The OS-managed app language takes precedence; otherwise the device language and region are used. The app's own language setting and bundled localizations do not override this choice. On Android, the current locale from the host Context is used when the picker opens and when the cell binds. On iOS, a locale change while a picker is visible updates the picker and automatically generated `ValueText` without changing the pending date or firing a value callback. The locale controls locale-sensitive names and the date component order in the picker. An explicitly set `ValueText` is left as written.

`Calendar` on Android opens a Material 3 calendar dialog that also offers a text input mode the user can switch to; it works on any host activity and theme. `Wheels` uses the Android wheel-style surface. `TodayText` adds a jump-to-today action on every date surface; it only changes the pending selection, and the bound `Date` changes when the user confirms. If today is outside `MinimumDate` and `MaximumDate`, the action leaves the pending selection unchanged. `AndroidButtonColor` colors the CANCEL text and the OK fill in the header of the `Wheels` surface on Android. It wins over `SettingsView.PickerAccentTextColor` and `PickerConfirmButtonColor`, follows them when unset, and falls back to the `AccentColor` resolution when they are unset too; it does not reach the text on OK, Today, or the `Calendar` dialog. It is an Android-only setting and does not affect the display on other platforms.

## Rules the picker cells share

`PickerCell`, `NumberPickerCell`, `TimePickerCell`, and `DatePickerCell` write back only when the user confirms: the Done button on iOS, the OK button on Android, or the tap on a candidate row in a single-selection `PickerCell`. Cancelling, tapping outside, going Back, and swiping a sheet away throw the work in progress away and leave the bound property as it was - a multiple-selection `PickerCell` holds its working set the same way and does not touch `SelectedIndices` until the confirmation. Only `PickerCell` exposes a completion command, and it runs after the selection surface has finished closing - `SelectedCommand`, above. `NumberPickerCell`, `TimePickerCell`, and `DatePickerCell` have no corresponding MAUI completion command.

The cancel / confirm text and the confirm button of the selection surfaces can be colored separately from the cell's `AccentColor`, with the `SettingsView` properties `PickerAccentTextColor`, `PickerConfirmButtonColor`, and `AndroidPickerConfirmButtonTextColor` (the last one only on Android); see [styling.md](styling.md) for which part each one colors, the colors used while they are unset, and how the two platforms differ.

The cancel and confirm text can also be set to match your app's display language, with `PickerCancelText` and `PickerConfirmText` on `SettingsView`. On iOS 26 and later, when they are drawn as symbols (✕ and ✓), they stay symbols and your text is used for VoiceOver ([styling.md](styling.md#match-the-cancel-and-confirm-text-of-selection-surfaces-to-the-app-language)).

All four also carry `ValueText`. Leave it unset and the cell shows the current selection on its own; set it and your string is shown instead.

## Add an icon to a cell

`IconSource` is a normal MAUI `ImageSource`, so file names, `MauiImage` assets, URIs, and embedded resources all work. The image is resolved asynchronously; a source that fails to resolve leaves the cell without an icon.

```xml
<ks:CommandCell Title="Profile"
                Description="tanaka.taro@example.com"
                IconSource="ic_account_circle.png"
                Command="{Binding OpenProfileCommand}" />
```

## Add supporting text to a cell

`Description` sits under the title on every cell except `ButtonCell` and `CustomCell`. `HintText`, the secondary note, has a narrower exception: every cell except `CustomCell` carries it, `ButtonCell` included. Both are hidden while null.

```xml
<ks:LabelCell Title="Storage"
              Description="Long descriptions wrap over several lines."
              HintText="Updated a moment ago"
              ValueText="256 GB" />
```

## Disable or hide a cell

`IsEnabled="False"` keeps the cell visible but stops it reacting and draws it in the disabled text color. `IsVisible="False"` drops it from the screen while keeping its value in the model, so the binding keeps working and the cell comes back in place.

```xml
<ks:CommandCell Title="Sync now" IsEnabled="{Binding IsOnline}" />
<ks:LabelCell Title="Debug build" IsVisible="{Binding IsDebug}" />
```
