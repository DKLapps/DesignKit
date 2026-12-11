#!/usr/bin/env python3
"""The icon style pilot (docs/plans/2026-12-11-icon-style-pilot.md): DesignKit's own line icons,
drawn once as centre lines, become custom symbols in nine true weights for the Gallery.

Each `Icons/pilot/source/<Apple name>.svg` is a 256-unit drawing of centre lines (Phosphor's
grid, so the symbols size like Phosphor's), stroked at 18 units with round caps and joins. The
script strokes every centre line at each weight's width (Ultralight 6 to Black 32), unites the
outlines and writes a static template, `dk.<Apple name>`, with `build_symbols.template`, so the
symbols sit on the text like the Phosphor ones. As each weight is its own stroke of the same
lines, all nine weights differ, as Apple's do, where Phosphor has four.

The symbols go into the Gallery's asset catalog only (Gallery/Gallery/Assets.xcassets/Pilot):
the package and the apps do not see the pilot.

    pip install svgelements==1.9.6 skia-pathops==0.9.2
    python3 scripts/build_pilot_icons.py            # writes the symbol sets
    python3 scripts/build_pilot_icons.py --check    # fails when they are out of date
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path as FilePath

import pathops
from svgelements import Arc, Close, CubicBezier, Line, Move, Path, QuadraticBezier

sys.path.insert(0, str(FilePath(__file__).resolve().parent))
import build_symbols  # noqa: E402

ROOT = build_symbols.ROOT
SOURCES = ROOT / "Icons" / "pilot" / "source"
CATALOG = ROOT / "Gallery" / "Gallery" / "Assets.xcassets" / "Pilot"
PREFIX = "dk"

# Stroke width in 256-unit grid units per weight; Regular is the sources' 18.
STROKES = {
    "Ultralight": 6.0, "Thin": 9.0, "Light": 13.0, "Regular": 18.0, "Medium": 21.0,
    "Semibold": 24.0, "Bold": 27.0, "Heavy": 29.5, "Black": 32.0,
}


def centre_lines(svg_file: FilePath) -> pathops.Path:
    """The source's paths as one pathops path, arcs and quadratics as cubics."""
    result = pathops.Path()
    for segment in build_symbols.read_path(svg_file).segments():
        if isinstance(segment, Move):
            result.moveTo(segment.end.x, segment.end.y)
        elif isinstance(segment, Close):
            result.close()
        elif isinstance(segment, Line):
            result.lineTo(segment.end.x, segment.end.y)
        elif isinstance(segment, CubicBezier):
            c1, c2, end = segment.control1, segment.control2, segment.end
            result.cubicTo(c1.x, c1.y, c2.x, c2.y, end.x, end.y)
        elif isinstance(segment, QuadraticBezier):
            result.quadTo(segment.control.x, segment.control.y, segment.end.x, segment.end.y)
        elif isinstance(segment, Arc):
            for cubic in segment.as_cubic_curves():
                c1, c2, end = cubic.control1, cubic.control2, cubic.end
                result.cubicTo(c1.x, c1.y, c2.x, c2.y, end.x, end.y)
        else:
            raise SystemExit(f"{svg_file}: unexpected segment {segment!r}")
    return result


class _Data:
    """A pen that writes path data."""

    def __init__(self) -> None:
        self.parts: list[str] = []

    def _xy(self, *points) -> str:
        return " ".join(f"{build_symbols.number(x)} {build_symbols.number(y)}" for x, y in points)

    def moveTo(self, p):
        self.parts.append("M" + self._xy(p))

    def lineTo(self, p):
        self.parts.append("L" + self._xy(p))

    def curveTo(self, *points):
        self.parts.append("C" + self._xy(*points))

    def qCurveTo(self, *points):
        # TrueType style: between two off-curve points lies an implied on-curve midpoint.
        *controls, end = points
        if end is None:  # a closed contour of off-curve points only, as a round dot
            def middle(a, b):
                return ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            end = middle(controls[-1], controls[0])
            self.parts.append("M" + self._xy(end))
        for index, control in enumerate(controls):
            if index + 1 < len(controls):
                following = controls[index + 1]
                target = ((control[0] + following[0]) / 2, (control[1] + following[1]) / 2)
            else:
                target = end
            self.parts.append("Q" + self._xy(control, target))

    def closePath(self):
        self.parts.append("Z")

    def endPath(self):
        pass


def outline(lines: pathops.Path, width: float) -> Path:
    """The centre lines stroked at `width`, overlaps united into one fill."""
    stroked = pathops.Path(lines)
    stroked.stroke(width, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4)
    stroked.convertConicsToQuads()
    united = pathops.simplify(stroked, fix_winding=True)
    pen = _Data()
    united.draw(pen)
    return Path(" ".join(pen.parts))


def build() -> dict[str, str]:
    files = dict(build_symbols.CATALOG_CONTENTS)
    for source in sorted(SOURCES.glob("*.svg")):
        lines = centre_lines(source)
        name = f"{PREFIX}.{source.stem}"
        styles = {weight: outline(lines, width) for weight, width in STROKES.items()}
        files.update(build_symbols.symbol_set(name, build_symbols.template(name, styles)))
    return files


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail when the symbol sets are out of date")
    args = parser.parse_args(argv)
    files = build()
    sets = sum(1 for name in files if name.endswith(".svg"))
    if args.check:
        if build_symbols.on_disk(CATALOG) != files:
            print("Pilot symbols are out of date: run python3 scripts/build_pilot_icons.py", file=sys.stderr)
            return 1
        print(f"{sets} pilot symbol sets: up to date")
        return 0
    build_symbols.write(CATALOG, files)
    print(f"wrote {sets} pilot symbol sets to {CATALOG.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
