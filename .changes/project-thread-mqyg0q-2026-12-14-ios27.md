---
bump: minor
---
iOS 27, round 5's first part (docs/benchmark.md): `CardList` reorders with the system's drag on
iOS 27, and the pull to refresh no longer looks for a Dynamic Island in an iPhone app's window on
an iPad.

### Changed
- `CardList(mode: .reordering)` on iOS 27, in an app built with Xcode 27: the system's reordering (`reorderContainer(for:)` and `.reorderable()`) drags the items, with its own lift, a gap that follows the finger and scrolling at the edges; `onMove` is called once, on the drop. iOS 26 and an Xcode 26 build drag as before. VoiceOver's "Move up" and "Move down" stay.

### Fixed
- `RefreshIndicator` and `.dsRefreshable`: the liquid runs out of the Dynamic Island only when the window fills an iPhone's screen. Built with the iOS 27 SDK, an iPhone-only app runs on an iPad in a window of any size, where the idiom is still `.phone`; it now runs from the top edge there.

### Gallery and tooling
- Snapshot tests of a hero, a card picker and a strip of figures in an 820 pt window (`WideWindowSnapshotTests`).
