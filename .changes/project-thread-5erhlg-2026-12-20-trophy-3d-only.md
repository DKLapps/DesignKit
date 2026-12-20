---
bump: minor
---
The medal and the cup are 3D only, and they no longer stall: the lean with the phone runs inside RealityKit, the rays turn without a blur, and a shelf shows pictures rendered once.

### Added
- `TrophyModels.prepare(systemImages:)`: builds the 3D objects' studio light, meshes and symbol decals and renders one of each, so their materials are compiled before the first one opens.
- `TrophyModelStats`: `stills` and `lastStill`, what the still pictures cost.

### Changed
- `UnlockMedal` and `TrophyCup` are always 3D: a live one is a RealityKit object, a still one (`isLive: false`, a shelf) a picture rendered once from it off screen and kept. The drawn 2D objects are gone.
- `UnlockMedal`: the rays are one soft angular gradient turned by a repeating animation, no longer a blurred shape redrawn every frame.
- The lean with the phone is applied by the 3D scene's own frame update, so SwiftUI no longer redraws the object 60 to 120 times a second while it leans.
- The meshes are made by RealityKit's asynchronous initialiser, and objects that open together share one build of the meshes and the studio light.

### Deprecated
- `TrophyRendering` and the `rendering:` parameter of `UnlockMedal` and `TrophyCup`: there is nothing to choose. Drop `rendering:`.

### Migration
- Drop `rendering:` from `UnlockMedal(...)` and `TrophyCup(...)`; `.drawn` is now 3D too.
- Call `TrophyModels.prepare()` on a screen that may soon unlock something, so the first medal or cup opens without a pause.

### Gallery and tooling
- The UnlockMedal and TrophyCup pages lose the Rendering control and the "in 3D" cases; "Measure 3D" times the live object twice and a shelf of six pictures. While a moment or the measuring sheet covers a page, its own object is a still picture, so two 3D views never run at once.
- Snapshot tests show the still pictures of the medal and the cup.
