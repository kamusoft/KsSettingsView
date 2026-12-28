# Styling

Recipes for colors, fonts, sizes, list appearance and the supplementary areas around the cells. Every example assumes the imports from the minimal example in [SKILL.md](../SKILL.md).

Values resolve in this order: the meaning-specific value of the cell, then `CellStyle`, then `Theme`, then the library default for the current appearance or the UIKit default. A meaning-specific value is a field the cell type owns because of what it means on that cell - `ButtonCell.titleColor`, or the `accentColor` of the selection and input cells - and it wins over the same attribute coming from `CellStyle`. UIKit types are used directly - `UIColor`, `UIFont`, `CGFloat` - which needs `import UIKit` in files that do not already get it from `import SwiftUI`.

## Apply a theme to the whole screen

`Theme` holds the screen-wide defaults. Every parameter has a default, so specify only what you change.

```swift
let warmTheme = Theme(
    separatorColor: UIColor(red: 0.90, green: 0.85, blue: 0.73, alpha: 1.0),
    backgroundColor: UIColor(red: 0.95, green: 0.94, blue: 0.90, alpha: 1.0),
    cellAccentColor: UIColor(red: 1.0, green: 0.75, blue: 0.0, alpha: 1.0),
    cellTitleColor: UIColor(red: 0.8, green: 0.6, blue: 0.0, alpha: 1.0)
)

KsSettingsView {
    ksSection("General") {
        LabelCell(title: "Version", valueText: "1.0.0")
    }
}
.theme(warmTheme)
```

`backgroundColor` paints the canvas behind the list and `cellBackgroundColor` paints the cells; they are separate areas, so setting one does not imply the other. The colors above are fixed values and are drawn as they are in both light and dark - the recipe *Make colors follow the light and dark appearance* below covers the adaptive form.

These are all the fields of `Theme`, in declaration order. Arguments must be passed in this order.

| Group | Field | Type | Unspecified |
|---|---|---|---|
| List | `separatorColor` | `UIColor` | built-in default |
| List | `backgroundColor` | `UIColor` | built-in default |
| List | `cellBackgroundColor` | `UIColor` | built-in default |
| List | `selectedColor` | `UIColor` | built-in default |
| List | `cellAccentColor` | `UIColor` | built-in default |
| List | `disabledTextColor` | `UIColor` | built-in default |
| List | `scrollIndicatorVisible` | `Bool` | `true` |
| Height | `rowHeight` | `Int` | `-1` (automatic) |
| Height | `hasUnevenRows` | `Bool` | `true` |
| Header | `headerTextColor` | `UIColor` | built-in default |
| Header | `headerBackgroundColor` | `UIColor` | built-in default |
| Header | `headerFontSize` | `Double` | `-1` |
| Header | `headerFont` | `UIFont?` | `nil` |
| Header | `headerHeight` | `Double` | `-1` (automatic) |
| Footer | `footerTextColor` | `UIColor` | built-in default |
| Footer | `footerBackgroundColor` | `UIColor` | built-in default |
| Footer | `footerFontSize` | `Double` | `-1` |
| Footer | `footerFont` | `UIFont?` | `nil` |
| Cell defaults | `cellTitleColor` | `UIColor?` | `nil` |
| Cell defaults | `cellTitleFont` | `UIFont?` | `nil` |
| Cell defaults | `cellTitleFontSize` | `Double` | `-1` |
| Cell defaults | `cellValueTextColor` | `UIColor?` | `nil` |
| Cell defaults | `cellValueTextFont` | `UIFont?` | `nil` |
| Cell defaults | `cellDescriptionColor` | `UIColor?` | `nil` |
| Cell defaults | `cellDescriptionFont` | `UIFont?` | `nil` |
| Cell defaults | `cellHintTextColor` | `UIColor?` | `nil` |
| Cell defaults | `cellHintFont` | `UIFont?` | `nil` |
| Cell defaults | `cellPlaceholderColor` | `UIColor?` | `nil` (OS default) |
| Cell defaults | `cellIconSize` | `CGFloat?` | `nil` (24pt) |
| Cell defaults | `cellIconRadius` | `CGFloat?` | `nil` (0pt) |
| Cell defaults | `cellTitleWrapRatio` | `Double?` | `nil` (one line, truncated) |
| Section box | `sectionMargin` | `NSDirectionalEdgeInsets?` | `nil` |
| Section box | `sectionCornerRadius` | `CGFloat?` | `nil` |
| Section box | `sectionBorderWidth` | `CGFloat?` | `nil` (no border) |
| Section box | `sectionBorderColor` | `UIColor?` | `nil` |
| Selection surfaces | `pickerAccentTextColor` | `UIColor?` | `nil` |
| Selection surfaces | `pickerConfirmButtonColor` | `UIColor?` | `nil` |
| Selection surfaces | `pickerCancelText` | `String?` | `nil` (see below) |
| Selection surfaces | `pickerConfirmText` | `String?` | `nil` (see below) |

