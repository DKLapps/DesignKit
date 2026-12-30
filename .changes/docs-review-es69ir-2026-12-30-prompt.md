---
bump: patch
---
A `PromptSheet` with a message longer than the sheet scrolls, so its buttons are always in sight.

### Fixed
- `PromptSheet`: a message that does not fit (a long consent on a small iPhone, a large text size)
  pushed the buttons off the sheet. Now the symbol, the title and the message scroll, and the two
  buttons stay at the bottom. A sheet whose text fits looks as before.
