---
status: done
type: feature
priority: 3
size: m
created: 2026-11-26
updated: 2026-12-08
branch: claude/focused-noether-pwdn1m
---
# The assistant's list of actions

From CLAUDE.md "What is next" (2026-11-24): a component for the list of actions an assistant took, once Tenra shows one.

Done in vNext as `ActionLog` and `ActionLogSkeleton` (docs/design-system.md, Assistant): the steps
come in while the work runs, then fold into one line that opens them. Tenra's Ten can show its
steps under a reply with it, Platina's Plati the steps of a walkthrough it builds.
