---
status: done
type: feature
priority: 3
size: m
created: 2026-11-26
updated: 2026-12-08
branch: claude/focused-noether-pwdn1m
---
# Small components: chips with +N, a banner over a sheet, a status dot

Benchmark round 4 (Astryx), candidate 20 in [benchmark.md](../../benchmark.md), to do when an app asks for it: chips with "+N" in one or two lines (`FlowLayout(maxRows:)`, tags in `ItemRow`); a banner over an open sheet (check how the apps show `MessageBanner` over `.sheet`); a status dot on `Avatar`. The expandable section came first, as `ExpandableSection` and `FormSection(isExpanded:)` (2026-12-08-expandable-section.md).

Done in vNext: `ChipFlow(maxRows:onMore:)` with a "+N" chip, `.messageBanner(_:type:)` and
`MessageBannerPresenter` (a banner in a window of its own, over an open sheet), `Avatar(status:)`
and `.avatarStatus(_:)`.
