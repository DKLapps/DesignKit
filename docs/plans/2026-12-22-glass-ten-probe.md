---
status: approved
kind: design
created: 2026-12-22
updated: 2026-12-22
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

The owner chose it on 2026-12-22 among four bodies, then among two kinds of glass, on a web page.

## How the probe is built

`Gallery/Gallery/Experiments`, none of it in the package:

- `DropShader`: the Metal source. One pass for the glass (a sphere marched as a soft distance
  field, up to 30 steps, three refracted rays, seven lights), one draw of point sprites for the
  swarm. Compiled on the device, so the apps' `.metallib` stays as it is.
- `DropModel`: the springs, the moods, the swarm; the same numbers as the web page.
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

## After

If it goes: a component with a skin (`ParticleCreature`'s moods and API, the drop as its body),
the shader in `Shaders/`, the original face, and the sizes of the app as still pictures. The owner
wants more skins on the same base (2026-12-22): a spark that is clearly another thing, a jelly
slime, a round aquarium with a fish.

## Open questions

- The owner's numbers and impression from the phone.
