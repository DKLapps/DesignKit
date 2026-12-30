# Where the apps could use more of DesignKit

A list for the app sessions (5.2.0, the owner's review): DesignKit components no app uses yet, and
screens that load without the reveal the rest of the app has. Each line is a proposal, not a
decision; the app's session decides and does the work in the app. When an app starts using a
component, CI's `Gallery badges` job asks for the Gallery page's `apps:` to name it
([gallery-structure.md](gallery-structure.md)); it reads Tenra, Dalada and, since 8.17.1, Platina.

Checked against the three apps' `main` on 2026-12-14, all three at DesignKit 9.2.0 (the first pass
was on 2026-11-24; what the second one found is under "December 2026" at the end).

Both apps took their part of the list in October 2026: Tenra on 2026-10-17
([Tenra#79](https://github.com/DKLapps/Tenra/pull/79)), Dalada the same day (its `main`,
0919342, TestFlight build 140). What is left is what neither app has a place for yet.

## Skeleton to content without `.skeletonReveal`

Platina: ten screens put a skeleton in place of their content and swap it without the reveal
(the library, a game and its friends, a trophy's help, the catalog and its search, the profile, a
friend and the friends, the year in review). Tenra and Dalada: none known. Tenra's `LinkPaymentsView` and `InsightsView` (its feed's first load) and Dalada's
achievements, the photos of its catch and check-in forms, close friends, comments and community
(reviews, threads, a thread's page, the review form) reveal since then.

## Where the list's components went

| Component | Tenra | Dalada |
|---|---|---|
| `StatusBanner` | import, saving and backup errors | offline maps: no network, areas that failed to download (a tap retries), mobile data |
| `Tooltip` | through `.spotlight`: Home's categories on the first launch, Save in a new transaction, the voice input | the map's buttons on the first open, through `.spotlight` (a `Tooltip`'s tail was always at its centre; 5.5.0 adds `arrowAlignment:`, and `.spotlight`'s tail now stays over a corner button) |
| `StepTracker` | the CSV import | a new place in three steps |
| `HeroSymbol` | the import tab, the CSV result | its placeholder screens (`EmptyState { HeroSymbol }`, seven screens) |
| `OnboardingStepIndicator` | inside DesignKit's onboarding containers | after the first sign-in: consent, then the username |
| `TypingIndicator` | no longer: the assistant's step in words under `.thinkingShimmer`, Ten thinking over the thread | (Platina: Plati until its reply) |
| `LiveAmountText`, `SpentBudgetText` | the balance after a transaction, a category's budget | |
| `.sparkleBurst` | money put towards a goal | |
| `AvatarGroup` | | a trip's members in one row with their names, a tap opens the list (initials; with 5.5.0 its `PersonAvatar` can go in the group's `avatar:` slot for photos) |
| `TagInput`, `FlowLayout` | | gear tags with suggestions and `maxTags: 10`; the gear filter's chips and a place's badges |

`ChartSelectionBanner`, `ChartZoomControls`, `.chartDrawIn` and `AmountComparisonBar` reach
Tenra's screens inside DesignKit's charts and `CashFlowCard`.

## Components no app uses

