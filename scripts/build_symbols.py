#!/usr/bin/env python3
"""Phosphor icons → custom SF symbols in DesignKitPhosphor (docs/archive/plans/2026-12-09-phosphor-rollout.md).

Icons/phosphor/symbols.json maps an Apple symbol's base name to a Phosphor icon (or null: the
Apple symbol stays). Each Phosphor icon there becomes two symbol image sets in
Sources/DesignKitPhosphor/Resources/Symbols.xcassets (its own product, so only an app that turns
Phosphor on carries it), `ph.<phosphor>` (the outline) and `ph.<phosphor>.fill`, and
DesignSupport's DesignKitSymbols+Table.swift maps every Apple name, with and without
`.fill`, to its set: `DesignKitSymbols.resolve` reads it when `DesignKitTheme.symbols` is
`.phosphor`.

Phosphor draws four line weights and a fill as separate outlines whose paths do not match point
for point, so iOS cannot interpolate between them. The template is therefore a static one with
the variants drawn explicitly: Ultralight and Thin take Phosphor's thin, Light its light,
Regular its regular, Semibold to Black its bold. A weight the template leaves out draws as
Regular (iOS 26 does not take the nearest drawn weight), so the outline leaves out only Medium,
which is Phosphor's regular too, and the fill draws its one shape as Regular alone, at the three
scales. All 27 variants of every icon made the compiled catalog 35 MB. A few icons are also
written as full templates into DesignSupportTests' resources, and
DesignKitSymbolsTests.reducedSetsDrawLikeFullTemplates checks that both draw the same at every
weight and scale.

Sizing: Phosphor's 256-unit grid keeps its drawing in about 208 units; those 208 units are
`DRAWING` template units at the medium scale (100 pt), centred on the cap height like Apple's
symbols, × 0.783 small and × 1.29 large. Margins sit `BEARING` units outside the drawing.

    pip install svgelements==1.9.6
    python3 scripts/build_symbols.py            # writes the symbol sets, the Swift table, the fixtures
    python3 scripts/build_symbols.py --check    # fails when any of them is out of date
    python3 scripts/build_symbols.py --import <unpacked @phosphor-icons/core>   # the SVG sources
    python3 scripts/build_symbols.py --unmapped Sources Gallery <app folders>   # names without a row
"""
from __future__ import annotations

import argparse
import json
import re
import shutil
import sys
from pathlib import Path as FilePath

from svgelements import Arc, Close, CubicBezier, Line, Move, Path, QuadraticBezier

ROOT = FilePath(__file__).resolve().parent.parent
SOURCES = ROOT / "Icons" / "phosphor"
STYLES = ("thin", "light", "regular", "bold", "fill")
# The symbol names in Swift literals, as the apps write them (systemName:, systemImage:, Icon(,
# .sfSymbol(, symbol:, icon:).
LITERAL = re.compile(r'(?:systemName:|systemImage:|Icon\(|\.sfSymbol\(|symbol:|systemImage =|icon:)\s*'
                     r'"([a-z0-9]+(?:\.[a-z0-9]+)*)"')
CATALOG = ROOT / "Sources" / "DesignKitPhosphor" / "Resources" / "Symbols.xcassets"
TABLE = ROOT / "Sources" / "DesignSupport" / "DesignKitSymbols+Table.swift"
# Full templates of a few icons, for DesignKitSymbolsTests.reducedSetsDrawLikeFullTemplates.
FIXTURES = ROOT / "Tests" / "DesignSupportTests" / "Resources" / "Fixtures.xcassets"
FIXTURE_ICONS = ("export", "gear-six", "heart")
# The largest a shipped set's SVG may be: 24 drawings of the most detailed icon (brain) with two
# decimals. The app ships the compiled catalog, not these files.
SVG_BUDGET = 180_000

WEIGHTS = ["Ultralight", "Thin", "Light", "Regular", "Medium", "Semibold", "Bold", "Heavy", "Black"]
OUTLINE_STYLE = {
    "Ultralight": "thin", "Thin": "thin", "Light": "light", "Regular": "regular", "Medium": "regular",
    "Semibold": "bold", "Bold": "bold", "Heavy": "bold", "Black": "bold",
}
# The weights a shipped set draws. A weight left out draws as Regular, so only those whose
# drawing is Regular's may go.
OUTLINE_WEIGHTS = [weight for weight in WEIGHTS if weight != "Medium"]
FILL_WEIGHTS = ["Regular"]
# Baseline of each scale's row in the template, and the size of that scale against medium.
SCALES = {"S": (696.0, 0.783), "M": (1126.0, 1.0), "L": (1556.0, 1.29)}
CAP_HEIGHT = 70.459            # SF Pro's cap height at 100 pt: Baseline - Capline in every row.
FIRST_COLUMN, COLUMN_STEP = 559.711, 296.711
DRAWING = 108.0                # template units for Phosphor's 208-unit drawing area, medium scale
UNIT = DRAWING / 208.0
BEARING = 3.0                  # template units from the drawing to each margin, medium scale