`cellTitleFontSize` is an independent size that overrides the point size of whichever title font was resolved, and `headerFontSize` / `footerFontSize` do the same for headers and footers. Any of the three is only applied when it is positive.

## Start from the library defaults

The built-in defaults behind the "unspecified" values above are published as `public static` constants on `Theme`, for putting an attribute back to its default or deriving a new value from one. The color constants are dynamic `UIColor` values holding a light and a dark variant, except `defaultCellTitleColor`, `defaultCellDescriptionColor` and `defaultButtonTitleColor`, which are the system colors `.label`, `.secondaryLabel` and `.systemBlue`.

| Constant | Default for |
|---|---|
| `defaultSeparatorColor` | separator color |
| `defaultSelectedColor` | selected-cell background |
| `defaultAccentColor` | accent color |
| `defaultBackgroundColor` | list background |
| `defaultCellBackgroundColor` | cell background |
| `defaultDisabledTextColor` | disabled text color |
| `defaultHeaderBackgroundColor` | header background |
| `defaultFooterBackgroundColor` | footer background |
| `defaultHeaderTextColor` | header text color |
| `defaultFooterTextColor` | footer text color |
| `defaultHeaderFooterFont` | header / footer font |
| `defaultCellTitleColor` | cell title color |
| `defaultCellTitleFont` | cell title font |
| `defaultCellDescriptionColor` | cell description color |
| `defaultCellDescriptionFont` | cell description font |
| `defaultCellHintFont` | cell hint font |
| `defaultButtonTitleColor` | ButtonCell title color |
| `defaultCellIconSize` | icon size |
| `defaultCellIconRadius` | icon corner radius |

## Make colors follow the light and dark appearance

Colors you leave unspecified are resolved when the list is drawn, against the appearance in effect at that moment, so a screen with no theme - or with only a few attributes overridden - stays readable in dark mode. A color you do pass is never swapped for another one by the library: a fixed color such as `UIColor(red:green:blue:alpha:)` is drawn as that color in both appearances.

To have your own colors follow the appearance, pass a dynamic `UIColor` - a color from an asset catalog, or one built with `UIColor(dynamicProvider:)`. UIKit resolves it, so both the defaults and your dynamic colors are redrawn when the appearance changes while the list is on screen.

```swift
let adaptiveTheme = Theme(
    backgroundColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(white: 0.07, alpha: 1.0)
            : UIColor(white: 0.98, alpha: 1.0)
    },
    cellAccentColor: UIColor(named: "Accent") ?? Theme.defaultAccentColor
)
```

Spelling out the raw value of a default as a fixed color is not the same as leaving it unspecified: such a theme is no longer equal to the default theme, and that attribute no longer changes in dark. Pass the `default...` constant itself to get the library default back, dark variant included.

The `sectionBorderColor` of the Modern section box reaches the layer as a `CGColor`, and the library re-resolves it when the appearance changes, so a dynamic border color does not stay behind in the previous appearance.

## Make the colors of one cell follow the appearance

The same rule holds for the two levels below the theme: a color passed to `CellStyle`, and a color passed to a field the cell type owns because of what it means there (`ButtonCell.titleColor`, the `accentColor` of the selection and input cells, `EntryCell.placeholderColor`). A dynamic `UIColor` there is resolved to its own value for the current appearance, and a fixed color is drawn as that color in both. The library publishes no type or callback that hands the appearance to a cell - pass a dynamic `UIColor` and the cell itself does not have to be swapped out.

