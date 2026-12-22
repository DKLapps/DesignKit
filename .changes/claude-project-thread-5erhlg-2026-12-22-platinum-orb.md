---
bump: minor
---
A platinum `TrophyCup` is a trophy of its own: a glowing glass orb held by curved blades, so it no longer looks like the silver cup.

### Changed
- `TrophyCup(tier: .platinum)`, live and still (and so a platinum cup on `TrophyShelf(style: .cup)`), is a glass orb lit from inside (deep blue at its edge, bright cyan in its middle, a slow nebula and stars, a white rim, the symbol glowing on its front) held by four curved metal blades on a round stepped base, about 6 000 triangles, with a blue glow behind it. Bronze, silver and gold keep the fluted cup.

### Gallery and tooling
- The live renderer's shader and the still renderer draw the orb the same way; unit tests check its meshes and draw it on the GPU and on the CPU.
