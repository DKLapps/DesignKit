---
status: done
type: bug
priority: 3
size: s
created: 2026-12-23
updated: 2026-12-25
branch: claude/designkit-small-bugs-upo019
pr: PRNUM
---
# Avatar: two initials become "…" at a large text size

Why: `Avatar` keeps its circle's size, but its initials grow with Dynamic Type, so at the accessibility
sizes two letters do not fit and read "…". `SplitEditor` caps the text size on its own avatars.

Done when:
- `Avatar` shows both initials at every text size and every size of the circle;
- `SplitEditor` no longer caps the text size itself;
- a large text snapshot of `Avatar` with two initials is recorded.

Notes: seen in the first snapshots of `SplitEditor` (PR 194).
