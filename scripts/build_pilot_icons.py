#!/usr/bin/env python3
"""The icon style pilot (docs/plans/2026-12-11-icon-style-pilot.md): DesignKit's own icons,
drawn once as centre lines, become custom symbols in nine true weights for the Gallery, in two
layers (Tint: a light body under its details in full ink), with a filled set made from the same
lines.

Each `Icons/pilot/source/<Apple name>.svg` is a 256-unit drawing of centre lines (Phosphor's
grid, so the symbols size like Phosphor's), stroked at 18 units with round caps and joins. The
script strokes every centre line at each weight's width (Ultralight 6 to Black 32), paints each
path's `data-tint` role into its layer and writes a static template, `dk.<Apple name>`, with
`build_symbols.template`, so the symbols sit on the text like the Phosphor ones:

    body      stroked and filled inside, in the light body (the secondary layer)
    faint     stroked, in the light body
    line      stroked, in ink (the primary layer); the default
    solid     stroked and filled inside, in ink
    ring      a line whose inside is cut out of the body too (the gear's hub)
    skip      left out

The body keeps a gap of `GAP` around every detail, so the layers never touch and the symbol
reads in one colour too, and a piece of it thinner than the stroke is dropped. An icon with no
`body` is one layer of ink. As each weight is its own stroke of the same
lines, all nine weights differ, as Apple's do, where Phosphor has four.

Larger scales draw a thinner line (`SCALE_STROKE`): a symbol at the large scale strokes 82% of
the width, at the medium 94%, so a big symbol does not read heavier than a small one.

The filled set, `dk.<Apple name>.fill`, paints each path's `data-fill` role in the source's
order, so a later path paints over an earlier one:

    body      stroked and filled inside (an open path closes with a straight line)
    line      stroked
    cut       its stroke cut out (details inside a body: dots, short lines)
    split     a cut that crosses the outline: its open ends run on past the edge, so no sliver
              of the outline is left beside it (a stripe, a fold, a band)
    hole      its inside cut out; an open hole's ends run on past the edge too, so a door opens
              through the base instead of leaving a thin line under it
    cutline   cut out where it crosses the fill, painted where it leaves it (an arrow out of a box)
    gap       a halo of twice the stroke cut out, before a front figure is painted over a back one
    skip      left out of the fill

A path with `data-only="fill"` (and `display="none"`) is drawn in the filled set alone, with
`data-only="tint"` in the two-layer set alone. An icon
with no `body` path has no filled set, as Apple's `plus` has none.

The symbols go into the Gallery's asset catalog only (Gallery/Gallery/Assets.xcassets/Pilot):
the package and the apps do not see the pilot.

    pip install svgelements==1.9.6 skia-pathops==0.9.2
    python3 scripts/build_pilot_icons.py            # writes the symbol sets
    python3 scripts/build_pilot_icons.py --check    # fails when they are out of date
    python3 scripts/build_pilot_icons.py --sheet /tmp/icons.html   # the review sheet (below)

The review sheet sets every symbol set, two layers (the body at 40%) beside fill, at 24 px and enlarged at the small,
medium and large scales and at Black, on light and dark: the drawing rules (the plan's "Drawing
rules") are checked on it before a change is pushed.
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
ROLES = {"body", "line", "cut", "split", "hole", "cutline", "gap", "skip"}
TINT_ROLES = {"body", "faint", "line", "solid", "ring", "skip"}
# The gap the tinted set keeps between its body and its details, in grid units.
GAP = 9.0
# The tinted set's layers, from the bottom up: the light body, then the details in full ink.
LAYERS = ["secondary", "primary"]
# How far a split or an open hole runs on past its ends, in grid units: past the widest stroke.
RUN_ON = 40.0


def read_source(svg_file: FilePath) -> list[tuple[str, str, list[str], str]]:
    """(path data, fill role, tint roles, the one set it is drawn in or "") of each path."""
    paths = []
    for attributes in re.findall(r"<path\s([^>]*)/?>", svg_file.read_text(encoding="utf-8")):
        fields = dict(re.findall(r'([\w-]+)="([^"]*)"', attributes))
        role = fields.get("data-fill", "line")
        tint = fields.get("data-tint", "line").split()
        only = fields.get("data-only", "")
        if role not in ROLES or not set(tint) <= TINT_ROLES or only not in ("", "fill", "tint"):
            raise SystemExit(f"{svg_file}: unknown data-fill, data-tint or data-only in {attributes}")
        paths.append((fields["d"], role, tint, only))
    if not paths:
        raise SystemExit(f"{svg_file}: no <path>")
    return paths


def run_on(data: str) -> str:
    """The path with each open subpath's ends carried on along their tangents by `RUN_ON`."""
    def xy(point) -> str:
        return f"{point.x:.3f} {point.y:.3f}"

    def text(segment) -> str:
        if isinstance(segment, Line):
            return f"L{xy(segment.end)}"
        if isinstance(segment, CubicBezier):
            return f"C{xy(segment.control1)} {xy(segment.control2)} {xy(segment.end)}"
        if isinstance(segment, QuadraticBezier):
            return f"Q{xy(segment.control)} {xy(segment.end)}"
        if isinstance(segment, Arc):
            return " ".join(text(cubic) for cubic in segment.as_cubic_curves())
        return "Z"

    def away(point, toward, distance):
        length = ((point.x - toward.x) ** 2 + (point.y - toward.y) ** 2) ** 0.5
        if length == 0:
            return point
        return type(point)(point.x + (point.x - toward.x) / length * distance,
                           point.y + (point.y - toward.y) / length * distance)

    def inner(segment, at_start: bool):
        """The point the tangent at an end comes from."""
        if isinstance(segment, CubicBezier):
            return segment.control1 if at_start else segment.control2
        if isinstance(segment, Arc):
            cubics = list(segment.as_cubic_curves())
            return cubics[0].control1 if at_start else cubics[-1].control2
        if isinstance(segment, QuadraticBezier):
            return segment.control
        return segment.end if at_start else segment.start

    parts = []
    for subpath in Path(data).as_subpaths():
        segments = [segment for segment in subpath.segments() if not isinstance(segment, Move)]
        if not segments:
            continue
        closed = isinstance(segments[-1], Close)
        body = " ".join(text(segment) for segment in segments)
        first, last = segments[0], segments[-1]
        if closed:
            parts.append(f"M{xy(first.start)} {body}")
            continue
        start = away(first.start, inner(first, True), RUN_ON)
        end = away(last.end, inner(last, False), RUN_ON)
        parts.append(f"M{xy(start)} L{xy(first.start)} {body} L{xy(end)}")
    return " ".join(parts)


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


