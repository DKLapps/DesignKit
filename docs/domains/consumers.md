# The apps that use DesignKit

How each app depends on DesignKit and what it uses. An app's own side (its adapters, screens and
patterns) is in its repository: the last line of each section names the document. Components no app
uses yet: [adoption.md](../adoption.md).

## How a release reaches them

A consumer sees a DesignKit change when its pin moves. Each app's **DesignKit update** workflow
(`.github/workflows/designkit.yml` in the app) checks for a newer release tag daily, bumps the
pin, builds and tests, and commits the bump to the app's `main` when green (Platina's since
2026-11-25). CI's `dalada`, `tenra` and `platina` jobs build the three apps against the current
checkout, so a change that would break one fails here first (manual runs take `dalada_ref` /
`tenra_ref` / `platina_ref` to check an app branch).

## Dalada

`ios/Packages/DaladaKit/Package.swift`, `exact: "X.Y.Z"`.

- Swift 6, iOS 26; green accent via `DesignKitTheme.accent`.
- Uses tokens, `cardStyle`, buttons, `EmptyState`, `SectionHeader`, `RecommendationBox`.
- Since 1.12.0 `MessageComposer` and the community and progress components (people, comments,
  threads, reviews, reactions, achievements, checklists, stats, streak, thumbnails).
- Since 2.7.0 effects (`.holographic`, `.interactiveTilt`, `.celebration`, `.completionMoment`,
  `AuroraBackground`; `PlusTabLabel` it has dropped since). `.dissolve` as `DissolveTransition` when a
  trip is deleted from the profile.
- Since 2.8.0 its photos (`PhotoTile`, `PhotoStrip`, `PhotoGrid`, `PhotoCarousel`, `PhotoViewer`),
  share pictures (`ShareCardSheet`, `ShareCardFrame`), `LiveSessionBar`, `DownloadRow`,
  `ArticleBody`, `ChipPicker(allTitle:)` and `PersonRow(style: .card)`.
- Since 3.0.0 its forms (`EditSheetContainer`, `FormSection`, the form rows).
- Since 3.1.0 its photo loading (`RemotePhoto` over its `PhotoCache` through
  `DesignKitPhotoLoader`), `ChipPicker(inset:)` in form cards and a row label for its photo pickers
  (a `UniversalRow` since 7.0.0, as are all its form rows).
- Since 3.5.0 search suggestions (`.dsSearchSuggestions` in places and people search).
- Since 5.3.0 (its 0919342, docs/adoption.md) `StatusBanner` on offline maps, `.spotlight` over the
  map's buttons, `StepTracker` for a new place, `HeroSymbol` in its placeholders,
  `OnboardingStepIndicator` after the first sign-in, `AvatarGroup` for a trip's members, `TagInput`
  and `FlowLayout` for gear tags, and `.skeletonReveal` wherever a skeleton gives way, with thin
  adapters over its models (its `ShareCard.Style.dalada`).
- From 8.9.0's proposals (its #80, docs/adoption.md) `SearchablePicker` for a packing list's gear,
  `.infoTip` on a place's pressure and `AppColors.Status.*Text` for its own status text;
  `MessageBubble` and `ConversationDivider` declined (its threads are `CommentRow`s).
- Since 8.32.0 (its #91) Phosphor icons (`DesignKitTheme.symbols = .phosphor` in its
  `AppEnvironment` and its Live Activity), `DesignKitPhosphor` linked in the app and its extensions.