```swift
let brandTitle = UIColor { trait in
    trait.userInterfaceStyle == .dark
        ? UIColor(red: 0.65, green: 0.80, blue: 1.00, alpha: 1.0)
        : UIColor(red: 0.10, green: 0.30, blue: 0.65, alpha: 1.0)
}

ksSection("Account") {
    LabelCell(style: CellStyle(titleColor: brandTitle), title: "Plan", valueText: "Pro")
    SwitchCell(title: "Sync", isOn: true, accentColor: brandTitle)
}
```

When the appearance changes while the list is on screen, the row is not rebuilt: it keeps its identity, the colors you set explicitly are drawn unchanged, and only the colors left unspecified on that row are resolved again against the new appearance. The accent fill and border of the checkbox indicator reach the layer as a `CGColor`, and the library re-resolves them on the appearance change just as it does the section border.

## Control the vertical scroll indicator

`Theme.scrollIndicatorVisible` controls the settings list's vertical scroll indicator and defaults to `true`. Changing it at runtime updates the indicator without rebuilding rows or moving the scroll position. A picker list uses the value captured when it opens; lists inside `CustomCell` content and wheel-based picker surfaces are owned by their content and are not changed by this setting.

```swift
let quietScrollingTheme = Theme(scrollIndicatorVisible: false)
```

The same value reaches the list through a SwiftUI `.theme(_:)` modifier, `SettingsRootStore.applyTheme(_:)`, or `KsSettingsViewController.applyTheme(_:)`.

## Override the look of one cell

`CellStyle` overrides the theme for a single cell. Fields you leave out are `nil` and are inherited from the theme.

```swift
LabelCell(
    style: CellStyle(
        titleColor: .systemOrange,
        cellHeight: 80,
        backgroundColor: .secondarySystemGroupedBackground
    ),
    title: "Highlighted"
)
```

`style` comes before `title` and the rest of the cell's fields, and inside `CellStyle` the arguments follow the declaration order below.

| Field | Type |
|---|---|
| `titleColor` | `UIColor?` |
| `titleFont` | `UIFont?` |
| `descriptionColor` | `UIColor?` |
| `descriptionFont` | `UIFont?` |
| `valueTextColor` | `UIColor?` |
| `valueTextFont` | `UIFont?` |
| `iconSize` | `CGFloat?` |
| `iconRadius` | `CGFloat?` |
| `cellHeight` | `CGFloat?` |
| `hintTextColor` | `UIColor?` |
| `hintTextFont` | `UIFont?` |
| `backgroundColor` | `UIColor?` |
| `accentColor` | `UIColor?` |
| `placeholderColor` | `UIColor?` |

Two groups fall back further than the theme field of the same name. `valueTextColor` / `valueTextFont` resolve through `Theme.cellValueTextColor` / `cellValueTextFont` and then the title color / font before the UIKit default - the text typed into an `EntryCell` follows this valueText rule too. `hintTextColor` resolves through `Theme.cellHintTextColor` and then `Theme.cellAccentColor`, so an unstyled hint is drawn in the accent color.

## Chain style modifiers on a cell

In the declarative tree the same overrides are available as modifiers returning a copy of the cell. Chaining preserves the values set earlier and the cell identity.

```swift
LabelCell(title: "Name")
    .titleColor(.systemOrange)
    .backgroundColor(.secondarySystemGroupedBackground)
    .font(.preferredFont(forTextStyle: .headline))
    .icon(.systemName("person"))
    .cellHeight(60)
```

Available modifiers are `font`, `descriptionFont`, `iconSize`, `cellHeight`, `titleColor`, `backgroundColor`, `icon`, `disabled` and `cellID`. `descriptionFont` and `iconSize` are iOS only - the Android DSL has no equivalent - and `disabled` is a no-op on every cell, as noted in [cells.md](cells.md).

## Color the placeholder of entry cells

The placeholder text color of `EntryCell` resolves from `EntryCell.placeholderColor`, then `CellStyle.placeholderColor`, then `Theme.cellPlaceholderColor`, then the OS placeholder color, which adapts to dark mode on its own.

```swift
@State private var nickname = ""

EntryCell(
    title: "Nickname",
    text: $nickname,
    placeholder: "Up to 20 characters",
    placeholderColor: .systemTeal
)
```

