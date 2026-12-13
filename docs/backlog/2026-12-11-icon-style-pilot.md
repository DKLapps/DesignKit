---
status: blocked
type: research
priority: 2
size: m
created: 2026-12-11
updated: 2026-12-13
plan: plans/2026-12-11-icon-style-pilot.md
branch: claude/project-thread-4cow77
needs-owner: "look at the Tint style (light body, dark details) in the Gallery's TestFlight build; if liked, the whole set replaces Phosphor"
---
# A pilot of DesignKit's own icon style

Why: DesignKit draws its symbols in Phosphor, a set other products use too. The owner wants to
see whether DesignKit can have icons of its own before deciding on a whole set.

Done when:
- 24 icons in the pilot style are symbols in the Gallery, in nine weights, in two layers (Tint),
  with a filled set and a thinner line at the large scale, beside Apple's and Phosphor's on the Icons page;
- the sources pass `icon_tool.py audit` with no finding;
- the owner has chosen what comes next (the plan's open questions), written in the plan.

Notes: the pilot style and pipeline are in the plan. The analysis of the icon-design skill
(rules and an audit script, the agent draws the paths) is in the plan's first paragraph.
