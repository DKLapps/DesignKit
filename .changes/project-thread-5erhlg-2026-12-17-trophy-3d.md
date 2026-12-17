---
bump: minor
---
The medal and the trophy cup as real 3D objects, next to the drawn ones, to measure which is better.

### Added
- `TrophyRendering` and `rendering:` on `UnlockMedal` and `TrophyCup`: `.model` makes the object a real 3D one in RealityKit, the same shapes turned on a lathe in code, physically based metal of the tier and a lacquered plinth lit by a studio made in code, the symbol a decal on the front. No model files: the package grows only by its code and RealityKit is part of iOS. Touch, spin in, toss, tilt and Reduce Motion work as on the drawn objects. `.drawn` stays the default.
- `TrophyModelStats.shared`: how long the last 3D object took to build, whether it reused what an earlier one built, and its triangles.

### Gallery and tooling
- Media: the `UnlockMedal` and `TrophyCup` pages switch between drawn and 3D and have a "Measure drawn vs 3D" sheet that runs each through its spin in on the device and shows build time, frames, missed frames, CPU and memory. Unit tests of the 3D meshes.
