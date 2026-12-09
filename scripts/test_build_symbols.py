#!/usr/bin/env python3
"""Tests of scripts/build_symbols.py: the table of Phosphor pairs, its sources and the generated
symbol catalog. Run: pip install svgelements==1.9.6; python3 scripts/test_build_symbols.py
(CI's Changelog job runs it)."""

import contextlib
import io
import json
import os
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_symbols  # noqa: E402

STYLES = ("thin", "light", "regular", "bold", "fill")


def table():
    return json.loads((build_symbols.SOURCES / "symbols.json").read_text(encoding="utf-8"))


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
