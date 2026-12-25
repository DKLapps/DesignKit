---
status: done
type: bug
priority: 3
size: s
created: 2026-12-23
updated: 2026-12-25
branch: claude/designkit-small-bugs-upo019
pr: PRNUM
---
# A currency's sign in a small creature is hard to read

Why: a coin shows its currency's sign with a third of the swarm. In a small hero, and in the
Slime and the Aquarium at any size, that is 30 to 90 dots: ₸ has bars of its own and reads, €, $
and ₽ are sampled from a drawn letter and come out as a cluster.

Done when:
- €, $, ₽ and ₸ can be told apart in every body in a 100 pt hero (a snapshot of the four).

Notes: `CreatureGlassModel.spell(_:)`. The points could follow the middle of the letter's strokes,
as `largeTenge` does by hand, in place of filling them.
