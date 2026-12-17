---
bump: patch
---
The 3D medal and cup from 9.9.0, fixed after the first look on a device.

### Fixed
- `rendering: .model`: the symbol shows on the medal and the cup (it was drawn as an icon tile, so the decal came out a dark disc).
- `rendering: .model`: the metal is bright. The studio the metal reflects is a light room with soft boxes and two dark flags for contrast; the old room was read as sRGB and lit the metal almost black.
- `rendering: .model`: lighter. The cup is about 10 000 triangles (111 000 before) and the coin about 4 000 (33 000 before): the flutes are in the light only, not the mesh, and the curves have fewer steps. Their points and light are worked out away from the main thread.

### Gallery and tooling
- "Measure drawn vs 3D" also shows how long the 3D object takes to appear and the longest frame of each run, the freeze you feel.