## Color the buttons of the selection surfaces

The surfaces that `PickerCell`, `NumberPickerCell`, `TimePickerCell` and `DatePickerCell` open take two colors, and only `Theme` has them: `pickerAccentTextColor` for the text of the actions that sit directly on the surface, and `pickerConfirmButtonColor` for the fill of a confirm button drawn as a filled circle. There is no matching field on a cell or on `CellStyle`.

```swift
@State private var fontSize = 14

let pickerTheme = Theme(
    pickerAccentTextColor: .systemTeal,
    pickerConfirmButtonColor: .systemOrange
)

KsSettingsView {
    ksSection("Preferences") {
        NumberPickerCell(
            title: "Font size",
            min: 10,
            max: 30,
            step: 1,
            value: $fontSize,
            unit: "pt"
        )
    }
}
.theme(pickerTheme)
```

A color you specify here takes precedence over the cell's own `accentColor` and over `CellStyle.accentColor` for the parts below. Leave a field `nil` and the part keeps its usual color.

| Field | Where it applies | Left `nil` |
|---|---|---|
| `pickerAccentTextColor` | The Cancel and Today buttons, and Done when it is drawn as text only | `PickerCell`: the accent color (`accentColor`, then `CellStyle.accentColor`, then `Theme.cellAccentColor`). The wheel surfaces and the calendar: the cell's `accentColor`, otherwise the OS tint - except that Today on the calendar, and Cancel and Today above the wheels on iOS 26 and later, use the OS default color whatever the cell's `accentColor` is |
| `pickerConfirmButtonColor` | The fill of Done when it is drawn as a filled circle with a checkmark (the multiple-selection `PickerCell` and the toolbar above the wheels) | `PickerCell`: the accent color. The wheel surfaces: the cell's `accentColor`, otherwise the OS tint |

Done on the calendar is drawn as text only, so `pickerAccentTextColor` applies to it. For the multiple-selection `PickerCell` and the wheel surfaces the OS decides how Done is drawn, so the field that takes effect depends on the OS. Before iOS 26 it is text only and `pickerAccentTextColor` applies. On iOS 26 it is a filled circle, and `pickerConfirmButtonColor` applies, unless the app sets `UIDesignRequiresCompatibility` to `true` in its Info.plist, which brings back the text-only Done and `pickerAccentTextColor`. On iOS 27 and later it is a filled circle whatever that setting says. An app built with an older SDK is treated as the filled-circle case on iOS 26, so `pickerConfirmButtonColor` is the field that applies there even if the button is drawn as text. The color of the checkmark inside the filled circle is chosen by the OS. To cover every OS, specify both fields.

Some parts are not changed by these fields: the checkmark of a selected candidate, the selected day and the today outline of the calendar, and the text of the selected row of a wheel. When you change the `Theme`, expect the new colors from the next surface that opens.

## Match the Cancel and Done text of the selection surfaces to the app language

If your app lets the user pick its display language, pass your own words in `Theme.pickerCancelText` and `Theme.pickerConfirmText` so that the surfaces of `PickerCell`, `NumberPickerCell`, `TimePickerCell` and `DatePickerCell` follow it. Like the two colors above, only `Theme` has them. Here `appLanguageBundle` is the bundle holding the strings of the language chosen in your app.

```swift
struct PreferencesScreen: View {
    let appLanguageBundle: Bundle
    @State private var fontSize = 14

    var body: some View {
        KsSettingsView {
            ksSection("Preferences") {
                NumberPickerCell(
                    title: "Font size",
                    min: 10,
                    max: 30,
                    step: 1,
                    value: $fontSize,
                    unit: "pt"
                )
            }
        }
        .theme(Theme(
            pickerCancelText: appLanguageBundle.localizedString(forKey: "Cancel", value: nil, table: nil),
            pickerConfirmText: appLanguageBundle.localizedString(forKey: "Done", value: nil, table: nil)
        ))
    }
}
```

`nil` and an empty string both count as unspecified. The library shows the string as it is on one line, so pass short words.

