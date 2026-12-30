# Snapshot tests

The unit tests check logic. The snapshot tests check the **look**: every component listed below
is rendered and compared, pixel by pixel within a small tolerance, with a reference PNG in the
repo. A change that moves an edge, changes a colour, a font or a text, or clips a label at a
large text size fails CI, and the PR shows the new image next to the old one.

Tenra's look is the reference for both apps. So a visual change to a shared component is a
decision, not a side effect. With these tests it shows up as changed PNGs in the PR, and nobody
has to catch it on a device.

The components draw their icons in Phosphor, as the apps do (`DesignKitTheme.symbols`, the
`symbols:` of `assertComponentSnapshot`); a test that should show SF Symbols passes `.apple`.

## What is covered

`Gallery/SnapshotTests/`, one file per area. Each test draws a group of variants in the
appearances it lists:

| File | Components |
|---|---|
| `FoundationsSnapshotTests` | typography scale, `AppTypography.numbers` (proportional since 3.4.0) next to tabular figures, primary / secondary buttons (enabled, disabled), the `.dsButton` matrix, `.fadeTruncation()`, `cardStyle`, filter chips, a section and a card on glass and under `SurfaceStyle.fill` (8.12.0, `surfaceStyles`), a frosted card over a gradient (9.20.0, `frostedOnGradient`), `.readableWidth()`'s column (at a large text size too) and `AppLayout.cardColumns()` drawn small (8.13.0, `readableWidth`), `AdaptiveColumns` side by side and folded, drawn small (8.15.0, `adaptiveColumns`), Dalada's accent through `DesignKitTheme.accent`, `AppColors.Palette` as markers (3.7.0) |
| `ButtonsSnapshotTests` | 9.26.0: `DSButton`'s three appearances side by side at every size, on a tint of their own frame (`appearances`), a label that wraps, in the three (`wrappedLabels`), and a flat one in a header, under a text and at the end of a line (`flatInContent`); 9.28.2: a flat one at a header's edge in both layout directions (`flatAtEdge`); two tests without a picture compare the size of the three appearances for every size, icon placement, shape, state and text size |
| `RowsSnapshotTests` | `UniversalRow` and its accessories (settings rows, choice rows, details, a colour row, sliders; a settings card of form rows, `settingsCard`, 6.1.0; a card and a `List` of every kind, `universalRowAccessories`, `universalRowList`, 7.0.0), `SectionHeader` (with an action, 1.15.0), `SelectionIndicator`, `SectionHeader(style: .card)` (a day's header), `ItemRow` in both styles with `MetaLine` (3.6.0) |
| `FormsSnapshotTests` | `EditableHero` (amount, no currency chip), `FormSection` with date and menu rows, `SectionHeader(style: .list)`, `HeroSection`; 3.0.0: stepper, toggle and action rows without icons, `FormTextField` `.row` / `.rowMultiline`, a picker row (in a `NavigationStack`, light and dark; `config: .settings` in a `List`, 4.14.0); all of them `UniversalRow` with an accessory since 7.0.0 |
| `IconsSnapshotTests` | `Icon` (category, circle, rounded square, glass hero, placeholder, brand fallback, a brand logo), `PackedCircleIcons` (glossy symbols; `.flat`; glossy logos with an overflow marble in a `FinanceCard`, from the Gallery's invented brands, 2.9.0; 3.3.0: `.orbit`, and since 4.4.0 `.shelf`, with symbols and with logos in a `FinanceCard`; the shelf wide with four logos, `packedShelfWide`; 36 pt tiles and a "+N" for what does not fit since 4.5.1; whole 48 pt tiles, every style 160 pt wide by default, and a 9-million amount beside the shelf in a `FinanceCard` since 4.15.0, `packedShelfBesideLongAmount`) |
| `CardsSnapshotTests` | `WalletCard` whole and in a `CardStack` (9.25.0, `walletCard`), `FinanceCard`, `RedactableAmount`, `EmptyCard`, `InsightsStatCard`, `AmountRow` (an insight's item), `UniversalCarousel`, `UniversalFilterButton`, `FormSection` with and without a title (`listCards`: `ListCard`'s 4.14.0 references, the same pixels as `FormSection(style: .glass)` in 5.0.0; `style:` is gone since 8.0.0) |
| `FeedbackSnapshotTests` | `StatusBanner` (5 statuses, compact, with an action), `EmptyState` (3 styles; with a mascot for artwork, 4.13.0), `MessageBanner`, `InlineStatusText`, `RecommendationBox`, `StepTracker`, `OnboardingStepIndicator`, `Tooltip` (2.0.0), `PromptSheet` as a permission primer, `OnboardingPage`, `ImportProgressSheet`, `TypingIndicator` (2.2.0, still), `PendingItemCard` waiting and failed (3.6.0), `LoadMoreFooter` failed, with and without a reason (4.1.0), `NoticeCard` full and text only (4.14.0), with two actions (8.11.0), with choices (9.33.0); 5.5.0: `Tooltip` tails by a corner, a long hint wrapped; 8.9.0: `InfoTip` after a label at every text size, the status colours made readable; 8.21.0: `RefreshIndicator` in fixed phases (a half and an almost full pull, refreshing, from the top edge, on colour, Reduce Motion; `refreshIndicator`) |
| `DisplaySnapshotTests` | `Badge`, `TrendBadge`, `StatusIndicatorBadge`, `StatTile`, `Avatar`, `AvatarGroup` (with photos, 5.5.0), `Rating`, `ActivityTimeline`, `MonthCalendar`, `ExpandableText`, `FlowLayout`, `HeroSymbol`; 8.9.0: `RelativeTime` (the forms that read the same on every run), `Badge` and `TrendBadge` in readable colours; 8.20.0: `AvatarGroup` and `MonthCalendar` on a grey `.fill` card, their rings in the card's grey (`knockoutsOnGreyCard`) |
| `ColorsSnapshotTests` | every semantic colour token (`AppColors.Text`, `.Background`, `.Border`, `.Status`, `pale(_:)`): a swatch each, light and dark |
| `ChartsSnapshotTests` | `LinearProgressBar`, `ProgressRing`, `AmountComparisonBar`, `FormattedAmountText`, `Sparkline`, `LineChart`, `BarChart`, `HeroSparkline`, `OrbChart`, `MiniDonut`, `ProportionBar`, `MiniProportionBar`, `HeroProportionBar`, `HeroHalfGauge` (and `style: .bleed` on the page, on colour and empty, 4.2.0), `MiniHalfGauge`, `HeroMilestoneGauge`, `MiniMilestoneGauge`, `HeroBarPair`, `MiniBarPair`, `ChartSelectionBanner` (with the series' names and a note, 8.3.0); 8.3.0: `LineChart` and `BarChart` one per snapshot with their banner, an unfinished last period (`unfinishedPeriod`), a window centred on the last of eighteen periods (`centredWindow`), a forecast and a year ago (`forecastAndYearAgo`), average and limit lines with records (`referenceLinesAndRecords`), stacked bars (`stackedBars`), `CalendarHeatmap` on a fixed day and calendar (`calendarHeatmap`), the banner's change, details and record (`chartSelectionBanner.details`), `MiniBars` (`miniBars`), the person's options over a chart's parameters (`displayOptions`), a window that follows the scroll, with an average's pill on the scrolled plot (`followsScroll`); 8.20.0: a forecast and the selected point on a grey `.fill` card (`forecastOnGreyCard`); 9.34.0: `OverlayLineChart` as a month, read at a day, until payday and below zero (`overlayLineChart`), wide `MiniBars` with dates (`miniBarsWide`) |
| `SummarySnapshotTests` | `TotalsCard`, `LimitProgressCard`, `WeightBreakdownCard`, `CalculationCard`, `NetAmountRow`, `ScheduleRow`, `ComparisonCard`, `CashFlowCard` (loaded, empty), `RecurringPaymentCard`, `PayoffProgressCard`, `AmountRow` with a share, `AmountPercentage` |
| `ScoresSnapshotTests` | `ScoreGaugeCard` (and `style: .hero` on colour and on the page, 4.2.0; a rate with its unit, 4.3.0), `ScoreCard`, `TargetProgressCard` |
| `HeroBackgroundSnapshotTests` | 4.5.0: `HeroSection` with its trend, `HeroBarPair`, `HeroSparkline`, `HeroMilestoneGauge` and `HeroProportionBar` on a hero's colour (each clipped to its box; deep with white pieces in dark mode, pale with black text in light mode since 4.5.1), and `ScoreGaugeCard(amount:)` as a hero; a long amount shrunk inside the arc, `scoreGaugeHeroLongAmount` (4.5.1); a hero on a photo, centred and white in light mode too, `heroOnPicture` (8.14.0); a whole page in a picture's colour, a dark picture and a light one, `pageInPictureColour` (9.23.0) |
| `BalancesSnapshotTests` | `BalanceCard`, `SelectableBalanceCard` (and what a balance becomes, `selectableBalanceChanges`, 9.28.0), `HoldingCard` (grown with a sparkline, fallen with a badge, without a change; 8.2.0), `AmountRow` (accounts; limit rows with and without a limit), `ProgressRingTile`, `ProgressRingTileGrid`, `MetricCard` (mini chart, none, bottom chart), `PromptSheet` |
| `SkeletonsSnapshotTests` | every component skeleton (1.10.0): each card skeleton on its own, rows, charts, gauges and bars, badges, icons, amounts, headers, timeline, the community and progress components (1.12.0), the photos, share card, downloads, articles, session bar and profile card (2.8.0), the transaction row, option card, streaming text and snap picker (2.9.0), the search suggestion line (3.5.0), `ItemRow` and `PendingItemCard` (3.6.0), the hero score and the bleed gauge (4.2.0), the creature, bubbles and chips (4.6.0), a glass `FormSection` of `ItemRowSkeleton`s (5.0.0; `ListCardSkeleton` in 4.14.0), `NoticeCard` and `PickerCarousel` (4.14.0), `CalendarHeatmap` and `MiniBars` (8.3.0); the shimmer is stopped (`.skeletonShimmer(false)` in the renderer); 8.9.0: `SearchablePickerSkeleton`, `ConversationDividerSkeleton`; 8.27.0: `ActionLogSkeleton`; 9.34.0: `OverlayLineChartSkeleton` |
| `CommunitySnapshotTests` | `PersonRow`, `CommentRow` (with a quote and actions), `ThreadCard`, `ReviewCard`, `ReactionButton`, `AchievementTile`, `AchievementProgressRow`, `ChecklistRow`, `ChecklistSummaryRow`, `StatsStrip`, `StreakCard`, `ThumbnailCard`, `ThumbnailRow` (1.12.0), `RatingSummary` (4.1.0); 8.19.0: `StatsStrip` with an `InfoTip` on a counter (`statsStripWithInfo`) |
| `InputsSnapshotTests` | `FormattedAmountText` sign and unit, hidden amounts (`.amountsHidden`, `AmountVisibilityToggle`, the `HeroProportionBar` legend), `CurrencyPickerMenu` and `CurrencyAmountInput` (calculator display, error), `SegmentedPicker`, `ChipPicker` (single / several), `RatingPicker`, `FormTextField`, `TagInput`, `MessageComposer` (empty, quote and error, disabled), search suggestion lines (3.5.0), `CurrencyRow` (3.6.0), `MessageBubble` (mine, theirs, not sent) and `SuggestionChips` (a row, wrapped) (4.6.0), `CalculatorKeypad`, `AmountDigitDisplay`, `FormattedAmountText` in body semibold, `SpentBudgetText`, `PlusTabLabel`, `DSButton` (2.0.0: icon placements, appearances and roles, full width, capsule, tiles), `DateButtons` (`style: .save` too, 9.33.0), `AnimatedTitleInput`, `AmountPercentage`, the currency chip beside the amount and the compact keypad (`trailingCurrencyAndCompactKeypad`, 9.28.0), character counts of `MessageComposer` and `FormTextField` near and over `limit:` (4.1.0), `PickerCarousel` focused on a closed option (4.14.0); 8.9.0: `SearchablePicker` on its screen, a conversation (`ConversationDivider`, `MessageBubble(markdown:)` and its status) |
| `EffectsSnapshotTests` | 2.2.0 motion in its still state: `AuroraBackground` (first frame), `TypingIndicator`, symbols with draw-on / cue / pulse drawn complete; 2.3.0: a goal `ProgressRing` below and at 100 % (with its checkmark), the closed `GlassActionMenu`, `LiveAmountText` at its value; 2.4.0: `VoiceWave` (ribbons, orb, thinking) and `EdgeGlow` at a fixed level, `.thinkingShimmer` in its still gradient; 2.5.0: weighted `AuroraBackground` spots and the aurora `.accentGlow`; 2.6.0: `.holographic` at rest, `ScrambleText`, a `.spotlight`; 4.14.0: `VoiceOrbButton` at a fixed level (`EdgeBackdrop`'s snapshots went with it in 5.0.0); 5.5.0: a `.spotlight` on a corner button with a long message |
| `MediaSnapshotTests` | 2.8.0, from Dalada: `PhotoTile` (with and without a photo), `PhotoStrip` (open, remove), `PhotoGrid` (rounded, edge to edge), `PhotoCarousel`, `ShareCardFrame` (Stories, post; light only, it is an image; led by art, a square cover and a stand-in, `shareCardFrameCover`, 9.27.0), `DownloadRow` (all five states), `ArticleBody`, `LiveSessionBar` (running and paused, clock at 0:00), `PersonRow(style: .card)`, `ChipPicker` with an "All" chip; 4.6.0: `ParticleCreature` in its still frames (every mood; compact idle, happy, love, thinking), on the page since 4.6.1 (in light mode in ink), without its glass since 4.7.0, with its core since 4.9.1; 4.10.0: words of light, joy over it and a calm line beside it, a thought over it and a whisper beside it (light, dark, large text), worry, dizzy and sad beside it (light, dark), and six gestures held halfway (`.creatureGestureFrame`: wave, point right and up, nod, hop, shrug); 4.11.0: a picture thought over it and beside it, the thought's dots from the head (light, dark); 4.12.0: the eight accessories on the hero and four hats on the avatar (light, dark); 8.22.0: the busy moods (searching, calculating, connecting, writing) in the hero and the avatar (`particleCreatureBusy`, light, dark); 9.18.0: all of these in the drop of glass, and `particleCreatureParticles`: the sphere of particles as it was, the fallback without Metal |
| `FinanceRowsSnapshotTests` | 2.9.0, from Tenra: `TransactionRow` (an entry; a pending one on a deleted account with a badge; a transfer), `OptionCardPicker` (the carousel of previews since 6.0.0), `SnapCardPicker`, `StreamingText` with highlights (and in English, Russian, Japanese and Korean with punctuation, 5.1.1), `FlowLayout(alignment: .center)`, `PagerArrows` (`ProgressOverlay` with its spinner has none: the spinner turns on a clock; with a hero it is in `OverlaySnapshotTests`). `DateRangePickerSheet` has none: its calendars show the current month; nor `AmountEntrySheet` (4.14.0): its date buttons show today's date |
| `OverlaySnapshotTests` | 8.18.0: `MomentOverlay` over a phone-sized screen of an app (640 pt tall), with its primary button and a reward (light, dark, large text) and with the dismiss button alone (light, dark), a still `HeroSymbol` for its hero (the confetti draws nothing with motion off); `ProgressOverlay` with a `HeroSymbol` in its spinner's place; 9.30.0: `StoryStage` with a number, two things on a small phone, bars and a figure (`storyStage`) |
| `GalleryPagesSnapshotTests` | 5.0.0: whole Gallery pages in a 440 × 956 pt window, as a person opens them (the section screen in a `NavigationStack`, on the component's page): `PickerCarousel`'s and a centred `SnapCardPicker` on a paging section. A page that crashes the Gallery stops the run, and `scripts/snapshot-tests.sh` prints the crash report (reason and crashed thread) |
| `AvatarLettersSnapshotTests` | 9.26.1: `Avatar`'s initials, a usual pair and a wide one, in circles of 24 to 80 pt at text sizes from xS to AX5, and `AvatarGroup`'s "+N"; 9.28.1: "+2", "+14" and "+142" at 24, 32 and 44 pt in both layout directions (light, dark; `groupCounts`) |
| `CreatureSignsSnapshotTests` | 9.26.1: €, $, ₽, ₸, £ and ¥ of `ParticleCreature(mood: .glyph(_:))` in every body at 100 pt (light, dark), € and ₽ at 170 pt in the bodies of glass; 9.28.1: all six, ₾ and ₹ at 170 pt in the Drop (light, dark; `dropLarge`) |
| `StillPicturesTests`, `GalleryPresetsTests` | 9.26.1: a snapshot waits for a trophy's picture that comes late and names one that never does; the Gallery's presets have their apps' surfaces |
| `CreatureBodiesSnapshotTests` | 9.18.0: `ParticleCreature`'s bodies: every mood of the slime, the aquarium and the spark (the drop's are in `MediaSnapshotTests`), their avatars of 64 to 24 pt, hats and a wave; 9.21.0: `wear`, all eight accessories on each body and its avatars of 40 and 24 pt, `wearLarge` at 180 pt, and `wearMoves`, strips of film of each through a hop, a turn, three taps, a nod, sleep, put on and taken off; 9.22.0: fifteen things in `wear`, `outfits` (four outfits of two to four things on each body and its avatar) and `outfitMoves` (put on together, through a celebration, a hop, a turn, three taps, one changed for another); strips of film from an engine driven by hand at 30 frames a second: `touches` (a tap, a held finger, a turn, three taps, a coin), `gestures` (all of them, a spoken line, dozing off and waking), `answer` (an assistant's work from listening to thanks, in the dark); 9.24.0: `habits` (what each body does by itself, how it waves, points and hops), `habitsOfThings` (what each thing brings) and `piggy` (by itself, petted, with a coin, with the creature's moods); `drawsWhileItMoves`: in a window the live view draws, and stops when it is gone |

Appearances (`SnapshotAppearance`): `light`, `dark`, and `largeText` (light at accessibility
text size AX2, which catches truncation and clipping). References live in
`Gallery/SnapshotTests/__Snapshots__/<File>/<test>.<appearance>.png`.

Not covered on purpose:
- motion itself: the harness sets `.designKitMotion(false)` (2.2.0) next to
  `.skeletonShimmer(false)`, so every component is drawn still in its final state; bursts
  (`.celebration`, `.sparkleBurst`), `.shine`, `.attentionPulse` and `.interactiveTilt` draw
  nothing until triggered and have no picture;
- views that animate continuously on a clock, so no two frames match:
  `.borderBeam()` (drawn only with motion on), `LoopOnboardingHero`'s pulsing ring,
  `BlinkingCursor`, and the spinners of `DSButton(isLoading: true)` and `ProgressOverlay` (2.9.0). Skeletons are covered since 1.10.0: the renderer
  stops their shimmer with `.skeletonShimmer(false)` (Reduce Motion would too, but SwiftUI
  does not let a test set it; `accessibilityReduceMotion` is read-only). `.skeleton(isLoading:)`
  is not: its shapes are the system's redaction;
- full-screen pickers with a search in the navigation bar: `IconPicker`, `CurrencyList`;
- `ConvertedAmount`, `RecurringPaymentCard`'s converted line and `CurrencyAmountInput`'s
  "≈" line (its snapshot is in the base currency, so without the line): they draw nothing until
  the host app's currency converter answers, and in a snapshot run it had not answered when the
  picture was taken (October 2026), so a `ConvertedAmount` snapshot showed an empty line;
- containers whose look is the system's (`EditSheetContainer` is a `Form` in a navigation bar)
  or that fill the screen (`OnboardingPager`, and
  `NotificationPermissionPrompt`, which is `PromptSheet` with Tenra's wording);
- `HeroBarPair`'s tooltip: it shows on a tap, and the selection is the view's own state (the
  `Tooltip` itself is covered);
- screens that need app data;
- the Gallery's Updates screen: its text is CHANGELOG.md, which grows with every release, so a
  picture would need recording each time. `ChangelogTests` (swift-testing, in the same target)
  checks instead that the bundled file reads into every release and section.

All of them have a specimen in the Gallery.

## How it works

- The tests are a unit-test target **hosted in the Gallery app** (`Gallery/project.yml`,
  `GallerySnapshotTests`). Each component is put in its own `UIWindow` in the app's scene and
  drawn with `drawHierarchy`, so Liquid Glass, materials and UIKit-backed controls (switches,
  segmented pickers, text fields) render as on a device. A test bundle without a host app
  cannot do that.
- `assertComponentSnapshot(_:width:appearances:)` (`SnapshotSupport.swift`) wraps the view:
  360 pt wide, `AppSpacing.lg` around it, `AppColors.Background.page` behind, animations off, US
  English locale. It waits 1.5 s for `onAppear` and layout, measures the view again and
  resizes the window if it grew (a view that measures itself, like `ExpandableText` adding its
  More button, would otherwise be cut off at the top and bottom; the log lists those as
  `SNAPSHOT-RESIZED <test>.<appearance>: <old> → <new> pt`), then captures every 0.4 s
  until three frames in a row are identical, for up to 8 s (Liquid Glass animates its shadow
  for a moment; two frames were not enough between stacked cards, whose shadows can hold still
  for one interval and move again). Before that it waits until every still
  picture of a 3D trophy in the view is drawn (9.26.1, `StillPictures`: `TrophyCup`, `TrophyShelf` and
  `UnlockMedal` with `isLive: false` are pictures rendered on the CPU after the view appears, and an
  empty place holds still too); one that does not come in 90 s fails the test by name, and the log has
  `SNAPSHOT-WAITED <test>.<appearance>` with the time. A snapshot that never settles prints
  `SNAPSHOT-UNSETTLED <test>.<appearance>` to the log. When the run compares (not when it
  records), a render that differs from its reference is drawn once more in a new window and
  only the second one is asserted (`SNAPSHOT-RETRY <test>.<appearance>` in the log): Liquid
  Glass now and then draws a tall card without the shading along its bottom edge for a whole
  render (October 2026, about one tall-card render in 25 at large text; a probe showed the
  shading either there from the first frame for 10 s, or not). The comparison is as strict as
  before; a real change differs twice and fails. The PNG is the
  component's own frame: the shadow glass casts around a card falls outside it, and the
  simulator renders that shadow a little differently from run to run, while the component's
  own pixels do not change. Then it compares with
  [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing)
  (`precision: 0.995, perceptualPrecision: 0.98`: anti-aliasing noise passes, a moved edge
  does not). Images are 2x whatever the simulator.
- swift-snapshot-testing is a dependency of the **Gallery project only**. The DesignKit package
  has no dependencies, so Tenra and Dalada never fetch it.
- Tests run one at a time (`@Suite(.serialized)` on `ComponentSnapshots`).
- Glass needs room and a screen. The window holds 24 pt of plain background around the
  captured area (glass bends what lies just outside a card's edge) and must fit on the
  screen: where it does not, glass and its shadow render differently from run to run. A
  360 pt component is exactly the Pro Max's 440 pt; a test whose window does not fit fails
  with "does not fit the screen", so split it or narrow it.

**One Liquid Glass card per snapshot.** Glass reflects what lies next to it: a card beside or
under another shows a faint copy of its neighbour's content along the edge and in the gap. That
reflection is stable within a run but appears in some runs and not in others, so a test that
puts two glass cards side by side failed now and then with nothing changed (`financeCards`,
`scoreCards`, `statCards` in October 2026; `messageComposer`, three glass fields in a column,
settled half a pixel apart from run to run). Give each glass card its own snapshot with
`assertComponentSnapshot(_:named:…)` (`<test>.<named>-<appearance>.png`); a row of chips or
buttons that belongs together stays one snapshot.

## CI

The `Snapshot tests` job in `.github/workflows/ci.yml` runs `scripts/snapshot-tests.sh` on
every push and PR that can change what it renders (CI's `What to build` job,
`.github/scripts/ci_changes.py`: not for docs, release notes or tooling, and a PR of a
`claude/**` branch leaves it to the branch's push run) and on every manual run. On a failure it uploads the images that differ as the `failing-snapshots`
artifact. Open them next to the references in the PR's diff. The job log has the same in
text: the library's message for each failing image (which reference, how much it differs)
under "Snapshot differences", and each failing image base64-encoded between
`BEGIN-SNAPSHOT-PNG <path>` and `END-SNAPSHOT-PNG` (decode with `base64 -d`).

The job pins **Xcode 26.6** and picks **iPhone 17 Pro Max** on the newest installed iOS
runtime. References depend on the iOS runtime (glass, text rendering). So moving the pin is
its own PR, together with re-recorded references.

## Recording and updating references

References are recorded on CI, not on a laptop, so they match what CI compares with:

1. Push the branch.
2. Run the **CI** workflow manually on that branch (Actions → CI → Run workflow, or the API)
   with `record_snapshots`:
   - `missing`: only tests that have no reference yet (a new test or appearance); a new
     reference is the picture two renders agree on (8.0.1), drawn a third time when the
     first two differ, so a render without the glass shading does not become the reference;
   - `failed`: only references that differ (after an intentional visual change); like a
     normal run it draws a differing snapshot a second time and writes it only if it still
     differs (2.4.0), so a render that lost the glass shading is not written over a good
     reference;
   - `all`: every reference (after moving the Xcode pin).

   With `record_only: Media CreatureBodies` (9.18.0) it records only those suites, in minutes, and
   runs no other macOS job: for the pictures of one component while it changes.
3. The snapshot job commits the PNGs to the branch (`test(snapshots): record references`).
   That push does not start CI, so run CI on the branch again with `record_snapshots: never`,
   or push again. It must be green. A recording run validates nothing: it writes what it
   draws, so only a `never` run (or the PR's run) says the references hold.
   Pushing code while a recording runs is fine (3.1.0): the job rebases its PNG commit onto
   the branch and pushes again, and stops with an error only if the same images changed on
   the branch.
4. Review the changed PNGs in the PR. They **are** the visual change. Call it out in the
   release notes, since it lands in both apps.

Recording is ignored on `main`: references change only through a PR.

Locally, on a Mac with the same Xcode: `scripts/snapshot-tests.sh` compares, and
`SNAPSHOT_TESTING_RECORD=failed scripts/snapshot-tests.sh` records. A Mac with another Xcode or
another runtime records slightly different pixels, so commit references recorded by CI.

## Adding a test

```swift
extension ComponentSnapshots.Display {
    @Test func myBadge() async {
        await assertComponentSnapshot(
            HStack { MyBadge("New"); MyBadge("Old", style: .muted) },
            appearances: [.light, .dark, .largeText]
        )
    }
}
```

- Show the variants side by side in one test: fewer images, the same coverage.
- No dates from the clock, no network, no random data. Pass fixed values, like
  `CalendarRange(today:calendar:)` in `monthCalendar()` and the chart points without dates.
- No system compact date picker showing a date: even with a fixed date its label took the short
  style ("6/17/26") in some runs and the medium one ("Jun 17, 2026") in others, on the same
  image, simulator and Xcode (October 2026). `formSection()` shows a date row with a time
  (`.date(_, components: .hourAndMinute)`), which has one style.
- Turn off entrance animations where the component has a switch (`animatesOnAppear: false`).
- Texts are passed in. Keys from the host bundle would render as raw keys.
- Then run CI with `record_snapshots: missing`.
