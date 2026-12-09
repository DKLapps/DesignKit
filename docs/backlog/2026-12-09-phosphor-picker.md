---
status: blocked
type: feature
priority: 2
size: m
created: 2026-12-09
updated: 2026-12-09
needs-owner: "the icon picker under Phosphor: only the symbols with a Phosphor pair, one per Phosphor icon (fewer shapes, one style), or Apple's symbols as now"
plan: plans/2026-12-09-phosphor-rollout.md
---
# The icon picker on Phosphor

Why: Tenra's categories, accounts, goals, assets and subscriptions keep the icon a person picked
from `IconCatalog` (2 221 Apple symbols). Under Phosphor, a picked symbol without a pair stays
Apple's among Phosphor icons. Tenra switches the set on only after this task.

Done when:
- the picker shows what the owner chose under `DesignKitTheme.symbols == .phosphor`, with the
  same groups and search in eleven languages;
- a stored Apple name without a pair still draws (Apple's symbol).

Notes: task 10 of the plan. With "fewer shapes", the table grows by the catalog's names and the
picker dedupes by Phosphor icon; the catalog's symbol sets count towards the package's size.
