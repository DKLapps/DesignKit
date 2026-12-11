---
status: in-progress
kind: design
created: 2026-12-11
updated: 2026-12-11
approved: 2026-12-11
tasks: [2026-12-11-icon-style-pilot]
---
# DesignKit's own icon style: a pilot

The owner asked on 2026-12-11 whether DesignKit can have icons of its own instead of Phosphor,
after a look at the icon-design skill (github.com/Jaksenc/icon-design, MIT): a set of rules
for drawing icons as SVG, an audit script (`icon_tool.py audit`) and a light and dark review
sheet. The skill draws nothing by itself: the agent writes the paths. The owner chose a pilot
of 20 to 30 icons, seen in the Gallery beside Apple's and Phosphor's, before any decision on a
whole set.

## The style

- Phosphor's 256-unit grid and drawing area, so the symbols size and sit on the text as the
  Phosphor ones do (`scripts/build_symbols.py`'s template and sizing).
- Line icons drawn once as centre lines, round caps and joins, 18 units at Regular (Phosphor's
  regular is 16), outer corners of 24 to 28 units, small details as round dots.
- Nine true weights: each weight is its own stroke of the same centre lines, Ultralight 6 to
  Black 32 units, where Phosphor has four line weights.
- No filled set in the pilot.

## How it is built

- Sources: `Icons/pilot/source/<Apple name>.svg`, centre lines at `stroke-width="18"`; the
  skill's `icon_tool.py audit --use-size 24` passes on them with no finding.
- `scripts/build_pilot_icons.py` strokes each source at the nine widths (skia-pathops), unites
  the outlines and writes `dk.<Apple name>` symbol sets into the Gallery's
  `Assets.xcassets/Pilot` with `build_symbols.template`. About 70 KB a symbol in the catalog.
- The Gallery's Foundations, Icons, "Own style (pilot)": the 24 icons beside Apple's and
  Phosphor's at the page's weight, scale and text, in labels and on row tiles. The package and
  the apps do not see the pilot.

## What a whole set would take

Phosphor covers 478 distinct icons in `Icons/phosphor/symbols.json`. With this pipeline a
whole set is one centre-line drawing per icon plus a filled drawing per icon, about 950
drawings, drawn and reviewed in batches of 30 to 50 over several sessions, then a
`DesignKitTheme.symbols` case and the build of `build_symbols.py` from these sources. The cost
is session time and the owner's review of each batch, not a paid API.

## Open questions for the owner

- Keep the look as is, or give it a trait of its own (an opening in closed outlines, a corner
  cut, dots for details everywhere)?
- Stroke at Regular: 18 units, or Phosphor's 16?
- Go on to a whole set, to the 80 names Phosphor lacks only, or stop at the pilot?
