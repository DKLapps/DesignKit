---
bump: minor
---
Forms still do not close by a missed swipe, and no longer ask before they close.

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
