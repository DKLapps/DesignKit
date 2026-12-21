---
bump: patch
---
The live 3D medal and cup are drawn by DesignKit's own small Metal renderer instead of RealityKit, whose view stayed an opaque black square on a device.

### Changed
- A live `UnlockMedal` and `TrophyCup` are drawn by one shared Metal pipeline into a clear `MTKView`, lit exactly as their still pictures (the same meshes, studio and symbol), with 4x multisampling. A frame is drawn only when the object turns (the spin in, a drag, a toss, the phone's lean) and none while it rests, so a resting medal costs nothing and scrolling past it redraws nothing.
- `TrophyModels.prepare(systemImages:)` works out the meshes, the studio for each tier and the symbols' masks away from the main thread; the first live object only uploads them.
- Where Metal or the compiled shaders are missing, a live object shows its still picture.

### Fixed
- The live medal and cup showed as a black square on a device (builds 221 to 225).

### Gallery and tooling
- `Shaders/Trophy.metal` joins the compiled shader library; a unit test draws the live medal and cup on the GPU and checks that the object is lit and the corners are clear.
- The "Check 3D" sheet is gone; "Measure 3D" measures the Metal object.
