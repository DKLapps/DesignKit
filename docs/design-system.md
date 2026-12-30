# UI Components & Design System Guide

> Reference for Claude: which components to use, where, and how.
>
> **Source of truth.** DesignKit is the only place the design system lives (since 0.3.0,
> 2026-10). This guide began as Tenra's own, and Tenra's look is still the reference. Call-site
> examples ("Used in: …") name Tenra and Dalada screens to show intent; they are not DesignKit
> code.
>
> **How each app uses DesignKit** (its adapters, screen patterns, the effects in use): Tenra's
> `docs/design-system.md`, Dalada's `CLAUDE.md` («Компоненты интерфейса», a table from what a
> screen needs to the components), Platina's `CLAUDE.md` (its «DesignKit» section) and
> `docs/domains/design.md`.
>
> **Availability.** Section 0 lists which documented components ship in DesignKit and which
> stay in the host app (they depend on app models or services). Anything marked *app-side* is
> documented here because the rules around it are part of the shared visual language.

---

## Table of Contents

0. [What ships in DesignKit](#0-what-ships-in-designkit)
1. [Design Tokens](#1-design-tokens)
2. [View Modifiers](#2-view-modifiers)
3. [Shared Components](#3-shared-components)
4. [View Patterns](#4-view-patterns)
5. [Decision Trees](#5-decision-trees)
6. [Formatting & Display](#6-formatting--display)
7. [Haptics](#7-haptics)
8. [Forms: cards, not the system Form](#8-forms-cards-not-the-system-form)
9. [Animation Guidelines](#9-animation-guidelines)
10. [cardStyle Padding Contract](#10-cardstyle-padding-contract)
11. [AnimatedInputComponents Deep Dive](#11-animatedinputcomponents-deep-dive)
12. [Amount Formatting Files](#12-amount-formatting-files)

---

## 0. What ships in DesignKit

| Module | Contents |
|---|---|
| `DesignTokens` | `AppColors` (grouped `Text` / `Background` / `Status` / `Border` since 1.6.0, roles since 8.21.0, `pale(_:)`, `readable(_:)`, `Data` and `Palette` 3.7.0), `AppSpacing`, `AppRadius`, `AppIconSize`, `AppLayout` (a large screen's column and card grid, 8.13.0; its side column, 8.15.0), `AppTypography`, `AppAnimation` (+ `AppMotion`: springs by purpose, `MotionBudget`, `designKitMotion`, 2.2.0), `AppModifiers` (`cardStyle`, `formCardStyle`, `filterChipStyle`, paddings, `readableWidth` 8.13.0, `chartAppear`, `staggeredEntrance`, `softScrollEdges` 5.4.0, inline field styles), `SurfaceStyle` with `.surfaceStyle(_:)` (8.12.0, glass or a grey fill), `Background.container` / `.containerStrong` (8.21.0) and `.surfaceBackground` (8.20.0), `PagePalette` with `.pagePalette(_:)` and `.accentOnPage` (9.23.0, a page in a picture's colour), `DSButtonStyle` (`.dsButton`, 2.0.0; `.bounce`), `AmbientMotionGate`, `DesignKitTheme` (`accent`, `surface`, `symbols`), `SymbolSet` (8.29.0), `DesignKitFonts` (Inter) |
| `DesignSupport` | `IconSource`, `IconStyle`/`IconTint`, `Icon` (a brand logo is `Icon(source: .brandService(name))`; `BrandLogoView` was removed in 2.0.0), `Formatting`, `AmountFormatter`, `AmountDisplayConfiguration`, `AmountInputFormatting`, `ExpressionEvaluator`, `CurrencyInfo`, `RecentSearches` and `SearchMatch` (search suggestions, 3.5.0), `Formatting.relativeTime` / `elapsedTime` / `clockTime` / `dayTitle` (8.9.0), `AccessibilityAnnouncer` and `.voiceOverAnnouncement` (8.9.0), `HapticManager`, `HapticCue` (haptics by meaning, 2.3.0), `DominantColorExtractor`, the Phosphor symbol catalog with `DesignKitSymbols`, `Image(symbol:)`, `UIImage.symbol(_:)` and the `symbol:` labels (8.29.0, "Symbol sets" in §3), host hooks (`DesignKitLogoLoader`, `DesignKitPhotoLoader` (3.1.0), `DesignKitCurrencyConverter`), `amountsHidden` (1.7.0), `matchedTransitionSourceIfPresent`, `swipeActionsContainerIfAvailable` |
| `DesignComponents` | everything in §3 not marked *app-side*, plus the chart family in §0.2, and a skeleton for every component that shows data (`<Name>Skeleton`, 1.10.0; §3 "Component skeletons"); since 8.18.0 `MomentOverlay`, `MomentAction` and `MomentPresenter` (a moment of success over the whole app, in a window of its own); since 8.25.0 `ExpandableSection` and `FormSection(isExpanded:)` (a part of a screen that opens and closes); since 8.27.0 `MessageBannerPresenter` and `.messageBanner(_:type:)` (a banner over the whole app, an open sheet included); since 9.5.0 the wow plan's pieces: `HeroValueChart` (a hero value under the finger) and `UnlockMedal` (the hero of an unlock); since 9.6.0 `StoryPlayer` with its slides (a recap as stories), `TrophyShelf` (a collection of medals), `CardStack` (accounts as a stack of cards); since 9.7.0 `ElevationProfile` (a route's height), `VoiceConversation` (talking to the assistant), `HeroScene` (a hero picture with depth); since 9.8.0 `TrophyCup` (a trophy cup as a 3D object); since 9.9.0 the medal and the cup as real 3D objects (3D only and `TrophyModels.prepare` since 9.11.0, drawn by DesignKit's own Metal renderer since 9.11.3); since 9.17.0 the first money pieces from the finance references: `PaymentCard` (a bank card as the object, frozen, locked or turned over), `SpendPaceChart` (a budget's pace) and `SlideToConfirm` (slide to pay); since 9.19.0 `TransferRoute` with `QuickAmountChips` (a transfer's two ends and ready amounts), `SplitEditor` (splitting a bill), `UpcomingPayments` (the payments ahead by day) and `ReceiptCard` (a receipt on a torn slip); since 9.25.0 `WalletCard` (an account in its logo's colour); since 9.30.0 `StoryStage` (a story's slide as a lit stage); since 9.34.0 `OverlayLineChart` (a line over the one it is read against) |

**Names (2.0.0).** A component is named for what it is, without `View` or `App`: `SectionHeader`,
`EmptyState`, `Avatar`, `Badge`, `Icon`, `DSButton`. The names before 2.0 were deprecated
typealiases until 3.0.0, which removed them ([migration-2.0.md](migration-2.0.md),
[migration-3.0.md](migration-3.0.md)); 4.0.0 removed the last deprecated name,
`SectionHeader.Style.list` ([migration-4.0.md](migration-4.0.md)); 5.0.0 removed `ListCard`,
folded into `FormSection(style: .glass)` ([migration-5.0.md](migration-5.0.md)); 6.0.0 removed
`OptionCard` and `OptionCardPicker`'s `style:`, the carousel its only look
([migration-6.0.md](migration-6.0.md)); 7.0.0 the twelve rows `UniversalRow(accessory:)` replaced
([migration-7.0.md](migration-7.0.md)); 8.0.0 `FormSection`'s `style:` and
`SectionHeader.Style.compact`, one look for every section ([migration-8.0.md](migration-8.0.md)).
The tokens keep their prefix (`AppColors`, `AppSpacing`, `AppIconSize`, …): a token namespace
is not a view, and `Color` / `Font` would clash with SwiftUI. The button is `DSButton` because
`Button` is SwiftUI's.

Coverage against Apple HIG, Material 3, Fluent 2, Carbon, Polaris, Atlassian and Astryx, and the next
candidates: [benchmark.md](benchmark.md). One entry per component (what it is for, its initialisers,
rules, do and don't, its skeleton), generated from the Gallery and the sources:
[components.md](components.md) (8.9.0); the short version for an app's agent: [agents.md](agents.md).

### 0.1 Host-app hooks

DesignKit ships no networking, persistence or FX. A host app wires these once, in `App.init()`:

| Hook | Default | Wire to |
|---|---|---|
| `DesignKitTheme.accent` | `.indigo` | Brand accent behind `AppColors.accent`. Also set the asset-catalog `AccentColor` to the same colour (system chrome never reads `AppColors`). |
| `DesignKitTheme.surface` *(8.12.0)* | `.glass` | How the surfaces draw: Liquid Glass, or `.fill`, an opaque grey (`Background.card`) on the white page with no glass. Reaches `cardStyle()` and all built on it, filter chips, `ProgressRingTile`, an `Icon`'s glass plate, `OnboardingStepIndicator`, `MessageBanner`; `.surfaceStyle(_:)` changes a subtree. See "Surfaces" under Colors. |
| `DesignKitFonts.registerIfNeeded()` | — | Call once; registers the bundled Inter variable fonts. |
| `DesignKitSymbols.images` *(9.12.0)* | empty | The app's own pictures drawn in place of a symbol of the same name: `[name: bundle]`, an asset of that name in that bundle, in its own colours (Platina's trophy cups). Every component that takes a `systemImage:` draws it through `Icon`. Set it in each extension that shows one too. |
| `DesignKitLogoLoader.loader` | `nil` → fallback icon | Brand-logo images for `IconSource.brandService` (`Icon`, `heroAccentGlow`). |
| `DesignKitIconPhotos.save` / `.isPhoto` *(8.5.0)* | `nil` → no Photo tab in `IconPicker` | Keeps a square the person cropped and returns the `IconSource` that shows it (Tenra: `.brandService("photo:<id>")` its logo loader reads from a file); `isPhoto` tells such an icon apart. `@MainActor`. |
| `DesignKitPhotoLoader.loader` / `.cached` *(3.1.0)* | `nil` → `RemotePhoto` downloads the URL itself and keeps nothing; nothing held | Photos `RemotePhoto` shows by key and URL: `loader` loads (the app's cache, then the network), `cached` returns a photo the app already holds, so it shows at once with no skeleton. `@MainActor`. Dalada: its `PhotoCache`, keyed by storage path. |
| `DesignKitCurrencyConverter.convert` | `nil` → nothing rendered | FX for `ConvertedAmount` / `HeroSection(showBaseConversion:)` / `CurrencyAmountInput`. |
| `DesignKitCurrencyConverter.convertSync` *(1.10.0)* | `nil` → `convert` is asked | Instant conversion from cached rates, so `CurrencyAmountInput` shows "≈ …" while the user types, and at once when the currencies change (1.14.0). |
| `DesignKitDateFormat.day` *(8.8.0)* | `nil` → the locale's own dates | How a day reads: `(date, includeYear) -> String` ("3 ноября 2026", "03.11.2026", "2026-11-03"). `MonthCalendar`'s week label (no year) and `DateRangePickerSheet`'s period and boundary fields (year) use it. The first day of the week is the `Calendar` the app passes (`CalendarRange(calendar:)`); Tenra's Settings › Formats sets both. |
| `DesignKitLogoCatalog.sections` / `.search` / `.domainSuffixes` *(1.10.0)* | no sections → no logos tab; `["com"]` | The brands `IconPicker` offers (titled sections of domain + name), its search, and the domains tried for a typed name (Tenra: `["com", "kz"]`). |
| Localization keys | raw key shown | Components resolve `String(localized:)` in the **host app's** main bundle. The full key list is in [localization-keys.md](localization-keys.md). |

### 0.2 Charts in DesignKit

**Trend charts (0.5.0)** over the generic `ChartPoint` / `ChartSeries` model: `LineChart`, `BarChart`, `ChartSwitcher`, `HeroSparkline`, `Sparkline`, `ChartSelectionBanner`, `ChartValuePoint`, `ChartValueFormat`. `OrbChart` (+ `DonutSlice`, `DonutSlice.foldingSlivers`, `DonutSlice.opacityStepped`), `MiniDonut`, `ProportionBar`, `LinearProgressBar`, `ProgressRing` (+ `LimitProgress`, 1.5.0), `AmountComparisonBar`, `MiniProportionBar` / `HeroProportionBar`, `MiniHalfGauge` / `HeroHalfGauge`, `MiniMilestoneGauge` / `HeroMilestoneGauge`, `MiniBarPair` / `HeroBarPair`, `MiniBars` (8.3.0), `HeroChartEffects` (`chartGlow`, `materialize`, `glassBar`), `ChartZoomControls` + `ChartStyle`. Since 8.3.0 `LineChart`, `BarChart` and `ChartSwitcher` open on the current period, selected and centred in the window, with the banner always above them (`ChartSelectionBannerSkeleton`); `ChartPoint.chartIsPartial` marks a period that is not over; `ChartSeries(better:projected:comparison:rangeSummary:)`, `ChartReferenceLine`, `marksExtremes:`, `followsScroll:`, `BarChartLayout.stacked` and a long-press stretch add forecasts, a year ago, average and limit lines, records and sums; `ChartDisplayOptions` with `.chartDisplayOptions(_:)` lets the person turn them on and off in a `ChartSwitcher` menu for every chart of the app; `CalendarHeatmap` shows days as tinted squares. `HeroValueChart` (9.5.0) is a screen's hero: a big value over its full-width line, press and drag to read any point (the digits roll, a tick on each point, the line after the finger dims), a period picker under it whose change morphs the line. `ElevationProfile` (9.7.0) is a route's height along its length, each stretch coloured by its grade, press and drag to read a point. `OverlayLineChart` (9.34.0) is a line over the one it is read against: this month over the last one, or the money left until payday. See [charts.md](charts.md). (`SiriGlow` and `SiriWave` became `EdgeGlow` in 2.4.0, next to `VoiceWave`: [motion.md](motion.md).)

**Removed in 1.0** (retired from Tenra 2026-07, deprecated in DesignKit until then): `BudgetProgressBar` → `LinearProgressBar`, `BudgetProgressCircle` → `ProgressRing`, `ExpenseIncomeProgressBar` → `AmountComparisonBar`, `DonutChart` + `ChartDisplayMode` → `OrbChart` / `MiniDonut`.

### 0.3 App-side (documented here, not in DesignKit)

These depend on app models/services. Port one only after replacing the dependency with a
generic input or a host hook (see [CLAUDE.md](../CLAUDE.md) → *Porting a component*). Each app
documents its own side: Tenra in its `docs/design-system.md` (§3 lists every adapter and the
component it maps onto), Dalada in its `CLAUDE.md`.

- **Tenra models** (`Transaction`, `Account`, `CustomCategory`, `RecurringSeries`, loans, deposits): `TransactionCard`, `BudgetSettingsSection`, `EntityDetailScaffold`, `GroupedTransactionList`, `CategoryStyleHelper` / `CategoryStyleCache`, `TransactionDisplayHelper`, `CategoryDisplay`.
- **`PeriodDataPoint` adapters** (Tenra): `PeriodDataPoint: ChartPoint`, `PeriodChartSeries` → `ChartSeries`, and convenience inits keeping the old call sites (`granularity:`, `currency:`). `PeriodBreakdownRow` and `ChartAxisHelpers`' period labels stay app-side.
- **Tenra services**: `DateFormatters`, `FastDateParser`. (`EditableHeroSection`, `IconPickerView`, `CurrencySelectorView`, `AmountInputView` and `CurrencyListContent` became `EditableHero`, `IconPicker`, `CurrencyPickerMenu`, `CurrencyAmountInput` and `CurrencyList` in 1.10.0, behind the `DesignKitLogoCatalog` and `convertSync` hooks.)
- **Screens over Tenra models**: the account, category and time filter sheets (built from `UniversalRow(accessory: .checkmark)`), the home sections (`FinanceCard` + `PackedCircleIcons`).
- **Domain convenience inits / adapters**: Tenra's menu options for `UniversalRow(accessory: .menu)` (`RecurringFrequency.menuOptions`, `LoanType.menuOptions`, `ReminderOption.menuOptions`; `MenuPickerRow` convenience inits before 7.0.0), `StatusIndicatorBadge`'s `RecurringSeries.entityStatus`, `DonutSlice.from([CategoryBreakdownItem])`, Tenra's `InsightTrendBadge` (`InsightTrend` → `TrendBadge`), Tenra's adapters under the old names of the components ported in 1.1.0–1.5.0 (`AccountRow` and `CategoryRow` → `AmountRow` since 2.1.0, `CategoryChip` → `ProgressRingTile`, `BudgetProgressRow` → `LimitProgressCard`, …), Dalada's `RuleStatusBadge` (`RuleStatus` → `Badge`).

---

## 1. Design Tokens

All tokens live in `Sources/DesignTokens/`. Never use raw values — always reference the token.

### Colors (`AppColors`)

**Semantic colours v2 (1.6.0)**: tokens are grouped by what they colour and named *group / name / modifier* (`AppColors.Text.secondaryOnDark`, `AppColors.Status.warningPale`). Every token has a doc comment saying where it goes; the Gallery's Colors page shows them with their use.

Modifiers:
- **`OnDark` / `OnLight`**: the same value in both themes, for content on photos, gradients and coloured headers (a trip photo in Dalada, `AuroraBackground`, an accent hero).
- **`Pale`**: a tinted container behind status text, badges and icons. `AppColors.pale(_:)` makes one from any colour (a category colour too): 12% in light, 24% in dark. Since 1.8.0 every tinted container in DesignKit uses it, so they are equally strong everywhere: `Badge` (tinted), `TrendBadge` (pill), `RecommendationBox`, `HeroSymbol`, `Avatar` (initials), the round icons of `LimitProgressCard` and `AmountRow`'s tinted icon, `ActivityTimeline` markers, the `ScoreGaugeCard` grade and `TargetProgressCard` badge, `MonthCalendar`'s today, `TagInput` chips and the calculator's operator keys. Progress tracks and chart fills are not containers and keep their own opacity.
- **Opaque** (`Border.opaque`): no transparency, for outlines that overlap.
- **Readable** *(8.9.0)*: `AppColors.readable(_:)` makes a colour text or an icon that reads at 4.5:1 (WCAG AA for body text) on its own `pale(_:)` container and on the page: the same hue a step deeper in light mode, a step lighter in dark mode, unchanged when it already reads (the indigo accent in light mode). The system orange and green read at 2:1 on their tints in light mode, red 3:1, blue 3.4:1; made readable they are a deep amber, a forest green, a brick red. `readableFill(_:)` deepens a fill under white text (`Badge(.filled)`); `contrastRatio(_:_:in:)` measures a pair. Fills, tracks and chart marks keep the solid colours. `ContrastTests` pins the tokens, every category colour and the accents.
- **Accent fill, income text** *(8.10.0)*: `AppColors.accentFill` is the accent under white text or a white symbol (a primary `DSButton`, the person's own `MessageBubble`, `MessageComposer`'s send and voice buttons, `DateRangePickerSheet`'s ends, `StepTracker`'s done steps, a picked `IconPicker` icon, `ThumbnailCard`'s mark, `GlassActionMenu`'s closed button): `readableFill(accent)`, 4.5:1 for white in both themes. Tenra's indigo is a step deeper in dark mode only (iOS 26's dark indigo read at 3.5:1), Dalada's green a step deeper in both (4.25:1 and 2.7:1). Tints, outlines, tracks and selection circles keep `accent`. Money in as text is `readable(income)` (the bright income green reads at 2.75:1 on white); since 8.21.0 the income colour is the app's own and `PayoffProgressCard` and `ScheduleRow` make their "paid" marks readable from it (`progressColor:`, `doneColor:`). A destructive primary button fills with `readableFill(Status.negative)`, a secondary or flat one writes in `Status.negativeText`.

**Which colour where** *(8.21.0)*: every colour has one name, named for where it goes. Only the accent is flat (`accent`, `accentFill`); everything else is in a group.

| Where | Token |
|---|---|
| The screen | `Background.page` |
| A card, a form section | `cardStyle()`: glass, or `Background.card` under `SurfaceStyle.fill` |
| An opaque grey surface on the page: a banner's base, a message bubble, an app's panel over a map | `Background.card` |
| A field, an icon's plate, an inactive chip inside a card | `Background.container` |
| A track, a skeleton, a sunken control inside a card | `Background.containerStrong` |
| A ring or a disc cut out of what lies under it (round an avatar, a chart's point) | `.surfaceBackground` |
| A sheet, a modal screen | `Background.sheet` |
| A tooltip, a popover | `Background.floating` |
| The app dimmed under something shown over all of it (`MomentOverlay`) | `Background.scrim` |
| Over a photo or a coloured hero | `Background.fillOnDark`, `.overlayOnImage`, `Text.*OnDark` |
| Main, secondary, placeholder text | `Text.primary`, `.secondary`, `.tertiary` |
| A link, a text button, a chosen label, an icon in a line | `Text.action` (the accent made readable) |
| Tints, outlines, tracks, selection | `accent` |
| Under white text or a white symbol | `accentFill` with `Text.onAccent` |
| An accent of your own on a page that may take a picture's colour | `.accentOnPage`; a label on a fill of it `PagePalette.onAccent` (9.23.0) |
| A status | `Status.x` fill, `Status.xText` text, `Status.xPale` container |
| A thing with a name (a category, a game, a place type) | `AppColors.Data.color(for:)` |
| A chart's series | `AppColors.Data.categorical(index)` (8.27.0; a ninth is `neutral`) |
| An amount in steps of one colour (a heatmap, buckets) | `AppColors.Data.sequential(color, step:)` (8.27.0) |
| "Other", the rest of a total in a chart | `AppColors.Data.neutral` (8.27.0) |
| A marker, a route, a zone on a map | `AppColors.Palette` |

**`AppColors.Text`** — text and icons

| Token | Value | Use |
|---|---|---|
| `primary` / `secondary` / `tertiary` | `.primary` / `.secondary` / `.gray` | Main text; subtitles, metadata, hints and disclaimers; placeholders and disabled labels (`tertiary` reads under 3:1 on a grey card) |
| `action` | `readable(accent)` *(8.21.0)* | Links, text buttons, chosen labels, icons in a line: the accent, a step deeper or lighter only where it would read under 4.5:1 on the page or a card (Tenra's indigo on a dark card, Dalada's green on a light one) |
| `positive` / `negative` / `warning` | the `Status.*Text` colours | A rise or "done"; a fall or an error; a warning |
| `onAccent` | `.white` | On an accent fill (filled button, badge) |
| `primaryOnDark` / `secondaryOnDark` / `tertiaryOnDark` | white; iOS dark-mode label grey at 60% / 30% | On dark photos and headers, both themes |
| `primaryOnLight` / `secondaryOnLight` / `tertiaryOnLight` | black; iOS light-mode label grey at 60% / 30% | On light photos and pale fills, both themes |

**`AppColors.Background`** — screens, surfaces, containers *(roles since 8.21.0)*

| Token | Value (light / dark) | Use |
|---|---|---|
| `page` | `.systemBackground` | The screen (`base` before 8.21.0) |
| `card` | `.secondarySystemBackground`: `#F2F2F7` / `#1C1C1E`, `#2C2C2E` in a dark sheet | An opaque grey surface: the card of `SurfaceStyle.fill`, a banner's base, a panel (`neutral1` and `bgCard` before) |
| `container` | a shape style: `card`'s grey on glass, `tertiarySystemFill` under `.fill` | A field, an icon's plate, an inactive chip inside a card, always a step darker than what it lies on (`neutral1`, `AppColors.Background.container` before); `SurfaceStyle.container` where an API takes a `Color` |
| `containerStrong` | a shape style: `systemGray5` on glass, `secondarySystemFill` under `.fill` | A track, a skeleton, a sunken control (`neutral2`, `AppColors.Background.containerStrong`, `bgMuted` before); `SurfaceStyle.containerStrong` as a `Color` |
| `sheet` | white / `#1C1C1E` | Sheets, modal screens (`elevation1` before) |
| `floating` | white / `#3A3A3C` | Tooltips, popovers (`elevation3` before) |
| `baseAlt` / `baseAltCard` | `.systemGroupedBackground` / `.secondarySystemGroupedBackground` | Only under the system's grouped `List`: white sections on grey in light, the mirror of `page` + `card`. In dark the two pairs are the same colours |
| `fillOnDark` / `fillOnLight` | white 15% / black 5% | Translucent container on dark / light photos, both themes |
| `overlayOnImage` | black 30% | Darkens a photo under text |
| `scrim` *(8.18.0)* | black 10% / 45% | Dims the whole app under a `MomentOverlay`, over the material that blurs it |

Grey cards on the white page (`page` + `card`, `SurfaceStyle.fill`) and white sections on the grey page (`baseAlt` + `baseAltCard`, the system's grouped `List`) are mirror images in light mode and the same colours in dark; DesignKit draws the first, `CurrencyList` included since 8.21.0.

**Surfaces: glass or a grey fill** *(8.12.0)*. `SurfaceStyle` says how DesignKit draws a surface: `.glass` (Liquid Glass, the default) or `.fill`, an opaque `Background.card` (`#F2F2F7` on the white page, `#1C1C1E` on black, `#2C2C2E` in a dark sheet) in the same shape, with no glass: for an app on the white page that wants less glass (Platina since its first build on 8.12.0, Dalada since 1.0.4, Tenra since 1.13). An app sets `DesignKitTheme.surface` once in `App.init()`; `.surfaceStyle(_:)` (`EnvironmentValues.surfaceStyle`, whose default is the hook) sets a subtree, a glass card over a photo in an app of grey cards. It reaches `cardStyle()` and everything on it (`FormSection`, `CardList`, the cards, `SectionHeader(style: .card)`), `filterChipStyle()` (the selected chip the accent's pale tint), `ProgressRingTile`'s circle (its colour's pale tint when selected), an `Icon`'s glass plate (`.glassHero`, `.glassService`: the neutral plate instead), `OnboardingStepIndicator` and `MessageBanner` (the grey under its colour's pale tint, opaque over the content). Controls (`DSButton`, `.buttonStyle(.glass)`), the chrome that floats over content (`MessageComposer`, `GlassActionMenu`, the system's bars) and glass drawn as an effect on a coloured hero (`.glassBar`, `HeroMilestoneGauge`, `OrbChart`) stay glass. **Frosted** *(9.16.0)*: `.frosted` draws a `cardStyle()` card as `card` over `.ultraThinMaterial`, at 40% in light and 50% in dark (`CardFrost.surface`, 9.20.0; `.heroFoot()`'s card is denser, 70%), for cards on a picture, a gradient or an aurora in an app of grey cards; on the plain page it reads as `.fill`, and everything inside the card (containers, knockouts, a nested card) follows `.fill` (`SurfaceStyle.isGrey`).

On a grey card `card` is the card itself, so the shapes inside cards follow the surface: `AppColors.Background.container` / `.containerStrong` (`SurfaceContainer`, resolved from the environment; `SurfaceStyle.container` / `.containerStrong` as colours) are the opaque greys on glass and the translucent `tertiarySystemFill` / `secondarySystemFill` under `.fill`, a step darker than whatever lies under them. DesignKit's own use them (an icon tile's default plate, tracks, skeletons, `StepTracker`, `CalendarHeatmap`'s empty days, `FormTextField`, `IconPicker`'s cells, the "+N" of `MonthCalendar` and `AvatarGroup`; since 8.21.0 also a logo's plate, the composer's idle buttons, the typing bubble and an unearned medal); an app's own container inside a card does too. `.fill` is for the white page: on `baseAlt` (`systemGroupedBackground`) the cards would melt into it. (It becomes `SurfaceStyle.solid` in 9.0.0, so "fill" means one thing.) A ring or a disc that cuts a shape out of what lies under it (the ring between `AvatarGroup`'s avatars, a chart's point, a gauge's tick, a badge over an icon) is `.surfaceBackground` *(8.20.0)*: the page's colour, or the card's grey inside a `.fill` card (`cardStyle()` tells its content it lies on a card; `EnvironmentValues.surfaceBackground` is the same colour for a `Canvas`), so a grey card shows no white rings. **A translucent fill** *(9.16.0)*: under `.fill` a `cardStyle()` card is a translucent layer (`FillLayer`: a dark grey at 8% in light, a light grey at 20% in dark, 9.20.0), not an opaque grey, so each level is a step further from the one under it on its own: a card on the page (`#F4F4F5` on white, `#18181A` on black), a card in a card (a `StatsStrip` inside a card), a card in a sheet. A knockout on it (`.surfaceBackground`) is the page with as many layers on it as there are cards under the view, opaque; on glass nothing changes.

The same section and card on both, from the snapshot references (`FoundationsSnapshotTests.surfaceStyles`, so they follow every re-recording):

| | `.glass` (the default) | `.fill` (Tenra, Platina, Dalada) |
|---|---|---|
| Light | <img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.section-glass-light.png" width="360"><br><img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.card-glass-light.png" width="360"> | <img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.section-fill-light.png" width="360"><br><img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.card-fill-light.png" width="360"> |
| Dark | <img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.section-glass-dark.png" width="360"><br><img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.card-glass-dark.png" width="360"> | <img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.section-fill-dark.png" width="360"><br><img src="../Gallery/SnapshotTests/__Snapshots__/FoundationsSnapshotTests/surfaceStyles.card-fill-dark.png" width="360"> |

**A page in a picture's colour** *(9.23.0)*. `PagePalette` turns a picture (a game's cover, an album's, a place's photo) into a page, as an album's page in Apple Music: `page` is the colour that covers most of the picture, muted, `accent` its most vivid one, `onAccent` a label on it, `isDark` whether the page is dark. `.pagePalette(_:)` on a screen hands it down; nil changes nothing.

```swift
ScrollView {
    GameHero(game)
        .heroBackground { RemotePhoto(key: game.artKey, url: game.artURL) }
    GameTrophies(game).screenPadding()
}
.heroScrollEdge()
.background(.surfaceBackground)     // the palette's page, or the app's own without one
.pagePalette(palette)               // sheets are attached outside it
.task(id: colorScheme) {
    palette = await PagePalette.load(key: game.artKey, url: game.artURL, colorScheme: colorScheme)
}
```

- **Light or dark.** A light picture makes a light page in light mode and a dark one in dark mode, so it does not glare at night; a dark picture makes a dark page in both, a step darker in dark mode. Below the modifier everything is in the page's scheme, the tab bar too.
- **Contrast is counted.** Text keeps its tokens (`Text.primary`, `.secondary`), so the page's lightness moves until they read, on the page and on a grey card: main text at least 7:1; secondary text 4.5:1 on a dark page and 3:1 on a light one, where the system's grey gives 3.4:1 on white at best (4.5:1 with `DesignKitTheme.secondaryText = .readable`, 9.23.0). The accent is moved until it is 4.5:1 on the page, a card and a container, and a label on it 4.5:1. `PagePaletteTests` holds this for black, white, grey, pure and mixed pictures.
- **What follows it:** a primary `DSButton` (and every accent one), `filterChipStyle()` and `ChipPicker`, `LinearProgressBar`, `SectionHeader`'s action, an `Icon` in the accent, `.surfaceBackground` and the knockouts, frosted cards, `.heroBackground(picture:)`, the bars with `.heroScrollEdge()`. Grey `.fill` cards and containers are translucent and take the page's colour on their own. A status, a category or a metal keeps its colour.
- **What does not:** `AppColors.accent`, `Text.action` and `Background.page` / `.card` are fixed colours. On such a page an app's own accent is `.accentOnPage` (`Text.action` where there is no palette), its page `.surfaceBackground`.
- **Where from:** `PagePalette.load(key:url:colorScheme:)` takes the photo `RemotePhoto` shows, through `DesignKitPhotoLoader`, works off the main thread and keeps the answer; `.cached(key:colorScheme:)` answers at once for a held photo (a state's first value); `.make(from:colorScheme:)` takes a `CGImage`.
- **A title logo** is often white and is lost on a light page: ask `palette.reads(logo)` and show the name as text when it says no.

**`AppColors.Status`** — banners, badges, notices: `info` (`.blue`), `positive` (`.green`), `negative` (`.red`), `warning` (`.orange`), `neutral` (`.gray`), each with a `…Pale` container (`AppColors.pale`) and *(8.9.0)* a `…Text` colour for its text and icons (`AppColors.readable` of the solid one: `infoText`, `positiveText`, `negativeText`, `warningText`, `neutralText`). `Text.positive`, `.negative` and `.warning` are the `…Text` colours since 8.9.0. The solid colours stay for fills, icons on a fill and charts.

**`AppColors.Border`** — `normal` (`.separator`), `opaque` (`.opaqueSeparator`), `selected` (accent), `darkModeOnly` (clear in light, white 10% in dark: a hairline around logos, avatars and images that would melt into black), `onDark` (white 10%), `onLight` (black 5%).

**Removed names** *(9.0.0; [migration-9.0.md](migration-9.0.md), `scripts/migrations/9.0.0.json`)*: the flat names of 1.x (`bgBase`, `textSecondary`, `success`, …), the levels (`Background.base`, `elevation1` to `elevation3`, `neutral1`, `neutral2`, `fill`, `SurfaceNeutral`) and `CategoryColors`. `migrate.py --to 9.0.0` moves an app's code to the roles above.

**Accent.** `AppColors.accent` is `DesignKitTheme.accent` (default `.indigo`): tints, outlines, tracks, selection. A per-app brand value, set in `App.init()`. The host app's asset-catalog `AccentColor` must be the SAME colour: it drives system chrome (active tab tint, default buttons, search cursor), and an empty AccentColor silently falls back to system blue (Tenra shipped that until 2026-08-26). Tenra: system indigo (light 0x5856D6 / dark 0x5E5CE6); Dalada: light 0x2E8B57 / dark 0x3CB371; Platina: Plasma, light 0xD6006F / dark 0xFF4FA0 (8.21.0). As text it is `Text.action`; under white text `accentFill`.

**Finance colours are the app's** *(8.21.0)*. `income`, `incomeText`, `expense` and `transfer` were Tenra's and are deprecated: Tenra defines them in its `DesignKitBridge.swift` and passes them to the components (`AmountComparisonBar(incomeColor:)`, `PayoffProgressCard(progressColor:)`, `ScheduleRow(doneColor:)`, `TrendBadge(color:)`, `TransactionRow`'s amounts). Without them the components use `Status.positive`. The cards built on them take no colour of their own (`CashFlowCard` over `AmountComparisonBar`, `ComparisonCard`, `HoldingCard` and `MetricCard` over `TrendBadge`): they draw `Status.positive` in every app, Tenra's included, the owner's choice. Expense amounts stay `Text.primary`, deliberately not red: most transactions are expenses, and red would make the whole app shout.

For archived or inactive UI use `AppColors.Status.neutral`.

**Data colours (`AppColors.Data`, 8.21.0; `CategoryColors` before).** `AppColors.Data.color(for:opacity:)` is the colour of anything with a name that has none stored (a category, a game, a place type, a letter avatar): the 14-colour palette hashed by name. `paletteIndex(for:)` is an FNV-1a hash of the UTF-8 bytes, the same on every launch and device (since 0.7.0; before that it used `String.hashValue`, which Swift seeds per process). `AppColors.Data.palette` is the 14 colours; `pickerPalette` is what a person can pick (the default of `UniversalRow(accessory: .colors)`): the 14 hash colours first, then 16 deeper and neutral shades (30 `#rrggbb` strings). The hash palette stays at 14 in its order: growing it would re-colour every name. `AppColors.Data.series` *(8.21.0; values and order 8.27.0)* is eight colours for a chart's series in a fixed order that passes the categorical checks with colour blindness too, light and dark (blue, orange, pink, yellow, cyan, green, violet, rose); `categorical(_:)` reads it and folds a ninth series into `neutral`, `sequential(_:step:of:)` steps one colour from faint to full, `neutral` is the grey of "Other" (8.27.0, docs/charts.md, "Colours for data"). Every hue of the hash, picker and map palettes is defined once (`PaletteTable`, named after the Tailwind shades they are).

**Palette (`AppColors.Palette`, 3.7.0):** deep hues for what an app draws over a map, a photo or a chart: a marker circle with a white symbol, a route or track line, a zone fill. Thirteen cases (`blue`, `indigo`, `violet`, `purple`, `pink`, `red`, `orange`, `ochre`, `green`, `emerald`, `teal`, `cyan`, `slate`), each with `.color` (SwiftUI), `.uiColor` (UIKit, MapKit, MapLibre, Core Graphics) and `.rgb`. Fixed values, the same in light and dark, so a marker image drawn once at style load looks right in both themes (a system colour such as `.systemTeal` resolves to whichever theme was on). White on each is at least 3:1, the WCAG minimum for a symbol; all but `orange` (3.6) reach 4.5. The hues are `AppColors.Data`'s family, one tone deeper where the category colour would not carry a white symbol. Which thing gets which hue stays in the app: Dalada's place types and map layers (its `MapColors`). Not for text, status or chrome: those are `AppColors.Text`, `.Status` and the accent; a map zone that means "banned" or "soon" uses `Status.negative` / `.warning`.

```swift
markerFill = AppColors.Palette.teal.uiColor        // MapLibre, Core Graphics
Circle().fill(AppColors.Palette.teal.color)         // SwiftUI
```

### Spacing (`AppSpacing`)

4pt grid system. Token names are numeric only — no semantic aliases.

| Token | Value | Use For |
|-------|-------|---------|
| `xxs` | 2 | Minimum micro spacing |
| `xs` | 4 | Icon-to-text inline gaps |
| `sm` | 8 | Small gaps |
| `md` | 12 | Default VStack/HStack spacing; every row's vertical padding and the gap from a `SectionHeader` to its card (8.6.0) |
| `lg` | 16 | Screen horizontal padding (`.screenPadding()`), card content padding (`.cardContentPadding()`), between-card spacing |
| `xl` | 20 | Between major sections |
| `xxl` | 24 | Between screen sections |
| `xxxl` | 32 | Large screen margins |

**Horizontal-inset convention:** screen-edge insets use `.screenPadding()`; card content uses `.cardContentPadding()` (both 16pt). A bare `.padding(.horizontal, AppSpacing.lg)` that remains is *intentional internal/component spacing* (chips, rows inside cards, doubled banner insets) — do not mass-migrate it.

### Corner Radius (`AppRadius`)

| Token | Value | Use For |
|-------|-------|---------|
| `xs` | 4 | Badges, indicators |
| `md` / `card` / `button` | 12 | Standard cards and buttons |
| `lg` | 16 | Large cards |
| `xl` | 20 | Pills, filter chips, `.cardStyle()` default |
| `soft` | 12 | A skeleton shape whose component has no corner of its own (1.10.0) |

For full circles use `.infinity` inline (rare — only avatars/icon backgrounds use it). For values between tokens (8pt chips, 6pt compact corners) inline the numeric literal — no token.

### Icon Sizes (`AppIconSize`)

Two scales, named like `AppSpacing` (1.13.0): **glyphs** stand on their own, **tiles** carry
their own backing (a circle or rounded square, an avatar, a coin). A tile starts at 44 pt:
below it the backing leaves the symbol no room for `Icon`'s padding, so 40 pt is a glyph
(2.0.0).

**The rule (7.0.0, the owner's):** every icon is an `Icon`, and its size says what it is
(`IconKind`). Under 44 pt a **glyph**: the symbol at its size, edge to edge, no plate, growing
with the text size (`scalesWithText: false` for a symbol in a control of a fixed size). From
44 pt a **tile**: the symbol on a plate (the style's colour, else `SurfaceStyle.glass.container`, or its
glass) with room around it, 20 % of the side to 63 pt and 25 % from 64 pt; it keeps its size. A
logo fills its shape at any size. A style's `backgroundColor` and glass apply to tiles only.
Under `SurfaceStyle.fill` *(8.12.0)* the neutral plate is the surface's (`surface.container`, a
step darker than a grey card) and a glass plate is that fill, with no glass.

| Glyph | Value | Use For |
|-------|-------|---------|
| `xs` | 12 | A glyph at caption size |
| `sm` | 16 | Inline icons in text |
| `md` | 20 | Toolbar, settings rows |
| `lg` | 24 | Emphasized list icons, form-row leading icons |
| `xl` | 32 | Large glyphs, bank logos in rows |
| `xxl` | 40 | An avatar, a logo in a row (`Tile.xs` before 2.0) |

| Tile (`AppIconSize.Tile`) | Value | Use For |
|-------|-------|---------|
| `sm` | 44 | The smallest tile: the icon of a content row (`Icon`'s default) |
| `md` | 48 | Empty-state icons |
| `lg` | 52 | Category coins in rows |
| `xl` | 64 | Category coins in grids, profile avatars |
| `xxl` | 72 | A ring around an `xl` tile (8 pt stroke) |
| `xxxl` | 80 | Hero icons, large action buttons (voice input) |

2.0.0: `Tile.xs` (40) became `AppIconSize.xxl` (the old name is gone since 3.0.0). The names
deprecated in 1.13.0 are gone: `avatar` (40, now `xxl`), the old `xxl` (44, `Tile.sm`) and `xxxl` (48, `Tile.md`),
`categoryIcon` (`Tile.lg`), `mega` (`Tile.xl`), `budgetRing` (`Tile.xxl`), `ultra`
(`Tile.xxxl`).

### Container Sizes

There is no `AppSize` enum. Component-local sizes (cursor height/width, voice button diameter, CSV preview heights, etc.) live as numeric literals at use-site or as `private` constants in the component file. This is deliberate — global tokens are for 3+ shared use sites; everything else is local.

### Layout (`AppLayout`) *(8.13.0)*

How wide a screen's content runs on a large screen: an iPad, a Mac window. A phone is narrower
than all of them, so its screens look as before.

| Token | Value | Use |
|---|---|---|
| `AppLayout.readableWidth` | 720 pt | The widest a column of cards, rows and text runs, its margins included (`.readableWidth()`); it grows with the text size |
| `AppLayout.wideWidth` | 1120 pt | The column of a grid of cards (`.readableWidth(AppLayout.wideWidth)`): three cards side by side, never more |
| `AppLayout.cardMinWidth` | 320 pt | The narrowest a card gets in a grid of cards: one in a row on a phone, two or three on an iPad |
| `AppLayout.cardColumns(minimum:spacing:)` | `[GridItem]` | The adaptive columns of a `LazyVGrid` of cards, `AppSpacing.lg` apart |
| `AppLayout.sideColumnWidth` *(8.15.0)* | 340 pt | The side column beside a screen's main column (`AdaptiveColumns`); it grows with the text size |
| `AppLayout.mainColumnMinWidth` *(8.15.0)* | 400 pt | The narrowest the main column gets with a side column beside it; with the 24 pt gap the two need 764 pt, more at a larger text size |

The view pattern is in §4, "Large screens: iPad and Mac".

### Typography (`AppTypography`)

All use Inter variable font with Dynamic Type scaling:

| Token | Size | Weight | Use For |
|-------|------|--------|---------|
| `display` *(4.2.0)* | 72 | semibold | The one number a screen is about, in a hero (`ScoreGaugeCard(style: .hero)`). Not for titles |
| `h1` | 34 | bold | Screen titles |
| `h2` | 28 | semibold | Detail view balances |
| `h3` | 24 | semibold | Section titles (Insights) |
| `h4` | 20 | semibold | Card headers, `EmptyState` titles |
| `bodyEmphasis` | 18 | semibold | Row names, button labels, section subheaders |
| `body` | 18 | regular | Default text |
| `bodySmall` | 16 | regular | Secondary text, subtitles |
| `caption` | 14 | regular | Timestamps, metadata, section headers |
| `caption2` | 12 | regular | Non-critical decorative text only |

For dynamic-size amount inputs use `Font.custom(AppTypography.fontFamily, …)` directly — that's the one place the family name is exposed.

**Numbers (1.8.0; proportional since 3.4.0).** `AppTypography.numbers(_:)` is the font of amounts and other figures: `FormattedAmountText`, `AmountDigitDisplay` (the amount input), `TrendBadge` percentages, `ChartSelectionBanner` readouts and the chart legend and pill amounts go through it, so figures are styled in one place: `Text(count, format: .number).font(AppTypography.numbers(AppTypography.h3))`. It returns the style as it is, with Inter's proportional figures. From 1.8.0 to 3.3.0 it added tabular figures (`.monospacedDigit()`, every digit equally wide), and amounts read as a monospaced font; the owner asked for them as before. A counter that must keep its width while it changes uses `.monospacedDigit()` itself, as `StatTile`, `CalculationCard`, `AvatarGroup` and `UniversalRow`'s stepper do.

**Larger type on a large screen (9.4.0).** The sizes above are a phone's. `.largeScreenTypeSize()`, once on the app's `TabView`, adds a step of Dynamic Type on a page regular in both directions (an iPad), on top of the person's own setting; every style grows with it, as do sheets and pushed screens below it. A phone, an iPhone in landscape, a narrow split and Slide Over keep the person's size. `LargeScreenTypeSize.padSteps` is the default; the modifier takes another. On a Mac running the iPad app (which draws it at 77 %) the steps do not reach the text, so the styles grow by `DesignKitTheme.macTextScale` instead (9.14.0; `1` by default, `1.25` gives a body of about 17 pt on the Mac's screen), set once in `App.init()`. Fixed sizes (icons, heroes, spacing) do not grow.

**Accessibility text sizes (AX1–AX5).** Side-by-side layouts stack when `dynamicTypeSize.isAccessibilitySize` (Apple's HIG rule): a row of columns or a "title …… value" row does not truncate values or break words mid-word, it puts them one under another. Standard sizes keep the side-by-side layout untouched — branch on `isAccessibilitySize`, don't rework the regular layout. Since 1.3.0: `ComparisonCard` (before, now, change), `TotalsCard` (one total per line), `AmountRow`'s info style (the amount under the title), a menu row (`UniversalRow(accessory: .menu)`, the value under the title); since 1.5.1 `AmountRow`'s list style (a detail's amount under its text; spent, "/ limit" and the share on three lines); since 3.6.0 `MetaLine` (the facts one under another, without dots). Snapshot tests check AX2 (`largeText`).

### Animations (`AppAnimation`)

**Springs by purpose (2.2.0)** — pick one by what the motion says; the rules, budgets, symbol
motion, transitions and effects are in [motion.md](motion.md):

| Token | Feels | Use For |
|-------|-------|---------|
| `snappy` | 0.25 s, no bounce | The answer to a touch: toggle, selection, chip, press |
| `smooth` | 0.35 s, no overshoot | Content that changes or moves |
| `bouncy` | 0.4 s, small overshoot | A playful confirmation: added, liked, done |
| `expressive` | 0.55 s, bounce 0.3 | A moment that matters (rare) |

`MotionBudget` holds the timing budgets (feedback 0.25 s, entrance 0.35 s, stagger 0.04 s ≤ 0.3 s);
`.designKitMotion(false)` stills DesignKit's motion below a view.

**2.6.0** adds surfaces and moments: `.holographic()` (a foil that follows the finger),
`.transition(.dissolve)` (a delete that breaks into dust), `ScrambleText` (a result that decodes
itself) and `.spotlight` (a coach mark round one view). All in [motion.md](motion.md).

**2.5.0** holds backgrounds still: `AuroraBackground(_ spots:)` (weighted pools of colour in
one still mesh; replaces `GradientOrbsBackground`), `.accentGlow` drawn as an aurora band by
default (`style: .soft` keeps the blurred circle), and `.grain()`. Why still: under Liquid
Glass a moving background makes the glass redraw each frame ([motion.md](motion.md)).

**2.4.0** makes the voice visible: `VoiceWave` (ribbons or an orb, listening or thinking) and
`EdgeGlow(level:)` (a Metal edge light that replaces `SiriGlow` and `SiriWave`), a comet
`.borderBeam` along the border, and `.thinkingShimmer` for text while the app works. All in
[motion.md](motion.md).

**2.3.0** adds motion for data and moments, all in [motion.md](motion.md): `LiveAmountText`
(roll-up and change flash), `.chartDrawIn` (built into `LineChart` and `HeroSparkline`;
`BarChart`'s bars rise from zero since 8.3.0), `.completionMoment` and `ProgressRing(celebratesCompletion:)`,
`SkeletonReveal` / `.skeletonReveal`, `HapticCue`, `.scrollHero`, the onboarding parallax,
`GlassActionMenu` (Liquid Glass morph) and the Metal `.ripple`. SF Symbol heroes draw in a
gradient of their tint.

The 1.x tokens, still used by the components that have them:

| Token | Type | Use For |
|-------|------|---------|
| `contentSpring` | response:0.3 damping:0.7 | Content transitions, toggles, validation errors |
| `gentleSpring` | response:0.4 damping:0.8 | Smooth value animations, amounts, empty↔loaded |
| `heroSpring` | response:0.6 damping:0.7 | Hero icon entrance (slower, dramatic) |
| `facepileSpring` | response:0.4 damping:0.7 | Staggered facepile icon pop-in |
| `progressBarSpring` | response:0.55 damping:0.72 | Animated bar width changes |
| `contentRevealAnimation` | easeOut(0.35) | Section fade-in during initialization |
| `fast` | 0.1s | Button press (raw `Double`) |
| `standard` | 0.25s | State changes (raw `Double`) |
| `slow` | 0.35s | Modals (raw `Double`) |
| `chartAppearAnimation` | spring(0.55, 0.82), reduce-motion aware | Chart entrance |
| `chartUpdateAnimation` | spring(0.5, 0.85), reduce-motion aware | Chart data updates |
| `chartBannerFade` | easeInOut(0.15), reduce-motion aware | Chart selection banner appear/disappear |

**Magic numbers:** `facepileHiddenScale` (0.5), `facepileStagger` (0.06s per icon), `chartHiddenScale` (0.94), `chartAppearDelay` (0.05s).

**Reduce-motion-aware:** `fastAnimation` (replaces `easeInOut(fast)`), `adaptiveSpring` (overshoot spring used by `BounceButtonStyle`). Check `isReduceMotionEnabled` flag directly when rolling your own.

**Component-local animation constants** live as `private enum` inside the component file (precedent: `BannerAnimation` in `MessageBanner.swift`, `PackedCircleMetrics` in `PackedCircleIcons.swift`). Don't pull single-component tunables back into `AppAnimation`.

**`BounceButtonStyle`:** `scaleEffect(0.96)` + `brightness(-0.05)` on press. Apply via `.buttonStyle(.bounce)`.

---

## 2. View Modifiers

### Layout Modifiers (`AppModifiers`)

| Modifier | Effect | When to Use |
|----------|--------|-------------|
| `.cardStyle(radius:)` | Liquid Glass card background, or under `SurfaceStyle.fill` *(8.12.0)* the opaque grey `Background.card` in the same shape. Default radius: `AppRadius.xl` (20pt). Since 3.0.0 the glass is drawn behind the content, so the content keeps its exact colours (applied to the content, the glass blended its layers into each other) | **Display cards only.** Account/Loan/Health hero cards, list cards, detail-view cards — anything without interactive `Picker(.menu)` / `Menu` inside |
| `.formCardStyle(radius:)` | `.ultraThinMaterial` card background on every iOS. Same shape/padding contract as `cardStyle`. | A Material card for a host that wants one. `FormSection` used it up to 7.x, for fear that iOS 26's `glassEffect` would become the morph source of a menu inside it and collapse a one-row section into the popover; 8.0.0's probe on a device showed menus in glass cards work, and `FormSection` is glass (`cardStyle`) |
| `.filterChipStyle(isSelected:)` | Glass chip styling with accent tint when selected (the picture's accent under `.pagePalette(_:)`, 9.23.0); under `SurfaceStyle.fill` *(8.12.0)* a `Background.container` capsule, the accent's pale tint when selected. Animated selection transition | Filter buttons, `UniversalFilterButton` |
| `.screenPadding()` | `.padding(.horizontal, AppSpacing.lg)` (16pt) | Screen-level horizontal insets |
| `.readableWidth(_:)` *(8.13.0)* | A centred column no wider than `AppLayout.readableWidth` (720 pt, the margins included), scaled with the text size like the system's readable width; nothing on a phone, which is narrower | The content of every scroll view of an app that runs on an iPad or a Mac, after `.screenPadding()`; `AppLayout.wideWidth` for a grid of cards (§4, "Large screens") |
| `.cardContentPadding()` | `.padding(AppSpacing.lg)` (16pt) | Internal card content padding — canonical, matches §10 |
| `.futureTransactionStyle(isFuture:)` | `.opacity(0.55)` when future | Planned/future transaction rows |
| `.chartAppear(delay:)` | Scale(0.94→1.0) + opacity entrance from bottom | Outermost chart container, scrollable list cards |
| `.staggeredEntrance(delay:)` | Scale(0.5→1.0) + opacity pop-in with spring | Facepile icons, overlapping avatar stacks |
| `.softScrollEdges()` *(5.4.0)* | The soft scroll edge effect, top and bottom, on iOS 27 in an Xcode 27 build; nothing on iOS 26 or in an Xcode 26 build | Every `NavigationStack`, a sheet's included (DesignKit's sheets carry it); a scroll view that names its own style keeps it |
| `.contentReveal(isReady:delay:)` | Opacity fade-in when ready | Staggered section reveals during initialization |
| `.borderBeam(isActive:colors:cornerRadius:lineWidth:duration:beams:)` | A comet of light running along the border itself (2.4.0): one speed and length on every side, a bright head (5.2.0: no bloom), a fading tail, a faint spill on the edge; one or two comets. `TimelineView`-driven; ticks only while `isActive == true`. Off under Reduce Motion and `.designKitMotion(false)` | Highlighting cards during transient active states (voice recognition preview, focus, processing). Match `cornerRadius` to the underlying card |

**`.fadeTruncation(fadeLength:)`** *(1.7.0)*: one line that fades out over 24 pt at its trailing edge instead of ending in "…", only when it does not fit. For names in carousels and tiles. RTL-aware.

### Buttons (`DSButton`, `.dsButton`) *(2.0.0)*

**One button.** `DSButton` (§3, Input components) is the button of the design system: a title
with an icon before, after or above it (or the icon alone), appearance × role × size, a shape,
full width, a loading state, haptics. `.dsButton(_:role:size:disabled:)` is its style, for a
`Button` whose label is built by hand (two lines, an amount). Before 2.0 the style was
`.appButton` with the shorthands `.primaryButton()` / `.secondaryButton()`, and loading,
deleting the selection and the detail-screen tiles were separate views (`LoadingButtonLabel`,
`BulkDeleteButton`, `EntityActionButton`); all were deprecated in favour of these two and
removed in 3.0.0.

| Call | Visual | Usage |
|------|--------|-------|
| `DSButton(_:systemImage:iconPlacement:appearance:role:size:shape:fullWidth:isLoading:isDisabled:action:)` | appearance `.primary` (`.glassProminent`) / `.secondary` (`.glass`) / `.flat` (`.borderless` in a glass button's room, 9.26.0) × role `.normal` (accent; none on secondary) / `.destructive` (`Status.negative`) / `.neutral` (`Text.primary`) × size `.large` / `.medium` / `.small` (control sizes); icon `.leading` / `.trailing` / `.top` (a tile) / `.only`; shape `.automatic` / `.capsule` / `.roundedRectangle` | Every button |
| `.dsButton(_:role:size:disabled:)` | the same styles | A `Button` with a label of its own |
| `.buttonStyle(.bounce)` | Scale 0.96 and a slight darkening on press | Not a button look: a tappable **card or row** (Tenra's account cards, transaction rows, Finances tiles) |

| Before 2.0 | 2.0 |
|---|---|
| `Button { } label: { Text("Save").frame(maxWidth: .infinity) }.primaryButton()` | `DSButton("Save", fullWidth: true) { }` |
| `.secondaryButton()` | `.dsButton(.secondary)` or `DSButton(…, appearance: .secondary)` |
| `.appButton(a, role: r, size: s, disabled: d)` | `.dsButton(a, role: r, size: s, disabled: d)` |
| `LoadingButtonLabel("Save", isLoading: saving)` in a label + `disabled: saving` | `DSButton("Save", isLoading: saving) { }` |
| `BulkDeleteButton(count: n) { }` | `DSButton(String(format: String(localized: "bulk.deleteCount"), n), role: .destructive, shape: .capsule, fullWidth: true) { }` with the screen's own padding |
| `EntityActionButton(title: "Edit", systemImage: "pencil") { }` | `DSButton("Edit", systemImage: "pencil", iconPlacement: .top) { }` |

**The three appearances take the same room** *(9.26.0)*: at one size a `.flat` button is as wide and
as high as a `.primary` or a `.secondary` one, whatever its icon, shape, state or text size, so
buttons in a row or a column line up. Its label is therefore inset from its own frame (20 pt at
the sides and 15 above and below when large, 12 and 7 medium, 10 and 5 small, more at the sides
at the accessibility text sizes): under a text or at a card's edge it starts a little inside. *(9.28.2)* In a `SectionHeader`'s action and
in `DateRangePickerSheet`'s month arrows the label stands at the trailing side of the button's room, so
it ends at the edge, as the text and the card under it do; the room and what takes a tap are the same.

The role is applied by the style, never overridden by a tint: `DSButton(role: .destructive)` is
red in every appearance. (Before 1.7.0 `.primaryButton()` forced the accent tint over a
destructive role.)

**Group adjacent glass elements in `GlassEffectContainer`** (glass can't sample other glass → inconsistent rendering otherwise). Use it for rows of `.glass`/`.glassProminent` buttons or clusters of `.glassEffect()` views; set its `spacing:` to match the stack spacing. Used ungated in app code (app target = iOS 26). Precedents: `EntityDetailScaffold` action bar, `DateButtons`, `ChartZoomControls`. Leaf components that still support pre-iOS-26 (`CategoryChip`) gate glass with `#available(iOS 26)` + `.ultraThinMaterial` fallback. `SegmentedPicker` is the system control alone since 2.0.0: an interactive glass layer over it took the touch, so a quick tap did not move the selection.

---

## 3. Shared Components

### Container Components

#### `EditSheetContainer`
**Purpose:** Universal modal edit-sheet shell.

```swift
EditSheetContainer(
    title: String,
    saveTitle: String? = nil,    // 3.0.0: VoiceOver's name for the checkmark ("Publish"); Save
    isSaveDisabled: Bool,
    isSaving: Bool = false,      // 3.0.0: a spinner for Save, Cancel disabled
    hasChanges: Bool = false,    // 9.29.0: a swipe down does not close it, the cross does
    wrapInForm: Bool = true,     // false for hero-style edit views
    onSave: { },
    onCancel: { }
) {
    // Content
}
```

| Mode | `wrapInForm` | Content Structure | Used By |
|------|-------------|-------------------|---------|
| Card form | `false` | `ScrollView` → `VStack` → optional `EditableHero` + `FormSection` cards | every form in both apps: Tenra's entity edit and action sheets, Dalada's forms (§4) |
| System form | `true` (the default) | `Form` → `Section` groups | no screen in either app; for a host that wants the system look (§8) |

#### `.holdsUnsavedChanges` *(9.32.0)* and `.backSwipeFromEdge` *(9.29.0)*
**Purpose:** A screen that does not close, and lose what was typed, by a missed swipe.

```swift
form
    .holdsUnsavedChanges(baseline.isChanged(fields))
    .backSwipeFromEdge()                       // something in it is dragged sideways
    .onAppear { fill(); baseline.set(fields) } // FormBaseline<Fields>
```

- **`.holdsUnsavedChanges(_:)`**: while `hasChanges` is true a sheet stays under a swipe down, and
  a pushed screen goes back by a swipe from its edge, not from its middle. The cross, the back button
  and `dismiss()` close at once, with no question. With nothing changed the screen closes by any
  gesture. `EditSheetContainer(hasChanges:)` has it inside, as does `AmountEntrySheet` (a typed
  amount or note). It replaces `.confirmsUnsavedChanges` (deprecated).
- **`.backSwipeFromEdge()`**: since iOS 26 a swipe to the right from anywhere on a pushed screen
  goes back, so a miss beside a slider, a carousel or a chart closes it. This leaves the edge and
  the back button.
- **`FormBaseline`**: what the form held when it opened. Call `set` once the form has filled itself
  in (`setIfNeeded` when the form pushes a screen and its `onAppear` comes again), and `set` again
  after a value the app itself fills in later.
- **No zoom into a form**: a screen opened by `.zoomDestination` closes by a swipe from anywhere,
  which nothing can hold. A zoom opens a screen to look at.
- **Always a visible way out**: a sheet has its ✕, a pushed screen its back button.
- How it works: a sheet holds with `interactiveDismissDisabled`; the swipe from the middle is UIKit's
  `interactiveContentPopGestureRecognizer`, held while the screen shows (`ClosingGate`).

#### `FormSection`
**Purpose:** A titled group of rows on a Liquid Glass card: every form, settings list and short
list of both apps *(8.0.0: one look, as in Tenra's Finances and Insights)*. Under
`SurfaceStyle.fill` *(8.12.0)* the card is the grey fill, as every `cardStyle()` card.

```swift
FormSection(header: "Payment", footer: "Charged on the 17th of every month") {
    UniversalRow("Repeat", icon: "repeat", accessory: .menu($period, options: periods))
    UniversalRow("Reminder", icon: "bell", hint: "A day before", accessory: .toggle($remind))
    UniversalRow("Bank", icon: "building.columns", accessory: .textField($bank, placeholder: "Bank name"))
}
```

- The card is `cardStyle()` (Liquid Glass behind the rows, or the grey of `SurfaceStyle.fill`,
  8.12.0) and pads its rows `lg` at the sides;
  the rows pad themselves only vertically (`UniversalRow`'s `.standard`, 12 pt: a row is 48 pt
  with its 24 pt icon, §10; 16 pt and 56 pt in 8.0.0 to 8.5.0). The header stands 12 pt above the
  card, the footer 12 pt under it (8.6.0; the header stood 8 pt above it before).
- **A section that opens and closes** *(8.25.0)*: `FormSection(header:footer:isExpanded:)`, an
  "Advanced" group, settings few people change. The title is the button, with a chevron after it
  (`ExpandableSection`'s line); closed, only the title shows, open, the card and the footer rise
  in under it.
- **No `Divider()` between rows** *(8.0.0)*: the section draws a `RowDivider` between each two
  rows, under the upper row's text (after its icon) and 16 pt short of the card's trailing edge,
  as in a list of transactions. `UniversalRow` says where its text starts; a custom row with
  something before its text says it with `.rowDividerInset(_:)`; an explicit `RowDivider()` in
  the content takes the place of the automatic one.
- A row that scrolls under the card's edges (chips, a strip of photos) takes the card's whole
  width with `.fullWidthRow()` and keeps itself off the edge with its own inset
  (`ChipPicker(inset: AppSpacing.lg)` does it on its own; a `VStack` of pickers or a strip with
  `.contentMargins(.horizontal, AppSpacing.lg, for: .scrollContent)` says it). Its divider starts
  at the card's padding, as under any row.
- The header is `SectionHeader(.default)`, bold in sentence case; an empty `header` is left out
  *(5.0.0)*. The footer is a caption under the card.
- A menu inside the glass card is safe: the owner's check on a device (8.0.0's probe) found no
  popover collapsing into a one-row section, the reason the card was Material up to 7.x.
- `style:` is removed *(8.0.0)*: `.card` (Material, the caller's dividers) and `.glass` (5.0.0,
  rows spaced `sm` with no dividers; `ListCard` in 4.14.0) are both this card
  ([migration-8.0.md](migration-8.0.md)).

#### `CardList` *(8.0.0)*
**Purpose:** the things a person keeps (accounts, deposits, loans, debts, goals, categories,
subscriptions; trips, places, gear) with one set of actions on every list: a tap opens, a long
press shows the item's menu (Edit, Delete with a confirmation), and the toolbar selects several to
delete, changes the order by dragging and adds. No swipe actions.

```swift
@State private var mode: CardListMode = .browsing
@State private var selection: Set<Account.ID> = []

ScrollView {
    CardList(accounts, layout: .cards, mode: mode, selection: $selection, onMove: moveAccounts) { account in
        NavigationLink(value: account) { AccountCardContent(account) }
            .contextMenu { editButton(account); deleteButton(account) }
    }
    .screenPadding()
}
.cardListToolbar(mode: $mode, selection: $selection, allIDs: accounts.map(\.id),
                 addLabel: "New account", onAdd: addAccount, onDeleteSelected: confirmDelete)
```

| Layout | Look | Use for |
|---|---|---|
| `.cards` (default) | a glass card per item, its content padded `lg` on every side, `md` between cards | accounts, deposits, debts, categories |
| `.section` | every item a row in one glass card, a `RowDivider` under each row's text | subcategories, a short list of options |
| `.stack` | items that are cards already (`PayoffProgressCard`, `TargetProgressCard`, `RecurringPaymentCard`), spaced `md`; the circle and the handle of the modes beside the card | loans, goals, subscriptions |
| `.grid` *(8.15.0)* | a glass card per item as `.cards`, side by side in `AppLayout.cardColumns()` (`md` apart) where the width holds two or more: an iPad or a Mac window under `.readableWidth(AppLayout.wideWidth)`; one in a row on a phone | games, trips, accounts on a large screen |

| Mode | What the item shows | A tap |
|---|---|---|
| `.browsing` | the item as the app draws it | the app's (`NavigationLink`, context menu) |
| `.selecting` | a `SelectionIndicator` before it (the divider moves past it) | picks the item or leaves it |
| `.reordering` | a handle (`line.3.horizontal`) after it | none: a long press lifts it, moving it over another puts it there (a tick on each step); on iOS 27 the system's reordering *(9.3.0)*: its own lift, a gap that follows the finger, scrolling at the edges, one move on the drop; VoiceOver: "Move up", "Move down" |

- `onMove` is `List`'s `(IndexSet, Int)`; `nil` for a list whose order is fixed (a sorted
  list: `cardListToolbar(canReorder: false)`).
- `onOpen` *(8.5.0)*: opens an item from a tap anywhere on its card or row while browsing (a
  plain `Button` around the padded content). Without it the item's own button or link takes the
  taps, and in `.cards` its `lg` padding takes none; with it the app's content has no button of
  its own (its context menu stays on it). The `.cards` padding is inside the tap target while
  selecting and reordering too.
- `cardListToolbar(mode:selection:allIDs:canReorder:addLabel:onAdd:onDeleteSelected:)`:
  browsing shows select (`checkmark.circle`), reorder (`arrow.up.arrow.down`, two items or more)
  and a fixed space before `+` (`.dsButton()`); selecting shows Select All / Deselect All and
  Done, and "Delete N" (`DSButton(role: .destructive)`) under the list while something is picked;
  reordering shows a checkmark. `onDeleteSelected` runs on "Delete N": the app confirms and
  deletes. The strings are `bulk.*` (docs/localization-keys.md).
- A `LazyVStack`, not a `List`: the cards stay the app's surfaces (Liquid Glass, or the grey of
  `SurfaceStyle.fill`) like the rest of the app, and a
  200-item list scrolls on the probe's device check. `.section`'s rows lie in a lazy stack too
  *(8.23.0)*, inside its one card, and the items' ids are listed once, only while reordering. What
  an item is, what opening it shows and what deleting does stay in the app.
- Skeleton: `CardListSkeleton(layout:count:)`, grey rows of an icon, a title and a value in the
  layout's cards.

#### `EditableHero` *(1.10.0)*
The top of an edit sheet: a glass hero icon (entrance spring) that opens `IconPicker`, the name typed in place (`AnimatedTitleInput`), and with `.amountAndCurrency` an amount (`AmountInput`, 48 pt) and a currency chip that pushes `CurrencyList` (so put the hero in a `NavigationStack`). `iconTint` draws a symbol in that colour on glass (a category); `.symbolsOnly` hides the logos tab. Tenra: `EditableHeroSection` (its `HeroConfig` presets, the category hex colour) is an adapter.

```swift
EditableHero(icon: $icon, title: $name, titlePlaceholder: "Account name",
             amount: $balance, currency: $currency, options: .amountAndCurrency)
```

#### `HeroSection`
**Purpose:** Read-only icon + title (+ optional amount / subtitle / progress) hero for entity-**detail** screens and simple icon+title contexts (`InsightDetailView`, `InsightDeepDiveView`, `TransactionAddModal`). For edit flows with bindings use `EditableHero` instead.

- ⚠️ **`icon: nil` renders a placeholder container** (intentional). To omit the icon block entirely (e.g. the icon lives elsewhere, like a `OrbChart` centre), pass **`showsIcon: false`** — not `icon: nil`.
- **`primaryAmount` / `primaryCurrency`** — built-in amount slot (h3). Prefer it over a sibling `FormattedAmountText`. **`primaryAmountColor`** overrides its colour (default `AppColors.Text.secondary`).

---

### Row Components

#### `UniversalRow`
**The one row of every form card and settings list (7.0.0).** `UniversalRow(_:icon:value:hint:
role:config:accessory:)` takes what the row carries and lays it out, pads it and draws its icon
(a glyph in the accent, 24 pt in every row), so every row of a card lines up:

```swift
FormSection {
    UniversalRow("Quiet hours", icon: "moon.fill", hint: "No notifications at night", accessory: .toggle($quiet))
    UniversalRow("Language", icon: "globe", value: "English", accessory: .navigation { LanguageScreen() })
    UniversalRow("Repeat", icon: "repeat", accessory: .menu($period, options: periods))
    UniversalRow("Delete all data", icon: "trash", role: .destructive, accessory: .action { delete() })
}
```

| `accessory:` | What the row is | Replaced (removed in 7.0.0) |
|---|---|---|
| `.none` (default) | the title, `value` in grey on the trailing edge | |
| `.info(_:)`, `.amount(_:currency:prefix:)` | a detail: the title as the grey label, the value emphasised (`config: .info` in a padded container) | `InfoRow` |
| `.toggle(_:)` | a switch; VoiceOver focuses it | `ToggleSettingsRow` |
| `.navigation { … }` | a screen to open: `value` before the chevron (the row's own in a card, the list's in a `List`) | `NavigationSettingsRow` |
| `.action(_:)` | the row is the button; `role: .destructive` turns it red | `ActionSettingsRow` |
| `.checkmark(isSelected:action:)` | a choice: the circle of every option, filled for the chosen one; h4 medium title | `CheckmarkRow` |
| `.menu(_:options:)` | a few options in a menu; under the title at accessibility sizes | `MenuPickerRow` |
| `.picker(_:options:)` | many options on a pushed list with checks, a search field past 12 | `NavigationPickerRow` |
| `.date(_:components:from:through:)` | the system's compact date picker | `DatePickerRow` |
| `.stepper(_:in:step:format:)` | − / + and the formatted value | `StepperRow` |
| `.slider(_:in:step:valueText:)` | the value on the title's line, the slider under it, the hint under the slider | `SliderRow` |
| `.colors(_:palette:)` | the palette's swatches under the title | `ColorPickerRow` |
| `.textField(_:placeholder:keyboard:)` *(8.0.0)* | a value typed on the trailing edge (a bank's name, a rate): an inline `FormTextField`, VoiceOver names it by the title | `UniversalRow { title } trailing: { FormTextField(style: .inline) }` |
| no accessory, `titleColor: AppColors.accent` | the label of a `PhotosPicker`, a `ShareLink` (the init is `nonisolated`) | `ActionRowLabel` |

`config:` is `.standard` (a `FormSection` or `CardList` card, the default; 8.6.0: 12 pt above and
below, none at the sides, a 48 pt row; its `.navigation` and `.picker` rows draw their own
chevron, again since 8.5.0), `.settings` (a `List`, `isListRow`, which pads
the row and draws a navigation chevron) or `.info` (a detail inside a padded container). A
disabled row (`.disabled(true)`) greys its title and icon. `UniversalRow(_:leadingIcon:…)` takes
any icon (a logo, a coloured tile). The twelve rows it replaced are gone in 7.0.0
([migration-7.0.md](migration-7.0.md)). Skeletons: `UniversalRowSkeleton(config:iconStyle:trailing:)`
and its presets, `.slider(showsHint:config:)`, `.info(showsIcon:)`, `.colors(swatches:)`.

The generic form below stays for a row none of the accessories is: its own content and trailing
views.

```swift
// Preferred — title is auto-styled (AppTypography.body + textPrimary).
// Use this form whenever the leading content is a plain string label.
UniversalRow(
    leadingIcon: .sfSymbol("star", color: .blue, size: .lg),
    title: "Label"
) {
    Text("Value").font(AppTypography.bodySmall)
}

// Full form — only when the leading content is NOT a plain string
// (e.g. a two-line VStack, a custom HStack, etc.).
UniversalRow(
    config: .standard,
    leadingIcon: .sfSymbol("star", color: .blue, size: .lg)
) {
    VStack(alignment: .leading) {
        Text("Loan name").font(AppTypography.body)
        Text("Bank").font(AppTypography.caption).foregroundStyle(.secondary)
    }
} trailing: {
    Text("Value").font(AppTypography.bodySmall)
}
```

**Rule:** do NOT manually apply `.font(AppTypography.body).foregroundStyle(AppColors.Text.primary)` to the title `Text` — use the `title:` initializer instead. Keeps form styling consistent.

**Configurations:**

| Preset | V-Padding | H-Padding | Context |
|--------|-----------|-----------|---------|
| `.standard` | 12 | 0 | Form rows in `FormSection` and `CardList` (8.6.0: 48 pt with a 24 pt icon; 16 × 0 in 8.0.0, 12 × 16 before) |
| `.settings` | 4 | 0 | Settings list rows |
| `.selectable` | 12 | 16 | Checkmark selection lists |
| `.sheetList` | 12 | 16 | Modal selection sheets |
| `.info` | 12 | 0 | Read-only label+value (container owns H-padding; 8 before 8.6.0) |

**Rows built on it** before 7.0.0 (`ToggleSettingsRow`, `ActionSettingsRow`,
`NavigationSettingsRow`, `MenuPickerRow`, `NavigationPickerRow`, `DatePickerRow`, `StepperRow`,
`CheckmarkRow`, `InfoRow`, `ActionRowLabel`, `SliderRow`, `ColorPickerRow`) are its accessories
now, in the table above.

**IconConfig factories:**

```swift
.sfSymbol("star", color: .blue, size: .lg)   // SF Symbol with color
.brandService("netflix", size: .xl)          // Brand service icon
.custom(source: iconSource, style: style)    // Custom IconSource + IconStyle
.auto(source: iconSource, size: .xl)         // Picks style by source (sfSymbol→categoryIcon, brandService→serviceLogo)
```

**Interaction modifiers:**

```swift
row.navigationRow { DetailView() }           // NavigationLink wrapper
row.actionRow(role: .destructive) { delete() } // Button wrapper
row.selectableRow(isSelected: true) { select() } // Tap gesture wrapper
```

#### Row token contract

Every row in `Views/Components/Rows/` follows these token rules. New rows MUST conform; deviations are bugs unless explicitly justified inline.

| Slot | Token | Notes |
|------|-------|-------|
| **Leading icon — content rows** | `AppIconSize.Tile.sm` (44); a limit row keeps the ring's `Tile.lg` (52) slot with or without a limit | AmountRow, LimitProgressCard |
| **Leading icon — form and settings rows** | `AppIconSize.lg` (24), a glyph | `UniversalRow(icon:)` in a card and in a `List` alike (7.0.0; settings rows had 20 before) |
| **HStack spacing (icon ↔ content)** | `AppSpacing.md` (12) | All rows |
| **Inner VStack (title ↔ subtitle)** | `AppSpacing.xs` (4) | Never `xxs` |
| **Title — management lists** | `AppTypography.h4` (20 semibold) | AmountRow `.list` (larger touch lists) |
| **Title — detail / breakdown rows** | `AppTypography.body` (18) or `bodyEmphasis` (18 semibold) | Insights detail rows. Use the `bodyEmphasis` **token** — never `body` + `.fontWeight(.semibold)` |
| **Subtitle / secondary line** | `AppTypography.bodySmall` (16) / `AppColors.Text.secondary` | One token for all secondary subtitles |
| **Trailing amount** | `FormattedAmountText` (default body/semibold) | Never hand-format money |
| **Horizontal inset** | per-row `.screenPadding()` | Rows declare `hPad 0` (UniversalRow `.info`) and own their inset at the call site, so the full width — incl. padding — is tappable inside `NavigationLink`. Lists do NOT wrap the whole `VStack` (would double-pad self-padding `SectionHeader(.large)`) |
| **Navigation chevron (outside `List`)** | `DisclosureChevron` | `chevron.forward` (RTL-aware) + tertiary. Never hand-roll `chevron.right` |

**Shared row sub-components:** `AmountPercentage` (amount + %), `SpentBudgetText` (spent / budget), `DisclosureChevron`, `NetAmountRow`, `LimitProgressCard`. Reuse before building a new row.

#### `NetAmountRow` *(1.1.0)*
A label with a net amount (destructive when negative) and "+inflow −outflow" under it, or one amount (`singleValue`, `singleColor`) with no second line. Vertical padding of the `.info` preset (12; 8 from 1.4.0 to 8.5.0); in a card, a `RowDivider` between rows (§10). Tenra: `PeriodBreakdownRow` (period lists of the insights) is an adapter.

#### `ScheduleRow` *(1.1.0)*
A schedule entry: a checked circle when `isDone` (the row is dimmed with `futureTransactionStyle` when not), title + date subtitle, the amount and an optional detail line under it (`detailColor`, `AppColors.Text.primary` by default). Vertical padding of the `.info` preset (12; 8 from 1.4.0 to 8.5.0, none before). Tenra: `AmortizationScheduleRow` (payment number, date format, interest) is an adapter.

#### `AmountRow` *(2.1.0)*
A row about money: an icon, a name, and an amount, a share or a limit. It merges four rows that
were built the same way; their names were deprecated wrappers, removed in 3.0.0.

| Style | Look | Before 2.1 |
|---|---|---|
| `.list` | A `List` row, no padding (the list's insets place it). The name in `h4`, the value under it; the icon is the zoom-transition source with `transitionSourceID` / `transitionNamespace` | `BalanceRow` (`.amount`), `ProgressRingRow` (`.limit`) |
| `.info` | `UniversalRow(.info)` padding, the name in `body`, a `bodySmall` subtitle, the value on the trailing edge (`body` semibold over a caption); at accessibility sizes the value goes under the name | `BreakdownRow` (`.share`), `InsightEntityRow` (`.amount` with a caption) |

```swift
// An account                                   (BalanceRow)
AmountRow(account.name, leading: .icon(account.iconSource),
          value: .amount(balance, color: AppColors.Text.secondary), currency: code, style: .list,
          detail: .init("Posting: 30 Oct  ·  ", amount: 12_400), accessory: .systemImage("lock.square.stack.fill"))
// A category and its budget                     (ProgressRingRow)
AmountRow(category.name, leading: .tinted(category.icon, category.color),
          value: .limit(progress, placeholder: "No budget set"), currency: code, style: .list)
// A part of a breakdown                         (BreakdownRow)
AmountRow("Food", subtitle: "Groceries, Cafés", subtitleLineLimit: 1,
          leading: .tinted(.sfSymbol("fork.knife"), color), value: .share(85_000, percentage: 42),
          currency: code, accessory: .chevron)
// An insight's item, a subtitle of its own      (InsightEntityRow)
AmountRow(account.name, leading: .icon(account.iconSource), value: .amount(balance, color: AppColors.Text.secondary),
          currency: code) { Text(lastActivity, style: .relative) }
```

- `leading`: `.icon(source)` (`Icon`'s own style for the source, 44 pt; `nil` is the placeholder),
  `.tinted(source, color)` (the symbol on a pale disc of its colour), `.none`.
- `value`: `.amount(amount, color:, caption:)`, `.share(amount, percentage:)` ("42.0%"),
  `.limit(progress, placeholder:)`: in the list style "spent / limit (74%)" (`SpentBudgetText`,
  semibold, destructive over the limit; three lines at accessibility sizes) and a 3 pt
  `ProgressRing` around the icon, or the placeholder without a limit.
- **A limit row keeps the ring's room** (`Tile.lg`, 52 pt) around its icon whether a limit is set or
  not (2.1.0): a list of categories with and without a budget lines up. Before, a row without a
  ring had its icon and name 8 pt to the left and was 8 pt shorter.
- `detail`: a caption line under the value (text, then an amount in `AppColors.Status.info`); at
  accessibility sizes the amount goes under its text, which drops a trailing "·".
- `accessory`: `.chevron` (in a `NavigationLink`), `.systemImage(name)` (a secondary mark, a lock).
- The tap (`Button` + `.plain`, or a `NavigationLink`) and the long press's Edit and Delete
  (`.contextMenu`, or the rows in a `CardList`) stay at the call site; no swipe actions (8.0.0).
- Skeleton: `AmountRowSkeleton(style:showsRing:showsDetail:)`.
- Tenra: `AccountRow`, `CategoryRow` (the over-budget haptic), `CategoryBreakdownRow` and the
  insight lists are adapters. `AmountPercentage` (the amount over its share) stays public.

#### `FormTextField`
**The single text-field component for the whole app.** Four styles — pick by context:

| Style | Use it for | Chrome |
|---|---|---|
| `.standard` | Stand-alone field with a label above (subscription name, transaction description). | Full-width, `AppRadius.lg`, padding `lg`, tinted bg, accent border on focus. |
| `.multiline(min:max:)` | Stand-alone multi-line (notes, descriptions). | Same chrome as `.standard`. |
| `.inline` | Editable trailing inside a `UniversalRow` — bank name, rate, amount. | **No chrome.** Right-aligned text only. Keeps row height stable. |
| `.inlineMultiline(min:max:)` | Multi-line trailing inside a `UniversalRow` — notes column. | **No chrome.** Right-aligned text, `lineLimit(min...max)` bounds the vertical growth. |

**Inline rationale:** the trailing slot of a `UniversalRow` already pairs the field with a row-level title and an icon, so a tinted chip on top of that would double the visual weight and stretch row height on focus. The inline styles render the TextField with native chrome only — alignment + keyboard + focus — so the row stays compact. `errorMessage`/`helpText` are suppressed in inline mode; surface validation at form level (`InlineStatusText`).

```swift
// Standalone — has its own label above. Tinted chrome.
FormTextField(text: $description, placeholder: "Optional", style: .multiline(min: 2, max: 4))

// Inside a UniversalRow — bare right-aligned field
UniversalRow(leadingIcon: .sfSymbol("building.columns"), title: "Bank") {
    FormTextField(text: $bankName, placeholder: "Bank name", style: .inline)
}

// Decimal input — keyboard variant
UniversalRow(leadingIcon: .sfSymbol("percent"), title: "Rate (year)") {
    FormTextField(text: $rate, placeholder: "0.0", style: .inline, keyboardType: .decimalPad)
}

// Auto-focus on appear (replaces ad-hoc @FocusState … .task patterns)
FormTextField(text: $rate, placeholder: "0.0", style: .inline,
              keyboardType: .decimalPad, autofocus: true)

// Multi-line trailing for notes — bounded so focus doesn't jump the row to 4 lines
UniversalRow(leadingIcon: .sfSymbol("note.text"), title: "Note") {
    FormTextField(text: $noteText, placeholder: "Optional",
                  style: .inlineMultiline(min: 1, max: 4))
}
```

**Do NOT:**
- Drop a bare `TextField` into a `UniversalRow` trailing — use `FormTextField(style: .inline)` (the old `inlineFieldStyle` / `inlineNoteStyle` modifiers were removed in 1.0).
- Wrap the inline field in an `HStack` with a suffix `Text("%")` / `Text("KZT")` — bake the unit into the row's title ("Rate (year)", "Term (month)", "Amount, KZT"). Keeps the row stable when typing.
- Roll a second TextField wrapper. There's exactly one component — `FormTextField`.

Use in: subscription/deposit/loan form sections. NOT for transaction dates (use `DateButtons`).

#### `BudgetSettingsSection` *(app-side, Tenra)*
Pre-built budget config card: amount + period + reset day.

```swift
BudgetSettingsSection(
    budgetAmount: $budgetAmount,
    selectedPeriod: $period,
    resetDay: $resetDay
)
```

Use in: `CategoryEditView` only.

---

### Card Components

All display cards share one contract: inner padding `AppSpacing.lg` (16), `.cardStyle()` (default radius `AppRadius.xl` = 20), section title `AppTypography.h3` / `AppColors.Text.primary`, entity-card title `AppTypography.h4`. Money always via `FormattedAmountText`. Conform new cards to this; don't hand-roll the card's surface (`cardStyle()` draws it: Liquid Glass, or the grey of `SurfaceStyle.fill`, 8.12.0).

#### `FinanceCard`
Shell for home-screen finance-product entry cards (accounts, deposits, loans, subscriptions, categories, subcategories). Owns the `HStack(title + hero/subtitle | icons)` layout, compact empty-state swap, padding and `.cardStyle()`. Each card supplies title, `isEmpty`, empty copy, `subtitle` (count line), a `hero` value view and a `trailing` facepile.

```swift
FinanceCard(
    title: ..., isEmpty: accounts.isEmpty, emptyTitle: ..., subtitle: ...
) {
    RedactableAmount(amount: total, currency: base, isLoading: loading) // or FormattedAmountText / count Text
} trailing: {
    PackedCircleIcons(items: ...)
}
```

- **`RedactableAmount`** — hero amount that shows a redacted placeholder while an async (FX) total computes, then cross-fades. Use for cards whose total needs conversion (accounts, deposits, subscriptions).
- Don't reintroduce the inline `HStack(.top, md) → VStack(.leading, lg) → title → if isEmpty …` shell in a new finance card — wrap `FinanceCard`.
- *(4.5.0)* The trailing icons stand in the middle of the card's height (`HStack(alignment: .center)`), so a short `PackedCircleIcons(style: .shelf)` row sits beside the amount, not beside the title.
- *(4.15.0)* The amount comes first: the title, the hero and the subtitle take the width they need (`layoutPriority(1)`), and the trailing view the rest, at the trailing edge. A shelf there shows fewer tiles (down to two) rather than the amount shortening to "9.1M ₸" on a 393 pt phone; a view of a fixed width (the marbles, the orbit) keeps it, and the amount shortens as before.

#### Hero background *(4.5.0)*

`.heroBackground(color)` lays the hero's gradient behind a view: mesh light in shades of `color` (`AuroraBackground.palette(around:spread: 12)`) with a fine grain. In dark mode it is a tone deeper (78% of its brightness, so white large text is at least 3:1 on the success, warning and destructive colours) and opaque; in light mode *(4.5.1)* it is a pale tint, the shades at 30% over the page (the deep gradient read as brown there), behind black text. It starts at the screen's top edge, behind the navigation bar and the status bar *(4.5.1; under the bar before, with the mesh's top row carried up behind it)*, reaches 600 pt past the top of the screen (the mesh's top row carried up, so a pull down shows colour), and fades into the page over 96 pt below the view, where the cards that follow rise over it (`.padding(.top, -AppSpacing.xxl)`). `ScoreGaugeCard(style: .hero)` lies on it.

In dark mode `\.heroTone` inside it is `.onColor`, and DesignKit's hero pieces draw in white: `HeroSection` (white title, amount and metric; the subtitle semibold, so it is large text on the colour), `TrendBadge` (white, the pill a translucent white capsule), `HeroHalfGauge`, `HeroBarPair`, `HeroSparkline`, `HeroMilestoneGauge`, `HeroProportionBar` (charts.md). In light mode the tone stays `.onSurface` and they draw as on the page, marks in their colours, except that `HeroSection`'s amount and subtitle are black (grey on the page) and the subtitle semibold (`\.heroOnPale`, internal). A screen puts it on the hero at the top of its scroll view, edge to edge (no `.screenPadding()` on it; pad what is inside), and `.heroScrollEdge()` on the scroll view: iOS 26 fades the content under the navigation bar into the page (the soft scroll edge effect), which cut the colour off under the bar; `.heroScrollEdge()` keeps it off while the hero's colour is under the bar (the hero reports its height) and brings it back once the cards after it scroll under the bar. It also hands the scroll view's top inset (the bars) to the gradient through the environment, so the mesh starts at the screen's top edge; without it the mesh starts at the hero's top. Tenra's insight details and Financial Health use it, the colour by the insight's tone.

`.heroBackground(clearHeight:picture:)` *(8.14.0)* lays a picture there instead, as a film's page in Apple's TV app does: any view that fills its frame (`RemotePhoto`, an `Image` that is `.resizable().scaledToFill()`), cropped to the hero and reaching up to the screen's top edge with `.heroScrollEdge()`. It is sharp down to `clearHeight` below the bars (240 pt by default, `HeroPictureMetrics.clearHeight`): the hero's room for the picture, with nothing over it but a title logo at its foot. From 48 pt above the end of that room a blurred copy (40 pt) and 55% black take over, complete 120 pt below it, so the hero's text and buttons lie on the picture's own colours, darkened. The hero's content is drawn in the dark scheme in both modes (white text, DesignKit's buttons and chips in their dark look, `\.heroTone` `.onColor`), centred over the picture. *(8.24.0)* Under its content the hero keeps a foot of 64 pt (`HeroPictureMetrics.fade`) where the blurred picture fades into the page, eased at both ends, where it ended on an edge: nothing of the hero's or of the page's lies on it, so the white text above and the page's text below each keep their ground, and the hero needs no bottom padding of its own. *(8.28.0)* `.heroFoot()` on the hero's last view (a card with its numbers, its progress) lays it across the foot instead: the picture fades into the page behind it, from its top to its foot, so it stands half on the picture and half on the page and bridges the two, and a card in it (`cardStyle()`, a `StatsStrip`) is frosted, its grey at 70% (`CardFrost.heroFoot`, so secondary text on it keeps 4.5:1 where it lies on the white page) over the picture blurred (`.ultraThinMaterial`), whatever the app's `SurfaceStyle`; a card inside it is drawn as usual. The hero ends with that view: it keeps no foot of its own below it. Anywhere but a picture hero `.heroFoot()` does nothing. Platina's game screen ends its hero with its numbers card this way. `.heroScrollEdge()` makes the bar's items and the status bar light while the picture is under them; `.heroScrollEdge(isHeroUnderBar:)` also tells the screen, so a hero that shows the name (or the logo) keeps the bar's title empty until it scrolls away. Lay no scrim of your own over it. *(8.15.0)* With `.heroScrollEdge()`, pulled down, the picture keeps to the screen's top and grows with the pull; scrolled up, it moves at half the content's pace (`HeroPictureMetrics.parallax`), still under Reduce Motion and `.designKitMotion(false)`. While a `RemotePhoto` in it loads, a still dark fill stands in (black under the picture, `RemotePhotoLoading.still`), or its `placeholderKey`'s small version blurred: no shimmer behind the hero's text. Platina's game screen lies on the game's art with its title logo, the game's icon as the placeholder. *(8.23.0)* A scroll frame moves the picture and nothing else: `.heroScrollEdge()` hands the scroll to the hero in an object of its own (`HeroScrollState`) instead of the page's environment, so the page is not updated as it scrolls; only the layers' offsets read it, and they stop once the hero has left the screen. Each blurred copy is drawn once into an image of its own (`drawingGroup()`) that the scroll moves, so its 40 pt blur is not drawn again every frame; the picture is drawn again only while the content is pulled down, as it grows. So pass a picture SwiftUI draws itself (`RemotePhoto`, an `Image`), not a UIKit view (a player, a map), which a drawing group cannot draw. *(9.23.0)* On a page in the picture's own colour (`.pagePalette(_:)`, "A page in a picture's colour") the picture flows into that colour instead of black: the colour comes in from 176 pt above the end of the clear part, eased, and is nearly whole (92%) 40 pt below it, so the hero's text has the page's contrast, and the foot ends on the page with no change of colour. The hero is drawn in the page's scheme, black text on a light page; the bar's items and the status bar go by the picture's top while it is under them (`PagePalette.isPictureTopLight`), then by the page.

`.heroBackground(clearHeight:picture:subject:)` *(8.17.0)* stands a cut-out figure in front of the picture, as a game's page on a PlayStation stands its hero before its world: the picture is the backdrop the figure was drawn for, the figure a picture with a transparent background. The figure gets a square as wide as the hero, or as tall as the hero below the bars where that is less (`HeroPictureMetrics.subjectSide`: an iPad, a Mac window), centred, its top at the bars' foot, so on a phone it shows whole, where the same art drawn into one wide cover and cropped to the phone's width showed a shoulder. It is a layer of the picture: sharp in the clear part, blurred and darkened with it under the hero's text. Scrolled up, the backdrop lags behind the content by half and the figure by a quarter (`HeroPictureMetrics.subjectParallax`), so it rises in front of the backdrop (still under Reduce Motion and `.designKitMotion(false)`); pulled down, both grow with the pull. While the figure loads, and if it fails, nothing stands in for it (`RemotePhotoLoading.hidden`): the backdrop shows alone. Do not pass a cover that already shows the figure as the picture: it would stand twice. Platina's game screen stands a game's hero character (`HERO_CHARACTER`) on its hub backdrop (`BACKGROUND_LAYER_ART`) where PlayStation has both, its cover where not.
- **`PackedCircleIcons`**: circles sized by amount, packed without overlap. Since 2.9.0 they are
  glossy marbles (`style: .glossy`, the default): a white symbol on a marble of its item's `tint`
  (the accent without one); a brand logo fills its circle as the marble's skin. Over both, a
  highlight at the upper left, a rim light, the edge and the bottom in shade; under each, a shadow
  of its colour (a logo's main colour, `DominantColorExtractor`). The marbles burst out of the
  middle one after another with a little overshoot, then sway by up to 2 pt, each on its own
  beat (an ambient loop: still under Reduce Motion and `.designKitMotion(false)`). `style: .flat`
  is the look before: a symbol on a pale disc of its tint, a logo edge to edge with a thin ring of
  the background. 3.3.0: the gloss is softer (highlight 0.62, rim 0.42, coloured shadow 0.38, from
  0.9 / 0.7 / 0.5; `MarbleGlossMetrics`), and two more styles share the box and the "+N":
  - **`style: .shelf`** *(4.4.0)*: app icons standing in a row. Square tiles of one size
    (corner 0.225 of the side), the largest amount on the left, the rest by amount, "+N" last;
    each tile stands over the one on its left and covers a tenth of it, turned a few degrees
    (−6°, 4°, −3°, 5°, …) and lifted a little, never two alike side by side. *(4.15.0, the
    owner's review on a device)* The tiles are whole and 48 pt, and the shelf is 160 pt wide
    by default, as every style is now (`containerWidth`, 120 pt before); until then the box's
    lower edge was a pocket that cut them off with 0.74 of each above it, at 36 pt in 120 pt.
    *(4.5.1)* The tiles are one size in every shelf, whatever the count (less only in a box too
    small for one); before, they shrank as the count grew, so a card with six items drew tiny
    tiles beside one with three. As many as fit the width stand in the row, closing up to 0.36
    over each other to fit one more (four in the default 160 pt): the largest amounts, at most
    `maxVisible`, the rest in the "+N" tile. The shelf is as wide and as tall as its row (61 pt),
    so in a card's trailing slot it stands at the trailing edge. *(4.15.0)* Offered less than
    its row (a `FinanceCard` gives its amount the room first), it shows fewer tiles, down to two,
    at its trailing edge; its tiles stay 48 pt. A logo fills its tile, as an app
    icon does (white behind a logo that does not fill its square); a symbol is white on a tile of
    its tint, lit from the upper left; "+N" is a grey tile. A light catches each tile's upper
    edge, and each casts a shadow on the one to its left. The tiles come up one after another
    (a spring, 70 ms apart, each from 0.3 of its side lower, at 0.9 of its size and clear); a
    second later a light (`.shine`) runs across them from the left, tile after tile, and again
    every 4.5 s. It replaced 3.3.0's
    `.fan` (playing cards along an arc, where the cards behind the top one barely showed):
    `.fan` is deprecated and draws the shelf.
  - **`style: .orbit`** *(4.7.0, from an owner's reference)*: a carousel of coins. Coins of one
    size (0.5 of the box's height, at most 0.3 of its width), the largest amount in front, the
    rest round a ring seen from slightly above (the far side 0.38 of the height higher, so the far
    coins show over the near ones; at rest turned 15°, so none stands straight behind another)
    that turns to the right in front, once in 24 s. Depth is focus and size: a coin at the back
    is 0.62 of the front one and out of focus (blur up to 0.07 of its diameter), a front one sharp with a
    soft shadow. A coin turns its face towards the side it is on (up to 55° at the sides, face on
    again at the back, so none shows its back), its rim (0.07 of the diameter, light plastic in
    light mode, darker in dark mode) showing out from behind it and along the bottom; a sheen
    crosses each face from the upper left. Each coin is tilted a few degrees and bobs on its own
    beat. A logo fills its coin, a symbol is white on a coin of its tint, "+N" grey. A swipe
    across spins the ring (up and down is left to a scroll view), it coasts with the fling's
    speed and settles back to its pace in about a second, with a tick (`HapticCue.tick`) as each
    coin passes the front. The coins come in one after another. Under Reduce Motion it stands
    still and a swipe turns it without the coast. Reads from about 240 pt wide; in the default
    160 pt *(4.15.0; 120 pt before)* the coins are 48 pt (36 pt before).
    *(Before 4.7.0:)* the largest amount as a marble in the middle (0.42 of the box's shorter
    side), the rest as smaller marbles on an orbit seen at a slant (flatness 0.4, tilted −12°),
    with its faint line. The orbit turned once in 28 s; a marble on the far side was
    smaller (0.72) and darker and passed behind the middle one, a near one in front. The marbles
    flew out of the middle onto it, then the turn started.

  Every style takes 160 pt across by default *(4.15.0; 120 pt before)* and 100 pt down; the
  marbles keep their sizes (28 to 56 pt by amount) and have more room, so fewer shrink to fit.
  The deal, the flight, the light and the turn stand still under Reduce Motion, while the system
  saves resources and under `.designKitMotion(false)`, which draws the final picture.
  `PackedCircleIconsSkeleton(containerWidth:style:)` draws grey circles, tiles on the shelf or grey coins on the carousel's ring.

#### `RecommendationBox`
Tinted "lightbulb + advice" callout (icon + text on `color.opacity(0.10)`, `AppRadius.md`). Shared by `CalculationCard` and `TargetProgressCard`. Use for any card-bottom recommendation line.

#### `EmptyCard`
Distinct from `FinanceCard`'s inline empty state: a standalone, optionally-tappable empty card (section title + compact empty message) for empty home sections that act as an "add first item" CTA.

#### `TotalsCard` *(1.1.0)*
Labelled totals side by side (`[TotalsCard.Item]`: title, amount, optional `previous`, colour, `increaseIsGood`), an optional title above, and a small "↑ 12%" change badge under each value that has a `previous`. Full amounts via `FormattedAmountText` (`minimumScaleFactor(0.5)`, never "1.2M"). Tenra: `InsightsTotalsCard` (income / expenses / net flow) is an adapter over it.

#### `LimitProgressCard` *(1.1.0)*
Progress towards a limit: circle icon + title + percentage (destructive when over), `LinearProgressBar`, `SpentBudgetText` "spent / limit" and a trailing caption ("9 days left"). `percentage` is passed in (0…100+, not clamped); `isOverLimit` defaults to `percentage > 100`. Tenra: `BudgetProgressRow` is an adapter.

#### `WeightBreakdownCard` *(1.1.0)*
How a whole splits into weighted parts: title, explanation, a quieter caption, one 14 pt stacked bar (weights add up to 100) and a legend of icon, name and weight label, with an optional footnote. Tenra: `HealthScoreWeightingCard` (the health-score parts and weights) is an adapter.

#### `CalculationCard` *(1.1.0)*
"How it's calculated": icon + title, an optional headline value (`heroLabel` / `heroValue`; `nil` hides it when the screen shows the figure above), rows `label …… value` (`.amount(_:currency:)` through `FormattedAmountText`, or pre-formatted `.text`), the `isEmphasised` result row in the card's colour, an explanation and a `RecommendationBox`. Tenra: `InsightFormulaCard` maps its formula model onto it.

#### `ComparisonCard` *(1.2.0)*
Two amounts, before (leading, secondary, semibold) and now (trailing, bold), with a `TrendBadge(.changeIndicator)` between them. A change within ±`flatThreshold` percent (2 by default) reads as flat; `increaseIsGood: false` turns a rise red and a fall green. Tenra: `PeriodComparisonCard` (`isExpenseContext`) is an adapter.

#### `CashFlowCard` *(1.2.0)*
Money in against money out: the title (h3), `AmountComparisonBar` and an optional extra line (`Totals.extra`, e.g. "Planned"). `isEmpty` shows `EmptyCard` with the same title; `totals == nil` shows a skeleton in the card's shape (`loadingLabel` for VoiceOver, key `skeleton.loading` by default). The three states cross-fade with `AppAnimation.gentleSpring`. Tenra: `TransactionsSummaryCard` (home screen) is an adapter.

#### `ScoreGaugeCard` *(1.2.0)*
A score as a hero: `HeroHalfGauge` (220 pt, 16 pt line, `zoneTicks`) with the score (h1 bold) and a grade capsule inside, both with `materialize`, and a centred subtitle below. `score == nil` leaves the gauge empty and shows "—". `decodesScore: true` *(2.7.0)* shows the score as a `ScrambleText`: it decodes itself as the card appears and when it changes. Tenra: `HealthScoreHeroCard` (grade colour, grade-band copy) is an adapter.

`style: .hero` *(4.2.0)* is the top of a screen, not a card: it fills the width (no `.screenPadding()`), its gauge is `HeroHalfGauge(style: .bleed)` (28 pt, a circle wider than the screen whose arc runs out past both edges, a knob on the score, the zones as notches), the score is `AppTypography.display`, the grade and an optional `trend:` (`ScoreGaugeCard.Trend`: arrow, signed percent, the app's caption) sit in capsules under it, the subtitle below. `tone: .onColor` (the default for the hero) lies on `.heroBackground(color)`, a gradient in shades of one hue from the screen's top edge, fading into the page in the 96 pt below the hero: in dark mode a tone deeper (78% of its brightness) with white text and translucent white capsules (no glass: two glass capsules side by side would reflect each other), at least 3:1 for the success, warning and destructive colours; in light mode *(4.5.1)* a pale tint with the score, grade, trend and subtitle in black, frosted white capsules and the gauge as on the page (its colour, a grey track). The score sits at the gauge's foot and is offered only the width inside the arc at the height of its top *(4.5.1, `BleedScoreLayout`)*, so a long amount shrinks (to 0.4 at most) instead of running onto the arc; an amount stays whole (`policy: .full`), never abbreviated. `.onSurface` draws on the page with the arc in its colour. Cards below may rise over the fading end (`.padding(.top, -AppSpacing.xxl)`, the Gallery's "Open as a screen"). At accessibility sizes the grade and trend capsules stack. `showsMaximum: true` adds "/100" (both styles). `ScoreGaugeCardSkeleton(style:)`.

`ScoreGaugeCard(amount:currency:maxValue:norm:…)` *(4.5.0)* shows an amount in the app's format (`FormattedAmountText`, hidden with the app's amounts, one line shrinking to fit) with `norm` notched on the arc: a large expense against the usual one, what is left of a budget. `ScoreGaugeCard(value:fractionDigits:unit:maxScore:…)` *(4.3.0)* shows a rate: a number with a fraction in the app's locale and a unit set small after it ("12.4%"), on a scale of `maxScore` (a savings rate: `maxScore: 40`, `zoneTicks: [10, 20]`). Below 0 the gauge stays empty and the number keeps its sign. `Trend(direction:change:caption:)` takes a change the app formats in the score's own units ("+5", "−1.6 pp"); `Trend(direction:changePercent:caption:)` formats a percent ("+17.0%"). `entranceDelay:` *(4.3.0)* holds the sweep and the score until a zoom transition into the screen has finished (Tenra's insight details: 0.5 s).

#### `ScoreCard` *(1.2.0)*
A score in the insight feed: title, grade and "72 / 100" on the left, a 120 pt `MiniHalfGauge` on the trailing edge (the same footprint as the feed cards' mini charts). `decodesScore: true` *(2.7.0)* decodes the score as `ScoreGaugeCard` does; leave it off in a lazy feed, where scrolling back would replay it. Tenra: `HealthScoreCardView` is an adapter.

#### `TargetProgressCard` *(1.2.0)*
One metric against a target: icon, title and a grey capsule badge ("Weight 30%"), a summary line, "Current" (h2 bold) next to "Target", a `LinearProgressBar` (red below a third, amber below two thirds, green above, unless `progressColor` is set), an explanation and a `RecommendationBox`. `isMuted` dims the card to 60%. Tenra: `HealthComponentCard` (the health-score parts) is an adapter.

#### `RecurringPaymentCard` *(1.2.0)*
A recurring payment: `Icon` (44 pt), the name, the amount, the amount in `baseCurrency` when it differs (`ConvertedAmount`, so the host's `DesignKitCurrencyConverter`), a caption ("Next charge on 12 Oct") and a `StatusIndicatorBadge`. Tenra: `SubscriptionCard` (recurring series, next-charge date) is an adapter.

#### `PayoffProgressCard` *(1.2.0)*
Something being paid off: icon, name (h4) and subtitle with an `accessory` view on the right (a type badge), "left ……… total" over an income-tinted `ProgressView`, and a footer: `.inProgress(nextDate:remainingCaption:)` (calendar mark + date, "18 left") or `.done(caption:)` (check mark + "Closed 15 Jun 2026"). Tenra: `LoanCard` is an adapter; its `LoanTypeBadge` stays in Tenra and goes in the accessory.

#### `BalanceCard` *(1.5.0)*
A named balance sized for a carousel: `Icon` (44 pt), the name (h4) and the amount (bodySmall semibold), `AppSpacing.sm` apart, padded `lg` on `cardStyle`. `isLive: true` *(2.7.0)* shows the amount as a `LiveAmountText`: it rolls up from zero when the card first appears and flashes green or red when the balance changes. Navigation, `glassEffectID` and `matchedTransitionSource` go on it at the call site. Tenra: `AccountCard` (accounts carousel) is an adapter.

#### `HoldingCard` *(8.2.0)*
Something a person holds and what it is worth (a home, a car, a share position): `Icon` (44 pt), the name (h4) and a subtitle (when it was valued) with an `accessory` on the right (a status `Badge`), as `PayoffProgressCard`'s header; the value (h2 bold, `FormattedAmountText`, or `LiveAmountText` with `isLive: true`), its change under it (`HoldingCard.Change`: a `TrendBadge(.pill)` and a caption, which drops under the pill when both do not fit; `nil` leaves the line out, as for an inheritance with no price to compare with), and on the trailing edge the values over time (`history`, oldest first) as a 96 × 44 pt `Sparkline` in the change's colour (green up, red down, the accent without one). Fewer than two values draw no sparkline and the text takes the width; at accessibility text sizes the sparkline goes under the value, full width. One VoiceOver element. `HoldingChange` is top-level, so an app builds it without naming the accessory. Tenra: `AssetCard` (assets) is an adapter.

```swift
HoldingCard(iconSource: .sfSymbol("house.fill"), title: "Apartment", subtitle: "Valued 16 Oct",
            amount: 70_000_000, currency: "KZT",
            change: .init(direction: .up, percent: 191.7, caption: "+46M ₸ since purchase"),
            history: [24_000_000, 45_000_000, 70_000_000])
```

Skeleton: `HoldingCardSkeleton(showsSparkline:)`.

#### `MetricCard` *(1.5.0)*
One metric in a feed: a one-line title (secondary), a statement of up to three lines (bodyEmphasis), the value (`.amount` through `FormattedAmountText` or pre-formatted `.text`, h2 bold) with an optional unit and a `TrendBadge(.pill)` that drops under the value when both do not fit (`ViewThatFits`). An optional chart: `.trailing` overlays it at 120 × 120 pt on the trailing edge and the text keeps 128 pt clear; `.bottom` puts it full width under the text. Without a chart the text takes the full width. `Value`, `Trend` and `ChartPlacement` are typealiases of the top-level `MetricCardValue`, `MetricCardTrend` and `MetricCardChartPlacement`, so one value can feed cards with different charts. `ScoreCard` shares the mini-chart footprint. Tenra: `InsightsCardView` (the insight model and which mini chart each insight gets) is an adapter.

---

### Icon Components

#### `Icon`
**The single rendering engine for all entity icons.**

```swift
// Auto-style (convenience)
Icon(source: .sfSymbol("star.fill"), size: AppIconSize.xl)

// Explicit style
Icon(source: .bankLogo(.kaspi), style: .bankLogo(size: AppIconSize.xl))
```

**When to use `Icon`:** for every icon (7.0.0, the owner's rule): an entity's (accounts,
categories, subscriptions, logos) and every symbol of a component (a row's, a banner's, a badge's,
a button's, a chevron, a check, a close). `Icon("checkmark", size: AppIconSize.sm)` is a glyph in
the colour around it (`tint: .inherit`); its size says glyph or tile (Icon Sizes above).

**Where iOS draws the symbol (the exceptions):** a system bar's item (a toolbar button), a system
menu's or context menu's item, a swipe action, a tab, a segmented picker's segment, and a symbol
inside a line of text (`Text("… \(Image(symbol:))")`): there `Image` / `Label` stay, with a
comment saying so, and take the symbol by name through `Image(symbol:)` / `Label(_:symbol:)`
(Symbol sets below). And `PackedCircleIcons` *(7.1.0, the owner's call)*: its circles come in every
size, so its symbols keep their disc and their room at any diameter (`PackedSymbol`), and the
shelf's symbol is set in type, as before 7.0.0; its logos stay `Icon`s.

#### Symbol sets *(8.29.0)*

An app draws its symbols in Phosphor, which DesignKit carries as custom symbols
(`DesignKitTheme.symbols`, `.phosphor` by default since 9.0.0), or in Apple's SF Symbols
(`DesignKitTheme.symbols = .apple`, set once next to the accent in `App.init()` and in the entry
point of each extension). Phosphor draws only in a target that links the `DesignKitPhosphor`
product (the catalog, 8.30.0): the app and each extension that shows symbols (widgets, a Live
Activity), as they are processes of their own. A target without it draws Apple's symbols, and a
debug build logs that once.

- **Names stay Apple's** in code and data (CoreData, CSV, `IconSource.sfSymbol`).
  `DesignKitSymbols.resolve(_:in:)` decides what draws a name: under `.phosphor` a name with a
  pair in `Icons/phosphor/symbols.json` is `.custom("ph.<phosphor>")` (its `.fill` the filled
  set), any other name `.system(name)`, so nothing draws blank. A name Apple draws solid and
  has no `.fill` of (`fork.knife`, `airplane` and its arrival and departure, `sparkles`,
  `music.note`, `music.note.list`, `wand.and.stars`, every `figure.`) takes the filled set,
  so it stands among `car.fill` and `cart.fill` as in Apple's *(8.33.0)*; the list is `SOLID` in
  `scripts/build_symbols.py`. `ellipsis` keeps Apple's
  symbol *(8.31.0)*: Phosphor's `dots-three` drew a few points wide as the label of a `Menu` in a
  toolbar (Platina's game screen); `ellipsis.circle` keeps its Phosphor pair.
- **Draw a symbol through DesignKit**: `Icon`, every component, and for an app's own symbols
  `Image(symbol:)`, `UIImage.symbol(_:withConfiguration:)` and `symbol:` in place of
  `systemImage:` on `Label`, `Button`, `Menu`, `Toggle`, `Tab` and `ContentUnavailableView`.
  `Image(symbol:in:)` draws one set whatever the app's is (the Gallery's side by side).
  `Image(systemName:)` and `systemImage:` stay Apple's: the lint fails on them
  (`system-symbol`, 9.0.0) and `migrate.py --rules symbols` rewrites them. A `Tab` with a
  `role:`, a `Menu` with a `primaryAction:`, a `Toggle` with `sources:`, a `Picker` and a
  `ControlGroup` take `Label(_:symbol:)` in their label closure. Siri and App Shortcuts
  (`systemImageName:`) keep Apple's symbols.
- **An app's own pictures** *(9.12.0)*: a name in `DesignKitSymbols.images` draws the app's
  asset of that name, in its own colours, wherever a symbol is asked for (`Image(symbol:)`,
  `UIImage.symbol(_:)`, `Icon` and every component's `systemImage:`). For a mark that is a
  picture and has no glyph, such as a trophy cup in its metal; `Icon` makes it resizable, a bare
  `Image(symbol:)` draws it at the asset's size.
- **The catalog**: `Sources/DesignKitPhosphor/Resources/Symbols.xcassets`, the
  `DesignKitPhosphor` product, written with
  `DesignKitSymbols+Table.swift` by `scripts/build_symbols.py` from the SVG sources in
  `Icons/phosphor/` (Phosphor 2.1.1, MIT). Each icon is a static template at the three scales:
  the outline in every weight (Phosphor's thin for Ultralight and Thin, light for Light, regular
  for Regular, bold from Semibold up) but Medium, the fill once, as Regular. iOS draws a weight
  the template leaves out as Regular, which is Phosphor's regular for Medium and the same fill
  for every weight; `DesignKitSymbolsTests.reducedSetsDrawLikeFullTemplates` checks this against
  full templates of a few icons in the tests' resources. Compiled, the catalog is about 27 MB
  (`Assets.car` in `DesignKit_DesignKitPhosphor.bundle`, CI's Package + Gallery job prints it),
  only in the targets that link `DesignKitPhosphor`. Nothing imports it: `DesignKitSymbols` finds
  the bundle by name (`isCatalogLinked`), and without it every name resolves to `.system`. A symbol scales with the font and
  takes `.fontWeight`, `.imageScale`, `.symbolVariant(.fill)`, bounce,
  wiggle and the other effects that move the whole symbol.
- **What stays Apple's**: symbols animated by layer (`wifi`, `waveform`, `speaker.wave.*`,
  `antenna.radiowaves.*`: variable colour needs layers a custom symbol has not), and the shapes
  Phosphor lacks (some currency signs, Apple devices, a few sports). Their keys are `null` in the
  table.
- **A new symbol name** in DesignKit or an app: add its row to `symbols.json`, then
  `python3 scripts/build_symbols.py --import <unpacked @phosphor-icons/core>` and
  `python3 scripts/build_symbols.py` (`pip install svgelements==1.9.6`). CI checks the generated
  files and warns about names in the three apps' code without a row (`--unmapped`).
- **Regenerating the catalog** rewrites every `.svg` it changes, and a whole regeneration adds
  about 8 MB to the git history. Collect new names and fixes in `symbols.json` and regenerate
  once per release, in one commit, rather than once per name; `build_symbols.py --check` (CI)
  says whether the catalog follows the table.
- **Directional symbols** (`chevron.forward`, `arrow.uturn.backward`) do not mirror right to
  left in Phosphor: a set serves `.right` and `.forward` names alike.

**Accessibility:** `Icon.body` has `accessibilityHidden(true)` — it is always decorative within its parent row/card. The parent element owns the accessibility label. An icon that says something on its own (a status, "Saved") gets `.accessibilityElement(children: .ignore).accessibilityLabel(…)`.

**Icon picker catalog** *(1.10.0)*: `IconPicker`'s Icons tab shows `IconCatalog`
(`Sources/DesignSupport/IconCatalog.swift`): ~550 SF Symbols in 18 groups plus a "frequently used" row,
with system `.searchable` search. The data file `IconCatalog+Data.swift` is GENERATED by
`scripts/generate_icon_catalog.py` from the SF Symbols metadata in macOS (`CoreGlyphs.bundle`): only symbols available on the deployment target (iOS 26.0) are emitted, `.fill`
variants are preferred, and every name is checked. To add icons or search words, edit the script and run
`python3 scripts/generate_icon_catalog.py`; never edit the data file by hand. Search matches the query against
every language at once: 116 concepts with terms in all 11 app languages (including currency names), the
localized group titles, and Apple's English keywords. A new group title is a new localization key
([localization-keys.md](localization-keys.md)) that each app translates. Pinned by
`Tests/DesignSupportTests/IconCatalogTests.swift` (every symbol renders, concepts point into the catalog,
multilingual queries).
Under `DesignKitTheme.symbols = .phosphor` *(8.32.0)* the picker offers only the symbols with a
Phosphor pair, one per Phosphor icon (the owner's choice, 2026-12-09): `IconCatalog.offeredGroups(in:)`
and `.offeredFrequentlyUsed(in:)` keep the first symbol of each icon in catalog order (`simcard.fill`, not
`esim.fill`), about 350 of the 551, and `search(_:groupTitles:in:)` returns only those. Each takes
the app's set by default; `groups` and `frequentlyUsed` stay the whole catalog. A name picked before,
which the set leaves out, still draws as Apple's symbol. Every catalog name has a row in
`Icons/phosphor/symbols.json`, `null` where Phosphor has no such shape.

**IconStyle presets:**

| Preset | Shape | Context |
|--------|-------|---------|
| `.glyph(_:tint:)` *(7.0.0)* | A glyph, no plate; `.inherit` takes the colour around it | A symbol in a component, a row, a banner, a badge, a button (`Icon(_:size:tint:)`) |
| `.categoryIcon(size:backgroundColor:)` | Circle, accent tint, `container` plate as a tile | Category rows, chips (`Icon(source:size:)` for a symbol) |
| `.categoryCoin(size:)` | Circle, accent tint, `container` plate, 64 pt | Large category coins |
| `.roundedLogo(size:)` / `.roundedLogoLarge(size:)` | Circle, original colours, 32 / 40 pt | A logo in account rows / cards |
| `.serviceLogo(size:)` / `.serviceLogoLarge(size:)` | Circle, original colours, 32 / 40 pt | A logo in subscription rows / cards (`Icon(source:size:)` for a brand) |
| `.placeholder(size:)` | Circle, secondary tint, `container` plate | Nil source fallback |
| `.glassHero(size:tint:)` | Circle + glass, 80 pt | Detail view hero (`EditableHero`, `HeroSection`) |
| `.glassService(size:)` | Circle + glass, 40 pt | Service hero |
| `.inline(tint:)` | 16 pt glyph | Text fields, chips |
| `.toolbar(tint:)` | 20 pt glyph | Toolbar buttons |
| `.emptyState()` | 80 pt tile, accent tint | Empty state illustration |

The `container` plates are the surface's under `SurfaceStyle.fill` *(8.12.0)*, and the glass of
`.glassHero` / `.glassService` is that grey plate there.

---

### Carousel & Filter Components

#### `UniversalCarousel`
**The only horizontal scroll container. Never create raw `ScrollView(.horizontal) { HStack {} }`.**

```swift
UniversalCarousel(config: .filter) {
    ForEach(items) { item in
        UniversalFilterButton(title: item.name, isSelected: item.isSelected) { ... }
    }
}
```

| Preset | Spacing | H-Padding | Use For |
|--------|---------|-----------|---------|
| `.standard` | 12 | 16 | Account carousel, general horizontal lists |
| `.compact` | 8 | 8 | Color picker, tight grids |
| `.filter` | 12 | 16 | Filter chip rows |
| `.cards` | 12 | 0 | Edge-to-edge cards (apply `.screenPadding()` externally) |
| `.csvPreview` | 8 | 12 | CSV column preview (shows indicators) |


**`.carouselItemTransition(isEnabled:)`** *(1.10.0)*: a card in a carousel dims to 75% and shrinks to 95% as it scrolls off (`scrollTransition(.interactive)`). Pass `false` for a carousel too short to scroll. Tenra: the accounts carousel (`isEnabled: accounts.count >= 3`).

#### `UniversalFilterButton`
Filter chip in two modes.

```swift
// Button mode
UniversalFilterButton(title: "This Month", isSelected: true) { selectPeriod() }

// Menu mode
UniversalFilterButton(title: "Account", isSelected: hasFilter) {
    Button("All Accounts") { clearFilter() }
    ForEach(accounts) { acc in
        Button(acc.name) { selectAccount(acc) }
    }
}
```

---

### Input Components

#### `FormTextField`
Enhanced text field with error/help states. `limit:` (4.1.0) counts characters under the
field, beside the help or error line, from 80% of the limit (red over it); the inline styles
don't show it, and the field doesn't cut the text (the form decides).

```swift
FormTextField(
    text: $name,
    placeholder: "Enter name",
    style: .standard,         // or .multiline(min: 2, max: 6), .inline, .inlineMultiline,
                              // .row, .rowMultiline(min:max:) (3.0.0)
    errorMessage: nameError,
    helpText: "Required field"
)
```

Use for: text inputs inside `FormSection`. `.inline` sits in a row's trailing slot (right-aligned,
no chrome); `.row` / `.rowMultiline` *(3.0.0)* fill a `FormSection` row on their own (a name, a
note): leading-aligned, no chrome of their own, padded like a `.standard` row, with the error and
help text under them. NOT for amounts (use `AmountInput` / `CurrencyAmountInput`) or hero titles (use `AnimatedTitleInput`).

#### `AmountInput`
Hero-style large formatted amount with `.numericText()` transition (it replaced `AnimatedAmountInput`).

```swift
AmountInput(amount: $balance, baseFontSize: 48, placeholderColor: AppColors.Text.tertiary)
```

Used by `EditableHero` (the balance) and `CurrencyAmountInput`. NOT for compact form rows (§11).

#### `AnimatedTitleInput`
Hero-style name input with `.interpolate` character transition.

```swift
AnimatedTitleInput(text: $name, placeholder: "Account Name", font: AppTypography.h1)
```

Used by `EditableHero` (the name) only.

#### `DateButtons`
Yesterday / Today / Calendar picker for transaction forms.

```swift
// As safe-area bottom bar:
.dateButtonsSafeArea(selectedDate: $date, onSave: { saveDate($0) })
.dateButtonsSafeArea(selectedDate: $date, style: .save, onSave: { save(on: $0) })   // 9.33.0
```

`style: .days` (the default) is three buttons that pick the day and save at once. `style: .save`
(9.33.0) is the day in a menu ("Today ⌄": today, yesterday, the calendar) and a filled "Save" in the
rest of the line, in the same height: picking a day changes the date only. For people who have not
learned that the day buttons save; do not switch it under someone who has.

Use for: transaction entry/edit forms only. For other date fields use `UniversalRow(accessory: .date)`.

#### `CurrencyPickerMenu` *(1.10.0)*
The currency of an amount as a filter chip, "₸ ⌄", that opens a menu of the given currencies (sorted by name, the chosen one checked) and, with `onCustomize`, a "Customize…" item (`currency.customizeAction`) under a divider. Which currencies to offer stays the caller's. Tenra: `CurrencySelectorView` (account currencies + quick picks, the customize sheet) is an adapter.

```swift
CurrencyPickerMenu(selection: $currency, currencies: ["KZT", "USD", "EUR"]) { showsQuickPicks = true }
```

#### `CurrencyAmountInput` *(1.10.0)*
The amount at the top of an add sheet: the 56 pt `AmountInput` (or `CalculatorAmountDisplay` with a `calculatorModel`), the "≈ 1 234 ₸" line when the amount is in another currency, the `CurrencyPickerMenu`, and the error in red. Tenra: `AmountInputView` is an adapter.

```swift
CurrencyAmountInput(amount: $amountText, currency: $currency, baseCurrency: "KZT",
                    equivalentCurrency: account.currency,   // optional (1.14.0)
                    currencies: ["KZT", "USD", "EUR"], errorMessage: error)
```

`currencyPlacement: .trailing` (9.28.0) stands the chip beside the amount in place of under it: about 48 pt shorter, for a form over a keypad (Tenra's transfer and entry forms). The digits stay in the middle of the line whatever is typed, and the chip hangs after them (9.31.0; before, the two were centred together); a long amount shrinks to leave the chip its place, and as much room before the digits. At accessibility text sizes the chip goes under the amount.

The "≈" line (1.14.0):
- **Its currency.** `equivalentCurrency`, such as the currency of the account the amount goes to; `baseCurrency` when the amount is already in it; no line when the amount is in both. Without `equivalentCurrency` (the default) the line is in `baseCurrency`, as before. With the account's currency this is the rule of Tenra's saved transaction rows: USD typed for a EUR card shows "≈ €" (before, "≈ ₸" while typing and "≈ €" once saved), EUR typed for it "≈ ₸".
- **Converting.** Through `DesignKitCurrencyConverter` (`convertSync`, then `convert`). Typing waits for a 0.3 s pause and keeps the previous value until the new one comes, so the number changes in place. A new line or new currencies convert at once: with `convertSync` the value shows in the same frame, otherwise a spinner until a rate comes; a value for the previous currencies is never shown. One conversion runs at a time and the latest input wins: a slower, older conversion that comes back later is dropped (before, it could overwrite the newer value).
- **No rate.** The line disappears, rather than keep the previous, now wrong number (before, it kept it, and spun forever without a converter).

The logic is `CurrencyEquivalent.swift` (internal), unit-tested in `CurrencyEquivalentTests`.

#### `CurrencyList` *(1.10.0)*
Every `CurrencyInfo` currency to pick from: "Popular", then all, in cards (a `ScrollView`, so it can sit in a scroll view of its own), white on the grey grouped background as every grouped list *(7.1.0; grey cards on the screen's white before)*, each row code, name and symbol, the chosen one checked, with a search in the navigation bar's drawer. `CurrencyList(selection: code) { code in … }`; the screen around it is the caller's. Tenra: `CurrencyListContent` (Settings, onboarding) is an adapter.

#### `CurrencyRow` *(3.6.0)*
One currency: the code (bodyEmphasis) over its name (bodySmall), the symbol, and a `SelectionIndicator` (5.2.0): the filled check in the accent when chosen, an empty circle otherwise; `isLocked: true` (an account's own currency, not for this list to change) shows the check in the tertiary grey. The row `CurrencyList` draws; no padding of its own (a `List` insets it). Wrap it in a `Button` with `.buttonStyle(.plain)` to make it pick. Tenra: the quick-access currency list. No skeleton: local data.

#### `IconPicker` / `IconCatalog` *(1.10.0)*
An icon picker sheet with its own navigation bar: SF Symbols from `IconCatalog` (DesignSupport; about 550 symbols available on iOS 26 in 18 groups, "Frequently Used" first, a search across 11 languages through concepts, group titles and Apple's keywords; data generated by `scripts/generate_icon_catalog.py`), and, when the app sets `DesignKitLogoCatalog`, a logos tab (sections, search, the typed name tried as a domain). *8.5.0:* when the app sets `DesignKitIconPhotos.save`, a Photo tab: the photo library (`PhotosPicker`), the picture read at 2048 px off the main actor, `SquareImageCropper` full screen, then `save` keeps the square and returns the icon (an error line under the button when it can't); a picture picked before (`DesignKitIconPhotos.isPhoto`) shows on that tab, which the sheet opens on. Picking closes it. `IconPicker(selection: $icon, allowsLogos: false)` for symbols only (no logos, no photo). Tenra: `IconPickerView` is an adapter; its brand registry feeds the hook.

#### `SquareImageCropper` *(8.5.0)*
Crops a picture to a square for an icon of the person's own: `SquareImageCropper(image:outputSize: 512) { cropped in … } onCancel: { … }`, with its own navigation bar (✕, ✓). The picture fills the square to start (its shorter side); a drag moves it and a pinch zooms it (1× to 6×), clamped so the square stays covered; outside the square the page is veiled (`bgBase` at 72 %), the square has a thin outline and `AppRadius.lg` corners. `downsampled(_:maxPixelSize:)` (nonisolated) reads library data upright at 2048 px; `crop(_:square:scale:offset:outputSize:)` is the pure crop (`SquareImageCropperTests`). Used by `IconPicker`'s Photo tab.

---

#### `ChipPicker` *(0.4.0)*
One or none from a horizontally scrolling row of chips; tapping the selected chip clears it.

```swift
ChipPicker("Weather", options: Weather.allCases, selection: $draft.weather) { $0.title }
```

Chips use `filterChipStyle(isSelected:)`. A fixed 2–4 way switch → `SegmentedPicker`; a
filter that opens a menu → `UniversalFilterButton`.

`allTitle:` *(2.8.0)* puts an "All" chip in front, selected while nothing is picked; tapping it
clears the selection (one or several). Dalada: the place-type filter. For chips that scroll
under the screen edges, give the picker `.contentMargins(.horizontal, AppSpacing.lg, for: .scrollContent)`.

`inset:` *(3.1.0)* is the same inside a card: the caption and the first chip start at the
inset, the chips still scroll to the card's edge. In a `FormSection` pass the card's padding:
`ChipPicker("Bite", options: …, selection: $bite, inset: AppSpacing.lg) { … }` (Dalada's
check-in conditions, a place's info, the map layers).

Several at once (0.6.0): pass a `Binding<Set<Option>>`; optional `systemImage:` per chip.

```swift
ChipPicker(options: PlaceType.allCases, selection: $types, systemImage: { $0.systemImage }) { $0.title }
```

#### `GlassActionMenu` *(2.3.0)*
A floating Liquid Glass button that flows open into a column (or row) of glass actions and
melts them back in; the morph is the system's (`glassEffectID` in one `GlassEffectContainer`).
An action closes the menu after it runs. VoiceOver: each action's title; the button reads
"Actions" / "Close" (keys `menu.open`, `menu.close`).

```swift
GlassActionMenu(items: [
    .init("Scan a receipt", systemImage: "doc.viewfinder") { scan() },
    .init("Expense", systemImage: "minus") { addExpense() },
])
```

#### `DSButton` *(2.0.0)*
The button of the design system (§2, Buttons): a title with an icon, appearance × role × size,
a shape, full width or the label's own, a loading state that keeps the width and blocks taps.
A press plays a light haptic (a warning one for `.destructive`).

```swift
DSButton("Save", fullWidth: true, isLoading: isSaving) { Task { await save() } }
DSButton("Delete", systemImage: "trash", role: .destructive) { delete() }
DSButton("Next", systemImage: "arrow.right", iconPlacement: .trailing, appearance: .secondary) { next() }
DSButton("Close", systemImage: "xmark", iconPlacement: .only, appearance: .secondary) { close() }

// Actions under a detail screen's hero: tiles that share the row.
HStack(spacing: AppSpacing.md) {
    DSButton("Edit", systemImage: "pencil", iconPlacement: .top) { edit() }
    DSButton("Delete", systemImage: "trash", iconPlacement: .top, role: .destructive) { delete() }
}
```

- `iconPlacement: .top` draws a tile: the symbol (24 pt) in a Liquid Glass circle
  (`DSButtonMetrics.tileCircle`, 64 pt; filled with the role's colour for `.primary`, clear for
  `.secondary`, whatever the app's surface) with a two-line `caption` medium title under it,
  centred in the width it is given (9.16.0).
- `.only` shows the symbol alone; the title is its VoiceOver label.
- The label takes the font around it, like a SwiftUI `Button`.
- Replaced `LoadingButtonLabel`, `BulkDeleteButton` and `EntityActionButton` (removed in 3.0.0).

#### `SelectionIndicator(isSelected:tint:)`
Check circle for multi-select and checklist rows, and since 5.2.0 the trailing mark of every
choice list (`UniversalRow(accessory: .checkmark)`, `CurrencyRow`): a filled check on the picked one, an empty circle on
the others. The row carries the label and the `.isSelected` trait. `tint` (0.4.0, default accent) colours the filled check: `AppColors.Status.positive`
for a done checklist item, `textTertiary` for one that is already owned and disabled.

#### `SelectableBalanceCard` *(1.5.0)*
One option of a "pick a balance" list: a full-width card with `Icon` (44 pt), the name (body, secondary) and the amount (body semibold), outlined in `AppColors.accent` (2 pt, `gentleSpring`) when `isSelected`, `.bounce` on press, `.isSelected` trait. `newAmount:` (9.28.0) shows what the balance becomes while an amount is typed, "48 200 ₸ → 38 200 ₸" on the balance's own line (the card keeps its height): the balance regular and secondary, the new one semibold; a pair too long for the card is set in bodySmall, then only "→ 38 200 ₸" stays. A balance this change takes below zero is in `Text.warning` with a warning sign before it. Tenra: `AccountRadioButton` (balance from its store) is an adapter.

#### `ProgressRingTile` *(1.5.0)*
A picker-grid tile: the name (bodyEmphasis, one line) over a 64 pt Liquid Glass circle with the symbol (h2) in `color`, the glass tinted with `color` at 30% when `isSelected`, and an optional 4 pt `ProgressRing` (72 pt) around it. As tall with a ring as without, so grid rows line up. VoiceOver label and hint at the call site. Tenra: `CategoryChip` (category style lookup) is an adapter.

#### `ProgressRingTileGrid` *(1.10.0)*
`ProgressRingTile`s in a `LazyVGrid` (rows 32 pt apart, columns 16), each with its amount under it (bodySmall, primary) and, when there is one, its limit under that (secondary). Columns: as many 108–180 pt columns as fit (four on an iPhone), or exactly `columns`. Items are `ProgressRingTileGridItem(id:title:systemImage:color:progress:amount:limit:accessibilityLabel:accessibilityHint:)`; the id is the tile's zoom-transition source in `transitionNamespace`; `onTap` gets the item. The empty state is the caller's (`EmptyCard`). Tenra: `CategoryGridView` (categories, budgets, the empty card) is an adapter. Skeleton: `ProgressRingTileGridSkeleton(count:columns:)`.

### Feedback & Status Components

#### `.dsRefreshable` / `RefreshIndicator` *(8.21.0)*

Pull to refresh in every app, with the same closure as `.refreshable`, on the `List` or
`ScrollView` itself: `List { … }.dsRefreshable { await store.reload() }`. The system's
`.refreshable` does the work (the trigger, holding the content while loading, the haptic,
VoiceOver, ⌘R on a Mac); its spinner is hidden app-wide (`UIRefreshControl.appearance()
.tintColor = .clear`, the first time the modifier is used). Over the scroll view
`RefreshIndicator` draws mercury: black liquid runs out of the Dynamic Island as the person pulls
(the thread thins and drips into a pool), turns the accent from 18 pt below the island, breaks into
six beads that circle while the action runs (at least 0.6 s) and flows back into the island when it
returns (1 s), the island springing as it swallows. No glow in dark mode: the black part melts
into the page, so the beads seem to appear out of the island.

- **Where it comes from**: the island of an iPhone that has one (its frame estimated from the
  window's top safe area: there is no API) when the scroll view starts at the screen's top; the
  top edge, all accent, otherwise (a notch, landscape, an iPad, a Mac, a sheet, under a header,
  and *(9.3.0)* an iPhone app in a window that does not fill an iPhone's screen: built with the
  iOS 27 SDK it runs on an iPad in a window of any size, its idiom still `.phone`).
- **On a coloured hero** (`\.heroTone == .onColor`) the beads cast a soft shadow (black 30%,
  4 pt, 2 pt down), not the thread at the island.
- **Reduce Motion** and `.designKitMotion(false)`: an 18 pt accent ring that fills with the pull
  and turns while loading.
- **Under the navigation bar**: a plain overlay, the title and the bar's buttons on top of the
  thread (the owner's choice).
- **Cost** *(8.23.0)*: it draws for a pull a finger makes (followed back to the top when the finger
  lets go) and while the action runs and flows back, at 60 fps at most; a fling that bounces past
  the top draws nothing, and at rest there is no canvas and no gradient over the screen's top.
- `RefreshIndicator(phase:source:)` draws a fixed `RefreshPhase` (`.idle`, `.pulling(progress:
  elapsed:)`, `.refreshing(elapsed:)`, `.finishing(elapsed:)`) from `.automatic`, `.island` or
  `.topEdge`: the Gallery and the snapshots. The shape is `RefreshDropletGeometry`, the timing
  `RefreshPhaseClock` (both unit tested).
- The apps' lint fails on `.refreshable` (`system-refreshable`, 9.0.0).

#### `LoadMoreFooter` / `.onReachEnd` *(4.1.0)*
The end of a list that loads in pages. `LoadMoreFooter(state:rows:onLoad:placeholder:)` goes
after the rows: in `.more` it asks for the next page (`onLoad`, async) as soon as it scrolls
into view; in `.loading` it shows `rows` placeholders (`SkeletonRow()` by default, or the rows'
own skeleton: `ReviewCardSkeleton()`, `PhotoGridSkeleton()`); in `.failed(message:)` the reason
(or "Couldn't load more") with Retry (`.dsButton(.secondary)`); in `.end` nothing. In a `List`
it hides its separator. The app maps its own flags to `LoadMoreState` and keeps one request in
flight (`onLoad` may come again while a short page leaves the footer on screen).
`.onReachEnd(of:in:threshold:perform:)` on a row asks a few rows before the end, for a feed of
tall cards. Strings: `loadMore.failed`, `common.retry`. No skeleton of its own: it is the
loading state. Dalada: reviews, threads, photos, the feed, a person's trips; Tenra: History.

```swift
List {
    ForEach(reviews) { ReviewRow(review: $0) }
    LoadMoreFooter(state: loadState, onLoad: loadMore) { ReviewCardSkeleton() }
}
```

#### `PendingItemCard` *(3.6.0)*
Something made offline that is not on the server yet: its title (with a symbol) and a running "5 min" on the trailing edge, then the status: "waiting to upload" (warning) or "couldn't upload" (destructive) with the reason and Retry / Delete (`.dsButton(.secondary)`; Delete asks first in a confirmation dialog), then the item's own content (`@ViewBuilder`), in a glass card that pads itself. `onRetry` and `onDiscard` are async: the queue stays in the app. `date: nil` shows no time; `discardConfirmation:` words Delete's question for the item ("Delete the trip and its track?", `pending.discard.confirm` by default). Strings: `pending.waiting`, `pending.failed`, `common.retry`, `pending.discard`, `pending.discard.confirm`. Dalada: its queued trips and reports. Skeleton: `PendingItemCardSkeleton(contentLines:)`.

```swift
PendingItemCard(title: trip.title, systemImage: trip.activity.systemImage, date: trip.startedAt,
                state: failure.map { .failed(message: $0) } ?? .waiting,
                onRetry: { await sync.retry(trip.id) }, onDiscard: { await sync.discard(trip.id) }) {
    MetaLine([.text(distance), .text(duration)]).font(AppTypography.caption)
}
```

#### `StatusBanner` *(1.7.0)*
A notice that stays in the layout, built like `RecommendationBox` (icon, wrapping text, a tinted `AppRadius.md` box) and coloured by status: `status:` `.info` / `.positive` / `.negative` / `.warning` / `.neutral` (icon and `AppColors.Status.*Pale` box), `style:` `.standard` (bodySmall, on a screen) or `.compact` (caption, inside a card). With an `action` it is a `.bounce` button with a `DisclosureChevron`. VoiceOver reads it as one element. For a message that comes and goes use `MessageBanner`; for one line under a field, `InlineStatusText`.

```swift
StatusBanner("Card expires on 30 Nov", status: .warning)
StatusBanner("Statement is ready", status: .info) { showStatement() }
```

#### `Tooltip` *(2.0.0)*
A short value or hint in an opaque bubble (`Background.elevation3`, a soft shadow,
`AppRadius.md`) with a tail pointing at its target: the amount over a tapped bar
(`HeroBarPair`), a one-line explanation over a control.

```swift
bar
    .overlay(alignment: .top) {
        if isSelected {
            Tooltip(amountText).tooltipAnchor(.top)          // the tail touches the bar's top
        }
    }
    .zIndex(isSelected ? 1 : 0)                              // over the neighbouring bars

Tooltip("Last month", arrowEdge: .top).tooltipAnchor(.bottom) // below its target
Tooltip { Text(amount).font(AppTypography.numbers(AppTypography.bodySmall.bold())).foregroundStyle(tint) }

cornerButton.overlay(alignment: .bottom) {                    // a button in the trailing corner
    Tooltip("Map layers", arrowEdge: .top, arrowAlignment: .trailing).tooltipAnchor(.bottom)
}
```

Opaque so it reads over whatever it covers; in an overlay so it never moves the layout. No
skeleton: it shows a value already on screen, on a tap. *(5.5.0)* `arrowAlignment:` puts the tail
by the bubble's `.leading` or `.trailing` corner (12 pt in, past the corner's curve) for a target
by that edge of the screen: the bubble runs on to the side with room, and a centred overlay
(`.overlay(alignment: .top)` / `.bottom`) still puts the tail over the target's middle. A tour
over the real screen is `.spotlight`, which keeps its message off the edges by itself. A hint
longer than the bubble's widest, 280 pt, wraps into lines (5.5.0; it ran on in one line past the
screen); a value in one line stays one line.

#### `InfoTip` *(8.9.0)*
An ⓘ after the name of a value; a tap opens a popover with a sentence or two on what it means or
how it is counted. `Tooltip` is a value over what was tapped; this is an explanation the person
asks for.

```swift
Text("Health score").infoTip("Savings, debts and limits, from 0 to 100.", title: "Health score")
HStack { Text("Rolling average"); InfoTip("The last 30 days, recomputed nightly.") }
```

The glyph is `AppIconSize.sm` in `Text.secondary` (white on a hero's colour), its target 44 pt
without taking room; on iPhone the popover stays a popover (`presentationCompactAdaptation`).
VoiceOver: "About <title>" or "More information" (`infoTip.about`, `infoTip.label`). No skeleton:
it explains, it shows no data. On a counter of a `StatsStrip`, the item's `info:` *(8.19.0)*.

#### `MomentOverlay` / `MomentPresenter` *(8.18.0)*
A big moment of success over the whole screen, without a card (the owner's decision for Tenra's
assistant): a goal reached, a debt settled, a month inside the budgets, an accessory earned. The
screen behind dims and blurs (`.regularMaterial` under `AppColors.Background.scrim`, edge to edge);
the hero, any view the host sizes (Tenra: a `ParticleCreature` with a mood, a gesture and a line),
grows in at the centre from 60 % on `AppAnimation.expressive`; the title (`h2`), a line or two
(`body`, secondary), an optional reward and the buttons rise in after it (`.riseIn`'s 12 pt and
4 pt blur on `AppAnimation.smooth`, 0.1 / 0.18 / 0.24 s later). `celebrates: true` bursts
`.celebration` confetti behind the hero with the success haptic; otherwise a light tap.

```swift
MomentPresenter.shared.present(onDismissed: { moments.next() }) {
    MomentOverlay(
        title: "Goal reached",
        message: "A new bike: 250 000 saved.",
        celebrates: true,
        primary: MomentAction("See the goal") { router.open(goal) },
        dismissTitle: "Close"
    ) {
        ParticleCreature(mood: .celebrating).frame(width: 220, height: 220)
    } reward: {
        AccessoryPreview(accessory)      // optional: what the moment gives
    }
}
```

- **Buttons**: the primary one (`DSButton(.primary)`) over the dismiss one (`.flat`), full width
  at the bottom inside the safe area; without a primary the dismiss button is the filled one.
- **Every close plays the exit first** (everything fades on `AppAnimation.snappy`, the hero
  shrinks to 92 %), then runs `primary.action` for the primary button or `onDismiss` for any
  other close: the dismiss button, a tap on the scrim outside the hero and the buttons (the
  text counts as scrim), a swipe down (the content follows the finger; from the top only when it
  scrolls) and VoiceOver's escape.
- **Over the whole app**: `MomentPresenter.shared.present` puts it in a `UIWindow` of its own on
  the foreground-active scene, at `.alert - 1` (above the app's windows, so over its sheets, tab
  bar and navigation; below system alerts and an app lock at `.alert + 1`), with a clear
  `UIHostingController` root, the app window's `overrideUserInterfaceStyle` (else its root
  controller's) and `DesignKitTheme.accent` as its tint. It is visible only while a moment is up
  and never key; a close removes it, then runs the button's action (which may navigate or open a
  sheet), then `onDismissed`. One at a time: `present` returns false while a moment is up or
  with no foreground-active scene. `dismiss()` removes it at once, without the exit or any
  callback (the app going to the background). The blur is a material on the window's scrim, so
  it blurs the app's windows under it: to be checked on a device.
- **Inline**: a host may show it itself (the Gallery, a snapshot); it plays its exit and calls
  the action, and the host removes it.
- **Accessibility**: modal (`.isModal`, `accessibilityViewIsModal` on the window), focus moves in
  (screen changed), the title and the message are announced (`AccessibilityAnnouncer`), the
  title is a header, the hero is one element read with the title after its own label.
- **Reduce Motion / `.designKitMotion(false)`**: it comes and goes by opacity only, no pop, rise,
  shrink or confetti; the haptics stay.
- **Layout**: centred vertically, at most 480 pt wide; the hero, text and reward scroll when they
  do not fit (the largest text sizes, a small phone), the buttons stay at the bottom.
- Only good news, one at a time. A warning, an error or something to act on is a `StatusBanner`,
  a `MessageBanner` or an alert. No strings of its own; no skeleton (it shows no data that loads).

#### `MessageBanner`
Transient animated feedback banner.

```swift
MessageBanner.success("Saved successfully")
MessageBanner.error("Failed to load")
MessageBanner.warning("Low balance")
MessageBanner.info("Sync completed")
```

Show it with `.messageBanner($message, type:)` *(8.27.0)* on the screen that keeps the message:
the banner comes at the top of the screen over the whole app, an open sheet, the tab bar and
navigation included, in a window of its own the size of the banner (touches beside and under it
reach the app). It goes after four seconds (six with an action, `duration:`; nil keeps it) or on
a swipe up, and sets the message back to nil. One banner at a time across the app: a new message
replaces the one up. From code, `MessageBannerPresenter.shared.show(_:duration:onDismissed:)`;
not in an app extension.

```swift
@State private var errorMessage: String?

errorMessage = "Payment failed."                 // in the catch block

.messageBanner($errorMessage, type: .error)      // on the screen
.messageBanner($deletedTrip, type: .info, actionTitle: "Undo") { restore(); deletedTrip = nil }
```

Inside one view only, under a sheet that is open, the banner can still go in an overlay of its
own, cleared after a while:

```swift
@State private var errorMessage: String? = nil

// In catch block:
errorMessage = "Payment failed."
Task {
    try? await Task.sleep(for: .seconds(4))
    errorMessage = nil
}

// In body:
.overlay(alignment: .top) {
    if let msg = errorMessage {
        MessageBanner.error(msg)
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, AppSpacing.sm)
            .transition(.move(edge: .top).combined(with: .opacity))
    }
}
.animation(AppAnimation.gentleSpring, value: errorMessage)
```

#### `InlineStatusText`
Persistent inline validation/hint text.

```swift
InlineStatusText(message: "Amount must be positive", type: .error)
```

Use for: persistent form validation. NOT for transient post-action feedback (use `MessageBanner`).

#### `MessageBanner(message:type:actionTitle:action:)` *(0.6.0)*
Banner with a trailing action — "Undo" after a delete, "Retry" after a failure (snackbar). The
action does not dismiss the banner; clear your message state in it.

```swift
MessageBanner(message: "Trip deleted", type: .info, actionTitle: "Undo") { restore(); message = nil }
```

#### Component skeletons *(1.10.0)*
Every component that shows data has a skeleton, named after it (`BalanceCard` → `BalanceCardSkeleton`) and declared at the end of the component's file, so a layout change and its skeleton are edited together. Show it while the data loads, in the component's place:

```swift
if let accounts {
    ForEach(accounts) { AmountRow(…, style: .list) }
} else {
    ForEach(0..<3, id: \.self) { _ in AmountRowSkeleton(style: .list) }
}
```

To end loading softly (2.3.0), `SkeletonReveal` swaps the two with the content coming into focus
from a light blur (a cross-fade under Reduce Motion):

```swift
SkeletonReveal(isLoading: balance == nil) {
    BalanceCard(…)
} skeleton: {
    BalanceCardSkeleton()
}
```

**The corner rule.** A skeleton keeps its component's container and corner as they are: a card skeleton is the same glass card (`cardStyle`, the card's radius), a pale box (`RecommendationBox`, `StatusBanner`) keeps `AppRadius.md`, a chip keeps the chip's `AppRadius.xl`, a badge, pill or switch is a capsule, an icon keeps its `IconStyle` shape (`IconSkeleton(style:)`), a progress track keeps its corner (`AppRadius.xs` for `LinearProgressBar`, the round caps of rings and gauges, the segment corners of milestone gauges and bar pairs). A shape whose component has no corner of its own (a line of text, an amount, a chart's plot area, a star) takes the soft corner, `AppRadius.soft` (12 pt; a line of text gets fully round ends). `Skeleton` and `SkeletonText` use it by default since 1.10.0 (before: `AppRadius.xs`).

**Shimmer.** One band sweeps a whole skeleton (a shimmer inside another one is off). `.skeletonShimmer(false)` stops it under a view (snapshot tests do this); Reduce Motion stops it too. Each skeleton is one VoiceOver element that reads "Loading" (`skeleton.loading`).

| Component | Skeleton |
|---|---|
| `BalanceCard`, `SelectableBalanceCard`, `HoldingCard` (8.2.0), `FinanceCard`, `CashFlowCard` (also its own loading state), `TotalsCard`, `ComparisonCard`, `InsightsStatCard`, `StatTile`, `RecurringPaymentCard`, `RecommendationBox` | `…Skeleton` (`TotalsCardSkeleton(count:showsTitle:amountFont:)`, `FinanceCardSkeleton(showsTrailing:)`, `HoldingCardSkeleton(showsSparkline:)`, `RecommendationBoxSkeleton(lines:)`) |
| `LimitProgressCard`, `TargetProgressCard`, `PayoffProgressCard`, `ScoreCard`, `ScoreGaugeCard`, `MetricCard`, `WeightBreakdownCard`, `CalculationCard`, `ProgressRingTile`, `ProgressRingTileGrid` | `…Skeleton` (`ScoreGaugeCardSkeleton(style:)`, `MetricCardSkeleton(chartPlacement:)`, `WeightBreakdownCardSkeleton(segments:)`, `CalculationCardSkeleton(rows:showsHero:)`) |
| `UniversalRow` | `UniversalRowSkeleton(config:iconStyle:titleFont:showsSubtitle:trailing:)` |
| `UniversalRow`'s accessories (7.0.0) | `UniversalRowSkeleton.navigationSettings`, `.toggleSettings`, `.actionSettings`, `.menuPicker`, `.datePicker`, `.checkmark(iconStyle:)` (a stepper or picker row is `.menuPicker`, the same shape), `.slider(showsHint:config:)`, `.info(showsIcon:)`, `.colors(swatches:)` |
| `ItemRow` (3.6.0) | `ItemRowSkeleton(style:showsLeading:showsDetail:metaLines:verticalPadding:)` |
| `PendingItemCard` (3.6.0) | `PendingItemCardSkeleton(contentLines:)` |
| `NoticeCard`, `PickerCarousel` (4.14.0); a `FormSection` (5.0.0) | `NoticeCardSkeleton(leadingSize:showsAction:)`, `PickerCarouselSkeleton(pictureSize:)`; a `FormSection` of its rows' skeletons (`ItemRowSkeleton`, …; `FormSection(style: .glass)` in 5.x to 7.x, `ListCardSkeleton` until 5.0.0) |
| `RatingSummary` (4.1.0) | `RatingSummarySkeleton(maximum:)` |
| `SearchSuggestionRow` (3.5.0), drawn by `.dsSearchSuggestions` while `isLoading` | `SearchSuggestionRowSkeleton(showsSubtitle:)` |
| `AmountRow` (2.1.0) | `AmountRowSkeleton(style:showsRing:showsDetail:)` |
| `NetAmountRow`, `ScheduleRow` | `…Skeleton` |
| `LineChart`, `BarChart`, `ChartSwitcher`, `HeroSparkline`, `HeroValueChart`, `ElevationProfile`, `Sparkline`, `OrbChart` | `…Skeleton` (`series: 2` on the first three for the banner of two series, 8.3.0) |
| `ChartSelectionBanner` (8.3.0: always shown above `LineChart` and `BarChart`) | `ChartSelectionBannerSkeleton(values:)` |
| `CalendarHeatmap` (8.3.0) | `CalendarHeatmapSkeleton(weeks:)` |
| `LinearProgressBar`, `ProportionBar`, `MiniProportionBar`, `AmountComparisonBar`, `HeroProportionBar`, `ProgressRing`, `MiniDonut`, `MiniHalfGauge`, `HeroHalfGauge`, `MiniMilestoneGauge`, `HeroMilestoneGauge`, `MiniBarPair`, `HeroBarPair`, `MiniBars` | `…Skeleton`, with the component's size parameters (`HeroHalfGaugeSkeleton(style: .bleed)`, 4.2.0) |
| `Icon` | `IconSkeleton(style:)` / `IconSkeleton(size:)` |
| `Avatar`, `AvatarGroup`, `HeroSymbol`, `PackedCircleIcons` (`style:` for its shelf, 4.4.0, or orbit, 3.3.0), `Badge`, `TrendBadge`, `StatusIndicatorBadge`, `StatusBanner`, `Rating`, `ChipPicker` | `…Skeleton` |
| `FormattedAmountText`, `ConvertedAmount`, `SpentBudgetText`, `AmountPercentage` | `FormattedAmountTextSkeleton(font:width:)`; `RedactableAmount(isLoading: true)` draws one itself |
| `HeroSection`, `SectionHeader` (every style) | `HeroSectionSkeleton`, `SectionHeaderSkeleton(style:showsTrailing:showsIcon:)` |
| `ExpandableText`, `ActivityTimeline`, `MonthCalendar` | `…Skeleton` |
| `PersonRow`, `CommentRow`, `ThreadCard`, `ReviewCard`, `AchievementMedal`, `AchievementTile`, `AchievementProgressRow`, `UnlockMedal` (9.5.0), `TrophyCup` (9.8.0), `TrophyShelf` (9.6.0), `ChecklistRow`, `ChecklistSummaryRow`, `StatsStrip`, `StreakCard`, `ThumbnailCard`, `ThumbnailRow` (1.12.0) | `…Skeleton` (`UnlockMedalSkeleton(size:)`, `TrophyCupSkeleton(size:)`, `TrophyShelfSkeleton(count:columns:style:showsSummary:)`, `StatsStripSkeleton(count:)`, `AchievementTileSkeleton(medalSize:)`, `ThumbnailCardSkeleton(width:)`, `PersonRowSkeleton(showsSubtitle:style:)`) |
| `RemotePhoto` (3.1.0) | `RemotePhotoSkeleton()`: fills the frame; the container gives the corner |
| `PhotoTile`, `PhotoStrip`, `PhotoGrid`, `PhotoCarousel`, `ShareCardFrame` (and `ShareCardSheet` while it loads), `LiveSessionBar`, `DownloadRow`, `ArticleBody` (2.8.0) | `…Skeleton` (`PhotoTileSkeleton(size:cornerRadius:)`, `PhotoStripSkeleton(count:size:)`, `PhotoGridSkeleton(count:columns:style:)`, `ShareCardSkeleton(format:)`, `ArticleBodySkeleton(paragraphs:)`) |
| `WalletCard` (9.25.0) | `WalletCardSkeleton(layout:)` |
| `OverlayLineChart` (9.34.0) | `OverlayLineChartSkeleton(height:showsAxis:)` |
| `PaymentCard`, `SpendPaceChart` (9.17.0) | `PaymentCardSkeleton()`, `SpendPaceChartSkeleton()` |
| `TransferRoute`, `SplitEditor`, `UpcomingPayments`, `ReceiptCard` (9.19.0) | `TransferRouteSkeleton()`, `SplitEditorSkeleton(rows:)`, `UpcomingPaymentsSkeleton(showsWeek:)`, `ReceiptCardSkeleton(lines:)` |
| `TransactionRow`, `OptionCardPicker`, `StreamingText`, `SnapCardPicker` (2.9.0) | `…Skeleton` (`TransactionRowSkeleton(showsDetails:)`, `StreamingTextSkeleton(font:)`, `SnapCardPickerSkeleton { the card's skeleton }`, `OptionCardPickerSkeleton()`, 6.0.0) |

**No skeleton, on purpose:** views that show no data that loads. Inputs and controls (`AmountInput`, `CurrencyAmountInput`, `CurrencyPickerMenu`, `EditableHero`, `AnimatedTitleInput`, `FormTextField`, `MessageComposer`, `CalculatorKeypad`, `CalculatorAmountDisplay`, `AmountDigitDisplay`, `TagInput`, `RatingPicker`, `ReactionButton`, `SegmentedPicker`, `DateButtons`, `UniversalFilterButton`, `ChartZoomControls`, `AmountVisibilityToggle`, `SlideToConfirm` (9.17.0), `QuickAmountChips` (9.19.0), `DSButton`, which has its own loading state); containers (`FormSection`, `ExpandableSection` (8.25.0), `EditSheetContainer`, `UniversalCarousel`, `OnboardingPager`, `OnboardingPageContainer`: put the skeletons of their content inside); pickers over local data (`IconPicker`, `CurrencyList`, `CurrencyRow`, 3.6.0); `MetaLine` (3.6.0, a line inside a row that has the skeleton); `LoadMoreFooter` (4.1.0, the loading state itself); `PhotoViewer` (full screen over photos already shown; the app's image view shows its own loading); `DateRangePickerSheet`, `PagerArrows`, `ProgressOverlay` and `.cascadeIn` (2.9.0: an input, a container, a status and a motion); `AmountEntrySheet` and `VoiceOrbButton` (4.14.0: an input and a control); `.holdsUnsavedChanges` and `.backSwipeFromEdge` (9.29.0); `ActionRowLabel` (3.1.0, a label); messages and flows that appear once something is known (`EmptyState`, `EmptyCard`, `MessageBanner`, `InlineStatusText`, `Tooltip`, `PromptSheet`, `NotificationPermissionPrompt`, `ImportProgressSheet`, `OnboardingPage`, `LoopOnboardingHero`, `StepTracker`, `OnboardingStepIndicator`); decoration, effects and layouts (`AuroraBackground`, `EdgeGlow`, `VoiceWave`, `AccentGlow`, `.borderBeam`, `PlusTabLabel`, `CreatureTabLabel`, `CreatureGlyph`, `MessageComposerAccessory`, `DisclosureChevron`, `SelectionIndicator`, `FlowLayout`, `ChipFlow` (8.27.0, the chips' own skeletons inside), `InfoRowLayout`, `CirclePackingLayout`, `AdaptiveColumns` (8.15.0), the modifiers and button styles). A new component that shows data gets its skeleton in the same PR.

#### `SkeletonText` *(1.7.0)*
A text-line placeholder in a given style: `SkeletonText(AppTypography.h4, width: 140)`, `SkeletonText(AppTypography.bodySmall, lines: 2)` (the last of several lines is 60% wide). The line is as tall as the style's own line, so it grows with Dynamic Type; the bar is 70% of it. Shimmers like `Skeleton`. For a component, use its skeleton (above); `.skeleton(isLoading:)` redacts a real view in place, with the system's placeholder shapes.

#### `Skeleton` / `SkeletonRow` / `.skeleton(isLoading:)` *(0.6.0)*
Loading placeholders instead of a spinner: grey shapes in the layout of the content that is
coming, with a slow shimmer (static under Reduce Motion, via `AmbientMotionGate`).

```swift
if isLoading { ForEach(0..<5) { _ in SkeletonRow() } }          // list rows
Skeleton(height: 160)                                       // an image, soft corner
Skeleton.circle(40); Skeleton.capsule(height: 28, width: 80) // 1.10.0
TripRow(trip: trip ?? .placeholder).skeleton(isLoading: trip == nil) // redact a real view
```

`.skeleton` redacts text and images, ignores taps and reads "Loading" to VoiceOver (key
`skeleton.loading`). A stack of standalone shapes is hidden from VoiceOver: add
`.skeletonLoadingLabel()` (0.7.0) to it, or your own `accessibilityLabel`. Use a spinner (`ProgressView()`) only for short, layout-less waits.

#### `StepTracker` *(0.6.0)*
Where the user is in a multi-step flow: numbered circles, done steps checked, current outlined.

```swift
StepTracker(steps: ["Place", "Catch", "Photos", "Review"], current: 1)   // 0-based
```

VoiceOver: "Step 2 of 4: Catch" (key `steps.position`). Tenra's 3-symbol onboarding keeps
`OnboardingStepIndicator`.

#### Permission primers → `PromptSheet`
Our explanation before a system permission alert (HIG "Requesting permission") is a
`PromptSheet` (below) since 2.0.0: `onPrimary` is async and runs the system request while the
main button shows a spinner. `PermissionPrimerView` (0.7.0) was the same layout, a
deprecated wrapper removed in 3.0.0. Show it at the moment of first use (first check-in, first subscription),
not at launch.

```swift
.sheet(isPresented: $asksForPush) {
    PromptSheet(
        systemImage: "bell.badge",
        title: String(localized: "push.primer.title"), message: String(localized: "push.primer.body"),
        primaryTitle: String(localized: "push.primer.allow"), secondaryTitle: String(localized: "push.primer.later"),
        onPrimary: { await requestPermission() },
        onSecondary: {}
    )
}
```

`NotificationPermissionPrompt` (NotificationPermissionView before 2.0) is a `PromptSheet` with
Tenra's `notification.permission.*` texts; the app sets its detent.

#### `OnboardingPager` / `OnboardingPage` *(0.7.0)*
First-launch introduction: swipeable pages with dots, Skip at the top, the page's buttons at
the bottom. The app owns the pages enum and `selection`. Since 2.3.0 each page's `HeroSymbol`
lags behind its page as it swipes (parallax; off under Reduce Motion).

```swift
OnboardingPager(pages: Intro.allCases, selection: $page,
                canSkip: { $0 != .location }, onSkip: finish) { page in
    OnboardingPage(systemImage: page.symbol, title: page.title, message: page.text)
} actions: { page in
    DSButton("Next", fullWidth: true) { next() }
}
```

`OnboardingPage` takes an optional accessory under the text (a card, a sign-in button) and
scrolls at large Dynamic Type. A page whose picture is the app's own (a mascot) gives it in
place of the symbol, `OnboardingPage(title:message:) { size in … }` (9.1.0), sized by the side
the page passes. The content sits in the middle of the page's height in a readable column, and
the pager's buttons keep to the same column; a page at least `AppLayout.readableWidth` wide and
three quarters of it tall (an iPad, a Mac window) draws a 200 pt hero, an `h1` title and an
`h4` message (9.1.0); a phone keeps 140 pt, `h3` and `body`. A data-collection flow inside a `NavigationStack` (Tenra) keeps
`OnboardingPageContainer` + `OnboardingStepIndicator` (`symbols:` since 0.7.0). Its title, message and button sit on an opaque plate of the page colour, with a 32 pt fade above it, and no glow under them (9.13.0): the content scrolling behind never reaches the text. It goes in a `NavigationStack` (the indicator and Skip are toolbar items) and fills the screen: content shorter than it sits at the top, the title and button stay at the bottom (9.16.3).

#### `StatusIndicatorBadge`
Entity lifecycle status icon.

```swift
StatusIndicatorBadge(status: .active, font: AppTypography.h4)
```

Cases: `.active` (green checkmark), `.paused` (orange pause), `.archived` (gray archive), `.pending` (blue clock).

#### `Badge` *(0.4.0)*
Capsule with short text and an optional SF Symbol: a status, a tag or a counter.

```swift
Badge("Seasonal ban", color: AppColors.Status.negative)                       // .tinted: text on a 12 % tint
Badge("3", systemImage: "person.badge.plus", color: AppColors.Status.negative, style: .filled)
```

Use `.tinted` for statuses and tags, `.filled` only for counters that need attention. Icon-only
lifecycle status → `StatusIndicatorBadge`; a change over time → `TrendBadge`. Keep the domain
mapping (status → text + colour) in the app as a small wrapper (Dalada's `RuleStatusBadge`).

#### `TrendBadge` *(0.4.0)*
Direction arrow + signed percent ("↗ +12.4%"), from Tenra's insights.

```swift
TrendBadge(direction: .up, changePercent: 12.4)                                 // .pill
TrendBadge(direction: .up, changePercent: 8, style: .inline, color: AppColors.Status.negative) // up is bad
TrendBadge(direction: .down, changePercent: -3.2, style: .changeIndicator)      // icon over value
```

Default colours: up = `Status.positive` (8.21.0; Tenra's income green before), down = `Status.negative`, flat = `Text.secondary`; pass
`color:` where the direction's meaning flips (expenses). Tenra's `InsightTrendBadge` is an
adapter over it (`InsightTrend` → direction + percent).

#### `EmptyState`
Empty/error state display.

```swift
EmptyState(
    icon: "tray",
    title: "No Transactions",
    description: "Add your first transaction to get started",
    actionTitle: "Add Transaction",
    action: { showAdd = true },
    style: .standard  // or .compact, .error
)
```

| Style | Context |
|-------|---------|
| `.standard` | Full-screen empty state (management views) |
| `.compact` | Inside cards (home summary) |

*(4.13.0)* `EmptyState(title:description:actionTitle:action:) { artwork }` puts any picture in
place of the icon, in the standard style; the title, the description and the button stay as they
are and the picture keeps its own size. Tenra's empty lists show its mascot there, saying a line
and pointing down at the button (leave room over a creature for its words).
| `.error` | Load failures (with pulse icon + retry) |

#### `PromptSheet` *(1.5.0; 2.0.0 the one prompt and permission sheet)*
A short question or a permission request in a sheet: `HeroSymbol` (104 pt disc), the title
(`h2`) and message (`body`) centred, a full-width primary `DSButton` and a secondary one.

```swift
.sheet(isPresented: $showsSurvey) {
    PromptSheet(
        systemImage: "sparkles",
        title: "Enjoying the app?", message: "Your answer helps us decide what to improve next.",
        primaryTitle: "Love it!", secondaryTitle: "Not really",
        onPrimary: { requestReview() }, onSecondary: { openFeedbackMail() }
    )
}
```

- `onPrimary` is async: while it runs, the main button shows a spinner and both are disabled.
- `dismissesOnAnswer` (default `true`): the sheet closes after either answer; `false` leaves it to
  the app (a primer that waits for the system alert's result).
- `detent` (default `.medium`, with a drag indicator); `nil` when the app presents it its own way.
- Before 2.0: a 340 pt sheet with an `h3` title, a `bodySmall` message and a 44 pt symbol
  (`height:` init, removed in 3.0.0). Tenra: `RatingSurveyView` is an adapter; Dalada's primers are
  `PromptSheet(detent: nil, dismissesOnAnswer: false)`.

---

### Display Components

#### `FormattedAmountText`
Currency amount with smart decimal hiding and numeric transition. For a hero amount that should
arrive and change visibly, `LiveAmountText` (2.3.0) wraps it: the digits roll up from zero on
first appearance and a change flashes green or red (skeleton: `LiveAmountTextSkeleton`).

```swift
FormattedAmountText(
    amount: 1234.56,
    currency: "KZT",
    prefix: "-",
    fontSize: AppTypography.h2,
    fontWeight: .semibold,
    color: AppColors.Text.primary
)
```

Use for: ALL display-only amounts — detail view balances, row subtitles, card totals, section headers.

**Sign and unit (1.7.0).** `sign: .always` puts "+" before a positive amount and a true minus "−" (U+2212) before a negative one, for changes of money ("+5 000 ₸", "−1 200,50 ₸"); `.never` draws the absolute value; `.automatic` (default) is the 1.x behaviour. With a sign, `prefix` follows it. `currencyDisplay`: `.symbol` (default, "1 200 ₸"), `.code` ("49,90 USD", for foreign currencies or shared symbols), `.systemImage("star.fill")` (points, miles, bonuses), `.numberOnly` (a header names the currency). The compact forms ("1,2 млн") keep the chosen unit.

**Hidden amounts (1.7.0).** `.amountsHidden(_:)` (DesignSupport; environment `amountsHidden`) hides every `FormattedAmountText` below it, and so every card, row and badge built on it: "•••• ₸" (the number and sign go, the unit stays), VoiceOver reads "Hidden amount" (`amount.hidden`). Since 1.8.0 also the legend amounts of `HeroProportionBar` and the tap tooltip of `HeroBarPair`. Amount inputs and chart axes are not hidden. An amount the app writes into its own text reads the environment value and shows `Formatting.hiddenAmount(currency:)` ("•••• ₸"):

```swift
@Environment(\.amountsHidden) private var amountsHidden

Text(amountsHidden ? Formatting.hiddenAmount(currency: code) : Formatting.formatCurrencySmart(total, currency: code))
``` The app keeps the switch (a setting) and applies the modifier near the root; `AmountVisibilityToggle(isHidden:)` is the eye button for it (44 pt target, selection haptic, "Hide amounts" / "Show amounts").

```swift
@AppStorage("hidesAmounts") private var hidesAmounts = false

HStack {
    FormattedAmountText(amount: balance, currency: "KZT", fontSize: AppTypography.h1)
    AmountVisibilityToggle(isHidden: $hidesAmounts)
}
.amountsHidden(hidesAmounts)
```

#### `SectionHeader`
Section header text in three styles, symbols around the title, and an optional action at the end
of the line (1.15.0). SectionHeaderView before 2.0; the card style was DateSectionHeaderView.
8.0.0: one look for a section's title, bold in sentence case (`.default`, even in a `List`'s
header); `.compact`, the small grey uppercase label, is removed (migration-8.0.md).

```swift
SectionHeader("Transactions")                                      // .default: bodyEmphasis, no padding
SectionHeader("Filters").screenPadding()                           // the same title on a screen
SectionHeader("Spending", systemImage: "chart.bar", style: .large) // h3 + accent icon, screen padding
SectionHeader("Yesterday", style: .card) {                         // .default's title on a padded glass card
    FormattedAmountText(amount: 45_000, currency: "KZT", prefix: "-",
                        fontSize: AppTypography.bodySmall, fontWeight: .semibold, color: AppColors.Text.tertiary)
}

SectionHeader("Trips", systemImage: "map") {                       // with an action
    NavigationLink("All") { TripsList() }
}
NavigationLink { TripsList() } label: {                            // a header that leads somewhere
    SectionHeader("Trips", trailingSystemImage: "chevron.forward")
}
```

**Symbols (3.2.0).** `systemImage` (before the title) and `trailingSystemImage` (right after it)
show in every style; before 3.2.0 the icon showed in `.large` only and the other styles dropped
it. Both take the title's font (`.large`'s leading symbol keeps the body size it always had) and
are hidden from VoiceOver. The leading one is the accent; the trailing one the tertiary grey, `imageScale(.small)`, `AppSpacing.xs` after the title. `tint`
colours both. The trailing symbol says what the header does: `chevron.forward` for one that
leads somewhere (wrap the header in a `NavigationLink`), `info.circle` for one that explains.
The end of the line stays the action's.

**`.compact` and `.list` (3.2.0).** `.compact` has no padding of its own, as `.list` had: in a
`List` / `Form` section header the system insets it, on a screen add `.screenPadding()`, the
padding rule of every header but `.large` and `.card`. `.list` was deprecated as a name of
`.compact` (which also gained the action `.list` dropped) and is removed in 4.0.0
([migration-4.0.md](migration-4.0.md)). `.large` still pads itself.

The action is any view (a `NavigationLink` "All", a button, a spinner); it takes
`AppTypography.bodySmall` and sits at the end of the line, inside the style's padding. Title and
action share an `HStack` with the system spacing and a `Spacer(minLength: 0)`, the layout Dalada
built by hand before. Skeleton: `SectionHeaderSkeleton(style:showsTrailing:showsIcon:)`, the
leading symbol a grey circle in the style's font.

`.card` is a transaction list's day header: the label is the app's own ("Today", "Yesterday",
the date), the day's total is the action (DateSectionHeaderView showed it only when above zero,
with a minus; the app decides that now).

#### `ProgressRing`
Circular progress arc for budget consumption.

```swift
ProgressRing(progress: 0.75, size: AppIconSize.Tile.lg, isOverBudget: false)
```

A goal ring (2.3.0): `celebratesCompletion: true` draws a checkmark in at 100 % and plays the
completion moment (a glow and the success haptic) when it gets there. Since 2.3.1 a goal ring is
green at any fill, one hue with depth like `overrideColor`, never the budget's amber and red,
also past 100 %. Off for budgets, where 100 % is not good news.

#### `LinearProgressBar(value:)` *(0.4.0)*
The budget bar's plain form for any progress (downloads, checklists, a followed route):
`value` is a fraction 0…1, no overshoot or forecast. Replaces the system `ProgressView(value:)`
so progress looks the same in every app. Both inits expose the percentage to VoiceOver.

```swift
LinearProgressBar(value: checklist.progress, color: AppColors.Status.positive, height: 6)
LinearProgressBar(value: download.fraction, animatesOnAppear: false)
```

#### `StatTile` *(0.4.0)*
One metric: caption over a large monospaced value. The caller formats the value, units included.

```swift
HStack {
    StatTile(title: "Distance", value: "12.4 km")
    StatTile(title: "Moving", value: "2 h 15 min")
}
StatTile(title: "Catches", value: "7", systemImage: "fish", valueColor: AppColors.accent)
```

Use for counts, distances, durations. A money amount compared with the previous period →
`InsightsStatCard`.

#### `Avatar` *(0.4.0)*
Round avatar: the photo when there is one, otherwise initials on a 15 % tint.

```swift
Avatar(name: profile.displayName ?? profile.username)          // AppIconSize.xxl (40)
Avatar(name: "Ayan Seitkali", size: 64)                         // h3 initials above 48 pt
Avatar(name: name, image: Image(uiImage: photo))
```

Decorative for VoiceOver: put the name in the row next to it. Several faces in a cluster →
`PackedCircleIcons`.

*(9.26.1)* The circle keeps its size at every text size, so its letters do too, and a group's "+N":
nothing to cap at the call site. A wide pair in a small circle ("WM" in 24 pt) is drawn smaller.
*(9.28.1)* "+N" stands in the middle of what the avatar before it leaves of its circle, whole; from
two digits the circle grows a little longer for them.

*(8.27.0)* `status:` puts a dot on the lower trailing edge, on the circle at 45°: `.online`
(`Status.positive`), `.away` (`.warning`), `.busy` (`.negative`, "Do not disturb"), `.offline`
(grey), or `AvatarStatus(color:label:)` of the app's own ("Playing"). A quarter of the avatar, 8
to 16 pt, ringed in `.surfaceBackground` (2 pt, 3 pt from 64 pt) so it cuts into the picture.
VoiceOver reads the status with the avatar (`avatar.status.*`). An app's own round picture takes
it through `.avatarStatus(_:)`; no status draws no dot, so an app that only knows "online" shows
`.online` and nothing otherwise.

```swift
Avatar(name: friend.name, status: friend.isOnline ? .online : nil)
FriendPicture(friend).avatarStatus(friend.isPlaying ? AvatarStatus(color: playing, label: "Playing") : nil)
```

#### `AvatarGroup` *(0.6.0)*
Overlapping avatars with "+N" for the rest; each has a ring in the background colour and,
since 2.0.0, an opaque disc under its pale initials, so the avatar behind does not show through.

```swift
AvatarGroup(names: trip.members.map(\.displayName), accessibilityLabel: "Ayan, Dana and 4 more")
AvatarGroup(names: names, maxVisible: 3, size: 28)
AvatarGroup(trip.members, size: 32) { member in                // photos (5.5.0)
    AppAvatar(name: member.displayName, path: member.avatarPath, size: 32)
}
```

*(5.5.0)* With photos the group takes the app's own avatar view for each person, as `PersonRow`
does: a view over `Avatar(name:image:)` that loads the photo its way (its cache, its signed links)
and shows the initials until then. The group cuts each one to a circle of `size` and rings it;
`avatar` runs only for the visible ones. Hidden from VoiceOver unless you pass
`accessibilityLabel`.

#### `ExpandableText` *(0.6.0)*
Long text clamped to `lineLimit` lines; a More / Less button appears only when it overflows.

```swift
ExpandableText(review.body)
ExpandableText(place.description, lineLimit: 5, font: AppTypography.bodySmall)
```

Keys `text.more` / `text.less` (defaults "More" / "Less").

#### `ExpandableSection` *(8.25.0)*
A part of a screen that opens and closes: a title or a summary line with a chevron, and what opens
under it. For what needs no action now but must stay at hand: Tenra's closed loans under the
active ones, Dalada's trip participants under their avatars. A form's group of rows that opens and
closes is `FormSection(header:isExpanded:)`, on the same line.

```swift
ExpandableSection("Closed", count: closedLoans.count, isExpanded: $showsClosed) {
    ForEach(closedLoans) { LoanCard(loan: $0) }
}

ExpandableSection(isExpanded: $showsParticipants) {
    HStack { AvatarGroup(names: names); Text(names.formatted()) }   // any summary line
} content: {
    ForEach(participants) { row($0) }
}
```

- The whole line is one button: a light tap (`HapticCue.tap`), the chevron (`chevron.down`,
  tertiary) turns up, and the content rises in under it (`.riseIn`; a fade under Reduce Motion).
  The chevron says "opens here", unlike `DisclosureChevron`, which goes to a screen.
- The title (`ExpandableSectionTitle`) is a section header's title (bodyEmphasis, sentence case)
  with the count after it in grey.
- Nothing is clipped. The system's `DisclosureGroup` clips what it opens to animate it, and a
  glass card's glow reaches past its shape, so the clip cut it: both apps drew this by hand.
- VoiceOver: one heading, its value `section.expanded` / `section.collapsed` (defaults
  "Expanded" / "Collapsed").
- The content is laid out top to bottom `spacing` apart (`AppSpacing.md`), the line's distance
  from it too. A container: the skeletons of its content go inside.

#### `MonthCalendar` / `CalendarRange` *(0.7.0)*
Swipeable week strip that expands to swipeable months (tap the header), with markers on the
days things happen. From Tenra's subscription calendar; Dalada can show trips and bans.

```swift
@State private var range = CalendarRange()               // 8 weeks back, 47 ahead, 12 months
@State private var byDay: [Date: [RecurringSeries]] = [:]

MonthCalendar(range: range, itemsByDay: byDay, itemName: \.description) { sub in
    Icon(source: sub.iconSource, size: AppIconSize.md)
} accessory: { period in                                  // visible week or month
    if let total = totals[period] { FormattedAmountText(amount: total, currency: base, ...) }
}
.onAppear { byDay = range.itemsByDay(subscriptions) { sub, interval in sub.occurrences(in: interval) } }
```

Keep the range in `@State`. `CalendarPeriod.interval` ends at the next period's start;
`closedInterval` ends a second earlier for APIs that test `date <= end`. Markers are drawn
`AppIconSize.md` in a circle, up to `maxMarkers` (3), then "+N". Header VoiceOver action:
keys `calendar.showMonth` / `calendar.showWeek`.

#### `ActivityTimeline` *(0.7.0)*
Events top to bottom on a continuous line: check-ins of a trip, history of a record.

```swift
ActivityTimeline(checkins) { checkin in
    TimelineMarker(systemImage: "mappin", color: AppColors.Status.positive)   // or .dot
} content: { checkin in
    VStack(alignment: .leading) { Text(checkin.title); Text(checkin.time).font(AppTypography.caption) }
}
```

Not lazy (put long histories in a `ScrollView` and page the data). Named "Activity" to avoid
SwiftUI's `TimelineView` and WidgetKit's `TimelineEntry`.

#### `RelativeTime` *(8.9.0)*
A time kept current on screen: `.relative` "Just now", "5 min. ago", "3 hr. ago", "Yesterday,
14:20", then the day ("3 Nov", the year in another year; `DesignKitDateFormat.day` when the app
sets it); `.elapsed` "42 sec", "5 min", "1 hr, 2 min"; `.clock` "0:42", "1:02:34" in one-width
digits. Styled as text. `.relative` redraws every 30 s; `.elapsed` when its text changes, every
second for its first minute, then every minute *(8.23.0)*; `.clock` is counted by the system
(`Text(timerInterval:)`, *8.23.0*), its spoken form redrawn as `.elapsed` is. Their formatters are
made once per locale, calendar and style and kept *(8.23.0)*, so a list of rows does not build one
per row.
VoiceOver reads the units in full; `.help` shows the full date on iPad and Mac. The texts alone:
`Formatting.relativeTime(_:)`, `elapsedTime(_:)`, `clockTime(_:)`. Strings: `time.justNow`,
`time.dayAndTime`.

```swift
RelativeTime(comment.createdAt).font(AppTypography.caption).foregroundStyle(AppColors.Text.tertiary)
RelativeTime(session.startedAt, style: .clock).font(AppTypography.numbers(AppTypography.h3))
```

#### `TagInput` *(0.7.0)*
Free-form tags as removable chips, a field for the next one, and matching suggestions.

```swift
TagInput(String(localized: "gear.tags.placeholder"), tags: $item.tags, suggestions: common)
```

Return or a comma adds; duplicates (ignoring case) and blanks are dropped; `maxTags` hides the
field when full. VoiceOver on ×: key `tags.remove` ("Remove %@"). A fixed set of options →
`ChipPicker`.

#### `SearchablePicker` *(8.9.0)*
A screen's list to pick from when there are too many options to scan: the system search narrows
them (title or subtitle, any case, any accents), the row's circle picks, and a name no option has
offers "Create “…”" first.

```swift
NavigationStack {
    SearchablePicker(options, selection: $categoryID, dismissesOnSelection: true) { name in
        store.addCategory(named: name).id      // nil: nothing created
    }
    .navigationTitle("Category")
}
SearchablePicker(gear, selection: $gearIDs)    // several: Binding<Set<Value>>
```

`SearchablePickerOption(title, value:, subtitle:, systemImage:, iconColor:)`; the options stand in
one `FormSection` of `UniversalRow(accessory: .checkmark)`. It must be inside a
`NavigationStack`, where the search field lives. "Nothing found" is an `EmptyState(.compact)`.
`SearchablePickerSkeleton(rows:)`. Strings: `picker.search`, `picker.create`, `picker.noResults`.

#### `.dsSearchSuggestions` *(3.5.0)*
Lines under the **system** search field: the recent queries while it is empty, then the app's
suggestions that match what is typed, the typed part in bold. They go in the system's own
suggestion list (`.searchSuggestions`), so `.searchable` still places the field and the search
stays the system's (Tenra allows no other); DesignKit draws the lines.

```swift
@AppStorage("places.recentSearches") private var recent = RecentSearches()

List { … }
    .searchable(text: $query)
    .dsSearchSuggestions(text: $query, recent: $recent, suggestions: placeSuggestions,
                         onSelect: { open($0) })
```

- **Field empty:** every recent query, newest first, under "Recent" with "Clear"; swipe removes
  one.
- **Typing:** up to three recent queries that contain the text, then up to `limit` (5) of
  `suggestions` whose title, subtitle or completion contain it, ignoring case and diacritics
  (`SearchMatch`: "е" finds "ё", "cafe" finds "Café"). `isLoading` with nothing to show yet
  draws three `SearchSuggestionRowSkeleton` lines.
- **A tap** puts the line's text (`completion`, the title by default) in the field, records it
  and hides the suggestions until the text changes, so the results show; then `onSearch(query)`
  and, for a suggestion, `onSelect(suggestion)`. **↖** puts the text in the field to keep
  typing (a VoiceOver action too: key `search.fill`). A query submitted from the keyboard is
  recorded as well.
- **While they show they cover the content** (the system's behaviour); with nothing to show the
  content stays in view. A screen that filters live (Tenra's History) keeps doing so under them.
- `RecentSearches` is a value: newest first, no duplicates, 8 by default
  (`record(_:limit:)`), `RawRepresentable` as a JSON array for `@AppStorage` under the screen's
  own key. DesignKit keeps nothing itself.
- `SearchSuggestion(title, subtitle:, icon:, tint:, completion:, id:)`: `icon` is a symbol in a
  32 pt circle tile, drawn in `tint` (the accent by default) on a pale tint of it, or a brand logo
  (5.2.0, as DesignKit's other rows; a bare symbol in the secondary grey before). The title and
  the subtitle take up to two lines each (the subtitle since 3.5.1); the tile grows with the text
  size. `SearchSuggestionRow` is the line, `.recent(_:)` with the clock on a grey tile;
  `SearchSuggestionsContent` is the two sections for a container of the app's own. "Clear" is in
  the accent (5.2.0; the list's blue before).
- Strings: `search.recent`, `search.recent.clear`, `search.recent.remove`, `search.suggestions`,
  `search.fill` ([localization-keys.md](localization-keys.md)).

Used in: Tenra's History (recent queries; its categories and subcategories, which the search
matches by name), link payments and subcategory search (recent queries); Dalada's places (recent
queries; places from the collections, a tap opens the place) and people search (recent queries).

#### `MessageComposer` *(1.12.0)*
The field at the bottom of a conversation (comments, replies): Liquid Glass that grows to five
lines, the send button inside it, the quote of the message being answered above the text, the
send error over the field. `limit:` (4.1.0) shows the count over the field, trailing, from 80%
of the limit ("980/1000", `textInput.characterCount` for VoiceOver); over it the count turns
red and sending is off.

```swift
List { … }
    .scrollEdgeEffectStyle(.soft, for: .bottom)
    .safeAreaBar(edge: .bottom) {
        MessageComposer(text: $text, placeholder: String(localized: "comments.placeholder"),
                        quote: quote, isSending: isSending, canSend: draft.isValid,
                        errorMessage: sendError, focus: $isFocused,
                        onCancelQuote: { quote = nil }) {
            Task { await send() }
        }
        .screenPadding()
        .padding(.bottom, AppSpacing.sm)
    }
```

- **Send button:** an accent circle with an arrow; grey while the text is blank (or `canSend` is
  false), a spinner while `isSending`. The glass corner is concentric with it (radius 20).
- **Placement:** the glass floats over the content, so use `safeAreaBar` (the scroll edge
  blurs under it), not a `.bar` background; the caller gives the side margins. Name the soft
  edge, `.scrollEdgeEffectStyle(.soft, for: .bottom)` *(5.1.0, the owner's choice)*: built with
  Xcode 27 the style as it comes is hard, a plate with a line under the glass.
- **Focused** *(4.9.0)*: the glass fills with `AppColors.Background.elevation1` at 94% while the
  field has focus, so what is typed reads over any content scrolling under it; unfocused it is
  clear glass again.
- **Disabled:** `.disabled(true)` greys it out; let the placeholder say why ("Sign in to
  comment").
- **Quote:** `MessageQuote(title: "Replying to Aida", text: …)`, the same type `CommentRow`
  shows in a reply; the × calls `onCancelQuote`.
- **Attach and voice** *(4.8.0)*: `leading:` puts a button or a menu inside the glass before the
  text, with `MessageComposerAccessory(systemImage:)` as its label (an icon in a circle the size
  of the send button, so they line up); `onVoice:` puts an accent microphone in the send
  button's place while the text is blank, and the send button comes back with the first
  character. An assistant's composer:

```swift
MessageComposer(text: $draft, placeholder: String(localized: "assistant.composer.placeholder"),
                isSending: model.isWorking,
                leading: {
                    Menu { … } label: { MessageComposerAccessory(systemImage: "paperclip") }
                        .accessibilityLabel(String(localized: "assistant.attach"))
                },
                onVoice: { showingVoice = true }) {
    send(draft)
}
```

- VoiceOver: keys `composer.send` ("Send"), `composer.cancelQuote` ("Remove quote") and
  `composer.voice` ("Dictate", 4.8.0).
- An input: no skeleton.

#### `FlowLayout` *(0.7.0)*
A `Layout` that wraps subviews to new lines like words: tags, badges, chips that should not
scroll. `FlowLayout(spacing:lineSpacing:) { ForEach(tags, id: \.self) { Badge($0) } }`.
`alignment:` *(2.9.0)* centres or right-aligns each row (`StreamingText` passes its own).
Inside the module a subview can join the one before it with no spacing (`FlowJoinsPrevious`,
5.1.1): `StreamingText`'s words of a line written without spaces.

#### `ChipFlow` *(8.27.0)*
Chips in rows like `FlowLayout`, up to `maxRows`; the ones that do not fit become a last chip,
"+N" (a grey `Badge` unless `more:` draws it). `maxRows: nil` shows them all. With `onMore` the
"+N" chip is a button: it shows the rest (the app sets `maxRows` to nil) or opens them in a
sheet, and it is how VoiceOver reaches the hidden chips. The chips are measured once each out of
sight at their ideal width, so the chip closure runs twice per element: keep it free of side
effects. Give it a width (a row, a card): it takes all it is offered.

```swift
ChipFlow(place.tags, id: \.self, maxRows: 1) { Badge($0) }
ChipFlow(gear.tags, id: \.self, maxRows: showsAllTags ? nil : 2, onMore: { showsAllTags = true }) { tag in
    Badge(tag.name, color: tag.color)
} more: { count in
    Badge("+\(count)", color: AppColors.Text.secondary)
}
```

#### `AdaptiveColumns` *(8.15.0)*
A screen's main column with a side column beside it where the width allows, the narrow layout
where not: on an iPad a game's trophies with its guide and sessions beside them, on a phone chips
over one part at a time. `AdaptiveColumns { main } side: { cards } narrow: { phone layout }`;
without `narrow:` the side stacks under the main column (`AdaptiveColumnsStack`). The columns
show when `AppLayout.mainColumnMinWidth` (400 pt), the gap (`AppSpacing.xxl`) and
`AppLayout.sideColumnWidth` (340 pt) fit, both widths scaled with the text size: what decides is
the width the view gets, so a panel beside the screen or a narrower Mac window
switches it too. The main column takes the rest of the width; the side's content is a column of
cards `AppSpacing.lg` apart. The two layouts are different views, so state belongs in the screen.
*(8.23.0)* Only the layout that fits is built: the view measures its width and makes the columns or
the narrow layout, never both, so a phone never makes nor measures the columns; until the width is
known, on the first pass, the narrow layout shows.
A layout: no skeleton (its content has them).

#### `HeroSymbol` *(0.7.0)*
Large SF Symbol on a disc of its tint at 12%: the picture of `OnboardingPage` and
`PromptSheet`. `HeroSymbol(systemImage: "map", size: 96, tint: AppColors.Status.positive)`.
Decorative (hidden from VoiceOver).

#### `Rating` / `RatingPicker` *(0.4.0)*
Star rating. `Rating` displays with half stars (filled from .75, half from .25 of a star);
`RatingPicker` is the tap-to-rate input (whole stars, haptic on tap).

```swift
Rating(rating: summary.average, size: 12)
RatingPicker(rating: $draft.rating)
```

Default colour `AppColors.Status.warning`, maximum 5. VoiceOver keys: `rating.value`, `rating.pick`
([localization-keys.md](localization-keys.md)).

---

### Community & Progress Components *(1.12.0)*

Ported from Dalada with neutral names. The app keeps what loads and acts (photos behind signed
URLs, the reactions store, moderation, the achievement catalogue) and passes views and
strings in. Gallery: their sections (Rows, Cards, Actions, Media); snapshots: `CommunitySnapshotTests`.

#### `PersonRow`
Avatar (40), name (bodyEmphasis), a caption line under it (the @username, a status) and a
trailing slot. `PersonRow(name:subtitle:avatar:trailing:)` takes the app's avatar view;
without `avatar` it draws the initials (`Avatar`). A row that lives in a `List`: no padding. Dalada: friends, requests,
search, the people a trip is shared with.

`detail:` *(2.8.0)* adds a third line in the tertiary colour (the city). `style: .card` is the
person at the top of their profile: the avatar 64 pt (`AppIconSize.Tile.xl`), the name in `h4`,
the @username in bodySmall, `AppSpacing.lg` between avatar and text, in a card that pads itself
(`cardContentPadding` + `cardStyle`). Dalada: `ProfileHeader` is an adapter.

#### `CommentRow` and `MessageQuote`
A comment or a reply: a 32 pt avatar, the author, the time ("10 minutes ago") on the right
with a menu slot after it, the quoted message (`MessageQuote(title:text:)`: a grey bar, who,
three lines of what), the text (`AttributedString`, selectable, bodySmall) and an actions row
(caption font, 16 apart: reactions, "Reply", "edited"). The same `MessageQuote` is what
`MessageComposer` shows above the text being written.

```swift
CommentRow(author: "Timur", date: post.createdAt, text: MentionText.attributed(post.body),
           quote: quote, avatar: AppAvatar(path: post.author.avatarPath, size: CommentRowMetrics.avatarSize)) {
    ModerationMenu(…)
} actions: {
    ReactionButton(…)
    Button("Reply") { … }
}
```

#### `ThreadCard`
A discussion in a list (a card): the title (two lines), the start of the text (two lines,
caption, secondary), and a tertiary caption footer with the replies count (`bubble.left`),
the author and the last activity on the right.
`ThreadCard(title:preview:repliesCount:author:lastActivity:)`.

#### `ReviewCard`
A review (a card): author, `Rating` (12 pt stars), the time and a menu slot; a caption line
(when the place was visited); the text in an `ExpandableText` folded to four lines; a media
slot (photos) and an actions row (12 apart). `ReviewCard(author:rating:date:subtitle:text:menu:media:actions:)`.

#### `RatingSummary` *(4.1.0)*
How an item is rated at a glance, in a glass card that pads itself: the average in `h2`
(tabular digits), its `Rating` (12 pt stars) and the app's count line, beside a bar per star
from the top down (`LinearProgressBar` in the warning colour, 6 pt; each bar is the star's
count over `count`). `RatingSummary(average:count:distribution:countLabel:animatesOnAppear:)`:
`distribution` counts the reviews per star, one star first, and its length is the scale;
`average: nil` (no reviews yet) shows 0.0 and empty stars; `countLabel` is the app's own
string so its plurals stay in its catalogue. VoiceOver reads each bar as `rating.bar`
("Rating 5: 30 reviews"). Dalada: a place's reviews. Skeleton: `RatingSummarySkeleton(maximum:)`.

```swift
RatingSummary(average: summary.ratingAverage, count: summary.reviewsCount,
              distribution: summary.stars,
              countLabel: String(localized: "reviews.count \(summary.reviewsCount)"))
```

#### `ReactionButton`
A symbol and a count under a post ("👍 12"), or a title ("Helpful · 3"); filled and in the
accent colour once the user has reacted, a selection haptic on tap, a tap area of at least
44 pt. With `action: nil` (one's own post, a guest) it is the outlined symbol and the count,
and nothing at zero. `ReactionButton(systemImage:selectedSystemImage:count:isSelected:title:accessibilityLabel:action:)`.
A control: no skeleton.

#### `AchievementMedal`, `AchievementTile`, `AchievementProgressRow`
- **Medal:** an SF Symbol in white on a disc of the achievement's colour once earned; a
  tertiary symbol on `Background.containerStrong` until then. Decorative for VoiceOver.
- **Tile:** the medal, the title under it (caption, two lines, centred) and, while not earned,
  the progress text ("7 of 10", caption2, tertiary). For grids.
- **Progress row:** a 32 pt medal, "Up next:" (secondary), the title, the progress text on the
  right and a 6 pt `LinearProgressBar` under them.

#### `CardStack` *(9.6.0)*
Accounts as physical cards in a stack, the app's card views all `cardHeight:` high (200). Each card
shows `peek:` (56) over the one before it; a pull down spreads them with a give that grows (up to
220 pt in all) and they spring back. A tap lifts a card to the top (`selection`), the others fold
into a deck at its foot, each 10 pt lower and 4 % smaller; a tap on the lifted card or the deck
puts it back. With `onOpen:` instead of `selection:` (9.25.0) a tap opens the card's own screen and
nothing lifts. `HapticCue.select` on a lift. Under Reduce Motion no fan, no bounce.
`CardStackSkeleton(count:cardHeight:peek:)`.

#### `WalletCard` *(9.25.0)*
An account as a card in the colour of its bank's logo, `AppRadius.xl`, filling the height it is
given (200 without one): a 56 pt top edge (`CardStackMetrics.peek`) with the logo (32 pt; a symbol
24 pt) and the name, the balance in `h1` at the bottom with `caption:` under it (the currency's
name), and the logo once more, 148 pt and faint, over the lower right corner. `tint:` `nil` takes the
logo's colour (`DominantColorExtractor`, faded in when it is first found, at once after that), or
the accent. A light colour keeps its look under black text; any other goes through
`AppColors.readableFill`, so white on it is 4.5:1; the lower right is a little darker.
`layout: .covered` is a card under another in a `CardStack`: the balance moves up beside the name.
Text grows to `xxxLarge`, as the edge is 56 pt in every stack. No actions on it: a tap opens the
account. One VoiceOver element. `WalletCardSkeleton(layout:)`.

#### `PaymentCard` *(9.17.0)*
A bank card drawn as the object itself, ID-1 proportions (85.6 × 54), `AppRadius.xl`: a gradient
of `tint:` (darker to the lower right) under DesignKit's soft arcs, or the app's `art:`; the title
top left, a contact chip, "•••• 4417" and the network (`network:`, set in italic) at the bottom. A
band of light slides across it as the phone tilts (the creatures' shared motion reading,
`followsTilt:`; still under Reduce Motion). `state:` `.frozen` pales the card, frost ferns
grow in from its edges under the text (0.8 s; a fade under Reduce Motion) and a "Frozen" badge
shows; `.locked` dims it under a lock; each change plays `HapticCue.tick`. With `details:` and `isRevealed:`
the card turns over about its vertical axis (`AppAnimation.expressive`) to the number in groups of
four, the expiry and the code, all selectable; no turn under Reduce Motion. The app decides when:
after Face ID, and back when the screen goes. One VoiceOver element: the title, "Card ending in
4417", the network, the state, and the details while shown. `PaymentCardSkeleton()`.

#### `SpendPaceChart` *(9.17.0)*
A budget's pace in a card: what is left to spend in `h1` ("over" in red once past the limit),
"of" the limit, a 140 pt chart, and a footer of what is left for each day to come and how many
days. The chart: zero as a hairline, the even pace dashed from the limit before the first day to
zero after the last, and what was left at the end of each day (`spent:` is the running total)
as a line with a fading area and today's dot; the line draws in once
(`AppAnimation.chartAppearAnimation`). The line is the accent while on track (as much left as the
even pace leaves, or more), `Status.warning` when the money goes too fast, `Status.negative` over
the limit. `SpendPace` is the arithmetic on its own (`remaining`, `perDay`, `daysLeft`, `status`,
`idealRemaining(afterDay:)`) for an app's own copy. One VoiceOver element.
`SpendPaceChartSkeleton()`.

#### `OverlayLineChart` *(9.34.0)*
A line over the one it is read against, with no card and no amounts of its own: this month's
running total over the last month's, or the money left until payday over "if nothing changes".
`points:` is a 3 pt line in `color:` (the accent by default; red below zero is the app's call) with
a soft fill to zero, above it or below, and a ringed dot on the last point; two points of one `x`
are a vertical step. `comparison:` is a 2 pt grey line, `comparisonStyle:` `.solid` or `.dashed`;
`projectedEnd:` a dotted way from the last point to a hollow ring; `marks:` small texts beside the
steps; `showsZero:` a thin line at zero; `axis:` labels under the plot, `isCurrent` semibold in
the chart's colour. A thin vertical line stands at the last point unless the axis names another
place as current. With `selection:` it is read under a finger and by VoiceOver's adjustable swipe;
the app writes the values beside it. How it behaves: [charts.md](charts.md).
`OverlayLineChartSkeleton(height:showsAxis:)`.

#### `SlideToConfirm` *(9.17.0)*
A 64 pt capsule track with its prompt and a 56 pt round handle in `tint:` that the finger pulls to
the end; the track fills behind it and the prompt fades. Let go before 90 % and it springs back
(`AppAnimation.bouncy`); at the end, or on a flick that would carry past it, the handle turns
white with a check, the track fills with the tint, `confirmedTitle:` replaces the prompt and
`HapticCue.confirm` plays. `isConfirmed:` turns true; the app does the step and sets it back to
false to reset. The prompt shimmers while it waits. The track runs left to right in every
language. VoiceOver reads a button that a double tap confirms. `.disabled()` fades it. A control:
no skeleton.

#### `TransferRoute`, `TransferSwapButton` and `QuickAmountChips` *(9.19.0)*
`TransferRoute(from:to:onSwap:)`: a transfer's two ends in a card, each a 44 pt icon (or the
name's `Avatar`) over the name and the balance (`Endpoint(title:iconSource:amount:currency:caption:)`,
the caption when there is no balance). Between them a 40 pt round button swaps them: it turns half
a turn (`AppAnimation.bouncy`) with `HapticCue.tap` and calls `onSwap`; without `onSwap` the middle
is an arrow. `onSelectFrom:` and `onSelectTo:` (9.25.0) make an end a button with a chevron by its
name, to pick another account. `TransferRouteSkeleton()`.
`TransferSwapButton(axis:action:)` (9.28.0) is that round button on its own, for two ends one above
the other (Tenra's transfer: two `SnapCardPicker`s under "From" and "To", the button at the trailing
end of the second header, over it, so it adds no height); `axis: .horizontal` is the route's.
`QuickAmountChips(_:currency:maximum:selection:onPick:)`: ready amounts as `filterChipStyle()`
chips that wrap, "All" for `maximum:` (the balance), amounts above it dimmed and off, the typed amount's
chip selected. A control: no skeleton.

#### `SplitEditor` *(9.19.0)*
Splitting a bill in a card: the total in `h2` with a status (a green tick when the shares add up,
"Left" or "Over by" and the difference by hand), a `SegmentedPicker` of `SplitMode` (`.equal`,
`.amount`) and a row for each `SplitParticipant` (avatar, name, caption, share). Equally, the total
is shared among those ticked (`SelectionIndicator`) to `fractionDigits:` (2, or 0 for whole
tenge), the odd units to the first people; by amount, − and + change a share by `step:`. It
writes the shares into the `participants:` binding. `SplitMath` (`equalShares`, `splitEqually`,
`remainder`) is the same sums for the app. `SplitEditorSkeleton(rows:)`.

#### `UpcomingPayments` *(9.19.0)*
The payments ahead (`UpcomingPayment`: title, caption, icon, amount, currency, date, `isPaid`) in a
card: a strip of seven days from `today:` (today in an accent circle, a dot under each day with a
payment; `showsWeek:`), then the days down a dashed line, each with a dot, its name ("Today",
"Tomorrow", or the date), the day's sum when it has several payments in one currency, and its
payments as rows (a 44 pt icon, the name, the caption, the amount; a paid one ticked and at 60 %).
`onSelect:` makes the rows buttons. `UpcomingPaymentsSkeleton(showsWeek:)`.

#### `ReceiptCard` *(9.19.0)*
A receipt on a slip (`ReceiptShape`: rounded top corners, a zigzag bottom edge of 8 pt teeth) in
`Background.floating` with a light shadow: the merchant's icon, name and time centred, a dashed
rule, the lines (`ReceiptCard.Item`: title, detail, amount), a dashed rule, "Total" and the total
in `h4`, and an optional footer. The total is given, not summed (discounts, fees).
`ReceiptCardSkeleton(lines:)`.

#### `UnlockMedal` *(9.5.0)*
The hero of an unlock, for `MomentOverlay`'s hero slot: a metal medal (a 3D coin: a rim, the face
a step in with the symbol struck in, a milled edge, a back with rings) spins in a turn and a half
from 30 % of its size, lands with `HapticCue.celebrate` (no sweep of light: the metal's own light is the shine), then leans up to 14°
with the phone (the creature's tilt reading). A horizontal drag turns it (it settles face up);
three quick taps toss it up like a coin, turning over, with a tick on the catch (`isInteractive:`,
true; off on a still medal). Its `Tier` sets the metal and the light: `.bronze` a halo, `.silver`
and up soft rays turning slowly (a conic Core Animation gradient under a radial fade, turned by a Core Animation rotation: no work for the app on any frame).
Live (`isLive:`, true) it is a 3D object drawn with Metal (the 3D medal and cup, below); `isLive: false` is a
still picture of it, for a shelf. Decorative for VoiceOver (the moment's title speaks). Under
Reduce Motion it is simply there and does not toss; a drag still turns it.
`UnlockMedalSkeleton(size:)`.

#### `TrophyCup` *(9.8.0)*
A trophy cup as a 3D object, for a games tracker's trophies (Platina): a metal bowl with flutes
down it and the symbol struck on its front (`systemImage:`, optional), two handles, a knotted stem
and a stepped foot on a dark lacquer plinth with a metal plaque. Platinum is its own shape: a glass orb lit from
inside (deep blue at its edge, bright cyan in its middle, a slow nebula and stars, a white rim, the
symbol glowing on its front) held by four curved blades on a round stepped base, with a blue glow. Live (`isLive:`, true) it is a
3D object drawn with Metal: it spins in two turns from 30 % with `HapticCue.celebrate`, glows in its tier's
colour and leans with the phone; a sideways drag turns it and it settles facing you, a tap spins it
round once (`isInteractive:`). `isLive: false` is a still picture of it, for a shelf. The tiers are
`UnlockMedal.Tier`'s. Decorative for VoiceOver. Under Reduce Motion it is simply there, a tap does
not spin it, a drag still turns it. `TrophyCupSilhouette` is its outline (a locked trophy);
`TrophyCupSkeleton(size:)`.

#### The 3D medal and cup *(9.9.0; 3D only since 9.11.0)*
`UnlockMedal` and `TrophyCup` are real 3D objects: the shapes turned on a lathe in code
(`TrophyModelGeometry`: the coin with its rim and rings, the cup's outline from `TrophyCupGeometry`
with flutes in its normals, handles swept along one curve, the plinth and plaque; about 4k
triangles a coin, 10k a cup, a test keeps them there), metal of the tier reflecting a studio
picture made in code and blurred for its roughness (polished gold and platinum the least rough;
a soft light behind the camera, bright up left and dark down right, so a face turned to the viewer
goes from light to shade across it as Apple Fitness's medals do; the medal's metal has a fine
grain that turns with it, ±12 % of its light over 240 grains across, the cup stays polished),
Fresnel at grazing angles, the plinth lacquer under a clear coat, the symbol a decal of the tier's
dark metal, a filmic tone curve. No model files and no 3D framework: the package grows by its code
and one shader.

- **Live** (`TrophyModel`): drawn by DesignKit's own Metal renderer (`TrophyLiveRenderer`,
  `Shaders/Trophy.metal`): one device, queue and pipeline for every object, the meshes and
  studio maps uploaded once, an `MTKView` with a clear, non-opaque layer, 4x multisampling. It
  draws a frame only when the object turns (the spin in, a drag, a toss, the phone's lean) and
  none while it rests. The lean comes from the tilt sensor's own updates (30 a second), so SwiftUI
  does no work while it leans. Where Metal or the compiled shaders are missing it shows its still
  picture.
- **Still** (`isLive: false`, `TrophyStill`): a picture of the same meshes drawn once on the CPU,
  away from the main thread (`TrophyStillRenderer`: a depth buffer, the same lighting as the
  shader, twice the pixels averaged down), kept in a cache of 40. A shelf costs pictures, not
  running views.
- **Ahead**: `TrophyModels.prepare(systemImages:)` works out away from the main thread what they
  share (both kinds' meshes, the studio for each tier, the symbols' masks). Call it on a screen
  that may soon show one (a game's screen before an unlock); the first then only uploads them.

`TrophyModelStats.shared` records what the last live object and the last still took (the
Gallery's "Measure 3D" sheet reads it, with frames, CPU and memory). `TrophyRendering` and
`rendering:` are deprecated: there is nothing to choose. Snapshot tests show the still pictures.
Do not draw them with RealityKit's `RealityView`: on a device it showed as an opaque black
square whatever was around it (builds 221 to 225).

#### `TrophyShelf` *(9.6.0)*
A collection of medals: an optional summary ("34 of 52 earned") over a `LinearProgressBar` of the
earned share, then a grid (`columns:`, 3) of `UnlockMedal`s as still pictures (`isLive: false`, 76 pt,
growing with Dynamic Type), the ones not earned yet as grey discs with a dashed ring and a lock, a
filled `Badge` "New" on the newest. Title (caption, semibold) and detail (caption2, tertiary) under
each. The earned medals swing in round their top one after another (none under Reduce Motion). A
tap calls `onOpen` (`.bounce`); the app opens the medal large, an `UnlockMedal` in a
`MomentOverlay`. VoiceOver: the title, then "Locked" or "New" and the detail. Keys:
`trophyShelf.new`, `trophyShelf.locked`. `style: .cup` (9.8.0) puts `TrophyCup`s on the shelf
instead (still, 1.1 × the medal's size), the ones not earned as grey cup outlines with a lock;
they rock in on their plinths. `TrophyShelfSkeleton(count:columns:style:showsSummary:)`.

#### `ChecklistRow`, `ChecklistSummaryRow`
- **Item:** `SelectionIndicator` (success tint), the title struck through and secondary once
  ticked, an optional tertiary mark on the right (`accessorySystemImage`, `accessoryLabel`);
  a tap calls `onToggle`. A row of a glass section (8.1.0): it pads itself `AppSpacing.sm`
  above and below (`verticalPadding:`, 0 in a stack that spaces its rows or a `List`), and the
  divider under it starts at the title, after the circle (`rowDividerInset`, on the button).
- **Checklist in a list:** the title with a success seal once complete, a caption line with a
  calendar (the day it is for), a 6 pt bar (success when complete) and "12 of 20" under it; an
  empty list says "No items yet". Keys: `checklist.progress %lld %lld`, `checklist.empty`,
  `checklist.complete`, each replaceable by a parameter (Dalada keeps "Packed").

#### `StatsStrip`
Counters side by side in a card: the number (h4, tabular) over its caption (two lines, centred),
equal widths. The numbers keep one size *(8.24.0)*: when one is wider than its column, the counters
take two columns (the last alone and centred under an odd count) instead of shrinking it; a number
shrinks (to 60%) only where even half the card is too narrow. At accessibility text sizes two
columns, so a caption is not broken mid-word. `StatsStrip(items: [.init(value: "42", title: "days")])`.
What the counters sum up can stand over them in the same card *(8.24.0)*:
`StatsStrip(items:) { LinearProgressBar(value:) }`, the header leading and as wide as the card.
Keep the numbers short ("54 h", "Yesterday"): a long one costs the row.
A counter that needs explaining takes *(8.19.0)* `info:` (and `infoTitle:`, its full name when the
caption is only a unit): an `InfoTip` after its caption, on the caption's first line; VoiceOver
reads the counter, then the tip as a button of its own. One tip per figure, on the screen that
explains it, not on every row of a list.
For one figure with a trend, `StatTile`.

#### `StreakCard`
A streak in a card: a 24 pt symbol (accent while it runs, tertiary once it stopped), the title
and what to do next, the best result on the right with its caption.
`StreakCard(systemImage:isActive:title:subtitle:value:valueCaption:)`.

#### `ThumbnailCard`, `ThumbnailRow`, `ThumbnailPlaceholder`
Something with a picture: the picture slot (a photo, or `ThumbnailPlaceholder(systemImage:tint:)`,
a symbol on the pale tint), the title (bodyEmphasis) with an accent seal (`isVerified`) and a
bookmark (`isSaved`), and a details slot in caption secondary.
- **Card:** for carousels; the picture is 200 × 110 (`ThumbnailMetrics`), `AppRadius.md`, the
  bookmark an accent disc on its corner; no glass, no padding.
- **Row:** for lists; a 64 pt picture on the left, the title on two lines.
- VoiceOver: keys `thumbnail.verified` ("Verified"), `thumbnail.saved` ("Saved"), or
  `verifiedLabel` / `savedLabel`.

### Media, Sharing & Offline *(2.8.0)*

Ported from Dalada with neutral names; the app keeps loading (signed URLs, the photo cache, the
recorder, the download manager) and passes views and strings in. Gallery: Media, Sheets,
Navigation, Rows, Content; snapshots: `MediaSnapshotTests` (skeletons in `SkeletonsSnapshotTests`).

#### `PhotoTile`
A photo cropped to a square on `AppColors.Background.containerStrong` (what shows while it loads), corners
`AppRadius.md`. `PhotoTile(size:cornerRadius:) { image }` takes the app's image view filling the
tile; `PhotoTile(image: UIImage?)` takes a loaded image, or shows `PhotoPlaceholderSymbol`
(the photo symbol, tertiary). `size: nil` fills the width and stays square (a grid cell); the
default is 88 (`PhotoTileMetrics.size`). Dalada: a picked photo's preview in forms.

#### `RemotePhoto` *(3.1.0)*
A photo by key and URL, loaded by the app (`DesignKitPhotoLoader`): while it loads,
`RemotePhotoSkeleton` (the skeleton grey with the shimmer) fills its frame, then the photo
comes into focus in its place (`.skeletonReveal`). A photo the app already holds
(`DesignKitPhotoLoader.cached`) shows at once. `placeholderKey:` shows a smaller version the app
holds, with the shimmer over it, while this one loads (the thumbnail under the full photo in a
viewer). No URL or a failed load: `PhotoPlaceholderSymbol`. It fills the frame and does not
clip: the container (a `PhotoTile`, a grid cell) gives the shape. *(8.23.0)* Once shown, the photo
is kept by the view, so it stays when the app's cache lets it go; a new key loads again. It comes
into focus only after a slow load (150 ms or more) of a large photo (over 640 px on its longer
side); a quick load (the app's disk) or a small photo (an icon, an avatar, a thumbnail) fades in
over 0.15 s, so a list of trophy icons does not blur in all at once. `.remotePhotoLoading(.still)`
*(8.15.0)* is for a picture behind text and buttons: a still grey while it loads (or the
`placeholderKey`'s small version, blurred), no shimmer and no photo symbol;
`.heroBackground(picture:)` sets it. `.remotePhotoLoading(.hidden)` *(8.17.0)* is for a cut-out
figure over another picture: nothing while it loads, nor when it fails or has no URL, so the
picture under it shows alone; `.heroBackground(picture:subject:)` sets it on its figure.

```swift
PhotoTile { RemotePhoto(key: photo.thumbnailPath, url: urls[photo.thumbnailPath]) }
RemotePhoto(key: photo.path, url: urls[photo.path], contentMode: .fit, placeholderKey: photo.thumbnailPath)
```

The key is what the app's cache knows the photo by (Dalada: the storage path; a signed URL
changes with every load, the path does not). Dalada: every photo of a place, a report, a catch
and a profile, in place of a spinner.

#### `PhotoStrip`
Photo tiles in a horizontal scroll, `AppSpacing.sm` apart: `onOpen:` makes each a button (a
report's photos, a place's header at `size: 150`); `onRemove:` puts a remove button (22 pt
`xmark.circle.fill`, white on black 55%) on each tile's corner (photos picked for a form).
VoiceOver: `photo.open`, `photo.remove`, or `openLabel` / `removeLabel`.

#### `PhotoGrid`
Square photo cells in columns (3 by default), lazy: put it in a `ScrollView`. `style: .rounded`
(tiles `AppRadius.md`, `AppSpacing.xs` apart: a person's photos) or `.edgeToEdge` (square cells
2 pt apart: a gallery). `onReachEnd` fires as the last cell appears (the next page); `label`
gives each photo's VoiceOver name.

#### `PhotoCarousel`
A post's photos one at a time in a rounded 4:3 frame (`PhotoCarouselMetrics.aspectRatio`), paged
with dots when there are several; `onOpen` opens the photo. A `TabView(.page)` on `Background.containerStrong`.

#### `PhotoViewer`
Photos full screen: black, dark scheme, paged, ✕ to close (`common.close`). Zoom *(new in the
port)*: pinch up to 4×, drag while zoomed (the drag is off at 1×, so a swipe turns the page),
double-tap to 2.5× and back, VoiceOver's zoom gesture. `caption:` adds a dark band at the
bottom (black 45%, white text) with "2 / 5" under it, and then the page dots go; `actions:` puts
a control in the top bar (report, block), or none for a photo it returns `nil` for (your own). Present it with `.fullScreenCover`, pass the photo
fitted (`.scaledToFit()`).

#### `StoryPlayer`, `StorySlide`, `StoryNumber`, `StoryRanking` *(9.6.0)*
A year, a month or a trip told as stories, shown full screen (`.fullScreenCover`). A segment per
slide across the top fills with the slide's time (`duration:`, 5 s), over a line that stays for all
of them (`title:`, 9.30.0: "2026 in review"); a tap on the leading third goes back, anywhere else
forward (`HapticCue.tap`); a swipe down or the close button calls `onClose`; past the last slide
`onFinish` runs (or it stays). A finger held down stops the slide: its time from the first
moment, and with it the bar, the count and the aurora; after 0.25 s the footer and the close button
go, the bar and the title stay. Lifted, everything goes on from the same place, and a hold never
steps (9.30.0; `StoryClock`, which a slide's own motion reads as `\.storyClock`). `footer:` lies
over the slide's bottom (a share button). While VoiceOver runs the
slides do not move on by themselves (an adjustable element steps them); under Reduce Motion they
cross-fade. `StorySlide(eyebrow:title:message:tint:hero:)` is a slide on its tint's aurora, the
text white, its parts rising in one after another (`.cascadeIn`); `StoryNumber(value:unit:)`
counts up from zero in display type; `StoryRanking` is a top three. `StoryPlayerSkeleton(count:)`
while the recap is computed. Key: `common.close`.

#### `StoryStage`, `StoryHeadline`, `StoryCaption`, `StoryFigure`, `StoryBars` *(9.30.0)*
A story's slide as a lit stage: one `tint` on near-black, a title (38 pt), one big figure
(`headline:` `.number` counts up, 196 pt at most and as wide as the screen lets it; `.figure`,
`.words`), and the `hero` standing on the floor in a pool of light, with a `caption` under it.
`lights:` puts a pool under each of two things. `.standsOnStage(height:)` gives a hero its reflection
and its touch on the floor and scales with the stage (cut a picture's empty margin first); `StoryFigure` is a number as the hero,
`StoryBars` a row of bars with one lit, their labels on the floor; `StoryCaption(size: .column)`
goes under each of several things. The floor is at the same share of the room on every slide and
every phone. The slide opens dark and the light comes on, on the slide's clock. The colours are the
stage's own in light and dark mode. Platina: the year in review.

#### `ShareCardFrame`, `ShareCardStat`, `ShareCard.Format`, `ShareCard.Style`, `ShareCard.Cover`
A picture to share (`ShareCard` is a namespace, so an app's own `ShareCardFormat` does not
clash): `ShareCard.Format.story` (360 × 640) or `.post` (360 × 450), rendered at 3×
(1080 px). The frame lays the content out from the top, padded 28, in white, with the brand
(22 pt heavy rounded) and the site (11 pt, 70%) at the bottom; behind, the photo under a dark
gradient, or the style's gradient. `ShareCard.Style(top:bottom:accent:)` (`.standard`: graphite
with the accent) stays the same in light and dark: the picture leaves the app. `ShareCardStat`
is a number (24 pt bold rounded) over its caption (12 pt, 70%). Fixed sizes on purpose: the
card is an image, not a screen. Dalada: the trip, catch and place cards are its own content in
the frame, with its teal style.

The brand line (8.16.0) can say which app the picture is from: `brandIcon:` puts the app's icon
(30 pt) before its name, in the home screen's rounded square (22.5 % continuous corners), and
`ShareCard.Style(…, brandTypeface: .inter)` sets the name in Inter bold instead of rounded heavy
(`.rounded`, the default). An app icon set cannot be read as an image: the app adds its icon as
an image set too. Tenra: the year in review's picture, its icon and its name in Inter.

A card led by a picture (9.27.0): `ShareCardFrame(…, caption:, cover:)`, with the cover from
`ShareCard.Cover.make(art:picture:standIn:)` in the sheet's `load` (its colours and blur are worked
out once, off the main thread). Art at least 1.2 times wider than tall runs from edge to edge at the
top and melts, over its last 84 pt (66 on a post), into `PagePalette`'s page, a little deeper towards the
foot; narrower art only colours the card, and the square `picture` lies sharp on a blur of it; with
neither, `standIn` is drawn in a soft light of the style's accent on the style's gradient. The
content is centred, takes the room it needs, and the picture gets the rest, so it holds no
`Spacer`. Text is `Color.primary` (black on a light picture's page, white on a dark one's, whatever
the app's mode), in `ShareCard.font(_:weight:)`; the caption is it at 78 %, at least 4.5:1 on every
picture. Stories keep 84 pt at the top and 100 pt at the foot clear of what Instagram draws there; the
art alone goes under the top.

#### `ShareCardSheet`
`ShareCardSheet(previewTitle:formats:load:message:card:)`: a segmented format picker
(`share.format`), the picture (drawn with `ImageRenderer` when the data arrives and when the
format changes), and a full-width share button (`share.send`) that sends it with `message`.
While `load` runs the preview is `ShareCardSkeleton`; `nil` shows `EmptyState(.error)` with
`share.failed`. Title: `share.title`, or `title:`.

#### `LiveSessionBar` and `.liveSessionAccessory`
A session going on (a recording): a `record.circle` in the destructive colour that pulses three
times when the bar appears and when the session resumes, then stays still *(8.23.0)*: nothing
redraws the glass under it every frame for the hours a session runs; or
`pause.circle.fill` in the warning colour when paused; the time since `startedAt` ("12:05",
"1:02:34", as `RelativeTime(style: .clock)`), counted by the system (`Text(timerInterval:)`,
*8.23.0*), "0:00" without a start, always on one line *(9.23.0)*; a detail in the secondary colour, on one line, hidden at the accessibility text sizes *(9.23.0)*; a chevron up. bodyEmphasis,
padded `lg` horizontally. The beats play only while ambient motion is allowed: not under Reduce
Motion or `.designKitMotion(false)`. `.liveSessionAccessory(isEnabled:) { LiveSessionBar(…) }` shows it in
the tab bar's bottom accessory on iOS 26.1+ (`LiveSessionAccessory.isAvailable`); on 26.0 give
another way back. Dalada: `TripMiniPlayer` is an adapter.

#### `ItemRow` / `MetaLine` *(3.6.0)*
A row for an item of the app's own (a trip, a place, an article, gear, a backup): a symbol, the title with an optional `Badge`, a description (bodySmall, two lines), lines of short facts (`MetaLine`) and an accessory on the trailing edge (`DisclosureChevron()`, a status symbol, a button).

A row of a glass section (8.1.0): it pads itself `AppSpacing.md` above and below, as a `FormSection` or a `CardList(layout: .section)` puts its rows back to back, and the divider under it starts at its text (after a `.symbol` or a `.glyph`). `verticalPadding: 0` in a stack that spaces its rows or a `List`. A `Button` or `NavigationLink` around it keeps the divider's inset to its label: put `.rowDividerInset(ItemRowStyle.standard.symbolDividerInset)` (`.large` for that style) on the link. Before 8.1.0 it had no padding of its own and every app padded it in a section by hand; Tenra's backups, Ten's memory and subcategories went without, their text on the dividers (Tenra#88).

```swift
ItemRow(trip.title,
        meta: [MetaLine([.text(date), .text(distance), .text(duration)]),
               MetaLine([.label("with @aida", systemImage: "person.2")], tint: AppColors.Text.tertiary)],
        leading: .symbol(trip.activity.systemImage), titleLineLimit: 1) {
    DisclosureChevron()
}
```

- **Styles:** `.standard` (title bodyEmphasis, facts caption, Dalada's lists), `.large` (title body, facts bodySmall, more air; Tenra's settings lists). `titleFont:` keeps a row that had another title font (Dalada's gear in body, Tenra's subcategories in h4).
- **Leading:** `.symbol(name, tint:)` is a symbol on a pale circle of its tint (40 pt), centred on the row; `.glyph(name, tint:)` a bare symbol at the top, next to a description (an article).
- **`MetaLine(items, separator:, tint:)`:** `.text`, `.label(text, systemImage:)`, `.symbol(name, accessibilityLabel:)`, each with an optional tint; `.dot` joins facts of one kind with "·", `.space` sets labels side by side. It takes the font around it (`ItemRow` sets it; elsewhere `.font(AppTypography.caption)`). Facts that do not fit on one line go on as few lines as they fit, each whole *(8.24.0)*: a fact moves to the next line with the ones after it instead of breaking mid-word, and a line starts without a dot; only a fact wider than the line wraps. `.lineLimit(1)` on the line keeps it to one line, each fact to one line of its own. At accessibility sizes the facts go one under another without dots (a symbol alone stays after its fact).
- Skeleton: `ItemRowSkeleton(style:showsLeading:showsDetail:metaLines:verticalPadding:)`, padded as the row.

Dalada: trips, places, articles, gear, the facts under a place in search results. Tenra: backups, subcategories.

#### `DownloadRow`
Something to download for offline use: the name (bodyEmphasis) and a caption line, then the
action. `Status`: `.available` and `.paused` (caption; download button), `.downloading(p)` (a
6 pt bar over the caption; pause button), `.downloaded` (accent check mark before the
caption; no action), `.failed` (caption in the destructive colour; download button). The app
writes the caption ("About 80 MB", "40% · 32 MB") and puts Delete in a long press
(`.contextMenu`; no swipe actions since 8.0.0). Vertical padding `xxs`, a `List` row's; in a
`FormSection` card the app adds `AppSpacing.md` above and below (Dalada's offline maps). VoiceOver: `download.start` / `download.pause`, or the labels it passes.

#### `ArticleBody`
An article's blocks, `AppSpacing.md` apart: `.heading(_, level:)` (title3 semibold or headline,
a header trait), `.paragraph`, `.bullets`, `.steps` (numbers in the accent), `.note` (an info
symbol and bodySmall text in a card). Inline Markdown inside a block (**bold**, *italic*,
links). The app parses its article format into blocks.

#### `InlineToken` *(9.2.0)*
A link inside the Markdown text of `ArticleBody` or `MessageBubble(markdown:)` drawn as something
richer, when a view above sets `.inlineTokens { url in … }` and the closure returns a token for
it: `.chip(_:symbol:image:tint:)` (a capsule on `pale(tint)`, the icon in `tint`, the name in
`readable(tint)`, semibold; a tap opens the link), `.value(_:color:)` (bold, tabular digits),
`.trend(_:direction:color:)` (an arrow and the figure on a pale capsule; the colour says whether
the change is good; a word joiner keeps the arrow with its figure), `.link(_:)` (an action in `Text.action` with a chevron; the link's own words without a title) and
`.plain` (the link's words as plain text, for a link that names nothing the app can show). A link the closure
returns nil for stays an ordinary link; a line without tokens is drawn as before. The pieces stay
text: they wrap with the line, sit on its baseline in its size, scale with Dynamic Type; a bubble
with tokens is not selectable (selectable text is drawn past a `TextRenderer`). A capsule's fill is drawn behind its run by a `TextRenderer` and never moves the text
(narrow no-break spaces make its room and keep it on one line); it keeps to its own line's
height, and text under `.inlineTokens` has `AppSpacing.xs` more line spacing, so capsules on
neighbouring lines stay apart at every text size. A tap
goes to the environment's `openURL`. Snapshot: `InputsSnapshotTests.inlineTokens`.

### Money Rows & Pickers *(2.9.0)*

Ported from Tenra with neutral names; Tenra keeps its models (transactions, accounts, the time
filter, the background modes) in thin adapters. Gallery: Rows, Selection, Motion, Navigation,
Feedback, Sheets; snapshots: `FinanceRowsSnapshotTests` (skeletons in `SkeletonsSnapshotTests`).

#### `TransactionRow`
A money movement. The icon: 44 pt round (`Icon` `.circle`), a category symbol in its colour on
its pale, or a merchant's logo (`.original`); `badgeSystemImage` puts a small symbol on its
top-leading corner (a repeating payment still to come). The left side (`Subject`):
`.entry(title:details:account:)` is the category (h4), a details line (subcategories,
bodySmall) and the account (16 pt logo and name, secondary; `Account.deleted(name)` keeps the
name in italic without a logo); `.transfer(from:to:)` puts the accounts themselves at the
amount's size (body semibold), the target after a turn arrow. A `note` closes it (caption
secondary). The trailing edge: `amounts`, top to bottom (`FormattedAmountText`): an entry's
second line is its equivalent at 70%, a transfer's two lines are its legs. `isPending` dims a
future one (`futureTransactionStyle`). Vertical padding `md` (8.6.0; `sm` before); `transitionSourceID` /
`transitionNamespace` make the icon a zoom source. At accessibility text sizes (3.0.0) the amounts
go under the text, leading, so the title keeps its width. Tenra: `TransactionCardView` is an adapter.

#### `SnapCardPicker`
Full-width cards in a snapping row (`containerRelativeFrame`, `.viewAligned`), `md` apart with
`lg` of the neighbours showing; the centred card is the selection. A drag selects the card at
the centre as it passes (5.2.0, as `.centered` does; it waited for `.idle` before), never during
an animated scroll, and where the row settles is the backstop; a tap calls the card's `select`. It
writes the scroll position only after its container is measured, so a selection that arrives
after it appears still scrolls into place; it re-aligns when the selection drops out of its
items (a sibling picker filtered them). `SnapCardPicker(items, id:selection:) { item, isSelected, select in … }`.
Tenra: `AccountSelectorView` (with `SelectableBalanceCard`) and `CategoryCardSelectorView`.
*(5.0.0)* `style: .centered(width:)`: cards of one width side by side, the centred one full size,
the others at 90 % and 75 % opacity (`scrollTransition`), the row's margins centring a card. The
scroll position is the selection itself, so the first layout stands on it and the selection
follows the centre as the row scrolls: the cards have their width before the row is measured, so
the write `.fill` waits for is not lost here. `PickerCarousel`'s row of 4.14.0, moved here as it
was; the default `.fill` is unchanged. Its cards' outline and shadow are not clipped at the row's top and bottom (5.2.0).

#### `OptionCardPicker`
Options as pictures *(6.0.0: the carousel is its only look)*: each option's artwork large in a
phone's shape (180 × 270, `AppRadius.xl`, a hairline edge), its name under it, in a carousel
(`SnapCardPicker(style: .centered(width: 180))`). The centred card is the choice: the accent
outline (`.selectionOutline`, 2 pt) and its name in the accent; the neighbours peek at the
sides, a little smaller and paler, and stand still (`.designKitMotion(false)`), while the chosen
one may move. A swipe or a tap on a neighbour changes the choice, with the selection haptic.

```swift
OptionCardPicker(HomeBackground.allCases, selection: $background, title: { $0.name }) { background in
    BackgroundPreview(background)                       // fills the frame it is given
} settings: { background in
    if background == .photo {
        FormSection {
            PhotosPicker(selection: $item, matching: .images) {
                UniversalRow("Choose a photo", icon: "photo.on.rectangle", titleColor: AppColors.accent)
            }
            .buttonStyle(.plain)
            .rowDividerInset(AppIconSize.lg + AppSpacing.md)    // a picker's label keeps the row's inset to itself
            UniversalRow("Remove photo", icon: "trash", role: .destructive, accessory: .action { … })
        }
        .screenPadding()
    }
}
```

`settings:` *(5.2.0)* is what the app sets for the chosen option, under the carousel, fading from
one option's to the next: `UniversalRow`s in a `FormSection` (a `PhotosPicker`'s label,
`.toggle`, `.slider`, a destructive `.action`; the section's own dividers), empty for an option with nothing to set. Skeleton:
`OptionCardPickerSkeleton()`. Tenra: `HomeBackgroundPicker` (Settings → Background). Before
6.0.0 it also had `style: .list` (`OptionCard`s one under another) and, in `.carousel`, a row of
small cards under one preview ([migration-6.0.md](migration-6.0.md)).

#### `StreamingText`
Text that arrives word by word: words in a `FlowLayout` (`sm` apart, 6 pt between lines), each
new one with `.blurSlideWord`. A word is what the text has between spaces, with its punctuation
(5.1.1), so every character is drawn and the gaps fall where the spaces are; a line in a script
written without spaces (Japanese, Chinese, Thai) is cut into its words, which join with no gap
and wrap between them. A word in the same place with the same text keeps its identity,
so the recogniser's refinements do not replay the entrance. `highlights` tint every word that
overlaps a range (UTF-16, as `NSString` and Speech count). VoiceOver reads the whole text.
Tenra: `AnimatedTranscriptionText` (recognised entities by confidence → highlights).

#### `DateRangePickerSheet`
One calendar of DesignKit's own (5.2.0; the system's two graphical calendars before, which
showed neither the period nor which end was picked). On top the period ("Sep 12 – Oct 3, 2026",
h3) and its length ("22 days", the system's words for the locale), over a field for each end
(`Background.container`, `md` corners), the one the next tap sets outlined (`.selectionOutline`). Under it the
month (h4, arrows to turn it; VoiceOver `pager.previous` / `pager.next`), the weekdays from the
calendar's first one, and the days: the ends in 40 pt filled accent circles with white numbers,
the days between on a pale accent band, today in the accent. A tap sets From (a one-day period),
the next To; a day before the start starts the period there. Cancel (`common.cancel`) dismisses,
Apply (`button.apply`) hands the range, both ends at the start of their day, to `onApply`. Title
`timeFilter.customPeriod`, labels `timeFilter.from` / `timeFilter.to`, or the parameters. Large
detent. Tenra: the time filter's custom period.

#### `.cascadeIn(index:)`
Cards that arrive together: each fades in and rises 12 pt into place `index × 80 ms` after it
appears (gentle spring); removal is the container's transition. Not `staggeredEntrance` (avatars
scaling in). Reduce Motion: the same cadence, no rise. Tenra: the voice input's cards.

#### `PagerArrows`
A chevron on each side of the content, centred on it, screen-padded: accent, or tertiary and
disabled at either end; an arrow steps the index with an ease (the swipe animates itself).
VoiceOver: `pager.previous` / `pager.next`. Tenra: the insight period pagers.

#### `.progressOverlay(isPresented:title:message:)`, `ProgressOverlay`
The screen dims (black 45%) and an `.ultraThinMaterial` panel (`AppRadius.lg`) shows a large
spinner in the accent, the title (bodyEmphasis) and a message (secondary). Disable the screen
under it at the call site. Tenra: restoring a backup.

Since 8.18.0 `.progressOverlay(isPresented:title:message:hero:)` (and `ProgressOverlay(title:message:hero:)`)
puts a view in the spinner's place, one that shows the progress itself, sized by the host:
Tenra's mascot in `.working(progress:)` over a backup's restore. Without `hero:` it is as before.

### From Tenra's last audit *(4.14.0)*

The generic views Tenra still drew itself after its design-system audit (2026-10-15), ported
pixel for pixel; Tenra keeps adapters under the old names.

#### `AmountEntrySheet`
Money put towards something: a sheet with `HeroSection(icon:title:subtitle:)` of what it goes
to, `CurrencyAmountInput` over the `CalculatorKeypad` (the keypad hides while the note is
focused), a multiline `FormTextField` note and `.dateButtonsSafeArea` (today or earlier) with
Save; ✕ and ✓ in the toolbar (`EditSheetContainer(wrapInForm: false)` since 5.0.0, its ✕ read as
Cancel). An amount typed in another currency shows the "≈" line in
`currency` and converts on save through `DesignKitCurrencyConverter.convertSync`; no rate shows
`currency.error.conversionFailed`, no amount `moneyEntry.invalidAmount`, each with the error
haptic. An amount other than the suggested one, or a note, holds the sheet under a swipe down
(9.29.0). `onSave(amount, date, note)` gets the amount in `currency` and the trimmed note (nil when
empty); the sheet dismisses itself with the success haptic. `suggestedAmount` fills the amount in
(what is left of a debt). `onCustomizeCurrencies` is the currency menu's Edit row: the app
presents its own sheet. Tenra: money towards a savings goal, a debt paid back.

```swift
AmountEntrySheet(title: goal.name, icon: goal.icon, subtitle: left, currency: goal.currency,
                 baseCurrency: base, currencies: quickAccess) { amount, date, note in
    store.contribute(amount, on: date, note: note)
}
```

#### `NoticeCard`
A message the app writes to the person, on a card that pads it (its own `cardStyle()` card since
8.0.0, glass or the grey of `SurfaceStyle.fill`; `FormSection(style: .glass)` in 5.x to 7.x,
`ListCard` in 4.14.0): the `leading` picture at its own size
(a mascot, an icon: `NoticeCardMetrics.leadingSize`, 48 pt, since 5.2.0; hide it from VoiceOver
when it says nothing), the title (`bodyEmphasis`) and the message (`bodySmall`, secondary), the ✕
hide button on the trailing edge (a 12 pt secondary cross in a 44 pt tap area, 9.16.0; `hideLabel` for
VoiceOver, `common.hide` by default; none without `onHide`) and the action under the message in
the text's column, so it starts where the text does (`DSButton`, primary, small, a capsule, 9.16.0;
none without `action`; 5.2.0, under the picture before), and a second action after it, a
secondary neutral small capsule (`secondaryActionTitle`, `secondaryAction`; 8.11.0), under the first when the two do not fit in a
line. Answers to the message go between the text and the actions as chips, each with its own icon
and colour (`choices`, `onChoose`; 9.33.0): `SuggestionChips(chips:layout: .wrap)` in the grey of a
container inside a card. What the
message is, when it shows and what the actions do stay in the app. Tenra: "Ten writes" on Home.
Skeleton: `NoticeCardSkeleton(leadingSize:showsAction:)`.

#### `VoiceOrbButton`
The stop button while the voice records: `VoiceWave(style: .orb)` on a 144 pt canvas, swelling
with `level` (nil lets it breathe on its own), a white glyph in the middle ("stop.fill"), the
bounce press style. Only the resting circle (`VoiceOrbButton.restingDiameter`, 80 pt) takes the
tap; anchor a hint to that circle. Read the level in a small view of its own, so its updates
(about 47 a second) redraw the orb only. Tenra: the voice input and its assistant's voice sheet.

#### `PickerCarousel`
Options to try on: the focused option's name (`h4`) and, when it is closed, what opens it
(`bodyEmphasis`, accent, a lock, wrapping in full over two kept lines), then cards side by side
(`PickerCarouselMetrics.cardWidth` 150 pt, the middle one full size, the others at 90 % and
75 % opacity, snapping to the middle: `SnapCardPicker(style: .centered(width:))` since 5.0.0). A card is the option's picture
(`pictureSize`, 96 pt, drawn still, at 40 % when closed), its name kept to two lines, a lock in
the corner when closed and an accent outline (`.selectionOutline`) and name when it is `chosen`. Scrolling and a tap change `focused`; the
app decides what that does (Tenra: Ten tries the accessory on and puts an open one on at once)
and draws the focused option large above. VoiceOver: the name, and `lockedLabel` with the
condition for a closed one. Skeleton: `PickerCarouselSkeleton(pictureSize:)`.

### Assistant *(4.6.0)*

Pieces of a conversation with an assistant. Tenra's assistant is the first user.

#### `ParticleCreature`
The assistant's character: one face, the same moods, gestures, words and things to wear, in a
body the app chooses.

*(9.18.0, the owner's choice)* **Bodies.** `DesignKitTheme.creature: CreatureBody` for the whole
app, `.creatureBody(_:)` for a part of it:

| Body | What it is |
|---|---|
| `.drop` (default) | A drop of clear glass: soft lights in the mood's colours go round inside, their light bends at the wall into a thin rainbow, the swarm runs behind the glass, larger where it is far, pressed at the edge |
| `.slime` | A heavy dome of jelly on the floor, a light in its middle, bubbles going up |
| `.aquarium` | A round bowl: water that sloshes, a goldfish that comes to a finger and chases a coin, up to four coins left on the sand |
| `.spark` | A living flame, as high as the mood |
| `.particles` | The sphere of particles it was, drawn without Metal |

The API is one: an app changes the body and nothing else. Each mood has its colours, stance
(stretched, slumped, leaning), breath and way of moving in every body (`CreatureGlassBuild`), the
swarm keeps the shapes described below (the rings of a thought, the beam of a search, the
network, the ribbon behind a pen, a sign). `.working(progress:)` is light rising in the drop,
the jelly and the swarm, water rising in the bowl, the flame growing.

A finger does more on a body of glass (`isInteractive:`, hero): a tap dents it, sends a ripple
and cheers it up, three make it dizzy; held in place, the lights (the fish, the sparks) gather
under it; moved off at once, it turns the body, which spins on and comes back to face the
person. `.creatureGesture(.coin("₸"), trigger:)` drops a coin into it: the drop and the flame turn
it into light, the jelly swallows and melts it, the bowl keeps it on the sand, and the swarm draws
the sign for 3 s, then the creature is glad. `.glyph(_:)` as a mood starts with the same coin.

*(9.21.0)* What a body of glass wears is a thing in the round, of its own material and colours in
every mood: a striped paper cone with a frill, a crown of gold with stones, a knitted beanie with
a tuft, a velvet taqiya sewn with ram's horns in gold, plastic headphones with soft cups and a
ring of the mood's light, gold round glasses, dark glasses with a glint, a satin mask with sewn
eyelids. It is drawn in Metal in the body's own space (`Shaders/CreatureWear.h`,
`CreatureGlassWear.swift`), so it turns, leans and squashes with the body, the near side of the
body hides what is behind it (clear glass lets it show through), and it drops its shadow on the
body. Each body says where its head, ears and face are (`CreatureGlassKind.Fit`): the crown stands
on the bowl's lip, the flame goes up through it, and a cap presses the flame down. Put on, it
drops onto the head and bounces; a hat lags behind a hop and a lean; taken off, it rises and
fades. The glasses stand round the eyes wherever they look, and frames keep their shape while the
body squashes. The avatar wears them all, its thin parts thicker. A hat goes over the top of the
creature's square by about a seventh of its side: leave it room.

*(9.22.0)* An outfit: one thing in each `CreatureAccessory.Place` at once,
`ParticleCreature(accessories: [.beanie, .scarf])`. The places, in the order they are drawn: `.back`
(`.cape`, on a ribbon with a gold clasp), `.beside` (`.piggyBank`, on the floor, alive; not in the
compact style), `.neck` (`.scarf`, `.bowTie`), `.face` (the glasses, the
mask, `.starGlasses`), `.head` (the hats, the headphones, `.topHat`, `.scholarCap`). Of two things
in one place the later stays (`CreatureAccessory.outfit(_:)`). They keep clear of the eyes, of each
other and of the bowl's fish. A change puts on and takes off only what changed: hats drop from
above, a scarf, a bow tie and a cape close round the body, the piggy bank lands beside it. One thing
is drawn 3 pixels a point; several, or a cape, 2, as the glass (`CreatureWearMetrics.resolution`),
so an outfit costs the GPU about what one thing does. The Gallery's Bodies and their cost shows it
on a phone.

*(9.24.0)* Each body has its manner (`CreatureManner`, ParticleCreatureHabit.swift). The slime crouches
deep, hops low, lands wide and takes a fifth longer; the flame is quick and hops highest, its fire
flaring up with it; the bowl barely leaves the floor and its water tips. The slime, the bowl and the
flame have no hand: they wave and point with all of themselves (the slime sways, the fish swims to
the glass, the flame waves its tongue). While idle with `.creatureAmbience(_:)` a body also does what
only it can, `CreatureBody.habits`: `.ripple` and `.speck` (the Drop: a drop falls on it; it follows
one mote), `.melt` and `.jiggle` (the slime), `.followFish` and `.bubble` (the bowl), `.dart`,
`.flicker` and `.flare` (the flame); and what the things it wears bring, `CreatureAccessory.habit`:
a top hat is lifted (`.doff`), headphones have a beat (`.groove`), it peers over glasses (`.peer`),
bows in a bow tie and a taqiya (`.bow`), shivers in a beanie and a scarf (`.shiver`), poses in a
crown, a cape and dark glasses (`.pose`). A body's own and its things' come twice as often as those
of any body, never the same twice running. `.creatureGesture(.habit(_:), trigger:)` plays one on
request.

The piggy bank is alive on a body of glass *(9.24.0, `CreatureCompanion.swift`)*: it breathes, blinks,
looks about, at the creature and at the person, and now and then peeks round, sniffs the floor, trots
on the spot, shakes itself or sneezes its coin out and catches it. It takes up the creature's mood:
ears up while it listens, eyes on it while it thinks, asleep with it, ears down when it is sad, and
it hops a moment after it. A tap on it is its own: it jumps, squints with joy, hearts go up and the
creature turns to look. With it there `.coin(_:)` falls into the piggy instead of the creature, and
both are glad. `.onCreatureEvent(_:)` tells the app what happened (`.tapped`, `.petted`, `.sneezed`,
`.caughtCoin`), for a line of its own. The creature stands aside for it by 0.16 of its radius. Still
under Reduce Motion, awake and smiling; on the sphere of particles it is the drawing it was.

A new thing is one case of `CreatureAccessory`, one line in its `traits` (its place, what it sits on,
how it swings, what it brings the creature to do, whether it lives), its shape in
`Shaders/CreatureWear.h` under the number the line gives and its outline for the sphere of particles
in `CreatureAccessoryDrawing.of`. Nothing else names the things one by one.

A hand beside a body of glass is solid, dark glasses and the mask cover the eyes whole, and the
hearts, the z's and the question mark stand clear of it. The swarm keeps clear of the face, so no dot reads as a
nose; on a light page the glass is tinted by the mood.

How it is drawn: the body in Metal, from shaders the package ships compiled
(`Shaders/Creature*.metal`), in the same transaction as SwiftUI's Canvas over it with the face,
the hand and the extras, so the eyes never slide on the glass; what it wears is a second Metal
picture over the face, a pixel beside it costing nothing. 30 frames a second at
rest, 60 for 1.6 s after a touch, a mood or a gesture and while it celebrates, 24 in Low Power
Mode or when the phone is hot, with a lower resolution and one ray in place of three
(`CreatureGlassQuality`). When all the bodies on screen take more than a third of the GPU's time
(an old phone, a screen with many of them) they get the same cheaper picture by themselves, and the
fine one back when it is calm. Off screen nothing is drawn and a new mood is there at once. Still
frames (Reduce Motion, `.designKitMotion(false)`, `ParticleCreature.image`) are one picture kept
in memory, the face drawn over it. Where Metal cannot draw (a widget, a notification extension, a
device without it) the creature is the sphere of particles. Under Increase
Contrast a body has a wide edge, deep on a light page and bright on a dark one, and darker eyes.
The Gallery's "Bodies and their
cost" (home screen, Measured) shows the frames, the GPU, the processor and the heat of each on
the phone in the hand.

What follows describes the character and the sphere of particles.

A swarm of particles in the shape of a sphere, its outline a thin rim
of light with a glow round it *(4.7.0; a dark glass sphere held the swarm before)*, a soft core of
its colours inside *(4.9.1)*, with a desk-robot face
(`ParticleCreatureFace.swift`). The two eyes are glowing solid shapes: a rounded lens with a top
lid (its height and slant make it sleepy, cross or sad) and a cheek pushing up from below
(smiling eyes), or an arc (^), a chevron (> <), a heart, a spiral; some moods add a small mouth
(a smile, a frown, an "o", a tongue). A change of mood eases every number of the face (lids
slide, eyes widen); an eye that changes form closes and opens in the new one. Time adds the
gaze (the far eye a little smaller), blinks (a double one now and then), the heartbeat of heart
eyes and the voice in listening eyes.

`mood:` is also a shape of the swarm: `.listening` ripples with `level:` (the voice, 0…1),
`.thinking` gathers into a small core inside three gyroscope rings (each spins in its own plane
while the plane turns round the centre; the core turns as one ball since 5.2.0, a half circle
before), `.answering` talks in phrases while a third of the swarm flows in a tilted ring round
the sphere and waves of light leave its rim *(5.3.0; a bar chart with the face on the tallest
bar before)*, `.working(progress:)` fills the sphere with light from the bottom up as the work
goes, the line shining and rippling, the eyes on it, the core brighter as it fills *(5.3.0)*,
`.glyph("₸")` draws a sign in a ring like a coin, `.celebrating` bursts and gathers back. The face: `.happy` (^ ^, a smile, a bounce), `.celebrating` (> <, an open mouth),
`.surprised` (round eyes, an "o", a swell), `.love` (hearts, a heartbeat), `.proud` (smiling eyes,
sparkles), `.wink` (a tongue, a tilt), `.confused` (one lid lower, a tilt, "?"), `.determined`
(lids slanted down to the middle), `.worried` (lids slanted up, amber), `.sad` (a frown, a tear),
`.sleepy` (half-closed lids, a yawn), `.asleep` (closed, dim, z's).

*(9.26.1; the Drop at every size since 9.28.1)* A sign is one row of dots along the middle of its
strokes: €, $, ₽, ₸ and, since 9.28.1, £ and ¥ in shapes of their own with the bars further apart
(`CreatureSign`), any other character from the typeface's thinnest weight. Only a sphere of particles from about 200 pt has the
dots to fill the letter.

*(8.22.0, from a reference of dotted "thinking" orbs, drawn afresh on Ten's engine)* What it is
busy with: four moods for the steps of an assistant's work, so the person sees what it is doing,
each with the eyes on the work (ParticleCreatureBusy.swift). `.searching`: the swarm stands as a
globe of rows along its parallels (`CreatureGlobe`) and a beam sweeps round it like a radar's
(a turn in about 2.7 s); what it reaches swells out of the globe and comes near (larger,
brighter), and fades behind it; a ripple of size and light rather than a shine, so it reads in
ink on a white page; the eyes follow the beam across the front. `.calculating`: on the same
globe, rounds of three quarter turns of its bands (a third of the sphere each, a new axis each
time) and the three turned back in reverse, each with a little click; when the round comes out
right the core flares, the globe swells a touch and the eyes smile; the eyes on the band that
turns. `.connecting`: about thirty particles (twelve in the avatar) are nodes that wander a
little on the sphere, linked by lines of light to their neighbours (about five each; the far
links behind the core and fainter), five pulses (two) hop from node to node along the links and
light the node they leave and the one they reach; the rest of the swarm is a faint sphere; the
eyes follow a pulse. `.writing`: two particles in three are a ribbon of four lanes (three) that
runs round the sphere behind a pen point, the lanes meeting at the pen; its line is set by where
it is round the sphere, not by the time, so what is written stays in place while the pen moves
on, bright at the pen and fading behind it; the rest a faint sphere; lids lowered, the eyes on
the pen. Each has its colours (cyan, mint, teal, pink at the pen on the violet) and a core a
little brighter than at rest. A still frame (Reduce Motion, `.image`) shows a moment that says
it: the beam on the front, the bands mixed, a pulse on its way, the pen with its line. Their
geometry is computed once a frame and costs 13 to 37 µs for 400 particles.

*(8.22.0)* `.thinking`'s rings carry comets: four particles each, the head nearest, a few a ring
running at 1.6 times the ring's spin, over a faint track (0.7 of its depth) that crawls at 0.15
(`CreatureThought`); the whole ring turned as one before, which did not read on a white page,
where the sweep of light is not drawn. `.listening` without a level rides two waves at their
own pace (one rising, one falling) and the particles on their crests come nearer
(`CreatureListen`). The avatar has fewer, larger particles when it is small (48 at 24 pt, 90
from about 45 pt), their size shrinking more slowly than the sphere's (`Geometry.dot`, the
sphere's scale to the power 0.85: a fifth larger at 40 pt, a third at 24 pt).

`style: .hero` from about 160 pt: the sphere takes 70% of the square, the rest is room for the
burst, the ring, the waves and the extras. `.compact` from 24 pt (an avatar, a tab icon): fewer
particles clipped to the glass; the coin and burst show as happy, an answer only talks. `isInteractive:` (hero): the eyes
follow the finger and squint near it, the particles move aside, a tap scatters them and cheers
the creature up, three quick taps make it dizzy (with a light haptic).

One Canvas at 30 fps (60 while a finger is on it), positions computed from the time; a change of
mood carries each particle from where it was to the new shape in about 0.7 s, staggered, with a
small overshoot. Ambient motion: behind `AmbientMotionGate`, one still frame of the mood under
Reduce Motion, `.designKitMotion(false)` and reduced resource usage. Its colours are its own (its
identity), not the accent. Decorative: hidden from VoiceOver, say what it is doing in text.
`ParticleCreatureSkeleton(style:)`: a grey sphere where the swarm will be.

*(5.3.0)* `.creatureFollowsTilt()`: when no finger is on it, the hero's eyes look to the side the
phone dips to (the in-plane pull of gravity, its slow mean taken away so a new way of holding the
phone becomes the middle in about 3 s), its glances going on on top; one motion manager for all
creatures, running only while one that follows is on screen and moving; no permission, nothing
in the Simulator. `.creatureGesture(_:trigger:haptic: true)` plays the gesture's
`CreatureGesture.hapticCue` with it (a tap for a nod, a wave, a perk; a confirm for a hop; a
warning for a shake, a flinch; a selection for a shrug, a point), under Reduce Motion too.
`ParticleCreature.image(mood:style:accessory:side:colorScheme:scale:)` (`accessories:` for an
outfit, 9.22.0) renders the still frame as
a `UIImage` for a widget, a notification's attachment or a share image (in a widget the view with
`.designKitMotion(false)` draws the same frame).

*(4.7.0, from the owner's references of a sphere made of light)* No glass: the sphere is the
swarm itself, held together by a glow of its colour round it (`CreatureGlow`: 0.2 at the centre,
out to 1.9 sphere radii, the square's edge at most) and a thin rim of light along its outline,
brightest where the light falls (the lower right, drifting round once in about 25 s) with a
glow of its own (since 8.22.0 a radial gradient lit by the rim's light in one layer, the fall-off
of the blurred line it was, `CreatureGlow.haloProfile`: no blur drawn every frame; the answer's
waves glow the same way). The shadow (or the light) on the ground is an ellipse of a round
gradient, soft all round (it had a hard top and bottom). `.compact` has the same glow, inside
its sphere, and the same rim.

*(4.6.1)* It follows the colour scheme. In dark mode it is all light: the swarm, its links, the
glow and the rim add light (`.plusLighter`), with a light on the ground. On a light page light
added to white is lost, so everything is drawn in ink, with normal blending (`CreatureInk`): the
particles 30% deeper and more opaque, without halos, the links and the rim deeper, the face
and a tear 45% deeper with a fainter glow, the z's, hearts, sparkles and "?" in deeper colours,
the glow a faint haze (0.08) and a soft shadow under the sphere. On a dark surface in light
mode, set `.environment(\.colorScheme, .dark)` on it.

*(8.22.0, the owner's request: Ten read faintly on white)* The ink is measured
(`CreatureInkStrength`): every colour is deepened (0.42, 0.3 before) and then taken down,
keeping its hue, while its luminance is above 0.18, so a cyan or a yellow reads like a violet. A
particle at full strength is at least 4.6:1 on white and one of middle depth at least 3.2:1 in
every mood (2.1 to 3.1 before, under the 3:1 a graphic needs), its opacity 0.55 to 1 (0.4 to
0.95). The rim's outline holds all round (0.32 on the far side of the light, 0.1 before; 0.75
where it falls, a third wider), the sphere is a faint disc of its colour inside it (0.07), the
hero's dots are a fifth larger (ink has no halo to enlarge them; the avatar's keep 0.8 of
the ink's opacity, so its face leads), the haze is closer and stronger (0.13
out to 1.45 radii, 0.08 out to 1.9 before) and the shadow deeper (0.24). Under Increase
Contrast (`colorSchemeContrast == .increased`) the cap is 0.1 (7:1 at full strength, 5.1:1 at
middle depth), the outline 0.5 to 0.9, the disc 0.1. The dark is unchanged.

*(4.9.1, the owner's idea)* The core: without the glass the swarm had no body on a white page,
so a soft ball of the mood's colours fills it (`CreatureCore`), from its first colour to its
third: it reaches 1.12 of the particle sphere's radius, just inside the rim at 1.2, its colour
holding well out from the centre before it fades, with no edge. The far half of the swarm is
drawn behind it and the near half in front, so it sits inside. On a light page it is the
creature's body, colour with normal blending (0.55 at the centre, the colours 10% deeper so pale
moods show); in the dark it adds light, fainter (0.3), so the glowing eyes over it keep their
contrast. It breathes with the sphere (swells 6%, brightens 15%), burns 1.3 times
brighter while thinking, dims asleep (0.45) and sleepy (0.7), flares at a tap and fades with the
sphere when it pours into the chart; a change of mood eases its strength like the colours.
`.compact` has it at 0.7 of the hero's strength, inside its sphere.

*(4.10.0, the owner's plan for the assistant as a character)* It speaks and gestures.
`speech: CreatureSpeech("Hi!")` says a line in words of light, with no bubble (the owner's
choice: a comic bubble was a flat sticker beside a creature made of light). Each letter is drawn
on its own (`CreatureSpeechWords` over a `TextRenderer`): it leaves the mouth when its turn comes
(about 35 letters a second, a pause after a comma, 0.18 s, or a full stop, 0.35 s), flies to its
place on a rising arc in 0.4 s, growing from 0.3 of its size, and lands; the mouth talks while
the letters leave (`CreatureSpeechTiming`: open and shut about four times a second, shut in a
pause). The type is SF Rounded bold, scaling with Dynamic Type, centred, offered 240 pt
(`maxWidth:` narrows it, for a creature in a navigation bar), in the mood's main colour: ink on
a light page (its colour 45% deeper, as the face), lighter in the dark (45% towards white) with
a glow of its colour; a soft halo of the page round each letter keeps the words readable over
anything. `emotion:` says how the words live once they land, `.automatic` taking it from the
mood when the line comes (joy for happy, celebrating, proud and love; a thought while thinking;
worry, sadness; a whisper when sleepy or asleep; calm otherwise): `.calm` rests; `.joy` is bigger
and heavier (`title2`), bounces as it lands, a wave of hops runs along it every 1.8 s and
sparkles twinkle round it, the mouth opening wide; `.thought` is slanted, a little pale and
sways, the mouth still and the eyes on the words; `.whisper` is small (`callout`), pale and
glimmers out of a blur, the mouth barely moving; `.worry` trembles; `.dizzy` tilts and sways;
`.sad` sinks and fades a little. `placement:` `.above` (over the sphere) or `.trailing` /
`.leading` (beside it, on the upper side of the rim); the creature's view does not grow for it,
so the screen leaves room on that side. `duration:` `.automatic` (the letters out, then 2 to 5 s
by length), `.seconds(_)` or `.untilChanged`; the words fade when they go. A new line (another
text or `id:`) replaces the one on screen, `nil` takes it away; `action:` makes the words a
button. VoiceOver reads them; the creature stays hidden. Under Reduce Motion the line stands
whole and still. Hero only.

`.creatureGesture(_:trigger:)` plays a `CreatureGesture` each time `trigger` changes, like
`sensoryFeedback`: `.nod` (two dips), `.shake` (twice, the eyes leading), `.hop` (crouch, jump,
squash), `.shrug` (squashed, eyes up), `.flinch` (shrinks and blinks), `.perk` (stretches up,
eyes wide), `.wave` and `.point(.leading / .trailing / .up / .down)`: about 32 particles leave the
sphere, gather into a mitten beside it (no arm) with a soft fill and an outline of the mood's
colours, wave three times or point and poke, and flow back. The sphere moves, turns and squashes
round its bottom with all on it; its shadow stays on the ground and shrinks in a hop. 0.55 to
2 s, then back to the mood; `.coin(_:)` *(9.18.0)* gives it a coin with that sign (4.4 s, all told),
`.habit(_:)` *(9.24.0)* plays one of its own movements (see Bodies above).
`.compact` hops for a wave or a coin and perks for a point. Nothing plays on
appear, under Reduce Motion or with `.designKitMotion(false)`;
`.creatureGestureFrame(_:progress:)` holds a gesture in a still frame (posters, snapshots).

*(4.11.0)* Thoughts and a life of its own. A thought (`emotion: .thought`) comes out of the upper
side of the head towards the words, not out of the mouth, with three dots of light rising from
there to it (1.5, 2.1 and 2.7 pt, each a moment after the other, pulsing softly): the cloud of a
comic thought without the cloud. `CreatureSpeech(symbol:label:emotion:placement:duration:id:action:)`
thinks a picture: an SF Symbol at a large title's size (scaling with Dynamic Type) drawn in about
110 dots of light (`CreatureSymbolDots`, sampled once per symbol) that leave the head one after
another over 0.7 s, fly to their places and bob and twinkle, in the mood's colour with the same
halo and glow as words; `label:` is what VoiceOver reads. The mouth stays still and the eyes look
at it; it goes after 2.6 s (`.automatic`). `.creatureAmbience(_:)` gives an idle hero a life of
its own (`CreatureAmbience`, `.still` by default): with `fidgets` it looks round (to one side, then
the other), stretches with its eyes shut, rocks as if humming or gives two little bounces, the
first after 6 s of quiet and then one in about every 11 s; with `dozesAfter:` it turns sleepy
after that many quiet seconds and falls asleep 5 s later; with `daydreams:` (SF Symbols, the app's
choice of what is on the person's mind) it thinks one of them, taking turns, about every 30 to
60 s while idle and awake with nothing said, for 3.5 s (a picture thought with no label, hidden
from VoiceOver; a daydream does not end the quiet), and with `thoughts:` *(9.24.0)* short lines in words,
in turn with the pictures and hidden from VoiceOver as they are. A touch, a line, a gesture or a new mood ends
the quiet and wakes it. Nothing under Reduce Motion or `.designKitMotion(false)`; a picture with an
empty `label:` is hidden from VoiceOver.

*(4.12.0; this is the sphere of particles, for a body of glass see Bodies above)* It wears an accessory (`accessory: CreatureAccessory?`), drawn in its own light as the
hand of a gesture is: a soft fill and a thin outline of the mood's colours (ink on a light page,
light in the dark), stronger solid parts (a pompom, the gems, the ear cups) and dots of light along
the outline about 0.085 of the radius apart, twinkling. On the head, sitting on the sphere's outline
and moving with it (hops, tilts, squashes): `.partyHat` (a cone askew with stripes and a pompom),
`.crown` (five points, three gems), `.beanie` (a dome with a turned-up band and a pompom),
`.taqiya` (a low cap with a zigzag ornament and a diamond), `.headphones` (a band over the top and
two cups). On the eyes, fitted to them and following the gaze: `.glasses` (two round lenses and a
bridge), `.sunglasses` (dark lenses with a glint, drawn over the eyes), `.sleepMask` (a mask over
the eyes with closed eyes drawn on it). Since 9.22.0 the seven things of an outfit too (see Bodies),
the hero's cape, scarf, bow tie and piggy bank round the sphere. A change puts the new one on, its dots leaving the sphere
one after another and gathering into the outline in 0.9 s, then the outline and the fill come; the
old one comes off in 0.6 s, its dots scattering outward. A hat goes with the sphere when the swarm
pours into the chart. The compact style wears hats only, a little smaller, without dots; the app
decides what it wears and when (Tenra: holidays, a crown on a day it celebrates, a wardrobe).

#### `HeroScene` *(9.7.0)*
A screen's hero picture in layers, for a first launch, a feature's welcome or an empty screen
that sells what it does: an `AuroraBackground` in the tint's colours far behind, `orbit:` symbols
on a tilted ring round the subject (they pass behind it and in front, smaller and dimmer at the
back; one turn in 18 s), the subject floating in front (any view: an `UnlockMedal`, the
creature, a `HeroSymbol`), the title in `h1` and a message rising in with `.cascadeIn`, the
`footer:` button under them. The phone's tilt (the creatures' shared sensor) and a finger's drag
move the layers apart: the aurora least and the other way, the text a little, the orbit more, the
subject most. Still under Reduce Motion and `.designKitMotion(false)`. `HeroSceneSkeleton`.

#### `VoiceConversation` *(9.7.0)*
A spoken conversation with the assistant over the whole screen, made of the creature's pieces:
`ParticleCreature` in the middle (`.listening` with the level, `.thinking`, `.answering` by the
`phase`) swells with the voice; `EdgeGlow` lights the screen's edges and a soft `AuroraBackground`
fills it, both in the mood's colours (`ParticleCreature.glowColors(_:)`); the words being said
(the person's, then the reply; the phase's name while there are none) sit under it; the app's own
buttons (`accessory:`) and `VoiceOrbButton` close the foot. Each new phase plays
`HapticCue.tick`. The microphone, recognition and speech stay in the app. Keys
`voiceConversation.listening` / `.thinking` / `.speaking`, `common.stop`.
`VoiceConversationSkeleton`.

#### `CreatureGlyph` and `CreatureTabLabel` *(4.8.0)*
`CreatureGlyph()` is the creature as a still, one-colour `Shape`, in the outline of the app's body
*(9.18.0; `CreatureGlyph(body:)` for another)*: a drop with a highlight for `.drop`, a dome of jelly for
`.slime`, and for the others a filled core with two capsule
eyes cut out of it, in a ring of twelve dots (`CreatureGlyphMetrics`; 5.2.0, the owner's variant
B: the ring and the eyes alone were too light beside a tab bar's filled symbols). For where the live creature cannot go: a tab bar item and
sizes under the compact style's 24 pt. `CreatureGlyph.templateImage(size:)` (26 pt by default)
is the same as a template `UIImage`, tinted by whatever holds it. `CreatureTabLabel(title:)` is
a tab item: that image over a title. A tab item takes only an image and a text, so the live
creature waits inside the screen the tab opens. Decoration and a label: no skeleton.

#### `MessageBubble`
`MessageBubble(text, role: .outgoing)`: the person's message on the trailing side in the accent,
white text; `.incoming` on the leading side in `Background.card`. `AppRadius.xl`, body text,
selectable, at most the width minus 56 pt on the far side. `failure:` fades the bubble and says
why under it in red; `onRetry:` adds Retry (`common.retry`). *(5.2.0)* A failure shakes the bubble
once, its line rises in under it and the error haptic plays. `.transition(.messageBubble(role))`
(`MessageBubbleTransition`) brings a new message in: the person's grows from its bottom trailing
corner (half size, 12 pt lower) with a light spring, a reply comes into focus from its bottom
leading corner (85%, a 6 pt blur); only a fade under Reduce Motion and `.designKitMotion(false)`.
Give it to messages that arrive while the chat is open, not to the history it opens with. Rich
replies are the app's own views. `MessageBubbleSkeleton(role:)`.

*(8.9.0)* `MessageBubble(markdown:)` (`.incoming` by default) draws an answer's blocks in the
bubble's own size: paragraphs (a single line break kept), `-` and `1.` lists, `#` headings a little
bolder, `>` notes behind a bar, **bold**, *italic* and links (white on the accent in the person's
own bubble); `ArticleBody.Block.parse(markdown:)` reads them. `time:` and `status:`
(`.sending`, `.sent`, `.read`; `message.*` strings) put "14:20 · Read" under the bubble on its side.
A failure that arrives is announced to VoiceOver.

#### `ConversationDivider` *(8.9.0)*
A centred caption between hairlines across a conversation: `ConversationDivider(date:)` ("Today",
"Yesterday", then the day: `Formatting.dayTitle`), a heading for VoiceOver's rotor; or an event,
`ConversationDivider("Ten changed the budget", systemImage: "pencil")`.
`ConversationDividerSkeleton()`.

#### `ActionLog` *(8.27.0)*
The actions an assistant took for one answer, in order: `ActionLog(steps, title:, isExpanded:)`
with `ActionLog.Step(id:_:detail:systemImage:status:)`, each `.running`, `.done`, `.failed` or
`.skipped`. While a step runs every step shows: a 20 pt marker per step on a line (like
`ActivityTimeline`, smaller), the running one's symbol pulses in the accent and its title
shimmers (`.thinkingShimmer`), new steps rise in under the last. When none runs the steps fold
under one line, `ExpandableSection`'s chevron and heading: the title ("Steps" by default,
`actionLog.title`), how many, and "Failed: 1" in `Status.negativeText` when one failed; a tap
opens them, and they leave quickly (`.quickExit(.riseIn)`). A failed step has a red mark and says why
in `detail`; a skipped one is grey. VoiceOver reads each step with its status
(`actionLog.status.*`). A primitive: no padding and no card; it goes under the assistant's
message or in a card. Steps say what was done, as a person would ("Looked at spending", "Created a
budget"), not the tool's name. Also for an app's own work in steps (a statement's import, a
backup's restore). `ActionLogSkeleton(count:)`.

```swift
ActionLog(steps.map { step in
    ActionLog.Step(id: step.id, step.title, detail: step.result, systemImage: step.symbol,
                   status: step.isRunning ? .running : step.error == nil ? .done : .failed)
}, title: String(localized: "assistant.steps"))
```

#### `SuggestionChips`
Prompts a person can send with a tap: `SuggestionChips(suggestions, systemImage:, layout:) {
send($0) }`. `.scroll` is one row that scrolls sideways (`inset:` keeps the first chip off the
edge), `.wrap` lays them in lines (an empty chat). `SuggestionChips(chips:)` (9.33.0) takes
`SuggestionChip`s, each with its own icon and colour (a category). `filterChipStyle()`; nothing stays selected
(a choice that stays is `ChipPicker`). `SuggestionChipsSkeleton(count:)`.

### Content Reveal (Loading Transitions)

#### `.contentReveal(isReady:delay:)`
Fades content in when `isReady` becomes true. Preserves view identity (no `if/else` branching).
Optional `delay` staggers multiple sections for a smooth cascading reveal.

```swift
// Single section
accountsSection
    .contentReveal(isReady: coordinator.isFastPathDone)

// Staggered reveal — sections fade in 50ms apart
historySection
    .contentReveal(isReady: coordinator.isFullyInitialized)
subscriptionsSection
    .contentReveal(isReady: coordinator.isFullyInitialized, delay: 0.05)
loansSection
    .contentReveal(isReady: coordinator.isFullyInitialized, delay: 0.1)
```

**Why not skeletons?** The previous `SkeletonLoadingModifier` used `if/else` branching which destroyed view identity — causing shimmer animation failures, UI jerk on content reveal, and layout recalculation spikes when multiple sections materialized simultaneously. `ContentRevealModifier` keeps content always in the hierarchy (just invisible) and uses simple opacity fade.

#### `.staggeredEntrance(delay:)`
Animates view entrance with scale + opacity pop-in. Used for facepile icon stacks.

```swift
ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
    Icon(source: item.iconSource, style: iconStyle)
        .staggeredEntrance(delay: Double(index) * AppAnimation.facepileStagger)
}
```

Used in: `StaticSubscriptionIconsView`, `LoanFacepileIconsView`.

#### `BlurSlideTransition` (text reveal)
Canonical transition for animated text appearance: insertion slides up from below + un-blurs + fades in; removal keeps sliding up + blurs + fades out. Lives in `Sources/DesignComponents/Effects/BlurSlideTransition.swift`. Use the presets — don't hand-tune parameters at call sites:

| Preset | Params | Use For |
|--------|--------|---------|
| `.blurSlideHero` | slide 24, blur 10 | Block-level text (onboarding hero title/subtitle) |
| `.blurSlideWord` | slide 18, blur 6 | Per-word streaming text (voice transcription). Lighter on purpose — many words can transition at once and per-word blur is the dominant GPU cost |

```swift
Text(phase.title)
    .id(index)
    .transition(.blurSlideHero)

// Per-word (see AnimatedTranscriptionText — stable word IDs ensure only NEW words animate)
Text(token.text)
    .transition(.blurSlideWord)
```

Used in: `OnboardingWelcomeStep`, `AnimatedTranscriptionText`.

#### `AccentGlow` (ambient edge glow)
Blurred gradient circle rising from a screen edge (`Sources/DesignComponents/Effects/AccentGlow.swift`). Static — no animation loop, no hit-testing, hidden from VoiceOver. Tunables in `GlowMetrics` (blur 120, 85% off-screen, hero intensity 0.45).

| Preset | Edge | Tint | Use For |
|--------|------|------|---------|
| `.onboardingAccentGlow()` | bottom, full intensity | `AppColors.accent` | Onboarding screen backgrounds |
| `.heroAccentGlow(icon:tint:)` | top, 0.45 intensity | Resolved from the hero icon | Entity-detail screens (apply to `EntityDetailScaffold`, pass the same `icon`/`tint` as the `HeroSection`) |

`heroAccentGlow` tint resolution: explicit `IconTint` colour (monochrome/hierarchical/palette) → that colour immediately; `.brandService` → dominant logo colour via `DominantColorExtractor` (async — glow renders with the fallback and cross-fades with `gentleSpring` when the brand colour arrives); otherwise `AppColors.accent`. Pure black/white logos yield no extractable accent — the fallback stays.

```swift
EntityDetailScaffold(... hero: { HeroSection(icon: liveCategory.iconSource, ...) })
    .heroAccentGlow(icon: liveCategory.iconSource, tint: .monochrome(liveCategory.color))
```

Used in: `OnboardingWelcomeStep` (bottom), Account/Category/Subscription/Deposit/Loan detail views (top).

---

## 4. View Patterns

How the apps put the components together. Each app's own guide names its screens (Tenra's
`docs/design-system.md` §4, Dalada's `CLAUDE.md`). The Gallery's **Patterns** (8.17.4) builds
these screens from the components with sample data: settings, a detail, the things a person
keeps with loading, empty and error, a dashboard, a conversation, an edit sheet and onboarding.

### Edit sheet: cards, with or without a hero

```
EditSheetContainer(title:, wrapInForm: false, isSaving:, hasChanges:, onSave:, onCancel:)   ✕ and ✓
└── ScrollView
    └── VStack(spacing: AppSpacing.xl)
        ├── EditableHero(…)                  optional: icon, name, amount + currency
        ├── FormSection(header:) {           a glass card of rows, its dividers its own (8.0.0)
        │   FormTextField(style: .row)  or  UniversalRow(title, accessory: .textField(…))
        │   UniversalRow(title, icon:, accessory: .menu / .picker / .date / .stepper /
        │                .slider / .toggle / .action)   (7.0.0)
        │   }
        ├── FormSection(…) { … }
        └── InlineStatusText(…)              validation under the cards
```

With a hero: Tenra's entity edit sheets (account, category, subscription, deposit, loan). Without:
Tenra's rate-change and pay-all sheets; Dalada's forms (trip, catch, check-in, place, gear,
review, thread, checklist, report). Neither app has a system `Form` sheet (§8).

### Money entry

```
ScrollView
└── VStack
    ├── HeroSection(…)                               what the money is for
    ├── CurrencyAmountInput(…, calculatorModel:)     amount, currency chip, the "≈ …" line
    ├── SectionHeader + SnapCardPicker / ChipPicker  source, category
    └── FormSection { … }                            date, note
.safeAreaInset(edge: .bottom) { CalculatorKeypad(…) }
```

Tenra's add and edit transaction sheets and loan payments. The focus rule between the keypad and
a text field is in §6 ("Calculator amount input"). Money put towards something with only a note
and a date (a goal, a debt) is `AmountEntrySheet` (4.14.0), this layout ready-made.

### Detail screen

```
ScrollView
└── VStack(spacing: AppSpacing.lg)
    ├── HeroSection(…).screenPadding().scrollHero()
    ├── GlassEffectContainer { HStack { DSButton(…, iconPlacement: .top); DSButton(…) } }
    ├── FormSection { UniversalRow(…, config: .info, accessory: .info(…)) … }
    ├── the screen's own cards
    └── history: a card per day, SectionHeader(day) and its total over TransactionRow rows,
        a RowDivider under each row's text
.heroAccentGlow(icon:tint:)        a glow tinted from the hero icon
.toolbar { Menu { edit, delete, … } }
```

Tenra builds every entity detail screen this way (its `EntityDetailScaffold`).

### Lists

| List | Built from |
|---|---|
| Things a person keeps (accounts, deposits, loans, debts, goals, categories, subscriptions; trips, places, gear) *(8.0.0)* | `ScrollView` → `CardList(_:layout:mode:selection:onMove:)` with `.cardListToolbar(…)`: a tap opens, a long press shows Edit and Delete (with a confirmation), the toolbar selects and deletes, reorders and adds; no swipe actions. `.cards` for a card per item (`RecurringPaymentCard`, `PayoffProgressCard`, an account's balance), `.section` for rows in one card (subcategories); `CardListSkeleton` while loading, `EmptyState` when there are none |
| Day-grouped history | `List` of `Section`s: header `SectionHeader(day, style: .card) { day total }`, rows `TransactionRow`. Slice the sections (`prefix(visibleSectionLimit)` and a trigger at the end): 500+ sections in a `List` freeze |
| Settings *(8.0.0)* | `ScrollView` → `VStack(spacing: AppSpacing.xl)` of `FormSection(header:)` glass cards of `UniversalRow`s (`.navigation`, `.toggle`, `.action`, …), the screen padded with `.screenPadding()`; no `List` |

### Dashboard

`ScrollView` → `VStack(spacing: AppSpacing.lg)`: `BalanceCard`s in a `UniversalCarousel(config:
.cards)`, a `CashFlowCard`, a grid of `ProgressRingTile`s, `FinanceCard` summaries with
`PackedCircleIcons`. Tenra's Home and Finances tabs.

### Large screens: iPad and Mac *(8.13.0, 8.15.0)*

On an iPad, or in a Mac window ("Designed for iPad"), a screen gets several times a phone's
width. The same screen works there without a check for the device: what changes follows the
width the view gets.

```
ScrollView
└── VStack(spacing: AppSpacing.lg) { … }        the phone's screen as it is
    .screenPadding()
    .readableWidth()                             a centred column, 720 pt at most

ScrollView                                       cards that stand on their own
└── LazyVGrid(columns: AppLayout.cardColumns(), spacing: AppSpacing.lg) { cards }
    .screenPadding()
    .readableWidth(AppLayout.wideWidth)          two or three in a row, 1120 pt at most
```

- **The column.** Every scrolling screen keeps its content to `.readableWidth()`: lines of text
  stay readable and a switch stays near its label. The scroll view itself still fills the screen,
  so the scroll bar and the scroll edge effect stay at its edges. The column grows with the
  person's text size.
- **A grid of cards.** Cards a person opens one by one (games, accounts, trips) go side by side
  in `AppLayout.cardColumns()`: one in a row on a phone, two or three on an iPad. The things a
  person keeps stay a `CardList`, with `layout: .grid` *(8.15.0)*: the same taps, menus,
  selection and dragging, in columns. A form, a
  settings list and rows in one card (`CardList(layout: .section)`) stay one column.
- **A main column and a side column** *(8.15.0)*. A detail screen with one thing it is for and
  summaries around it (a game's trophies with its guide, walkthrough and sessions) puts them side
  by side in `AdaptiveColumns` under `.readableWidth(AppLayout.wideWidth)`, and keeps the phone's
  layout for `narrow:` (often a `ChipPicker` over the parts). The width decides, so when a panel
  opens beside the screen (`.inspector`), or a list beside it in a `NavigationSplitView`, the
  screen goes back to its narrow layout.

  ```
  ScrollView
  └── AdaptiveColumns { main } side: { cards } narrow: { chips + one part }
      .screenPadding()
      .readableWidth(AppLayout.wideWidth)      main | 340 pt side, or the phone's layout
  ```
- **List and detail.** A list and what it opens side by side is the system's
  `NavigationSplitView` (on a phone it collapses into a stack); each column's screen keeps its own
  `.readableWidth()`. A tab bar becomes a sidebar with `TabView { … }.tabViewStyle(.sidebarAdaptable)`.
- **Sheets** are already a readable width on an iPad (the system's form sheet); nothing to add.
- What a large screen lacks (Live Activities on a Mac, the camera) stays behind an availability
  check in the app, never a check for the device.

### Empty, loading, error

- Loading: the component's `<Name>Skeleton` in its place, never a `ProgressView()`; the content
  replaces it with `.transition(.skeletonReveal)` ([motion.md](motion.md)).
- Empty: `EmptyState` (`.standard` on a screen, `.compact` in a card, `.error` for a failure);
  an app's own picture in place of the icon with `EmptyState(…) { artwork }` (4.13.0), as Tenra's
  empty lists show its mascot pointing at the button.
- A card that switches between empty and loaded animates the switch (§9, "Card State
  Transitions").

---

## 5. Decision Trees

### "Which input component?"

```
Amount input?
├── With a currency, a conversion or the calculator → CurrencyAmountInput
│   (calculatorModel: + CalculatorKeypad for the calculator)
├── Large amount alone (a hero) → AmountInput (EditableHero uses it)
└── Compact form row → UniversalRow { FormTextField(style: .inline, keyboardType: .decimalPad) }

Text input?
├── Hero title (large, animated) → AnimatedTitleInput (EditableHero uses it)
├── A field that fills a form row (name, note) → FormTextField(style: .row / .rowMultiline)
├── The value of a labelled row → UniversalRow { FormTextField(style: .inline) }
├── Multiline description outside a card → FormTextField(style: .multiline(min:max:))
├── Single-line form field → FormTextField(style: .standard)
└── A message sent at once (comment, reply) → MessageComposer

Number?
├── Small steps (people, days) → UniversalRow(accessory: .stepper)
└── A value on a range (radius, distance) → UniversalRow(accessory: .slider)

Date input?
├── Transaction (needs Yesterday/Today shortcuts) → DateButtons / .dateButtonsSafeArea()
└── Other (subscription start, deposit posting) → UniversalRow(accessory: .date)

Single-select picker?
├── Few options (2-5) in form → UniversalRow(accessory: .menu)
├── 2-4 exclusive modes → SegmentedPicker
├── Chips (filters, tags, "All") → ChipPicker
├── Many options on a screen of their own → UniversalRow(accessory: .picker)
└── Too many to scan, with search (and "Create") → SearchablePicker (one or several, 8.9.0)

Currency?
└── CurrencyPickerMenu (inside EditableHero and CurrencyAmountInput, automatic);
    the full list → CurrencyList
```

### "Which row component?"

```
A row of a form card or a settings list? (7.0.0)
└── UniversalRow(title, icon:, value:, hint:, role:, config:, accessory:)
    ├── In a FormSection card → config: .standard (the default)
    ├── In a List → config: .settings
    ├── A detail in a padded container → config: .info, accessory: .info / .amount
    ├── What it carries → accessory: .toggle, .navigation, .action, .checkmark, .menu, .picker,
    │   .date, .stepper, .slider, .colors (the table in "UniversalRow")
    └── Content none of them is → UniversalRow(config:leadingIcon:hint:) { … } trailing: { … }

Transaction list row?
└── TransactionRow (2.9.0; NOT UniversalRow). Tenra: TransactionCard, its adapter over Transaction

Balance list row (accounts, wallets)?
└── AmountRow(style: .list, value: .amount) (NOT UniversalRow)

Row with a limit (budget ring around the icon)?
└── AmountRow(style: .list, value: .limit) (NOT UniversalRow)

A part of a whole, an insight's item (amount on the trailing edge)?
└── AmountRow(value: .share / .amount), the info style on UniversalRow(.info)
```

### "Which container?"

```
Modal edit form?
└── EditSheetContainer(wrapInForm: false) over a ScrollView of FormSection cards (§4)
    ├── An entity with an icon and a name → EditableHero on top
    └── Anything else (an action, a payment, a rate change, a report) → the cards alone

Grouping form or settings rows? → FormSection, in a sheet and on a screen alike (8.0.0: no
List screens; a screen is a ScrollView of glass sections)

A list of the things a person keeps (accounts, loans, goals, trips)? → CardList (8.0.0):
.cards, a card per item, or .section, rows in one card; .cardListToolbar for select, reorder, +

Horizontal scroll?
└── UniversalCarousel with appropriate preset

A NavigationStack? → .softScrollEdges() on it (5.4.0), a sheet's too: built with Xcode 27 the
edge under the navigation bar and the tab bar as it comes on iOS 27 is hard (docs/gotchas.md)

A bar over scrolling content? Name its edge style on the scroll view (5.1.0): built with
Xcode 27 the style as it comes is hard, a plate with a line (docs/gotchas.md)
├── Over a chat's thread (a header, Ten) → .safeAreaBar(edge: .top) on the thread, with
│   .scrollEdgeEffectStyle(.hard, for: .top) (5.0.0, the owner's choice; EdgeBackdrop in 4.14.0).
│   Present the chat from the screen, not from inside a scroll view (docs/gotchas.md)
└── Anything else (a form's date buttons, picker tabs, a MessageComposer, a toolbar of chips)
    → .scrollEdgeEffectStyle(.soft, for: edge), what iOS 26 draws as it comes; DesignKit's
    own bars (.dateButtonsSafeArea, IconPicker, .heroScrollEdge()) name it themselves

A control that switches the whole screen (Expenses / Income over a list)? → a .safeAreaBar(edge: .top)
under the navigation bar, with .scrollEdgeEffectStyle(.soft, for: .top): the bar's blur goes on
under it, so it reads as part of the bar and stays while the list scrolls. A picker that is a
form's field stays in the form.

Card-style container?
├── Rows under an optional title → FormSection(header:) (8.0.0; style: .glass in 5.0, ListCard in 4.14.0)
├── A message to the person with a hide button and an action → NoticeCard (4.14.0)
└── Anything else → VStack { ... }.padding(AppSpacing.lg).cardStyle()
```

### "Which icon approach?"

```
Any icon? → Icon (7.0.0); the size decides glyph (< 44 pt, no plate) or tile (≥ 44 pt, a plate)
├── A component's symbol (a check, a chevron, a close, a row's, a banner's)
│   → Icon("checkmark", size: AppIconSize.sm) — a glyph in the colour around it
├── An entity's icon
│   ├── Account → .bankLogo(size:) or .bankLogoLarge(size:)
│   ├── Category → .categoryIcon(size:) or .categoryCoin(size:)
│   ├── Subscription → .serviceLogo(size:) or .glassHero(size:)
│   └── Nil/unknown → .placeholder(size:)
└── In a system bar, menu, swipe action, tab or segmented picker, or inside a line of text?
    → Image(systemName:) / Label: iOS draws it there
```

### "Which feedback component?"

```
Transient post-action result?
└── MessageBanner (.success/.error/.warning/.info)

A notice that stays on the screen or in a card?
└── StatusBanner (.info/.positive/.negative/.warning/.neutral; action → chevron)

Persistent form validation?
└── InlineStatusText (.error/.warning/.info/.success)

What a number means, how it is counted?
└── InfoTip / .infoTip(_:title:) (8.9.0); a value over what was tapped → Tooltip

The outcome of an app's own action, for VoiceOver?
└── AccessibilityAnnouncer.announce(_:) (8.9.0; MessageBanner and DesignKit's failure states
    announce their own)

Entity lifecycle status?
└── StatusIndicatorBadge (.active/.paused/.archived/.pending)

No data to show?
└── EmptyState
    ├── Full screen → .standard
    ├── Inside card → .compact
    └── Error/failure → .error

Asking for a permission (notifications, location, camera)?
└── PromptSheet first, then the system alert from its async onPrimary
```

---

## 6. Formatting & Display

### Amount Formatting

#### Hard rule
**A money value MUST never reach the user without a canonical formatter.** No exceptions for "temporary" code, debug screens, prototypes, or previews that get committed. If you are about to render a `Double`/`Decimal` that represents money, use one of the entries in the decision tree below — nothing else.

#### Decision tree — what to use

```
Rendering a money amount?
├── Standalone view (card, header, list row's trailing amount, chart label)?
│   └── → FormattedAmountText(amount:currency:prefix:fontSize:fontWeight:color:)
│
├── A detail row (label-value row in detail screens)?
│   ├── Single amount → UniversalRow(label, config: .info, accessory: .amount(X, currency: Y, prefix: ""))
│   │                 → InfoRowConfig(... amount: X, currency: Y, prefix: "")
│   │   (renders FormattedAmountText internally, with `value:` fallback for VoiceOver)
│   │
│   └── Composite value ("X / Y (Z%)", "spent / budget", "+A · −B")?
│       → InfoRowConfig(... value: "<accessibility-fallback>", valueContent: AnyView(
│             HStack { FormattedAmountText(...); Text("/"); FormattedAmountText(...); ... }
│         ))
│       NEVER inline composite money rows as plain `Text("\(spent) / \(total)")` — the
│       individual amounts lose smart-decimal collapse and dimmed `.XX` styling, looking
│       inconsistent with adjacent rows.
│
├── Need a plain String (HeroSection.subtitle, composed sentence like "Scheduled: %@",
│   "X / Y (Z%)", accessibilityLabel)?
│   └── → Formatting.formatCurrencySmart(amount, currency:)
│
├── Input component (user typing an amount)?
│   └── → CurrencyAmountInput / AmountInput / AmountDigitDisplay (Tenra: its AmountInputView)
│       (these use AmountInputFormatting internally — do not bypass)
│
├── Compact chart axis label?
│   └── → ChartValueFormat.compactString(amount)
│
├── Storage, CSV, search-match key, persistence?
│   └── → AmountFormatter.format(_:) / .parse(_:)
│
└── Hot-path List/ForEach where you need a NumberFormatter object?
    └── → AmountDisplayConfiguration.formatter (CACHED — never call .makeNumberFormatter())
```

#### Calculator amount input

`CurrencyAmountInput(calculatorModel:)` (Tenra: `AmountInputView(calculatorModel:)`) swaps the system keyboard for an in-app `CalculatorKeypad` driven by `CalculatorInputModel` (pure `Decimal` evaluator `ExpressionEvaluator` — `+ − × ÷`, no `=`, live result). Used in Tenra's `TransactionAddModal`, `AccountActionView`, `TransactionEditView`, `LoanPaymentView`, `LoanEarlyRepaymentView`. (Entity-edit heroes via `EditableHero` stay on the system keyboard — they're forms, not calculators.)

- `CalculatorKeypad(model:size: .compact)` (9.28.0): 44 pt keys instead of 54, 40 pt less in all, where the form above would not fit on a smaller iPhone.
- Host owns `@State CalculatorInputModel`, places `CalculatorKeypad` via `.safeAreaInset(.bottom)`, and mirrors `calc.amountText → formData.amountText` with `.onChange` (validation/save/conversion keep reading the existing amount binding).
- Pre-fill via `CalculatorInputModel(seed:)` (at init) or `.seed(_:)` (in `onAppear`, for defaults computed late).
- ⚠️ **A form with BOTH the keypad AND an inline `FormTextField` (description) must coordinate focus or two keyboards stack.** Pattern: host `@FocusState descriptionFocused`; pass `externalFocus: $descriptionFocused` to the text field; show the keypad `if !descriptionFocused`; wire `CurrencyAmountInput(onCalculatorTap:)` to set it `false`. `FormTextField(externalFocus:)` is optional and defaults to internal focus (existing call sites unchanged).

#### Forbidden patterns (will be flagged in code review)

| Pattern | Why forbidden | Fix |
|---------|---------------|-----|
| `Text("\(amount) \(currency)")` | No grouping separator, no symbol lookup, no smart decimals | `FormattedAmountText(amount:currency:)` |
| `Text(String(format: "%.2f", amount))` | No currency, locale-deaf | `FormattedAmountText` or `formatCurrencySmart` |
| `Text(String(format: "%@%@", "+", Formatting.formatCurrency(...)))` | Manual sign composition | `FormattedAmountText(... prefix: "+")` or `formatCurrencySmart` + read sign from value |
| `NumberFormatter()` allocated inside `body`/`List`/`ForEach` | Per-frame allocation in hot path | `AmountDisplayConfiguration.formatter` |
| `Formatting.formatCurrency(...)` **for display** | Always shows `.00` ("14 924 515.00 ₸") — looks broken for round numbers | `formatCurrencySmart` (or `FormattedAmountText`). `formatCurrency` is reserved for accessibilityLabel and storage |
| `Decimal` / `NSDecimalNumber` rendered via interpolation | Same — no symbol, no grouping | Convert with `NSDecimalNumber(decimal:).doubleValue` and pass to a formatter |

#### Overflow: `AmountDisplayPolicy`

`FormattedAmountText` decides for itself what to do when the container is too narrow — no
call site should hand-shorten an amount.

| Policy | Behaviour | Where |
|---|---|---|
| `.adaptive` (**default**) | `ViewThatFits`: full number → "1,2 млн ₸" → "1 млн ₸" | everything by default |
| `.full` | never abbreviates | amount editors, calculator display |
| `.compact` | always abbreviated | very tight chrome |

Rules that make this safe:
- **A value that fits always renders in full**, so adopting `.adaptive` changed nothing on
  screens whose amounts already fitted. Never pre-shorten by calling
  `Formatting.formatCurrencyCompact` directly in a view.
- Abbreviations come from the system's compact notation
  (`Formatting.formatCurrencyCompact`), so unit names follow the reader's locale —
  including ja/ko, which group by 10 000 (万 / 억), not 1 000. A hand-rolled K/M table
  prints the wrong magnitude there. Pinned by `FormattingCompactTests`.
- A compact string can be **longer** than the full one ("10 тыс. ₸" vs "10 000 ₸"), so a
  candidate is offered only when it is actually shorter; otherwise the full text repeats
  in that slot. Never put an `if` inside `ViewThatFits` — an absent candidate becomes an
  `EmptyView`, which always "fits" and renders nothing.
- VoiceOver always reads the FULL amount (`accessibilityLabel`). An abbreviation is a
  layout concession, not a change of value.
- `.minimumScaleFactor` at the call site still applies, as the last resort after the
  smallest candidate.

#### Reference table

| Context | Function / Component | Decimals |
|---------|----------------------|----------|
| Standalone view display | **`FormattedAmountText`** | Smart (hides `.00`, dims `.XX`); abbreviates only when it doesn't fit |
| Abbreviated amount (fallback only) | `Formatting.formatCurrencyCompact(_:currency:)` | Localized compact ("1,2 млн ₸") |
| `UniversalRow(accessory: .amount)` / InfoRowConfig | **`.amount(_:currency:prefix:)`** | Smart (delegates to `FormattedAmountText`) |
| Composed display string | **`Formatting.formatCurrencySmart(_:currency:)`** | Smart (0 or 2) |
| Accessibility / VoiceOver / CSV | `Formatting.formatCurrency(_:currency:)` | Always 2 (legacy compat — DO NOT use for display) |
| Storage / parse | `AmountFormatter.format(_:)` / `.parse(_:)` | Always 2 |
| User typing | `AmountInputFormatting.displayAmount(for:)` | 0–2 |
| Chart axis (compact) | `ChartAxisHelpers.formatCompact(_:)` | Compact ("12K", "1.2M") |
| `NumberFormatter` instance in hot path | `AmountDisplayConfiguration.formatter` (cached) | Configured |

**Never call `AmountDisplayConfiguration.makeNumberFormatter()` in List/ForEach** — use `.formatter` (cached).

#### Sign and prefix

For signed deltas ("+1 200 ₸" / "−500 ₸"):
- **Negative is automatic** — `NumberFormatter` and `FormattedAmountText` already render `"-1 200 ₸"` for negative `Double`.
- **Positive needs explicit `prefix: "+"`** — pass `prefix: diff > 0 ? "+" : ""` to `FormattedAmountText` or `UniversalRow(accessory: .amount(_:currency:prefix:))`.
- DO NOT compose with `String(format: "%@%@", "+", Formatting.formatCurrency(...))`.

For income/expense `+`/`−` styling in transaction lists, pass the sign as `prefix:` and the colour as `color:` to `FormattedAmountText` (Tenra resolves both from the transaction type with its `TransactionDisplayHelper`).

#### Display configuration *(8.8.0)*

`AmountDisplayConfiguration.shared` carries what a person can set: `symbolPosition` (`.after` / `.before`), `fractions` (`.whenPresent` / `.always` / `.never`), `secondaryGroupingSize` (Indian "12,34,567"), the separators and `separatorsOverrideLocale`. The formatters (`FormattedAmountText`, `Formatting.formatCurrencySmart` / `formatCurrencyCompact`, `ChartValueFormat.compactString`) take an optional `configuration:` and default to `.shared`; the amount field reads it through `AmountInputFormatting.displayAmount` / `cleanPastedAmount` / `liveDisplay` (`configuration:`). Defaults reproduce the earlier output. Dates have their own hook, `DesignKitDateFormat.day` (§0.1).

- **`separatorsOverrideLocale`** (an app that lets the person pick separators sets `true`): the configured separators are the whole number format. The formatter is locale-independent (`en_US_POSIX`): groups of 3 from 1 000 on, then `secondaryGroupingSize` or 3, plain digits and minus, whatever the device's locale (es_ES and it_IT would leave "1234,56" ungrouped below 10 000, en_IN would group by lakh). The configured separators also replace the locale's in "1,2 M" and chart axes. With `false` (the default, Dalada) grouping and abbreviated numbers follow the locale, as before 8.8.1.
- **A symbol before the number** touches it when it is only signs ("₸1 234", "-$1,234", "€1.234,56", "£", "¥", "₹") and keeps a no-break space when it has a letter anywhere in it ("CHF 1’234.50", "R$ 1.234,56", "US$ 1,234", "лв. 1 234", "S/ 1 234", hidden "CHF ••••"); the minus stays first. One rule in `Formatting.attachSymbol`, which `formatCurrencySmart`, `formatCurrencyCompact` and `FormattedAmountText` use. A hidden amount keeps a space after any symbol ("₸ ••••").
- **Thread safety** (8.8.1): `shared` and its cached formatters sit behind one lock. A read returns a copy, a write (the whole value or one property) replaces it and drops the formatters, so the app can change it on the main thread while amounts are formatted on another (Tenra's insights pass runs off the main actor). The formatters are cached by configuration, the whole-number one (`.never`, a round amount) too; a formatter handed out (`AmountDisplayConfiguration.formatter`) is shared: read it, never change it (`makeNumberFormatter()` gives one of your own). Pinned by `AmountDisplayConcurrencyTests`; run it with the Thread Sanitizer after touching the store.

### Currency Symbols

```swift
Formatting.currencySymbol(for: "KZT") // → "₸"
```

Supported: KZT→₸, USD→$, EUR→€, RUB→₽, GBP→£, CNY→¥, JPY→¥. Unknown → code string.

### App-side helpers

Tenra's `TransactionDisplayHelper` (amount colour and sign by transaction type), `DateFormatters`
(storage and display dates) and `CategoryStyleHelper` / `CategoryStyleCache` (a category's icon and
colour, resolved once per row) read Tenra's models, so they stay in Tenra; its
`docs/design-system.md` §6 documents them.

---

## 7. Haptics

Use `HapticManager` for all haptic feedback:

| Event | Call |
|-------|------|
| Navigation tap, filter change | `HapticManager.selection()` |
| Sheet open, picker tap | `HapticManager.light()` |
| Save/confirm success | `HapticManager.success()` |
| Destructive action initiation | `HapticManager.warning()` |
| Validation failure | `HapticManager.error()` |
| Drag/reorder | `HapticManager.medium()` |

View modifier: `.hapticFeedback(.light)` attaches tap gesture haptic.

---

## 8. Forms: cards, not the system Form

Every form in both apps is `EditSheetContainer(wrapInForm: false)` over a `ScrollView` of
`FormSection` cards, with or without an `EditableHero` on top (§4): Tenra's entity edits, loan
payments and rate changes, Dalada's trip, catch, check-in and place forms. Neither app has a
system `Form` sheet left. A new form is built the same way: the rows that fill a card
(`FormTextField(style: .row)` and `UniversalRow` with its accessories, 7.0.0) pad themselves for
it (§10).
`wrapInForm: true`, still the parameter's default, wraps the content in a system `Form` for a
host that wants the grouped-list look.

---

## 9. Animation Guidelines

### Never use hardcoded springs

All animations must use `AppAnimation` constants. Never use inline `.spring(response:dampingFraction:)`.

| Context | Token |
|---------|-------|
| Validation errors, content toggles | `AppAnimation.contentSpring` |
| Amount changes, state transitions | `AppAnimation.gentleSpring` |
| Facepile icon entrance | `AppAnimation.facepileSpring` |
| Chart entrance (opacity+scale) | `AppAnimation.chartAppearAnimation` |
| Chart data updates | `AppAnimation.chartUpdateAnimation` |
| Chart selection banner | `AppAnimation.chartBannerFade` |
| Section fade-in on init | `AppAnimation.contentRevealAnimation` |
| Progress bar expansion | `AppAnimation.progressBarSpring` |
| Visible-overshoot bounce (button press) | `AppAnimation.adaptiveSpring` |

### Animation Modifiers

- **`.staggeredEntrance(delay:)`** — `scale(0.5→1.0)` + opacity pop-in. Use for facepile icons, overlapping avatar stacks. Delay per icon: `Double(index) * AppAnimation.facepileStagger`.
- **`.chartAppear(delay:)`** — `scale(0.94→1.0)` + opacity from bottom. Use for chart containers and card entrances in scrollable lists.
- **`.contentReveal(isReady:delay:)`** — opacity fade-in. Use for staggered section reveals during initialization (home, insights).
- **`.filterChipStyle(isSelected:)`** — includes animated selection transition via `contentSpring`.

### Card State Transitions (empty↔loaded)

Cards with empty/loaded states must animate the transition:

```swift
if items.isEmpty {
    EmptyState(...).transition(.opacity)
} else {
    loadedContent.transition(.opacity)
}
// Outside the conditional:
.animation(AppAnimation.gentleSpring, value: items.isEmpty)
```

### Reduce Motion

Movement-based decorative animations respect Reduce Motion. Two mechanisms:

- **Token layer** — Reduce Motion-aware variants (`adaptiveSpring`, `fastAnimation`, `chartAppearAnimation`, `chartUpdateAnimation`, `heroEntranceAnimation`, `donutSweepAnimation`, `progressFillAnimation`, etc.) return `.linear(duration: 0)` / `nil` when enabled. Route movement (scale/offset/width/arc sweeps) through these.
- **View layer** — for continuous or structural motion (voice glow, border beam, pulsing indicators, staggered card slides, banner scale/offset) read `@Environment(\.accessibilityReduceMotion)` so the view re-evaluates when the setting is toggled mid-session. Prefer this over the static `AppAnimation.isReduceMotionEnabled` read, which does not invalidate a running animation.

**Opacity-only fades are NOT gated** — they aid comprehension and contain no movement, so they should survive Reduce Motion (`chartBannerFade`, `ContentRevealModifier`, banner opacity). Reduce Motion means *fewer and gentler* motion, not zero feedback.

### Ambient motion (continuous redraw)

A `TimelineView`-driven animation that never ends — the voice glow's 30 fps mesh, the border
beam's display-rate sweep — is *ambient*: decorative, information-free, and paying a render
cost every frame it is on screen. Those views go through
[`AmbientMotionGate`](../Sources/DesignTokens/AmbientMotionGate.swift), which suspends them under
Reduce Motion **and**, on iOS 27, while `systemPrefersReducedResourceUsage` is true (the system
asking apps to back off under thermal or power pressure), **and** *(8.22.0)* while the view is
scrolled well out of sight: more than half a scroll view's size outside its visible part, down
or across (`AmbientViewport`, from `onGeometryChange` over `bounds(of: .scrollView(axis:))`). It
starts again before it comes back, so its still frame is never seen, and a card peeking past the
edge of a carousel that does not clip keeps moving.

The gate hands its content a `Bool`; render a **static frame** when it is false (`EdgeGlow`
freezes at `t = 0`) rather than removing the view, so nothing shifts in layout. A loop that has
nothing to show while stopped keeps its frame with `Color.clear` (the skeleton's shimmer, the
border beam). The gate reads a view with no size as no answer and keeps what it had (8.22.2):
content that drew nothing while stopped read as near, started, read as far and stopped again
in one layout pass, without end. Put new
`TimelineView` decoration behind this gate instead of reading `accessibilityReduceMotion`
directly — the iOS 27 signal then comes for free. (DesignKit compiles the iOS 27 branch only
with the iOS 27 SDK — Xcode 27; built with Xcode 26 the gate honours Reduce Motion alone.)

---

## 10. cardStyle Padding Contract

`cardStyle()` = **pure visual only** (shape + surface: Liquid Glass, or the grey of `SurfaceStyle.fill` since 8.12.0; NO padding). Never rely on it for spacing.

### Who owns which padding

| Kind of component | Inner padding | Horizontal inset | Examples |
|---|---|---|---|
| **Card**: has its own surface | Its own: `.padding(AppSpacing.lg)` before `.cardStyle()`, inside the component | — | `TotalsCard`, `LimitProgressCard`, `ComparisonCard`, `CashFlowCard`, `ScoreCard`, `FinanceCard`, `EmptyCard`, `InsightsStatCard`, `SectionHeader(style: .card)` |
| **Compact surface** | Its own, smaller | — | `MessageBanner` (`md`), `ChartSelectionBanner` (`lg` × `sm`) |
| **Row**: no surface, lives in a container | Vertical only, from its `RowConfiguration` preset | The container's: a card's `.cardContentPadding()`, `List` / `Form` insets, or `.screenPadding()` | `AmountRow` (info style), `NetAmountRow`, `ScheduleRow`, `TransactionRow` (`.info`, 12) |
| **List row**: lives only in a `List` | None: the `List`'s row insets give both | `List` | `AmountRow(style: .list)` |
| **Row in a `FormSection` or a `CardList`** | Vertical only (`.standard`: 12, 8.6.0; 16 in 8.0.0, 12 × 16 before): the card pads its rows `lg` at the sides | The card's | `UniversalRow` (`config: .standard`, its default since 7.0.0), `FormTextField(style: .row)`, `ItemRow` (12, 8.1.0), `ChecklistRow` (12, 8.6.0; 8 in 8.1.0), a `CardList(layout: .section)` row |
| **Primitive** | None: the parent places it | — | `Badge`, `TrendBadge`, `FormattedAmountText`, `LinearProgressBar`, charts |

Outer spacing is never a component's: the screen insets with `.screenPadding()` and spaces cards with its stack's `spacing`.

A stack of rows in a card: `FormSection` (8.0.0), which pads them and draws the dividers; by hand, `spacing: 0` with a `RowDivider(inset:)` between rows and `.padding(.horizontal, AppSpacing.lg)` before `.cardStyle()`, no vertical padding on the card: the rows' own 12 pt does it, at the card's edges too (8.6.0). A list of rows is never spaced without dividers (`AppSpacing.sm` without them was allowed up to 8.5.0). A header over the card stands 12 pt above it, as `FormSection`'s does.

A section's rows stand back to back, so each needs its own vertical padding: a row that has none (a `List`-era row, a custom `HStack`) has its text on the dividers. Since 8.1.0 `ItemRow` and `ChecklistRow` pad themselves; a custom row pads itself (`.scaledPadding(.vertical, AppSpacing.md)`, or `.padding`). The apps' lint (`scripts/designkit_lint.py section-rows`, CI) fails on a row of a section that does not, and on a link around an icon row without `.rowDividerInset`.

### Padding that grows with the text size *(8.26.0)*

A row's padding above and below, and a card's (`cardContentPadding()`), grow with the person's text size: `.scaledPadding(.vertical, length)` is `length` at the default size and below, then grows as the body text does, up to half as much again (`AppSpacing.scaledPaddingLimit`, 1.5) at the accessibility sizes: a 12 pt row padding is at most 18 pt, a card's 16 pt at most 24 pt. At those sizes rows and cards stack their parts, and a large text no longer presses against the dividers. The sides keep their fixed padding: a large text needs the width. Every DesignKit row does it (`UniversalRow`, `ItemRow`, `ChecklistRow`, `TransactionRow`, `AmountRow`, `NetAmountRow`, `ScheduleRow`, `FormTextField(style: .row)`); a custom row of a section does it with `.scaledPadding(.vertical, AppSpacing.md)`.

### Rows own their padding

`RowConfiguration` presets:

| Preset | V padding | H padding |
|--------|-----------|-----------|
| `.standard` | 12 (8.6.0; 16 in 8.0.0, 12 before) | 0 (8.0.0; 16 before): the card's |
| `.info` | 12 (8.6.0; 8 before) | 0 |
| `.selectable` | 12 | 16 |
| `.sheetList` | 12 | 16 |
| `.settings` | 4 | 0 |

### Arbitrary content

VStack, HStack, custom cards must add `.cardContentPadding()` (16 pt at the sides, 16 pt above and below growing with the text size, 8.26.0) or `.padding(AppSpacing.lg)` explicitly before `.cardStyle()`. There is no separate "compact card" inset.

### Why H:0 for `.info` and `.settings`

- **`.info` H:0** — a detail row (`accessory: .info`) always lives inside a container with `.padding(.lg)` — adding own H padding would double it to 32pt
- **`.settings` H:0** — `List` / `Form` apply `listRowInsets` (16pt leading/trailing) automatically — rows inside must NOT add H padding
- **`.standard` H:0 too (8.0.0)** — `FormSection` and `CardList` pad their rows at the sides;
  a `.standard` row on a bare `cardStyle()` needs `.padding(.horizontal, AppSpacing.lg)` on the
  stack. `.settings` stays for a row inside a `List` (vertical 4, the list's own row height).

### Dividers inside cards *(8.0.0)*

One divider everywhere: `RowDivider`, under the row's text (after its icon and the space after
it) and short of the card's trailing edge by the card's padding (16 pt), as in a list of
transactions. `FormSection` and `CardList(layout: .section)` draw it themselves; a row says
where its text starts (`UniversalRow` on its own, a custom row with `.rowDividerInset(_:)`). By
hand: `RowDivider(inset: AppIconSize.Tile.sm + AppSpacing.md)` under a row with a 44 pt tile.

---

## 11. AnimatedInputComponents Deep Dive

`Sources/DesignComponents/Amounts/AnimatedInputComponents.swift` contains:

| Component | Purpose |
|-----------|---------|
| `BlinkingCursor` | Animated cursor for text inputs |
| `AmountDigitDisplay` | Animated amount display using single `Text` with `.numericText()` transition |
| `AmountInput` | Self-contained amount input (`AmountDigitDisplay` + hidden `TextField` + focus management) |
| `CurrencyAmountInput` (`CurrencyAmountInput.swift`, 1.10.0) | `AmountInput` (or `CalculatorAmountDisplay` with a calculator) + the currency chip + the "≈" conversion line + the error. Tenra wraps it as `AmountInputView` |

### Visual Digit Grouping via `AttributedString.kern`

⚠️ **Critical for `.numericText()` animation correctness.**

Space characters in the string shift character positions on grouping change ("1 234" → "12 345"), causing **multiple digits to animate**.

`AttributedString.kern` is a styling attribute **invisible to `.numericText()`** — the string stays "12345" but renders as "12 345". Only the actual typed/deleted digit animates.

Used by `AmountDigitDisplay`, so every amount input (`AmountInput`, `CalculatorAmountDisplay`, `CurrencyAmountInput`) groups digits this way.

### Font Sizing

Via `.minimumScaleFactor(0.3)` — handles long amounts gracefully without clipping.

### `AmountInput` Configuration

- `baseFontSize`
- `color`
- `placeholderColor`
- `autoFocus`
- `showContextMenu`
- `onAmountChange`

### `AnimatedTitleInput`

Uses `contentTransition(.interpolate)` — **intentionally different** from `AmountDigitDisplay`'s `.numericText()`. Don't unify.

---

## 12. Amount Formatting Files

Three separate files with distinct purposes:

| File | Purpose | Decimal places |
|------|---------|----------------|
| `Sources/DesignSupport/AmountFormatter.swift` | Stored values: format/parse/validate; `minimumFractionDigits=2` | Always 2 ("1 234.50") |
| `Sources/DesignSupport/AmountDisplayConfiguration.swift` | Global formatter config. **Hot path: `.formatter`** (cached). `makeNumberFormatter()` creates new object — never call in `List`/`ForEach` | Configurable (default 2) |
| `Sources/DesignSupport/AmountInputFormatting.swift` | Input component mechanics: `cleanAmountString`, `displayAmount(for:)`, `groupDigits()`, `formatLargeNumber()` | 0–2 (no trailing zeros) |

### Cache Invalidation

⚠️ **`AmountDisplayConfiguration` cache invalidation**: `shared` is a computed property over a
locked store (`AmountDisplayConfiguration.Store`, 8.8.1). Its setter replaces the configuration
and drops every cached formatter in the same critical section; `shared.prop = x` is a get, a
change and a set, so it goes through the setter too. Formatters are keyed by what they are made
from (separators, fraction digits, secondary grouping, the override, the device's locale when it
is off, whole numbers or not), so a configuration other than `shared` gets cached ones as well.

---

*Last reviewed against the code: 2026-10-12 (3.4.0). Adapted from Tenra's guide on 2026-09-30
(Tenra `74a12c5`).*