- Since 8.12.0 (its #77, version 1.0.4) it draws its surfaces as a grey fill
  (`DesignKitTheme.surface = .fill` in its `AppEnvironment`).
- Its guide to DesignKit: `CLAUDE.md`, «Компоненты интерфейса» (a table from what a screen needs to
  the components).

## Tenra

`Tenra.xcodeproj` package reference, exact version.

- The reference look.
- `Tenra/Utils/DesignKitBridge.swift` re-exports the three modules, wires the host hooks and keeps
  the Tenra-model adapters (custom category colours, logo registry, breakdown → `DonutSlice`, the
  stat-card sparkline).
- Since 2.9.0 its transaction rows (`TransactionRow` under `TransactionCardView`), account and
  category card pickers (`SnapCardPicker`), live transcript (`StreamingText`), custom period sheet
  (`DateRangePickerSheet`), background options (`OptionCardPicker`), voice cards (`.cascadeIn`),
  period pagers (`PagerArrows`) and backup overlay (`.progressOverlay`) are DesignKit's too, as thin
  adapters over its models.
- Its Finances cards use `PackedCircleIcons(style: .shelf)` (4.5.0; whole 48 pt tiles in a 160 pt
  row since 4.15.0, 36 pt in a pocket from 4.5.1, the rest in "+N"; 4.4.0's shelf replaced 3.3.0's
  `.fan`).
- Since 3.5.0 search suggestions (`.dsSearchSuggestions`: History with its categories and
  subcategories, link payments, subcategory search).
- Since 4.6.0 the pieces of its AI assistant: `ParticleCreature` (the mascot), `MessageBubble`,
  `SuggestionChips`; since 4.8.0 its tab (`CreatureTabLabel` over `CreatureGlyph`) and its field's
  attach menu and microphone (`MessageComposer(leading:onVoice:)`).
- Since 4.10.0 Ten speaks in words of light and gestures (`speech:`, `.creatureGesture`), since
  4.11.0 it lives on its own and thinks pictures (`.creatureAmbience`,
  `CreatureSpeech(symbol:label:)`), since 4.12.0 it wears accessories (`accessory:`: holidays, a
  crown, its wardrobe; an outfit with `accessories:` since 9.22.0), since 4.13.0 it stands in its empty lists (`EmptyState(…) { artwork }`, a
  line and a point at the button).
- Since 4.14.0 the last generic views it drew itself: `AmountEntrySheet` (money towards a goal or a
  debt), `ListCard` (its assistant's cards; `FormSection(style: .glass)` since 5.0.0), `NoticeCard`
  ("Ten writes"), `VoiceOrbButton` (the voice stop orb), `PickerCarousel` (Ten's wardrobe) and
  `NavigationPickerRow(style: .list)` (Settings' voice language; since 7.0.0 every form and settings
  row of it is a `UniversalRow`).
- Since 5.3.0 (its #79, docs/adoption.md) every mood, emotion and gesture of Ten
  (`.working(progress:)` while a statement is read, gesture haptics on reactions,
  `.creatureFollowsTilt()` on Home, `ParticleCreature.image` on notifications),
  `MessageBubbleTransition` in the chat (its step in words under `.thinkingShimmer` while Ten
  thinks, in place of 5.3.0's `TypingIndicator`), `OptionCardPicker` for Home's background (a
  carousel of previews only since 6.0.0), and `StatusBanner`, `HeroSymbol`, `StepTracker`,
  `.spotlight` (its first-launch hints), `LiveAmountText`, `SpentBudgetText`, `.sparkleBurst`.
- Since 8.2.0 its assets are `HoldingCard`s (`AssetCard`, its #105).
- From 8.9.0's list (2026-11-25, docs/adoption.md) its subcategory picker is `SearchablePicker`,
  Ten's chat has day lines (`ConversationDivider`), saves and a statement's import are spoken
  (`AccessibilityAnnouncer`) and Ten's reply text is read by `ArticleBody.Block.parse(markdown:)`;
  `InfoTip` and `MessageBubble(markdown:)` for replies it declined.
- Since 8.32.0 (its #183) Phosphor icons (`DesignKitTheme.symbols = .phosphor` in `DesignKitBridge`
  and its widgets), `DesignKitPhosphor` linked in the app and its extensions; its Control Center
  control keeps Apple's symbol (Control Center draws it in another process).
- Since 9.16.0 (its #245, version 1.13) it draws its surfaces as a grey fill
  (`DesignKitTheme.surface = .fill` in `DesignKitBridge`): its Home over a gradient or a wallpaper
  and its year in review keep glass cards.
- Its guide: `docs/design-system.md` (the bridge, every adapter and the component under it, screen
  patterns, amount rules).

## Platina

A PlayStation trophy tracker (2026-11, in the App Store), the third consumer:
`ios/project.yml` (XcodeGen), `exactVersion: "X.Y.Z"`, moved by its own DesignKit update workflow
since 2026-11-25 (on the Xcode 27 image; its CI lints at the pinned version, and the bump runs
`sync_agents_block.py`). Swift 6, iOS 26, iPhone and iPad (a Mac runs
it as "Designed for iPad"; its content keeps to `.readableWidth()`, 8.13.0); accent
Plasma (light `#D6006F`, dark `#FF4FA0`; the owner's choice of 2026-11-25, `#3573BA` before) through
`DesignKitTheme.accent`; since 8.12.0 (its #1) grey surfaces
(`DesignKitTheme.surface = .fill`); since 8.29.0 (its #21) Phosphor icons
(`DesignKitTheme.symbols = .phosphor` in the app and its widgets, `DesignKitPhosphor` linked in both
since 8.30.0). All of its interface is DesignKit's: forms and lists
(`FormSection`, `UniversalRow`, `CardList`, `ItemRow`, `ChecklistRow`), its assistant Plati
(`ParticleCreature`, `CreatureTabLabel`, `MessageBubble(markdown:)`, `ConversationDivider`,
`MessageComposer`, `TypingIndicator`, `SuggestionChips`), progress and trophies (`ProgressRing`,
`LinearProgressBar`, `StreakCard`, `CalendarHeatmap`, `BarChart`, `AchievementMedal`,
`.holographic`), sessions (`LiveSessionBar`, `RelativeTime`), friends (`PersonRow`, `.card` on a
friend's screen), guides (`ArticleBody`,
`ExpandableText`), picking (`SearchablePicker`), its game screen
(`.heroBackground(clearHeight:picture:)`, 8.14.0), sharing (`ShareCardSheet`). Its guide:
`CLAUDE.md` («DesignKit») and `docs/domains/design.md`. CI's `platina` job builds it against this checkout
on GitHub's Xcode 27 image, as its own CI does (since 8.17.4), and the Gallery's badges read its code
since 8.17.1 (CI's `Gallery badges` job checks it out with Tenra and Dalada).
