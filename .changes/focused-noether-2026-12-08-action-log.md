---
bump: minor
---
What an assistant did for an answer, as a list of steps that folds away once the work is done.

### Added

- `ActionLog(_:title:isExpanded:)` with `ActionLog.Step(id:_:detail:systemImage:status:)`: the steps of a piece of work in order, each `.running`, `.done`, `.failed` or `.skipped`. While a step runs every step shows, a marker per step on a line, the running one pulsing in the accent with its title shimmering; once none runs they fold under one line (the title, how many, "Failed: 1" when one failed) that opens them again. A failed step is red and says why in its detail. For the steps an assistant took under its reply, and for an app's own work in steps (an import, a restore).
- `ActionLogSkeleton(count:)`.

### Migration

- An app that shows `ActionLog` adds its six keys to its string catalog: `actionLog.title`, `actionLog.failedCount`, `actionLog.status.running`, `actionLog.status.done`, `actionLog.status.failed`, `actionLog.status.skipped` (docs/localization-keys.md).

### Gallery and tooling

- An `ActionLog` page in Content with Ten's and Plati's steps, a Play button that runs them one by one, its code and cases.
- Snapshot tests of `ActionLog` working, failed and open, and done and folded, and of its skeleton.
