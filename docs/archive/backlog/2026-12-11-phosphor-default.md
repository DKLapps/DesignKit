---
status: done
type: feature
priority: 2
size: l
created: 2026-12-11
updated: 2026-12-11
branch: claude/project-thread-xxu51g
pr: 152
plan: archive/plans/2026-12-09-phosphor-rollout.md
---
# Phosphor by default in DesignKit 9.0.0

Why: the owner chose Phosphor for every app (docs/decisions/2026-12-09-phosphor-icons.md), and
all three apps now set it themselves: Platina in its PR 21, Tenra in its #183 and Dalada in its
#91, each on DesignKit 8.32.0 or earlier. Apple's symbols as the default now only cost a new app
or extension a line it can forget, and an app can still draw a symbol through the system by name
without the lint stopping it. This is Task 11 of the rollout plan.

Done when:
- `DesignKitTheme.symbols` defaults to `.phosphor` in 9.0.0; `.apple` stays a choice;
- the lint's `system-symbol` rule is an error, not a warning;
- the `symbols` rewrites are part of `scripts/migrations/9.0.0.json`, so `migrate.py --from 8 --to 9`
  runs them;
- docs/migration-9.0.md has a Phosphor section: what changes, what an app or extension that
  does not link `DesignKitPhosphor` sees, and how to keep `.apple`;
- the release note is a major (`bump: major`, `version: 9.0.0`) with the Phosphor change under
  `### Changed` and `### Migration`;
- CI is green on the package, Gallery, snapshots, Dalada, Tenra and Platina.

Notes: the major starts only when the owner says so; it ships with the colour removals already
planned for 9.0.0 (docs/migration-9.0.md). Do docs/archive/backlog/2026-12-11-phosphor-leftovers.md
first, or at least its migrate.py and lint gaps, because 9.0.0 turns the rule into an error. The
websites on shadcn/ui take the same set (`@phosphor-icons/react`) in their own repositories, by
separate tasks.