def number(value: float) -> str:
    text = f"{value:.2f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def read_path(svg_file: FilePath) -> Path:
    text = svg_file.read_text(encoding="utf-8")
    data = re.findall(r"<path[^>]*\sd=\"([^\"]+)\"", text)
    if not data:
        raise SystemExit(f"{svg_file}: no <path>")
    return Path(" ".join(data))


def glyph(path: Path, scale: float) -> tuple[str, float, float]:
    """The path in a variant's own coordinates (origin on the baseline at the column's centre),
    and its left and right edge."""
    k = UNIT * scale

    def point(p) -> str:
        x = (p.x - 128.0) * k
        y = -CAP_HEIGHT / 2 + (p.y - 128.0) * k
        return f"{number(x)} {number(y)}"

    out: list[str] = []
    for segment in path.segments():
        if isinstance(segment, Move):
            out.append(f"M{point(segment.end)}")
        elif isinstance(segment, Close):
            out.append("Z")
        elif isinstance(segment, Line):
            out.append(f"L{point(segment.end)}")
        elif isinstance(segment, CubicBezier):
            out.append(f"C{point(segment.control1)} {point(segment.control2)} {point(segment.end)}")
        elif isinstance(segment, QuadraticBezier):
            start, control, end = segment.start, segment.control, segment.end
            c1 = start + (control - start) * (2 / 3)
            c2 = end + (control - end) * (2 / 3)
            out.append(f"C{point(c1)} {point(c2)} {point(end)}")
        elif isinstance(segment, Arc):
            for cubic in segment.as_cubic_curves():
                out.append(f"C{point(cubic.control1)} {point(cubic.control2)} {point(cubic.end)}")
        else:
            raise SystemExit(f"unexpected segment {segment!r}")
    x0, _, x1, _ = path.bbox()
    return " ".join(out), (x0 - 128.0) * k, (x1 - 128.0) * k


def template(name: str, styles: dict[str, Path], weights: list[str] = WEIGHTS,
             layers: list[str] | None = None) -> str:
    """A static template (SF Symbols template 3.0) drawing these weights at the three scales,
    each with its margins.

    With `layers` (hierarchy levels from the bottom up, such as ["secondary", "primary"]) each
    drawing is a list of paths, one per layer, annotated for the hierarchical and palette
    rendering modes; monochrome paints every layer in the one colour."""
    guides: list[str] = []
    symbols: list[str] = []
    drawn: dict[tuple[int, float], tuple[str, float, float]] = {}
    line = 'style="fill:none;stroke:#27AAE1;opacity:1;stroke-width:0.5;"'
    margin = 'style="fill:none;stroke:#00AEEF;stroke-width:0.5;opacity:1.0;"'
    for size, (baseline, _) in SCALES.items():
        guides.append(f'  <line id="Baseline-{size}" {line} x1="263" x2="3036" y1="{number(baseline)}" y2="{number(baseline)}"/>')
        capline = baseline - CAP_HEIGHT
        guides.append(f'  <line id="Capline-{size}" {line} x1="263" x2="3036" y1="{number(capline)}" y2="{number(capline)}"/>')
    for size, (baseline, scale) in SCALES.items():
        for index, weight in enumerate(WEIGHTS):
            if weight not in weights:
                continue
            variant = f"{weight}-{size}"
            column = FIRST_COLUMN + COLUMN_STEP * index
            # A weight's drawing, or one per scale ({"S": …, "M": …, "L": …}).
            drawing = styles[weight][size] if isinstance(styles[weight], dict) else styles[weight]
            parts = drawing if layers else [drawing]
            for part in parts:
                if (id(part), scale) not in drawn:
                    drawn[(id(part), scale)] = glyph(part, scale)
            glyphs = [drawn[(id(part), scale)] for part in parts]
            left = min(edge for _, edge, _ in glyphs)
            right = max(edge for _, _, edge in glyphs)
            bearing = BEARING * scale
            top, bottom = baseline - 95.0 * scale, baseline + 24.0 * scale
            for side, x in (("left", column + left - bearing), ("right", column + right + bearing)):
                guides.append(
                    f'  <line id="{side}-margin-{variant}" {margin} x1="{number(x)}" x2="{number(x)}" '
                    f'y1="{number(top)}" y2="{number(bottom)}"/>'
                )
            if layers:
                paths = "".join(
                    f'   <path class="monochrome-{index} multicolor-{index}:tintColor '
                    f'hierarchical-{index}:{level}" d="{d}"/>\n'
                    for index, (level, (d, _, _)) in enumerate(zip(layers, glyphs)))
            else:
                paths = f'   <path d="{glyphs[0][0]}"/>\n'
            symbols.append(
                f'  <g id="{variant}" transform="matrix(1 0 0 1 {number(column)} {number(baseline)})">\n'
                f'{paths}  </g>'
            )
    return "\n".join([
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">',
        '<svg version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="3300" height="2200">',
        f' <!--glyph: "{name}", point size: 100.0, generated by scripts/build_symbols.py from Phosphor (MIT)-->',
        *([layer_styles(layers)] if layers else []),
        ' <g id="Notes">',
        '  <rect height="2200" id="artboard" style="fill:white;opacity:1" width="3300" x="0" y="0"/>',
        '  <text id="template-version" style="stroke:none;fill:black;font-family:sans-serif;font-size:13;" transform="matrix(1 0 0 1 2952 322)">Template v.3.0</text>',
        ' </g>',
        ' <g id="Guides">',
        *guides,
        ' </g>',
        ' <g id="Symbols">',
        *symbols,
        ' </g>',
        '</svg>',
        '',
    ])


