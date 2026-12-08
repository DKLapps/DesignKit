---
status: done
type: feature
priority: 2
size: m
created: 2026-12-08
updated: 2026-12-08
branch: claude/focused-noether-pwdn1m
pr: 134
---
# A part of a screen that opens and closes

Why: Tenra (closed loans) and Dalada (a trip's participants) each draw a section that opens and closes by hand, because the system's `DisclosureGroup` clips the glow of the glass cards it opens. Benchmark candidate 20 asked for `FormSection(isExpanded:)` too.

Done when:
- `ExpandableSection` (a title with a count, or any summary line; a chevron; content that rises in, unclipped; VoiceOver heading expanded or collapsed) and `FormSection(header:isExpanded:)` are in DesignKit;
- the Gallery shows both, with code and cases, and the snapshot tests cover them;
- docs/design-system.md, docs/localization-keys.md and the release note describe them.

Notes: moving Tenra's `LoansListView` closed section and Dalada's `TripParticipantsViews` onto it is each app's step after the release (their PRs, with the `section.expanded` / `section.collapsed` keys in their string catalogs).
