---
status: done
type: feature
priority: 2
size: m
created: 2026-12-11
updated: 2026-12-11
branch: claude/project-thread-xxu51g
plan: archive/plans/2026-12-11-gallery-patterns.md
pr: 153
---
# Six more screens in the Gallery's Patterns

Why: Patterns shows seven screens; the apps' search, profile, activity, article, offline and
progress screens have no reference of how DesignKit's components make them, so each app
composes them its own way.

Done when:
- Patterns has Search, Profile, Activity, Article, Offline and error, and Progress, each a whole
  screen of public components on sample data, in the readable column (the plan's table);
- each has a row in `PatternsScreen`'s list that names its components;
- docs/gallery-structure.md lists them;
- a page snapshot of one of them in `GalleryPagesSnapshotTests`, recorded by CI;
- CI is green.

Notes: the plan is archive/plans/2026-12-11-gallery-patterns.md. Proposed to the owner on 2026-12-11.
