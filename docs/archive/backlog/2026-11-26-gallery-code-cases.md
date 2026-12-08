---
status: done
type: chore
priority: 3
size: m
created: 2026-11-26
updated: 2026-12-08
branch: claude/focused-noether-pwdn1m
---
# Gallery: code and cases on the rest of the component pages

The 40 most used pages show the code of their configuration and cases from life since #129; the other 147 get them when they are next touched (`ComponentPage(code:cases:)`, `SwiftCode`). CI's Changelog job lists the pages without them in its summary (`.github/scripts/gallery_coverage.py`, `--strict` fails on a page all three apps use).

Done: every one of the 187 pages shows its code and 168 their cases; CI fails a page without code.
