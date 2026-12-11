#!/usr/bin/env python3
"""The icon style pilot (docs/plans/2026-12-11-icon-style-pilot.md): DesignKit's own line icons,
drawn once as centre lines, become custom symbols in nine true weights for the Gallery, with a
filled set made from the same lines.

Each `Icons/pilot/source/<Apple name>.svg` is a 256-unit drawing of centre lines (Phosphor's
grid, so the symbols size like Phosphor's), stroked at 18 units with round caps and joins. The
script strokes every centre line at each weight's width (Ultralight 6 to Black 32), unites the
outlines and writes a static template, `dk.<Apple name>`, with `build_symbols.template`, so the
symbols sit on the text like the Phosphor ones. As each weight is its own stroke of the same
lines, all nine weights differ, as Apple's do, where Phosphor has four.

Larger scales draw a thinner line (`SCALE_STROKE`): a symbol at the large scale strokes 82% of
the width, at the medium 94%, so a big symbol does not read heavier than a small one.

The filled set, `dk.<Apple name>.fill`, follows each path's `data-fill` role:

    body      stroked and filled inside (an open path closes with a straight line)
    line      stroked, as in the outline
    cut       its stroke cut out of the fill (details: dots, stripes, folds)
    cutline   cut out where it crosses the fill, stroked where it leaves it
    hole      its inside cut out of the fill (a door, a window, a gear's centre)
    skip      left out of the fill

A path with `data-only="fill"` (and `display="none"`) is drawn in the filled set alone. An icon
with no `body` path has no filled set, as Apple's `plus` has none.

The symbols go into the Gallery's asset catalog only (Gallery/Gallery/Assets.xcassets/Pilot):
the package and the apps do not see the pilot.

    pip install svgelements==1.9.6 skia-pathops==0.9.2
    python3 scripts/build_pilot_icons.py            # writes the symbol sets
    python3 scripts/build_pilot_icons.py --check    # fails when they are out of date
"""
from __future__ import annotations

import argparse
import re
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
# The share of the width each scale strokes: a large symbol draws a thinner line.
SCALE_STROKE = {"S": 1.0, "M": 0.94, "L": 0.82}
ROLES = {"body", "line", "cut", "cutline", "hole", "skip"}


def read_source(svg_file: FilePath) -> list[tuple[str, str, bool]]:
    """(path data, fill role, filled set only) of each path of a source."""
    paths = []
    for attributes in re.findall(r"<path\s([^>]*)/?>", svg_file.read_text(encoding="utf-8")):
        fields = dict(re.findall(r'([\w-]+)="([^"]*)"', attributes))
        role = fields.get("data-fill", "line")
        if role not in ROLES:
            raise SystemExit(f"{svg_file}: unknown data-fill {role!r}")
        paths.append((fields["d"], role, fields.get("data-only") == "fill"))
    if not paths:
        raise SystemExit(f"{svg_file}: no <path>")
    return paths


def centre_lines(data: str, where: FilePath) -> pathops.Path:
    """A path's data as a pathops path, arcs and quadratics as cubics."""
    result = pathops.Path()
    for segment in Path(data).segments():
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
            raise SystemExit(f"{where}: unexpected segment {segment!r}")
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


def stroked(lines: pathops.Path, width: float) -> pathops.Path:
    """The centre lines stroked at `width`, overlaps united."""
    result = pathops.Path(lines)
    result.stroke(width, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4)
    result.convertConicsToQuads()
    return pathops.simplify(result, fix_winding=True)


def inside(lines: pathops.Path) -> pathops.Path:
    """What the centre lines enclose, an open contour closed with a straight line."""
    return pathops.simplify(pathops.Path(lines), fix_winding=True)


def union(paths: list[pathops.Path]) -> pathops.Path:
    result = pathops.Path()
    for path in paths:
        result = pathops.op(result, path, pathops.PathOp.UNION)
    return result


def to_svg_path(path: pathops.Path) -> Path:
    pen = _Data()
    path.draw(pen)
    return Path(" ".join(pen.parts))


def outline(paths: list[tuple[pathops.Path, str]], width: float) -> Path:
    """The outline set: every centre line stroked."""
    return to_svg_path(union([stroked(lines, width) for lines, _ in paths]))


def filled(paths: list[tuple[pathops.Path, str]], width: float) -> Path:
    """The filled set: bodies and lines, then the cuts, holes and cut lines (`data-fill`)."""
    shape = union([stroked(lines, width) for lines, role in paths if role in ("body", "line")]
                  + [inside(lines) for lines, role in paths if role == "body"])
    for lines, role in paths:
        if role == "cut":
            shape = pathops.op(shape, stroked(lines, width), pathops.PathOp.DIFFERENCE)
        elif role == "hole":
            shape = pathops.op(shape, inside(lines), pathops.PathOp.DIFFERENCE)
        elif role == "cutline":
            shape = pathops.op(shape, stroked(lines, width), pathops.PathOp.XOR)
    return to_svg_path(shape)


def styles(paths: list[tuple[pathops.Path, str]], draw) -> dict[str, dict[str, Path]]:
    """Each weight's drawing at each scale."""
    return {weight: {size: draw(paths, width * share) for size, share in SCALE_STROKE.items()}
            for weight, width in STROKES.items()}


def build() -> dict[str, str]:
    files = dict(build_symbols.CATALOG_CONTENTS)
    for source in sorted(SOURCES.glob("*.svg")):
        paths = [(centre_lines(data, source), role, only) for data, role, only in read_source(source)]
        name = f"{PREFIX}.{source.stem}"
        lines = [(path, role) for path, role, only in paths if not only]
        files.update(build_symbols.symbol_set(name, build_symbols.template(name, styles(lines, outline))))
        fill = [(path, role) for path, role, _ in paths if role != "skip"]
        if any(role == "body" for _, role in fill):
            files.update(build_symbols.symbol_set(
                f"{name}.fill", build_symbols.template(f"{name}.fill", styles(fill, filled))))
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