Some are used inside other DesignKit components (`AmountInput` in `EditableHero`, `VoiceWave` in
`VoiceOrbButton`, `Tooltip` in `.spotlight`, `ChartSelectionBanner`, `ChartZoomControls` and
`.chartDrawIn` in the charts, `AmountComparisonBar` in `CashFlowCard`, `SquareImageCropper` in
`IconPicker`'s Photo tab): an app gets them there and needs them on their own only for a screen of
its own. Unused, without a place proposed yet: `AmountVisibilityToggle` (Tenra hides amounts its
own way), `AmountDigitDisplay`, `AmountPercentage`, `AnimatedTitleInput` (inside `EditableHero`),
`.attentionPulse`, `.grain`, `.accentGlow`, `.ripple`, `.dissolve` (Dalada took it in 2.7.0 and has
dropped it since), `.textReveal`, `.staggeredEntrance`, `.hapticCue`, `ScrambleText`, `ChipFlow`
(8.27.0) and `.formCardStyle()` (benchmark.md, round 5, item 37: to deprecate).
`.scrollReveal` is Tenra's since this list was first written.

## The wow plan's first wave *(9.5.0)*

Places proposed for the apps (docs/archive/plans/2026-12-14-wow-ui.md):

- `HeroValueChart`: Tenra's home (net worth, over its periods) and an asset's screen; Platina's
  profile (trophies over time).
- `UnlockMedal` in a `MomentOverlay`: Platina when a trophy is earned (the tier is the trophy's
  grade); Dalada when a summit or a goal of a season is reached; Tenra when a goal is saved up.
- `.zoomSource` / `.zoomDestination`: Platina's game covers (library, a friend's games) into the
  game screen with `.heroBackground(picture:)`; Dalada's places and trip photos (`ThumbnailCard`,
  `PhotoGrid` → `PhotoViewer`) into their screens; Tenra's asset cards into their detail.

## The wow plan's second and third waves *(9.6.0, 9.7.0)*

- `StoryPlayer` with `StorySlide`, `StoryNumber`, `StoryRanking` (9.6.0): Platina's year or month
  in trophies; Tenra's month or year in money; Dalada's season or a finished trip.
- `TrophyShelf` (9.6.0): Platina's trophies of a game and its profile's collection, with
  `style: .cup` (9.8.0) since its trophies are cups; Dalada's achievements as medals.
- `TrophyCup` (9.8.0, 3D since 9.9.0): Platina's trophy screen and, in a `MomentOverlay`, the
  moment a trophy is earned (the tier is the trophy's grade); `UnlockMedal` stays for Dalada and
  Tenra.
- `CardStack` (9.6.0) of `WalletCard`s (9.25.0): Tenra's accounts, a tap opens the account
  (`onOpen:`), whose screen has the same card for its hero.
- `ElevationProfile` (9.7.0): Dalada's route and place screens, its `onScrub` moving the map's dot.
- `VoiceConversation` (9.7.0): Tenra's voice input to Ten (in place of its own voice screen);
  Platina's Plati.
- `HeroScene` (9.7.0): each app's first launch and a feature's welcome (Platina with an
  `UnlockMedal`, Tenra with Ten, Dalada with a `HeroSymbol`).

## Finance references *(9.17.0)*

From the finance pass on Mobbin and 60fps.design (2026-12-22):

- `PaymentCard`: Tenra's account screen for a card account (Freeze and Show details as round
  buttons under it, the details after Face ID), and the card on top of its `CardStack`.
- `SpendPaceChart`: Tenra's budget screen and a budget category's detail (what is left this
  month, at what pace).
- `OverlayLineChart` (vNext): Tenra's Analytics, this month over the last one day by day and the
  money left until payday.
- `SlideToConfirm`: Tenra's transfer between accounts and a debt's repayment; Dalada's finishing a
  trip.
- `TransferSwapButton` (9.28.0) with `SelectableBalanceCard(newAmount:)`: Tenra's transfer between
  accounts. It had `TransferRoute` with `QuickAmountChips` for a week and the owner went back to the
  account carousels (Tenra PR 285), so no app uses those two now.
- `SplitEditor`: Tenra's shared expense; Dalada's trip costs among its members.
- `UpcomingPayments`: Tenra's subscriptions and loans (the next week on Home or Finances).
- `ReceiptCard`: Tenra's transaction detail when it has a statement's or a receipt's lines.

## 8.9.0: proposals for the new components

