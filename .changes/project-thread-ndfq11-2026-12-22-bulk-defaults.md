---
bump: patch
---
The buttons of `cardListToolbar` read as words in an app whose catalog lacks their keys.

### Fixed
- `CardList`, `cardListToolbar`: the `bulk.*` strings pass their English default value, as docs/localization-keys.md says; an app without the keys showed `bulk.selectAll` and `bulk.done` on the buttons.