def filled(paths: list[tuple[pathops.Path, str]], width: float) -> Path:
    """The filled set: each path's role (`data-fill`) painted in the source's order."""
    shape = pathops.Path()
    for lines, role in paths:
        if role == "body":
            shape = union([shape, stroked(lines, width), inside(lines)])
        elif role == "line":
            shape = union([shape, stroked(lines, width)])
        elif role in ("cut", "split"):
            shape = pathops.op(shape, stroked(lines, width), pathops.PathOp.DIFFERENCE)
        elif role == "hole":
            shape = pathops.op(shape, inside(lines), pathops.PathOp.DIFFERENCE)
        elif role == "cutline":
            shape = pathops.op(shape, stroked(lines, width), pathops.PathOp.XOR)
        elif role == "gap":
            shape = pathops.op(shape, stroked(lines, width * 2), pathops.PathOp.DIFFERENCE)
    return to_svg_path(shape)


def tinted(paths: list[tuple[pathops.Path, list[str]]], width: float) -> list[Path] | Path:
    """The tinted set: a light body (the secondary layer) under details in full ink (the
    primary layer). The body keeps a gap of `GAP` around every detail, so the two layers never
    touch and the symbol still reads in one colour, and a piece of it thinner than the stroke is
    left out (no slivers)."""
    body, ink, cut = [], [], []
    halo = width + 2 * GAP
    for lines, roles in paths:
        for role in roles:
            if role == "body":
                body += [stroked(lines, width), inside(lines)]
            elif role == "faint":
                body.append(stroked(lines, width))
            elif role in ("line", "ring"):
                ink.append(stroked(lines, width))
                cut.append(stroked(lines, halo))
            elif role == "solid":
                ink += [stroked(lines, width), inside(lines)]
                cut += [stroked(lines, halo), inside(lines)]
            if role == "ring":
                cut.append(inside(lines))
    details = to_svg_path(union(ink))
    if not body:
        return details
    light = pathops.op(union(body), union(cut), pathops.PathOp.DIFFERENCE)
    kept = pathops.Path()
    for contour in light.contours:
        left, top, right, bottom = contour.bounds
        if min(right - left, bottom - top) >= width:
            kept.addPath(contour)
    return [to_svg_path(kept), details]


