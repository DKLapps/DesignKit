---
bump: minor
---
A card can end a picture hero across its foot: the picture fades into the page behind it, and the card is frosted.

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
