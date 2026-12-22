---
bump: minor
---
A platinum `TrophyCup` is a trophy of its own, a glowing glass orb held by curved blades, and the medal and cup are lit like Apple Fitness's medals: light to shade across the face, the medal's metal with a fine grain.

### Changed
- `TrophyCup(tier: .platinum)`, live and still (and so a platinum cup on `TrophyShelf(style: .cup)`), is a glass orb lit from inside (deep blue at its edge, bright cyan in its middle, a slow nebula and stars, a white rim, the symbol glowing on its front) held by four curved metal blades on a round stepped base, about 6 000 triangles, with a blue glow behind it. Bronze, silver and gold keep the fluted cup.
- `UnlockMedal` no longer runs a `.shine` sweep when it lands: the metal's own light is the shine.
- `UnlockMedal` and `TrophyCup`, live and still: the studio they reflect has a soft light behind the camera, bright up left and dark down right, so a face turned to the viewer goes from light to shade across it instead of one flat grey. The medal's metal has a fine grain (its light varies by up to 12 % over 240 grains across it) that turns with it; the cup stays polished.

### Gallery and tooling
- The live renderer's shader and the still renderer draw the orb and the grain the same way, and the still renderer reads the studio between its four nearest pixels as the shader does; unit tests check the orb's meshes and draw it on the GPU and on the CPU.
