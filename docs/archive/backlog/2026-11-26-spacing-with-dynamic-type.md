---
status: done
type: feature
priority: 2
size: m
created: 2026-11-26
updated: 2026-12-08
branch: claude/scaled-padding
pr: 136
---
# Spacing that grows with Dynamic Type

Why: at the accessibility sizes rows and cards stack their parts, but their paddings stayed fixed, so a large text pressed against the dividers. Benchmark round 4 (Astryx), candidate 15 in [benchmark.md](../../benchmark.md).

Done when:
- `.scaledPadding(_:_:)` grows a padding with the body text, never under its length, at most `AppSpacing.scaledPaddingLimit` (1.5) times it, unit-tested;
- every DesignKit row pads its top and bottom with it, and `cardContentPadding()` its top and bottom; the sides stay fixed;
- the apps' section-rows lint takes `.scaledPadding` as a row's padding;
- the large-text snapshots show the change and the owner saw them before the merge.