def layer_styles(layers: list[str]) -> str:
    """The style block of a layered template: each layer's colour in each rendering mode."""
    grey = {"primary": "#000000", "secondary": "#8E8E8E", "tertiary": "#C7C7C7"}
    return "\n".join([
        " <style>",
        *(f"  .monochrome-{index} {{fill:#000000}}" for index in range(len(layers))),
        *(f"  .multicolor-{index}:tintColor {{fill:#007AFF}}" for index in range(len(layers))),
        *(f"  .hierarchical-{index}:{level} {{fill:{grey[level]}}}" for index, level in enumerate(layers)),
        " </style>",
    ])


def symbol_set(name: str, svg: str) -> dict[str, str]:
    contents = {
        "info": {"author": "xcode", "version": 1},
        "symbols": [{"filename": f"{name}.svg", "idiom": "universal"}],
    }
    return {
        f"{name}.symbolset/Contents.json": json.dumps(contents, indent=2) + "\n",
        f"{name}.symbolset/{name}.svg": svg,
    }


def read_table() -> dict[str, str | None]:
    return json.loads((SOURCES / "symbols.json").read_text(encoding="utf-8"))


def icon_sets(prefix: str, phosphor_name: str, outline_weights: list[str],
              fill_weights: list[str]) -> dict[str, str]:
    """The outline and the filled set of one Phosphor icon, `<prefix>.<phosphor>(.fill)`."""
    outline = {style: read_path(SOURCES / style / f"{phosphor_name}.svg")
               for style in ("thin", "light", "regular", "bold")}
    fill = read_path(SOURCES / "fill" / f"{phosphor_name}.svg")
    name = f"{prefix}.{phosphor_name}"
    styles = {weight: outline[OUTLINE_STYLE[weight]] for weight in WEIGHTS}
    return {
        **symbol_set(name, template(name, styles, outline_weights)),
        **symbol_set(f"{name}.fill", template(f"{name}.fill", {w: fill for w in WEIGHTS}, fill_weights)),
    }


