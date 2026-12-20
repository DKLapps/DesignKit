---
bump: patch
---
The live 3D medal and cup show again: 9.11.0 drew them as black squares.

### Changed
- `UnlockMedal` and `TrophyCup` (live): the object stays hidden until its 3D scene is built, and only then spins in, so building it no longer stalls the spin.
- Still medals and cups (`isLive: false`, shelves) are drawn from the same meshes by a small renderer on the CPU, away from the main thread, instead of RealityKit's off-screen renderer.
- `UnlockMedal`: the rays are Core Animation gradients turned by Core Animation, so the app does no work for them on any frame, while a page scrolls too.
- `TrophyModels.prepare(systemImages:)` builds the studio light, both objects' meshes and the symbols' decals, and no longer renders anything.

### Fixed
- `UnlockMedal` and `TrophyCup`: a live object no longer shows as a black square. Build 221 ran RealityKit's off-screen renderer for the stills beside the live view; nothing but the live view uses RealityKit now.