| Surface | Left unspecified | Specified |
|---|---|---|
| `PickerCell` page and the toolbar above the wheels, where Done is text only | The system Cancel and Done | Your text |
| `PickerCell` page and the toolbar above the wheels, where Done is a filled circle | The system symbols (✕ and ✓) | The symbols stay; your text becomes the VoiceOver label |
| Calendar sheet of `DatePickerCell` | Your app's translation of the `Cancel` / `Done` keys (`NSLocalizedString`), or English if there is none | Your text |

Which of the two ways Done is drawn follows the OS rules described in the color recipe above, and Cancel follows the same rule. An app built with an older SDK may show text on iOS 26 while being treated as the symbol case; the screen then keeps the system text and only the VoiceOver label is yours.

A single-selection `PickerCell` has no Done, so `pickerConfirmText` has no effect there. A new text takes effect from the next surface that opens. These fields do not change the Today button (use `DatePickerCell.todayText`), the keyboard Done of `EntryCell`, or the language of month, weekday and AM/PM names, which follows the OS language and region.

## Choose how sections are separated (Classic separators / Modern rounded boxes)

The style is a `KsSettingsViewStyle`, and it chooses how sections are separated. `.classic` only draws separator lines between cells and sections, and cells span the full width of the screen. `.modern` wraps just the cells of each section in a rounded box, with the section header and footer outside the box. Switching styles keeps the contents and identifiers untouched. Separator lines are drawn one physical pixel thick whatever the OS version, in the settings list and in the candidate rows of a `PickerCell`.

```swift
KsSettingsView {
    ksSection("General") {
        LabelCell(title: "Version", valueText: "1.0.0")
    }
}
.style(.modern)
```

## Keep a SwiftUI embedding inside the parent safe area

`KsSettingsView` ignores the parent's container safe area by default, so a screen-level list can extend behind navigation or tab bars while the UIKit host keeps its own content inset. Add `.respectsSafeArea()` when the settings view is embedded in a partial region or sheet and should stay inside the parent's safe area. The modifier applies to both DSL- and Store-backed views; `.respectsSafeArea(false)` restores the default full-bleed placement. It does not select individual edges, and it leaves keyboard avoidance active.

```swift
struct EmbeddedSettings: View {
    var body: some View {
        KsSettingsView {
            ksSection("General") {
                LabelCell(title: "Version", valueText: "1.0.0")
            }
        }
        .respectsSafeArea()
    }
}
```

## Tune the Modern section box

Four theme attributes describe the box. Left unspecified they fall back to the built-in defaults, and by default no border is drawn.

```swift
let boxedTheme = Theme(
    sectionMargin: NSDirectionalEdgeInsets(top: 22, leading: 16, bottom: 0, trailing: 16),
    sectionCornerRadius: 12,
    sectionBorderWidth: 1,
    sectionBorderColor: .separator
)
```

The box covers only the cells of a section: section headers and footers sit outside it, and the screen header and footer are never boxed. In `.classic` only the vertical parts of `sectionMargin` apply, because a classic section spans the full width.

## Understand press feedback and disabled cells

An enabled cell that can be acted on shows the selected background as soon as a touch begins. A scroll gesture does not leave a pressed state; a push navigation keeps the feedback through the transition, while a local action or picker presentation fades it after a short grace period. A touch that starts on a `Switch` or `Slider` belongs to that control, so it does not start list scrolling.

Pass `isEnabled: false` to disable a cell. Built-in cells replace text colors with `Theme.disabledTextColor` and use the native control's disabled appearance; they do not fade the whole row. `CustomCell` is the exception: its content is dimmed as a whole because the library cannot identify arbitrary text elements. The declarative `.disabled(_:)` cell modifier is currently a no-op.

## Control cell height

Height resolves from `CellStyle.cellHeight`, then `Theme.rowHeight`, then the platform minimum of 48pt. With `hasUnevenRows` left at `true` the resolved height is a minimum and cells grow with their content; set it to `false` to pin every cell.

```swift
let compactTheme = Theme(rowHeight: 52, hasUnevenRows: false)
```

With a fixed height, content that does not fit is not allowed to grow the cell, so pick a height that fits multi-line text.

## Wrap a long title and value instead of truncating

By default the title and `valueText` sit on one line and whatever does not fit is truncated at the end. Set `Theme.cellTitleWrapRatio` to the share of the width the title gets, and rows whose title and value do not fit side by side wrap onto several lines instead. It is a `Theme`-only field: there is no per-cell setting.