CATALOG_CONTENTS = {"Contents.json": json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n"}


def build() -> dict[str, str]:
    """The asset catalog's files by path: a pair of sets per Phosphor icon, however many Apple
    names share it."""
    files = dict(CATALOG_CONTENTS)
    for phosphor_name in sorted({name for name in read_table().values() if name}):
        files.update(icon_sets("ph", phosphor_name, OUTLINE_WEIGHTS, FILL_WEIGHTS))
    return files


def fixtures() -> dict[str, str]:
    """Full templates (all 27 variants) of FIXTURE_ICONS, `full.<phosphor>(.fill)`."""
    files = dict(CATALOG_CONTENTS)
    for phosphor_name in FIXTURE_ICONS:
        files.update(icon_sets("full", phosphor_name, WEIGHTS, WEIGHTS))
    return files


# Apple names that Apple draws solid and that have no `.fill` of their own: their pair is
# Phosphor's fill, not its outline, so a fork and knife stands among car.fill and cart.fill as
# Apple draws it. Every `figure.` name is solid too.
SOLID = frozenset({
    "fork.knife", "airplane", "airplane.arrival", "airplane.departure", "sparkles",
    "music.note", "music.note.list", "wand.and.stars",
})


def is_solid(apple_name: str) -> bool:
    return apple_name in SOLID or apple_name.startswith("figure.")


def table_entries() -> dict[str, str]:
    """Every Apple name with a pair, and its `.fill`, → the set's name (a solid name → the
    fill)."""
    entries: dict[str, str] = {}
    for apple_name, phosphor_name in read_table().items():
        if phosphor_name:
            entries[apple_name] = f"ph.{phosphor_name}" + (".fill" if is_solid(apple_name) else "")
            entries[f"{apple_name}.fill"] = f"ph.{phosphor_name}.fill"
    return dict(sorted(entries.items()))


def swift_table() -> str:
    rows = "\n".join(f'        "{apple}": "{custom}",' for apple, custom in table_entries().items())
    apple_only = "\n".join(f'        "{name}",' for name, custom in read_table().items() if custom is None)
    return (
        "// Generated by scripts/build_symbols.py from Icons/phosphor/symbols.json. Do not edit.\n"
        "\n"
        "extension DesignKitSymbols {\n"
        "    /// An Apple symbol's name → its Phosphor symbol set in `bundle`.\n"
        "    static let phosphor: [String: String] = [\n"
        f"{rows}\n"
        "    ]\n"
        "\n"
        "    /// The Apple names in the table that Phosphor has no pair for: they stay Apple's.\n"
        "    static let withoutPair: [String] = [\n"
        f"{apple_only}\n"
        "    ]\n"
        "}\n"
    )


def import_sources(package: FilePath) -> int:
    """Copies the five styles of every icon in the table from an unpacked
    @phosphor-icons/core package (its assets/<style>/<name>-<style>.svg) and removes the icons
    the table no longer names."""
    names = sorted({name for name in read_table().values() if name})
    for style in STYLES:
        folder = SOURCES / style
        folder.mkdir(parents=True, exist_ok=True)
        for name in names:
            suffix = "" if style == "regular" else f"-{style}"
            source = package / "assets" / style / f"{name}{suffix}.svg"
            if not source.is_file():
                raise SystemExit(f"{source}: not in the package")
            shutil.copyfile(source, folder / f"{name}.svg")
        for stale in folder.glob("*.svg"):
            if stale.stem not in names:
                stale.unlink()
    print(f"imported {len(names)} icons in {len(STYLES)} styles")
    return 0


def unmapped(folders: list[str]) -> list[str]:
    """The symbol names in the Swift literals of these folders without a key in the table."""
    keys = set(read_table())
    found: set[str] = set()
    for folder in folders:
        for swift in FilePath(folder).rglob("*.swift"):
            for match in LITERAL.finditer(swift.read_text(encoding="utf-8", errors="ignore")):
                name = match.group(1)
                base = name[:-5] if name.endswith(".fill") else name
                if base not in keys:
                    found.add(name)
    return sorted(found)


def on_disk(root: FilePath) -> dict[str, str]:
    return {str(p.relative_to(root)): p.read_text(encoding="utf-8")
            for p in root.rglob("*") if p.is_file()} if root.exists() else {}


def write(root: FilePath, files: dict[str, str]) -> None:
    if root.exists():
        shutil.rmtree(root)
    for relative, text in files.items():
        target = root / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail when the symbol sets are out of date")
    parser.add_argument("--import", dest="package", metavar="PACKAGE",
                        help="copy the table's icons from an unpacked @phosphor-icons/core package")
    parser.add_argument("--unmapped", nargs="+", metavar="FOLDER",
                        help="list the symbol names in these folders' Swift code that the table lacks")
    args = parser.parse_args(argv)
    if args.package:
        return import_sources(FilePath(args.package))
    if args.unmapped:
        for name in unmapped(args.unmapped):
            print(name)
        return 0
    files = build()
    swift = swift_table()
    sets = sum(1 for name in files if name.endswith(".svg"))
    size = sum(len(text.encode("utf-8")) for text in files.values())
    summary = f"{sets} symbol sets, {size / 1_000_000:.1f} MB, {len(table_entries())} names"
    test_files = fixtures()
    if args.check:
        table_on_disk = TABLE.read_text(encoding="utf-8") if TABLE.exists() else ""
        if on_disk(CATALOG) != files or on_disk(FIXTURES) != test_files or table_on_disk != swift:
            print("Symbol sets are out of date: run python3 scripts/build_symbols.py", file=sys.stderr)
            return 1
        print(f"{summary}: up to date")
        return 0
    write(CATALOG, files)
    write(FIXTURES, test_files)
    TABLE.write_text(swift, encoding="utf-8")
    print(f"wrote {summary} to {CATALOG.relative_to(ROOT)} and {TABLE.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
