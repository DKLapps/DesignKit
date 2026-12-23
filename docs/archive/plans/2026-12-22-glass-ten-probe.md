---
status: done
kind: design
created: 2026-12-22
updated: 2026-12-23
approved: 2026-12-22
tasks: [2026-12-22-glass-ten-probe]
---
# Glass Ten: a probe on a phone

## What

Ten keeps its character: the swarm, the moods, the eyes. The body becomes a drop of clear glass:
soft lights in the mood's colours go round inside it, their light bends at the wall into a thin
rainbow, the swarm runs behind the glass, larger where it is far and pressed at the edge. A touch
dents it and the lights come to the finger, a tap sends a ripple, a coin falls in and the swarm
draws ₸.

The owner chose it on 2026-12-22 among four bodies, then among two kinds of glass, on a web page,
and the same day three skins on the same base, each clearly another thing:

- **Aquarium**: a round bowl with Ten's face on the glass. The water sloshes, a goldfish swims
  under the face, comes to a finger and chases the coin down; up to four coins stay on the sand.
- **Slime**: a heavy dome of jelly that has run over the floor. The coin sinks in and melts.
- **Spark**: a living flame with no glass. Its height is the mood's; the coin burns.

## How the probe is built

`Gallery/Gallery/Experiments`, none of it in the package:

- `DropShader`: the Metal source. One pass for the glass (a sphere marched as a soft distance
  field, up to 30 steps, three refracted rays, seven lights), one draw of point sprites for the
  swarm. Compiled on the device, so the apps' `.metallib` stays as it is.
- `TankShader`, `SlimeShader`, `SparkShader`: a skin's own shape and material; everything else of
  the source is shared, and each skin compiles by itself at its first use.
- `DropModel`: the springs, the moods, the swarm; the same numbers as the web page. `DropSkin`:
  what differs between the bodies. `DropWater`: the bowl's water, fish and coins.
- `DropFace`: today's face, copied from `ParticleCreatureFace` because it is internal, drawn as
  vectors over the glass so it is sharp at any resolution of the body.
- `DropRenderer`, `DropView`: an `MTKView` with a clear layer, as the trophies have.
- `DropMeter`, `DropScreen`: the numbers, the run, the screen.

Under Reduce Motion and at avatar sizes it is a still picture.

## What decides

At 300 pt, 2x, on the owner's iPhone, a run of 5 minutes unplugged:

| | Go | Make it cheaper first | No |
|---|---|---|---|
| Frames a second | 58 and more | 50 to 58 | under 50 with everything cheaper |
| Heat | Normal or Warm | Hot by the end | Hot in the first minutes |
| Processor against today's Ten | the same or less | up to 1.5 times | more |

The GPU's time a frame explains the rest: iOS slows the GPU down when it has little to do, so a
few milliseconds at a steady 60 are not a warning by themselves; more than 8 ms is.

Cheaper, in this order: the glass at 1.5x, 30 frames at rest, one ray instead of three, half the
swarm.

The skins are measured the same way. By a count of the work a pixel takes, against the Drop: the
Aquarium about 1.2, the Spark 1.6, the Slime 1.9.

## After

If it goes: a component with a skin (`ParticleCreature`'s moods and API, the drop as its body),
the shader in `Shaders/`, the original face, and the sizes of the app as still pictures. The skins
that pass follow it, the Aquarium first.

## What came of it

The owner's phone, 2026-12-23, the Drop in light: 60 frames a second, the GPU 2.7 ms a frame, heat
Normal, the processor 65 % of a core. Go: the bodies are `ParticleCreature`'s
([decision](../../decisions/2026-12-23-creature-bodies.md)). The processor's share was the face, redrawn
by CoreGraphics at 3x sixty times a second; the component draws it on the GPU and rests at 30.