Benchmark round 4 (docs/benchmark.md, against Meta's Astryx) added these. Where they went by
2026-11-25, and what is still a proposal. Dalada decided its part in
[Dalada#80](https://github.com/DKLapps/Dalada/pull/80) and Tenra its part in
[Tenra#164](https://github.com/DKLapps/Tenra/pull/164) (taken, or declined with the reason):

| Component | Tenra | Dalada | Platina |
|---|---|---|---|
| `InfoTip` | declined: every figure proposed explains itself on its screen (Financial Health's weighting card and each part's explanation, "How it's calculated" on the forecast and "For today", By day's footnote), and every figure on Analytics is a link to that screen, where an ⓘ would be a button inside a button | uses it: a place's pressure over 24 hours and when it is steady (`.infoTip`). Declined where proposed: routes have no difficulty, and `StreakCard` and `RatingSummary` take strings only, with no place after a label for an ⓘ (proposed: an `info:` on both cards) | the share of players who earned a trophy: over its rarest trophies, and by the counter on a trophy's screen (`StatsStrip`'s `info:`, 8.19.0, with its next pin) |
| `RelativeTime` | uses it | uses it | uses it |
| `SearchablePicker` | the subcategory picker of the transaction forms (several, with "Create"; one to link from a category's subcategories); declined for the category (the form's chip row; a category needs its icon and colour) and link payments (transactions, with their amounts and days) | uses it: gear for a packing list (several, with "Create"). Declined: a place's type, nine fixed types in a menu row | uses it |
| `MessageBubble(markdown:time:status:)` | `MessageBubble` with plain text for the person's questions; Ten's replies stay on the page between their cards, their Markdown read by `ArticleBody.Block.parse(markdown:)` (in place of Tenra's copy); time and status declined (nothing is delivered to a person; the day lines say when) | declined: a thread is a public discussion of `CommentRow`s (author, avatar, quote, reactions), with no read state and no chat | Plati's answers in Markdown |
| `ConversationDivider` | the chat's days, once a thread is not all from today (every kept message keeps its date); "Ten changed the budget" declined: the draft card says Saved, with Undo | declined: each `CommentRow` shows its own time, and nobody joins a public thread | uses it |
| `AccessibilityAnnouncer` | "Saved" when the add form, a transaction's edit or an account's top-up or transfer closes on save; "Import complete, N operations" when a statement's review closes; backups and restores speak through their `MessageBanner` | uses it | uses it |
| `AppColors.Status.*Text`, `AppColors.readable` | proposed: its own status texts on tints (a category's badge) | uses it: its own status text and marks (errors, a paused trip, off route, "pending", verified). Its rule statuses are `Badge` and `RecommendationBox`, readable already; it has no map legend | a trophy row's metal and earned date on the grey card (the metals read at 2.1 to 3.6:1 as text) |
| `scripts/designkit_lint.py` | runs it in CI and after each pin bump | the same | runs it in CI |
| `scripts/sync_agents_block.py` | its CLAUDE.md, after each pin bump in `designkit.yml` | the same | its CLAUDE.md, after each pin bump in its `designkit.yml` (since 2026-11-25) |

## Platina

Platina (2026-11, a PlayStation trophy tracker) draws all of its interface with DesignKit, on the
grey surfaces (`DesignKitTheme.surface = .fill`, 8.12.0) and in a column on the iPad and the Mac
(`.readableWidth()`, 8.13.0); the Gallery's pages carry its badge since 8.17.1. The first app to
use `SearchablePicker`, `ConversationDivider`, `MessageBubble(markdown:)`, `.readableWidth()` and
`.heroBackground(clearHeight:picture:)` (its game screen, 8.14.0); its profile puts its sections
side by side on an iPad (`AppLayout.cardColumns`) and its play days in a `CalendarHeatmap`. Since
Platina#2 an `InfoTip` explains the share of players who earned a trophy, over its rarest trophies
and, with `StatsStrip`'s `info:` (8.19.0), by the counter on a trophy's screen.

**Its accent (the owner's choice, 2026-11-25): Plasma**, light `#D6006F`, dark `#FF4FA0`, in place
of `#3573BA`, whose links read at 3.5:1 on a dark grey card. Platina's session sets both: its
asset-catalog `AccentColor` (a light and a dark appearance) and `DesignKitTheme.accent` in
`App.init()`, as a pair:

```swift
DesignKitTheme.accent = Color(UIColor { $0.userInterfaceStyle == .dark
    ? UIColor(red: 1, green: 0x4F / 255, blue: 0xA0 / 255, alpha: 1)
    : UIColor(red: 0xD6 / 255, green: 0, blue: 0x6F / 255, alpha: 1) })
```

The Gallery's Platina preset shows it (8.21.0). Its pull to refresh is `.dsRefreshable` (8.21.0).

## Ten (ParticleCreature) in Tenra

9.18.0 gives the character bodies: Tenra's Ten is `.drop`, Platina's Plati `.slime`
([decision](decisions/2026-12-23-creature-bodies.md)). For an app to add: the coin
(`.creatureGesture(.coin("₸"), trigger:)`) when an income or a saving is recorded; the aquarium
and the flame as skins a person opens.

Since Tenra#79 Tenra's code uses all of the creature: both styles, `CreatureGlyph` (tab, toolbar,
menu), every accessory, `.creatureAmbience`, touches, every mood, every emotion of its speech and
every gesture. Where the 5.3.0 additions went:

| Added | In Tenra |
|---|---|
| `.working(progress:)` | while a statement is read, from the importer's pages |
| `haptic: true` | the gestures of the chat's reactions |
| `.creatureFollowsTilt()` | Ten on Home |
| `ParticleCreature.image` | insight notifications and the weekly digest (Tenra has no widget) |

And the moods the list proposed: `.listening` with the voice level in the voice sheet's title,
`.proud`, `.surprised`, `.love` and `.wink` for the assistant's new reply moods (a shake for an
empty answer; `.surprised` also at a spending spike or a large expense), `.glyph` with a money
card's currency sign, `.determined` after three tools, `.sleepy` late at night, `.perk` at a new
"Ten writes" card.

8.22.0, proposed: the busy moods for the steps Tenra already writes under `.thinkingShimmer`
while Ten thinks, the step's mood beside its words: `.searching` while it looks through the
transactions (a search, a category's history), `.calculating` for sums, a forecast, a budget's
check, `.connecting` while a tool changes the person's data (and Platina's Plati while it syncs
the trophies), `.writing` once the reply is being written (Plati too), `.thinking` for the rest.

## December 2026: the second pass

The three apps' `main` on 2026-12-14, all at 9.2.0, against the Gallery's 213 pages: 33 pages are
in all three apps, 48 in two, 109 in one, 23 in none. Each app's design lint (the version it pins)
is clean; Dalada's baseline keeps 38 values, in its share pictures and its trip's Live Activity
(benchmark.md, round 5, item 34). The proposals below are for the app sessions, as before.

| Proposal | Tenra | Dalada | Platina |
|---|---|---|---|
| `.skeletonReveal` where a skeleton gives way | has it | has it | its ten screens above |
| Zoom transition from what was tapped (`.matchedTransitionSource` and `.navigationTransition(.zoom)`) | has it on 15 screens | none yet: a place's card to its screen, a photo to `PhotoViewer`, a person to the profile | none yet: a game to its screen, a trophy to its screen (the components' part is benchmark.md, round 5, item 31) |
| `.readableWidth()` on the root screens | proposed: an iPhone app on iOS 27 runs in an iPad window of any width (round 5, item 30) | the same | has it |
| Motion Tenra has and the others do not: `.cascadeIn` for a list's first appearance, `.scrollReveal`, `.contentReveal`, `.blurSlideHero` and `.scrollHero` for a hero, `LiveAmountText` for a number that changes | has it | proposed: the trip's stats, a profile's totals, a catch's numbers | proposed: a game's progress and trophy counts after a sync, its hero |
| `MomentOverlay` / `.sparkleBurst` for a moment worth marking | has it (a goal reached) | uses `.completionMoment` and `.celebration` | proposed: a platinum trophy earned, a game completed (it has `.completionMoment` already) |
| `ProfileHeader` | | its own `ProfileHeader` (avatar, name, a line) | its own `ProfileHeader` (avatar, name, level and its bar): both are round 5's item 35 |