```swift
let wrappingTheme = Theme(cellTitleWrapRatio: 0.7)

KsSettingsView {
    ksSection("About") {
        LabelCell(
            title: "Terms of service and privacy policy",
            valueText: "Last updated on the first of the month"
        )
    }
}
.theme(wrappingTheme)
```

Rows that fit side by side look the same with or without the ratio. A row that does not fit splits the width that remains beside the icon and the switch, arrow or other accessory by the ratio, and when one side does not use its share the other side takes the rest. A row without a value lets the title wrap across the full width whatever the ratio is. On an `EntryCell` the ratio is the most width the title can take and the text field keeps the rest. A wrapped value keeps the start of its lines aligned. Values below 0.1 are treated as 0.1 and values above 0.9 as 0.9; NaN and infinity count as unspecified.

Rows grow to show the wrapped text only while `hasUnevenRows` is `true` (the default). With a fixed height the text wraps but the row does not grow, so pick a height that fits. The ratio does not apply to rows inside a selection surface, to `hintText`, or to a `CustomCell`.

## Put a header and footer on a section

Strings passed to `ksSection` become the header and footer. The same values can be attached afterwards with modifiers.

```swift
ksSection("Notifications", footer: "Also check the system settings.") {
    LabelCell(title: "Sound")
}
```

Text Header / Footer backgrounds use `Theme.headerBackgroundColor` and `Theme.footerBackgroundColor`; their built-in defaults are transparent, so the list canvas shows through. A View-form Header / Footer owns its own appearance and does not receive the library's text background. Header and Footer text colors and fonts still follow their corresponding Theme fields and dynamic colors on an appearance change.

## Put arbitrary SwiftUI in a section header

`sectionHeader` and `sectionFooter` also take a view builder.

```swift
ksSection {
    LabelCell(title: "Sound")
}
.sectionHeader {
    HStack {
        Image(systemName: "bell.fill")
        Text("Notifications").font(.headline)
    }
}
.sectionFooter("Also check the system settings.")
```

A view header is not compared by its contents, so changing what is inside the closure is not detected as a model change on its own. To push a new one anyway, own the tree with a store and send it explicitly with `store.updateAccessory(target:accessory:)`, which emits its update without comparing contents (a section target whose `sectionID` is not in the store is a no-op; root targets are emitted unconditionally). When only the measured height of the header changed, call `store.invalidateAccessoryMeasurement(target:)` to have that area measured again.

## Put a view into a header from the store or UIKit

Outside the DSL - `store.updateAccessory`, or the `rootHeader` / `rootFooter` of the UIKit controller - a view goes in as a `KsAnyView`, the payload behind the `.view(_:)` accessory case. `KsAnyView.swiftUI { ... }` wraps a SwiftUI view builder, and `KsAnyView.uiKit { ... }` wraps a factory returning a `UIView`.

```swift
store.updateAccessory(
    target: .rootFooter,
    accessory: .root(.view(.swiftUI {
        Text("Signed in as taro").font(.caption)
    }))
)
```

## Put a header and footer on the whole screen

The screen-level header and footer belong to the view, not to the settings tree, and are never covered by the Modern box.

```swift
KsSettingsView {
    ksSection("General") {
        LabelCell(title: "Version", valueText: "1.0.0")
    }
}
.rootHeader("Welcome back")
.rootFooter {
    Text("© 2026 MyApp").font(.caption)
}
```

## Hide a section header without clearing it

`isHeaderVisible` and `isFooterVisible` hide the accessory while keeping its content, so updates applied while hidden appear when it is shown again. They cannot make an empty header appear.

```swift
@State private var showHeaders = true

ksSection("General", isHeaderVisible: showHeaders) {
    LabelCell(title: "Version", valueText: "1.0.0")
}
```

## Set a fixed height for a section header

`headerHeight` takes `-1` for automatic height and a positive value for a fixed one. It applies to headers only, whether they hold text or a view, and content that overflows a fixed height is clipped.

```swift
ksSection("General", headerHeight: 44) {
    LabelCell(title: "Version", valueText: "1.0.0")
}
```