def styles(paths: list[tuple[pathops.Path, str]], draw) -> dict[str, dict[str, Path]]:
    """Each weight's drawing at each scale."""
    return {weight: {size: draw(paths, width * share) for size, share in SCALE_STROKE.items()}
            for weight, width in STROKES.items()}


def build() -> dict[str, str]:
    files = dict(build_symbols.CATALOG_CONTENTS)
    for source in sorted(SOURCES.glob("*.svg")):
        source_paths = read_source(source)
        name = f"{PREFIX}.{source.stem}"
        tint = [(centre_lines(data, source), roles) for data, _, roles, only in source_paths
                if only != "fill" and roles != ["skip"]]
        layered = any("body" in roles for _, roles in tint)
        files.update(build_symbols.symbol_set(name, build_symbols.template(
            name, styles(tint, tinted), layers=LAYERS if layered else None)))
        # In the filled set a split and an open hole run on past their ends (`run_on`).
        fill = [(centre_lines(run_on(data) if role in ("split", "hole") else data, source), role)
                for data, role, _, only in source_paths if role != "skip" and only != "tint"]
        if any(role == "body" for _, role in fill):
            files.update(build_symbols.symbol_set(
                f"{name}.fill", build_symbols.template(f"{name}.fill", styles(fill, filled))))
    return files


# How the review sheet paints the secondary layer: as iOS's hierarchical mode does, near enough.
SECONDARY = ' opacity="0.4"'


def sheet(files: dict[str, str]) -> str:
    """A light and dark HTML page of every set: tinted and fill, 24 px, then S, M, L and Black."""
    def variants(svg: str) -> dict[str, list[tuple[str, str]]]:
        """Each variant's paths: (hierarchy level or "", path data)."""
        groups = re.findall(r'<g id="([^"]+)" transform="matrix\(1 0 0 1 [^)]*\)">\n(.*?)  </g>', svg, re.S)
        return {variant: re.findall(r'<path (?:class="[^"]*:(\w+)" )?d="([^"]+)"/>', body)
                for variant, body in groups}

    def picture(drawing: list[tuple[str, str]], scale: float, size: int) -> str:
        box = f"{-60 * scale:g} {-100 * scale:g} {120 * scale:g} {120 * scale:g}"
        paths = "".join(f'<path d="{d}" fill="currentColor"{SECONDARY if level == "secondary" else ""}/>'
                        for level, d in drawing)
        return f'<svg width="{size}" height="{size}" viewBox="{box}">{paths}</svg>'

    rows = []
    for path in sorted(name for name in files if name.endswith(".svg") and not name.endswith(".fill.svg")):
        name = path.split("/")[-1][:-4]
        cells = []
        for set_path in (path, path.replace(f"{name}.symbolset/{name}.svg", f"{name}.fill.symbolset/{name}.fill.svg")):
            if set_path not in files:
                cells.append("<td></td>")
                continue
            drawn = variants(files[set_path])
            cells.append("<td>" + picture(drawn["Regular-M"], 1, 24) + "".join(
                picture(drawn[variant], scale, 72)
                for variant, scale in (("Regular-S", 0.783), ("Regular-M", 1), ("Regular-L", 1.29), ("Black-M", 1)))
                + "</td>")
        rows.append(f"<tr><th>{name}</th>{''.join(cells)}</tr>")
    table = "<table><tr><th></th><th>Tinted: 24 px, S, M, L, Black</th><th>Fill</th></tr>" + "".join(rows) + "</table>"
    style = ("body{margin:0;display:flex;font:12px system-ui}section{padding:12px}"
             "th{text-align:left;font-weight:500}td{padding:4px 16px 4px 0}svg{vertical-align:middle;margin-right:6px}")
    return (f"<!doctype html><meta charset=utf-8><title>Pilot icons</title><style>{style}</style>"
            f'<section style="background:#fff;color:#111">{table}</section>'
            f'<section style="background:#111;color:#eee">{table}</section>')


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail when the symbol sets are out of date")
    parser.add_argument("--sheet", metavar="HTML", help="write the review sheet to this file")
    args = parser.parse_args(argv)
    files = build()
    if args.sheet:
        FilePath(args.sheet).write_text(sheet(files), encoding="utf-8")
        print(f"wrote the review sheet to {args.sheet}")
        return 0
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
