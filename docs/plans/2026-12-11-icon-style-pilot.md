---
status: approved
kind: design
created: 2026-12-11
updated: 2026-12-13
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
- Drawn once as centre lines, round caps and joins, 18 units at Regular (Phosphor's regular is
  16), outer corners of 24 to 28 units, small details as round dots.
- Tint (the owner's choice of 2026-12-12, after "too plain" on the third build and Hugeicons'
  Bulk and Twotone as references): two layers, a light body (the template's secondary layer)
  under its details in full ink (the primary layer), drawn as Bulk is: the body a solid shape
  with no outline of its own, the details laid straight over it with no gap (the owner's review
  of the fourth build, 2026-12-13: a dark outline, a white gap and then the fill read as
  crooked). The house light under a dark door, the pie light with its slice solid, the calendar
  under a dark band. Each path's `data-tint` role says where it goes: `body` (stroked and
  filled, light), `faint` (stroked, light: the lens), `line` (stroked, ink), `solid` (stroked
  and filled, ink), `skip`. Hierarchical paints the body lighter, palette in a second colour,
  monochrome all in one. `heart` and `star` are one light layer; `plus`, `xmark` and
  `checkmark` are one layer of ink.
- Nine true weights: each weight is its own stroke of the same centre lines, Ultralight 6 to
  Black 32 units, where Phosphor has four line weights.
- A thinner line at larger scales: the large scale strokes 82% of the width, the medium 94%
  (the owner's ask of 2026-12-11, after the first TestFlight build).
- A filled set from the same lines (the owner's ask of 2026-12-11): each path of a source has a
  role (`data-fill`: body, line, cut, split, hole, cutline, gap, skip), painted in the
  source's order; the script fills the bodies and
  cuts the details out of them, in the nine weights too. `plus`, `xmark`, `checkmark` and
  `magnifyingglass` have none, as Apple's have none.

## Drawing rules

The owner's review of the second build (2026-12-12) found flaws in the filled set: a sliver of
the outline left beside a cut (the pencil's band, the house's door, the card's stripe), parts of
the pie that ran together, a back figure that showed through the front one (`person.2`), an
arrow whose head broke on the box (`square.and.arrow.up`). Every icon is drawn to these rules,
and the review sheet (`build_pilot_icons.py --sheet`) shows each one, outline and fill, at 24 px
and enlarged at the small, medium and large scales and at Black, on light and dark, before a
change is pushed.

1. A cut that meets the outline goes through it (`split`), and an open hole opens through the
   edge (a door through the base): no sliver thinner than the stroke is left anywhere.
2. Separate parts keep a gap of at least the Regular stroke in the outline and in the fill (the
   pie's slice stands 36 units off).
3. Details stay apart at every weight up to Black: spacing at least the Black stroke plus 4
   units (32 + 4: the fork's tines 36 apart, the share arrow's head clear of the box).
4. A figure behind another is cut by a halo of the front one (`gap`), and the front one is
   painted after it: the source is in painting order.
5. A line that leaves a body changes colour where it crosses it (`cutline`: cut inside,
   painted outside) and is listed before anything painted over it, so nothing toggles twice.
6. Each icon is checked against Apple's and Phosphor's of the same name on the Gallery's
   Icons page, in both sets.

## How it is built

- Sources: `Icons/pilot/source/<Apple name>.svg`, centre lines at `stroke-width="18"`, each
  path with its fill role; the skill's `icon_tool.py audit --use-size 24` passes on them with no
  finding.
- `scripts/build_pilot_icons.py` strokes each source at the nine widths (skia-pathops), paints
  the tint roles into two layers and writes `dk.<Apple name>` symbol sets into the Gallery's
  `Assets.xcassets/Pilot` with `build_symbols.template` (a drawing per scale, `layers:` writes
  the hierarchical, palette and monochrome annotations of template 3.0), and
  `dk.<Apple name>.fill` from the fill roles. About 65 KB a symbol set in the catalog.
- The Gallery's Foundations, Icons, "Own style (pilot)": the 24 icons beside Apple's and
  Phosphor's at the page's weight, scale and text, in labels and on row tiles, in hierarchical,
  palette or monochrome rendering. The package and the apps do not see the pilot.

## Animation

The owner asked on 2026-12-11 that the set be ready for animation (docs/motion.md §4: every
DesignKit symbol effect, by meaning).

- Effects on the whole symbol (Bounce, Wiggle, Breathe, Pulse, Scale, Appear and Disappear,
  Replace) play on a custom symbol as on Apple's: the pilot's static templates take them already,
  as Phosphor's do.
- Draw On and Draw Off (SF Symbols 7, `.drawOnAppear`) need draw data: each path's direction and
  guide points, set in a template of SF Symbols 7's format. Phosphor's icons are outlines and have
  none. Ours are centre lines in drawing order, which is that data, so the script can write it.
  Before the whole set: the template's draw annotations are to be checked (SF Symbols 7 exports a
  sample) and shown on a few pilot icons in the Gallery.
- Effects by layer, variable colour (`.symbolPulse(.working)`) and hierarchical colour need
  layers. The tint roles give them (the fourth build): the body one layer, the details another;
  an icon that fills in steps (a signal, a volume) would have a layer per step.
- Magic Replace between an outline and its fill (`.symbolMagicReplace()`): the names are
  `dk.<name>` and `dk.<name>.fill`, as Apple's pairs; to be checked in the Gallery with the layers.

## What a whole set would take

Phosphor covers 478 distinct icons in `Icons/phosphor/symbols.json`. With this pipeline a
whole set is one centre-line drawing per icon with its fill and tint roles, about 480 drawings
(the filled set comes from them), drawn and reviewed in batches of 30 to 50 over several sessions, then a
`DesignKitTheme.symbols` case and the build of `build_symbols.py` from these sources. The cost
is session time and the owner's review of each batch, not a paid API.

## The owner's review

- 2026-12-11, first build: the style is liked as it is; the line is to be a little thinner at
  large sizes, and a filled set is wanted. Both done in the second build.
- 2026-12-12, second build: the filled set's flaws above; fixed by the drawing rules, the
  painting order and the run-on cuts and holes.
- 2026-12-12, third build: better, but the icons are too plain. Five directions were mocked
  (icons/style-directions.png and -2.png in the project files); the owner chose D, Tint.
- 2026-12-12, fourth build (196, Tint with a gap around dark outlines): crooked; redrawn as
  Bulk is, solid light bodies and dark details with no gap.
- 2026-12-13, fifth build (197, Bulk): better; the house's, tent's and people's bottom edge was
  broken (doors through the base, round caps under the shoulders) and the car too plain. Doors
  now stand on a sill of at least the Regular stroke in both sets, figures are closed shapes on
  one baseline, the car is drawn from the side (cabin, two windows, wheels).
- 2026-12-13, sixth build (198): better, but postponed; Phosphor stays. The pilot stays in
  the Gallery as it is until the owner returns to it.
- When resumed: the owner looks at the Tint build; if it is liked, the whole set is drawn and replaces
  Phosphor, with animation planned in (above). Nothing of the whole set starts before that
  answer.
