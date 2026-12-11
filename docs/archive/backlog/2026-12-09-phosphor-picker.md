---
status: done
type: feature
priority: 2
size: m
created: 2026-12-09
updated: 2026-12-09
plan: archive/plans/2026-12-09-phosphor-rollout.md
branch: claude/project-thread-0odyw5
pr: 144
---
# The icon picker on Phosphor

Why: Tenra's categories, accounts, goals, assets and subscriptions keep the icon a person picked
from `IconCatalog` (551 Apple symbols). Under Phosphor, a picked symbol without a pair stays
Apple's among Phosphor icons. Tenra switches the set on only after this task.

Done when:
- under `DesignKitTheme.symbols == .phosphor` the picker shows only the symbols with a Phosphor
  pair, one per Phosphor icon (the owner's choice, 2026-12-09), with the same groups and search
  in eleven languages;
- a stored Apple name without a pair still draws (Apple's symbol).

Notes: task 10 of the plan, after the DesignKit release. The table grows by the catalog's
names; the catalog's symbol sets count towards the package's size.
