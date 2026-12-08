---
status: done
type: feature
priority: 3
size: m
created: 2026-11-26
updated: 2026-12-08
branch: claude/focused-noether-pwdn1m
---
# An exit motion: AppMotion.exit

Benchmark round 4 (Astryx), candidate 14 in [benchmark.md](../../benchmark.md). Astryx has its own curve and duration for leaving (175 ms, accelerating, no bounce) and a rule: a tooltip and a menu vanish at once, leaving retraces the entrance. Here the springs were by purpose and there was none for leaving. Proposed: `AppMotion.exit` and a section in motion.md.

Done: `AppAnimation.exit` (0.2 s, accelerating, no bounce; the springs live on `AppAnimation`, so the token does too), `MotionBudget.exit`, `.exitsQuickly()` on any transition, the banner over the app leaves on it; the rules in docs/motion.md, "Leaving".
