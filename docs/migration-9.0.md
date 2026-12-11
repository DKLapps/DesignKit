# Moving to DesignKit 9.0

9.0.0 makes Phosphor the default icon set, removes the colour names deprecated in 8.21.0 and
`ManagementMode` (deprecated in 8.0.0), and turns two lint warnings into errors: the system's
`.refreshable` and a symbol handed to the system by name. Run the rewrites first:

    python3 <DesignKit>/scripts/migrate.py --from <your version> --to 9.0.0 --source <App>          # what would change
    python3 <DesignKit>/scripts/migrate.py --from <your version> --to 9.0.0 --source <App> --apply  # change it

then build, and follow the `// TODO(DesignKit 9.0)` notes it leaves where a person decides. The
9.0.0 rewrites include the `symbols` rules (`migrate.py --rules symbols`, 8.29.0).

## Phosphor by default

`DesignKitTheme.symbols` is `.phosphor` unless the app says otherwise: every symbol DesignKit
draws by Apple's name (its components, `Icon`, `Image(symbol:)`, `Label(_:symbol:)`,
`UIImage.symbol`) is Phosphor's pair for it, or Apple's symbol where Phosphor has none. Names
stay Apple's in code and data.

- **An app that already sets `.phosphor`** (Tenra, Dalada, Platina) sees no change. The line can
  stay or go.
- **A target that does not link the `DesignKitPhosphor` product** draws Apple's symbols, as
  before: Phosphor needs the catalog. A debug build logs it once. Link the product in the app and
  in each extension that shows symbols (widgets, a Live Activity), or keep Apple's on purpose:

```swift
init() {
    DesignKitTheme.symbols = .apple   // and in each extension's entry point
}
```

- **The lint** (`designkit_lint.py tokens`) fails on `Image(systemName:)`, `UIImage(systemName:)`
  and `systemImage:` in `Label`, `Button`, `Menu`, `Toggle`, `Tab`, `ContentUnavailableView`,
  `Picker`, `ControlGroup` and `MenuBarExtra` (a warning since 8.29.0), and on `.refreshable`
  (a warning since 8.21.0). The rewrites move the calls that have a `symbol:` form; the rest get
  a TODO with the label-closure form to use (`Tab` with a `role:`, `Menu` with a `primaryAction:`,
  `Toggle` with `sources:`, `Picker`, `ControlGroup`, `Image(systemName:variableValue:)`,
  `UIImage(systemName:compatibleWith:)`). A symbol that must stay Apple's (Siri's
  `systemImageName:`, a Control Center control) takes `// design-lint:ignore <reason>`, or the
  baseline keeps it (`--update-baseline`).

## ManagementMode

`ManagementMode` (a `List` in edit mode) is gone: `CardList` with `CardListMode` and
`.cardListToolbar` (docs/migration-8.0.md).

## Colours by role

Every colour has one name, named for where it goes (docs/design-system.md, "Colors"). Only the
accent stays flat.

| Removed | Use |
|---|---|
| `AppColors.textPrimary` / `textSecondary` / `textTertiary` | `AppColors.Text.primary` / `.secondary` / `.tertiary` |
| `AppColors.staticWhite` | `AppColors.Text.primaryOnDark` |
| `AppColors.destructive` / `success` / `warning` | `AppColors.Status.negative` / `.positive` / `.warning` (`…Text` as text) |
| `AppColors.planned` | `AppColors.Status.info` |
| `AppColors.bgBase`, `Background.base` | `AppColors.Background.page` |
| `AppColors.bgCard`, `Background.neutral1` | `Background.card` for an opaque grey surface; `Background.container` for a shape inside a card |
| `AppColors.bgMuted`, `Background.neutral2` | `Background.containerStrong` (`SurfaceStyle.containerStrong` where a `Color` is needed) |
| `Background.fill` | `Background.container` |
| `Background.elevation1` / `elevation3` | `Background.sheet` / `.floating` |
| `Background.elevation2` | `Background.sheet` or `.floating` |
| `.surfaceNeutral1` / `.surfaceNeutral2`, `SurfaceNeutral` | `AppColors.Background.container` / `.containerStrong` (`SurfaceContainer`) |
| `SurfaceStyle.neutral1` / `.neutral2` | `SurfaceStyle.container` / `.containerStrong` |
| `CategoryColors.color(for:)`, `.paletteIndex(for:)`, `.pickerPalette`, `.paletteColors` | `AppColors.Data.color(for:)`, `.paletteIndex(for:)`, `.pickerPalette`, `.palette` |

## Finance colours

`AppColors.income`, `incomeText`, `expense` and `transfer` were Tenra's. An app with money in it
defines its own, next to its other adapters, under names of its own (an `AppColors.income` of the
app's would be ambiguous with DesignKit's until 9.0.0), and passes them to the components:

```swift
// Tenra, DesignKitBridge.swift
extension Color {
    static let income = Color(red: 0.13, green: 0.70, blue: 0.37)
    static let incomeText = AppColors.readable(.income)
    static let transfer = Color(red: 0.0, green: 0.75, blue: 0.85)
}

AmountComparisonBar(expenseAmount: spent, incomeAmount: earned, currency: "KZT", incomeColor: .income)
PayoffProgressCard(…, progressColor: .income) { … }
ScheduleRow(…, doneColor: .income, isDone: true)
TrendBadge(direction: .up, changePercent: 8, color: .income)
```

Without them the components use `Status.positive`.

## Pull to refresh

`.refreshable { … }` → `.dsRefreshable { … }`, the same closure. The rewrite does it.
