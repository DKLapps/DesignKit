---
bump: minor
---
For someone's first entry: a Save button beside the day in a transaction form, and a notice that
offers its answers as chips.

### Added
- `DateButtons(style:)` and `.dateButtonsSafeArea(style:)` with `DateButtonsStyle`: `.days`, the
  three buttons as they are (the default), and `.save`, the day in a menu ("Today ⌄") and a filled
  "Save" in the rest of the line. In `.save` picking a day changes the date and does not save.
- `SuggestionChip` and `SuggestionChips(chips:)`: chips with an icon and a colour of their own.
- `NoticeCard(choices:onChoose:)`: answers to the message as such chips, under its text.

### Migration
- An app that turns `.save` on needs `button.save` in its string catalogue (EditSheetContainer's
  key already).
