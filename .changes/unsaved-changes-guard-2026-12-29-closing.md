---
bump: minor
---
No form closes by a missed swipe: with something typed it asks "Close without saving?" first, and a
screen with a slider or a chart goes back from its edge alone.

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
