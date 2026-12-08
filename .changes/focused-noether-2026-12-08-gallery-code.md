---
bump: patch
---
The Gallery shows the code and the cases of every component, not only of the 40 the apps use most.

### Gallery and tooling

- Every component page in the Gallery shows the call that draws its example as the controls set it, with a Copy button: the 147 pages that had none (amounts, selection, rows, cards, charts, progress, effects, media, sheets, feedback, navigation, text input) get it. 130 of them, those with data to vary, also get cases from life: a long name, zero, a huge amount, no photo, a loading state.
- A page's code names the app's own values where the Gallery uses its samples: `category.color` for a category's colour, `incomeColor` for the app's money colour, `photo.url` for a photo, so the copied call reads as an app writes it.
- CI's `Gallery pages with code and cases` step fails on a page without code (`gallery_coverage.py --strict`); a new component's page gives `code:` from the start.
