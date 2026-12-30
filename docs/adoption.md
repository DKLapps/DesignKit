# Where the apps could use more of DesignKit

What the apps take from DesignKit, what they could take next and what they turned down. Checked
against the three apps' `main` on 2026-12-30 (DesignKit 9.32.0; Tenra and Dalada pin 9.32.0,
Platina 9.30.0) by an audit of every Gallery page, each claim of "no app uses it" looked for in a
second way. The owner chose to do the whole plan in order (2026-12-30): Dalada, DesignKit, the
readable grey, Platina, Tenra. The work on an app is done in its repository, where its own task
tracks it.

When an app starts using a component, CI's `Gallery badges` job asks for the Gallery page's `apps:`
to name it ([gallery-structure.md](gallery-structure.md)).

## The numbers

235 Gallery pages: 204 are used by at least one app, 12 work only inside other components, 19 are
used by nobody. By app: Tenra 156, Dalada 90, Platina 75; 36 pages are in all three, 45 in two, 123
in one. Of 121 skeletons the apps place 31 themselves.

## Components no app uses

**Used inside other components** (an app needs them on their own only for a screen of its own):
`AmountInput`, `AmountDigitDisplay`, `AnimatedTitleInput`, `VoiceWave`, `Tooltip`,
`ChartSelectionBanner`, `ChartZoomControls`, `.chartDrawIn`, `AmountComparisonBar`, `ScrambleText`,
`.grain`, `AppAnimation.fast` / `.standard` / `.slow`.

**To take:** `.zoomSource` / `.zoomDestination` (Dalada's photos, the pictures of Platina's guides) and
`ElevationProfile` (Dalada's own trips, once the altitude is smoothed).

**In reserve**, not to be developed until an app has a place for them: `UnlockMedal`, `TrophyCup` and
`TrophyShelf` (Platina keeps the PSN cup pictures everywhere, the owner's decision of 2026-12-24;
Dalada's awards have no grades), `PaymentCard` and `ReceiptCard` (Tenra keeps no card details and no
receipt lines), `SplitEditor` (waits for a shared expense in Tenra), `SlideToConfirm`, `HeroScene`,
`ChipFlow`, `.attentionPulse`, `.ripple` / `.rippleOnTap`, `.textReveal` / `.textRevealOnAppear`.

**To remove in 10.0** ([task](backlog/2026-12-30-remove-in-10.md)): `AmountVisibilityToggle`,
`AmountPercentage`, `QuickAmountChips` with `TransferRoute`, `.staggeredEntrance`, `.formCardStyle()`.

## What each app could take next

| App | Component | Where |
|---|---|---|
| Dalada | `EditSheetContainer(hasChanges:)` | every form with typing |
| Dalada | `DesignKitTheme.secondaryText = .readable` | the app and its Live Activity, after the owner has seen the colour |
| Dalada | `.backSwipeFromEdge()` | a trip, a rule zone, a place list: the pushed screens with a map |
| Dalada | `CardListSkeleton` | trips, my catches, shared packing lists |
| Dalada | `.zoomSource` / `.zoomDestination` | my photos, a place's photos, the feed |
| Dalada | `.messageBanner` | the results it tells in system alerts today |
| Dalada | `MomentOverlay` | a new personal record |
| Dalada | `CalendarHeatmap`, `BarChart` | the season: days out and kilometres by month |
| Dalada | `ElevationProfile` | a trip of the person's own |
| Platina | `MomentOverlay` | a platinum the sync finds, not only one earned with the app open |
| Platina | `EditSheetContainer(hasChanges:)` | the PSN token sheet |
| Platina | `ItemRow` | the guide's list of trophies that can be missed, so a tap opens one |
| Platina | `.backSwipeFromEdge()` | statistics, Plati's wardrobe, the year in review |
| Platina | `SkeletonReveal` | the library, a game, a game's friends, friends, the catalog and its search, the path, Plus |
| Platina | `.messageBanner` | a session, the sign-in, a guide's progress |
| Platina | `ExpandableSection` | a guide's steps, the current one open |
| Tenra | `DesignKitTheme.secondaryText = .readable` | the app and its widgets, after the owner has seen the colour |
| Tenra | `SectionHeader` aligned to the leading edge | debts, reached goals |
| Tenra | `DSButton`, `FormSection` | the CSV, receipt and statement imports |
| Tenra | `.messageBanner` | settings, cloud backups, linked payments, loans |
| Tenra | `.searching`, `.calculating`, `.writing` | Ten while it works on an answer |
| Tenra | `OverlayLineChart` (9.34.0) | Analytics: this month over the last one, the money left until payday |
| Tenra | `LineChart` | what is left of a loan (optional) |
| Tenra | `SplitEditor` with debts | a shared expense: a new feature, a plan first |
| Tenra | `StoryPlayer` | the year in review of 2027 |

## Turned down, with the reason

Do not propose these again without something new.

| App | Component | Why not |
|---|---|---|
| Platina | `TrophyCup`, `UnlockMedal`, `TrophyShelf` | the owner chose the PSN cup pictures (2026-12-24) |
| Platina | zoom from a game's cover | on an iPad the game is the next column, not a push |
| Platina | `.cascadeIn` for lists | a list opened many times a day |
| Tenra | `TransferRoute`, `QuickAmountChips` | the owner went back to the account carousels (Tenra PR 285) |
| Tenra | `HeroValueChart` for assets | their hero has a chart, and values typed by hand give few points |
| Tenra | `InfoTip` | every figure proposed explains itself on its own screen, and on Analytics it is a link there |
| Tenra | more zoom transitions | such a screen closes by a swipe from anywhere, which the owner asked to stop |
| Dalada | `TrophyShelf`, `UnlockMedal` | its eleven awards have no bronze, silver and gold |
| Dalada | `SlideToConfirm` for finishing a trip | Finish opens a form, so nothing is lost by a missed tap |
| Dalada | `.heroBackground(picture:)` on a place | 94 places of 1,812 have a photo, and the card opens at half height |
| Dalada | `MessageBubble`, `ConversationDivider` | its threads are public discussions of `CommentRow`s |
| Dalada | `InfoTip` in `StreakCard`, `RatingSummary` | they take strings only |

## What DesignKit could learn from the apps

Each is a task or a candidate in [benchmark.md](benchmark.md), not a decision: a number that rolls
to its value for more than money (trophies, kilometres, per cent); a profile's header, which Dalada and
Platina each draw; a panel with a button at the bottom of a screen (Platina has one, Tenra builds it by
hand about fifteen times); a password field; parts for widgets and Live Activities
([task](backlog/2026-12-30-parts-the-apps-build.md)).
