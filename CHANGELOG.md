# Changelog

What changed in each DesignKit release, newest first, and how to move an app to it. The same text
is the release's GitHub Release notes and the Gallery's Updates screen.

Each release lists what applies to it, in this order:

- **Added**: new components, parameters, tokens and strings.
- **Changed**: what looks or behaves differently in an app after the bump.
- **Deprecated**: names that still build, with their replacement.
- **Removed**: names that are gone (major releases only).
- **Fixed**: bugs.
- **Migration**: what to change in an app, old → new, with code where the API changes.
- **Gallery and tooling**: the Gallery app, the tests and CI; nothing changes in an app.

Versions follow semantic versioning; apps pin an exact version. A PR declares its release in a
note in `.changes/`; at the merge the release bot gives it the next number and writes its section
here (docs/releasing.md).

## 9.34.1 - 2026-12-30

A `PromptSheet` with a message longer than the sheet scrolls, so its buttons are always in sight.
[#220](https://github.com/DKLapps/DesignKit/pull/220)

### Fixed

- `PromptSheet`: a message that does not fit (a long consent on a small iPhone, a large text size)
  pushed the buttons off the sheet. Now the symbol, the title and the message scroll, and the two
  buttons stay at the bottom. A sheet whose text fits looks as before.

## 9.34.0 - 2026-12-30

A line chart over the line it is read against: this month over the last one day by day, or the money left until payday.
[#218](https://github.com/DKLapps/DesignKit/pull/218)

### Added

- `OverlayLineChart(points:comparison:projectedEnd:length:…)`: a line with a soft fill to zero over a grey comparison, solid or dashed, a dotted way to a projected end, vertical steps with small texts beside them (`marks:`), a thin line at zero and labels under the plot. Values may be negative.
- With `selection:` it is read under a finger (press and hold, then drag, so the page still scrolls) and by VoiceOver: the nearest whole position, a tick on each, back to the last point when the finger lifts.
- `OverlayLineChartSkeleton(height:showsAxis:)` and `OverlayLineChartMetrics.height`.
- `MiniBars(barWidth:)`: a few values as a small chart, with a date under each wide bar.

### Changed

- `MiniBars`: the labels under the bars read at 4.5:1, the coloured one's in `AppColors.readable(color)`.

### Gallery and tooling

- Charts has a page for `OverlayLineChart`: a month and the way to payday, with cases from life.

## 9.33.0 - 2026-12-30

For someone's first entry: a Save button beside the day in a transaction form, and a notice that
offers its answers as chips.
[#217](https://github.com/DKLapps/DesignKit/pull/217)

### Added

- `DateButtons(style:)` and `.dateButtonsSafeArea(style:)` with `DateButtonsStyle`: `.days`, the
  three buttons as they are (the default), and `.save`, the day in a menu ("Today ⌄") and a filled
  "Save" in the rest of the line. In `.save` picking a day changes the date and does not save.
- `SuggestionChip` and `SuggestionChips(chips:)`: chips with an icon and a colour of their own.
- `NoticeCard(choices:onChoose:)`: answers to the message as such chips, under its text.

### Migration

- An app that turns `.save` on needs `button.save` in its string catalogue (EditSheetContainer's
  key already).

## 9.32.0 - 2026-12-29

Forms still do not close by a missed swipe, and no longer ask before they close.
[#216](https://github.com/DKLapps/DesignKit/pull/216)

### Added

- `.holdsUnsavedChanges(_:)`: while the form has changes a sheet stays under a swipe down, and a pushed screen goes back by a swipe from its edge, not from its middle.

### Changed

- `EditSheetContainer(hasChanges:)` and `AmountEntrySheet`: the cross closes at once. The "Close without saving?" question is gone; a swipe down still does not close a sheet with something typed.

### Deprecated

- `.confirmsUnsavedChanges(_:request:onClose:)`: use `.holdsUnsavedChanges(_:)`, and close the screen from its own button. Until then it holds the same way and asks nothing.

### Migration

- `.confirmsUnsavedChanges(hasChanges, request: $isClosing)` → `.holdsUnsavedChanges(hasChanges)`, with the cross calling `dismiss()`.
- Delete the four `unsavedChanges.*` strings from the app's catalogue.

### Gallery and tooling

- The closing page and its tests follow the new behaviour.

## 9.31.0 - 2026-12-29

An amount with its currency beside it keeps its digits in the middle of the line (Tenra's transfer, top-up and entries).
[#215](https://github.com/DKLapps/DesignKit/pull/215)

### Changed

- `CurrencyAmountInput(currencyPlacement: .trailing)`: the digits stand in the middle of the line whatever is typed, and the currency chip hangs after them; before, the two were centred together, so the digits stood left of the middle and moved with the chip's width. A long amount shrinks sooner, since the room of the chip is kept on both sides. At accessibility text sizes the chip goes under the amount.

## 9.30.0 - 2026-12-29

Stories that stop under a finger, with their title at the top, and a lit stage for their slides (Platina's year in review).
[#212](https://github.com/DKLapps/DesignKit/pull/212)

### Added

- `StoryStage(title:headline:tint:lights:hero:caption:)`: a story's slide as a lit stage. One colour on near-black, a title, one big figure (`StoryHeadline`: a number that counts up, a figure, or words), and what it is about on the floor in a pool of light. `StoryCaption(_:detail:size:)` goes under it, `.standsOnStage(height:)` gives a picture its reflection and scales it with the stage, `StoryFigure` and `StoryBars` are a number and a row of bars that stand there.
- `StoryPlayer(title:)`: a line over every slide, between the bar and the slide.
- `StoryClock` and `\.storyClock`: the shown slide's time without its pauses, for a slide's own motion.

### Changed

- `StoryPlayer`: a finger held down stops the slide at once, with its bar, its count and its aurora, and they go on from the same place. The bar stays in sight while it is held; the footer and the close button go.
- `StoryPlayer`: a slide fills the screen under the status bar and the home indicator too.

### Fixed

- `StoryPlayer`: a hold never steps to the next slide, also when the finger drifts or the system takes the touch away.

### Gallery and tooling

- Sheets: a `StoryStage` page; the `StoryPlayer` page has a title. Snapshot tests of four stages, unit tests of the clock, the touches and the layout.

## 9.29.0 - 2026-12-29

No form closes by a missed swipe: with something typed it asks "Close without saving?" first, and a
screen with a slider or a chart goes back from its edge alone.
[#213](https://github.com/DKLapps/DesignKit/pull/213)

### Added

- `.confirmsUnsavedChanges(_:request:onClose:)`: while the form has changes, a sheet's swipe down, the back button and the swipe back from the edge ask "Close without saving?". With nothing changed everything closes as before; a `dismiss()` after a save never asks.
- `EditSheetContainer(hasChanges:)`: the same for its cross and its swipe down. `false` by default, as before.
- `.backSwipeFromEdge()`: a pushed screen goes back by a swipe from its edge, not from its middle, where iOS 26 takes a miss beside a slider, a carousel or a chart for one.
- `FormBaseline`: what a form held when it opened, to tell `hasChanges` from.
- Strings `unsavedChanges.title`, `.message`, `.close` and `.stay`.

### Changed

- `AmountEntrySheet` asks before it closes with a typed amount (other than the suggested one) or a note.

### Migration

- Add the four `unsavedChanges.*` strings in every language of the app.
- Pass `hasChanges:` to each `EditSheetContainer`, and put `.confirmsUnsavedChanges` on the forms with a bar of their own.
- Open forms, and screens with something dragged sideways, by a push or a sheet in place of a zoom: a zoom closes by a swipe from anywhere and nothing can hold it.

### Gallery and tooling

- A page for the two modifiers with a form to try, `hasChanges` on `EditSheetContainer`'s page, and tests that put the screens in a window and look at the swipes and the question.

## 9.28.2 - 2026-12-29

A flat button at the end of a header stands at its edge again.
[#211](https://github.com/DKLapps/DesignKit/pull/211)

### Changed

- `SectionHeader`: a flat `DSButton` as its action ("All 24") ends at the header's edge, over the edge of the card under it, as before 9.26.0. The button keeps the room of the other appearances and takes the same taps.
- `DateRangePickerSheet`: the month arrows stand at the calendar's edge in the same way.

### Gallery and tooling

- Snapshots of a flat button at a header's edge in both layout directions.

## 9.28.1 - 2026-12-29

The whole "+N" of an avatar group, and clear currency signs in a large Drop.
[#208](https://github.com/DKLapps/DesignKit/pull/208)

### Changed

- `AvatarGroup`: "+N" stands in the middle of the part of its circle that the avatar before it leaves free, so it moves a few points towards the end. From two digits the circle grows longer: "+14" at 32 pt takes 38 pt.
- `ParticleCreature` in the Drop from 140 pt: a currency sign is a clean line, as in a smaller Drop and in the other bodies of glass, in place of a letter filled with grains.
- `ParticleCreature`: £ and ¥ have shapes of their own at every size, as smooth as €, $, ₽ and ₸, and the bars of ₸ stand a little closer, as in type. Any other sign (₾, ₹) is an even line too.

### Fixed

- `AvatarGroup`: the "+" of "+N" hid under the avatar before it, and "+14" read as "14".
- `ParticleCreature`: the two bars of ₽ and € ran together in a large Drop.

### Gallery and tooling

- Snapshots of "+2", "+14" and "+142" in both layout directions, and of the signs in a large Drop.

## 9.28.0 - 2026-12-28

A money form that fits over its keypad, and account cards that say what the balance becomes: the
pieces of Tenra's transfer and top-up.
[#209](https://github.com/DKLapps/DesignKit/pull/209)

### Added

- `SelectableBalanceCard(newAmount:)`: what the balance becomes, "48 200 ₸ → 38 200 ₸", on the balance's own line. Too long for the card, the pair is set smaller, then only the new balance stays; one that falls below zero is in the warning colour with a warning sign.
- `CurrencyAmountInput(currencyPlacement: .trailing)`: the currency chip beside the amount instead of under it, about 48 pt shorter.
- `CalculatorKeypad(size: .compact)`: 44 pt keys instead of 54, for a form that would not fit on a smaller iPhone.
- `TransferSwapButton(axis:action:)`: the round swap button of `TransferRoute` on its own, for two ends one above the other.

## 9.27.0 - 2026-12-25

A share card led by a picture: a game's art, an album's cover or a place's photo from edge to edge, in its own colour, instead of a dark gradient.
[#205](https://github.com/DKLapps/DesignKit/pull/205)

### Added

- `ShareCardFrame(format:brand:brandIcon:caption:cover:style:content:)`: a card led by a picture. Wide art opens it and melts into the page of its colour (`PagePalette`); a square cover lies on its own blur; with neither, a stand-in image in a soft light on the style's gradient. The content is centred under the picture, black or white by it, and the caption is a quiet line by the brand. A Stories card keeps everything but the art clear of what Instagram draws over it.
- `ShareCard.Cover.make(art:picture:standIn:)`: the picture, its colours and its blur, worked out once off the main thread, for `ShareCardSheet`'s `load`. The blur is dithered, has no dark rim, and is moved towards the page until the caption reads on it, 4.5:1 and more.
- `ShareCard.font(_:weight:)`: Inter at a fixed size, for a card's text.
- `ShareCardStat(alignment:typeface:)`: a centred number, and one in Inter.

### Gallery and tooling

- `ShareCardFrame`'s page leads its card by art, a cover or a stand-in.

## 9.26.1 - 2026-12-25

Initials that never turn into "…", currency signs that read in a small creature, and trophies on a
shelf that always get their picture.
[#206](https://github.com/DKLapps/DesignKit/pull/206)

### Changed

- An avatar's initials and an `AvatarGroup`'s "+N" keep their size at every text size, as the circle does. At the large sizes a single letter was drawn up to the edge of the circle; it is now as large as at the default size.
- The slime, the aquarium and the flame at any size, a Drop under 140 pt and a sphere of particles under about 200 pt draw a sign as one line of dots of one weight: €, $, ₽ and ₸ in shapes with their bars apart, any other character from the typeface's thinnest weight. A larger Drop and a larger sphere fill the letter as before.

### Fixed

- `Avatar`: two initials became "…" at the accessibility text sizes, and two wide letters in a small circle at any text size. "+N" of `AvatarGroup` did too.
- `ParticleCreature`: €, $ and ₽ of `.glyph(_:)` and `.coin(_:)` ran together into a cluster where the body has few dots.
- `TrophyCup`, `UnlockMedal` (`isLive: false`) and `TrophyShelf`: a trophy whose picture was finished by another view at the moment it appeared stayed an empty place with a shadow, and one that changed its tier to a picture drawn before kept the old one.

### Gallery and tooling

- The Tenra preset draws the grey fill, as Tenra does since its 1.13. Glass is in the custom preset.
- A snapshot with still 3D trophies is taken after their pictures are drawn, or fails and names the one that never came.
- The badges of `SpendPaceChart`, `VoiceConversation`, `UpcomingPayments` (Tenra) and `.pagePalette` (Platina) follow the apps' code.

## 9.26.0 - 2026-12-25

A flat button takes the same room as a primary and a secondary one.
[#204](https://github.com/DKLapps/DesignKit/pull/204)

### Changed

- `DSButton(appearance: .flat)` and `.dsButton(.flat)` have the padding of `.primary` and `.secondary` at every size: 20 and 15 pt large, 12 and 7 medium, 10 and 5 small (sides, top and bottom), and what the system adds at the accessibility text sizes. Before they had none, so they were smaller than the buttons beside them. The whole of it takes a tap. A flat button under a text or at a card's edge now starts that much inside.
- With them, the dismiss button of `MomentOverlay` and the month arrows of `DateRangePickerSheet`.

### Gallery and tooling

- `ButtonsSnapshotTests` compares the size of the three appearances for every size, icon placement, shape, state and text size.

## 9.25.0 - 2026-12-25

An account as a card in its bank's colour, a stack whose cards open, and a transfer whose accounts can be picked.
[#202](https://github.com/DKLapps/DesignKit/pull/202)

### Added

- `WalletCard`: an account in the colour of its logo, with the logo, the name and the balance; `layout: .covered` for a card under another in a `CardStack`. `WalletCardSkeleton`.
- `CardStack(onOpen:)`: a tap opens the card's own screen instead of lifting the card.
- `TransferRoute(onSelectFrom:onSelectTo:)`: an end becomes a button with a chevron, to pick another account.
- `DominantColorExtractor.cachedAccentColor(forBrand:)`: a logo's colour at once when it is already known.

### Fixed

- `CardStack`: a pull that a scroll view took over could leave the cards spread.
- `SpendPaceChart`: VoiceOver no longer reads the amounts while they are hidden (`.amountsHidden`).

### Gallery and tooling

- The pages' app badges follow the apps again (Platina shows its own cups now).
- WalletCard has a page; CardStack's page shows it, with a switch for opening a screen, and TransferRoute's has one for picking accounts.

## 9.24.0 - 2026-12-25

Each body of `ParticleCreature` moves in its own manner and has habits only it can have, the things it
wears bring theirs, and the piggy bank beside it is alive.
[#203](https://github.com/DKLapps/DesignKit/pull/203)

### Added

- `CreatureHabit`: a small movement of the creature's own. `CreatureBody.habits` are those a body has (the Drop's `.ripple`, the slime's `.melt`, the bowl's `.followFish`, the flame's `.dart` and more), `CreatureAccessory.habit` the one a thing brings (`.doff`, `.groove`, `.peer`, `.bow`, `.shiver`, `.pose`, `.glance`). They come by themselves with `.creatureAmbience(_:)`, and on request with `.creatureGesture(.habit(_:), trigger:)`.
- `CreatureAmbience(thoughts:)`: short lines the creature thinks by itself, in turn with the pictures of `daydreams:`, hidden from VoiceOver.
- `.onCreatureEvent(_:)` and `CreatureEvent`: a tap on the creature, the piggy petted, its sneeze, a coin it caught, for a line or a sound of the app's own.
- `PickerCarousel(about:)`: a few words about an open option, under its name.
- `CreatureTabLabel(title:body:)`: the tab of an app whose character can change its body while the app runs.

### Changed

- `CreatureAccessory.piggyBank` is alive on a body of glass: larger, it breathes, blinks, looks about, sniffs, trots, sneezes its coin out, takes up the creature's mood and hops after it. A tap pets it, and `.creatureGesture(.coin(_:), trigger:)` drops the coin into it. The creature stands a little aside for it. Under Reduce Motion it stands still.
- The Drop and the Spark jump for joy and hop a little lower: at the top of a jump their heads were cut off flat by the picture's edge.
- The slime, the bowl and the flame do the shared gestures in their own manner, and wave and point with all of themselves instead of a hand beside them. The Drop and the sphere of particles keep the hand.
- `CreatureGlyph` and its symbol have a shape of their own for the Aquarium (a bowl with its rim) and the Spark (a flame); both were the Drop's ball.
- What the creature says stands over its hat; the words were drawn across a tall one.
- `ChipPicker` with one pick opens with the picked chip in sight, when it stands past the row's edge.
- `CreatureGesture` has a new case, `.habit(_:)`: a `switch` over it in an app needs it.

### Gallery and tooling

- The creature's page plays every habit, thinks in words and answers a sneeze. Film snapshots of the habits of each body, of the things and of the piggy.
- A new thing it wears is one line in `CreatureAccessory.traits` with its two drawings, in place of six switches.

## 9.23.0 - 2026-12-25

A whole page in a picture's colour, as an album's page in Apple Music: the page, the accent and the text by the picture, with the contrast counted.
[#201](https://github.com/DKLapps/DesignKit/pull/201)

### Added

- `PagePalette`: the page a picture makes (`page`, `accent`, `onAccent`, `isDark`, `colorScheme`, `isPictureTopLight`). A light picture makes a light page in light mode and a dark one in dark mode; a dark picture a dark page in both. Main text is at least 7:1, the accent and the label on it 4.5:1, secondary text 4.5:1 on a dark page and 3:1 on a light one.
- `PagePalette.make(from:colorScheme:)` for a `CGImage`; `.load(key:url:colorScheme:)` and `.cached(key:colorScheme:)` for a photo shown by key, through `DesignKitPhotoLoader`, the answer kept; `reads(_:)` tells whether a cut-out title logo reads on the page.
- `.pagePalette(_:)` draws a screen with it: `DSButton`, filter chips, `ChipPicker`, `LinearProgressBar`, `SectionHeader`, an accent `Icon`, `.surfaceBackground`, frosted cards, the tab bar. Nil changes nothing. `EnvironmentValues.pagePalette` reads it.
- `.accentOnPage`: a shape style, the palette's accent on such a page and `AppColors.Text.action` elsewhere.
- `DesignKitTheme.secondaryText = .readable`: `AppColors.Text.secondary` a step darker in light mode, 4.5:1 on the page and on a card, where the system's grey is 3.4:1. The default, `.system`, draws as before.

### Changed

- `.heroBackground(picture:)` under `.pagePalette(_:)` flows into the page's colour instead of black, its text white or black by the page, and the bar's items go by the picture's top. Without a palette it is drawn as before.

### Fixed

- `LiveSessionBar`: the clock keeps to one line, and at the accessibility text sizes the detail gives it its room.

### Gallery and tooling

- Effects has a page for `.pagePalette`, with dark, light and warm pictures and the page as a screen.

## 9.22.0 - 2026-12-24

The creature wears an outfit: seven new things, a place for each, and one in every place at once.
[#200](https://github.com/DKLapps/DesignKit/pull/200)

### Added

- `CreatureAccessory.topHat`, `.scholarCap`, `.starGlasses`, `.scarf`, `.bowTie`, `.cape` and `.piggyBank` (it stands beside the hero). In the round on a body of glass, made for each body; in light on the sphere of particles.
- `CreatureAccessory.Place` and `place`: `.head`, `.face`, `.neck`, `.back`, `.beside`. `CreatureAccessory.outfit(_:)` keeps one thing in each place, the later of two.
- `ParticleCreature(accessories:)`, `ParticleCreature.image(accessories:)` and `VoiceConversation(creatureAccessories:)`: several things at once. A change puts on and takes off only what changed. `accessory:` stays for one thing.

### Changed

- What stands beside the creature is left out of the compact style: an avatar has no room for it.
- Several things at once, or a cape, are drawn as finely as the glass (2 pixels a point), not finer, so an outfit costs the GPU about what one thing did. One thing alone looks as before, and is a little cheaper.

### Migration

- A `switch` over every `CreatureAccessory` needs the seven new cases or a `default`; `CreatureAccessory.allCases` has fifteen things now.

### Gallery and tooling

- ParticleCreature's page has a picker for each place; Bodies and their cost dresses the body in an outfit and shows the GPU's time for what it wears apart from the body's.
- Pictures of all fifteen on every body, four outfits, and film of an outfit put on, changed and hopping. A test prints what each thing and outfit costs the GPU.

## 9.21.0 - 2026-12-23

What the creature wears is made for its body. On a body of glass the party hat, the crown, the
beanie, the taqiya, the headphones, the glasses, the sunglasses and the sleep mask were flat
drawings from the sphere of particles, in the body's own colour; now each is a thing in the round.
[#199](https://github.com/DKLapps/DesignKit/pull/199)

### Changed

- `ParticleCreature(accessory:)` on `.drop`, `.slime`, `.aquarium` and `.spark`: paper, gold, wool, velvet, plastic, satin, each in its own colours in every mood, lit by the body's sun, with its shadow on the body. It turns, leans and squashes with the body, lags behind a hop, and drops onto the head when put on. Each body has its own fit: the crown stands on the bowl's lip, the flame goes up through it, a cap presses the flame down.
- The avatar of a body of glass (`.compact`) wears all eight, the glasses and the mask too, not hats only.
- A hat goes over the top of the creature's square by about a seventh of its side, a little more than before.
- The sphere of particles wears what it wore, drawn as before.

### Gallery and tooling

- Pictures of all eight on every body, at rest, in the avatar and in motion.

## 9.20.0 - 2026-12-23

Grey cards are a step more see-through: `.frosted` lets more of the gradient or the picture behind it show, and `.fill` is lighter in light and in dark.
[#198](https://github.com/DKLapps/DesignKit/pull/198)

### Changed

- `SurfaceStyle.frosted`: a card's grey over the blur is 40% in light and 50% in dark, instead of 70%, so the colours behind it show through. Tenra's Home over a gradient or a wallpaper sees it.
- `SurfaceStyle.fill`: a card's layer is 8% in light and 20% in dark, instead of 10% and 24%: `#F4F4F5` on white, `#18181A` on black. Knockouts (`.surfaceBackground`) follow. Every app of grey cards sees it.
- `.heroFoot()` keeps its denser card (70%): it lies half on the white page, where a thinner one would lose its white text.

### Gallery and tooling

- A snapshot of a frosted card over a gradient, light and dark.

## 9.19.0 - 2026-12-23

More money pieces from the finance references: the two ends of a transfer with ready amounts, splitting a bill, the payments ahead by day, and a receipt.
[#194](https://github.com/DKLapps/DesignKit/pull/194)

### Added

- `TransferRoute(from:to:onSwap:)` with `TransferRoute.Endpoint`: a transfer's two ends side by side (icon, name, balance or caption) and a round button between them that swaps them with half a turn; an arrow when they cannot swap. `TransferRouteSkeleton()`.
- `QuickAmountChips(_:currency:maximum:selection:onPick:)`: ready amounts in a row and "All" for the whole balance; amounts above the balance are dimmed.
- `SplitEditor(total:currency:participants:mode:step:fractionDigits:)` with `SplitParticipant` and `SplitMode`: a bill shared equally among those ticked, to the cent, or by hand with − and +, and a line of what is left or over. `SplitMath` does the same sums for the app. `SplitEditorSkeleton(rows:)`.
- `UpcomingPayments(_:showsWeek:today:calendar:onSelect:)` with `UpcomingPayment`: the next seven days with a dot on each day that has a payment, then the payments by day down a dashed line, a paid one ticked. `UpcomingPaymentsSkeleton(showsWeek:)`.
- `ReceiptCard(title:subtitle:iconSource:items:total:currency:footer:)` with `ReceiptCard.Item`: a receipt on a slip with a torn edge (`ReceiptShape`). `ReceiptCardSkeleton(lines:)`.
- Localization keys `transfer.*`, `split.*`, `upcoming.*` and `receipt.total` (docs/localization-keys.md).

### Gallery and tooling

- Pages for `TransferRoute`, `QuickAmountChips` and `SplitEditor` (Amounts), `UpcomingPayments` and `ReceiptCard` (Cards: Money), with their cases; snapshot tests and skeletons; unit tests of `SplitMath` and the grouping of payments by day.
- docs/adoption.md: where they could go in the apps.

## 9.18.0 - 2026-12-23

`ParticleCreature` has bodies. The character, its face, moods, gestures, words and things to wear
stay; what it is made of is the app's choice, and by default it is now a drop of glass.
[#197](https://github.com/DKLapps/DesignKit/pull/197)

### Added

- `CreatureBody` and `DesignKitTheme.creature`: `.drop` (the default), `.slime`, `.aquarium`, `.spark`, or `.particles`, the sphere it was. `.creatureBody(_:)` sets it for a part of the app. All are drawn in Metal from shaders the package ships compiled; where Metal cannot draw, in a widget for one, the creature is the sphere of particles.
- On a body of glass a finger dents it, gathers its lights when held and turns it when it moves off; the body springs, leans and squashes with every mood and gesture.
- `CreatureGesture.coin(_:)`: a coin falls in, the swarm draws its sign, the creature is glad. In the bowl the coins stay on the sand.
- `CreatureGlyph(body:)`, `CreatureGlyph.symbol(of:)` and `templateImage(size:body:)`: the tab's and the menus' glyph follows the body, with symbols for the drop and the slime.
- `ParticleCreature.image(…, body:)` and `ParticleCreature.glowColors(_:body:)`.

### Changed

- `ParticleCreature` and `CreatureGlyph` look like a drop of glass in every app that does not choose a body.
- `.glyph(_:)` in the hero starts with a coin that falls in, and the sign follows.
- At rest it is drawn 30 times a second, 60 for a moment after a touch, a mood or a gesture, less in Low Power Mode or when the phone is hot. Under Increase Contrast the bodies have a wide, deep edge and darker eyes.
- Its words and `VoiceConversation`'s light take the colours of the body.
- While it works, counts or writes its eyes are wider open, in every body; `.point(.down)` holds the hand beside its lower side.
- On a body of glass hats and hands are solid, dark glasses and the mask cover the eyes whole, and the hearts, the z's and the question mark stand clear of it, larger.

### Migration

- To keep the sphere of particles: `DesignKitTheme.creature = .particles` in the app's `init`, before the first view.

### Gallery and tooling

- `ParticleCreature`'s page chooses the body and gives a coin; `CreatureGlyph`'s shows the glyph of each.
- Glass Ten became "Bodies and their cost", under Measured on the home screen: frames a second, the GPU's time, the processor, heat and battery of each body, live and over a run.
- CI records the pictures of chosen suites alone (`record_only`), in minutes in place of an hour, and compiles the branch's shaders first.

## 9.17.1 - 2026-12-23

An app can check that it has the translations of DesignKit's strings, and the rules its agent reads say who adds them. No API changes.
[#195](https://github.com/DKLapps/DesignKit/pull/195)

### Gallery and tooling

- `scripts/designkit_strings.py`: lists DesignKit's string keys an app's code needs and its catalogue lacks, by language, in a `Localizable.xcstrings` or in `<language>.lproj/Localizable.strings`. It asks only for the keys of the components the app uses, and says which would show the raw key.
- The block of rules for the apps (docs/agents.md) says that the app adds the translations of DesignKit's keys, and names the check.
- docs/localization-keys.md and `Sources/` are held to the same keys by a test.
- The release bot writes the version into README.md.

## 9.17.0 - 2026-12-23

The first money pieces from the finance references on Mobbin and 60fps.design: a bank card as the object itself, a budget's pace, and slide to confirm.
[#190](https://github.com/DKLapps/DesignKit/pull/190)

### Added

- `PaymentCard(title:lastDigits:network:tint:state:details:isRevealed:followsTilt:art:)`: a bank card in its proportions with a chip, the last digits and the network, a band of light that slides as the phone tilts, and its states: `.frozen` (frost ferns grow in from the edges of a paler card, with a badge), `.locked` (dimmed under a lock), and turned over to its number, expiry and code (`details:`, `isRevealed:`). `PaymentCardState`, `PaymentCardDetails`, `PaymentCardMetrics.aspectRatio`, `PaymentCardSkeleton()`.
- `SpendPaceChart(spent:limit:days:currency:title:)`: what is left of a budget, a line of what was left each day falling from the limit, the even pace dashed from the limit to zero, and what is left for each day to come. The line is the accent on track, amber too fast, red over. `SpendPace` is its arithmetic (`remaining`, `perDay`, `daysLeft`, `status`); `SpendPaceChartSkeleton()`.
- `SlideToConfirm(_:confirmedTitle:systemImage:tint:isConfirmed:)`: a handle pulled to the end of its track confirms a step a stray tap should not start; it springs back when let go early and becomes a check with a success haptic at the end. VoiceOver reads it as a button.
- Localization keys `paymentCard.*` and `spendPace.*` (docs/localization-keys.md).

### Gallery and tooling

- Pages for `PaymentCard` (Cards: Money), `SpendPaceChart` (Charts) and `SlideToConfirm` (Actions), with their cases; snapshot tests of their states and skeletons; unit tests of `SpendPace` and the card number's grouping.
- docs/adoption.md: where the three could go in the apps.

## 9.16.3 - 2026-12-23

An onboarding step with little content keeps its title and button at the bottom of the screen.
[#188](https://github.com/DKLapps/DesignKit/pull/188)

### Fixed

- `OnboardingPageContainer`: the step fills the screen whatever its content's height. With content shorter than the screen (a few chips) the content, the title and the button sat together in the middle, and the fade above the title covered the content.

### Gallery and tooling

- The `OnboardingPageContainer` page presents its step in a `NavigationStack`, so the step indicator and Skip show, with a choice of content: a currency list that scrolls under the title, or a few chips. Both have a snapshot.

## 9.16.2 - 2026-12-22

An experiment in the Gallery: Ten as a drop of glass and three skins, to look at, touch and measure
on a phone.
The package is as it was.
[#192](https://github.com/DKLapps/DesignKit/pull/192)

### Gallery and tooling

- Glass Ten, a new Experiments section on the home screen: a drop of clear glass with soft lights and Ten's swarm inside and today's eyes, drawn in Metal, with the moods, a touch, a turn and a coin; beside today's `ParticleCreature`, on a light and a dark page, and at 64, 48 and 24 pt.
- Its skins: an aquarium with a goldfish that comes to a finger and coins that stay on the sand, a slime that swallows the coin, a flame as high as the mood. One face, moods and touch for all.
- It shows what each body costs: frames a second, the GPU's time a frame, the processor, heat and battery, live and over a run of 1 to 10 minutes whose numbers can be copied, with switches that make it cheaper.

## 9.16.1 - 2026-12-22

The buttons of `cardListToolbar` read as words in an app whose catalog lacks their keys.
[#191](https://github.com/DKLapps/DesignKit/pull/191)

### Fixed

- `CardList`, `cardListToolbar`: the `bulk.*` strings pass their English default value, as docs/localization-keys.md says; an app without the keys showed `bulk.selectAll` and `bulk.done` on the buttons.

## 9.16.0 - 2026-12-22

A translucent `.fill` that stays visible at every level, and a third surface, `SurfaceStyle.frosted`: the grey made translucent over a blur of what lies behind, for cards that lie on a picture, a gradient or an aurora.
[#186](https://github.com/DKLapps/DesignKit/pull/186)

### Added

- `SurfaceStyle.frosted`: a `cardStyle()` card (and everything on it: `FormSection`, `CardList`, the cards) is `AppColors.Background.card` at 70% over `.ultraThinMaterial`, the look `.heroFoot()` gives its card. On the plain page it reads as `.fill`. Chips, tiles, icon plates, banners, containers and knockouts follow `.fill`; a card inside a frosted card is the opaque nested grey.
- `SurfaceStyle.isGrey`: whether a surface is `.fill` or `.frosted` rather than glass.
- `DSButtonMetrics.tileCircle`: the diameter of a `.top` button's circle.

### Changed

- Under `SurfaceStyle.fill` a `cardStyle()` card (`FormSection`, `CardList`, the cards) is a translucent layer, a dark grey at 10% in light and a light grey at 24% in dark, instead of the opaque `AppColors.Background.card`. On the page it looks the same (`#F1F1F2` on white, `#1C1C1F` on black); a card in a card, or a card in a sheet, is now a step further from what lies under it on its own, where the opaque grey merged. Knockouts (`.surfaceBackground`) take the page under as many layers as there are cards. Dalada and Platina see it on their next bump.
- A card inside a `.fill` card is no longer the opaque `systemGray5` of 8.31.0: the layers do it.
- `DSButton(iconPlacement: .top)` is a 64 pt Liquid Glass circle with the symbol and the title under it (`caption`, two lines), instead of a rounded tile with the title inside; `.primary` fills the circle with the role's colour. It stays glass under every surface. `DSButtonMetrics.tileCircle` is its size.
- `NoticeCard`'s actions are small capsule buttons, the first `.primary` and the second `.secondary` neutral, instead of flat text; its hide cross is 12 pt in a 44 pt tap area.
- The icon of `HeroSection` and `EditableHero` is glass whatever the app's surface (`.glassHero` under `.fill` drew a grey plate).

### Migration

An app that switches over `SurfaceStyle` adds the new case:

```swift
switch surface {
case .glass: …
case .fill, .frosted: …
}
```

### Gallery and tooling

- The custom preset's surfaces offer Frosted; the version line names it.
- `SurfaceStyleTests`: `.frosted` takes `.fill`'s containers and its knockouts.

## 9.15.0 - 2026-12-22

A platinum `TrophyCup` is a trophy of its own, a glowing glass orb held by curved blades, and the medal and cup are lit like Apple Fitness's medals: light to shade across the face, the medal's metal with a fine grain.
[#189](https://github.com/DKLapps/DesignKit/pull/189)

### Changed

- `TrophyCup(tier: .platinum)`, live and still (and so a platinum cup on `TrophyShelf(style: .cup)`), is a glass orb lit from inside (deep blue at its edge, bright cyan in its middle, a slow nebula and stars, a white rim, the symbol glowing on its front) held by four curved metal blades on a round stepped base, about 6 000 triangles, with a blue glow behind it. Bronze, silver and gold keep the fluted cup.
- `UnlockMedal` no longer runs a `.shine` sweep when it lands: the metal's own light is the shine.
- `UnlockMedal` and `TrophyCup`, live and still: the studio they reflect has a soft light behind the camera, bright up left and dark down right, so a face turned to the viewer goes from light to shade across it instead of one flat grey. The medal's metal has a fine grain (its light varies by up to 12 % over 240 grains across it) that turns with it; the cup stays polished.

### Gallery and tooling

- The live renderer's shader and the still renderer draw the orb and the grain the same way, and the still renderer reads the studio between its four nearest pixels as the shader does; unit tests check the orb's meshes and draw it on the GPU and on the CPU.

## 9.14.0 - 2026-12-22

Larger text on a Mac running the iPad app: `.largeScreenTypeSize()`'s Dynamic Type steps did not reach the text there.
[#171](https://github.com/DKLapps/DesignKit/pull/171)

### Added

- `DesignKitTheme.macTextScale`: how much larger every `AppTypography` style is on a Mac running the iPad app or a Mac Catalyst app, `1` by default. `1.25` gives an 18 pt body about 17 pt on the Mac's screen, which draws the app at 77 %. A phone and an iPad never read it.
- `AppTypography.scaled(_:)`: a style's size in points on this device.

### Changed

- `LargeScreenTypeSize.macSteps` is `0`: on a Mac the size comes from `DesignKitTheme.macTextScale`. An iPad keeps its step.
- The `AppTypography` styles are computed properties, so a scale set in `App.init()` reaches them whenever they are first read. Their sizes on a phone and an iPad are as they were.

### Migration

- An app that wants larger text on a Mac sets the scale next to its accent:

```swift
init() {
    DesignKitTheme.accent = .teal
    DesignKitTheme.macTextScale = 1.25
}
```

## 9.13.0 - 2026-12-22

Onboarding steps keep their text clear of the content and of the accent.
[#185](https://github.com/DKLapps/DesignKit/pull/185)

### Changed

- `OnboardingPageContainer`: the title, message and button sit on an opaque plate of the page colour, with a 32 pt fade above it, so the list scrolling behind no longer shows through the text. The blurred accent circle under the text is gone: grey text on the accent read poorly, and its size followed the text block, so the glow differed from step to step.

## 9.12.1 - 2026-12-22

The 3D medal and cup are lit less brightly, so their metal keeps its colour and highlights.
[#187](https://github.com/DKLapps/DesignKit/pull/187)

### Changed

- The studio light of the live and still `UnlockMedal` and `TrophyCup` is about half as bright (exposure two to the 0.8 instead of 1.7, which was set for RealityKit's darker light): the metal no longer burns out to white.

## 9.12.0 - 2026-12-21

An app's own pictures in place of symbols: a trophy cup drawn as the app's picture in every component that takes a symbol.
[#184](https://github.com/DKLapps/DesignKit/pull/184)

### Added

- `DesignKitSymbols.images`: a host hook, `[name: bundle]`. A name in it draws the app's asset of that name, in its own colours, wherever a symbol is asked for: `Image(symbol:)`, `UIImage.symbol(_:)`, `Icon`, and every component's `systemImage:` (`MetaItem.label`, `TimelineMarker`, `Badge`, `SearchablePickerOption`, `AchievementProgressRow`). Set it in `App.init()` and in each extension that shows one.

### Migration

- Nothing changes until an app sets it. To draw a picture of its own where a component takes a symbol: `DesignKitSymbols.images["trophy.gold"] = .main`, then pass `"trophy.gold"` as the symbol.

## 9.11.3 - 2026-12-21

The live 3D medal and cup are drawn by DesignKit's own small Metal renderer instead of RealityKit, whose view stayed an opaque black square on a device.
[#182](https://github.com/DKLapps/DesignKit/pull/182)

### Changed

- A live `UnlockMedal` and `TrophyCup` are drawn by one shared Metal pipeline into a clear `MTKView`, lit exactly as their still pictures (the same meshes, studio and symbol), with 4x multisampling. A frame is drawn only when the object turns (the spin in, a drag, a toss, the phone's lean) and none while it rests, so a resting medal costs nothing and scrolling past it redraws nothing.
- `TrophyModels.prepare(systemImages:)` works out the meshes, the studio for each tier and the symbols' masks away from the main thread; the first live object only uploads them.
- Where Metal or the compiled shaders are missing, a live object shows its still picture.

### Fixed

- The live medal and cup showed as a black square on a device (builds 221 to 225).

### Gallery and tooling

- `Shaders/Trophy.metal` joins the compiled shader library; a unit test draws the live medal and cup on the GPU and checks that the object is lit and the corners are clear.
- The "Check 3D" sheet is gone; "Measure 3D" measures the Metal object.

## 9.11.2 - 2026-12-21

The live 3D medal and cup no longer go through anything but their own scene, to end the black square build 223 still showed on a device.
[#181](https://github.com/DKLapps/DesignKit/pull/181)

### Changed

- The live medal and cup lean with the phone from the tilt sensor's own updates instead of a RealityKit frame update subscription, and their view is no longer hidden by opacity until it is built.
- `TrophyModels.prepare(systemImages:)` works out only the CPU side ahead (the studio's pixels, the mesh points, the symbols' pictures); the RealityKit resources are made inside the first `RealityView` that needs them.

### Fixed

- The live `UnlockMedal` and `TrophyCup` showed as a black square on a device (builds 221 and 223).

### Gallery and tooling

- The UnlockMedal page has a "Check 3D" sheet: bare `RealityView`s side by side, each adding one thing the live medal does, then the medal and the cup, on a coloured ground, so a device shows which one turns black.

## 9.11.1 - 2026-12-20

The live 3D medal and cup show again: 9.11.0 drew them as black squares.
[#180](https://github.com/DKLapps/DesignKit/pull/180)

### Changed

- `UnlockMedal` and `TrophyCup` (live): the object stays hidden until its 3D scene is built, and only then spins in, so building it no longer stalls the spin.
- Still medals and cups (`isLive: false`, shelves) are drawn from the same meshes by a small renderer on the CPU, away from the main thread, instead of RealityKit's off-screen renderer.
- `UnlockMedal`: the rays are Core Animation gradients turned by Core Animation, so the app does no work for them on any frame, while a page scrolls too.
- `TrophyModels.prepare(systemImages:)` builds the studio light, both objects' meshes and the symbols' decals, and no longer renders anything.

### Fixed

- `UnlockMedal` and `TrophyCup`: a live object no longer shows as a black square. Build 221 ran RealityKit's off-screen renderer for the stills beside the live view; nothing but the live view uses RealityKit now.

## 9.11.0 - 2026-12-20

The medal and the cup are 3D only, and they no longer stall: the lean with the phone runs inside RealityKit, the rays turn without a blur, and a shelf shows pictures rendered once.
[#179](https://github.com/DKLapps/DesignKit/pull/179)

### Added

- `TrophyModels.prepare(systemImages:)`: builds the 3D objects' studio light, meshes and symbol decals and renders one of each, so their materials are compiled before the first one opens.
- `TrophyModelStats`: `stills` and `lastStill`, what the still pictures cost.

### Changed

- `UnlockMedal` and `TrophyCup` are always 3D: a live one is a RealityKit object, a still one (`isLive: false`, a shelf) a picture rendered once from it off screen and kept. The drawn 2D objects are gone.
- `UnlockMedal`: the rays are one soft angular gradient turned by a repeating animation, no longer a blurred shape redrawn every frame.
- The lean with the phone is applied by the 3D scene's own frame update, so SwiftUI no longer redraws the object 60 to 120 times a second while it leans.
- The meshes are made by RealityKit's asynchronous initialiser, and objects that open together share one build of the meshes and the studio light.

### Deprecated

- `TrophyRendering` and the `rendering:` parameter of `UnlockMedal` and `TrophyCup`: there is nothing to choose. Drop `rendering:`.

### Migration

- Drop `rendering:` from `UnlockMedal(...)` and `TrophyCup(...)`; `.drawn` is now 3D too.
- Call `TrophyModels.prepare()` on a screen that may soon unlock something, so the first medal or cup opens without a pause.

### Gallery and tooling

- The UnlockMedal and TrophyCup pages lose the Rendering control and the "in 3D" cases; "Measure 3D" times the live object twice and a shelf of six pictures. While a moment or the measuring sheet covers a page, its own object is a still picture, so two 3D views never run at once.
- Snapshot tests show the still pictures of the medal and the cup.

## 9.10.0 - 2026-12-19

A softer light behind the medal and the cup, a clean entrance for the cup, and brighter 3D metal.
[#178](https://github.com/DKLapps/DesignKit/pull/178)

### Changed

- `UnlockMedal`: the halo is larger and fades out with no edge; the rays are thinner, softer and fainter, and fade in from the medal and out at their ends.
- `TrophyCup`: no band of light sweeps across the cup when it lands (it showed the square it was drawn in); its glow is larger and fades out with no edge.
- `rendering: .model`: the metal is brighter (a lighter base tone and a brighter studio).

### Fixed

- `UnlockMedal` and `TrophyCup`: the object is no longer put up anew when it lands, so a 3D one is not built twice and no second copy shows for a moment.

## 9.9.1 - 2026-12-17

The 3D medal and cup from 9.9.0, fixed after the first look on a device.
[#177](https://github.com/DKLapps/DesignKit/pull/177)

### Fixed

- `rendering: .model`: the symbol shows on the medal and the cup (it was drawn as an icon tile, so the decal came out a dark disc).
- `rendering: .model`: the metal is bright. The studio the metal reflects is a light room with soft boxes and two dark flags for contrast; the old room was read as sRGB and lit the metal almost black.
- `rendering: .model`: lighter. The cup is about 10 000 triangles (111 000 before) and the coin about 4 000 (33 000 before): the flutes are in the light only, not the mesh, and the curves have fewer steps. Their points and light are worked out away from the main thread.

### Gallery and tooling

- "Measure drawn vs 3D" also shows how long the 3D object takes to appear and the longest frame of each run, the freeze you feel.

## 9.9.0 - 2026-12-17

The medal and the trophy cup as real 3D objects, next to the drawn ones, to measure which is better.
[#176](https://github.com/DKLapps/DesignKit/pull/176)

### Added

- `TrophyRendering` and `rendering:` on `UnlockMedal` and `TrophyCup`: `.model` makes the object a real 3D one in RealityKit, the same shapes turned on a lathe in code, physically based metal of the tier and a lacquered plinth lit by a studio made in code, the symbol a decal on the front. No model files: the package grows only by its code and RealityKit is part of iOS. Touch, spin in, toss, tilt and Reduce Motion work as on the drawn objects. `.drawn` stays the default.
- `TrophyModelStats.shared`: how long the last 3D object took to build, whether it reused what an earlier one built, and its triangles.

### Gallery and tooling

- Media: the `UnlockMedal` and `TrophyCup` pages switch between drawn and 3D and have a "Measure drawn vs 3D" sheet that runs each through its spin in on the device and shows build time, frames, missed frames, CPU and memory. Unit tests of the 3D meshes.

## 9.8.0 - 2026-12-16

The unlock medal becomes a coin: natural light in place of the rainbow foil, a turn under the finger and a toss on quick taps.

A trophy cup as a 3D object, for a games tracker's trophies: turn it with a finger, see it on the shelf.
[#175](https://github.com/DKLapps/DesignKit/pull/175)

### Added

- `UnlockMedal(isInteractive:)`: a horizontal drag turns the medal (its face, its stacked edge and its back with rings) and it settles face up; three quick taps toss it up like a coin, turning over, with a tick on the catch. True by default; a still medal (`isLive: false`) takes no gestures.
- `TrophyCup(systemImage:tier:size:animatesOnAppear:isLive:isInteractive:)`: a metal cup with handles, flutes and a struck symbol on a dark plinth with a plaque. The light stays on the metal while the cup turns; a sideways drag turns it and it settles facing you, a tap spins it round once. Live it spins in, glows in its tier's colour and leans with the phone. The tiers are `UnlockMedal.Tier`'s. `TrophyCupSilhouette` (its outline), `TrophyCupMetrics`, `TrophyCupSkeleton`.
- `TrophyShelf(style:)` and `TrophyShelfSkeleton(style:)`: `.cup` puts trophy cups on the shelf, the locked ones as grey cup outlines; `.medal` (the default) keeps the medals.

### Changed

- `UnlockMedal`: the holographic foil on gold and platinum is replaced by a soft band of light that slides across the face as the medal turns, strongest on polished gold and platinum. `TrophyShelf`'s medals show the same light.

### Gallery and tooling

- Media: the `UnlockMedal` page says how to turn and toss the medal; unit tests of the coin's geometry (foreshortening, the edge, the back, where it settles).
- Media: a `TrophyCup` page with its tiers and symbols and a moment to show it in; the `TrophyShelf` page switches between medals and cups. Snapshot tests of the four cups, a shelf of cups and their skeletons; unit tests of the cup's shape and turn.

## 9.7.0 - 2026-12-16

The third wave of the wow plan: a route's height under the finger, an assistant that listens with its whole body, a hero scene with depth.
[#173](https://github.com/DKLapps/DesignKit/pull/173)

### Added

- `ElevationProfile(_:distanceText:elevationText:onScrub:)`: a route's height along its length, each stretch coloured by its grade (gentle, steep over 8 %, very steep over 15 %). Press and drag to read a point; `onScrub` hands the screen the point under the finger. `ElevationProfile.Sample`, `ElevationProfile.Grade`, `ElevationProfileMetrics`, `ElevationProfileSkeleton`.
- `VoiceConversation(phase:level:words:creatureAccessory:stopLabel:onStop:accessory:)`: a voice mode over the whole screen. The creature listens with its whole body and swells with the voice, the screen's edges glow in its mood's colours, the words appear under it, a stop orb at the foot; each phase (listening, thinking, speaking) plays a tick. `VoiceConversationSkeleton`. Keys `voiceConversation.listening`, `voiceConversation.thinking`, `voiceConversation.speaking` and `common.stop`.
- `HeroScene(title:message:tint:orbit:subject:footer:)`: a hero picture with depth for a first launch or a feature's welcome. An aurora far behind, symbols orbiting the subject, a big title; the layers move apart as the phone tilts or a finger drags. `HeroSceneSkeleton`.
- `ParticleCreature.glowColors(_:)`: a mood's four colours, for a glow or an aurora around the creature.

### Gallery and tooling

- Charts: an `ElevationProfile` page with three routes and the point `onScrub` reports; a snapshot test in light, dark and large text with its skeleton; unit tests of its grades, stretches and plot.
- Media: a `VoiceConversation` page with each phase, a level and a conversation that plays itself full screen; snapshot tests of asking, answering and the skeleton.
- Media: a `HeroScene` page with a medal, the creature or a symbol in the middle; snapshot tests in light, dark and large text and of the skeleton; unit tests of the orbit.

## 9.6.0 - 2026-12-16

The second wave of the wow plan: a recap told as stories, a shelf of trophies and a stack of cards.
[#172](https://github.com/DKLapps/DesignKit/pull/172)

### Added

- `StoryPlayer(count:duration:closeTitle:onFinish:onClose:slide:footer:)`: full-screen stories with a segment per slide across the top. Tap right or left to step, hold to pause, swipe down to close. VoiceOver steps the slides itself. `StorySlide(eyebrow:title:message:tint:hero:)` lays a slide on its tint's aurora, `StoryNumber(value:unit:fractionDigits:)` counts up from zero, `StoryRanking` shows a top three. `StoryPlayerSkeleton(count:)`.
- `TrophyShelf(_:columns:summary:newLabel:lockedLabel:onOpen:)`: a collection of medals. The earned ones in their tier's metal swing in one after another, the rest are locked silhouettes, the newest are marked New. A summary with a bar of the earned share sits over the grid. `TrophyShelf.Item`, `TrophyShelfSkeleton(count:columns:showsSummary:)`. Keys `trophyShelf.new` and `trophyShelf.locked`.
- `CardStack(_:selection:cardHeight:peek:card:)`: the app's cards stacked by their top edges. A pull down fans them, a tap lifts one to the top and folds the rest into a deck at its foot. `CardStackSkeleton(count:cardHeight:peek:)`.
- `UnlockMedal(isLive:)`: `false` draws the medal alone and still, without its light or the lean, for a shelf of many.

### Gallery and tooling

- Media: a `TrophyShelf` page whose earned medals open as a moment; snapshot tests in light, dark and large text.
- Money cards: a `CardStack` page of four bank cards; snapshot tests of the stack, a lifted card and the skeleton.
- Sheets: a `StoryPlayer` page playing a trophy year in four slides, inline or full screen; snapshot tests of a number slide, a ranking slide and the skeleton.

## 9.5.0 - 2026-12-16

The first wave of the wow plan: a screen's hero value that lives under the finger, a medal for the moment something is unlocked, and a cover that opens into its screen.
[#167](https://github.com/DKLapps/DesignKit/pull/167)

### Added

- `HeroValueChart(dataPoints:series:title:valueFormat:periods:period:)`: a big value over its full-width line. Press and hold, then drag: the value rolls to the point under the finger, each point ticks, the line after the finger dims. A period picker under it morphs the line to the new period. `HeroValueChartSkeleton(showsPeriods:)` is its placeholder.
- `UnlockMedal(systemImage:tier:size:animatesOnAppear:)`: the hero of an unlock for `MomentOverlay`. A metal medal spins in, lands with a beat and a sweep of light, then leans with the phone in front of its tier's light. `UnlockMedal.Tier` is `.bronze`, `.silver`, `.gold` or `.platinum` (rays from silver up, a holographic foil on gold and platinum). `UnlockMedalSkeleton(size:)`.
- `.zoomSource(id:in:cornerRadius:)` and `.zoomDestination(id:in:)`: a cover, photo, card or avatar grows into the screen, sheet or full-screen cover it opens, keeping its corners in flight, and shrinks back into it following the finger. docs/motion.md says where each component takes it.

### Gallery and tooling

- Media: an `UnlockMedal` page with its tiers and symbols, shown on its own or as a moment; snapshot tests of the four tiers.
- Motion: a zoom page, four covers that open into their screens over `.heroBackground(picture:)`.
- Charts: a `HeroValueChart` page with periods, a series where less is better and its skeleton; snapshot tests in light, dark and large text.
- docs/plans/2026-12-14-wow-ui.md: the nine directions of the wow plan and their three waves, with a task for each wave.

## 9.4.0 - 2026-12-15

Larger type on an iPad and a Mac, and the assistant's tab in line with the others in a sidebar.
[#157](https://github.com/DKLapps/DesignKit/pull/157)

### Added

- `.largeScreenTypeSize()`: one step of Dynamic Type more on a page regular in both directions (an iPad), two on a Mac running the iPad app, which draws it at 77 %. Every `AppTypography` style grows with it; a phone, a narrow split and Slide Over keep the person's size. Apply it once, on the app's `TabView`. `LargeScreenTypeSize` holds the steps.
- `CreatureGlyph.symbol`: the glyph as a custom symbol (`designkit.creature` in DesignComponents' resources), sized and tinted like Apple's symbols.

### Changed

- `CreatureTabLabel` shows `CreatureGlyph.symbol` in place of a 26 pt template image. In the sidebar of an iPad or a Mac its icon and title now line up with the other tabs; in a tab bar the glyph is sized like the symbols beside it.

### Gallery and tooling

- `scripts/build_creature_symbol.py` writes the symbol from `CreatureGlyphMetrics`; CI's symbol catalog step checks it is up to date.

## 9.3.0 - 2026-12-15

iOS 27, round 5's first part (docs/benchmark.md): `CardList` reorders with the system's drag on
iOS 27, and the pull to refresh no longer looks for a Dynamic Island in an iPhone app's window on
an iPad.
[#168](https://github.com/DKLapps/DesignKit/pull/168)

### Changed

- `CardList(mode: .reordering)` on iOS 27, in an app built with Xcode 27: the system's reordering (`reorderContainer(for:)` and `.reorderable()`) drags the items, with its own lift, a gap that follows the finger and scrolling at the edges; `onMove` is called once, on the drop. iOS 26 and an Xcode 26 build drag as before. VoiceOver's "Move up" and "Move down" stay.

### Fixed

- `RefreshIndicator` and `.dsRefreshable`: the liquid runs out of the Dynamic Island only when the window fills an iPhone's screen. Built with the iOS 27 SDK, an iPhone-only app runs on an iPad in a window of any size, where the idiom is still `.phone`; it now runs from the top edge there.

## 9.2.1 - 2026-12-14

Inline tokens on neighbouring lines no longer touch.
[#164](https://github.com/DKLapps/DesignKit/pull/164)

### Changed

- Text with `InlineToken`s (`ArticleBody` and `MessageBubble(markdown:)` under `.inlineTokens`) has `AppSpacing.xs` more room between its lines.

### Fixed

- `InlineToken` capsules on neighbouring lines overlapped: a capsule now keeps to its own line's height, and the added line spacing leaves a gap between them, at every text size.

## 9.2.0 - 2026-12-12

Rich pieces inside a line of Markdown: links in `ArticleBody` and `MessageBubble(markdown:)` text can be drawn as capsules, values, changes and actions, on the line's baseline.
[#155](https://github.com/DKLapps/DesignKit/pull/155)

### Added

- `InlineToken` and `.inlineTokens { url in … }`: a link inside the Markdown text of `ArticleBody` or `MessageBubble(markdown:)` drawn as `.chip(_:symbol:image:tint:)` (a capsule with an icon and a name in its colour), `.value(_:color:)`, `.trend(_:direction:color:)`, `.link(_:)` (an action, its own words by default) or `.plain` (the words without the link). The pieces stay text: they wrap with the line, sit on its baseline in its size and never change the line's height. A link the closure does not resolve stays an ordinary link. A bubble whose text has tokens is not selectable (selectable text is drawn past a `TextRenderer`).

### Gallery and tooling

- Content: an `InlineToken` page (in a bubble or an article, links resolved or not).
- Snapshot test `InputsSnapshotTests.inlineTokens` (a bubble in light, dark and large text, an article in light and dark).

## 9.1.0 - 2026-12-11

Onboarding pages fit a large screen: centred, in a readable column, larger on an iPad or a Mac, and with the app's own picture where it has one.
[#156](https://github.com/DKLapps/DesignKit/pull/156)

### Added

- `OnboardingPage(title:message:hero:)` and `OnboardingPage(title:message:hero:accessory:)`: the app's own picture (a mascot, an illustration) in place of the hero symbol, built for the side the page passes (140 pt, 200 pt on a wide page).

### Changed

- `OnboardingPage` puts its content in the middle of the page's height (it sat at the top) and keeps it to a readable column (`.readableWidth()`).
- On a page at least `AppLayout.readableWidth` wide and three quarters of it tall (an iPad, a Mac window) the hero is 200 pt, the title `h1` and the message `h4`; a phone keeps 140 pt, `h3` and `body`.
- `OnboardingPager` keeps the page's buttons to the same readable column, so a full-width button no longer spans a wide window.

### Gallery and tooling

- The OnboardingPage page: an "Own hero" control and case with `ParticleCreature`.

## 9.0.1 - 2026-12-11

Six more whole screens in the Gallery's Patterns.
[#153](https://github.com/DKLapps/DesignKit/pull/153)

### Gallery and tooling

- Patterns: Search (`.dsSearchSuggestions`, `ItemRow`s in a `FormSection`, `EmptyState`), Profile (`Avatar`, `StatsStrip`, `StreakCard`, `AchievementMedal`s, `PersonRow`s), Activity (`ActivityTimeline`, `CommentRow`s with `ReactionButton`, `ReviewCard`s that load page by page, `MessageComposer`), Article (`PhotoCarousel`, `MetaLine`, `AvatarGroup`, `ArticleBody`, `ExpandableText`), Offline and error (`StatusBanner`, `SkeletonReveal`, `EmptyState(style: .error)`, `.dsRefreshable`) and Progress (`ProgressRing`, `LinearProgressBar`s, `CalendarHeatmap`, `StreakCard`, a `.holographic` `AchievementMedal`).
- A page snapshot of the Profile pattern (`GalleryPagesSnapshotTests.profilePattern`).

## 9.0.0 - 2026-12-11

A major release: Phosphor is the default icon set, and the names deprecated in 8.0.0 and 8.21.0 are gone. Tenra, Dalada and Platina already draw Phosphor and use none of the removed names, so their code moves without changes; an app that has not moved runs `scripts/migrate.py --from <its version> --to 9.0.0` ([docs/migration-9.0.md](docs/migration-9.0.md)).
[#152](https://github.com/DKLapps/DesignKit/pull/152)

### Changed

- `DesignKitTheme.symbols` is `.phosphor` by default (`.apple` before). A target that links the `DesignKitPhosphor` product draws Phosphor's pair for every symbol DesignKit draws by name; one that does not link it draws Apple's symbols, as before, and a debug build says so once. `.apple` stays a choice.
- `designkit_lint.py tokens`: `system-symbol` (a symbol handed to the system by name) and `system-refreshable` (`.refreshable`) are errors, no longer warnings. `system-symbol` also sees `systemImage:` in `Picker`, `ControlGroup` and `MenuBarExtra`, and `SwiftUI.Image(systemName:)`.
- `PhotoStrip`'s remove button under Phosphor: a dark disc under Phosphor's one-layer x-circle, so the cross reads over a light photo as Apple's two-layer symbol does.

### Removed

- `AppColors.textPrimary`, `textSecondary`, `textTertiary`, `staticWhite`, `destructive`, `success`, `warning`, `planned`, `bgBase`, `bgCard`, `bgMuted`, `income`, `incomeText`, `expense` and `transfer`.
- `AppColors.Background.base`, `elevation1`, `elevation2`, `elevation3`, `neutral1`, `neutral2` and `fill`.
- `SurfaceStyle.neutral1` and `neutral2`, `SurfaceNeutral`, `.surfaceNeutral1` and `.surfaceNeutral2`.
- `CategoryColors`.
- `ManagementMode`.

### Migration

- Run `python3 <DesignKit>/scripts/migrate.py --from <your version> --to 9.0.0 --source <App>` (dry), then with `--apply`. It moves the colour names to their roles, `.refreshable` to `.dsRefreshable` and the symbol calls to `Image(symbol:)` / `Label(_:symbol:)`, and leaves a TODO where a person decides (finance colours, `SurfaceNeutral`, a call with no `symbol:` form).
- Link `DesignKitPhosphor` in the app and each extension that shows symbols, or set `DesignKitTheme.symbols = .apple` in each entry point to keep Apple's.
- `ManagementMode` → `CardList` with `CardListMode` and `.cardListToolbar`.

```swift
// 8.x
Text(title).foregroundStyle(AppColors.textSecondary)
Image(systemName: "gearshape")
List { rows }.refreshable { await load() }

// 9.0
Text(title).foregroundStyle(AppColors.Text.secondary)
Image(symbol: "gearshape")
List { rows }.dsRefreshable { await load() }
```

### Gallery and tooling

- `scripts/migrate.py`: a rules file can `include` another; 9.0.0 includes `symbols`. The `symbols` rules leave `Tab(…, role:)`, `Menu(…) primaryAction:`, `Toggle(…, sources:)`, `Image(systemName:variableValue:)` and `UIImage(systemName:compatibleWith:)` as they are, with a TODO, instead of writing code that does not compile.
- The Gallery opens in Phosphor, as Tenra's preset says (it opened in Apple's symbols until a preset was picked). Its Icons page draws its search field and Close button through the symbol API.
- Snapshot references stay in Apple's symbols (`assertComponentSnapshot(symbols:)`, `.apple` by default); `SymbolSetSnapshotTests` and `PhosphorSnapshotTests` show Phosphor.

## 8.33.0 - 2026-12-11

Under Phosphor, the Apple symbols that Apple draws solid and has no `.fill` of draw filled.
[#150](https://github.com/DKLapps/DesignKit/pull/150)

### Changed

- Under `DesignKitTheme.symbols = .phosphor`, `fork.knife`, `airplane`, `airplane.arrival`, `airplane.departure`, `sparkles`, `music.note`, `music.note.list`, `wand.and.stars` and every `figure.` name draw Phosphor's fill in place of its outline, as Apple draws them solid. A category icon such as a fork and knife or a plane now stands filled among `car.fill` and `cart.fill`.

### Gallery and tooling

- `scripts/build_symbols.py`: `SOLID`, the Apple names whose pair is the fill.

## 8.32.0 - 2026-12-10

The icon picker speaks Phosphor: under `DesignKitTheme.symbols = .phosphor` it offers only the symbols with a Phosphor pair, one per Phosphor icon, with the same groups and search in eleven languages. Under Apple's symbols nothing changes.
[#144](https://github.com/DKLapps/DesignKit/pull/144)

### Added

- `IconCatalog.offeredGroups(in:)` and `IconCatalog.offeredFrequentlyUsed(in:)`: the groups and the "Frequently Used" row a symbol set offers, the app's `DesignKitTheme.symbols` by default. Under `.phosphor` the first symbol of each Phosphor icon in catalog order keeps it, about 350 of the 551.
- `IconCatalog.search(_:groupTitles:in:)` returns only the symbols the set offers; the set is the app's by default, so a call without it follows the app.
- A Phosphor pair for 149 more symbol names, every name of the picker's catalog now has a row in `Icons/phosphor/symbols.json` (41 stay Apple's, `null`). The catalog grows by 107 icons, to 479.

### Changed

- `IconPicker` under `.phosphor` shows the symbols the set offers and skips a group left empty. A symbol a person picked before that the set leaves out still draws, as Apple's symbol. A target that does not link `DesignKitPhosphor` draws every symbol as Apple's, so its picker offers the whole catalog.
- Under `.phosphor`, the 149 newly paired names draw as Phosphor wherever DesignKit draws them. The compiled symbol catalog grows with the 107 new icons, from about 21 MB to about 27 MB (`Assets.car` of `DesignKitPhosphor`, only in the targets that link that product).

### Migration

Nothing to change: `IconPicker` follows `DesignKitTheme.symbols`. An app that builds its own picker from `IconCatalog` moves to the set-aware calls:

```swift
// before
IconCatalog.groups, IconCatalog.frequentlyUsed
// after
IconCatalog.offeredGroups(), IconCatalog.offeredFrequentlyUsed()
```

## 8.31.0 - 2026-12-10

A card inside a grey card no longer merges with it, and the toolbar's "More" button draws its three dots again under Phosphor.
[#145](https://github.com/DKLapps/DesignKit/pull/145)

### Changed

- Under `SurfaceStyle.fill`, a `cardStyle()` card that lies inside another card (a `StatsStrip`, a card in a `FormSection`) draws an opaque `systemGray5`, a step darker than its parent in light mode and a step lighter in dark, instead of the same grey; `.surfaceBackground` on it is that grey, so knockouts match (a `MonthCalendar` or a chart's selection banner inside a card). Glass cards are unchanged.

### Fixed

- `ellipsis` keeps Apple's symbol under `.phosphor`: Phosphor's `dots-three` drew a few points wide as a `Menu` label in a toolbar. `ellipsis.circle` keeps its Phosphor pair.

## 8.30.0 - 2026-12-09

The Phosphor catalog moves out of DesignSupport into a product of its own, `DesignKitPhosphor`, so only the targets that turn Phosphor on carry its 21 MB. An app and each of its extensions that keep Apple's symbols are about 21 MB smaller again.
[#143](https://github.com/DKLapps/DesignKit/pull/143)

### Added

- The `DesignKitPhosphor` library product: the Phosphor symbol catalog, resources only. A target that sets `DesignKitTheme.symbols = .phosphor` links it; `DesignKitSymbols` finds it by name, so no code imports it.
- `DesignKitSymbols.isCatalogLinked` says whether the target links the catalog.

### Changed

- The `DesignKit` product no longer carries the Phosphor catalog: an app and each extension that links only `DesignKit` are about 21 MB smaller than with 8.29.0.
- Under `.phosphor`, a target that does not link `DesignKitPhosphor` draws Apple's symbols (a debug build logs it once). `DesignKitSymbols.bundle` is the catalog's bundle when it is linked and `Bundle.main` otherwise.

### Migration

An app that turns Phosphor on adds the `DesignKitPhosphor` product, from the same package reference, to its app target and to each extension that sets `DesignKitTheme.symbols = .phosphor` (widgets, a Live Activity):

```yaml
# XcodeGen
dependencies:
  - package: DesignKit
    product: DesignKit
  - package: DesignKit
    product: DesignKitPhosphor
```

In an Xcode project: the target's General tab, Frameworks, Libraries, and Embedded Content, add `DesignKitPhosphor`. An app that keeps Apple's symbols changes nothing.

### Gallery and tooling

- The Gallery links `DesignKitPhosphor`; CI's size step reports the catalog's bundle and fails if DesignSupport carries an asset catalog again.
- `scripts/build_symbols.py` writes the catalog to `Sources/DesignKitPhosphor/Resources/Symbols.xcassets`.

## 8.29.0 - 2026-12-09

DesignKit carries the Phosphor icon set as custom symbols, and an app turns every symbol it draws to Phosphor with one line. Names stay Apple's in code and data; the default stays Apple's symbols, so nothing changes until an app opts in.
[#141](https://github.com/DKLapps/DesignKit/pull/141)

### Added

- `DesignKitTheme.symbols` (`SymbolSet`: `.apple` by default, or `.phosphor`), set once next to the accent, and in each extension's entry point (widgets, a Live Activity). Under `.phosphor` every symbol DesignKit draws by name, in `Icon`, its rows, buttons, headers and every other component, is Phosphor's pair for that name, or Apple's symbol where Phosphor has none.
- `Image(symbol:)`, `UIImage.symbol(_:withConfiguration:)`, and `symbol:` in place of `systemImage:` on `Label`, `Button`, `Menu`, `Toggle`, `Tab` and `ContentUnavailableView`: the app's own symbols in its set. `Image(symbol:in:)` draws one set whatever the app's is.
- `DesignKitSymbols.resolve(_:in:)` says what draws a name (`.system` or `.custom`), `DesignKitSymbols.names` lists every name the table knows, and `DesignKitSymbols.bundle` holds the catalog.
- The catalog: 372 Phosphor icons (2.1.1, MIT), each as an outline and a filled symbol set (`ph.<name>`, `ph.<name>.fill`) in every weight and scale, for the 546 symbol names DesignKit, the Gallery, Tenra, Dalada and Platina draw. `.symbolVariant(.fill)` finds the filled set. Symbols animated by layer (`wifi`, `waveform`, `speaker.wave.*`, the radio waves) and the shapes Phosphor lacks (some currency signs, Apple devices) stay Apple's.

### Changed

- An app is about 21 MB larger once installed, and so is each extension that links DesignKit (widgets, a Live Activity): DesignSupport now carries the Phosphor catalog, whatever `DesignKitTheme.symbols` is.

### Migration

An app opts in with one line, and moves its own `systemImage:` calls with the rewrite (a warning in the lint lists the ones left):

```swift
// App.init(), and each extension's entry point
DesignKitTheme.symbols = .phosphor
```

```bash
python3 <DesignKit>/scripts/migrate.py --rules symbols --source <the app's Swift folders> --apply
```

It rewrites `Image(systemName:)` to `Image(symbol:)`, `UIImage(systemName:)` to `UIImage.symbol(_:)` and `systemImage:` to `symbol:` on the system's controls. Siri and App Shortcuts (`systemImageName:`) keep Apple's symbols.

### Gallery and tooling

- The canvas's bar switches the icons between Apple and Phosphor, as it switches the text size; Foundations → Icons shows both sets through the same API, and its new Every symbol page lists each name with its pair, searchable by either name.
- `scripts/build_symbols.py` writes the catalog and its table (`DesignKitSymbols+Table.swift`) from `Icons/phosphor/symbols.json`, imports the SVG sources from the npm package (`--import`) and lists symbol names in an app's code that the table lacks (`--unmapped`). CI checks that the generated files are current and warns about names without a pair in the three apps.
- `designkit_lint.py` warns about `Image(systemName:)`, `UIImage(systemName:)` and `systemImage:` on the system's controls (`system-symbol`, a warning, not an error), and `migrate.py --rules symbols` runs a set of rewrites without a version.
- Snapshot tests: `componentsInPhosphor` (a row, a button, a stat, a header and a tile in Phosphor, light, dark and large text) and `fillVariantFindsTheFillSet`.

## 8.28.0 - 2026-12-09

A card can end a picture hero across its foot: the picture fades into the page behind it, and the card is frosted.
[#140](https://github.com/DKLapps/DesignKit/pull/140)

### Added

- `.heroFoot()`: on the last view of a `.heroBackground(clearHeight:picture:)` hero (or one with a `subject:`), it lays that view across the hero's foot. The picture fades into the page behind it, from its top to its foot, so it stands half on the picture and half on the page, and a card in it (`cardStyle()`, a `StatsStrip`) is frosted: its grey at 70% over the picture blurred, whatever the app's `SurfaceStyle`. The hero ends with that view and keeps no foot of its own below it. Anywhere else it does nothing.

### Migration

- A picture hero whose last view is a card of its numbers can lay it across the foot:

  ```swift
  StatsStrip(items: stats) { progress }
      .heroFoot()
  ```

### Gallery and tooling

- `.heroBackground(picture:)`'s page: a "Card across the foot" control, its code and case, a note, a do and a don't.
- A snapshot of a hero with a frosted card across its foot, light and dark.

## 8.27.1 - 2026-12-09

The Gallery gets an Icons page in Foundations: the Phosphor set, the candidate to replace SF Symbols in the apps, next to Apple's symbols.
[#139](https://github.com/DKLapps/DesignKit/pull/139)

### Gallery and tooling

- Foundations → Icons shows 20 Phosphor icons as custom symbols next to the Apple symbols they would replace: side by side in every weight and scale, in a line of text, in rows, in a real tab bar, a menu, a toolbar and the symbol effects. The components still draw Apple's symbols; the page grows as the icon set plan adds icons (docs/plans/2026-12-08-icon-set-design.md).
- `Icons/phosphor/` holds the set's SVG sources (MIT) and `symbols.json`, the Apple name each icon stands in for; `scripts/build_symbols.py` writes them into the Gallery's asset catalog as custom symbols (`ph.<Apple name>`, `.fill` for the filled one).
- The snapshot `phosphorNextToApple` (`PhosphorSnapshotTests`) shows every Phosphor symbol beside Apple's in four styles, so a symbol that stops compiling draws nothing and fails the test.

## 8.27.0 - 2026-12-09

What an assistant did for an answer, as a list of steps that folds away once the work is done.

A chart's colours by the job they do, and a way out for what leaves the screen.

The Gallery shows the code and the cases of every component, not only of the 40 the apps use most, and the parts of its composite cards and rows.

Three small pieces from the benchmark: a banner that stays over an open sheet, chips that stop at a number of rows with "+N", and a status dot on an avatar.
[#137](https://github.com/DKLapps/DesignKit/pull/137)

### Added

- `ActionLog(_:title:isExpanded:)` with `ActionLog.Step(id:_:detail:systemImage:status:)`: the steps of a piece of work in order, each `.running`, `.done`, `.failed` or `.skipped`. While a step runs every step shows, a marker per step on a line, the running one pulsing in the accent with its title shimmering; once none runs they fold under one line (the title, how many, "Failed: 1" when one failed) that opens them again. A failed step is red and says why in its detail. For the steps an assistant took under its reply, and for an app's own work in steps (an import, a restore).
- `ActionLogSkeleton(count:)`.
- `AppColors.Data.categorical(_ index:)`: the colour of a chart's series `index`, the eight `series` colours in a fixed order, never cycled; a ninth series and on is `neutral`, to fold into "Other".
- `AppColors.Data.sequential(_ color:step:of:)`: step `step` of one colour from faint to full (five steps by default), for an amount: a heatmap's days, ordered buckets. `CalendarHeatmap` draws its days with it, as before.
- `AppColors.Data.neutral`: the grey of what is no series ("Other", the rest of a total), the colour `OrbChart` already gives "Other".
- `AppAnimation.exit` and `MotionBudget.exit`: leaving the screen in 0.2 s, accelerating, without a bounce. `AnyTransition.quickExit(_:)` (`.transition(.quickExit(.riseIn))`) brings a view in on the caller's spring and takes it out on the exit curve.
- `.messageBanner(_:type:duration:)` and `.messageBanner(_:type:actionTitle:duration:action:)`: show a screen's message as a `MessageBanner` at the top of the screen over the whole app, an open sheet, the tab bar and navigation included, and set it back to nil once it goes (after four seconds, six with an action, or on a swipe up). The banner lives in a window of its own the size of the banner, so touches beside and under it reach the app.
- `MessageBannerPresenter.shared.show(_:duration:onDismissed:)` and `dismiss()`: the same from code. One banner at a time; a new one replaces the one up.
- `ChipFlow(_:id:maxRows:spacing:lineSpacing:onMore:chip:more:)`: chips in rows like `FlowLayout`, up to `maxRows`; the ones that do not fit become a last chip, "+N" (a grey `Badge` by default). With `onMore` the "+N" chip is a button that can show the rest, which is also how VoiceOver reaches them.
- `Avatar(status:)` and `.avatarStatus(_:)`: a dot on the avatar's lower trailing edge, ringed in the surface's colour, for `.online`, `.away`, `.busy` (do not disturb), `.offline` or an `AvatarStatus(color:label:)` of the app's own. VoiceOver reads the status with the avatar (`avatar.status.away`, `avatar.status.busy`, `avatar.status.offline`, `avatar.status.online`).

### Changed

- `AppColors.Data.series` takes a new order and new steps, each with its own dark value: blue, orange, pink, yellow, cyan, green, violet, rose. Neighbours stay apart with colour blindness (the old order ran pink into teal under deuteranopia), and each stands 3:1 off a white, grey or dark card. No app uses it yet.

### Migration

- An app that shows `ActionLog` adds its six keys to its string catalog: `actionLog.title`, `actionLog.failedCount`, `actionLog.status.running`, `actionLog.status.done`, `actionLog.status.failed`, `actionLog.status.skipped` (docs/localization-keys.md).
- A screen that shows its banner in an overlay can move to the modifier, and the banner then shows over an open sheet too:

```swift
// Before
.overlay(alignment: .top) {
    if let msg = errorMessage {
        MessageBanner.error(msg).padding(.horizontal, AppSpacing.md).transition(.popIn)
    }
}
.animation(AppAnimation.gentleSpring, value: errorMessage)

// After
.messageBanner($errorMessage, type: .error)
```

- An app that uses `Avatar(status:)` adds the four `avatar.status.*` keys to its string catalog (docs/localization-keys.md).

### Gallery and tooling

- An `ActionLog` page in Content with Ten's and Plati's steps, a Play button that runs them one by one, its code and cases.
- Snapshot tests of `ActionLog` working, failed and open, and done and folded, and of its skeleton.
- Colours shows the chart colours (the eight series, the neutral, a sequential scale) with a snapshot; Motion plays `exit` beside the springs and `.quickExit(_:)` with `.popIn` and `.riseIn`.
- docs/charts.md, "Colours for data": which token for which job and the rules (order, no cycling, three in a scatter); docs/motion.md, "Leaving".
- Every component page in the Gallery shows the call that draws its example as the controls set it, with a Copy button: the 147 pages that had none (amounts, selection, rows, cards, charts, progress, effects, media, sheets, feedback, navigation, text input) get it. 130 of them, those with data to vary, also get cases from life: a long name, zero, a huge amount, no photo, a loading state.
- A page's code names the app's own values where the Gallery uses its samples: `category.color` for a category's colour, `incomeColor` for the app's money colour, `photo.url` for a photo, so the copied call reads as an app writes it.
- The pages of 25 composite cards and rows (`UniversalRow`, `ItemRow`, `TransactionRow`, `PersonRow`, `CommentRow`, `HoldingCard`, `LimitProgressCard`, `MessageBubble`, `EmptyState` and others) show their anatomy: the parts in order, what goes in each and the parameter that sets it (`ComponentPage(anatomy:)`). docs/components.md lists them under the component.
- CI's `Gallery pages with code and cases` step fails on a page without code (`gallery_coverage.py --strict`); a new component's page gives `code:` from the start.
- A `ChipFlow` page; `Avatar` gets a status control and a "Friend online" case; `MessageBanner` shows its banner over a sheet ("Show over a sheet").
- Snapshot tests of the status dot at four sizes and on an app's own picture, and of `ChipFlow` in one row, two rows and with no limit.

## 8.26.0 - 2026-12-08

Rows and cards give a large text more room: their padding above and below grows with the person's text size, up to half as much again at the accessibility sizes.
[#136](https://github.com/DKLapps/DesignKit/pull/136)

### Added

- `.scaledPadding(_:_:)`: a padding that is its length at the default text size and below, then grows as the body text does, up to `AppSpacing.scaledPaddingLimit` (1.5) times it. For a custom row of a section: `.scaledPadding(.vertical, AppSpacing.md)`.
- `AppSpacing.scaledPaddingLimit` and `AppSpacing.scaledPadding(_:scaled:)`, the rule it follows.

### Changed

- At a text size larger than the default, every DesignKit row pads its top and bottom more: `UniversalRow`, `ItemRow`, `ChecklistRow`, `TransactionRow`, `AmountRow`, `NetAmountRow`, `ScheduleRow`, `FormTextField(style: .row)` and their skeletons. A 12 pt padding is at most 18 pt (at AX2 and larger); at the default size nothing moves.
- `cardContentPadding()` pads a card's top and bottom the same way, 16 pt growing to at most 24 pt; the sides stay 16 pt, which a large text needs for its width.

### Migration

- A custom row of a `FormSection` or a `CardList` that pads itself with `.padding(.vertical, AppSpacing.md)` grows with the rows around it if it uses `.scaledPadding(.vertical, AppSpacing.md)`; the apps' section-rows lint takes either.

### Gallery and tooling

- The large-text snapshots of rows and cards are recorded again with the new padding.
- `scripts/designkit_lint.py section-rows` counts `.scaledPadding` as a row's own padding; unit tests for the rule (`ScaledPaddingTests`).

## 8.25.0 - 2026-12-08

A part of a screen that opens and closes: a title or a summary line with a chevron, and what opens under it, unclipped, for closed loans, a trip's participants or a form's "Advanced" group.
[#134](https://github.com/DKLapps/DesignKit/pull/134)

### Added

- `ExpandableSection(_:count:isExpanded:spacing:content:)`: a section header's title with how many things it holds, a chevron that turns from down to up, and the content rising in under it. Nothing is clipped, so glass cards inside keep their glow (the system's `DisclosureGroup` cuts it). VoiceOver reads the line as a heading, expanded or collapsed (`section.expanded`, `section.collapsed`).
- `ExpandableSection(isExpanded:spacing:label:content:)`: the same under a summary line of your own, avatars and names for a trip's participants.
- `ExpandableSectionTitle`: the title with its count, in a section header's look.
- `FormSection(header:footer:isExpanded:content:)`: a form section whose title opens and closes it; closed, only the title and its chevron show.

### Migration

- A section opened and closed by hand (a header button with a rotating chevron over `if isExpanded { … }`) becomes an `ExpandableSection`; an app adds the keys `section.expanded` and `section.collapsed` to its string catalog (docs/localization-keys.md):

```swift
ExpandableSection("Closed", count: closedLoans.count, isExpanded: $isClosedSectionExpanded) {
    ForEach(closedLoans) { loan in LoanCard(loan: loan) }
}
```

### Gallery and tooling

- An `ExpandableSection` page (a title or a summary line, the count, how many items) with its code and cases, and an "Expandable" switch on `FormSection`'s page.
- Snapshots of the section closed and open and of a closed `FormSection`, in light, dark and large text.

## 8.24.0 - 2026-12-08

Counters and facts that keep their size: a `StatsStrip` moves to two columns where it used to shrink a number, and a `MetaLine` moves a fact to the next line where it used to break it mid-word. A `StatsStrip` can also carry what its counters sum up, such as a progress bar, in the same card. A picture hero fades into the page, and a chart on a card keeps to the card's padding.
[#135](https://github.com/DKLapps/DesignKit/pull/135)

### Added

- `StatsStrip(items:header:)`: a header over the counters, in the same card, as wide as the card and leading: a progress bar, a line of totals. `StatsStrip(items: counters) { LinearProgressBar(value: 0.64) }`.

### Changed

- `StatsStrip`: the numbers keep one size. While each number fits its column at full size the counters stand side by side as before; once one does not, they take two columns, the last alone and centred under an odd count, where the wide number shrank (down to 60%) beside its neighbours. A number shrinks only where even half the card is too narrow for it. The numbers of a row line up, and so do their captions. In Platina "53 h 50 min" shrank beside "15%"; a trophy's "Ultra Rare" beside "Gold" now takes two columns on a narrow phone.
- `StatsStrip` under VoiceOver: a counter is read from its number ("42, days outdoors"), or from its caption when it has an `info:` tip, which follows it as a button of its own, as before.
- `MetaLine`: facts that do not fit on one line go on as few lines as they fit, each whole: a fact moves to the next line with the ones after it, and a line starts without a dot. They squeezed into one line and broke mid-word ("Sil-ver", "9.2% of / players"). Only a fact wider than the line wraps. With `.lineLimit(1)` on the line it stays one line, as before.
- `.heroBackground(picture:)`: the hero's foot fades into the page. Under its content the hero keeps 64 pt (`HeroPictureMetrics.fade`) where the blurred picture fades into the page, eased at both ends; it ended on the page with an edge. Nothing lies on the foot, so the hero is 64 pt taller and needs no bottom padding of its own.
- `LineChart`, `BarChart` and `ChartSwitcher` on a card keep to the card's padding: their banner, their controls and the plot's axis lose their own inset from the screen's edge there, so the banner's title and the axis line up with the rest of the card, as a `CalendarHeatmap`'s do. In Platina's profile the bar chart's title stood twice as far in as the heatmap's below it. On the page they are as before.

### Gallery and tooling

- `.heroBackground(picture:)`'s page: a note on the foot.
- `StatsStrip`'s page: a header toggle, the case "A long number", and do and don't on short numbers.
- Snapshot tests `statsStripTwoColumns`, `statsStripWithHeader` and `metaLineWraps`; unit tests for when the counters take two columns (`StatsStripLayoutTests`) and for the order of a `MetaLine`'s ways onto lines (`MetaLineWrapsTests`).

## 8.23.0 - 2026-12-03

Less work per frame where an app scrolls and waits: a picture hero moves its layers without blurring them again or updating the page, long lists build and reveal less, and what runs for hours (a session's bar, a running clock, pull to refresh at rest) stops redrawing. The look at rest is the same; the changes below are in motion and timing.
[#133](https://github.com/DKLapps/DesignKit/pull/133)

### Changed

- `.heroBackground(picture:)` and `.heroBackground(picture:subject:)` with `.heroScrollEdge()`: a scroll frame moves the picture's layers and nothing else. The scroll reaches the hero in an object of its own instead of the page's environment, so the views of the page are not updated as it scrolls; only the layers' offsets read it, and they stop once the hero has left the screen. Each blurred copy (the picture's, the figure's) is drawn once into an image of its own (`drawingGroup()`) that the scroll moves, so its 40 pt blur is not drawn again on every frame. Pass a picture SwiftUI draws itself (`RemotePhoto`, an `Image`): a UIKit view (a player, a map) does not draw in a drawing group.
- `.heroScrollEdge()`: the soft scroll edge, the bar's colour scheme and `isHeroUnderBar` change when the hero goes under the bar or comes out, not on every frame.
- `AdaptiveColumns`: only the layout that fits is built. It measures its width and makes the columns or the narrow layout, never both (`ViewThatFits` made and measured the columns on a phone on every layout pass); until the width is known, on the first pass, the narrow layout shows.
- `CardList(layout: .section)`: its rows lie in a lazy stack, as the cards do, inside the same card with the same dividers. The lazy stack puts each row on a whole pixel, so a row can sit half a point higher than in the plain stack before. Every layout lists the items' ids once per update and only while reordering, where each row listed them while browsing.
- `RemotePhoto`: a photo that loads quickly (under 150 ms, from the app's disk) or is small (640 px or less on its longer side: an icon, an avatar, a thumbnail) fades in over 0.15 s; only a slow load of a large photo comes into focus from the blur (0.45 s). A list of 40 to 150 trophy icons no longer blurs in all at once.
- `LiveSessionBar`: the recording dot beats three times when the bar appears and when the session resumes, then stays still; it pulsed for as long as the session ran, redrawing the glass under it on every frame. The clock is counted by the system (`Text(timerInterval:)`) and reads as `RelativeTime(style: .clock)` does: "12:05", "1:02:34" ("0:12:05" before), "0:00" without a start.
- `RelativeTime`: `.elapsed` redraws when its text changes, every second for its first minute and then every minute (every second before); `.clock` is counted by the system, and its spoken form changes as `.elapsed`'s does. The text reads the same.
- `Formatting.relativeTime`, `.dayTitle` and `.elapsedTime`: their formatters are made once per locale, calendar and style and kept (a new formatter and calendar for every call before), behind a lock: safe from any thread.
- `.dsRefreshable`: the mercury follows a pull a finger makes, back to the top when the finger lets go, and the refresh and its flow back; a fling that bounces past the top shows none. It redraws at 60 fps at most (the display's 120 before), and at rest `RefreshIndicator` draws nothing: no canvas and no gradient over the top of the screen.
- `ProgressRing`: the completion moment's blurred glow is laid behind a goal ring only (`celebratesCompletion: true`), not behind every budget ring in a list.
- `TypingIndicator`: the wave runs on the display's frames, 30 a second at most, as the other ambient loops do (a timer off the frames before).

### Fixed

- `RemotePhoto`: a photo shown from the app's memory cache (`DesignKitPhotoLoader.cached`) went back to its skeleton for good when the cache let it go while the view stayed on screen. The view now keeps the photo once it is shown. A new key loads again, where only a new URL did.

### Gallery and tooling

- Unit tests for when an elapsed time redraws (`ElapsedTimeScheduleTests`) and for the kept formatters, from many tasks at once (`RelativeTimeFormattingTests`).
- Re-recorded snapshots: `LiveSessionBar` shows the clock as "0:00"; `CardList`'s `.section` lists (browsing, selecting, reordering; light and dark) have their rows half a point higher.
- The pages of `LiveSessionBar`, `RemotePhoto` and `RelativeTime` describe the new timing; docs/design-system.md and docs/motion.md describe the costs, and motion.md's performance rules name the two new patterns: scroll into an observed object read only by the layer that moves, and a blurred layer a scroll moves drawn once into a drawing group.

## 8.22.3 - 2026-11-26

The Gallery helps choose a component for a screen: its page shows the code of what the controls set, ready data from life in one tap and the component's parameters, and its canvas switches the app, the text size, the direction and the width. The Gallery runs on an iPad and a Mac. Nothing changes in an app.
[#129](https://github.com/DKLapps/DesignKit/pull/129)

### Gallery and tooling

- Every component page's canvas has a bar: the app whose accent and surfaces it shows (Tenra, Dalada, Platina; the home screen's preset, switched without leaving the page), the text size (the device's, or xS to AX5), right to left, and on a wide screen the width (a phone's, a screen's readable column, the whole page). The size, the direction and the width hold for every page, so a section reads in AX3 or right to left by paging through it; the home screen's menu puts them back.
- Every page lists its component's parameters from docs/components.json, an initialiser at a time, each parameter with its type and default; the file goes in the Gallery's bundle, as CHANGELOG.md does.
- The 40 pages of the components the apps use most show the code of the current configuration (`ComponentPage(code:)`, built with `SwiftCode`, the defaults left out, with Copy) and three to five cases from life (`ComponentPage(cases:)`): a long name, zero, a huge amount, no photo, offline. CI's Changelog job lists the pages without them in its summary (`.github/scripts/gallery_coverage.py`); the others get them when they are next touched.
- The Gallery runs on an iPad and, as an app for iPad, on a Mac: the home screen is a sidebar beside the open section, and a wide page puts its cases and controls beside the canvas.
- Unit tests for the code (`SwiftCode`) and for reading the parameters of every signature in the reference (`GalleryCodeTests`); the snapshots of whole Gallery pages show the canvas's bar.

## 8.22.2 - 2026-11-26

A fix for 8.22.0's off-screen gate: a skeleton's shimmer or a border beam scrolled out of sight no longer starts and stops without end, which hung the screen it was on.
[#132](https://github.com/DKLapps/DesignKit/pull/132)

### Fixed

- `AmbientMotionGate`: a view with no size gives no answer and the gate keeps what it had. A skeleton's shimmer and a border beam drew nothing while stopped, so the gate read them as near, started them, read them as far and stopped them again, in the same layout pass and without end. In Platina a screen pushed onto a navigation stack while pictures were still loading (their placeholders shimmer) hung for good, its memory growing; elsewhere the loop kept the main thread busy every frame.
- `.shimmer()` and `.borderBeam` keep their frame with a clear view while stopped, so the gate measures where they are.

### Gallery and tooling

- Unit tests for `AmbientViewport` (`AmbientViewportTests`): no size gives no answer, near and far down, across and in nested scroll views.
- docs/design-system.md: a loop with nothing to show while stopped keeps its frame.
- `SurfaceStyle`'s Gallery page names Tenra too, whose code uses it.

## 8.22.1 - 2026-11-26

The Gallery's `.dsRefreshable · RefreshIndicator` page names Dalada and Platina, whose lists pull to refresh with it. Nothing changes in an app.
[#128](https://github.com/DKLapps/DesignKit/pull/128)

### Gallery and tooling

- The `.dsRefreshable · RefreshIndicator` page carries Dalada's and Platina's badges: both apps replaced `.refreshable` with it. CI's Gallery badges job failed on `main` until the badges followed the apps' code.

## 8.22.0 - 2026-11-26

The creature shows what it is busy with: four new moods for the steps of an assistant's work, each a shape of the swarm with the eyes on the work. It reads clearly on a white page, its thinking rings carry comets, its listening rides two waves, its avatar reads when small, and it and every other ambient loop stop while scrolled out of sight.
[#126](https://github.com/DKLapps/DesignKit/pull/126)

### Added

- `ParticleCreature.Mood.searching`: the swarm stands as a globe of rows and a beam sweeps round it like a radar's; what it reaches swells and lights up, then fades behind it, so it reads in ink on a white page too. The eyes follow the beam. For a search, a lookup.
- `ParticleCreature.Mood.calculating`: on the same globe, rounds of three quarter turns of its bands and the three turned back, each with a little click; when the round comes out right the core flares and the eyes smile. The eyes on the band that turns. For sums, a forecast, a check.
- `ParticleCreature.Mood.connecting`: about thirty particles become nodes linked by lines of light, pulses hop from node to node along the links and light the nodes they leave and reach; the rest is a faint sphere. The eyes follow a pulse. For a sync, a tool, a change being made.
- `ParticleCreature.Mood.writing`: a ribbon of lanes runs round the sphere behind a pen point, its line staying where it was written, bright at the pen and fading behind it; the rest is a faint sphere. Lids lowered, the eyes on the pen. For a reply on its way.

### Changed

- `ParticleCreature` `.thinking`: a few comets of particles run round each ring of the gyroscope over a faint track that barely moves (the whole ring turned as one before), so the spin reads on a white page too.
- `ParticleCreature` `.listening` without a `level:`: two waves at their own pace, the particles on their crests nearer, larger and brighter.
- `ParticleCreature(style: .compact)` under 45 pt: fewer, larger particles (48 at 24 pt, 90 from about 45 pt as before), their size shrinking more slowly than the sphere's, so a small avatar shows its dots.
- `ParticleCreature` on a light page reads clearly on white: every colour is inked to a luminance cap, so a particle of middle depth is at least 3.2:1 on white in every mood (2.1 to 3.1 before) and a cyan or a yellow reads like a violet; the outline holds all round the sphere, the sphere is a faint disc of its colour, the hero's dots are a fifth larger (the avatar's a little lighter, so its face leads), the haze is closer and stronger and the shadow deeper. Under Increase Contrast it is inked more strongly still (5.1:1). Dark mode is unchanged.
- `ParticleCreature` in dark mode: the rim's glow and the answer's waves glow through a radial gradient instead of a blur drawn every frame; the same fall-off, less work each frame.
- `AmbientMotionGate`, and every view behind it (`ParticleCreature`, `AuroraBackground`, `TypingIndicator`, `.thinkingShimmer`, `EdgeGlow`, `VoiceWave`, `LiveSessionBar`, `PackedCircleIcons`, skeletons' shimmer and the rest): a view scrolled more than half a scroll view's size out of sight, down or across, stops and draws its still frame; it starts again before it comes back into sight.

### Migration

- A `switch` over `ParticleCreature.Mood` without a `default` needs the four new cases; map them to what the app shows for each step:

```swift
case .searching, .calculating, .connecting, .writing: // the busy moods
```

- To use them, give each step of the assistant its mood beside its words (docs/adoption.md): `.searching` while it looks through data, `.calculating` for sums, `.connecting` while a tool changes data or a sync runs, `.writing` once the reply is being written, `.thinking` for the rest.

### Gallery and tooling

- `ParticleCreature`'s page offers the four moods, with notes on them and on the comets, and a do and a don't; a snapshot of the busy moods in the hero and the avatar (`particleCreatureBusy`, light and dark).
- Unit tests for the busy geometry (`ParticleCreatureBusyTests`): the globe holds every particle, a round of sums comes out exactly as it began, the pulses travel without jumps, every spot stays in the creature's square; and for the ink (`CreatureInkTests`): a light colour is taken down to its contrast on white, keeping its hue.
- docs/design-system.md, docs/motion.md and docs/snapshots.md describe the moods, the comets, the gate's new signal and the glow without a blur; docs/adoption.md proposes the moods for Tenra's and Platina's assistants.

## 8.21.1 - 2026-11-26

The Gallery's `PersonRow` page names Platina, which shows its friends with it. Nothing changes in an app.
[#125](https://github.com/DKLapps/DesignKit/pull/125)

### Gallery and tooling

- `PersonRow`'s page carries Platina's badge: its friends list and a friend's screen (`style: .card`) use it. CI's Gallery badges job failed on `main` until the badge followed Platina's code.

## 8.21.0 - 2026-11-26

The Gallery finds a component by typing, previews each app as it is set up, and shows a component in a card or on colour.

Pull to refresh with mercury: `.dsRefreshable` replaces the system's `.refreshable` in every app, with black liquid that runs out of the Dynamic Island and turns the accent.

Colours by role: every colour has one name, named for where it goes. The flat names of 1.x and the finance colours are deprecated, accent text reads at 4.5:1, and the colours of named things become `AppColors.Data`.
[#123](https://github.com/DKLapps/DesignKit/pull/123)

### Added

- `.dsRefreshable(action:)`: pull to refresh with the same closure as `.refreshable`, on the `List` or `ScrollView` itself. The system's refresh does the work (the trigger, holding the content, the haptic, VoiceOver) and its spinner is hidden app-wide; over the scroll view black liquid runs out of the Dynamic Island as the person pulls, turns the accent, breaks into six beads that circle while the action runs (at least 0.6 s) and flows back into the island. From the top edge, all accent, where there is no island; a soft shadow under the beads on a coloured hero; an accent ring under Reduce Motion.
- `RefreshIndicator(phase:source:)` and `RefreshPhase`: the mercury in a fixed phase, from the island or the top edge.
- `AppColors.Background.page`, `.card`, `.sheet` and `.floating`: the screen, an opaque grey surface (the card of `SurfaceStyle.fill`, a banner's base, a panel), a sheet, a tooltip or popover. Today's colours under names that say where they go.
- `AppColors.Background.container` and `.containerStrong` (`SurfaceContainer`): a shape inside a card (a field, a plate, a chip; a track, a skeleton), opaque on glass and translucent on a grey card as before; `SurfaceStyle.container` / `.containerStrong` where a `Color` is needed.
- `AppColors.Data`: `color(for:opacity:)`, `paletteIndex(for:)`, `palette` and `pickerPalette`, the colours of anything with a name, and `series`, eight colours for a chart's series with neighbours at least 45 degrees apart.
- `AmountComparisonBar(incomeColor:)`, `PayoffProgressCard(progressColor:)`, `ScheduleRow(doneColor:)`: the app's own colour of money in.

### Changed

- `AppColors.Text.action` is the accent made readable (`readable(accent)`): links, text buttons, chosen labels and icons in a line in `MessageComposer`, `PickerCarousel`, the "Today" of `LineChart` and `BarChart`, `MessageBubble`'s retry, `CalculatorKeypad`'s operators, `ArticleBody`, `ExpandableText`, `StepTracker`, `ThumbnailCard`, `SearchablePicker`, `OptionCardPicker`, `ReactionButton`, `MonthCalendar`'s today, `PagerArrows` and `DateRangePickerSheet`. Tenra's indigo is a step lighter on a dark card, Dalada's green a step deeper on a light one; Platina's accent reads as it is.
- `TrendBadge`'s rise, `AmountComparisonBar`, `PayoffProgressCard` and `ScheduleRow`'s "paid" mark default to `Status.positive` (the system green) instead of Tenra's income green; Tenra passes its own. `AmountComparisonBar`'s income amount is its colour made readable. The cards built on them take no colour (`CashFlowCard`, `ComparisonCard`, `HoldingCard`, `MetricCard`): their income and rises are the system green in every app, Tenra's included.
- `CurrencyList`'s sections are `cardStyle()` cards on the caller's page (glass, or grey under `SurfaceStyle.fill`), not white cards on the grouped grey.
- Under `SurfaceStyle.fill`, a logo's plate, `MessageComposer`'s idle buttons, `TypingIndicator`'s bubble, an unearned `AchievementMedal` and the placeholder behind a loading photo in `PhotoTile` and `PhotoCarousel` follow the surface like every other container (a translucent grey on a grey card).

### Deprecated

- `AppColors.bgBase`, `bgCard`, `bgMuted`, `textPrimary`, `textSecondary`, `textTertiary`, `staticWhite`, `destructive`, `success`, `warning`, `planned` → the groups (`Background.page`, `.card`, `.containerStrong`, `Text.*`, `Text.primaryOnDark`, `Status.*`).
- `AppColors.income`, `incomeText`, `expense`, `transfer` → the app's own colours (Tenra: `DesignKitBridge.swift`).
- `AppColors.Background.base`, `elevation1`, `elevation2`, `elevation3`, `neutral1`, `neutral2`, `fill` → `page`, `sheet`, `floating`, `card`, `container`, `containerStrong`.
- `SurfaceStyle.neutral1` / `.neutral2` → `.container` / `.containerStrong`; `.surfaceNeutral1` / `.surfaceNeutral2` and `SurfaceNeutral` → `AppColors.Background.container` / `.containerStrong`.
- `CategoryColors` → `AppColors.Data`.

### Migration

- Replace `.refreshable { … }` with `.dsRefreshable { … }`, the same closure, on the list or scroll view itself. The apps' lint warns on `.refreshable` from this version (`system-refreshable`); it becomes an error in 9.0.0, whose rewrites change it (`scripts/migrations/9.0.0.json`).

```swift
List(trips) { TripRow(trip: $0) }
    .dsRefreshable { await store.reload() }
```

- Nothing breaks: the old names keep their values and warn with their replacement until 9.0.0. To move now, run the 9.0.0 rewrites (`scripts/migrations/9.0.0.json`, docs/migration-9.0.md):

```bash
python3 <DesignKit>/scripts/migrate.py --from 8.21.0 --to 9.0.0 --source <App> --apply
```

- Tenra defines its finance colours next to its adapters, under names of its own, and passes them:

```swift
extension Color {
    static let income = Color(red: 0.13, green: 0.70, blue: 0.37)
    static let transfer = Color(red: 0.0, green: 0.75, blue: 0.85)
}
AmountComparisonBar(expenseAmount: spent, incomeAmount: earned, currency: "KZT", incomeColor: .income)
```

### Gallery and tooling

- Search on the home screen: the component pages by name (a skeleton, a 1.x name with View and a `.ds` modifier find their component) and by a word of their summary, and the foundations by title.
- One menu of app presets instead of separate theme and surface menus: Tenra (indigo, glass), Dalada (green, grey cards), Platina (grey cards) and a custom accent from a colour picker with its surfaces.
- Platina's preset is Plasma (light `#D6006F`, dark `#FF4FA0`), the owner's choice for Platina's accent; docs/adoption.md tells Platina's session how to set it.
- Every page's canvas has a context beside its light and dark switch: on the page, in a card of the current surfaces, or on the accent with the hero's white tone. Snapshots of a page in a grey card and on colour (`GalleryPagesSnapshotTests.canvasContexts`).
- A page in Status & Feedback: a live list to pull, and the indicator in a phase you pick. Snapshots of six phases (`FeedbackSnapshotTests.refreshIndicator`).
- `scripts/designkit_lint.py` has warnings: reported as GitHub annotations, never counted in the failures or the baseline. The first is `system-refreshable`.
- Unit tests of the droplets' geometry, the island's frame and the phase clock.
- The Colors screen shows the roles, the accent and `AppColors.Data`; the flat names and the finance colours are gone from it. The Gallery passes Tenra's income and transfer colours as an app would.
- `scripts/migrations/9.0.0.json` and docs/migration-9.0.md: the rewrites and notes for the colour names; `docs/design-system.md` opens its Colors section with which colour goes where.

## 8.20.2 - 2026-11-25

The release bot pushes a release's tag again when GitHub refuses it at first. Nothing changes in an app.
[#120](https://github.com/DKLapps/DesignKit/pull/120)

### Gallery and tooling

- The release bot pushes a tag GitHub refused right after the release commit ("missing necessary objects") again after 5, 15 and 30 seconds. 8.19.0's run stopped there and a second run had to tag it.

## 8.20.1 - 2026-11-25

The Gallery and docs/adoption.md follow Tenra's decisions on 8.9.0's components. No API changes.
[#119](https://github.com/DKLapps/DesignKit/pull/119)

### Gallery and tooling

- Tenra's badge on the `MomentOverlay` · `MomentPresenter` page: Ten's moments over the app (8.18.0). Its badges on `SearchablePicker` (its subcategory picker) and `ConversationDivider` (the day lines in Ten's chat) came with 8.19.0.
- docs/adoption.md: Tenra's column of the 8.9.0 table says what it took (`SearchablePicker`, `ConversationDivider`, `AccessibilityAnnouncer`, and `ArticleBody.Block.parse(markdown:)` for Ten's replies) and why it declined the rest (`InfoTip`, `MessageBubble(markdown:)` with time and status for Ten's replies, a "Ten changed the budget" line, `SearchablePicker` for the category and link payments).

## 8.20.0 - 2026-11-25

Rings and discs that cut a shape out of a card take the card's colour, so grey cards show no white rings.
[#121](https://github.com/DKLapps/DesignKit/pull/121)

### Added

- `.surfaceBackground` (`SurfaceBackground`) and `EnvironmentValues.surfaceBackground`: the colour of the surface under a view, the page's or, inside a `cardStyle()` card under `SurfaceStyle.fill`, the card's grey. For a ring or a disc that cuts a shape out of whatever lies under it.

### Fixed

- `AvatarGroup`, `MonthCalendar`'s markers, `LineChart`'s forecast ring and selected point, `HeroSparkline`'s forecast point, the ticks of `HeroHalfGauge` and `MiniHalfGauge`, `TransactionRow`'s badge and the halo of `ParticleCreature`'s words drew their ring in the page's colour: white rings on a grey `.fill` card (Dalada, Platina). They follow the surface now; glass cards look as before. DesignKit's sheets (`EditSheetContainer`, `PromptSheet`, `DateRangePickerSheet`, `ShareCardSheet`) start again on the page, so a sheet presented from a row in a card does not take the card's grey.

### Gallery and tooling

- Snapshots of `AvatarGroup` and `MonthCalendar` (`DisplaySnapshotTests.knockoutsOnGreyCard`) and of a `LineChart` with a forecast (`ChartsSnapshotTests.forecastOnGreyCard`) on a grey card.

## 8.19.0 - 2026-11-25

A counter of a `StatsStrip` can explain itself: `info:` puts an `InfoTip` after its caption. Platina's trophy screen explains a trophy's share of players this way, and Platina is the first app to use `InfoTip`.
[#117](https://github.com/DKLapps/DesignKit/pull/117)

### Added

- `StatsStrip.Item(value:title:info:infoTitle:)`: `info:` is the text of an `InfoTip` after the counter's caption, on its first line (what the number means, where it comes from); `infoTitle:` is the tip's heading, the counter's full name when the caption is only a unit ("Share of players" over "1.8% of players"). VoiceOver reads the counter, then the tip as a button of its own. Without `info:` a counter looks and reads as before.

### Gallery and tooling

- `StatsStrip`'s page explains its first counter with a switch, and a note on `info:`; a snapshot of a counter with its tip (`statsStripWithInfo`, light, dark and large text).
- `InfoTip`'s page carries Platina's badge: its profile explains the share of players over its rarest trophies. `gallery_badges.py` counts the `.infoTip` modifier as a use of `InfoTip`.
- The badges follow the apps' `main` of 2026-11-25: `InfoTip` names Dalada too, `SearchablePicker` Tenra, Dalada and Platina, `ConversationDivider` Tenra and Platina.
- docs/adoption.md: Platina's `InfoTip` and readable colours in use (a trophy row's metal and earned date in `AppColors.readable` and `Status.positiveText`).

## 8.18.1 - 2026-11-25

The Gallery's badges follow Dalada's adoption of 8.9.0's components (Dalada#80). No API changes.
[#118](https://github.com/DKLapps/DesignKit/pull/118)

### Gallery and tooling

- The Gallery's `SearchablePicker` badge names Dalada too: a packing list's gear, with "Create".
- The Gallery's `InfoTip` badge names Dalada (a place's pressure over 24 hours) and Platina (a trophy's share of players). `gallery_badges.py` matches the page by `.infoTip`, the modifier an app writes after a label.
- docs/adoption.md: what Dalada took from the 8.9.0 proposals and what it declined, with the reasons, and Platina's `InfoTip` (Platina#2); proposed: an `info:` on `StreakCard` and `RatingSummary` for an ⓘ after their title.

## 8.18.0 - 2026-11-25

A moment of success over the whole app, without a card: the screen dims and blurs, a hero springs in at the centre with a title and a line under it, confetti for a celebration, the buttons at the bottom. For Tenra's assistant: Ten appears over the app when a goal is reached, a debt is settled or an accessory is earned. And `ProgressOverlay` takes a hero in its spinner's place (Ten at work over a backup's restore).
[#105](https://github.com/DKLapps/DesignKit/pull/105)

### Added

- `MomentOverlay(title:message:celebrates:primary:dismissTitle:onDismiss:hero:reward:)`, and the same without `reward:`: the hero (any view, sized by the host) grows in on the expressive spring, the title, message, reward and buttons rise in after it. `celebrates` plays confetti behind the hero with the success haptic, otherwise a light tap. Every close plays the exit (everything fades, the hero shrinks a little), then runs `primary.action` for the primary button or `onDismiss` for any other close: the dismiss button, a tap outside the hero and the buttons, a swipe down, VoiceOver's escape. Under Reduce Motion and `.designKitMotion(false)` it comes and goes by opacity only. VoiceOver moves into it, hears the title and the message, and reads the hero with the title. No strings of its own, no skeleton.
- `MomentAction(_:action:)`: a moment's primary button.
- `MomentPresenter.shared`: `present(onDismissed:_:)` shows a moment over the whole app, sheets, tab bar and navigation included, in a window of its own above the app's windows and below system alerts, with the app's own light or dark choice and its accent; it returns false while another moment is up or with no foreground-active scene. A close removes the window first, then runs the button's action (it may navigate or open a sheet), then `onDismissed`. `dismiss()` removes the moment at once, without its exit or any callback; `isPresenting` tells whether one is up. Unavailable in app extensions.
- `AppColors.Background.scrim`: dims the app under a moment, over the material that blurs it (black 10% in light mode, 45% in dark mode).
- `.progressOverlay(isPresented:title:message:hero:)` and `ProgressOverlay(title:message:hero:)`: a view in the spinner's place that shows the progress itself, sized by the host. Without `hero:` the overlay looks as before.

### Migration

Nothing to change in code. A moment over the whole app:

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
    }
}
```

The blur of the app's windows under the moment's window is to be checked on a device.

### Gallery and tooling

- Gallery: a MomentOverlay page in Status & Feedback, over a screen of an app, with its title, message, celebration, primary button, reward and the hero's mood, and "Show over everything" through `MomentPresenter.shared`; the ProgressOverlay page has a "With hero" switch; the Colors page lists `Background.scrim`.
- Snapshot tests: `OverlaySnapshotTests`, the moment with its primary button and reward (light, dark, large text) and with the dismiss button alone (light, dark), and `ProgressOverlay` with a hero (light, dark). References are recorded by CI (`record_snapshots: missing`).
- docs/components.md and docs/agents.md list the moment.

## 8.17.4 - 2026-11-25

The Gallery shows whole screens made of DesignKit's components. Nothing changes in an app.

Tooling after the first release given at merge: the bot's own fixes, Platina built in CI, and a
form to ask for a component. Nothing changes in an app.
[#116](https://github.com/DKLapps/DesignKit/pull/116)

### Gallery and tooling

- Patterns, the last section of the Gallery's home: settings, a detail screen, the things a person keeps (a `CardList` with its toolbar, its skeleton, empty and error), a dashboard, a conversation with an assistant, an edit sheet and onboarding, each a whole screen of public components on sample data, in the column a large screen gets (docs/benchmark.md 24).
- docs/design-system.md §4 points to them, and its detail screen is drawn as Tenra builds it: the actions in one `GlassEffectContainer`, the facts in a `FormSection`, a card per day of history.
- Notes released together keep their paragraphs apart in the CHANGELOG section: an intro or a block that follows another note's text starts after a blank line, and items of one section still run on.
- The release bot commits only the files it changed (`git add -u`), never a file a step left untracked in the checkout.
- TestFlight's build started by the release bot skips quietly when the signing secrets are missing, as a push does; a person's manual run still fails with the list of what to add.
- CI's `platina` job builds Platina against this checkout on GitHub's Xcode 27 image, as its own CI does: its XcodeGen spec is pointed at the local package, and a manual run takes `platina_ref` to check a Platina branch.
- CLAUDE.md, docs/agents.md and docs/adoption.md say that Platina moves its pin with its own DesignKit update workflow, as Tenra and Dalada do.
- An issue template, "Component request" (`.github/ISSUE_TEMPLATE/component-request.yml`): the app, the screen, what the person should see and do, what the app draws today, the components that come close, a screenshot (docs/benchmark.md 28).

## 8.17.3 - 2026-11-25

A picture hero's figure no longer jumps when a screen is pulled to refresh. Found by the owner on Platina's game screen.
[#115](https://github.com/DKLapps/DesignKit/pull/115)

### Fixed

- `.heroScrollEdge()`: pulled far enough, a `.refreshable` screen's spinner adds its height to the scroll view's top inset while the content stays under the finger. The hero read it as taller bars, so the figure of `.heroBackground(picture:subject:)` dropped by the spinner's height mid-pull while the picture behind it did not. The bars' inset now grows only while the content is not pulled down, and the scroll is counted from it, so the figure and the picture stretch together through the refresh.

## 8.17.2 - 2026-11-25

Release numbers are given at merge: a PR declares its release in a note in `.changes/` and writes `vNext` where its version goes, and a bot on `main` numbers, writes and tags it. Parallel PRs no longer collide on numbers or conflict over `VERSION`, CHANGELOG.md and docs/components.md. This release is the bot's first.
[#114](https://github.com/DKLapps/DesignKit/pull/114)

### Migration

- Nothing changes in an app. A DesignKit PR adds a note in `.changes/` instead of bumping `VERSION` and writing its CHANGELOG section (docs/releasing.md).

### Gallery and tooling

- `.github/scripts/release.py`: the release notes (`.changes/<name>.md`, `bump:` and, for a major, `version:`), the token, the branch check (`release.py check --base origin/main`, in CI's Changelog job, with what a merge would release in the run's summary) and the release bot (`release.py run`), with its tests in `.github/scripts/test_release.py`.
- `release.yml` runs the bot on every push to `main`: the next version, the CHANGELOG section with the PR links, `VERSION`, the token replaced, the component reference regenerated, the commit `Release X.Y.Z`, the tag, the GitHub Release and the TestFlight build on the tag. A `VERSION` left untagged is tagged first; a failed run comments on the PRs it holds up.
- TestFlight skips the merge push that carries a note and takes a release build's What to Test from the tag on it.
- docs/components.md and .json are the bot's: CI checks that they build (`components_reference.py build`), a PR leaves them alone.
- docs/releasing.md, and CLAUDE.md, CHANGELOG.md's preamble, docs/testflight.md and docs/gallery-structure.md on the new way.
- `gallery_badges.py` finds a hero modifier called without a receiver, inside an app's own `View` extension (Platina's game screen), so the picture hero's page keeps its Platina badge.

## 8.17.1 - 2026-11-24

The Gallery and the docs brought up to date with the three apps: Platina's badges on the pages it uses, usage notes that still gave advice from before 8.0.0, and the plans in one place. No API changes.
[#111](https://github.com/DKLapps/DesignKit/pull/111)

### Fixed

- Doc comments that still gave advice from before 8.0.0: `cardStyle()` is the card for forms too (a menu inside opens from its row) and `formCardStyle()` is a Material card for a host that wants one; `DownloadRow` and `AmountRow` put Delete in a long press (`.contextMenu`, or the rows in a `CardList`), not in swipe actions.

### Migration

Nothing to change. The agents block (docs/agents.md, which an app's CLAUDE.md takes with the bump) gains a row for the top of a detail screen: `HeroSection` on colour (`.heroBackground(color)`) or on a picture (`.heroBackground(clearHeight:picture:)`), with `.heroScrollEdge()`.

### Gallery and tooling

- Platina is a consumer the Gallery knows: its badge on the 67 pages whose components its code uses (`ConsumerApp.platina`), and its accent (#3573BA) in the toolbar's theme menu.
- Tenra's badge on `ShareCardFrame`, `ShareCardSheet` and `StatsStrip`, which its year in review uses.
- CI's Gallery badges job checks Platina's code out with Tenra's and Dalada's (`platina_ref` for a manual run); `gallery_badges.py` takes `--platina`. When an app declares a type of a page's name (Platina's PSN model `Avatar`), only a file that imports one of DesignKit's modules counts. `SurfaceStyle` is matched by `DesignKitTheme.surface` and `SquareImageCropper` by `DesignKitIconPhotos.save`, the hooks that bring them in.
- Gallery texts: `SectionHeader` lists its three styles (`.compact` went in 8.0.0); `DownloadRow` deletes with a long press and pads itself in a card; `.cardStyle()` and `.formCardStyle()` agree that menus open from a glass card; `FormSection`, `CardList` and `.filterChipStyle()` name the grey fill of 8.12.0; `AmountVisibilityToggle` no longer says Tenra uses it; `ItemRow` names where the three apps use it.
- docs/components.md and .json carry Platina among the apps. docs/adoption.md is checked against the three apps' code (Tenra hints with `.spotlight` and no longer uses `TypingIndicator`; Dalada dropped `.dissolve` and `PlusTabLabel`; where 8.9.0's components went; a section for Platina). CLAUDE.md's consumers follow, and its Known Gaps lists what is next: benchmark round 4's P3 candidates, the assistant's list of actions, Platina in CI's build jobs and its own update workflow.
- docs/design-system.md, docs/gallery-structure.md, docs/benchmark.md and docs/testflight.md: the swipe advice, `FormSection(style: .glass)` and the two-app wording that were left from earlier versions; TestFlight's What to Test is the version's notes on a release build.

## 8.17.0 - 2026-11-24

A picture hero in two layers: a cut-out figure standing in front of its backdrop, as a game's page on a PlayStation stands its hero before its world. On a phone the figure shows whole under the bars, where the same art drawn into one wide cover and cropped to the phone's width showed a shoulder; scrolled, the figure rises in front of the backdrop. For Platina's game screen (the owner's review of its mockup with three games).
[#112](https://github.com/DKLapps/DesignKit/pull/112)

### Added

- `.heroBackground(clearHeight:picture:subject:)`: `subject` is a cut-out figure (a picture with a transparent background) in front of `picture`, the backdrop it was drawn for. It gets a square as wide as the hero, or as tall as the hero below the bars where that is less (an iPad, a Mac window), centred, its top at the bars' foot; it is sharp in the clear part and blurred and darkened with the backdrop under the hero's text. Scrolled up, the backdrop lags behind the content by half and the figure by a quarter, so the figure rises in front of it (still under Reduce Motion and `.designKitMotion(false)`); pulled down, both grow with the pull.
- `RemotePhotoLoading.hidden`: nothing while the photo loads, nor when it fails or has no URL, for a cut-out figure over another picture, which then shows alone. `.heroBackground(picture:subject:)` sets it on its figure.

### Migration

Nothing to change: `.heroBackground(clearHeight:picture:)` looks as before. A screen with a figure and its backdrop passes both:

```swift
GameHero(game)
    .heroBackground(clearHeight: 256) {
        RemotePhoto(key: "backdrop-\(game.id)", url: game.backdropURL)
    } subject: {
        RemotePhoto(key: "character-\(game.id)", url: game.characterURL)
    }
```

An app that switches over `RemotePhotoLoading` adds the `.hidden` case.

### Gallery and tooling

- Gallery: Effects › `.heroBackground(picture:)` has a "Figure" switch: the sample's backdrop with a hiker in front of it, on the page and in "Open as a screen". Media › `RemotePhoto`'s "While loading" has "Hidden".
- A snapshot of a hero with a figure in front of its backdrop (`heroOnPictureWithSubject`).

## 8.16.0 - 2026-11-24

A shared picture says which app it is from: the app's icon before its name in the brand line, and the name in Inter. For Tenra's year in review, whose picture goes to Stories and chats.
[#110](https://github.com/DKLapps/DesignKit/pull/110)

### Added

- `ShareCardFrame(format:brand:brandIcon:site:photo:style:content:)`: `brandIcon` is the app's icon, drawn 30 pt before the name in the home screen's rounded square (continuous corners, 22.5 % of its side). Without it the brand line is as before.
- `ShareCard.BrandTypeface` (`.rounded`, `.inter`) and `ShareCard.Style(top:bottom:accent:brandTypeface:)`: `.inter` sets the name in Inter bold; `.rounded` (the default) keeps the rounded heavy name.

### Migration

Nothing to change in code: a card without the new arguments looks as before. An app that wants its icon on the picture adds the icon as an image set (an app icon set cannot be read as an image) and passes it:

```swift
ShareCardFrame(
    format: .story,
    brand: "Tenra",
    brandIcon: UIImage(named: "LaunchIcon"),
    style: ShareCard.Style(top: …, bottom: …, accent: …, brandTypeface: .inter)
) { … }
```

### Gallery and tooling

- Gallery: Media › `ShareCardFrame` has "App icon" and "Name" (Rounded, Inter) controls, with a stand-in icon.
- A snapshot of a post with the icon and the name in Inter (`shareCardFrameBrandIcon`, `brandIcon`).

## 8.15.0 - 2026-11-24

A main column with a side column beside it on a large screen, and a `CardList` in a grid: on an iPad a game's trophies with its guide, walkthrough and sessions beside them, the games a person goes for side by side; on a phone the screen as it is. For Platina's game screen on the iPad, the Mac and an unfolded iPhone Duo (the owner's review of its mockup). And the picture hero after the owner's look at it on a device: it stretches when pulled down, lags behind the content when scrolled, and waits for its picture without a shimmer.
[#109](https://github.com/DKLapps/DesignKit/pull/109)

### Added

- `AdaptiveColumns(sideWidth:mainMinWidth:spacing:main:side:narrow:)`: the main column and a side column of cards side by side where both fit, the screen's own narrow layout (`narrow:`, often a `ChipPicker` over one part at a time) where not. What decides is the width the view gets, never the device, so a panel opening beside the screen or a narrower Mac window switches it too. Without `narrow:`, the side stacks under the main column (`AdaptiveColumnsStack`). A layout: no skeleton.
- `CardListLayout.grid`: a `CardList`'s cards side by side in `AppLayout.cardColumns()` where the width holds two or more (an iPad or a Mac window under `.readableWidth(AppLayout.wideWidth)`), one in a row on a phone, with the same taps, menus, selection and dragging as `.cards`; `CardListSkeleton(layout: .grid)` too.
- `RemotePhotoLoading` and `.remotePhotoLoading(_:)`: how the `RemotePhoto`s inside look while they load. `.skeleton` is the shimmer as before; `.still` is a still grey, or the `placeholderKey`'s small version blurred, with no shimmer and no photo symbol, for a picture behind text and buttons.
- `AppLayout.sideColumnWidth` (340 pt) and `AppLayout.mainColumnMinWidth` (400 pt): the side column's width and the narrowest the main column gets beside it. With the 24 pt gap the two need 764 pt; both grow with the person's text size, so a larger text size keeps the narrow layout longer.

### Changed

- `.heroBackground(clearHeight:picture:)` with `.heroScrollEdge()`: pulled down, the picture keeps to the screen's top and grows with the pull; scrolled up, it moves at half the content's pace, behind it (still under Reduce Motion and `.designKitMotion(false)`). While a `RemotePhoto` in it loads, a still dark fill (or its `placeholderKey`'s small version, blurred) stands in, with black under the picture, instead of two shimmering skeletons, one of them blurred. The picture at rest looks as before.

### Migration

Nothing changes until an app uses it. A detail screen with summaries:

```swift
ScrollView {
    AdaptiveColumns {
        trophies
    } side: {
        guideSummary
        walkthroughCard
        sessionsCard
    } narrow: {
        ChipPicker(options: sections, selection: $section) { $0.title }
        selectedSection
    }
    .screenPadding()
    .readableWidth(AppLayout.wideWidth)
}
```

Keep the picked chip and any filter in the screen: the two layouts are different views, so state inside them starts over when the width switches them.

The games or trips a person keeps, side by side on a large screen: `CardList(items, layout: .grid)` under `.readableWidth(AppLayout.wideWidth)`. An app that switches over `CardListLayout` adds a `.grid` case.

### Gallery and tooling

- Content & Layout: an `AdaptiveColumns` page, a trip's route with its weather and group, on a phone, an iPad mini, an iPad and a Mac window drawn small, with chips or the side under the main column as the narrow layout.
- Snapshot test `Foundations.adaptiveColumns`: the columns side by side and folded, drawn small, and folded at a large text size.
- CardList: a Grid layout on its page; snapshot test `CardList.grid`, four cards two in a row at an iPad's width, drawn at half size.
- RemotePhoto: a "While loading" choice (Skeleton, Still) on its page; `.heroBackground(picture:)`'s page notes the stretch and the parallax ("Open as a screen" shows them).

## 8.14.0 - 2026-11-24

A hero on a picture, as a film's page in Apple's TV app: a game's art or a trip's photo edge to edge from the screen's top, sharp where nothing is over it, flowing into its own colours, blurred and darkened, under the hero's text and buttons in white. For Platina's game screen: the game's art with its title logo, the progress and the session button over it.
[#108](https://github.com/DKLapps/DesignKit/pull/108)

### Added

- `.heroBackground(clearHeight:picture:)`: lays any view (`RemotePhoto`, an `Image` filled to its frame) behind the hero, cropped to it, from the screen's top edge behind the bars. It is sharp down to `clearHeight` below the bars (240 pt by default: the hero's room for the picture, a title logo at its foot); from 48 pt above that a 40 pt blur and 55% black take over, through 120 pt below it, so the picture's own colours lie under the hero's text. The hero's content is drawn in the dark scheme (white text, DesignKit's pieces in their dark look, `\.heroTone` `.onColor`) in light and dark mode alike, and the hero ends on the page with an edge.
- `.heroScrollEdge(isHeroUnderBar:)`: `.heroScrollEdge()` that also tells the screen whether the hero is under the navigation bar, true at rest and false once the content after the hero scrolls under it. A screen whose hero shows its name (or logo) keeps the bar's title empty while it is true.
- `HeroPictureMetrics.clearHeight`: the default room, 240 pt.

### Changed

- `.heroScrollEdge()` makes the navigation bar's items and the status bar light while a picture hero is under them (`.toolbarColorScheme(.dark)`), and leaves them to the system after. A colour hero is as before.

### Migration

Nothing changes until an app uses it. A detail screen on a picture:

```swift
@State private var heroUnderBar = true

ScrollView {
    VStack(spacing: AppSpacing.xl) {
        GameHero(game)                         // room, the logo at its foot, then text and buttons
            .heroBackground(clearHeight: 280) {
                RemotePhoto(key: "art-\(game.id)", url: game.artURL)
            }
        …
    }
}
.heroScrollEdge(isHeroUnderBar: $heroUnderBar)
.navigationTitle(heroUnderBar ? "" : game.name)
```

### Gallery and tooling

- Gallery: Effects › `.heroBackground(picture:)`, a trip's hero centred on four photos, and "Open as a screen" with the light bar over the picture and the bar's title appearing as the hero scrolls away.
- A snapshot of a hero on a photo, light and dark (`heroOnPicture`).
- docs/components.md lists every public overload of a modifier (`.heroBackground`, `.heroScrollEdge`, `.shine`), and a page named for one overload (`.heroBackground(picture:)`) shows that overload's doc.
- The Gallery badges job matches a page of one overload by what an app writes for it (`PATTERNS` in `gallery_badges.py`): Tenra's `.heroBackground(color)` is the colour page's, not the picture's.

## 8.13.0 - 2026-11-24

A screen on an iPad or in a Mac window: its content keeps to a centred column instead of running across the screen, and cards that stand on their own go side by side. For Platina on the iPad and the Mac; on a phone nothing changes.
[#107](https://github.com/DKLapps/DesignKit/pull/107)

### Added

- `.readableWidth(_:)`: keeps a screen's content in a centred column no wider than `AppLayout.readableWidth` (720 pt, its margins included), on the scroll view's content after `.screenPadding()`. The column grows with the person's text size, as the system's readable width does. A phone (up to 440 pt) is narrower, so its screens look as before.
- `AppLayout`: `readableWidth` (720 pt), `wideWidth` (1120 pt, the column of a grid of cards), `cardMinWidth` (320 pt) and `cardColumns(minimum:spacing:)`, the adaptive columns of a `LazyVGrid` of cards: one card in a row on a phone, two or three on an iPad, never more than three.

### Migration

Nothing changes until an app uses it. A scrolling screen of an app that runs on an iPad or a Mac takes the column:

```swift
ScrollView {
    VStack(spacing: AppSpacing.lg) { … }
        .screenPadding()
        .readableWidth()
}
```

Cards that stand on their own (games, accounts, trips) go in a grid in the wide column:

```swift
LazyVGrid(columns: AppLayout.cardColumns(), spacing: AppSpacing.lg) {
    ForEach(games) { GameCard($0) }
}
.screenPadding()
.readableWidth(AppLayout.wideWidth)
```

A list and what it opens side by side is the system's `NavigationSplitView`; each column's screen keeps its own `.readableWidth()` (docs/design-system.md, "Large screens: iPad and Mac").

### Gallery and tooling

- Gallery: Content & Layout › `.readableWidth() · AppLayout`, the same screen as an iPhone, an iPad mini, an iPad and a Mac window draw it, with the column or a grid of cards, and without the column to compare.
- A snapshot of the column (at the default and a large text size) and of a grid of cards, drawn small to fit the phone the tests run on; unit tests for the columns a phone, an iPad and a wide window get.
- docs/design-system.md: `AppLayout` among the tokens, `.readableWidth()` among the layout modifiers, and a view pattern for large screens (the column, a grid of cards, list and detail); docs/agents.md's table names them for the apps' agents.

## 8.12.0 - 2026-11-23

Surfaces can be a grey fill instead of Liquid Glass: an app on the white page that wants less glass (Platina) sets `DesignKitTheme.surface = .fill` once, and its cards, sections, chips, tiles and icon plates become an opaque grey. Tenra and Dalada keep the glass, the default; nothing changes for them.
[#104](https://github.com/DKLapps/DesignKit/pull/104)

### Added

- `SurfaceStyle` (`.glass`, `.fill`) and `DesignKitTheme.surface` (default `.glass`), a host hook set in `App.init()` next to the accent. Under `.fill` a surface is `AppColors.Background.neutral1` (`#F2F2F7` on the white page, `#1C1C1E` on black, a step lighter in a dark sheet), in the same shape, with no glass.
- `.surfaceStyle(_:)` and `EnvironmentValues.surfaceStyle`: another style for a subtree (one glass card over a photo in an app of grey cards). The environment's default is `DesignKitTheme.surface`.
- What follows it: `cardStyle()` and everything built on it (`FormSection`, `CardList`, every card, `SectionHeader(style: .card)`, `NoticeCard`, `PendingItemCard`), `filterChipStyle()` (and `ChipPicker`, `SuggestionChips`, `TagInput`, `UniversalFilterButton` on it), `ProgressRingTile`'s circle, an `Icon`'s glass plate (`.glassHero`, `.glassService`, `EditableHero`), `OnboardingStepIndicator` and `MessageBanner` (the grey under its colour's pale tint). A selected chip or tile takes the pale tint of its colour.
- `SurfaceStyle.neutral1` / `.neutral2` and the shape styles `.surfaceNeutral1` / `.surfaceNeutral2` (`SurfaceNeutral`): `neutral1` and `neutral2` on glass; under `.fill`, where `neutral1` is the card's own grey, the translucent `tertiarySystemFill` and `secondarySystemFill`, a step darker than whatever lies under them (the page, a card, a card in a sheet). DesignKit's own neutral shapes inside a card use them: an icon tile's plate, `LinearProgressBar`'s and `AmountComparisonBar`'s tracks, skeletons, `StepTracker`, `ActivityTimeline`'s line, `CalendarHeatmap`'s empty days, `MonthCalendar`'s "+N", `AvatarGroup`'s "+N", `FormTextField`, `IconPicker`'s cells, `DateRangePickerSheet`'s fields and `ScoreGaugeCard`'s trend.
- Buttons (`DSButton`, `.dsButton`, `.buttonStyle(.glass)` in `DateButtons`, `ChartZoomControls`, `ChartSwitcher`), the chrome that floats over content (`MessageComposer`, `GlassActionMenu`, the system's bars) and glass drawn as an effect on a coloured hero (`.glassBar`, `HeroMilestoneGauge`, `OrbChart`) stay Liquid Glass under both styles.

### Migration

Nothing to change in code: the default is `.glass`. An app that wants grey surfaces sets it once:

```swift
init() {
    DesignKitTheme.accent = .teal
    DesignKitTheme.surface = .fill
    DesignKitFonts.registerIfNeeded()
}
```

Under `.fill`, an app's own neutral shape inside a card fills with `.surfaceNeutral1` or `.surfaceNeutral2` rather than `AppColors.Background.neutral1` / `neutral2`, which would melt into the grey card.

### Gallery and tooling

- Gallery: a Surfaces menu in the toolbar (Glass, Fill) draws every page either way, on the white or black canvas under Fill; Foundations › Surfaces opens on a `SurfaceStyle` page that sets one block of a section, a card and chips to glass or fill.
- Snapshots of a section and a card on glass and under `.fill` (light, dark).
- Docs brought up to date: docs/design-system.md shows the two surfaces side by side (from the snapshot references), lists the `IconStyle` presets as the code has them (`.roundedLogo`, `.serviceLogo` and the glass presets are circles; there is no `.bankLogo`) and corrects §10 and the paths of `BlurSlideTransition` and `AccentGlow`; docs/gallery-structure.md's sections list what the Gallery has (`UniversalRow` for the rows 7.0.0 removed, `CalendarHeatmap`, `MiniBars`, `CreatureTabLabel`, `CreatureGlyph`, `SquareImageCropper`, `OnboardingPageContainer`, `.heroBackground`); README and CLAUDE.md name 8.x, Platina, Tenra's CI job and every doc; a gotcha for `neutral1` on a grey card.
- The keys `common.color` and `common.startDate`, unused since 7.0.0, left docs/localization-keys.md and the Gallery's strings.

## 8.11.0 - 2026-11-13

`NoticeCard` takes a second action, for what the person can do about a message without opening anything ("Pause" on a charge that comes tomorrow). For Tenra's assistant: Ten's messages get a one-tap button.
[#103](https://github.com/DKLapps/DesignKit/pull/103)

### Added

- `NoticeCard(…, secondaryActionTitle:secondaryActionSystemImage:secondaryAction:)`: a second flat button after the first, in the neutral colour. It shows only with `secondaryAction`, and goes under the first when the two do not fit in a line (large text, a narrow card). A card without it looks as before.

### Migration

Nothing to change in code.

### Gallery and tooling

- Gallery: the NoticeCard page has a "Second action" switch; a snapshot of the card with two actions (light, dark, large text).
- Gallery badges follow the apps: Tenra's chat no longer shows `TypingIndicator` (the step it is on shimmers instead), and `RelativeTime` is used by Tenra and Dalada.

## 8.10.0 - 2026-11-11

The three contrast pairs 8.9.0 left to the owner, decided: white text on the accent reads at 4.5:1 in both apps and both themes, and income has a text colour. Benchmark round 4, follow-up (docs/benchmark.md).
[#102](https://github.com/DKLapps/DesignKit/pull/102)

### Added

- `AppColors.accentFill`: the accent as a fill under white text or a white symbol, `readableFill(accent)`.
- `AppColors.incomeText`: money in as text, `readable(income)`, 4.5:1 on the page in both themes.

### Changed

- A primary `DSButton` (and `.dsButton(.primary)`) fills with `AppColors.accentFill`: in Tenra the indigo is a step deeper in dark mode only (white on it read at 3.5:1), in Dalada the green is a step deeper in both themes (4.25:1 and 2.7:1 before). A destructive primary button fills with the red made readable; a secondary or flat destructive one writes in `Status.negativeText`, a flat one in the accent made readable.
- The same fill under white in the person's own `MessageBubble`, `MessageComposer`'s send and voice buttons, `DateRangePickerSheet`'s ends of the period, `StepTracker`'s done steps, a picked icon in `IconPicker`, `ThumbnailCard`'s mark and `GlassActionMenu`'s closed button.
- `PayoffProgressCard`'s and `ScheduleRow`'s "paid" marks are in `AppColors.incomeText`.
- Tints, outlines, tracks, selection circles, fills, bars and chart marks keep `accent` and `income`.

### Migration

Nothing to change in code. An app's own white text on its accent sits on `AppColors.accentFill`; its income amounts in text take `AppColors.incomeText`:

```swift
// before
FormattedAmountText(amount, currency: currency, color: AppColors.income)
Circle().fill(AppColors.accent).overlay { Icon("checkmark").foregroundStyle(.white) }
// 8.10.0
FormattedAmountText(amount, currency: currency, color: AppColors.incomeText)
Circle().fill(AppColors.accentFill).overlay { Icon("checkmark").foregroundStyle(.white) }
```

### Gallery and tooling

- `ContrastTests`: white on the accent's fill (Tenra's indigo, Dalada's green) and income text pass in both themes; the three known issues of 8.9.0 are gone.
- The Colors page shows `accentFill` and `incomeText`.
- Snapshot references re-recorded (25): primary buttons, outgoing bubbles, the composer's buttons, done steps, a period's ends and the action menu in dark mode; destructive buttons and the paid marks of `ScheduleRow` in both themes.

## 8.9.0 - 2026-11-11

Benchmark round 4, against Meta's Astryx (docs/benchmark.md): status text that reads at WCAG AA, outcomes spoken to VoiceOver, an explanation for a number, times that stay current, a long list with search and "Create", an assistant's answers in Markdown, and tooling the apps run from the version they pin: one lint, a component reference, migrations for a major.
[#100](https://github.com/DKLapps/DesignKit/pull/100)

### Added

- `AppColors.readable(_:)`: a colour as text or an icon that reads at 4.5:1 on its own `pale(_:)` container and on the page, the same hue a step deeper in light mode or lighter in dark mode, unchanged when it already reads. `AppColors.readableFill(_:)`: a fill white text reads on. `AppColors.contrastRatio(_:_:in:)`: the WCAG ratio of two colours.
- `AppColors.Status.infoText`, `.positiveText`, `.negativeText`, `.warningText`, `.neutralText`: status text and icons at 4.5:1 in both themes.
- `AccessibilityAnnouncer.announce(_:)` and `.voiceOverAnnouncement(_:onAppear:)` in `DesignSupport`: an outcome spoken once, from what finished.
- `InfoTip` and `.infoTip(_:title:)`: an info glyph after a label; a tap opens a popover that explains the value. Strings: `infoTip.label`, `infoTip.about`.
- `RelativeTime` (`.relative`, `.elapsed`, `.clock`): "Just now", "5 min. ago", "Yesterday, 14:20", then the day; "1 hr, 2 min"; "1:02:34"; kept current on screen. The texts: `Formatting.relativeTime(_:)`, `.elapsedTime(_:)`, `.clockTime(_:)`, `.dayTitle(_:)`; an older day follows `DesignKitDateFormat.day`. Strings: `time.justNow`, `time.dayAndTime`.
- `SearchablePicker` and `SearchablePickerOption`: a screen's list to pick one option (`Binding<Value?>`, `dismissesOnSelection:`) or several (`Binding<Set<Value>>`) under the system search, with "Create" for a name no option has (`onCreate:`) and "Nothing found"; `SearchablePickerSkeleton`. Strings: `picker.search`, `picker.create`, `picker.noResults`.
- `MessageBubble(markdown:)`: an answer's paragraphs, lists, headings, notes, bold and links in the bubble's own size. `time:` and `status:` (`MessageBubble.Status`: `.sending`, `.sent`, `.read`) put "14:20 · Read" under a bubble. Strings: `message.sending`, `message.sent`, `message.read`.
- `ArticleBody.Block.parse(markdown:)`: plain Markdown read into an article's blocks.
- `ConversationDivider` (`date:` or an event with a symbol) and `ConversationDividerSkeleton`: a day or an event across a conversation.

### Changed

- Status text is readable in light mode, where the system colours read at 2:1 to 3.4:1 on their tints: `Badge(.tinted)` text, `TrendBadge`'s arrow and number, `StatusBanner`'s and `RecommendationBox`'s icons, `InlineStatusText`, and the error captions of `FormTextField`, `MessageComposer`, `MessageBubble`, `CurrencyAmountInput`, `DownloadRow`, `IconPicker`, `EmptyState(.error)` and `PendingItemCard` take the readable colour: green, orange, red and grey a step deeper. Their containers and every fill, track and chart keep the solid colours.
- `AppColors.Text.positive`, `.negative` and `.warning` are the readable status colours (`Status.*Text`) in place of the system green, red and orange.
- `Badge(.filled)` deepens a fill white does not read on (the system green, orange and red).
- `MessageBanner` is announced to VoiceOver when it appears and when its message changes; `MessageBubble` and `MessageComposer` announce a send that failed, `LoadMoreFooter` a page that would not load, `PendingItemCard` an upload that failed while it is on screen.

### Migration

Nothing to change in code. A text of an app's own in a status colour on its tint reads with `AppColors.readable(color)` (or `AppColors.Status.*Text`); a list too long to scan can be a `SearchablePicker`:

```swift
// before
Text("Overdue").foregroundStyle(AppColors.Status.warning)
// 8.9.0
Text("Overdue").foregroundStyle(AppColors.Status.warningText)

NavigationStack {
    SearchablePicker(options, selection: $categoryID, dismissesOnSelection: true) { name in
        store.addCategory(named: name).id
    }
}
```

The lint the apps keep in two copies moves here: `python3 <DesignKit>/scripts/designkit_lint.py all --source <folders>` in place of `scripts/design_lint.py` and `scripts/section_rows_lint.py` (the same rules and baseline, plus no `.swipeActions` and no system `Form`). The agent block: `python3 <DesignKit>/scripts/sync_agents_block.py CLAUDE.md` after each pin bump.

### Gallery and tooling

- Gallery pages for `InfoTip`, `RelativeTime`, `SearchablePicker` and `ConversationDivider`; `MessageBubble`'s page shows a Markdown reply, its time and status; the Colors page shows the readable status colours.
- Component pages have a "Do and don't" panel (`ComponentPage(dos:donts:)`), filled in for twelve components.
- Snapshot tests: `infoTips`, `relativeTimes`, `searchablePicker`, `conversation`, `searchablePickerSkeleton`; the status components' references change with their colours.
- Unit tests: `ContrastTests` (status tokens, every category colour made readable, filled badges, the accents; white on Tenra's indigo in dark mode (3.5:1) and on Dalada's green, and the income green on white (2.75:1), are known issues for the apps to decide), `RelativeTimeFormattingTests`, `SearchablePickerTests`, `ArticleMarkdownTests`.
- `scripts/designkit_lint.py` (the apps' design and section-rows lints in one, with tests), `scripts/migrate.py` and `scripts/migrations/` (rewrites and TODOs for a major, 7.0.0 and 8.0.0 written from their guides), `scripts/sync_agents_block.py` and docs/agents.md, and docs/components.md with docs/components.json (one entry per Gallery page, generated by `.github/scripts/components_reference.py`; CI fails when stale).

## 8.8.1 - 2026-11-05

Fixes from the final review of 8.8.0's formats: grouping that no locale can change once an app picks the separators, a shared configuration safe to change while other threads format, and a space after a symbol of letters placed before the number. An app that does not set `separatorsOverrideLocale` keeps its grouping.

### Changed

- With `separatorsOverrideLocale` the number format is the configured one alone: digits group by 3 from 1 000 on in every locale, after the first group by `secondaryGroupingSize` or by 3 when it is `nil`. Before, the device's locale still decided: es_ES, it_IT, pt_PT and pl_PL wrote "1234,56" under 10 000, en_IN kept "12,34,567.80" with no secondary grouping asked.
- A currency symbol with a letter in it, placed before the number, is followed by a no-break space: "CHF 1’234.50", "-CHF 1’234.50", "R$ 1.234,56", "US$ 1,234", "лв. 1 234", "S/ 1 234", hidden "CHF ••••". Signs stay glued: "₸1 234", "$1,234", "€1.234,56", "£", "¥", "₹". `Formatting.attachSymbol`, `formatCurrencySmart`, `formatCurrencyCompact`, `hiddenAmount` and `FormattedAmountText` follow it.

### Fixed

- `AmountDisplayConfiguration.shared` and its cached formatters sit behind one lock: a read returns a copy, a write replaces the value and drops the formatters. Writing it on the main thread while another thread formatted could release the cached `NumberFormatter` in use (a data race the Thread Sanitizer reports). A formatter handed out is never changed afterwards.
- The whole-number formatter (`fractions: .never`, a round amount) is cached by configuration like the other one, instead of built on every call.
- `Formatting.applyConfiguredSeparators` skips a locale separator that is empty instead of looping on it.

### Gallery and tooling

- `AmountGroupingTests` (grouping under es_ES, it_IT, pt_PT, pl_PL and en_IN, with and without the override), `AmountDisplayConcurrencyTests` (concurrent readers and writers of `shared` and of a store, the cached whole-number formatter) and new cases in `AmountDisplayOptionsTests` (`attachSymbol` with signs and with letters, the Brazilian real, `hiddenAmount` before the number, the empty separator).

## 8.8.0 - 2026-11-05

Formats a person picks in Tenra's Settings: where the currency symbol stands, when the cents show, how the digits group, which separators the amount field uses, and how a date reads. Every default stays as it was, so an app that sets nothing changes nothing.

### Added

- `AmountDisplayConfiguration.symbolPosition` (`CurrencySymbolPosition`: `.after` by default, `.before` for "₸1 234"; the sign stays first).
- `AmountDisplayConfiguration.fractions` (`AmountFractions`: `.whenPresent` by default, `.always`, `.never` rounding half up and keeping the cents of an amount under one). `showDecimalsWhenZero` stays as a view of it.
- `AmountDisplayConfiguration.secondaryGroupingSize`: the size of the groups after the first one ("12,34,567"); `nil` groups every 3 digits.
- `AmountDisplayConfiguration.separatorsOverrideLocale`: whether the configured decimal and thousands separators also replace the locale's in abbreviated numbers ("1,2 млн") and chart axis labels. `false` by default.
- `configuration:` on `Formatting.formatCurrencySmart`, `Formatting.formatCurrencyCompact` and `ChartValueFormat.compactString(_:locale:configuration:)`.
- `AmountInputFormatting.displayAmount(for:configuration:)`, `cleanPastedAmount(_:configuration:)` and `liveDisplay(for:configuration:)`: the amount field shows and accepts the configured separators. A space-like group mark keeps its kern gap in the live field, any other mark is inserted as text.
- `DesignKitDateFormat.day`: a host hook `(date, includeYear) -> String`. `MonthCalendar`'s week label ("3 нояб. – 9 нояб.") and `DateRangePickerSheet`'s period and boundary fields take their dates from it; with no hook they read as before.

### Changed

- Nothing visible without the new settings: `symbolPosition`, `fractions`, `secondaryGroupingSize`, `separatorsOverrideLocale` and `DesignKitDateFormat.day` default to the previous behaviour.

### Fixed

- Compact amounts swap the configured separators only between digits, so a "K", "M" or currency suffix is never touched.

### Gallery and tooling

- `CalendarWeekStartTests` pins that `MonthCalendar` and `CalendarRange` follow the `Calendar`'s `firstWeekday` (week start, weekday header) and that the date hook reaches the week label.

## 8.7.0 - 2026-11-05

What a newcomer met in Tenra's first run (its walkthrough of 2026-11-04): hints that let the tap through, a starting balance that says what it is, row hints on the left, current currencies only.

### Added

- `dateButtonsSafeArea(selectedDate:isDisabled:maxDate:spotlightAnchor:onSave:)`: `spotlightAnchor` marks the date buttons for a `.spotlight` above the view, for a one-time hint that picking the day saves.
- `EditableHero.Options.amountCaption`: a line under the amount saying what it is (Tenra's onboarding: "Starting balance, $").

### Changed

- `UniversalRow`'s hint is always leading-aligned and fills the row's width, whatever the screen around it centres. An onboarding page's centred text centred the hints' second lines.

### Fixed

- `.spotlight` lets a tap in its cut-out through to the view it lights. A tap on the dimmed area still calls `onTap` or lifts it. Before, the first tap on a lit view only closed the hint: Tenra's "Tap a category to add an expense" opened nothing, and its voice tour's stop orb did not stop on the first tap.
- `CurrencyInfo.allCurrencies` lists currencies in use only (`Locale.commonISOCurrencyCodes`): withdrawn ones such as the Austrian schilling (ATS) and the Deutsche Mark (DEM) are gone from `CurrencyList` and every currency picker.

### Gallery and tooling

- `CurrencyInfoTests` pins the list: no ATS, DEM or FRF; KZT, USD, EUR, RUB and UZS present.

## 8.6.0 - 2026-11-03

One vertical rhythm for every row of a card (the owner's call, Tenra's row audit): 12 pt above and below each row, 12 pt from a section's header to its card, a divider between rows everywhere.

### Changed

- `RowConfiguration.standard` pads its row 12 pt above and below (16 since 8.0.0): a form, settings or `CardList(.section)` row with a 24 pt icon is 48 pt (56 before). Every `UniversalRow` in a `FormSection` is shorter.
- `RowConfiguration.info` pads its row 12 pt (8 before), the same as `.standard`: detail rows (`accessory: .info`, `.amount`), `AmountRow(style: .info)`, `NetAmountRow`, `ScheduleRow` and their skeletons are taller.
- `TransactionRow` and `TransactionRowSkeleton` pad 12 pt (`AppSpacing.md`; 8 before).
- `ChecklistRow` and `ChecklistRowSkeleton` pad 12 pt by default (8 since 8.1.0).
- `FormSection`'s header stands 12 pt above its card (8 before). The footer stays 12 pt under it.
- `ScheduleRow` and `TransactionRow` (and their skeletons) say where their text starts (`rowDividerInset`): in a `FormSection` the divider under them starts after the mark or the 44 pt icon, not at the card's padding.
- docs/design-system.md §10: a list of rows in a card hand-built is `spacing: 0` with a `RowDivider` between rows and the card padded only at the sides; spacing rows `AppSpacing.sm` without dividers is no longer a pattern.

### Migration

Nothing to change in code. A card that stacks rows by hand pads itself only at the sides (`.padding(.horizontal, AppSpacing.lg)` before `.cardStyle()`), puts a `RowDivider` between its rows and its header 12 pt above it, so it matches `FormSection`. A row of the app's own in a section pads itself `AppSpacing.md`.

## 8.5.0 - 2026-11-02

The owner's check of Tenra 1.8 build 65: the period under a chart's ruler read from the scroll itself, a picture of one's own as an icon, and taps that reach the whole row or card.

### Added

- `SquareImageCropper(image:outputSize:onCrop:onCancel:)`: crops a picture to a square for an icon. A finger moves it, two fingers zoom it (never smaller than the square, up to six times), the page outside the square is veiled; Choose returns the square at `outputSize` pixels. `SquareImageCropper.downsampled(_:maxPixelSize:)` reads a big photo upright at 2048 px, `crop(_:square:scale:offset:outputSize:)` is the pure crop.
- `DesignKitIconPhotos.save` and `.isPhoto`: a host hook. When the app keeps pictures, `IconPicker` gets a Photo tab (the photo library, then `SquareImageCropper`, then `save`, which returns the icon that shows the square); a picture picked before opens on that tab. Without the hook nothing changes.
- `CardList(onOpen:)`: opens an item from a tap anywhere on its card or row, the `.cards` padding included.
- `RowConfiguration(isListRow:)` (default `false`; `.settings` sets it): a row of a system `List`, which draws a navigation row's chevron.
- Strings: `iconPicker.photoTab`, `iconPicker.photoHint`, `iconPicker.photoFailed`, `iconPicker.choosePhoto`, `imageCropper.title`, `imageCropper.cancel`, `imageCropper.choose`.

### Changed

- A chart with `followsScroll` reads the period under the ruler from the scroll's exact offset (`onScrollGeometryChange` on the chart's scroll view), and the selection follows once the scroll is idle (`onScrollPhaseChange`). The scroll position binding holds the category at the leading edge as the offset puts it. In 8.4.2, at rest Swift Charts reported the category before the edge, and a redraw re-applied that report, so the chart slid back a period after it stopped. The snap counts a period as the content over its categories, Swift Charts' own grid.
- A `UniversalRow` with `.navigation` or `.picker` in a card (`FormSection`, `CardList`) draws its chevron again, after its value, as documented since 7.0.0. 8.0.0 told a `List` row from a card's by `horizontalPadding == 0`, which `.standard` also has since then, so every card row lost its chevron and took the List's smaller value font (the owner's call, Tenra build 65). Only `.settings` rows leave the chevron to the List.
- The whole row or card takes the tap, not only its text and icons: `UniversalRow` rows with `.navigation`, `.picker` and `.action`, `.actionRow`, `.navigationRow`, `AmountRow`, `ProgressRingTile`, and every `.bounce` button. In `CardList(.cards)` the padding is inside the item's tap target while selecting and reordering, and while browsing with `onOpen`.

### Fixed

- The 8.4.2 settle on the snap's target (`ChartFollowState.settle`, `report`) is gone with the exact offset.

### Migration

Optional, to make whole cards open a `CardList(.cards)` item:

```swift
// Before: the card's padding took no taps
CardList(accounts, mode: mode, selection: $selection, onMove: move) { account in
    Button { open(account) } label: { AccountContent(account) }
}
// After
CardList(accounts, mode: mode, selection: $selection, onMove: move, onOpen: open) { account in
    AccountContent(account)
}
```

To offer pictures in `IconPicker`, set `DesignKitIconPhotos.save` (keep the square, return its `IconSource`) and `isPhoto`, and add the seven strings.

### Gallery and tooling

- A `SquareImageCropper` page in Media & Identity; the Gallery keeps the pictures picked in IconPicker's Photo tab for the session.
- Unit tests: `SquareImageCropperTests` (the crop), `ChartWindowPlaceTests` (the period under the ruler from an offset, with the numbers measured on the simulator).

## 8.4.2 - 2026-10-31

The scroll that follows a ruler after the owner's third check on a device: the period selected at rest is the one under the ruler.

### Fixed

- With `followsScroll`, the banner and the selected bar or ring showed the period before the one under the ruler once the scroll had rested. The snap leaves the window's leading edge exactly between two periods, and Swift Charts then reports the earlier one as the scroll position. The chart now takes the period from the snap's own target (and from the period a tap brings to the ruler), so the selection at rest is always the bar or point centred under the ruler, in bar and line charts alike. Measured on the simulator: the snap itself brings every bar to the centre of the ruler.

### Migration

Nothing to change.

## 8.4.1 - 2026-10-31

The scroll that follows a ruler after the owner's second check on a device: the selection is on the chart again.

### Changed

- With `followsScroll`, the period under the ruler is selected on the chart itself: the ring in its halo sits on the line's value, the bar is in full colour among the others stepped back, its axis label is semibold. The selection moves to the period under the ruler once the scroll has rested (450 ms, past the snap to a whole period), and scrolls with the chart meanwhile. In 8.4.0 the marks were drawn over the plot at the ruler, so they rode along with the ruler, off the line and off the bar while the chart moved. The ruler keeps the series' colour.

### Migration

Nothing to change.

### Gallery and tooling

- The snapshots of a bar chart that follows the scroll are recorded again (the bar under the ruler is the chart's own).
- The Gallery's `SelectionIndicator` badge names Tenra too: the merchants picked to combine (Tenra's #115).

## 8.4.0 - 2026-10-30

The trend charts after the owner's check of Tenra 1.8 on a device: the X axis no longer runs its labels into each other or writes anything under the empty periods after the current one, a chart that scrolls under a ruler shows the period under it selected as a finger does, and three fixes on the calendar, the orb and a hero on colour.

### Changed

- With `followsScroll` (the ruler option of `.chartDisplayOptions`), the period under the ruler looks selected, as under a finger: the ruler takes the series' colour (the accent for several series), a line gets the ring in its halo on each series' value, and the bar of one series of bars is in full colour among the others stepped back (and glows in dark mode). It is drawn over the plot, so the chart is still not redrawn while it scrolls; stacks and grouped bars keep every bar whole, and a picked stretch keeps the plain ruler.
- `OrbChart(labelStyle: .name)` writes a slice's name on up to two lines, centred, instead of cutting it on one.
- `HeroSparkline` inside `.heroBackground(_:)` writes the selected value in the text's colour, in dark mode and on the pale tint of light mode: the series' colour on a hero of the same colour could not be read.

### Fixed

- The X axis of `LineChart`, `BarChart` and `HeroSparkline` writes text only under the periods it chose, and never under an empty category: on a device a scrolling chart showed a label under every period, running into each other, and the empty months after the current one read "chart-padding-…".
- On a chart that does not scroll, the last label (aligned to end at its tick) no longer runs into the one before it: its neighbour now needs half a label more room.
- `HeroSparkline`'s projection arrow on the X axis is drawn only when it clears the last label.
- `CalendarHeatmap`: the ring of the selected day is no longer cut on the first and last columns and on the bottom row; the grid sits inside its Canvas with room for it.

### Migration

Nothing to change.

### Gallery and tooling

- The snapshots of `CalendarHeatmap` (the ring whole at the edge) and of a bar chart that follows the scroll (the bar under the ruler selected) are recorded again.
- The Gallery's `ChipPicker` badge names Tenra too: a merchant's points and an asset's subcategories are chips there.

## 8.3.1 - 2026-10-30

The Gallery after Tenra took 8.3.0, no change in an app.
[#93](https://github.com/DKLapps/DesignKit/pull/93)

### Gallery and tooling

- The Gallery's badges follow Tenra's move to 8.3.0 (Tenra#106): `CalendarHeatmap` and `MiniBars` are used by Tenra, on its "By day" insight.

## 8.3.0 - 2026-10-29

The trend charts after the owner's audit of `LineChart` and `BarChart` (UX, speed, look, motion). A chart opens on the current period, selected and in the middle of the window instead of against the screen's right edge; the banner above it always shows the selected period, names the series and gives the change from the period before; a period that is not over reads as such instead of as a drop. Then everything on the owner's list of what charts could add: forecasts, a year ago, average and limit lines, records, a picked stretch of periods, a selection that follows the scroll, stacked bars, a glow in dark mode, an entrance on new periods, and `CalendarHeatmap`. The person can turn the extras on and off in a menu by the zoom, kept for every chart of the app (`.chartDisplayOptions`), and `MiniBars` gives a feed card a row of bars. Under it, one frame for both charts that reads the data once, and fixes for a clipped peak, the axis labels and VoiceOver.
[#91](https://github.com/DKLapps/DesignKit/pull/91)

### Added

- `ChartPoint.chartIsPartial` (default `false`) and `ChartValuePoint(isPartial:)`: the period is not over yet. Its bar fades towards the top, the line's last stretch is dashed with no fill under it (as under a forecast), and the banner says "so far" (key `chart.partial`).
- `ChartSelectionBanner(title:note:entries:format:)`: a note after the title in the secondary colour, and `ChartSelectionBanner.Entry(label:)`: the series' name over its value.
- `ChartSelectionBannerSkeleton(values:)`, and `series:` on `LineChartSkeleton`, `BarChartSkeleton` and `ChartSwitcherSkeleton` for a chart of two series.
- `ChartSeries(better:)` and `ChartBetter` (`.higher`, `.lower`): which way a series is better. Its change in the banner reads green that way and red the other, and its best finished period is a record: a "Record" pill that sparkles as it appears.
- `ChartSeries(projected:)`: what an unfinished period is heading for. `BarChart` draws a pale bar up to it behind the bar so far, `LineChart` a dotted rise to a hollow ring, and the banner adds "Forecast" with the amount; the change from the period before is counted from the forecast.
- `ChartSeries(comparison:)`: the same period one cycle before, a year ago. `BarChart` draws it as a pale wider bar behind each bar, `LineChart` as a pale dashed line, and the banner adds "A year ago" (`comparisonLabel:` names it otherwise).
- `ChartSeries(rangeSummary:)` and `ChartRangeSummary` (`.total`, `.change`): what a stretch of periods sums up to. A long press and a drag on `LineChart` or `BarChart` pick the stretch; the banner shows its total and average (or, for a level such as a balance, its last value and where it started) and the change from the first period to the last, until the next tap.
- `ChartSeries.keyed(_:name:coloring:baseline:lineWidth:better:rangeSummary:projectedKey:comparisonKey:)` for `ChartValuePoint`.
- `ChartReferenceLine.average(of:label:color:)` and `.value(_:label:color:aboveColor:)`, and `referenceLines:` on `LineChart`, `BarChart` and `ChartSwitcher`: a dashed rule across the plot with its label in a pill at the plot's leading edge, over the older periods, fixed while the chart scrolls; pills of lines close together stack. Bars past a line with `aboveColor` take that colour (a limit).
- `marksExtremes:` on `LineChart`, `BarChart` and `ChartSwitcher`: dots on each series' highest and lowest finished period (success and destructive, the other way round for a series better lower).
- `followsScroll:` on `LineChart`, `BarChart` and `ChartSwitcher`: a ruler in the window's middle; the chart scrolls under it and the banner shows the period at the ruler, with a tick; a tap brings a period to the ruler. The window holds an odd number of periods and the scroll comes to rest on whole periods, so the ruler stands on a period's middle; only the banner is redrawn while the chart scrolls (no selection marks follow the finger), and a zoom keeps the period under the ruler.
- `selection:` on `LineChart` and `BarChart`: a binding to the selected period's `chartLabel`, to open on another period than the current one (the busiest weekday) or to read what the person picked; `nil` opens on the current period.
- `ChartDisplayOptions` (`.average`, `.records`, `.forecast`, `.comparison`, `.followsScroll`; `.standard` is the forecast and the comparison) and `.chartDisplayOptions(_:)`: the person's choice of extras for every trend chart below the modifier, a binding an app keeps in `@AppStorage`. Each `ChartSwitcher` under it shows a menu by its zoom (a glass button with `slider.horizontal.3`) that turns them on and off, offering a forecast and a comparison only when a series has them. The options stand in for the charts' `.average()` lines (an average per series when on, in the series' colour when there are several), `marksExtremes:` and `followsScroll:`; a limit or a goal line stays. Hidden forecasts and comparisons leave the Y axis too.
- `MiniBars(values:highlighted:color:labels:height:)` and `MiniBarsSkeleton(count:height:)`: a Canvas row of small bars for a card's 120×60 pt slot, one in colour (the tallest unless `highlighted:` names another) and the others muted, with optional labels under them (a weekday's initial): spending by weekday on an insight card.
- `BarChart(layout:)` and `BarChartLayout` (`.grouped`, `.stacked`), and `ChartSwitcher(barLayout:)`: stacked bars, the parts of each period's total (spending by category). The banner leads with the total; forecasts and comparisons are not drawn on stacks.
- `CalendarHeatmap(values:weeks:color:valueFormat:today:calendar:emptyTitle:emptyMessage:)` and `CalendarHeatmapSkeleton(weeks:)`: days as small squares, a week per column up to today, tinted in five steps by the quartiles of their values (spending by day). A tap picks a day; the banner above shows it, today until then.
- `ChartSelectionBanner.Entry(changePercent:better:details:isRecord:)` and `ChartSelectionBanner.Detail`: the change from the period before with its arrow, lines under the value ("Forecast", "A year ago", "Average", "From") and the record pill. The banner wraps its entries when they do not fit one line.
- Strings `chart.partial` ("so far"), `chart.style` ("Chart style"), `chart.zoomIn` ("Zoom in"), `chart.zoomOut` ("Zoom out"), `chart.forecast` ("Forecast"), `chart.yearAgo` ("A year ago"), `chart.average` ("Average"), `chart.from` ("From"), `chart.total` ("Total"), `chart.record` ("Record"), `chart.less` ("Less"), `chart.more` ("More"), `chart.options` ("Chart options"), `chart.option.average` ("Average line"), `chart.option.records` ("Highs and lows") and `chart.option.followsScroll` ("Scroll under a ruler"), each with an English default.

### Changed

- `LineChart`, `BarChart` and `ChartSwitcher` open on the current period: the last point that does not start after now (the last point when the points have no dates). It is selected, and when the series is longer than the window it sits in the middle, with empty periods after the last one. A series that fits the window is shown whole, as before.
- The banner above these charts is always there and shows the selected period, the current one until a tap picks another; a touch that lifts no longer clears it. With several series it names each over its value, so it is the chart's legend.
- `ChartSwitcher` keeps the selected period when the style changes and opens the other chart centred on it; only the first chart plays its entrance. A zoom centres the window on the selected period.
- `LineChart` draws a clean line: no dot on every value, round ends, a halo and a dot in a ring of the background on the selected period. With several series there is no fill under the lines (two fills over each other turned brown).
- `BarChart`: the selected period's bars are in full colour and the others at 40 % (a ruler through the bar before); a single series' bars take 60 % of their period's width; the bars rise from zero as the chart appears instead of being revealed from the left.
- The X axis of `LineChart`, `BarChart` and `HeroSparkline` labels its periods at a regular step that fits the widest label, counted from the current period, and always labels the selected period in semibold. Swift Charts used to drop every label that collided or reached the chart's edge, so some periods had no date under them at all, often the last one.
- `LineChart`'s selected point is larger: a 16 pt dot in a 3 pt ring of the background over a wider halo (12 pt and 2 pt before).
- The banner of `LineChart` and `BarChart` shows each value's change from the period before ("↗ +12.4%", in the secondary colour unless the series says which way is better). A change from a period at or below zero is not shown.
- In dark mode the lines of `LineChart`, the selected bars of `BarChart` and the selected point glow softly.
- New periods (a week to a month) play the chart's entrance again: the bars rise, the line is traced in; a zoom still fades to the new window.
- The Y axis of `LineChart`, `BarChart` and `HeroSparkline` shows about four values over a thin dashed grid. `ChartValueFormat.compactString` follows the person's language ("1,5 млн", "75 тыс." in Russian) and keeps a decimal (1 500 reads "1.5K", not "2K").
- The charts fade in without the 0.94 scale; the line is traced in 0.7 s (0.9 s before). New values under the same periods move the marks to them; new periods or a zoom fade to the new chart. The banner's numbers roll from one period to the next in every format.
- `HeroSparkline`'s banner slot is 64 pt at the default text size and grows with Dynamic Type (56 pt before, less than the banner, which overlapped the plot at large sizes).
- VoiceOver reads each period of these charts by its title with the value in the chart's format (the raw label and number before), once per value; their Audio Graph does the same.

### Fixed

- A chart kept its Y domain when its values changed under the same periods (a new expense this month, another series on the same points): the new peak was clipped. The charts' cache now covers the values and the series.
- `LineChart` with several series left a negative value without its halo when selected; only zero values are skipped now.
- `.chartDrawIn()` no longer keeps its mask once the chart is drawn, so a scrolling chart does not render through it on every frame.

### Migration

Nothing has to change. To show this month as not over, set `chartIsPartial` where an app conforms its points:

```swift
extension PeriodDataPoint: ChartPoint {
    nonisolated var chartIsPartial: Bool { periodEnd > .now }
}
```

The new features are each a parameter; Tenra's insight series could take, for example:

```swift
ChartSeries(id: "spending", name: …, coloring: .solid(AppColors.destructive), better: .lower,
            value: { $0.expenses }, projected: { $0.forecastExpenses }, comparison: { $0.expensesYearAgo })
ChartSeries(id: "wealth", …, rangeSummary: .change, value: { $0.cumulativeBalance ?? $0.netFlow })
ChartSwitcher(dataPoints: points, series: [.income, .spending], referenceLines: [.average()])
```

To let the person choose the extras once for every chart, keep the options in `@AppStorage` and hand them down; each `ChartSwitcher` then shows the menu:

```swift
@AppStorage("chartDisplayOptions") private var chartOptions = ChartDisplayOptions.standard

InsightsView()
    .chartDisplayOptions($chartOptions)
```

The keys `chart.partial`, `chart.style`, `chart.zoomIn`, `chart.zoomOut`, `chart.forecast`, `chart.yearAgo`, `chart.average`, `chart.from`, `chart.total`, `chart.record`, `chart.less`, `chart.more`, `chart.options`, `chart.option.average`, `chart.option.records` and `chart.option.followsScroll` go in the app's string tables for its other languages (docs/localization-keys.md); English is built in.

### Gallery and tooling

- The `LineChart`, `BarChart` and `ChartSwitcher` pages take up to 120 months and switches for this month in progress, its forecast, a year ago, an average line, a limit, records and a selection that follows the scroll; `BarChart` shows distance, income and spending, or spending by category in stacks; `ChartSelectionBanner` a note and its skeleton. `ChartSwitcher` shows its options menu (`.chartDisplayOptions`) or the switches. New `CalendarHeatmap` and `MiniBars` pages.
- Snapshots: `lineAndBarCharts` as one chart per snapshot (each has its banner, a glass card), `unfinishedPeriod`, `centredWindow`, `forecastAndYearAgo`, `referenceLinesAndRecords`, `stackedBars`, `calendarHeatmap`, `chartSelectionBanner.legend` and `.details`, `miniBars`, `displayOptions` (an average per series, records, the forecast and a year ago from the options; a chart with all of them off), `followsScroll`, `calendarHeatmapSkeleton`, `miniBarsSkeleton`; the chart skeletons show the banner's card.

## 8.2.0 - 2026-10-29

A card for something a person holds and what it is worth, made for Tenra's assets (a home, a car): the value, its change since it was bought and the values over time.
[#92](https://github.com/DKLapps/DesignKit/pull/92)

### Added

- `HoldingCard`: an icon, the name and a subtitle with an accessory on the right; the value large (`isLive:` rolls it up); its change as a `TrendBadge` pill with a caption; the values over time as a sparkline on the trailing edge, in the change's colour.
- `HoldingChange` (`HoldingCard.Change`): the change's direction, percent and caption.
- `HoldingCardSkeleton(showsSparkline:)`.

### Gallery and tooling

- Cards: Money has a `HoldingCard` page (a home that grew, a car that fell, an inheritance without a change; a status badge, live, hidden amounts, loading).
- Snapshot tests: `holdingCards` (grown in light, dark and at a large text size; fallen with a badge; without a change) and the skeleton in `cardSkeletons`.
- Gallery badges follow the apps' code again: `Tooltip` is used by neither app now, `OnboardingStepIndicator` by Tenra too.

## 8.1.0 - 2026-10-21

The rows made for a `List`, `ItemRow` and `ChecklistRow`, are rows of a glass section now: they pad themselves and start the divider under their text, so a section of them no longer depends on each app padding them by hand. Found in Tenra, where backups, Ten's memory and subcategories had their text on the dividers (Tenra#88), and in Dalada, where the checklist items' dividers ran under the circles.
[#90](https://github.com/DKLapps/DesignKit/pull/90)

### Added

- `ItemRow(verticalPadding:)` and `ItemRowSkeleton(verticalPadding:)`, `AppSpacing.md` by default.
- `ChecklistRow(verticalPadding:)` and `ChecklistRowSkeleton(verticalPadding:)`, `AppSpacing.sm` by default.
- `ItemRowStyle.symbolDividerInset`: where the text of a row with a `.symbol` starts, for a `Button` or `NavigationLink` around the row, which keeps the row's own inset to its label.

### Changed

- `ItemRow` pads itself 12 pt above and below and `ChecklistRow` 8 pt, as a `FormSection` or a `CardList(layout: .section)` puts its rows back to back; their skeletons pad the same. A row an app padded by hand has twice the padding until the app drops its own; one in a stack that spaces its rows, or in a `List`, takes `verticalPadding: 0`.
- In a glass section the divider under an `ItemRow` starts at its text, after a `.symbol` or a `.glyph`, and under a `ChecklistRow` after the circle, instead of at the card's padding.

### Migration

Drop the padding an app put on these rows in a section; pass 0 where the rows sit in a spaced stack or a `List`:

```swift
// Before
FormSection {
    ForEach(items) { item in
        ItemRow(item.name, meta: meta)
            .padding(.vertical, AppSpacing.md)
    }
}
VStack(spacing: AppSpacing.md) { ItemRow(chat.title, meta: meta) }

// After
FormSection {
    ForEach(items) { item in
        ItemRow(item.name, meta: meta)
    }
}
VStack(spacing: AppSpacing.md) { ItemRow(chat.title, meta: meta, verticalPadding: 0) }
```

An app's own inset constant for a linked `ItemRow` with a `.symbol` (Dalada's `ItemRowMetrics.symbolInset`) becomes `ItemRowStyle.standard.symbolDividerInset`.

### Gallery and tooling

- The `ItemRow` and `ChecklistRow` pages show two rows in a glass section, the divider between them, with a "Vertical padding" control; the Updates screen's rows (a `List`) and `LoadMoreFooter`'s example take `verticalPadding: 0`.
- Snapshots: `itemRows` in glass sections, `checklistRows` as items in a section and checklists in a card; `listCards.items` and the row skeletons show the padding.

## 8.0.1 - 2026-10-21

Gallery and tooling after 8.0.0 and both apps' move to it, no change in an app.
[#89](https://github.com/DKLapps/DesignKit/pull/89)

### Gallery and tooling

- A new snapshot reference is the picture two renders agree on, drawn a third time when the first two differ: written from one render, `CardList`'s section at large text was the rare one without the glass shading along its bottom edge, and the next run failed on it.
- The Gallery's badges follow the apps after their move to 8.0.0 (Tenra#84 to #87, Dalada#25 to #28): `CardList` and `Icon` are used by both apps, `SelectionIndicator` by Dalada only (Tenra's lists pick with `CardList`).

## 8.0.0 - 2026-10-21

A major release from the owner's review of the apps' screens: one look everywhere, as in Tenra's Finances and Insights. Every section is a Liquid Glass card on the page, with one divider, one row height and one title style, and the things a person keeps are a `CardList` with one set of actions. The probe on a device (builds 96 and 97: menus in a one-row glass section, dragging cards and rows to reorder, a list of 200) passed. `FormSection`'s `style:` and `SectionHeader`'s `.compact` are removed, both apps moving in the same step ([docs/migration-8.0.md](docs/migration-8.0.md)).
[#88](https://github.com/DKLapps/DesignKit/pull/88)

### Added

- `CardList(_:layout:mode:selection:onMove:card:)`: a list of items on Liquid Glass, a card per item (`.cards`), every item a row in one card (`.section`), or items that are cards already (`.stack`: a `PayoffProgressCard`, a `RecurringPaymentCard`). `CardListMode` `.browsing`, `.selecting` (a circle on every item) and `.reordering` (a handle; a long press lifts an item, moving it over another puts it there; VoiceOver moves it up or down). `CardListSkeleton(layout:count:)`.
- `.cardListToolbar(mode:selection:allIDs:canReorder:addLabel:onAdd:onDeleteSelected:)`: the same toolbar on every list: select, change the order, add; Done and Select All; "Delete N" under the list.
- `RowDivider(inset:)`: the one divider between two rows in a card, under the row's text. `.rowDividerInset(_:)`: where it starts under a custom row.
- `.fullWidthRow()`: a row of a `FormSection` that takes the card's whole width, for content that scrolls under the card's edges (a strip of photos); `ChipPicker` with an `inset` is one on its own.
- `RowAccessory.textField(_:placeholder:keyboard:)`: a short value typed in the row itself, right-aligned (a bank's name, a rate).

### Changed

- `FormSection` is a Liquid Glass card (Material before), pads its rows 16 pt at the sides and draws a `RowDivider` between them under each row's text, 16 pt short of the card's edge. What was `style: .glass` has the dividers too and no gap between rows.
- `RowConfiguration.standard` pads a row 16 pt above and below and not at the sides (12 and 16 before): a row is 56 pt, and its card pads it at the sides.
- `SectionHeader(.default)` keeps its title's case inside a `List`'s header, which capitalised it.
- The headers of `IconPicker`'s sections and of `.dsSearchSuggestions`' Recent and Suggestions are `.default`, bold in sentence case (the small grey uppercase `.compact` before).
- `NoticeCard` is its own padded glass card.

### Deprecated

- `ManagementMode` (`.normal`, `.selecting`, `.reordering` over a `List` in edit mode) → `CardListMode` with `CardList` and `.cardListToolbar`.

### Removed

- `FormSection.Style` and `FormSection(header:footer:style:content:)`: one look, `FormSection(header:footer:content:)`.
- `SectionHeader.Style.compact` (and `SectionHeaderSkeleton(style: .compact)`): `.default`, with `.screenPadding()` on a screen.

### Migration

- `FormSection(…, style: .card)` and `FormSection(…, style: .glass)` → `FormSection(…)`.
- Remove the `Divider()` between the rows of a `FormSection`: the section draws its own. A custom row with something before its text sets `.rowDividerInset(_:)`; so does a `PhotosPicker` around a `UniversalRow`.
- Drop a row's own side padding inside a `FormSection` (`.padding(.horizontal, AppSpacing.lg)`, `.padding(AppSpacing.md)` around a `SegmentedPicker` → `.padding(.vertical, AppSpacing.md)`): the card pads it. A group of `ChipPicker`s in a `VStack`, or a strip with `.contentMargins`, takes `.fullWidthRow()`.
- `SectionHeader(title, style: .compact)` → `SectionHeader(title)`.
- A `.standard` `UniversalRow` on a bare `cardStyle()` stack: pad the stack at the sides (`.padding(.horizontal, AppSpacing.lg)`), or make it a `FormSection`.
- A `List` of grouped settings rows → a `ScrollView` of `FormSection`s; a `List` of things with swipe actions and `.onMove` → `CardList` with `.cardListToolbar` (docs/migration-8.0.md).

```swift
// 7.x
FormSection(header: "Bank", style: .glass) {
    UniversalRow(config: .standard) { Text("Name") } trailing: {
        FormTextField(text: $bank, placeholder: "Bank name", style: .inline)
    }
    Divider().padding(.leading, AppSpacing.lg)
    UniversalRow("Rate", icon: "percent", accessory: .info("14%"))
}
Section(header: SectionHeader("Notifications", style: .compact)) { … }

// 8.0
FormSection(header: "Bank") {
    UniversalRow("Name", accessory: .textField($bank, placeholder: "Bank name"))
    UniversalRow("Rate", icon: "percent", accessory: .info("14%"))
}
FormSection(header: "Notifications") { … }
```

### Gallery and tooling

- `FormSection`'s page shows one to four rows (one: the menu probe); a `CardList` page with its layouts, modes and up to 200 items; `SectionHeader`'s page has three styles.
- `.formCardStyle()`'s page names no app: none uses a material card now.
- Snapshot tests for `CardList` (its layouts in every mode) and its skeleton; the Gallery's and the tests' sections lose their hand-drawn dividers, and the cards with two glass sections are one per snapshot.

## 7.1.0 - 2026-10-21

The owner's review of 7.0.0 in Tenra: `PackedCircleIcons` draws its symbols as before the icon
rule, and `CurrencyList` looks like every grouped list, white cards on the grey background.
[#87](https://github.com/DKLapps/DesignKit/pull/87)

### Added

- `AppColors.Background.baseAltCard`: a card or a list's section on `baseAlt`
  (`.secondarySystemGroupedBackground`), as a grouped `List`'s rows: white in light, a step
  lighter than `baseAlt` in dark, and in a sheet, where iOS raises both.

### Changed

- `CurrencyList` paints the grouped background (`baseAlt`) under its cards, and the cards are
  `baseAltCard`: white cards on grey, as every `List` of an app. They were grey
  (`Background.neutral1`) on the screen's white before. It stays a `ScrollView`, so it can still
  sit in a scroll view of its own.

### Fixed

- `PackedCircleIcons`' symbols keep their disc and their room at every diameter, as before
  7.0.0: under the icon rule a `.flat` circle under 44 pt lost its pale disc and its symbol
  filled the circle, a marble or a coin under 44 pt had its symbol from edge to edge, and one
  from 44 pt a grey plate over its colour. They are drawn outside the rule now (`PackedSymbol`),
  the owner's call; logos stay `Icon`s. The shelf's symbol is set in type again (an `Icon` drew
  it a quarter larger in 7.0.0).

### Gallery and tooling

- The Colors screen and the `surfaces` snapshot show `baseAltCard`; the `PackedCircleIcons`
  references are recorded again.

## 7.0.0 - 2026-10-20

A major release for the owner's review of the rows and the icons: one row for every form card and
settings list, `UniversalRow(_:icon:accessory:)`, in place of the twelve rows that each did one
thing (removed at once, as both apps move in the same step), and one rule for every icon, a glyph
under 44 pt and a tile on its plate from 44 pt. The last deprecated names go too.
[docs/migration-7.0.md](docs/migration-7.0.md).
[#86](https://github.com/DKLapps/DesignKit/pull/86)

### Added

- `UniversalRow(_:icon:iconColor:value:hint:role:titleColor:config:accessory:)`: the title, an SF
  Symbol in the accent (24 pt), what is set (`value`), a hint, and what the row carries
  (`accessory`); it pads itself for its `config` (`.standard` in a card, the default; `.settings`
  in a `List`; `.info` in a padded container). `UniversalRow(_:leadingIcon:…)` takes any icon (a
  logo, a coloured tile). Both inits are `nonisolated`, for a `PhotosPicker`'s label.
- `RowAccessory`: `.none`, `.info(_:)`, `.amount(_:currency:prefix:)`, `.toggle(_:)`,
  `.navigation { … }`, `.action(_:)`, `.checkmark(isSelected:action:)`, `.menu(_:options:)`,
  `.picker(_:options:)`, `.date(_:components:from:through:)`, `.stepper(_:in:step:format:)`,
  `.slider(_:in:step:valueText:)`, `.colors(_:palette:)`. `RowRole`: `.standard`, `.destructive`.
- A disabled `UniversalRow` (`.disabled(true)`) greys its title and icon.
- `UniversalRowSkeleton.slider(showsHint:config:)`, `.info(showsIcon:)`, `.colors(swatches:)`.
- `Icon(_:size:tint:scalesWithText:)`: a glyph of an SF Symbol, in the colour around it by default.
- `IconKind` (`.glyph`, `.tile`) and `IconStyle.kind`; `IconStyle.scalesWithText` and
  `scaling(_:)`; `IconStyle.glyph(_:tint:)`; `IconTint.inherit` (the colour around the icon; the
  string `iconStyle.tint.inherit`).
- `StatusIndicatorBadge(status:size:)` and `StatusIndicatorBadgeSkeleton(size:)`.

### Changed

- The icon rule. Under 44 pt an `Icon` is a glyph: the symbol at its size, no plate, no padding,
  growing with the text size. A 24 pt symbol drew 19.2 pt before, so the icons of form rows and of
  24 pt glyphs elsewhere are a quarter larger; a style's background under 44 pt (the grey plate of
  `Icon(source:size:)` and of a placeholder) is gone. From 44 pt an `Icon` is a tile: always a plate
  (the style's colour, else `Background.neutral1`) with 20 % padding to 63 pt and 25 % from 64 pt.
- `EmptyState`'s 80 pt symbol sits on a round neutral plate. `HeroSymbol` is drawn as a tile (the
  same disc and symbol).
- Every symbol of the components is an `Icon` on the size scale: a few move a little (`TotalsCard`'s
  arrow 12 pt, 9 pt before; `ThumbnailCard`'s placeholder 32 pt, 30 before; `ActivityTimeline`'s 12
  pt, 12.8 before). Symbols set in a text style (badges, banners, chips, labels) still grow with the
  text; symbols in controls of a fixed size (round buttons, keys, rings) still do not.
- Row icons are 24 pt in a card and in a `List` alike (settings rows had 20), so the titles of a
  card's rows line up. A date row's title is in DesignKit's type with the picker on the trailing
  edge (the system picker's own label before); a colour row's title is the row's (body), not a
  section header.
- `SectionHeader`'s symbols are Icons at the title's size (the trailing one a step smaller, as
  `.imageScale(.small)` drew it).

### Removed

- `ToggleSettingsRow`, `ActionSettingsRow`, `ActionRowLabel`, `NavigationSettingsRow`,
  `CheckmarkRow`, `MenuPickerRow`, `NavigationPickerRow` (and its `Style`), `DatePickerRow`,
  `StepperRow`, `SliderRow`, `ColorPickerRow`, `InfoRow`: `UniversalRow` with an accessory.
- `SliderRowSkeleton`, `InfoRowSkeleton`, `ColorPickerRowSkeleton`: `UniversalRowSkeleton.slider`,
  `.info`, `.colors`.
- `StatusIndicatorBadge(status:font:)` and `StatusIndicatorBadgeSkeleton(font:)`: `size:`.
- `PackedCircleIconsStyle.fan` (deprecated in 4.4.0, drawn as the shelf since): `.shelf`.

### Migration

- Every removed row becomes a `UniversalRow`; the table in docs/migration-7.0.md has each one. The
  new row's `config` defaults to `.standard` (a card); a row in a `List` passes `.settings`, as
  the old settings rows did by default.

```swift
// 6.1
ToggleSettingsRow(icon: "moon.fill", title: "Quiet hours", config: .standard, isOn: $quiet)
MenuPickerRow(icon: "repeat", title: "Repeat", selection: $period, options: periods)
ActionSettingsRow(icon: "trash", title: "Delete", isDestructive: true, config: .standard) { delete() }
NavigationSettingsRow(icon: "globe", title: "Language", value: "English") { LanguageScreen() }
InfoRow(icon: "calendar", label: "Next payment", value: "12 October")
// 7.0
UniversalRow("Quiet hours", icon: "moon.fill", accessory: .toggle($quiet))
UniversalRow("Repeat", icon: "repeat", accessory: .menu($period, options: periods))
UniversalRow("Delete", icon: "trash", role: .destructive, accessory: .action { delete() })
UniversalRow("Language", icon: "globe", value: "English", config: .settings, accessory: .navigation { LanguageScreen() })
UniversalRow("Next payment", icon: "calendar", config: .info, accessory: .info("12 October"))
```

- An app's own symbols go through `Icon` too: `Image(systemName: "checkmark").font(.system(size:
  16))` → `Icon("checkmark", size: AppIconSize.sm, scalesWithText: false)`, a symbol in a text
  style → `Icon(name, size:)` at the style's size. A system bar's, menu's, swipe action's, tab's or
  segment's symbol stays an `Image`.

### Gallery and tooling

- `UniversalRow`'s page: an "Accessory" control for every kind, the row in a card or a `List`, the
  value, hint, destructive role and the Disabled state. The pages of the twelve removed rows are
  gone.
- Snapshots `universalRowAccessories` (a card of rows) and `universalRowList`; the old rows' tests
  draw the same content with `UniversalRow`; most references re-recorded for the icon rule.

## 6.1.0 - 2026-10-20

The owner's review of Tenra's background settings on a device: `SliderRow` pads itself in a
`FormSection` card, as the other form rows do (the intensity slider touched the card's edges),
and the weighted `AuroraBackground` shows its colours bright and clean instead of pale and grey.
[#85](https://github.com/DKLapps/DesignKit/pull/85)

### Added

- `SliderRow(config:)` and `SliderRowSkeleton(config:)`: the row's padding preset, as
  `ToggleSettingsRow` and `ActionSettingsRow` have it. `.settings`, the default, keeps the row as
  it was (4 pt above and below, nothing at the sides, for a `List`); `.standard` in a
  `FormSection` card pads it 12 × 16, like the rows around it.

### Changed

- `SliderRow`'s symbol is DesignKit's row icon, in the accent at 24 pt as `StepperRow` and
  `MenuPickerRow` draw theirs, with the row's spacing before the title; it was the system
  `Label`'s glyph in the text's black. A row without a symbol (Dalada's radius) is unchanged.
- `AuroraBackground(_ spots:)` (Tenra's home background and its preview): each pool is denser,
  55 to 90 % of its colour at its centre (30 to 55 % before), and where pools meet their hues
  turn into each other in OKLab with their own chroma, so orange and blue meet through pink and
  violet, not a grey mauve. A pool keeps its own hue near its centre. The mesh is 9 × 9 points
  (5 × 5 before, whose cells showed once each pool kept its hue). The same intensity shows
  clearly more colour: Tenra's 35 % now looks about like its 100 % before, without the grey.

### Fixed

- `AuroraBackground(_ spots:)` read its colours in sRGB and drew them as linear light, which
  paled every colour (an orange came out peach).

### Migration

- A `SliderRow` in a `FormSection` card takes `config: .standard` in place of the app's own
  padding (the same 12 × 16): Dalada's privacy zone radius, Tenra's background intensity.

```swift
// 6.0
SliderRow("Radius", value: $radius, in: 100...2_000, step: 100, valueText: text)
    .padding(.horizontal, AppSpacing.lg)
    .padding(.vertical, AppSpacing.sm)
// 6.1
SliderRow("Radius", value: $radius, in: 100...2_000, step: 100, valueText: text, config: .standard)
```

- A `ToggleSettingsRow`, `ActionSettingsRow` or `CheckmarkRow` in a `FormSection` card takes
  `config: .standard` too; their default `.settings` is a `List` row's, with no side padding.

### Gallery and tooling

- The pages of `ToggleSettingsRow`, `ActionSettingsRow`, `SliderRow` and `CheckmarkRow` show the
  row in a card with `.standard` or in a `List` with `.settings` (the "In" control);
  `NavigationSettingsRow`, a `List` row, is shown in a `List`. They showed `.settings` rows in a
  card, with no side padding. `OptionCardPicker`'s gradient settings pad the slider.
- Snapshot `settingsCard`: a card of form rows with `.standard` (a photo picker's label, a
  switch, a slider, a destructive action). `auroraSpots` re-recorded for the new colours.

## 6.0.0 - 2026-10-20

`OptionCardPicker` is a carousel of large previews and nothing else (the owner's review of
Tenra's background screen). [docs/migration-6.0.md](docs/migration-6.0.md).
[#84](https://github.com/DKLapps/DesignKit/pull/84)

### Added

- `OptionCardPickerSkeleton()`: three previews in a phone's shape with a name under each, the
  side ones smaller and paler.

### Changed

- `OptionCardPicker`: each option is a 180 × 270 preview in a phone's shape with its name under
  it, in a carousel; the centred one is the choice (the accent outline and the accent name), the
  neighbours peek at the sides, smaller, paler and still. The row of small cards under one large
  preview is gone. The settings stay under the carousel.

### Removed

- `OptionCardPicker`'s `style:` parameter, `OptionCardPicker.Style` and `OptionCardPickerStyle`
  (`.list`, `.carousel`): the carousel is the only look.
- `OptionCard` and `OptionCardSkeleton`, the list's card; no app used them.
- `OptionCardCarouselSkeleton`, renamed `OptionCardPickerSkeleton`.

### Fixed

- `SnapCardPicker(style: .centered(width:))`: once the row is measured it puts the selection back
  in the middle. A first position taken before the row had its margins could be lost when the
  cards overflow the row, and the carousel opened on its first card (seen with 180 pt previews).

### Migration

- Drop `style: .carousel` from `OptionCardPicker`; a picker in `.list` becomes the carousel.
- `OptionCardCarouselSkeleton()` becomes `OptionCardPickerSkeleton()`.

```swift
// 5.5
OptionCardPicker(modes, selection: $mode, style: .carousel, title: { $0.name }) { preview($0) } settings: { settings($0) }
// 6.0
OptionCardPicker(modes, selection: $mode, title: { $0.name }) { preview($0) } settings: { settings($0) }
```

### Gallery and tooling

- Gallery: OptionCardPicker's page has no style control; its settings are DesignKit's form rows
  (a photo picker's `ActionRowLabel`, `ToggleSettingsRow`, `SliderRow`, a destructive
  `ActionSettingsRow`).
- Snapshots: `optionCardPicker` replaces `optionCards` and `optionCardCarousel`; the skeletons'
  `financeRowSkeletons` without the option card, and `optionCardPicker` for the new skeleton.
- docs/migration-6.0.md.

## 5.5.1 - 2026-10-20

Tenra's background screen after a look on a device: the carousel's chosen card loses its check.
[#83](https://github.com/DKLapps/DesignKit/pull/83)

### Changed

- `OptionCardPicker(style: .carousel)`: the chosen card in the row has no check on its artwork.
  The accent outline, the accent name and the large preview above say which option is chosen.
  `OptionCard` and `.list` keep their check.

### Gallery and tooling

- The Gallery's Selection page describes the carousel without the check.

## 5.5.0 - 2026-10-17

What Dalada asked for once it took its part of docs/adoption.md: a tooltip that can point at a
button in a corner and wraps a long message, and photos in a group of avatars.
[#82](https://github.com/DKLapps/DesignKit/pull/82)

### Added

- `Tooltip(arrowAlignment:)` (`TooltipArrowAlignment`: `.leading`, `.center`, `.trailing`): the
  tail by the bubble's leading or trailing corner, for a target by that edge of the screen. The
  bubble runs on to the side with room, and a centred overlay with `.tooltipAnchor` still puts
  the tail over the target's middle. `.center` is the default and draws as before.
- `AvatarGroup(_:maxVisible:size:accessibilityLabel:avatar:)`: each person drawn by the app's own
  avatar view, as `PersonRow` takes one, so the group shows their photos (the app loads them its
  way and shows the initials until then). The group cuts each to a circle of its size and rings
  it. `AvatarGroup(names:)` stays.

### Changed

- `.spotlight`: by the edge of the screen its message now sits 16 pt off it (a short one sat
  further in, centred in a 280 pt box) and its tail moves along the bubble to stay over the view it
  is about (it pointed at the bubble's middle, beside a button in a corner). Its message wraps
  at 280 pt, the width it was meant to have: a one-line message wider than that (a tour step of
  about 300 pt) now shows in two lines.

### Fixed

- `Tooltip` and `.spotlight`: a long message ran on in one line past the screen's edges (Dalada's
  map tour). A tooltip now grows to 280 pt and wraps its text there; `.spotlight`'s message wraps
  inside the screen's margins too. A value or a short hint stays on one line, as before.

### Migration

- A tooltip over a button by the screen's edge: give it the tail of that side.
- A group of people with photos: pass the app's avatar view.

```swift
Tooltip("Map layers", arrowEdge: .top, arrowAlignment: .trailing).tooltipAnchor(.bottom)

AvatarGroup(participants, size: 32) { person in
    PersonAvatar(name: person.displayName, path: person.avatarPath, size: 32)
}
```

### Gallery and tooling

- Gallery: Tooltip's page has a "Tail position" control that moves the target to that edge;
  `.spotlight`'s tour starts at a filter button in the corner; AvatarGroup's page shows photos
  (every other person, through the Gallery's photo loader).
- Snapshots: `tooltipArrowAlignments`, `tooltipWraps`, `spotlightCorner` (a long message by a corner) and
  `avatarGroupPhotos`.

## 5.4.0 - 2026-10-17

The soft scroll edge under the navigation bar and the tab bar, kept in an app built with Xcode 27.
[#81](https://github.com/DKLapps/DesignKit/pull/81)

### Added

- `.softScrollEdges()`: names the soft scroll edge effect, top and bottom, for the scroll views
  under it. Built with Xcode 27 the effect as it comes on iOS 27 is hard, an almost opaque plate
  with a line, under the navigation bar too, on every screen and sheet; this keeps what iOS 26
  draws. On iOS 26, and in an Xcode 26 build, it sets nothing. A scroll view that names its own
  style keeps it.

### Changed

- `EditSheetContainer`, `DateRangePickerSheet`, `ShareCardSheet`, `IconPicker`, `PhotoViewer`
  and the `.dateButtonsSafeArea` date sheet put `.softScrollEdges()` on their own
  `NavigationStack`. Built with Xcode 26 nothing changes, and the snapshots are the same.

### Migration

- Put `.softScrollEdges()` on each of the app's `NavigationStack`s, every sheet's and full screen
  cover's included: on the app's root it is reported not to reach a sheet's stack. A bar the
  owner chose hard keeps its `.scrollEdgeEffectStyle(.hard, for:)` on its scroll view.

```swift
NavigationStack {
    List { … }
}
.softScrollEdges()
```

### Gallery and tooling

- Gallery: the root `NavigationStack` puts `.softScrollEdges()` on, for the day CI builds it with
  Xcode 27.
- docs/gotchas.md: the hard edge under the navigation bar itself, and why an Xcode 26 build names
  nothing. docs/design-system.md: `.softScrollEdges()` on every `NavigationStack`; a control that
  switches the whole screen goes in a `safeAreaBar` under the navigation bar.

## 5.3.0 - 2026-10-16

Ten answers in light and works in light: a ring round the sphere and waves from its rim while it
talks, light that fills it as a long task goes, eyes that follow the phone's tilt, haptics with its
gestures, and a still picture of it for widgets and notifications.
[#79](https://github.com/DKLapps/DesignKit/pull/79)

### Added

- `ParticleCreature.Mood.working(progress:)`: the sphere fills with light from the bottom up as
  `progress` (0…1) grows, the line shining and rippling, the eyes on the rising light, the core
  brighter as it fills. For an import, a sync, any long piece of work.
- `.creatureFollowsTilt()`: when no finger is on it, the hero's eyes look to the side the phone
  dips to, and back to the middle when the phone rests in a new way; its glances go on on top.
  One motion manager for every creature, running only while one that follows is on screen and
  moving; off under Reduce Motion, nothing in the Simulator.
- `.creatureGesture(_:trigger:haptic:)` and `CreatureGesture.hapticCue`: `haptic: true` plays the
  gesture's haptic with it (a tap for a nod, a wave or a perk, a confirm for a hop, a warning for
  a shake or a flinch, a selection for a shrug or a point), under Reduce Motion too.
- `ParticleCreature.image(mood:style:accessory:side:colorScheme:scale:)`: the still frame of a mood
  as a `UIImage`, for a widget, a notification's attachment or a share image.

### Changed

- `ParticleCreature(mood: .answering)` keeps its sphere and face: it talks in phrases with open,
  friendly eyes while a third of the swarm flows in a tilted ring round the sphere and waves of
  light leave its rim (the owner's choice of two sketches, together). It poured into a bar chart
  with the face on the tallest bar before. The compact style talks (it showed happy before).

### Migration

- Nothing has to change. Tenra's assistant answers in the new shape on the bump. Its import or
  sync can show `.working(progress:)`, its chat can give Ten's gestures `haptic: true`, its home
  can let Ten's eyes follow the tilt.

```swift
ParticleCreature(mood: importer.isRunning ? .working(progress: importer.progress) : .happy)
    .creatureGesture(.hop, trigger: savedAt, haptic: true)
    .creatureFollowsTilt()
```

### Gallery and tooling

- Gallery: the `ParticleCreature` page has Working with a Work done slider, Follows tilt,
  Gesture haptic and Still image (the picture `ParticleCreature.image` gives).
- Snapshot tests: `particleCreature` draws working too; `particleCreatureWorkAndImage` the
  sphere at three amounts of work and the still picture; the answering references are
  re-recorded. `searchSuggestions` draws its "Clear" as `.dsSearchSuggestions` does, in the
  accent (it drew a plain button of its own). `dateRangePickerSheet` and `optionCardCarousel`
  (5.2.0) take the standard 360 pt width: wider, their window left the screen and the tests
  failed on `main`.

## 5.2.0 - 2026-10-16

The owner's review of the Gallery: messages that move, one calendar for a period, a filled tab icon
for Ten, options in a carousel under a preview, a `SelectionIndicator` in every choice list, and
Gallery badges that follow the apps' code.
[#78](https://github.com/DKLapps/DesignKit/pull/78)

### Added

- `.transition(.messageBubble(role))` (`MessageBubbleTransition`): a new message grows from its
  bottom trailing corner (the person's own, by the field) with a light spring, a reply comes into
  focus from its bottom leading corner; only a fade under Reduce Motion or
  `.designKitMotion(false)`. The history a chat opens with does not take it.
- `OptionCardPicker(style: .carousel)` (`OptionCardPickerStyle`), as Ten's wardrobe: the chosen
  option's artwork large on top in a phone's shape, the options in a centred row of cards under
  it, and under the row what the app sets for the chosen option (`settings:`, under the cards in
  `.list`). Skeleton: `OptionCardCarouselSkeleton`.
- `NoticeCardMetrics.leadingSize` (48 pt): the size of a notice's picture.
- `UniversalRowSkeleton.Trailing.selection`: the empty circle of a choice row.
- `CreatureGlyphMetrics.coreDiameter`.

### Changed

- `MessageBubble`: a message that fails to send shakes once, its failure line rises in under it,
  and the error haptic plays.
- `.borderBeam`: the comet has no ball of light at its head; the bright head of the line, the tail
  and the spill stay.
- `.heroBackground`: the hero takes the full width, its content centred, so the colour spans the
  screen however narrow the hero is (Tenra's insight details already framed it so).
- `PromptSheet` and `NotificationPermissionPrompt`: 48 pt above the symbol (24 pt before).
- `DateRangePickerSheet`: one calendar of DesignKit's own in place of the system's two, which showed
  neither the period nor which end was picked. On top the period and its length ("22 days") over a
  field for each end, the one the next tap sets outlined; on the calendar the ends are filled
  accent circles and the days between lie on a pale band. A tap sets From, the next one To; the
  arrows turn the month. Apply hands both ends at the start of their day.
- `CreatureGlyph` and `CreatureTabLabel`: a filled core with the eyes cut out, in a ring of twelve
  dots (the owner's variant B), so Ten's tab weighs as much as the bar's filled symbols.
- `NoticeCard`: the action sits in the text's column, where the text starts (under the picture
  before); `NoticeCardSkeleton`'s picture is 48 pt by default (32 pt before).
- `CheckmarkRow` and `CurrencyRow`: a `SelectionIndicator` on every row, the filled check on the
  picked one and an empty circle on the others (a bare checkmark on the picked one before);
  `UniversalRowSkeleton.checkmark` shows the circle.
- `SnapCardPicker(style: .fill)`: the selection follows the centre during a drag, as in
  `.centered` (it waited for the row to stop). `.centered` no longer clips its cards' outline and
  shadow at the top and bottom.
- Search suggestions (`.dsSearchSuggestions`, `SearchSuggestionRow`): a symbol sits in a 32 pt
  circle tile as in DesignKit's other rows, a suggestion's in a pale tint of its colour (the accent
  by default; a bare grey symbol before), a recent query's clock on grey; "Clear" is in the accent
  (the list's blue before).

### Fixed

- `StatusIndicatorBadge(status: .archived)` drew nothing: its symbol, `archive.circle.fill`, does
  not exist. It draws `archivebox.circle.fill`.
- `ParticleCreature(mood: .thinking)`: the small core inside the rings spun as a half circle (every
  particle of it turned by its own longitude, so all of them stood on one meridian). It turns as
  one ball.

### Migration

- Nothing has to change. Tenra's notice mascot (`AssistantView.headerMascot`, 32 pt) can take
  `NoticeCardMetrics.leadingSize`; its chat can give new messages `.transition(.messageBubble(_:))`;
  its home background picker can move to the carousel. docs/adoption.md lists components the apps
  do not use yet and where they could go.

```swift
// A new message
ForEach(messages) { message in
    MessageBubble(message.text, role: message.role)
        .transition(.messageBubble(message.role))
}
.animation(AppAnimation.bouncy, value: messages.count)

// The home background
OptionCardPicker(HomeBackground.allCases, selection: $background, style: .carousel,
                 title: { $0.name }) { background in
    BackgroundPreview(background)
} settings: { background in
    if background == .photo { PhotosPicker(selection: $photo) { Text("Choose a photo") } }
}
```

### Gallery and tooling

- CI: a `Gallery badges` job (`.github/scripts/gallery_badges.py`) compares every page's app badges
  with Tenra's and Dalada's code and fails when one is wrong; 53 pages' badges are corrected
  (`SkeletonReveal`, used by both apps, had none).
- Gallery: `MessageBubble` has Send and Clear (a conversation to watch the motion in);
  `OptionCardPicker` has a style control and settings; the `DateRangePickerSheet`, `NoticeCard`,
  `CheckmarkRow`, `CreatureGlyph` and `SnapCardPicker` pages describe their changes.
- Snapshot tests: `dateRangePickerSheet`, `optionCardCarousel` and the carousel's skeleton are new;
  `badges` draws every `StatusIndicatorBadge` status; the references of the changed components
  are re-recorded.
- docs/adoption.md: components no app uses yet and screens without `.skeletonReveal`, for the app
  sessions.

## 5.1.1 - 2026-10-16

`StreamingText` draws every character of its text in every script, punctuation included, with a
gap only where the text has a space.
[#77](https://github.com/DKLapps/DesignKit/pull/77)

### Fixed

- `StreamingText` split its text with the system's word finder and put a gap between the
  pieces: Japanese and Chinese, written without spaces, showed gaps inside a sentence
  ("コンビニ で 500 円 使っ た"), a Korean amount lost its counter word to a gap ("12,000 원"),
  and punctuation, quotes and emoji vanished in every language ("Сколько я потратил" without
  its "?"). A word is now what the text has between spaces, with its punctuation. A line in a
  script written without spaces (Japanese, Chinese, Thai, Lao, Khmer, Myanmar) is cut into its
  words, drawn with no gap between them, so it still wraps at the width it has; its 、。」！ stay
  with the word before them and an opening bracket with the word after it. A no-break space
  ("2 500") stays inside its word. Words still arrive one by one and keep their identities (a
  word the recogniser only adds a "?" to does not enter again), and a highlight tints every word
  it overlaps. Text with spaces and no punctuation is drawn as
  before (the `streamingText` snapshot is unchanged).

### Gallery and tooling

- Gallery: the `StreamingText` page takes a language (English, Russian, Japanese, Korean), each
  a phrase with punctuation and amounts.
- Snapshot tests: `streamingTextScripts`, a phrase with punctuation and a tinted amount in
  English, Russian, Japanese (on two lines) and Korean. Unit tests: every script's text drawn
  character for character, punctuation, Korean counter words, Japanese words and brackets,
  no-break spaces, and identities kept when a word only gains punctuation or joins its
  neighbour.

## 5.1.0 - 2026-10-16

The bars DesignKit draws over scrolling content name their scroll edge style, so building an app
with Xcode 27 keeps the soft edge it has now.
[#76](https://github.com/DKLapps/DesignKit/pull/76)

### Changed

- `.dateButtonsSafeArea`, `IconPicker` and `.heroScrollEdge()` set
  `.scrollEdgeEffectStyle(.soft, for:)` on their edge. Built with Xcode 26 nothing changes (soft
  is what iOS 26 draws as it comes, and the snapshots are the same); built with Xcode 27, where
  the style as it comes resolves to hard, a plate with a line, they keep the soft edge.

### Migration

- A `MessageComposer` in a `safeAreaBar`: name the soft edge on the scroll view, as the example
  now does. Each app's own bars over scrolling content too, before it moves to Xcode 27: soft
  where it is soft now, hard where the owner chose it (a bar over a chat).

```swift
List { … }
    .scrollEdgeEffectStyle(.soft, for: .bottom)
    .safeAreaBar(edge: .bottom) { MessageComposer(…) }
```

### Gallery and tooling

- Gallery: the chips over each section's pages name the soft edge too; the `MessageComposer`
  page says to name it.
- docs/design-system.md: every bar over scrolling content names its edge style.

## 5.0.0 - 2026-10-16

4.14.0's ports from Tenra folded into the components they repeated, the duplicates removed at
once (the owner's choice over deprecating them), and `EdgeBackdrop` removed: a bar over a chat
takes the system's hard scroll edge effect.
[#75](https://github.com/DKLapps/DesignKit/pull/75)

### Added

- `FormSection(header:footer:style: .glass)`: a Liquid Glass card that pads its rows by `lg` and
  spaces them by `sm`, for content that is not a form. It is `ListCard`, pixel for pixel.
- `SnapCardPicker(style: .centered(width:))`: cards of one width side by side, the centred one full
  size, the others smaller and paler, the selection following the centre as the row scrolls.
- `.selectionOutline(_:cornerRadius:)` and `AppSelection.outline` (2 pt): the accent outline of a
  chosen option, one look for `OptionCard`, `PickerCarousel` and `IconPicker`.
- `NavigationSettingsRow(icon:title:value:iconColor:destination:)`: what is set, before the
  chevron; the icon may be `nil`.

### Changed

- `OptionCard`: its outline is 2 pt (3 pt before).
- `PickerCarousel` runs on `SnapCardPicker(style: .centered(width:))`, its own row moved there as
  it was: it looks and behaves the same (`pickerCarousel` snapshots unchanged).
- `AmountEntrySheet`'s bar is `EditSheetContainer`'s: its close button is read as Cancel (Close
  before), and its save button plays the light haptic before the save's own.
- `NavigationPickerRow(style: .list)` is `NavigationSettingsRow(value:)`; it looks the same.
- `FormSection` leaves out an empty `header`.

### Removed

- `ListCard` and `ListCardSkeleton`: use `FormSection(header:style: .glass)`, with the rows'
  skeletons inside while they load.
- The `button.close` string (`AmountEntrySheet` uses `button.cancel` now).
- `EdgeBackdrop`, `.edgeBackdrop(_:color:)` and `EdgeBackdropMetrics`: a bar over a chat takes the
  system's hard scroll edge effect, `.scrollEdgeEffectStyle(.hard, for: .top)`, the owner's choice
  after comparing them on a device.

### Migration

- Tenra: its assistant's cards (`AssistantAttachmentCard`, `AssistantReplyView`). Dalada does not
  use `ListCard`. docs/migration-5.0.md has the details.
- Tenra's chat: the bar's content loses its `.edgeBackdrop(.top)`, and the thread's
  `.scrollEdgeEffectStyle(.soft, for: .top)` becomes `.hard`.

```swift
// Before
ListCard(title: "Payments") { rows }
thread
    .scrollEdgeEffectStyle(.soft, for: .top)
    .safeAreaBar(edge: .top) { ten.frame(maxWidth: .infinity).edgeBackdrop(.top) }
// After
FormSection(header: "Payments", style: .glass) { rows }
thread
    .scrollEdgeEffectStyle(.hard, for: .top)
    .safeAreaBar(edge: .top) { ten.frame(maxWidth: .infinity) }
```

### Gallery and tooling

- Gallery: `FormSection` has a style control (Card, Glass) and took the `ListCard` page;
  `SnapCardPicker` has a style control; `NavigationSettingsRow` has Value and Icon controls.
- Snapshot tests: `listCards` draws the glass `FormSection` against `ListCard`'s references, and
  `pickerCarousel` the carousel on `SnapCardPicker` against its 4.14.0 ones; `OptionCard`'s and
  the ported skeletons' references re-recorded; `EdgeBackdrop`'s are gone with it.
- Gallery: the `UniversalRow` page lists the rows built on it and what each is for; the
  `EdgeBackdrop` page is gone with the component.
- Snapshot tests: `GalleryPagesSnapshotTests` draws whole Gallery pages in a phone-sized window
  (`PickerCarousel`'s, a centred `SnapCardPicker`), and `scripts/snapshot-tests.sh` prints the
  crash report when the Gallery crashes in a run.
- docs/gotchas.md: what the comparison on a device taught about the system's scroll edge effect
  (a `safeAreaBar` in a scroll view inside another, a screen presented from inside a scroll view,
  iOS 27).
- CI: the Changelog job refuses dingbats and emoji, which TestFlight's What to Test refuses.
- docs/migration-5.0.md.

## 4.15.0 - 2026-10-15

`PackedCircleIcons` is larger and the shelf's app icons stand whole, after the owner's review on
a device. [#74](https://github.com/DKLapps/DesignKit/pull/74)

### Changed

- `PackedCircleIcons` and `PackedCircleIconsSkeleton` are 160 pt wide by default
  (`containerWidth`, 120 pt before), in every style. A width given as before is kept.
- `style: .shelf`: the tiles are whole and 48 pt (36 pt before); the box's lower edge no longer
  cuts them off as a pocket, and they no longer darken at the bottom. Four tiles fit the default
  160 pt: three items and a "+N" when there are more. The row is 61 pt tall (34 pt before).
- `style: .shelf`: offered less than its row, it shows fewer tiles (down to two) at its trailing
  edge, the tiles staying 48 pt.
- `FinanceCard`: the amount comes first. The title, the hero and the subtitle keep the width
  they need, and the trailing view takes the rest at the card's trailing edge, so a long amount
  beside a shelf stays whole (a 9-million amount with its decimals showed as "9.1M" on a 393 pt
  phone beside a 160 pt shelf) and the shelf shows three tiles there.
- `style: .shelf`: the tiles come up one after another from a little lower, growing and fading
  in, in place of rising out of the pocket. The light that runs across them is unchanged.
- `style: .orbit`: the coins are 48 pt in the default width (36 pt before).
- `style: .glossy` and `.flat`: the marbles keep their sizes (28 to 56 pt by amount) and have
  more room, so fewer shrink to fit.
- `PackedCircleIconsSkeleton(style: .shelf)`: four whole grey tiles.

### Migration

- Nothing to change: a `PackedCircleIcons` with no `containerWidth` takes the new size. To keep
  the old one, pass `containerWidth: 120` (two 48 pt tiles fit a shelf there).

### Gallery and tooling

- Gallery: the PackedCircleIcons page starts at 160 pt; choosing Shelf shows it in a card at
  160 pt, as on Tenra's home.
- Snapshot tests: the PackedCircleIcons references re-recorded; `packedShelfBesideLongAmount` (a
  9-million amount beside the shelf in a `FinanceCard`).

## 4.14.0 - 2026-10-15

The last generic views Tenra drew itself come to DesignKit (the owner's decision after Tenra's
design-system audit): a money entry sheet, a card of rows, a notice, the voice stop orb, a
carousel of options to try on, and `NavigationPickerRow` for a `List`; and a bar's backing over
scrolling content (`EdgeBackdrop`). Pixel-identical ports; the
models stay in Tenra as thin adapters.
[#72](https://github.com/DKLapps/DesignKit/pull/72)

### Added

- `AmountEntrySheet(title:icon:subtitle:currency:baseCurrency:currencies:suggestedAmount:notePlaceholder:onCustomizeCurrencies:onSave:)`:
  money put towards something, the hero of what it goes to, the amount on the calculator keypad,
  a note, the date buttons and Save; an amount typed in another currency converts to `currency`
  on save through `DesignKitCurrencyConverter.convertSync`. From Tenra's `MoneyEntrySheet`.
- `ListCard(title:content:)` and `ListCardSkeleton`: a card of rows under an optional
  `SectionHeader`. From Tenra's `AssistantCard`.
- `NoticeCard(title:message:actionTitle:actionSystemImage:action:hideLabel:onHide:leading:)` and
  `NoticeCardSkeleton`: a message the app writes to the person, a picture, a hide button and an
  action. From Tenra's `AssistantNoticeCard`.
- `VoiceOrbButton(level:systemImage:accessibilityLabel:action:)`: `VoiceWave`'s orb as the stop
  button while the voice records; only the resting circle (`VoiceOrbButton.restingDiameter`)
  takes the tap. From Tenra's `VoiceStopOrb`.
- `PickerCarousel(items:focused:chosen:title:condition:lockedLabel:pictureSize:picture:)`,
  `PickerCarouselSkeleton` and `PickerCarouselMetrics`: options side by side, the focused one in
  the middle, closed ones dim with a lock and what opens the focused one above; pictures drawn
  still. From Tenra's wardrobe for its assistant.
- `NavigationPickerRow(style:)` with `.form` (the default, as before) and `.list`: the row of a
  `List`, as iOS Settings draws it.
- `EdgeBackdrop(edge:color:)`, `.edgeBackdrop(_:color:)` and `EdgeBackdropMetrics`: the backing of
  a bar over scrolling content, a blur and a light wash of the page's colour, strongest at the
  screen's edge and fading out towards the content. For bars the system's scroll edge effect is
  too faint to carry (Tenra's chat, Ten over the thread).
- Strings: `button.close`, `common.hide`, `common.locked`, `currency.error.conversionFailed`,
  `moneyEntry.invalidAmount`, `moneyEntry.notePlaceholder` (all with English defaults).

### Migration

- Tenra: `MoneyEntrySheet`, `AssistantCard`, `AssistantNoticeCard`, `VoiceStopOrb`, the
  wardrobe's carousel and `VoiceLanguagePickerView` become adapters over the new components;
  nothing changes on screen.

```swift
// Before: Tenra's own list for a List row
NavigationLink { VoiceLanguagePickerView(selection: $language, options: options) } label: { … }
// After
NavigationPickerRow(icon: "waveform", title: title, selection: $language, options: options, style: .list)
```

### Gallery and tooling

- Gallery: pages for `AmountEntrySheet` (Sheets), `ListCard` (Content), `NoticeCard` (Status),
  `VoiceOrbButton` (Actions), `PickerCarousel` (Selection), `EdgeBackdrop` (Effects), and a
  style control on `NavigationPickerRow`'s page.
- Snapshot tests: `noticeCards`, `listCards`, `voiceOrbButton`, `pickerCarousel`,
  `navigationPickerRowList`, `portedViewSkeletons`, `edgeBackdrop`. `AmountEntrySheet` has none: its date
  buttons show today's date.

## 4.13.0 - 2026-10-15

`EmptyState` takes any picture in place of its icon, for a mascot in an app's empty lists.
[#73](https://github.com/DKLapps/DesignKit/pull/73)

### Added

- `EmptyState(title:description:actionTitle:action:artwork:)`: the standard empty state with a
  view of the app's own in place of the icon (a mascot, an illustration); the title, the
  description and the button stay as they are.

### Gallery and tooling

- Gallery: a "Mascot artwork" control on the EmptyState page.
- Snapshot test: `emptyStateArtwork` (light, dark).

## 4.12.0 - 2026-10-15

`ParticleCreature` wears accessories of light: the last step of the assistant as a character.
[#69](https://github.com/DKLapps/DesignKit/pull/69)

### Added

- `ParticleCreature(accessory:)` and `CreatureAccessory`: `.partyHat`, `.crown`, `.beanie`,
  `.taqiya`, `.headphones` on the head (moving with the sphere), `.glasses`, `.sunglasses`,
  `.sleepMask` on the eyes (following the gaze). Drawn in the creature's own light: a soft fill,
  an outline and dots of light that gather from the sphere when it is put on and scatter when it
  comes off. The compact style wears hats only. `CreatureAccessory.isOnHead`.

### Gallery and tooling

- Gallery: an accessory control on the creature's page.
- Snapshot test: `particleCreatureAccessories` (light, dark).

## 4.11.0 - 2026-10-15

`ParticleCreature` thinks pictures and lives on its own: the next step of the assistant as a
character. [#68](https://github.com/DKLapps/DesignKit/pull/68)

### Added

- `CreatureSpeech(symbol:label:emotion:placement:duration:id:action:)`: a picture the creature
  thinks, an SF Symbol drawn in dots of light that leave its head one after another and gather
  over it or beside it, then bob and twinkle. The mouth stays still and the eyes look at it;
  `label:` is what VoiceOver reads.
- `.creatureAmbience(_:)` and `CreatureAmbience(fidgets:dozesAfter:daydreams:)`: an idle hero
  looks round, stretches, rocks or bounces now and then (`fidgets`), dozes off after a quiet
  spell (`dozesAfter:`, sleepy, then asleep), waking at a touch, a line, a gesture or a new
  mood, and daydreams of the pictures it is given (`daydreams:`, about every 30 to 60 s).
  `.still` (the default) and `.lively`.

### Changed

- A thought (`emotion: .thought`) comes out of the upper side of the creature's head instead of
  its mouth, with three dots of light rising from there to the words.

### Gallery and tooling

- Gallery: the creature's page thinks a picture and has controls for fidgets and dozing.
- Snapshot tests: `particleCreaturePicture` (light, dark); `particleCreatureThought` recorded
  again with the dots.

## 4.10.0 - 2026-10-14

`ParticleCreature` speaks and gestures, the first step of the assistant as a character: words of
light that fly out of its mouth and move the way it feels, and one-shot gestures, among them a
hand of particles that waves or points. [#67](https://github.com/DKLapps/DesignKit/pull/67)

### Added

- `ParticleCreature(speech:)` with `CreatureSpeech(_:emotion:placement:maxWidth:duration:id:action:)`:
  a line over the creature (`.above`) or beside it (`.trailing`, `.leading`), with no bubble.
  Each letter flies out of the creature's mouth on an arc to its place while the mouth talks, in
  rounded bold type in the mood's colour (ink on a light page, glowing in the dark) with a soft
  halo of the page round it. `emotion:` `.automatic` (from the mood), `.calm`, `.joy` (hops and
  sparkles), `.thought` (slanted and swaying, the mouth still, the eyes on the words),
  `.whisper` (small, pale, glimmering), `.worry` (trembling), `.dizzy` (tilting) or `.sad`
  (sinking). The words go after 2 to 5 s (`.automatic`), after `.seconds(_)`, or stay
  (`.untilChanged`). `action:` makes them a button. Hero only.
- `.creatureGesture(_:trigger:)` and `CreatureGesture`: `.nod`, `.shake`, `.hop`, `.shrug`,
  `.flinch`, `.perk`, `.wave` and `.point(_:)`, played each time `trigger` changes. For a wave or
  a point about 32 particles leave the sphere and gather into a small hand beside it, then flow
  back. The compact style hops for a wave and perks for a point.
- `.creatureGestureFrame(_:progress:)`: a gesture held in the creature's still frame, for a
  poster, a preview or a snapshot.
- `CreatureSpeechMetrics.maxWidth` (240 pt), the widest a line is by default; `maxWidth:` narrows
  it where the creature has little room beside it.

### Gallery and tooling

- Gallery: the creature's page says a typed line above or beside it with any emotion and plays
  each gesture.
- Snapshot tests: `particleCreatureSpeech`, `particleCreatureThought` (light, dark, large text)
  and `particleCreatureFeelings` (light, dark) for the emotions, and `particleCreatureGestures`
  (six gestures held halfway).

## 4.9.1 - 2026-10-14

`ParticleCreature` gets a core: a soft ball of its colours at the centre of the swarm, so the
creature without its glass has a body on a white page.
[#66](https://github.com/DKLapps/DesignKit/pull/66)

### Changed

- `ParticleCreature` (the owner's idea): a soft ball of the mood's colours fills the sphere almost
  to its rim, with no edge, the far particles behind it and the near ones in front. On a light
  page it is the creature's body, colour at 0.55 at the centre; in the dark it adds light, fainter
  (0.3), so the glowing eyes over it keep their contrast. It breathes with the sphere, burns
  brighter while thinking, dims asleep and flares at a tap. `.compact` has it fainter, inside its
  sphere.

### Gallery and tooling

- Gallery: the creature's summary and notes describe the core.
- Snapshot references: the creature's still frames, in light and dark, re-recorded with the core.

## 4.9.0 - 2026-10-14

The message field reads over a busy screen: focused, `MessageComposer` fills almost opaque behind
the text. [#65](https://github.com/DKLapps/DesignKit/pull/65)

### Changed

- `MessageComposer`: while the field is focused, the glass fills with the raised surface colour
  (`AppColors.Background.elevation1`) at 94%, so the text no longer mixes with the content
  scrolling under it (Tenra's assistant, Dalada's comments). Unfocused it is clear glass, as
  before; the snapshots, all unfocused, do not change.

## 4.8.0 - 2026-10-14

The assistant moves into the tab bar and its field takes attachments and voice: a still glyph of
`ParticleCreature` for a tab item, and an attach slot and a microphone in `MessageComposer`.
[#63](https://github.com/DKLapps/DesignKit/pull/63)

### Added

- `CreatureGlyph`: the creature as a still, one-colour `Shape`, twelve dots in a ring and two
  capsule eyes, for a tab item and sizes under 24 pt; `CreatureGlyph.templateImage(size:)` gives
  it as a template `UIImage`; `CreatureGlyphMetrics` holds its proportions.
- `CreatureTabLabel(title:)`: a tab item with that glyph over a title.
- `MessageComposer(leading:)`: a button or a menu inside the glass before the text, and
  `MessageComposerAccessory(systemImage:)` as its label, an icon in a circle the size of the
  send button.
- `MessageComposer(onVoice:)`: an accent microphone in the send button's place while the text is
  blank; the send button comes back with the first character.
- String `composer.voice` ("Dictate"), VoiceOver on the microphone.

### Changed

- `MessageComposer` is generic over its leading slot (`MessageComposer<Leading>`). A composer
  without `leading:` is `MessageComposer<EmptyView>` and looks as before.

### Migration

- Nothing to change for a composer without the new parameters. Code that names the type
  (`let composer: MessageComposer`) writes `MessageComposer<EmptyView>`. An assistant's field:

```swift
MessageComposer(text: $draft, placeholder: placeholder, isSending: isWorking,
                leading: {
                    Menu { … } label: { MessageComposerAccessory(systemImage: "paperclip") }
                },
                onVoice: { showingVoice = true }) {
    send(draft)
}
```

### Gallery and tooling

- Gallery: a `CreatureGlyph` page in Media, a `CreatureTabLabel` page in Navigation, Attach and
  Voice controls on the `MessageComposer` page.
- Snapshot tests: `creatureGlyph`, and `MessageComposer`'s `accessories` and
  `accessoriesWithText`.

## 4.7.0 - 2026-10-14

From two references the owner shared: `PackedCircleIcons(style: .orbit)` becomes a carousel of
coins that a swipe spins, and `ParticleCreature` loses its glass, a sphere made of light.
[#64](https://github.com/DKLapps/DesignKit/pull/64)

### Changed

- `ParticleCreature` has no glass sphere: the swarm is the sphere, held together by a glow of
  its colour round it and a thin rim of light along its outline, brightest where the light falls
  and drifting round slowly, in both styles. The shadow (or the light) on the ground is soft all
  round; it had a hard top and bottom. In light mode the whole creature is drawn in ink (the
  swarm, its links, the rim, the face, a tear), the glow a faint haze; in dark mode it is light
  on the page.

- `PackedCircleIcons(style: .orbit)` is a carousel of coins instead of a marble in the middle
  with the rest on a tilted orbit. Coins of one size, the largest amount in front, stand on a
  ring seen from slightly above that turns once in 24 s; the far ones are smaller and out of
  focus, the front ones sharp with a soft shadow. A coin turns its face towards its side and
  shows its rim, and each is tilted a little and bobs on its own beat. A logo fills its coin, a
  symbol is white on a coin of its tint, "+N" is grey. A swipe across spins the ring with
  inertia and a tick as each coin passes the front, then it settles back to its pace. Under
  Reduce Motion it stands still and a swipe turns it without the coast. It reads from about
  240 pt wide. No app uses `.orbit`, so nothing changes in Tenra or Dalada.
- `PackedCircleIconsSkeleton(style: .orbit)` draws grey coins on the ring.

### Gallery and tooling

- The PackedCircleIcons page shows the carousel 300 pt wide with six coins when the orbit is
  chosen. Snapshot test `packedOrbitWide`; the orbit's references re-recorded.

## 4.6.1 - 2026-10-14

`ParticleCreature` on a light page: the glass stays dark and what lies around it is drawn in
deeper colours, so the creature reads on white as it does on black.
[#62](https://github.com/DKLapps/DesignKit/pull/62)

### Changed

- `ParticleCreature` follows the colour scheme. In light mode the glass stays dark and the swarm
  on it still glows, while what lies on the page is drawn in ink with normal blending, since
  light added to white is lost: the particles outside the glass (the bar chart, a burst) 30%
  deeper and more opaque, the z's, hearts, sparkles and "?" in deeper colours, the face once its
  glass has faded (the chart) deeper with a fainter glow, and a soft shadow under the sphere
  instead of a light. Dark mode and `.compact` look as before.

### Migration

- Nothing to change on a page. A creature on a dark surface in light mode takes
  `.environment(\.colorScheme, .dark)`:

```swift
ParticleCreature(mood: .idle)
    .background(Color.black)
    .environment(\.colorScheme, .dark)
```

### Gallery and tooling

- The Gallery page shows the creature on the light canvas in light mode; its snapshot test
  draws it on the page in both appearances (re-recorded).

## 4.6.0 - 2026-10-13

The pieces of a conversation with an assistant: a mascot made of light, message bubbles and
ready-made prompts. Tenra's AI assistant is the first user.

### Added

- `ParticleCreature(mood:style:level:isInteractive:)`: a character made of a swarm of particles
  in a dark glass sphere, with a desk-robot face: two glowing eyes drawn as solid shapes (a
  rounded lens with a top lid and a cheek, an arc, a chevron, a heart, a spiral) and a small
  mouth for some moods, morphing from one mood to the next. The swarm's moods are shapes:
  `.listening` ripples with the voice, `.thinking` is a small core inside three gyroscope rings,
  `.answering` pours into a bar chart, `.glyph("₸")` draws a sign in a ring like a coin,
  `.celebrating` bursts and gathers back; the face carries `.happy`, `.surprised`, `.love`,
  `.proud`, `.wink`, `.confused`, `.determined`, `.worried`, `.sad`, `.sleepy` and `.asleep`.
  `.hero` and `.compact` styles; interactive, the eyes follow the finger and a tap scatters the
  swarm. 30 fps, positions from the time, behind `AmbientMotionGate`. `ParticleCreatureSkeleton`.
- `MessageBubble(_:role:failure:onRetry:)`: the person's message in the accent on the trailing
  side, the other side's in grey on the leading side; a message not sent says why, with Retry
  (`common.retry`). `MessageBubbleSkeleton`.
- `SuggestionChips(_:systemImage:layout:inset:action:)`: prompts sent with a tap, in one
  scrolling row or wrapped. `SuggestionChipsSkeleton`.

### Changed

- `MetricCard` with an empty `subtitle` leaves the line out instead of keeping a blank line
  between the title and the value (an assistant's figure has a label and a value only).

### Gallery and tooling

- Gallery pages for the three, with every mood, style and state; snapshot tests of the
  creature's still frames, the bubbles, the chips and their skeletons.

## 4.5.1 - 2026-10-13

The hero on colour and the shelf after a look on a device: the gradient starts at the screen's
top edge and is pale with black text in light mode, a long amount stays inside the arc, and the
shelf's tiles are one size in every card.
[#61](https://github.com/DKLapps/DesignKit/pull/61)

### Changed

- `.heroBackground` in light mode is a pale tint of the colour (its shades at 30% over the page)
  with the hero pieces as on the page: `\.heroTone` stays `.onSurface` there, so `TrendBadge` and
  the hero charts draw marks in their colours, and `HeroSection`'s title, amount and subtitle are
  black (the amount and subtitle grey on the page), the subtitle semibold. Dark mode keeps the
  deep gradient with white pieces. The deep gradient read as brown in light mode.
- `ScoreGaugeCard(style: .hero)` on colour follows it: in light mode the score, grade, trend and
  subtitle are black, the capsules frosted white and the gauge as on the page (its colour, a grey
  track).
- `PackedCircleIcons(style: .shelf)`: the tiles are 36 pt in every shelf, whatever the count
  (they shrank as the count grew, so a card with six items drew tiny tiles beside one with
  three). As many as fit the width stand in the row, the largest amounts, closing up to 0.36
  over each other to fit one more (four in the default 120 pt); the rest go into the "+N" tile,
  and `maxVisible` still caps the row. The shelf is as wide as its row, so in a card's trailing
  slot it stands at the trailing edge. Its skeleton matches.

### Fixed

- `.heroBackground` with `.heroScrollEdge()` starts its gradient at the screen's top edge,
  behind the navigation bar and the status bar; it started at the bottom of the bar, with the
  mesh's top row carried up behind it.
- `ScoreGaugeCard(style: .hero)`: a long score ("1 200 000 ₸") ran onto the arc. It is offered
  only the width inside the arc at the height of its top and shrinks to fit; an amount stays
  whole (`FormattedAmountText(policy: .full)`), never abbreviated to "1.2M".

### Migration

- Nothing to change. A screen with `.heroBackground` gets the gradient from the top edge only
  with `.heroScrollEdge()` on its scroll view, as 4.5.0 already asked.

### Gallery and tooling

- Snapshot test `scoreGaugeHeroLongAmount`; the hero, hero background and shelf references
  re-recorded. The ScoreGaugeCard page's amount reaches 2 000 000 ₸, and the notes describe the
  light mode.

## 4.5.0 - 2026-10-13

The top of a detail screen on colour: `.heroBackground(color)` behind any hero, with its pieces in
white, the colour reaching the top of the screen. `ScoreGaugeCard` shows an amount.
[#59](https://github.com/DKLapps/DesignKit/pull/59)

### Added

- `.heroBackground(_ color:)`: the gradient `ScoreGaugeCard(style: .hero)` lies on, for any hero.
  Mesh light in shades of the colour, a tone deeper so white text reads on it, opaque behind the
  hero, up under the navigation bar and past the top of the screen, fading into the page over
  96 pt below it, where the cards that follow rise over it. It tells its content it is on colour.
- `HeroTone` and `EnvironmentValues.heroTone` (`.onSurface` by default, `.onColor` inside
  `.heroBackground`). On colour, `HeroSection`'s text is white with a semibold subtitle,
  `TrendBadge` is white in a translucent white capsule, and `HeroBarPair`, `HeroSparkline`,
  `HeroMilestoneGauge` and `HeroProportionBar` draw white marks on translucent white tracks and
  axes (the proportion bar's segments a step fainter after the largest).
- `HeroHalfGauge(tone:)` without a tone follows `heroTone`; `HeroHalfGauge.Tone` is `HeroTone`.
- `.heroScrollEdge()`: on the scroll view of a screen with a hero on colour, keeps the navigation
  bar's soft scroll edge off while the colour is under the bar and brings it back once the cards
  after the hero scroll under it.
- `ScoreGaugeCard(amount:currency:maxValue:norm:…)`: an amount in the app's format, hidden with
  the app's amounts, a long one shrinking to fit; `norm` is notched on the arc (an average, a
  budget).

### Changed

- `ScoreGaugeCard(style: .hero)`'s colour carries on past the top of the screen, so a pull down
  shows more colour, not the page. Under the navigation bar iOS 26's soft scroll edge faded it
  out: add `.heroScrollEdge()` to the screen's scroll view (Migration).
- `FinanceCard`'s trailing icons stand in the middle of the card's height, not at its top.

### Migration

- A screen with `ScoreGaugeCard(style: .hero)` or `.heroBackground`: `.heroScrollEdge()` on its
  scroll view.
- A detail screen's header on colour: the hero and its chart in `.heroBackground`, edge to edge,
  and the cards after it rising over the fade.

```swift
ScrollView {
    VStack(spacing: AppSpacing.xl) {
        VStack(spacing: AppSpacing.xl) {
            HeroSection(icon: nil, title: "Spending", showsIcon: false,
                        primaryAmount: 284_000, primaryCurrency: "KZT") { TrendBadge(…) }
            HeroBarPair(previous: 252_000, current: 284_000, color: color)
        }
        .padding(.bottom, AppSpacing.xxl)
        .heroBackground(color)
        DetailCard(…)
            .padding(.top, -AppSpacing.xxl)
    }
}
.heroScrollEdge()
```

### Gallery and tooling

- A `.heroBackground` page (Effects) with a Tone, a Hero chart and "Open as a screen".
- A Background control (Page or Colour) on the `HeroSection`, `TrendBadge`, `HeroSparkline`,
  `HeroProportionBar`, `HeroMilestoneGauge` and `HeroBarPair` pages. `HeroHalfGauge` on colour
  lies on the hero background. The `ScoreGaugeCard` page's Value control has Amount, and its
  screen uses `.heroScrollEdge()`.
- New snapshots `heroSectionOnColor`, `heroChartsOnColor` and `scoreGaugeHeroAmount`. Re-recorded:
  the hero gauge on colour (its colour above it) and the `FinanceCard` ones (icons centred).

## 4.4.0 - 2026-10-13

`PackedCircleIcons(style: .shelf)`: the items as app icons standing in a row in a pocket, every
one readable, with a light running across them. It replaces 3.3.0's fan of playing cards.
[#58](https://github.com/DKLapps/DesignKit/pull/58)

### Added

- `PackedCircleIcons(style: .shelf)`: square tiles of one size in a row, the largest amount on
  the left, each a little over the one before and turned a few degrees, cut off flat by the
  box's lower edge as if they stood in a pocket. A logo fills its tile, as an app icon does; a
  symbol is white on a tile of its tint; "+N" is a grey tile. The tiles rise out of the pocket
  one after another, and a light (`.shine`) runs across them a second later and then every
  4.5 s (not under Reduce Motion). The shelf is as tall as its row, up to the box's 100 pt; it
  reads best across a card's width. In a narrow box the tiles overlap more to stay 28 pt wide.
  `PackedCircleIconsSkeleton(style: .shelf)`.

### Changed

- `PackedCircleIcons(style: .fan)` draws the shelf: in the fan, the cards behind the top one
  barely showed. No app uses `.fan`.

### Deprecated

- `PackedCircleIconsStyle.fan` → `.shelf`.

### Migration

- `PackedCircleIcons(style: .fan)` → `PackedCircleIcons(style: .shelf)`.

### Gallery and tooling

- The `PackedCircleIcons` page offers Shelf in place of Fan, and its Width control reaches
  300 pt. The shelf's snapshots replace the fan's, with `packedShelfWide` added: four logos on a
  320 pt shelf.

## 4.3.0 - 2026-10-13

`ScoreGaugeCard` shows a rate as well as a score, and a change in the score's own units.
[#57](https://github.com/DKLapps/DesignKit/pull/57)

### Added

- `ScoreGaugeCard(value:fractionDigits:unit:maxScore:…)`: a number with a fraction, in the app's
  locale ("12,4"), and a unit set small after it, as "/100" is ("12.4%"). Below 0 the gauge stays
  empty and the number shows its sign; above `maxScore` the gauge is full. The `score: Int?` init
  is unchanged.
- `ScoreGaugeCard.Trend(direction:change:caption:)`: a change the app formats in the score's own
  units, "+5" points or "−1.6 pp", instead of a percent. `Trend.changeText` holds what the
  capsule shows.
- `ScoreGaugeCard(entranceDelay:)`: seconds before the gauge sweeps and the score appears, so a
  screen that opens with a zoom transition shows the entrance after it.

### Migration

- A rate shown by hand next to a gauge → the card or the hero with its unit:

```swift
ScoreGaugeCard(value: rate, unit: "%", maxScore: max(rate * 1.15, 40), zoneTicks: [10, 20],
               grade: band, color: severity.color, subtitle: "Target: 20% of income",
               decodesScore: true, style: .hero)
```

### Gallery and tooling

- The `ScoreGaugeCard` page has a Value control (a score or a rate); its trends are in points.

## 4.2.0 - 2026-10-13

A hero score at the top of a screen: a half gauge wider than the screen that runs out past both
edges, with a knob on the value, on a gradient of its colour.
[#56](https://github.com/DKLapps/DesignKit/pull/56)

### Added

- `HeroHalfGauge(style: .bleed)`: a circle wider than the view, only its top `span` degrees (130
  by default) visible, the arc cut by both edges. It takes the width it is offered (put it edge to
  edge, without `.screenPadding()`) and its height follows from that width. A knob (a white disc,
  the colour inside, a soft shadow) marks the value and rides the sweep; 0 and the maximum sit
  just inside the edges, so the knob shows whole. Zones and the norm are thin notches through the
  arc. `HeroHalfGaugeSkeleton(style:span:)`.
- `HeroHalfGauge(tone:)`: `.onSurface` (the default, as before) or `.onColor`, a white arc and a
  translucent white track for a coloured background.
- `ScoreGaugeCard(style: .hero)`: the top of a screen, not a card. The bleed gauge, the score in
  `AppTypography.display`, the grade and the trend in capsules under it, the subtitle below. With
  `tone: .onColor` (the default for the hero) it lies on a gradient of its colour, a tone deeper
  so white text reads on it, that reaches up under the navigation bar and fades into the page
  below the hero; `.onSurface` draws on the page.
  `ScoreGaugeCardSkeleton(style:)`.
- `ScoreGaugeCard(showsMaximum:)` adds "/100" after the score, and `trend:`
  (`ScoreGaugeCard.Trend(direction:changePercent:caption:)`) a capsule "↗ +17.0% than last month";
  both work in the card too.
- `AppTypography.display`: Inter 72 pt semibold, scaling with `.largeTitle`, for the one number a
  screen is about.

### Migration

- Nothing changes until an app opts in: `style: .card` and `tone: .onSurface` are the defaults.
- A score at the top of a screen → the hero, edge to edge; cards below may rise over the fading
  end of its gradient:

```swift
ScrollView {
    VStack(spacing: AppSpacing.lg) {
        ScoreGaugeCard(score: 84, zoneTicks: [40, 70], grade: "Excellent", color: AppColors.success,
                       subtitle: "Your financial health", style: .hero, showsMaximum: true,
                       trend: .init(direction: .up, changePercent: 17, caption: "than last month"))
        cards
            .screenPadding()
            .padding(.top, -AppSpacing.xxl)
    }
}
```

### Gallery and tooling

- The `HeroHalfGauge` page has Style, Tone and Span controls; the `ScoreGaugeCard` page has Style,
  Tone, "Shows /100" and Trend, and "Open as a screen" shows the hero under a navigation bar with
  cards over its gradient. Typography lists `display`.

## 4.1.0 - 2026-10-13

Benchmark round 3: three things the major design systems have and the apps built by hand.
[#54](https://github.com/DKLapps/DesignKit/pull/54)

### Added

- `RatingSummary(average:count:distribution:countLabel:animatesOnAppear:)` (Cards: Content): the
  average in large digits, its stars and the review count, beside a bar per star from the top
  down, in a glass card. `distribution` counts the reviews per star, one star first; `countLabel`
  is the app's own line, so its plurals stay in its strings. `RatingSummarySkeleton(maximum:)`.
- `LoadMoreFooter(state:rows:onLoad:placeholder:)` (Status & Feedback): the end of a list that
  loads in pages. `LoadMoreState.more` asks for the next page as soon as the footer shows,
  `.loading` shows placeholders (`SkeletonRow` by default, or the rows' own skeleton),
  `.failed(message:)` shows the reason or "Couldn't load more" with Retry, `.end` shows nothing.
- `.onReachEnd(of:in:threshold:perform:)`: asks for the next page a few rows before the end, for
  feeds of tall cards.
- `limit:` on `MessageComposer` and `FormTextField`: a count ("980/1000") from 80% of the limit,
  red over it. The composer stops sending over the limit; the field does not cut the text.
- Strings `rating.bar`, `loadMore.failed`, `textInput.characterCount`.

### Migration

- Dalada's `ReviewSummaryView` → `RatingSummary`, the same pixels.
- A hand-made spinner or an `onAppear` on the last row → `LoadMoreFooter`; a failed page now
  shows Retry instead of being dropped.
- A hand-made character count → `limit:`.

```swift
List {
    ForEach(reviews) { ReviewRow(review: $0) }
    LoadMoreFooter(state: hasMore ? .more : .end, onLoad: loadMore) {
        ReviewCardSkeleton()
    }
}

MessageComposer(text: $text, placeholder: "Add a comment…", limit: 1000) { send() }
FormTextField(text: $bio, placeholder: "About you", style: .multiline(min: 3, max: 6), limit: 300)
```

## 4.0.0 - 2026-10-12

A major release that removes the last deprecated name; nothing else changes and no component
looks different. [#53](https://github.com/DKLapps/DesignKit/pull/53),
[migration guide](https://github.com/DKLapps/DesignKit/blob/main/docs/migration-4.0.md)

### Removed

- `SectionHeader.Style.list`, deprecated since 3.2.0: it was an alias of `.compact`.

### Migration

- `SectionHeader(title, style: .list)` → `SectionHeader(title, style: .compact)`, the same pixels.
  In a `List` or `Form` header the system insets it; on a screen add `.screenPadding()`.
- No deprecated API is left. To check an app (no output: it builds on 4.0 unchanged):

```sh
grep -rn "style: .list" --include=*.swift . | grep SectionHeader
```

## 3.7.0 - 2026-10-12

Deep hues for what an app draws over a map or a photo.
[#52](https://github.com/DKLapps/DesignKit/pull/52)

### Added

- `AppColors.Palette` (DesignTokens): 13 deep hues, `blue`, `indigo`, `violet`, `purple`, `pink`,
  `red`, `orange`, `ochre`, `green`, `emerald`, `teal`, `cyan` and `slate`, each with `.color`,
  `.uiColor` (UIKit, MapKit, MapLibre, Core Graphics) and `.rgb`.
- The values are the same in light and dark: a marker image drawn once keeps its colour, where a
  system colour such as `.systemTeal` resolves to the theme that was on.
- White on every hue is at least 3:1, the WCAG minimum for a symbol; all but `orange` (3.6) reach
  4.5. For markers, route and track lines and zone fills; text, status and chrome stay
  `AppColors.Text`, `.Status` and the accent.

### Migration

- A marker or a line in a system colour → a `Palette` hue. Dalada maps its place types, layers
  and zones onto the palette in `MapColors`.

```swift
// Before: resolves to the theme at style load; a white symbol on it is 2.2:1
let fill = UIColor.systemGreen
// 3.7.0: fixed in both themes; a white symbol on it is 5.0:1
let fill = AppColors.Palette.green.uiColor
```

## 3.6.0 - 2026-10-12

Audit round 5: three things the apps still drew by hand.
[#51](https://github.com/DKLapps/DesignKit/pull/51)

### Added

- `ItemRow` + `MetaLine` (Rows: Data): a row for an item of the app's own. A symbol on a pale
  circle (`.symbol`) or a bare glyph (`.glyph`), the title with an optional `Badge`, a two-line
  description, lines of facts (`MetaLine` of `MetaItem`s, joined by "·" or set side by side) and
  a trailing accessory. `style: .standard` is Dalada's trips, places, articles and gear, `.large`
  is Tenra's backups and subcategories; `titleFont:` keeps a title in another font.
  `ItemRowSkeleton`.
- `PendingItemCard` (Status & Feedback): an item waiting in an upload queue. The title, a running
  time, "waiting" or "couldn't upload" with the reason, async Retry and Delete (Delete asks
  first; `discardConfirmation:` words the question), and the item's content in a slot.
  `PendingItemCardSkeleton`.
- `CurrencyRow(_:isSelected:isLocked:)` (Amounts & Currency): `CurrencyList`'s row, now public;
  `isLocked` greys the check of an account's own currency.
- Strings `pending.waiting`, `pending.failed`, `common.retry`, `pending.discard`,
  `pending.discard.confirm`.

### Changed

- At accessibility text sizes a `MetaLine` puts its facts one under another, without dots (the
  1.3.0 rule): the facts under Dalada's trips, places, articles and catches stack.
- The "·" in Dalada's trip and gear rows has a fixed 4 pt spacing instead of a space character.
- The pending report card's title is one line; Tenra's subcategory row takes taps across its
  whole width.

### Migration

- Dalada: trip, place, article and gear rows → `ItemRow(style: .standard)`; the queued trip and
  report cards → `PendingItemCard`.
- Tenra: backup and subcategory rows → `ItemRow(style: .large)`; the quick-access currency rows →
  `CurrencyRow`.

```swift
ItemRow(trip.title, detail: trip.note,
        meta: [MetaLine([.text(trip.dateText), .label(trip.distanceText, systemImage: "figure.walk")])],
        leading: .symbol("map")) {
    DisclosureChevron()
}
```

## 3.5.1 - 2026-10-12

A patch release. [#50](https://github.com/DKLapps/DesignKit/pull/50)

### Fixed

- A search suggestion's subtitle takes up to two lines: at the largest text size "Reservoir ·
  70 km" lost the distance behind an ellipsis. The default size is unchanged.

### Gallery and tooling

- The `formSection` snapshot shows a time instead of a date: the system's compact `DatePicker`
  labelled the same date differently from day to day on the same runner.

## 3.5.0 - 2026-10-12

Search with suggestions, in the system's own suggestion list; the search itself stays the
system's. [#49](https://github.com/DKLapps/DesignKit/pull/49),
[#48](https://github.com/DKLapps/DesignKit/pull/48)

### Added

- `.dsSearchSuggestions(text:recent:suggestions:isLoading:limit:onSearch:onSelect:)`, after
  `.searchable`. With an empty field: the recent queries under "Recent", with Clear; a swipe
  removes one. While typing: up to 3 recent queries and up to `limit` (5) of the app's
  `SearchSuggestion`s that contain the text, the typed part in bold. A tap fills the field,
  records the query and hides the list until the text changes; ↖ fills the field to keep typing;
  `isLoading` draws skeleton lines.
- `RecentSearches` (DesignSupport): newest first, no duplicates, 8 by default, `RawRepresentable`
  for `@AppStorage`. `SearchMatch`.
- `SearchSuggestion`, `SearchSuggestionRow` (`.recent`), `SearchSuggestionsContent`,
  `SearchSuggestionRowSkeleton`.
- Five `search.*` strings.

### Migration

- Add the modifier after `.searchable`; the app keeps its `RecentSearches`:

```swift
@AppStorage("history.recentSearches") private var recent = RecentSearches()

List { … }
    .searchable(text: $query)
    .dsSearchSuggestions(text: $query, recent: $recent,
                         suggestions: categories.map { SearchSuggestion($0.name, icon: .sfSymbol($0.symbol)) })
```

### Gallery and tooling

- The home screen counts the components of each section from its pages; a component page lists
  the values of its `style:` parameter ("4 styles: default · compact · large · card").
- docs/design-system.md describes the apps' screens as they are built today.

## 3.4.0 - 2026-10-10

Amounts in proportional figures, and the hero glow in shades of one colour, as Tenra's owner
asked. [#46](https://github.com/DKLapps/DesignKit/pull/46)

### Added

- `AuroraBackground.palette(around:spread:)`: `spread` defaults to 60, so `AuroraBackground` and
  `VoiceWave` are unchanged.

### Changed

- `AppTypography.numbers(_:)` returns the style as it is: from 1.8.0 to 3.3.0 it added tabular
  figures, and every amount read as a monospaced font. `FormattedAmountText`,
  `AmountDigitDisplay`, `TrendBadge` and the chart readouts change.
- Counters that must keep their width while they change (`StatTile`, `StepperRow`,
  `CalculationCard`, `AvatarGroup`) keep `.monospacedDigit()` themselves, unchanged.
- `.accentGlow(style: .aurora)` (Tenra's `heroAccentGlow`) draws one colour in several shades,
  where it took hues ±30° and ±60° from the tint: a red icon's glow no longer turns orange and
  purple.

### Migration

- A number of the app's own that changes in place and must keep its width (a timer, a counter) →
  `.monospacedDigit()` on it: `AppTypography.numbers` no longer does it.

## 3.3.0 - 2026-10-09

`PackedCircleIcons`: a softer gloss, and two new styles, a fan of cards and an orbit.
[#47](https://github.com/DKLapps/DesignKit/pull/47)

### Added

- `PackedCircleIcons(style: .fan)`: playing cards fanned along an arc, the largest amount in the
  middle, in front and highest, the rest by amount to either side, smaller down to 0.8. A symbol
  is white on a card of its tint with corner pips; a logo sits on a white card with pips in its
  main colour; "+N" is a grey card. The cards are dealt one after another, and every 4.5 s a light
  runs across them.
- `PackedCircleIcons(style: .orbit)`: the largest amount is a marble in the middle; the rest turn
  on a slanted orbit once in 28 s, smaller and darker on the far side, passing behind the middle
  one.
- Both keep the 120 × 100 box, the order by amount and the "+N", and stand still under Reduce
  Motion, while the system saves resources and under `.designKitMotion(false)`.
  `PackedCircleIconsSkeleton(containerWidth:style:)` draws each.

### Changed

- `.glossy` shines less: highlight 0.9 → 0.62, rim light 0.7 → 0.42, coloured shadow 0.5 → 0.38,
  light from below 0.4 → 0.3 (`MarbleGlossMetrics`). Tenra's home cards change.

## 3.2.0 - 2026-10-09

`SectionHeader` shows symbols in every style, and `.list` is folded into `.compact`.
[#45](https://github.com/DKLapps/DesignKit/pull/45)

### Added

- `SectionHeader(_:systemImage:trailingSystemImage:tint:style:)`: `trailingSystemImage` sits right
  after the title, in the tertiary grey: `chevron.forward` for a header that leads somewhere
  (wrap it in a `NavigationLink`), `info.circle` for one that explains. `tint` colours both
  symbols.
- `.compact` shows the action at the end of the line, which `.list` dropped.
- `SectionHeaderSkeleton(showsIcon:)`.

### Changed

- `systemImage` shows in `.default`, `.compact` and `.card` too, in the title's font: it showed in
  `.large` only, and the other styles dropped it without a word.
- `.compact` has no padding of its own, as `.list` had (no app used `.compact`).
- Both symbols are hidden from VoiceOver, `.large`'s too (VoiceOver read the symbol's name).

### Deprecated

- `SectionHeader.Style.list` → `.compact`, the same label (removed in 4.0.0).

### Migration

- `style: .list` → `style: .compact`, no visual change.
- A header that passed `systemImage:` to `.default`, `.compact` or `.card` now shows it: remove
  the argument to keep the screen as it was.
- A `.compact` header on a screen, outside a `List` or `Form` → add `.screenPadding()`.

## 3.1.0 - 2026-10-09

Photos load with a skeleton, and Dalada's last form helpers.
[#44](https://github.com/DKLapps/DesignKit/pull/44)

### Added

- `RemotePhoto(key:url:contentMode:placeholderKey:)` (Media): a photo loaded by its address. A
  grey skeleton with the shimmer while it loads (or the small version under the shimmer when the
  app has it), then the photo comes into focus; the photo symbol with no URL or after a failure.
  `RemotePhotoSkeleton`.
- `DesignKitPhotoLoader` host hook (DesignSupport): `loader(key, url)` and `cached(key)`, so the
  app keeps its own cache, signed links and network. Without a loader, `RemotePhoto` downloads
  the URL itself and keeps nothing.
- `ActionRowLabel(_:systemImage:tint:titleColor:config:)` (Rows): the look of an action row as
  the label of a control that is not a `Button` (`PhotosPicker`, `ShareLink`, `Link`). Its init is
  `nonisolated`, since `PhotosPicker` builds its label off the main actor.
- `ChipPicker(inset:)`: a chip row inside a `FormSection` card; the title and the first chip line
  up with the card's rows, and the chips still scroll edge to edge.
- `RowConfiguration` is `Sendable`.

### Migration

- Dalada: its `RemotePhoto` (a spinner) → DesignKit's over its `PhotoCache`; `PickerRowLabel` →
  `ActionRowLabel`; `FormChipRow` → `ChipPicker(inset:)`.

```swift
// App.init()
DesignKitPhotoLoader.loader = { key, url in await PhotoCache.shared.image(for: key, url: url) }
DesignKitPhotoLoader.cached = { key in PhotoCache.shared.cachedImage(for: key) }
```

### Gallery and tooling

- Snapshot recording rebases the bot's commit and retries the push; a recording whose build
  failed fails the job.

## 3.0.0 - 2026-10-08

A major release: every name 2.x deprecated is removed, a card's glass is drawn behind its
content, and form rows for Dalada. [#43](https://github.com/DKLapps/DesignKit/pull/43),
[migration guide](https://github.com/DKLapps/DesignKit/blob/main/docs/migration-3.0.md)

### Added

- `StepperRow(icon:title:value:in:step:format:)`: a whole number in a form, its value on one line.
- `NavigationPickerRow(icon:title:selection:options:)`: a choice from a long list; it pushes
  checkmark rows, searchable past 12 options.
- `FormTextField(style: .row)` and `.rowMultiline(min:max:)`: a field that fills a `FormSection`
  row.
- `DatePickerRow(minDate:)`.
- `EditSheetContainer(isSaving:)`: a spinner in place of Save, Cancel disabled while saving;
  `saveTitle:` names the checkmark for VoiceOver ("Publish", "Send").
- `ToggleSettingsRow`, `ActionSettingsRow` and `CheckmarkRow` take `config:` (`.standard` pads
  them for a `FormSection` card); `icon` is optional on the toggle and action rows.

### Changed

- `cardStyle()` draws its Liquid Glass behind the content instead of applying it to the content.
  The glass blended each overlapping layer of the content into the ones under it, so markers over
  arcs looked translucent and labels on pale capsules shifted colour. The card itself is
  unchanged; its content keeps its exact colours.
- A glass shape inside a card keeps its own rim and sheen: `HeroBarPair`'s "now" bar in a
  `MetricCard` was a flat fill.
- `TransactionRow` at accessibility text sizes: the amounts go under the text instead of
  squeezing the title ("Groceri / es").

### Removed

- The `…View` names of 2.0: `AvatarView`, `BadgeView`, `ConvertedAmountView`,
  `AmountPercentageView`, `DateButtonsView`, `SegmentedPickerView`, `EmptyCardView`,
  `EmptyStateView`, `IconView`, `NotificationPermissionView`, `PackedCircleIconsView`,
  `RatingView`, `SectionHeaderView`, `SkeletonView` and their skeletons.
- `BalanceRow`, `BreakdownRow`, `InsightEntityRow`, `ProgressRingRow` and their skeletons.
- `DateSectionHeaderView`, `SettingsSectionHeaderView`, `FormattedAmountView`,
  `LoadingButtonLabel`, `BulkDeleteButton`, `EntityActionButton`, `PermissionPrimerView`,
  `PromptSheet(height:)`.
- `GradientOrbsBackground`, `Orb`, `SiriGlow`, `SiriWave`, `SiriGlowView`,
  `SiriWaveRecordingView`.
- `.appButton`, `.primaryButton`, `.secondaryButton`, `AppButtonAppearance`, `AppButtonRole`,
  `AppButtonSize`, `AppIconSize.Tile.xs`, `CategoryColors.hexColor(for:opacity:)`.

### Migration

Each removed name was deprecated in 2.x with a fix-it naming its replacement; the migration guide
has the full table. Neither app used a removed name when 3.0.0 shipped, so the move was the pin.

- The `…View` names → the same name without `View` (`IconView` → `Icon`).
- `BalanceRow`, `ProgressRingRow`, `BreakdownRow`, `InsightEntityRow` → `AmountRow` (2.1.0).
- `.primaryButton()` / `.secondaryButton()` / `.appButton` → `.dsButton()` /
  `.dsButton(.secondary)`, or `DSButton`.
- `LoadingButtonLabel` → `DSButton(isLoading:)`; `BulkDeleteButton` →
  `DSButton(role: .destructive, shape: .capsule)`; `EntityActionButton` →
  `DSButton(iconPlacement: .top)`.
- `SettingsSectionHeaderView` → `SectionHeader(style: .compact)`; `DateSectionHeaderView` →
  `SectionHeader(style: .card)`; `FormattedAmountView` → `FormattedAmountText`.
- `PermissionPrimerView` → `PromptSheet(detent: nil, dismissesOnAnswer: false)`.
- `GradientOrbsBackground` → `AuroraBackground(_ spots:)`; the `Siri*` names → `EdgeGlow(level:)`.
- `AppIconSize.Tile.xs` → `AppIconSize.xxl`; `CategoryColors.hexColor(for:)` → `color(for:)`.

## 2.9.0 - 2026-10-08

The last generic views Tenra drew itself, glossy `PackedCircleIcons`, and solid gauge markers.
[#42](https://github.com/DKLapps/DesignKit/pull/42)

### Added

- `TransactionRow`: a money movement. A 44 pt icon (a category symbol or a merchant logo, with an
  optional badge), the category with its details and account or a transfer between two accounts,
  the amounts on the trailing edge (an equivalent at 70%, a transfer's two legs); `isPending` dims
  a future one, and the icon can be a zoom source.
- `SnapCardPicker`: full-width cards in a snapping row; the centred card is the selection.
- `OptionCard`, `OptionCardPicker`: an option as a picture, with a check and an accent outline
  when chosen.
- `StreamingText`: text arriving word by word with a blur-slide; a refined word keeps its
  identity, and `highlights` tint ranges.
- `DateRangePickerSheet`: From and To calendars that keep the range valid, with Cancel and Apply.
- `.cascadeIn(index:)`: cards that arrive together fade in and rise 12 pt, 80 ms apart.
- `PagerArrows`: a chevron on each side of a paged content, disabled at the ends.
- `.progressOverlay(isPresented:title:message:)`: the screen dims under a material panel with a
  spinner, a title and a message.
- `FlowLayout(alignment:)` centres or right-aligns each row.
- `PackedCircleIcons(style: .flat)` keeps the previous look.
- Strings `button.apply`, `pager.previous`, `pager.next`, `timeFilter.*`.

### Changed

- `PackedCircleIcons` are glossy marbles: a white symbol on a marble of its colour, or the logo as
  the marble's skin, a highlight, a rim light and shade over both, a shadow of its colour under
  each. The marbles burst out one after another, then sway by up to 2 pt (still under Reduce
  Motion). Tenra's home cards change.

### Fixed

- `ScoreGaugeCard`'s zone markers were translucent: the card's glass blended the gauge's layers.
  `HeroHalfGauge` draws into one layer, so its markers are solid and its arc is its exact colour.

### Migration

- Tenra keeps thin adapters: `TransactionCardView` → `TransactionRow`, `AccountSelectorView` and
  `CategoryCardSelectorView` → `SnapCardPicker`, `HomeBackgroundPicker` → `OptionCardPicker`,
  `AnimatedTranscriptionText` → `StreamingText`, the custom period → `DateRangePickerSheet`, the
  backup overlay → `.progressOverlay`.
- To keep the old circles: `PackedCircleIcons(…, style: .flat)`.

## 2.8.0 - 2026-10-08

Photos, share pictures, a live session bar, downloads and articles from Dalada.
[#41](https://github.com/DKLapps/DesignKit/pull/41)

### Added

- `PhotoTile`, `PhotoStrip`, `PhotoGrid` (`.rounded`, `.edgeToEdge`) and `PhotoCarousel`: photos
  as tiles, a sideways row, a grid and a paged 4:3 frame.
- `PhotoViewer`: photos full screen, paged, with an optional caption band and a menu per photo;
  pinch to zoom up to 4×, drag while zoomed, double-tap, VoiceOver zoom.
- `ShareCardFrame`, `ShareCardStat`, `ShareCard.Format` and `ShareCard.Style`: a picture for
  Stories or a post. `ShareCardSheet`: pick a format, see the picture, share it.
- `LiveSessionBar` and `.liveSessionAccessory`: a pulsing recording dot, the running time, a
  detail and a chevron, in the tab bar's accessory (iOS 26.1).
- `DownloadRow`: something to download for offline use, in five states: available, downloading,
  paused, downloaded, failed.
- `ArticleBody`: an article's headings, paragraphs, lists and notes, with inline Markdown.
- `ChipPicker(allTitle:)`: an "All" chip in front, selected while nothing is picked.
- `PersonRow(detail:style:)`: a third line, and `style: .card` for the person at the top of
  their profile.
- Strings `photo.*`, `share.*`, `common.close`, `download.*`.

### Changed

- `ShareCardSheet` shows the card's skeleton while it loads, where Dalada's sheet had a spinner.
- The recording dot stops pulsing under Reduce Motion and `.designKitMotion(false)`.

### Migration

- Dalada: `PhotoDraftThumbnail` → `PhotoTile`; `ReportPhotoStrip`, `PhotoDraftStrip` →
  `PhotoStrip`; `PostPhotoCarousel` → `PhotoCarousel`; `PlacePhotoViewer` → `PhotoViewer`;
  `ShareCardFormat`, `ShareCardStyle` → `ShareCard.Format`, `ShareCard.Style`; `TripMiniPlayer` →
  `LiveSessionBar`; `OfflineRegionRow` → `DownloadRow`; `ArticleBlockView` → `ArticleBody`;
  `ProfileHeader` → `PersonRow(style: .card)`.

## 2.7.0 - 2026-10-08

Cards that use the effects of 2.3.0 and 2.6.0, off by default.
[#40](https://github.com/DKLapps/DesignKit/pull/40)

### Added

- `BalanceCard(isLive:)`: the amount is a `LiveAmountText`; it rolls up from zero when the card
  first appears and flashes green or red when the balance changes.
- `ScoreGaugeCard(decodesScore:)`, `ScoreCard(decodesScore:)`: the score is a `ScrambleText` that
  decodes as the card appears and whenever it changes. Leave it off in a lazy feed, where
  scrolling back to the card plays it again.

## 2.6.0 - 2026-10-08

Four effects for surfaces and moments; nothing changes in an app until it uses one.
[#39](https://github.com/DKLapps/DesignKit/pull/39)

### Added

- `.holographic(strength:)`: a holographic foil; rainbow bands slide across the surface as the
  finger moves, with a sheen where the light falls. Pairs with `.interactiveTilt`.
- `.transition(.dissolve)`: the view breaks into dust as it is removed (a fade under Reduce
  Motion), for deleting something the person owned.
- `ScrambleText(_:)`: each character flickers through random ones of its kind and settles, left
  to right; the final text sets the width, and VoiceOver reads it.
- `.spotlightAnchor(_:)` and `.spotlight(_:message:onTap:)`: a coach mark that dims the screen
  except a cut-out round one view, with a `Tooltip` beside it.
- The shaders ship compiled, so apps need no Metal Toolchain.

## 2.5.0 - 2026-10-08

Still light for backgrounds, drawn without blur: a moving background makes every glass card on
the screen redraw each frame. [#38](https://github.com/DKLapps/DesignKit/pull/38)

### Added

- `AuroraBackground(_ spots:)`: weighted pools of colour (`AuroraBackground.Spot(color:weight:)`)
  in a still 5×5 mesh; when the data changes it flows to its new shape in 0.6 s.
- `AuroraBackground(colors:intensity:motion:grain:)`: `motion: .drift`, as before, or `.still`.
- `.accentGlow(_:edge:intensity:style:drifts:)`: `.aurora`, the new default, is a band of mesh
  light in the tint and its neighbours; `.soft` keeps the blurred circle.
- `.grain(_:)`: a fine still grain against banding in smooth gradients on a dark screen.

### Changed

- `.accentGlow` draws the aurora band instead of a blurred circle (Tenra's `heroAccentGlow` and
  `onboardingAccentGlow`).
- `AuroraBackground` carries a fine grain.

### Deprecated

- `GradientOrbsBackground` → `AuroraBackground(_ spots:)`; `Orb(color:weight:)` →
  `AuroraBackground.Spot(color:weight:)` (removed in 3.0.0).

### Migration

- The old blurred glow, if a screen needs it: `.accentGlow(tint, style: .soft)`.

```swift
// Before
GradientOrbsBackground(categories.map { Orb(color: $0.color, weight: $0.share) })
// 2.5.0
AuroraBackground(categories.map { AuroraBackground.Spot(color: $0.color, weight: $0.share) })
```

## 2.4.0 - 2026-10-07

The voice made visible. [#37](https://github.com/DKLapps/DesignKit/pull/37)

### Added

- `VoiceWave(level:phase:style:)`: `.ribbons`, four ribbons of aurora light that rise with each
  syllable, or `.orb`, a liquid sphere whose rim ripples; `.thinking` settles it while the words
  are understood.
- `EdgeGlow(level:)`: light along the screen's edges that widens, brightens and speeds up with
  the voice; one Metal pass, no blur.
- `.thinkingShimmer(isActive:)`: a band of aurora colour runs through text while the app works
  ("Listening…").
- `.borderBeam(beams:)`: `beams: 2` runs a second comet opposite the first.
- The level is the app's microphone RMS, 0…1: both views smooth it (fast up, slow down) and
  breathe on their own without one.

### Changed

- `.borderBeam`: the comet runs along the border itself, at one speed and length on every side
  and corner, with a bright head and a fading tail (Tenra's voice-input cards).
- `SiriWave()` draws `EdgeGlow`: one shader pass instead of a blurred mesh recomputed 30 times a
  second (Tenra's voice input).

### Deprecated

- `SiriGlow`, `SiriWave`, `SiriGlowView`, `SiriWaveRecordingView` → `EdgeGlow` (removed in 3.0.0).

### Migration

```swift
// Before
.overlay { if isRecording { SiriWave() } }
// 2.4.0: follows the voice when it has the microphone's level
.overlay { if isRecording { EdgeGlow(level: recorder.level) } }
```

## 2.3.1 - 2026-10-07

A patch release. [#36](https://github.com/DKLapps/DesignKit/pull/36)

### Fixed

- `ProgressRing(celebratesCompletion: true)` drew the budget palette, so a goal at 100% was red
  next to its checkmark. A goal ring is one green hue at any fill and past 100%; budget rings are
  unchanged.

## 2.3.0 - 2026-10-07

Motion round 2: data that moves, moments of completion, haptics paired with motion, depth, and
one Metal effect. [#35](https://github.com/DKLapps/DesignKit/pull/35)

### Added

- `GlassActionMenu`: a floating Liquid Glass button that flows open into its actions.
- `LiveAmountText` and its skeleton: the digits roll up from zero on first appearance; a change
  flashes green or red.
- `.chartDrawIn(delay:)`: the chart is revealed from its leading edge, once.
- `.completionMoment(isComplete:tint:in:)`: a glow of the shape flares and fades with the success
  haptic.
- `ProgressRing(celebratesCompletion:)`: a goal ring; at 100% a checkmark draws itself in.
- `SkeletonReveal` and `.skeletonReveal`: the skeleton fades out while the content comes into
  focus from a light blur.
- `HapticCue` (`.hapticCue`, `HapticManager.play`): haptics by meaning: tap, select, tick,
  confirm, warn, fail, celebrate.
- `.scrollHero(parallax:fades:)`: a detail screen's hero stretches on pull, drifts slower and
  fades as it scrolls away.
- `.ripple(trigger:at:)` and `.rippleOnTap()`: a ripple through the view itself, a Metal effect
  that ships compiled.

### Changed

- `LineChart`, `BarChart` and `HeroSparkline` draw in from the left.
- Completing a checklist or reaching a `TargetProgressCard` target makes its bar glow once, with
  the success haptic.
- `FinanceCard` reveals its amount from the skeleton with a blur.
- `.celebration` plays the celebration pattern: success, then two rising taps.
- `SegmentedPicker` ticks as its segment moves; `SliderRow` ticks on every step, or at either end
  of a smooth slider.
- `HeroSymbol` and `EmptyState`'s icon are drawn in an SF Symbols 7 gradient of their tint.
- In `OnboardingPager` the hero symbol lags behind its page as it swipes.
- Under Reduce Motion the movement goes and the haptics stay.

## 2.2.0 - 2026-10-07

Motion and effects, rich but light; the rules are in
[docs/motion.md](https://github.com/DKLapps/DesignKit/blob/main/docs/motion.md).
[#34](https://github.com/DKLapps/DesignKit/pull/34)

### Added

- Springs by purpose: `AppAnimation.snappy` (an answer to a touch), `.smooth` (content moving),
  `.bouncy` (a confirmation) and `.expressive` (a moment that matters).
  `AppAnimation.motion(_:reduceMotion:)` returns `nil` when motion is off.
- `MotionBudget`: feedback 0.25 s, entrance 0.35 s, celebration 1.4 s, stagger 0.04 s per item
  and 0.3 s in total.
- `.designKitMotion(false)` stills all of DesignKit's motion below a view.
- SF Symbols in motion: `.drawOnAppear()`, `.symbolCue(_:trigger:)`, `.symbolCueOnAppear`,
  `.symbolPulse(_:isActive:)`, `.symbolMagicReplace()`.
- Transitions that know Reduce Motion: `.popIn`, `.riseIn`, `.textReveal` and
  `.textRevealOnAppear()`.
- Effects: `.celebration(trigger:)`, `.sparkleBurst(trigger:)`, `.shine(trigger:in:)`,
  `.attentionPulse(trigger:in:)`, `AuroraBackground`, `.interactiveTilt(in:)`, `.scrollReveal()`,
  `TypingIndicator` (string `typing.indicator`).

### Changed

- Symbols draw on in `HeroSymbol` (`PromptSheet`, onboarding), `EmptyState`, `StepTracker`'s done
  steps and a complete checklist.
- `DSButton`'s symbol bounces on every press; `MessageBanner` bounces on success and wiggles on an
  error or a warning; `EmptyState(.error)` wiggles.
- `AmountVisibilityToggle`, `SelectionIndicator` and `ReactionButton` change their symbol with
  Magic Replace; `TrendBadge`'s arrow replaces; `ReactionButton` sparkles.
- Still pictures don't change.

## 2.1.0 - 2026-10-07

`AmountRow` merges the four amount rows, and limit rows line up.
[#33](https://github.com/DKLapps/DesignKit/pull/33)

### Added

- `AmountRow`: one row with an icon, a name and money. `style: .list` (a `List` row, the name in
  `h4`, the value under it) or `.info` (`UniversalRow(.info)`, the value on the trailing edge,
  stacked at accessibility sizes); `leading:` `.icon`, `.tinted` or `.none`; `value:` `.amount`,
  `.share` or `.limit`; `detail:`, `accessory:` (`.chevron`, `.systemImage`) and `subtitle:` (text
  or a view). `AmountRowSkeleton(style:showsRing:showsDetail:)`.
- `CategoryColors.color(for:opacity:)`.

### Changed

- A `.limit` row keeps the ring's room (52 pt) around its icon with or without a limit: a
  category without a budget sat 8 pt to the left in a list of both.

### Deprecated

- `BalanceRow`, `ProgressRingRow`, `BreakdownRow`, `InsightEntityRow` and their skeletons →
  `AmountRow` (removed in 3.0.0).
- `CategoryColors.hexColor(for:opacity:)` → `color(for:opacity:)`: it returns a colour.

### Migration

```swift
// BalanceRow(iconSource: icon, title: name, amount: balance, currency: code, detail: detail)
AmountRow(name, leading: .icon(icon), value: .amount(balance, color: AppColors.Text.secondary),
          currency: code, style: .list, detail: detail)

// ProgressRingRow(iconSource: icon, color: tint, title: name, progress: progress, currency: code)
AmountRow(name, leading: .tinted(icon, tint), value: .limit(progress), currency: code, style: .list)

// BreakdownRow(iconSource: icon, color: tint, title: name, subtitle: s, amount: a, currency: code,
//              percentage: p, showsChevron: true)
AmountRow(name, subtitle: s, subtitleLineLimit: 1, leading: .tinted(icon, tint),
          value: .share(a, percentage: p), currency: code, accessory: .chevron)

// InsightEntityRow(iconSource: icon, title: name, subtitle: s, amount: a, currency: code,
//                  amountColor: c, amountCaption: caption)
AmountRow(name, subtitle: s, leading: .icon(icon), value: .amount(a, color: c, caption: caption),
          currency: code)
```

## 2.0.0 - 2026-10-07

A major release: one component per thing, names without `View`, and the fixes from the owner's
review. [#32](https://github.com/DKLapps/DesignKit/pull/32),
[migration guide](https://github.com/DKLapps/DesignKit/blob/main/docs/migration-2.0.md)

### Added

- `DSButton`: a title with an icon `.leading`, `.trailing`, `.top` (a tile) or `.only`;
  appearance, role and size; shape `.automatic`, `.capsule` or `.roundedRectangle`; `fullWidth`;
  `isLoading` (a spinner in the same width, taps blocked); haptics. `.dsButton(_:role:size:disabled:)`
  styles a hand-built label.
- `Tooltip` and `.tooltipAnchor(_:gap:)`: an opaque bubble with a tail.
- `SectionHeader` styles `.list` and `.card`.
- `PromptSheet`: an async `onPrimary` with a loading state, `detent`, `dismissesOnAnswer`.
- `AppIconSize.xxl` is a 40 pt glyph.

### Changed

- `PromptSheet` and the permission primers: a 104 pt symbol disc, an `h2` title, a `body` message,
  `DSButton`s and a `.medium` sheet (Tenra's rating survey was 340 pt with a 44 pt symbol).
- `SegmentedPicker`: no interactive glass over the system control, so a quick tap moves the
  selection.
- `AvatarGroup`: an opaque disc under each avatar; the one behind no longer shows through.
- `PackedCircleIcons`: a symbol on a pale disc of its tint, where it was grey.
- `HeroBarPair`: the tapped amount is in an opaque `Tooltip` touching the bar, where it was a pale
  pill 30 pt above it.

### Deprecated

- Names without `View`: `SectionHeaderView` → `SectionHeader`, `EmptyStateView` → `EmptyState`,
  `EmptyCardView` → `EmptyCard`, `AvatarView` → `Avatar`, `BadgeView` → `Badge`, `RatingView` →
  `Rating`, `SegmentedPickerView` → `SegmentedPicker`, `SkeletonView` → `Skeleton`, `IconView` →
  `Icon`, `PackedCircleIconsView` → `PackedCircleIcons`, `DateButtonsView` → `DateButtons`,
  `ConvertedAmountView` → `ConvertedAmount`, `AmountPercentageView` → `AmountPercentage`,
  `NotificationPermissionView` → `NotificationPermissionPrompt`, `SiriGlowView` → `SiriGlow`,
  `SiriWaveRecordingView` → `SiriWave`, and their skeletons.
- `.appButton` → `.dsButton`; `.primaryButton()` → `.dsButton()`; `.secondaryButton()` →
  `.dsButton(.secondary)`.
- `LoadingButtonLabel`, `BulkDeleteButton`, `EntityActionButton` → `DSButton`.
- `SettingsSectionHeaderView` → `SectionHeader(style: .list)`; `DateSectionHeaderView` →
  `SectionHeader(style: .card)`.
- `FormattedAmountView` → `FormattedAmountText`.
- `PermissionPrimerView` → `PromptSheet(detent: nil, dismissesOnAnswer: false)`;
  `PromptSheet(height:)` → `detent:`.
- `AppIconSize.Tile.xs` → `AppIconSize.xxl`.

### Removed

- `AppIconSize.avatar`, `categoryIcon`, `mega`, `budgetRing`, `ultra`, and the 1.x `xxl` (44) and
  `xxxl` (48), deprecated since 1.13.0.
- `BrandLogoView` → `Icon(source: .brandService(name))`.

### Migration

The guide has a `sed` for the renames and a table for each family. The usual cases:

```swift
// Before
Button { save() } label: { Text("Save").frame(maxWidth: .infinity) }.primaryButton()
// 2.0
DSButton("Save", fullWidth: true) { save() }

// Before
Button { save() } label: { LoadingButtonLabel("Save", systemImage: "checkmark", isLoading: isSaving) }
    .primaryButton(disabled: isSaving)
// 2.0
DSButton("Save", systemImage: "checkmark", isLoading: isSaving) { save() }

// Before
EntityActionButton(title: "Delete", systemImage: "trash", role: .destructive) { delete() }
// 2.0: the same pixels
DSButton("Delete", systemImage: "trash", iconPlacement: .top, role: .destructive) { delete() }

// Before
DateSectionHeaderView(dateKey: day)
// 2.0
SectionHeader(day, style: .card)
```

## 1.15.0 - 2026-10-07

An action at the end of a section header, `SliderRow`, and the components on the semantic
colours. [#31](https://github.com/DKLapps/DesignKit/pull/31)

### Added

- `SectionHeaderView(_:systemImage:style:trailing:)`: an action at the end of the line ("All" as
  a `NavigationLink`, a button, a spinner), in `bodySmall`, inside the style's padding.
  `SectionHeaderViewSkeleton(style:showsTrailing:)`.
- `SliderRow`: a title with an optional symbol, the value on the trailing edge, the slider and an
  optional hint; the app formats the value. `SliderRowSkeleton(showsHint:)`.

### Changed

- The components use the semantic colour groups (`AppColors.Background.base`, `.Text.primary`, …)
  instead of the flat names: the same values, no visual change.

### Migration

- Dalada's hand-made header lines → the `trailing:` slot; Tenra's `OpacitySliderRow` → an adapter
  over `SliderRow`.

```swift
SectionHeaderView("Trips") {   // SectionHeader since 2.0
    NavigationLink("All") { TripsList() }
}
```

## 1.14.0 - 2026-10-07

The "≈" line under `CurrencyAmountInput` is in the account's currency, and the latest input wins.
[#30](https://github.com/DKLapps/DesignKit/pull/30)

### Added

- `CurrencyAmountInput(…, equivalentCurrency:)`: the account's currency. An amount in another
  currency shows its value in the account's currency; an amount in the account's own foreign
  currency shows its base-currency value; an amount in the base currency shows no line. `nil`,
  the default, is the base currency, as before.

### Fixed

- When a conversion failed the line kept the previous number, and with no converter it spun
  forever; it now disappears when no rate comes back.
- Two updates could overwrite each other, so a slow older conversion replaced a newer one; only
  the latest input's result is kept.
- After a currency change the line shows the cached-rate value (`convertSync`) at once, or a
  spinner, never the old currency's number; it converts at once when it first appears.

### Migration

```swift
CurrencyAmountInput(amount: $amount, currency: $currency, baseCurrency: "KZT",
                    equivalentCurrency: account.currency, currencies: currencies)
```

## 1.13.0 - 2026-10-07

Gallery v2, icon sizes named like spacing, and sources by what they do.
[#29](https://github.com/DKLapps/DesignKit/pull/29)

### Added

- `AppIconSize` has two scales named like `AppSpacing`: glyphs `xs` 12, `sm` 16, `md` 20, `lg` 24,
  `xl` 32; tiles, an icon with its own backing, `AppIconSize.Tile.xs` 40, `sm` 44, `md` 48, `lg`
  52, `xl` 64, `xxl` 72, `xxxl` 80.

### Deprecated

- `AppIconSize.avatar`, `xxl` (44), `xxxl` (48), `categoryIcon`, `mega`, `budgetRing`, `ultra` →
  `AppIconSize.Tile` (removed in 2.0.0).
- `BrandLogoView` → `IconView(source: .brandService(name), style: .roundedSquare(size:))`, the
  same look (removed in 2.0.0).

### Migration

- `.avatar` → `Tile.xs` (40), `.xxl` → `Tile.sm` (44), `.xxxl` → `Tile.md` (48), `.categoryIcon`
  → `Tile.lg` (52), `.mega` → `Tile.xl` (64), `.budgetRing` → `Tile.xxl` (72), `.ultra` →
  `Tile.xxxl` (80). The fix-its do it; the values are the same.
- `primaryButton()` is `appButton()`, `secondaryButton()` is `appButton(.secondary)`, and `.bounce`
  is the press feedback of tappable cards and rows.

### Gallery and tooling

- Gallery v2: six foundations and 17 component sections, by what a component does
  ([docs/gallery-structure.md](https://github.com/DKLapps/DesignKit/blob/main/docs/gallery-structure.md)).
  Every component has a page with a header, a light and dark canvas, controls for its parameters,
  a state switch (Loading is its skeleton) and usage notes.
- `Sources/DesignComponents/` folders follow the sections. Module and type names are unchanged.

## 1.12.0 - 2026-10-07

`MessageComposer`, and the community and progress components from Dalada.
[#27](https://github.com/DKLapps/DesignKit/pull/27),
[#28](https://github.com/DKLapps/DesignKit/pull/28)

### Added

- `MessageComposer` and `MessageQuote`: Liquid Glass that grows to five lines, the send button
  inside it (grey while blank, a spinner while sending), the message being answered above the
  text with a × to remove it, the send error above the field; `.disabled(true)` greys it, the
  placeholder saying why. Strings `composer.send`, `composer.cancelQuote`.
- `PersonRow`, `CommentRow`, `ThreadCard`, `ReviewCard`, `ReactionButton`.
- `AchievementMedal`, `AchievementTile`, `AchievementProgressRow`.
- `ChecklistRow`, `ChecklistSummaryRow`, `StatsStrip`, `StreakCard`.
- `ThumbnailCard`, `ThumbnailRow`, `ThumbnailPlaceholder`.
- A skeleton for each. Strings `checklist.progress`, `checklist.empty`, `checklist.complete`,
  `thumbnail.verified`, `thumbnail.saved`.

### Changed

- Dalada's comments and replies share one layout, the reply's: the time on the right next to the
  menu, lines 4 pt apart instead of 2.
- The thumbnail placeholder uses `AppColors.pale`: 24% in dark instead of 12%.
- `StatsStrip` takes two columns at accessibility text sizes, so a caption no longer breaks
  mid-word.

### Migration

- Dalada: system rounded-border fields on a `.bar` → `MessageComposer` in `safeAreaBar`;
  `PostRow` → `CommentRow`, `ThreadRow` → `ThreadCard`, `ReviewRow` → `ReviewCard`,
  `ChecklistItemRow` → `ChecklistRow`, `ProfileStatsCard` → `StatsStrip`, `PlaceItemCard` and
  `PlaceItemRow` → `ThumbnailCard` and `ThumbnailRow`.

```swift
List { … }
    .safeAreaBar(edge: .bottom) {
        MessageComposer(text: $text, placeholder: "Add a comment…",
                        isSending: isSending, errorMessage: sendError) {
            Task { await send() }
        }
        .screenPadding()
        .padding(.bottom, AppSpacing.sm)
    }
```

## 1.11.0 - 2026-10-06

Thirty colours in the category colour picker. [#26](https://github.com/DKLapps/DesignKit/pull/26)

### Added

- `CategoryColors.pickerPalette`: 30 `#rrggbb` colours, `ColorPickerRow`'s default palette. The 14
  hash colours come first, in their order, then 16 new shades: sky, petrol, deep teal, forest,
  lime, olive, ochre, rust, maroon, berry, plum, deep violet, lavender, navy, slate, stone.

### Changed

- `ColorPickerRow` with the default palette shows 30 swatches instead of 14; the first 14 are
  unchanged. The hash palette stays at 14, so no category or avatar changes colour.

## 1.10.0 - 2026-10-06

A skeleton for every component, and the last components from Tenra. There is no 1.9.0.
[#25](https://github.com/DKLapps/DesignKit/pull/25)

### Added

- 65 skeletons, each `<Name>Skeleton` at the end of its component's file: the component's
  container and corner as they are, grey shapes for its text, amounts, icons and charts, one
  shimmer over the whole. `UniversalRowSkeleton` has presets for the settings, menu, date and
  checkmark rows.
- `AppRadius.soft` (12): the corner of a shape whose component has none.
- `.skeletonShimmer(false)` stops the shimmer; `SkeletonView.circle` and `.capsule`;
  `CategoryColors.paletteColors`.
- `CheckmarkRow`, `ProgressRingTileGrid` and its skeleton, `.carouselItemTransition()`.
- `EditableHero`, `IconPicker` (with `IconCatalog` in DesignSupport), `CurrencyPickerMenu`,
  `CurrencyAmountInput`, `CurrencyList`.
- Host hooks `DesignKitLogoCatalog` (the icon picker's brands) and
  `DesignKitCurrencyConverter.convertSync`.
- Strings `iconPicker.*`, `currency.*`, `common.changeIcon`.

### Changed

- `SkeletonView` and `SkeletonText` round with `AppRadius.soft` instead of `AppRadius.xs`.
- `RedactableAmount` loads with a skeleton line instead of the system redaction.
- `CashFlowCard`'s loading state is `CashFlowCardSkeleton`.

### Migration

- A loading state drawn with `.redacted` or a spinner → the component's skeleton.
- Tenra: its filter rows → `CheckmarkRow`, its category grid → `ProgressRingTileGrid`,
  `EditableHeroSection` → `EditableHero`, `IconPickerView` → `IconPicker`,
  `CurrencySelectorView` → `CurrencyPickerMenu`.

## 1.8.0 - 2026-10-06

Tabular amount digits, pale tinted containers, and hidden amounts in chart legends.
[#24](https://github.com/DKLapps/DesignKit/pull/24)

### Added

- `AppTypography.numbers(_:)`: a text style with tabular figures.
- `Formatting.hiddenAmount(currency:)`: "•••• ₸" for an amount an app writes into its own text
  under `.amountsHidden()`.

### Changed

- Amounts use tabular figures (proportional again since 3.4.0): `FormattedAmountText` and every
  card and row on it, `AmountDigitDisplay`, `TrendBadge`, `ChartSelectionBanner`, the
  `HeroProportionBar` legend and the `HeroBarPair` pill. Amounts in a column line up and are
  slightly wider.
- Every tinted background behind text or an icon is `AppColors.pale(_:)`, 12% in light and 24% in
  dark, where it was 10–15% by component: badges, the `TrendBadge` pill, `RecommendationBox`,
  `HeroSymbol`, avatar initials, `ActivityTimeline` markers, the round icons of
  `LimitProgressCard`, `BreakdownRow` and `ProgressRingRow`, the `ScoreGaugeCard` grade, the
  `TargetProgressCard` badge, the `HeroBarPair` pill, `MonthCalendar`'s today, `TagInput` chips
  and the calculator's operator keys. Dark mode shows the tints more strongly.
- The `HeroProportionBar` legend and the `HeroBarPair` pill hide their amounts under
  `.amountsHidden()`.

## 1.7.0 - 2026-10-06

Hidden amounts, an amount's sign and unit, `StatusBanner`, `SkeletonText`, `appButton` and
`fadeTruncation`. [#23](https://github.com/DKLapps/DesignKit/pull/23)

### Added

- `.amountsHidden(_:)` (DesignSupport): `FormattedAmountText` draws "•••• ₸", the unit kept, and
  VoiceOver reads "Hidden amount". `AmountVisibilityToggle`: an eye button that switches it.
- `FormattedAmountText(sign:currencyDisplay:)`: `AmountSign` `.automatic` (the default),
  `.always` (`+` / `−`) or `.never`; `AmountCurrencyDisplay` `.symbol` (the default), `.code`,
  `.systemImage` or `.numberOnly`.
- `Formatting.formatCompactNumber(_:maxFractionDigits:locale:)`.
- `StatusBanner(_:status:style:systemImage:action:)`: a persistent notice on its status's pale
  container.
- `SkeletonText(_:width:lines:)`: placeholder bars sized to a font's line height.
- `.appButton(_:role:size:disabled:)`: appearances primary, secondary and flat; roles normal,
  destructive and neutral; sizes large, medium and small.
- `.fadeTruncation(length:)`: a cut single line fades at its trailing edge instead of an ellipsis.
- Strings `amount.hidden`, `amount.hide`, `amount.show`.

### Migration

```swift
RootView()
    .amountsHidden(settings.hidesAmounts)
```

### Gallery and tooling

- A snapshot that differs from its reference is drawn once more in a new window before it fails:
  Liquid Glass sometimes drops a tall card's bottom shading for a whole render.
  [#22](https://github.com/DKLapps/DesignKit/pull/22)

## 1.6.0 - 2026-10-06

Semantic colours v2: colour tokens grouped by what they colour. Nothing changes on screen.
[#21](https://github.com/DKLapps/DesignKit/pull/21)

### Added

- `AppColors.Text`: `primary`, `secondary`, `tertiary`, `action`, `positive`, `negative`,
  `warning`, `onAccent`, and `…OnDark` and `…OnLight`, the same in both themes, for text on photos
  and gradients.
- `AppColors.Background`: `base`, `baseAlt`, `elevation1` to `elevation3`, `neutral1`, `neutral2`,
  `fill`, `fillOnDark`, `fillOnLight`, `overlayOnImage`.
- `AppColors.Status`: `info`, `positive`, `negative`, `warning`, `neutral` and their `…Pale`
  containers.
- `AppColors.Border`: `normal`, `opaque`, `selected`, `darkModeOnly`, `onDark`, `onLight`.
- `AppColors.pale(_:)`: a pale tint of any colour, 12% in light and 24% in dark.

### Migration

- The flat names are aliases of the groups, with the same values; move when convenient:
  `textPrimary` → `AppColors.Text.primary`, `textSecondary` → `Text.secondary`, `textTertiary` →
  `Text.tertiary`, `bgBase` → `AppColors.Background.base`, `bgCard` → `Background.neutral1`,
  `bgMuted` → `Background.neutral2`.
- `accent`, `destructive`, `success`, `warning` and `staticWhite` name roles and stay.

## 1.5.1 - 2026-10-06

A patch release. [#20](https://github.com/DKLapps/DesignKit/pull/20)

### Fixed

- `BalanceRow` and `ProgressRingRow` stack their amounts at accessibility text sizes, the 1.3.0
  rule: "185 000 ₸", "/ 250 000 ₸" and "(74%)" on three lines instead of "185… / 250… (74%)".
  Standard sizes are unchanged.

## 1.5.0 - 2026-10-06

Eight more Tenra components with context-neutral APIs.
[#19](https://github.com/DKLapps/DesignKit/pull/19)

### Added

- `BalanceCard` (Tenra's `AccountCard`), `SelectableBalanceCard` (`AccountRadioButton`),
  `BalanceRow` and `BalanceRow.Detail` (`AccountRow`), `ProgressRingRow` (`CategoryRow`),
  `ProgressRingTile` (`CategoryChip`), `LimitProgress`.
- `MetricCard` with `MetricCardValue`, `MetricCardTrend` and `MetricCardChartPlacement`
  (`InsightsCardView`).
- `GradientOrbsBackground` (`CategoryGradientBackground`).
- `PromptSheet` (`RatingSurveyView`), with its detent `height`, 340 by default.
- `SelectableBalanceCard` and `ProgressRingTile` carry the `.isSelected` trait.

### Changed

- `PromptSheet` uses `AppTypography`: the title `h3`, the message `bodySmall`, the buttons
  `bodyEmphasis` (Tenra's "Enjoying Tenra?" sheet used system fonts).

### Gallery and tooling

- One glass card per snapshot: Liquid Glass reflects a neighbouring card, differently from run to
  run. [#18](https://github.com/DKLapps/DesignKit/pull/18)

## 1.4.0 - 2026-10-05

One padding rule for rows. [#17](https://github.com/DKLapps/DesignKit/pull/17)

### Changed

- The rule ([docs/design-system.md](https://github.com/DKLapps/DesignKit/blob/main/docs/design-system.md)
  §10): a card pads itself; a row pads only vertically, from its `RowConfiguration` preset; a row
  in a `FormSection` takes `.standard` (12 × 16); a primitive does not pad. Outer spacing is the
  screen's.
- `ScheduleRow` pads 8 pt vertically, the `.info` preset; it had none.
- `NetAmountRow` pads 8 pt, the `.info` preset, instead of its own 12.

### Migration

- A stack of rows in a card: `spacing: 0` with `Divider()`s, or `AppSpacing.sm` without; the card
  pads with `.cardContentPadding()`.

## 1.3.0 - 2026-10-05

Side-by-side layouts stack at accessibility text sizes, as the HIG asks.
[#16](https://github.com/DKLapps/DesignKit/pull/16)

### Changed

- At AX1 to AX5 (`dynamicTypeSize.isAccessibilitySize`): `ComparisonCard` shows before, now and
  then the change, amounts in full ("120…" before); `TotalsCard` puts one total per line ("Expens
  / es" before); `InsightEntityRow` and `BreakdownRow` put the amount under the title;
  `MenuPickerRow` puts the selected value under the title, as iOS Settings does.
- Standard text sizes are unchanged.

### Gallery and tooling

- One page per component, with chips and a swipe to switch.
  [#15](https://github.com/DKLapps/DesignKit/pull/15)

## 1.2.0 - 2026-10-05

Eight Tenra components with context-neutral APIs; each layout moved as it was.
[#14](https://github.com/DKLapps/DesignKit/pull/14)

### Added

- `ComparisonCard` (Tenra's `PeriodComparisonCard`): before and now amounts with
  `TrendBadge(.changeIndicator)`, `increaseIsGood`, `flatThreshold`.
- `CashFlowCard` (`TransactionsSummaryCard`): `Totals(income:expenses:extra:)`, with empty and
  loading states.
- `ScoreGaugeCard` (`HealthScoreHeroCard`), `ScoreCard` (`HealthScoreCardView`).
- `TargetProgressCard` (`HealthComponentCard`): current against target over a bar, an explanation
  and a recommendation.
- `RecurringPaymentCard` (`SubscriptionCard`); `PayoffProgressCard` (`LoanCard`) with
  `Phase.inProgress` and `.done` and an `accessory` slot.
- `BreakdownRow`, `AmountPercentageView` (`CategoryBreakdownRow`).

## 1.1.0 - 2026-10-05

Six Tenra components with context-neutral APIs: every component that can be generic lives in
DesignKit, even if one app uses it. [#13](https://github.com/DKLapps/DesignKit/pull/13)

### Added

- `TotalsCard` (Tenra's `InsightsTotalsCard`): labelled totals side by side, each with an optional
  change badge.
- `LimitProgressCard` (`BudgetProgressRow`): an icon, a title and a percentage, a bar, "spent /
  limit" and a caption.
- `WeightBreakdownCard` (`HealthScoreWeightingCard`): a stacked bar of weighted parts and a
  legend.
- `CalculationCard` (`InsightFormulaCard`): "How it's calculated", with rows, the result, an
  explanation and a recommendation.
- `NetAmountRow` (`PeriodBreakdownRow`), `ScheduleRow` (`AmortizationScheduleRow`).

### Migration

- The app keeps a thin adapter under its old name that maps its model onto the component, so its
  call sites don't change; the layout is pixel-identical.

### Gallery and tooling

- Snapshot tests round 2, a Gallery specimen for every component, English strings in the Gallery,
  and a CI job that builds the package on Xcode 27. [#12](https://github.com/DKLapps/DesignKit/pull/12)

## 1.0.0 - 2026-10-03

The first major release: the API Tenra retired is removed.
[#11](https://github.com/DKLapps/DesignKit/pull/11)

### Removed

- `BudgetProgressBar`, `BudgetProgressCircle`, `ExpenseIncomeProgressBar`, `DonutChart`,
  `ChartDisplayMode`, `View.inlineFieldStyle(keyboard:maxWidth:)`, `View.inlineNoteStyle()`.

### Migration

- `BudgetProgressBar` → `LinearProgressBar(percentage:isOverBudget:color:)`.
- `BudgetProgressCircle` → `ProgressRing(progress:size:lineWidth:isOverBudget:)`.
- `ExpenseIncomeProgressBar` → `AmountComparisonBar(expenseAmount:incomeAmount:currency:)`.
- `DonutChart` → `OrbChart(slices:)` or `MiniDonut(slices:)`; `DonutSlice` stays.
- `.inlineFieldStyle(keyboard:maxWidth:)` → `FormTextField(style: .inline)`.
- `.inlineNoteStyle()` → `FormTextField(style: .inlineMultiline(min:max:))`.

### Gallery and tooling

- Snapshot tests: components in light, dark and large text against reference PNGs; CI fails on a
  visual difference. [#10](https://github.com/DKLapps/DesignKit/pull/10)

## 0.7.0 - 2026-10-02

A calendar, an onboarding pager, a shared permission primer, a timeline and tags.
[#9](https://github.com/DKLapps/DesignKit/pull/9)

### Added

- `PermissionPrimerView`: one pre-permission sheet, a `HeroSymbol`, a title and a message with
  Allow and Not now; Allow shows a spinner while the system alert is up.
- `OnboardingPager`, `OnboardingPage`, `HeroSymbol` (Dalada's intro); `OnboardingStepIndicator`
  and `OnboardingPageContainer` take `symbols:` and `stepSymbols:`.
- `MonthCalendar`, `CalendarRange`, `CalendarPeriod` (Tenra's subscription calendar): the app
  supplies the items, the markers and the header accessory.
- `ActivityTimeline`, `TimelineMarker`, `TagInput`, `FlowLayout`.
- `.skeletonLoadingLabel()`: VoiceOver reads "Loading" for a stack of skeleton shapes.
- Strings `calendar.showMonth`, `calendar.showWeek`, `tags.remove`.

### Changed

- Tenra's notification primer (`NotificationPermissionView`) uses the shared layout: the symbol on
  a disc, glass buttons, an `h3` title.
- Fallback category colours (`CategoryColors`) use an FNV-1a hash instead of `String.hashValue`:
  they change once with this release, then stay the same on every launch.

## 0.6.0 - 2026-10-01

Gaps found against Apple HIG, Material 3, Fluent 2, Carbon, Polaris and Atlassian
([docs/benchmark.md](https://github.com/DKLapps/DesignKit/blob/main/docs/benchmark.md)).
[#8](https://github.com/DKLapps/DesignKit/pull/8)

### Added

- `SkeletonView`, `SkeletonRow`, `.skeleton(isLoading:)`: loading placeholders with a shimmer
  that stops under Reduce Motion.
- `LoadingButtonLabel`: a spinner replaces the title and the button keeps its width.
- `StepTracker`: progress through steps, done, current and upcoming.
- `ToggleSettingsRow`, `AvatarGroup`, `ExpandableText`.
- `ChipPicker`: multiple selection (`Binding<Set<Option>>`) and an icon per chip.
- `MessageBanner(message:type:actionTitle:action:)`: an action such as "Undo" or "Retry".
- Strings `skeleton.loading`, `steps.position`, `text.more`, `text.less`.

## 0.5.0 - 2026-10-01

Trend charts over a generic `ChartPoint` model: Tenra's insight charts with the finance model
taken out. [#7](https://github.com/DKLapps/DesignKit/pull/7)

### Added

- `ChartPoint` (only `chartLabel` is required; `chartAxisLabel`, `chartTitle` and `chartDate` are
  optional), `ChartValuePoint`, `ChartSeries` (`.solid` or `.signed` colouring, a `.zero` or
  `.signed` baseline), `ChartValueFormat`.
- `LineChart`, `BarChart`: scrollable, a tap selects with a haptic and a banner, a Today marker,
  zoom.
- `ChartSwitcher` and `ChartZoomControls`, `HeroSparkline`, `Sparkline`, `ChartSelectionBanner`.
- Strings `chart.today`, `chart.empty.title`, `chart.empty.message`.

### Migration

```swift
extension MonthTotal: ChartPoint {
    var chartLabel: String { monthKey }
}

LineChart(dataPoints: totals,
          series: ChartSeries(id: "spent", name: "Spent", coloring: .solid(AppColors.expense)) { $0.spent })
```

## 0.4.0 - 2026-10-01

Display components each app drew itself. [#6](https://github.com/DKLapps/DesignKit/pull/6)

### Added

- `BadgeView` (Dalada's `RuleStatusBadge`): a capsule for a status, a tag or a counter, `.tinted`
  or `.filled`.
- `TrendBadge` (Tenra's `InsightTrendBadge`): an arrow and a signed percentage, `.pill`, `.inline`
  or `.changeIndicator`.
- `StatTile`, `AvatarView`, `RatingView` and `RatingPicker`, `ChipPicker` (Dalada's `TripStat`,
  `PersonAvatar`, `StarsView` and `StarPicker`, `ChipRow`).
- `SelectionIndicator(isSelected:tint:)`; `LinearProgressBar(value:color:height:animatesOnAppear:)`
  for plain 0…1 progress.
- Strings `rating.value`, `rating.pick`.

### Changed

- `LinearProgressBar` gives VoiceOver its percentage; nothing visual.

### Gallery and tooling

- The Gallery ships to TestFlight as "DesignKit Gallery".
  [#4](https://github.com/DKLapps/DesignKit/pull/4),
  [#5](https://github.com/DKLapps/DesignKit/pull/5)

## 0.3.0 - 2026-10-01

What Tenra needed to drop its own copy of the design system and consume DesignKit.
[#3](https://github.com/DKLapps/DesignKit/pull/3)

### Added

- `InsightsStatCard(…) { trend }`: a trend footer slot; the init without one still works.
- Public inits and fields for what a host app builds: `RowConfiguration`, `IconStyle`,
  `IconConfig`, `CurrencyInfo`, `AmountDisplayConfiguration`, `AmountFormatter`,
  `CalculatorInputModel`'s state and actions, the entrance and border modifiers.
- Unit tests for formatting, the expression evaluator and the calculator model, moved from Tenra.

### Gallery and tooling

- CI builds Tenra against the checkout, as it builds Dalada.

## 0.2.0 - 2026-09-30

The first release shared by Tenra and Dalada. [#1](https://github.com/DKLapps/DesignKit/pull/1),
[#2](https://github.com/DKLapps/DesignKit/pull/2)

### Added

- Tokens (colours, spacing, radius, icon sizes, Inter typography, animation), modifiers, button
  styles, icons, formatting, haptics and the components extracted from Tenra, synced with its
  `74a12c5`.
- `OrbChart` and `DonutSlice`, `ProgressRing`, `LinearProgressBar`, `AmountComparisonBar`, the
  Mini and Hero gauges and bars, `HeroSection`, `AccentGlow`, `MessageBanner`,
  `StatusIndicatorBadge`, `EditSheetContainer`, `UniversalCarousel`, `UniversalFilterButton`,
  `MenuPickerRow`, `SelectionIndicator`, `ColorPickerRow`.
- `DesignKitTheme.accent`: each app's brand accent behind `AppColors.accent`, indigo by default.
- Host hooks `DesignKitLogoLoader` and `DesignKitCurrencyConverter`.
- iOS 27 SDK APIs behind `#if compiler(>=6.4)`, so the package builds with Xcode 26 and 27.

### Deprecated

- `BudgetProgressBar`, `BudgetProgressCircle`, `ExpenseIncomeProgressBar`, `DonutChart`,
  `ChartDisplayMode`, retired in Tenra (removed in 1.0.0).

### Migration

```swift
// App.init()
DesignKitTheme.accent = Color("AccentColor")
DesignKitFonts.registerIfNeeded()
```

### Gallery and tooling

- CI builds the package, the Gallery and Dalada against the checkout; bumping `VERSION` cuts a
  release; the Gallery ships to TestFlight.
