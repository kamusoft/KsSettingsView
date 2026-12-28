---
name: kssettingsview-ios
description: Build iOS settings screens with KsSettingsView - a SwiftUI declarative DSL (KsSettingsView) or a UIKit host (KsSettingsViewController) over the built-in cells (Label, Command, Button, Switch, Checkbox, Radio, SimpleCheck, Entry, Picker, NumberPicker, TimePicker, DatePicker), CustomCell holding any SwiftUI view, live updates through SettingsRootStore, programmatic scrolling through KsScrollController, Theme / CellStyle styling, and container safe-area placement through respectsSafeArea(_:). Use when adding, changing, or reviewing a settings screen in a Swift app that depends on KsSettingsViewCore, KsSettingsViewUI, or KsSettingsViewSwiftUI.
license: MIT
metadata:
  language: en
  source: https://github.com/kamusoft/KsSettingsView
---

# KsSettingsView for iOS

KsSettingsView is a UI library for building settings screens - the list-style screens the iOS Settings app is made of. You declare the screen as a tree of cells grouped into sections, and that tree is the screen. This Skill covers the iOS build, which comes in two forms: a SwiftUI declarative DSL and a UIKit host (`KsSettingsViewController`). The tree can be written declaratively or driven imperatively from a store.

## What you can do

| What you want to do | Where to look |
|---|---|
| Place a cell: label, action, button, switch, checkbox, radio, text field, list picker, number, time, date; observe selection completion | [references/cells.md](references/cells.md) |
| Group cells into sections, add icons, descriptions, hints; disable or hide a cell | [references/cells.md](references/cells.md) |
| Change the screen after it is on display: insert, remove, move, replace cells, batch updates | [references/updates.md](references/updates.md) |
| Keep cells identified across re-evaluations, drive visibility from state, host the screen from UIKit | [references/updates.md](references/updates.md) |
| Express a change as a `SettingsRootDiff`, apply a diff or theme to the controller directly | [references/updates.md](references/updates.md) |
| Scroll to a cell, a section, or either end from code; keep the scroll position when you recreate the UIKit host | [references/updates.md](references/updates.md) |
| Colors, fonts, cell height, Classic / Modern list appearance, section boxes | [references/styling.md](references/styling.md) |
| Match the Cancel and Done text of the selection surfaces to the app language | [references/styling.md](references/styling.md) |
| Follow the light and dark appearance, with the built-in defaults, your own theme, or a color set on one cell | [references/styling.md](references/styling.md) |
| Place the SwiftUI wrapper full-bleed or inside the parent container's safe area | [references/styling.md](references/styling.md) |
| Section and screen headers / footers, including arbitrary SwiftUI in them | [references/styling.md](references/styling.md) |
| Put any SwiftUI view into a cell of the list, or define your own cell type with its own renderer | [references/custom-cells.md](references/custom-cells.md) |

## Setup

The library is distributed as a Swift package from `https://github.com/kamusoft/KsSettingsView-SPM`. In an Xcode app project, use *File > Add Package Dependencies...*, enter that URL, and add the `KsSettingsView` product. In a SwiftPM package, declare the dependency in the manifest:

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

`{version}` is a placeholder: replace it with the version you want to use, or resolution fails. To find the current version, open the [latest release](https://github.com/kamusoft/KsSettingsView/releases/latest) page, which always resolves to the most recent release.

The declaration uses `exact:` so that it resolves to exactly the version you write, prerelease or not. `from:` also resolves prereleases when its lower bound is one, but its upper bound stays open up to the next major version, so it does not pin anything.

You link that one product, but you `import` by module name: it bundles three modules, `KsSettingsViewCore` (settings tree), `KsSettingsViewUI` (cells, `Theme`, `CellStyle`, UIKit host), and `KsSettingsViewSwiftUI` (SwiftUI view and declarative DSL). The `KsSettingsView` closure uses the public `KsSettingsViewBuilder`; when `import SwiftUI` makes `Section` ambiguous, use the public `KsSection` typealias or the `ksSection(...)` factory. The built-in cell types are covered one by one in [references/cells.md](references/cells.md); `CustomCell` and cell types of your own are in [references/custom-cells.md](references/custom-cells.md).

| Requirement | Minimum |
|---|---|
| Swift tools version | 5.10 |
| iOS deployment target | 16.0 |

## Minimal working example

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

`ksSection` is used instead of `Section` so the cell builder never collides with `SwiftUI.Section`; `KsSection` is the matching typealias when you need to name a section value directly.

Cell callbacks are typed `@Sendable` but are called on the main thread, which is why the `@State` write sits inside `MainActor.assumeIsolated` (see [references/cells.md](references/cells.md)).

## Reference files

- [references/cells.md](references/cells.md) - one recipe per built-in cell, plus sections, icons, and the fields every cell shares.
- [references/updates.md](references/updates.md) - changing a screen that is already on display, cell identity, visibility, UIKit hosting, and scrolling from code.
- [references/styling.md](references/styling.md) - `Theme`, `CellStyle`, style modifiers, list appearance, headers and footers.
- [references/custom-cells.md](references/custom-cells.md) - `CustomCell`, reusable wrappers, and your own cell type with a renderer.
