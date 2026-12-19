---
bump: minor
---
A softer light behind the medal and the cup, a clean entrance for the cup, and brighter 3D metal.

### Changed
- `UnlockMedal`: the halo is larger and fades out with no edge; the rays are thinner, softer and fainter, and fade in from the medal and out at their ends.
- `TrophyCup`: no band of light sweeps across the cup when it lands (it showed the square it was drawn in); its glow is larger and fades out with no edge.
- `rendering: .model`: the metal is brighter (a lighter base tone and a brighter studio).

### Fixed
- `UnlockMedal` and `TrophyCup`: the object is no longer put up anew when it lands, so a 3D one is not built twice and no second copy shows for a moment.
