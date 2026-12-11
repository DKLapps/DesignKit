#!/usr/bin/env python3
"""Tests of scripts/build_symbols.py: the table of Phosphor pairs, its sources and the generated
symbol catalog. Run: pip install svgelements==1.9.6; python3 scripts/test_build_symbols.py
(CI's Changelog job runs it)."""

import contextlib
import functools
import io
import json
import os
import re
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_symbols  # noqa: E402

STYLES = ("thin", "light", "regular", "bold", "fill")


def table():
    return json.loads((build_symbols.SOURCES / "symbols.json").read_text(encoding="utf-8"))


@functools.lru_cache(maxsize=1)
def catalog():
    return build_symbols.build()


def run(*args):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        status = build_symbols.main(list(args))
    return status, out.getvalue()


class TableTests(unittest.TestCase):
    def test_every_phosphor_name_has_five_svgs(self):
        missing = [f"{style}/{name}.svg"
                   for name in sorted({v for v in table().values() if v})
                   for style in STYLES
                   if not (build_symbols.SOURCES / style / f"{name}.svg").is_file()]
        self.assertEqual(missing, [])

    def test_keys_are_bases(self):
        self.assertEqual([key for key in table() if key.endswith(".fill")], [])

    def test_layered_effects_stay_apple(self):
        # Animated by layer (variable colour, waves): a custom symbol has no layers.
        for name in ("wifi", "antenna.radiowaves.left.and.right", "waveform"):
            self.assertIn(name, table())
            self.assertIsNone(table()[name], name)


class CatalogTests(unittest.TestCase):
    def test_svg_size_budget(self):
        files = catalog()
        heavy = sorted((len(text.encode("utf-8")), name) for name, text in files.items()
                       if name.endswith(".svg") and len(text.encode("utf-8")) > build_symbols.SVG_BUDGET)
        self.assertEqual(heavy, [])

    def test_sets_are_named_after_phosphor(self):
        sets = {name.split("/")[0] for name in catalog() if name.endswith(".svg")}
        self.assertIn("ph.gear-six.symbolset", sets)
        self.assertIn("ph.gear-six.fill.symbolset", sets)
        self.assertNotIn("ph.gearshape.symbolset", sets)

    def test_table_has_outline_and_fill(self):
        entries = build_symbols.table_entries()
        for apple, phosphor in table().items():
            if phosphor is None:
                self.assertNotIn(apple, entries)
                self.assertNotIn(f"{apple}.fill", entries)
            else:
                outline = f"ph.{phosphor}" + (".fill" if build_symbols.is_solid(apple) else "")
                self.assertEqual(entries[apple], outline)
                self.assertEqual(entries[f"{apple}.fill"], f"ph.{phosphor}.fill")
        swift = build_symbols.swift_table()
        self.assertIn('"fork.knife": "ph.fork-knife.fill",', swift)
        self.assertIn('"figure.walk": "ph.person-simple-walk.fill",', swift)
        self.assertIn('"gearshape": "ph.gear-six",', swift)
        self.assertIn('"gearshape.fill": "ph.gear-six.fill",', swift)
        self.assertIn("extension DesignKitSymbols", swift)
        # The names that stay Apple's, for DesignKitSymbols.names (the Gallery's list).
        self.assertIn("    static let withoutPair: [String] = [\n", swift)
        self.assertIn('        "wifi",\n', swift)


def variants(svg):
    """The variants a template draws, and those it gives margins."""
    drawn = re.findall(r'<g id="([A-Za-z]+-[SML])"', svg)
    margins = re.findall(r'<line id="left-margin-([A-Za-z]+-[SML])"', svg)
    return sorted(drawn), sorted(margins)


class VariantTests(unittest.TestCase):
    """The shipped sets leave out the weights iOS draws as Regular anyway. The test bundle's full
    templates of a few icons let DesignKitSymbolsTests check that it draws the same."""

    def test_outline_draws_every_weight_but_medium(self):
        drawn, margins = variants(catalog()["ph.heart.symbolset/ph.heart.svg"])
        expected = sorted(f"{weight}-{size}" for size in "SML"
                          for weight in build_symbols.WEIGHTS if weight != "Medium")
        self.assertEqual(drawn, expected)
        self.assertEqual(margins, expected)

    def test_fill_draws_regular_only(self):
        drawn, margins = variants(catalog()["ph.heart.fill.symbolset/ph.heart.fill.svg"])
        self.assertEqual(drawn, ["Regular-L", "Regular-M", "Regular-S"])
        self.assertEqual(margins, ["Regular-L", "Regular-M", "Regular-S"])

    def test_kept_variants_match_the_full_template(self):
        shipped = catalog()["ph.heart.symbolset/ph.heart.svg"]
        full = build_symbols.fixtures()["full.heart.symbolset/full.heart.svg"]
        for cell in re.findall(r'(<g id="[A-Za-z]+-[SML]".*?</g>)', shipped, re.S):
            self.assertIn(cell, full)

    def test_fixtures_are_full_templates(self):
        files = build_symbols.fixtures()
        sets = sorted(name.split("/")[0] for name in files if name.endswith(".svg"))
        self.assertEqual(sets, sorted(f"full.{icon}{suffix}.symbolset"
                                      for icon in build_symbols.FIXTURE_ICONS
                                      for suffix in ("", ".fill")))
        for name, text in files.items():
            if name.endswith(".svg"):
                drawn, margins = variants(text)
                self.assertEqual(len(drawn), 27, name)
                self.assertEqual(len(margins), 27, name)

    def test_check_covers_the_fixtures(self):
        status, _ = run("--check")
        self.assertEqual(status, 0)
        self.assertTrue((build_symbols.FIXTURES / "full.heart.symbolset" / "full.heart.svg").is_file())


class UnmappedTests(unittest.TestCase):
    def test_unmapped_lists_literals_without_a_key(self):
        with tempfile.TemporaryDirectory() as folder:
            with open(os.path.join(folder, "View.swift"), "w", encoding="utf-8") as source:
                source.write('Image(systemName: "foo.bar")\nLabel("x", systemImage: "heart")\n'
                             'Icon("heart.fill", size: 20)\n')
            status, out = run("--unmapped", folder)
        self.assertEqual(status, 0)
        self.assertIn("foo.bar", out.split())
        self.assertNotIn("heart", out.split())
        self.assertNotIn("heart.fill", out.split())


if __name__ == "__main__":
    unittest.main()
