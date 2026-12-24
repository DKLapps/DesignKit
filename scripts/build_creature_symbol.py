#!/usr/bin/env python3
"""CreatureGlyph → custom symbols in DesignComponents' asset catalog: `designkit.creature` (the
sphere of particles), `designkit.creature.drop`, `.slime`, `.aquarium` and `.spark`.

A tab's label shows a symbol image the way it shows Apple's: sized to the text and in the
column the bar keeps for symbols, so the sidebar of an iPad or a Mac lines it up with the
other tabs. A plain image (CreatureGlyph.templateImage) has its own size and no column, so it
stood out of the line. The symbol is the glyph's own geometry, read from CreatureGlyphMetrics
in CreatureGlyph.swift, drawn on Phosphor's 256-unit grid in its 208-unit area, so it sizes
like the Phosphor tabs beside it (build_symbols.template, Regular at the three scales).

    pip install svgelements==1.9.6
    python3 scripts/build_creature_symbol.py            # writes the symbol set
    python3 scripts/build_creature_symbol.py --check    # fails when it is out of date
"""
from __future__ import annotations

import argparse
import math
import re
import sys
from pathlib import Path as FilePath

from svgelements import Path

sys.path.insert(0, str(FilePath(__file__).resolve().parent))
import build_symbols  # noqa: E402

ROOT = build_symbols.ROOT
GLYPH = ROOT / "Sources" / "DesignComponents" / "Media" / "CreatureGlyph.swift"
CATALOG = ROOT / "Sources" / "DesignComponents" / "Resources" / "Symbols.xcassets"
NAME = "designkit.creature"        # .drop, .slime, .aquarium and .spark follow it
SIDE = 208.0          # Phosphor's drawing area on its 256-unit grid
CENTER = 128.0


def metrics() -> dict[str, float]:
    text = GLYPH.read_text(encoding="utf-8")
    found = dict(re.findall(r"static let (\w+)(?:: CGFloat)? = ([0-9.]+)", text))
    return {key: float(value) for key, value in found.items()}


def circle(cx: float, cy: float, r: float) -> str:
    """Clockwise (on a y-down page)."""
    return (f"M{cx - r} {cy} A{r} {r} 0 1 1 {cx + r} {cy} "
            f"A{r} {r} 0 1 1 {cx - r} {cy} Z")


def stadium_hole(cx: float, cy: float, width: float, height: float) -> str:
    """A rounded eye, counter-clockwise, so it cuts a hole under either fill rule."""
    r = width / 2
    x0, x1 = cx - r, cx + r
    top, bottom = cy - height / 2 + r, cy + height / 2 - r
    return (f"M{x0} {top} L{x0} {bottom} A{r} {r} 0 0 0 {x1} {bottom} "
            f"L{x1} {top} A{r} {r} 0 0 0 {x0} {top} Z")


def creature_path() -> Path:
    m = metrics()
    parts = [circle(CENTER, CENTER, SIDE * m["coreDiameter"] / 2)]
    ring, dot = SIDE * m["ringRadius"], SIDE * m["dotDiameter"]
    count = int(m["dotCount"])
    for index in range(count):
        angle = index / count * 2 * math.pi
        parts.append(circle(CENTER + ring * math.cos(angle), CENTER + ring * math.sin(angle), dot / 2))
    eye_width, eye_height = SIDE * m["eyeWidth"], SIDE * m["eyeHeight"]
    offset, lift = SIDE * m["eyeOffset"], SIDE * m["eyeLift"]
    for sign in (-1, 1):
        parts.append(stadium_hole(CENTER + sign * offset, CENTER - lift, eye_width, eye_height))
    return Path(" ".join(parts))


def drop_path() -> Path:
    """A ball with its eyes and a glint cut out."""
    m = metrics()
    parts = [circle(CENTER, CENTER, SIDE * m["dropDiameter"] / 2)]
    for sign in (-1, 1):
        parts.append(stadium_hole(CENTER + sign * SIDE * m["dropEyeOffset"], CENTER + SIDE * m["dropEyeDrop"],
                                  SIDE * m["dropEyeWidth"], SIDE * m["dropEyeHeight"]))
    # The glint: a stadium along the edge at the upper left, counter-clockwise.
    at = CENTER - SIDE * m["glintRadius"] * math.sqrt(0.5)
    r = SIDE * m["glintWidth"] / 2
    half = SIDE * m["glintLength"] / 2 - r
    a = math.sqrt(0.5)
    along, across = (a, -a), (a, a)

    def point(s: float, t: float) -> str:
        return f"{at + along[0] * s + across[0] * t} {at + along[1] * s + across[1] * t}"

    parts.append(f"M{point(-half, r)} L{point(half, r)} A{r} {r} 0 0 0 {point(half, -r)} "
                 f"L{point(-half, -r)} A{r} {r} 0 0 0 {point(-half, r)} Z")
    return Path(" ".join(parts))


def outline(name: str) -> str:
    """One of the glyph's outlines: a start and cubic curves."""
    text = GLYPH.read_text(encoding="utf-8")
    listed = re.search(name + r": \[CGFloat\] = \[(.*?)\]", text, re.S)
    numbers = [float(n) for n in re.findall(r"[0-9.]+", listed.group(1))]
    points = [f"{CENTER + (x - 0.5) * SIDE} {CENTER + (y - 0.5) * SIDE}"
              for x, y in zip(numbers[::2], numbers[1::2])]
    return f"M{points[0]} " + " ".join(f"C{' '.join(points[i:i + 3])}" for i in range(1, len(points), 3)) + " Z"


def body_path(body: str) -> Path:
    """A body's outline with its eyes cut out."""
    m = metrics()
    parts = [outline(f"{body}Outline")]
    for sign in (-1, 1):
        parts.append(stadium_hole(CENTER + sign * SIDE * m[f"{body}EyeOffset"],
                                  CENTER + (m[f"{body}EyeHeightAt"] - 0.5) * SIDE,
                                  SIDE * m["eyeWidth"], SIDE * m["eyeHeight"]))
    return Path(" ".join(parts))


def build() -> dict[str, str]:
    files = dict(build_symbols.CATALOG_CONTENTS)
    for name, path in (
        (NAME, creature_path()),
        (f"{NAME}.drop", drop_path()),
        (f"{NAME}.slime", body_path("slime")),
        (f"{NAME}.aquarium", body_path("aquarium")),
        (f"{NAME}.spark", body_path("spark")),
    ):
        svg = build_symbols.template(name, {weight: path for weight in build_symbols.WEIGHTS},
                                     build_symbols.FILL_WEIGHTS)
        svg = svg.replace("generated by scripts/build_symbols.py from Phosphor (MIT)",
                          "generated by scripts/build_creature_symbol.py from CreatureGlyph")
        files.update(build_symbols.symbol_set(name, svg))
    return files


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail when the symbol set is out of date")
    args = parser.parse_args(argv)
    files = build()
    if args.check:
        if build_symbols.on_disk(CATALOG) != files:
            print("The creature symbol is out of date: run python3 scripts/build_creature_symbol.py",
                  file=sys.stderr)
            return 1
        print(f"{NAME}, .drop, .slime, .aquarium, .spark: up to date")
        return 0
    build_symbols.write(CATALOG, files)
    print(f"wrote {NAME}, .drop, .slime, .aquarium and .spark to {CATALOG.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
