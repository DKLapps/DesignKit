---
bump: minor
---
A flat button takes the same room as a primary and a secondary one.

### Changed

- `DSButton(appearance: .flat)` and `.dsButton(.flat)` have the padding of `.primary` and `.secondary` at every size: 20 and 15 pt large, 12 and 7 medium, 10 and 5 small (sides, top and bottom), and what the system adds at the accessibility text sizes. Before they had none, so they were smaller than the buttons beside them. The whole of it takes a tap. A flat button under a text or at a card's edge now starts that much inside.
- With them, the dismiss button of `MomentOverlay` and the month arrows of `DateRangePickerSheet`.

### Gallery and tooling

- `ButtonsSnapshotTests` compares the size of the three appearances for every size, icon placement, shape, state and text size.
