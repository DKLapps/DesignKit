---
bump: minor
---
Rows and cards give a large text more room: their padding above and below grows with the person's text size, up to half as much again at the accessibility sizes.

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
