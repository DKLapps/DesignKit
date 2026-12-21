---
bump: patch
---
The live 3D medal and cup no longer go through anything but their own scene, to end the black square build 223 still showed on a device.

### Changed
- The live medal and cup lean with the phone from the tilt sensor's own updates instead of a RealityKit frame update subscription, and their view is no longer hidden by opacity until it is built.
- `TrophyModels.prepare(systemImages:)` works out only the CPU side ahead (the studio's pixels, the mesh points, the symbols' pictures); the RealityKit resources are made inside the first `RealityView` that needs them.

### Fixed
- The live `UnlockMedal` and `TrophyCup` showed as a black square on a device (builds 221 and 223).

### Gallery and tooling
- The UnlockMedal page has a "Check 3D" sheet: bare `RealityView`s side by side, each adding one thing the live medal does, then the medal and the cup, on a coloured ground, so a device shows which one turns black.
