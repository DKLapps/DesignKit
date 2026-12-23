#!/usr/bin/env python3
"""Tests of scripts/designkit_strings.py: which keys an app's code needs, in both forms of a
catalogue, on a small DesignKit and app built in a temporary folder; and that this checkout's
docs/localization-keys.md and Sources/ name the same keys.
Run: python3 scripts/test_designkit_strings.py (CI's Changelog job runs it through
scripts/test_designkit_lint.py)."""

import contextlib
import io
import json
import os
import plistlib
import re
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import designkit_strings  # noqa: E402

KEYS_DOC = """# Keys

| Key | Used by | Default value |
|---|---|---|
| `bulk.add` | ListBar | `Add` |
| `bulk.done` | ListBar | — |
| `rating.pick %lld %lld` | Rating | — |
| `row.hint` | Row | `Hint` |
| `shape.name` | Shape (its name) | — |
| `tip.label` | `.tip` | `More` |
"""

DESIGNKIT = {
    "docs/localization-keys.md": KEYS_DOC,
    "Sources/Bar.swift": """
// "tip.label" in a comment belongs to nothing.
public struct ListBar: View {
    public var body: some View {
        Button(String(localized: "bulk.add", defaultValue: "Add")) {}
        Text("bulk.done")
    }
}

struct Unused: View { var body: some View { Rating(value: 1) } }
""",
    "Sources/CardList.swift": """
public struct CardList: View {
    public var body: some View { ListBar() }
}
""",
    "Sources/Rating.swift": """
public struct Rating: View {
    public var body: some View { Text(String(localized: "rating.pick \\(star) \\(count)")) }
}
""",
    "Sources/Row.swift": """
public struct Row: View {
    let shape: Shape
    public var body: some View { EmptyView() }
}

extension Row {
    var hint: String { String(localized: "row.hint", defaultValue: "Hint") }
}

public enum Shape {
    case circle
    public var localizedShape: String { String(localized: "shape.name") }
}
""",
    "Sources/Tip.swift": """
public extension View {
    func tip(_ text: String) -> some View { accessibilityLabel(String(localized: "tip.label", defaultValue: "More")) }
}
""",
}


def unit(value):
    return {"stringUnit": {"state": "translated", "value": value}}


class StringsTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.designkit, self.app = (os.path.join(folder.name, name) for name in ("DesignKit", "App"))
        for path, text in DESIGNKIT.items():
            self.write(self.designkit, path, text)
        self.catalog({})

    def write(self, root, path, text):
        full = os.path.join(root, path)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "w", encoding="utf-8") as file:
            file.write(text)

    def catalog(self, strings):
        """App/Localizable.xcstrings from {key: {language: localization}}."""
        entries = {key: {"localizations": languages} for key, languages in strings.items()}
        self.write(self.app, "App/Localizable.xcstrings", json.dumps({"sourceLanguage": "ru", "strings": entries}))

    def needed(self, swift):
        self.write(self.app, "App/Screen.swift", swift)
        words, members, _ = designkit_strings.app_names(self.app, ["App"])
        return designkit_strings.needed_keys(designkit_strings.units(self.designkit), words, members)

    def run_check(self, *args, catalog="App/Localizable.xcstrings"):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            status = designkit_strings.main(
                ["--root", self.app, "--source", "App", "--catalog", catalog,
                 "--language", "ru", "--language", "en", *args], designkit=self.designkit)
        return status, out.getvalue()

    def test_a_component_brings_the_keys_of_what_it_uses(self):
        self.assertEqual(self.needed("struct S: View { var body: some View { CardList() } }"),
                         {"bulk.add": "CardList", "bulk.done": "CardList"})

    def test_an_interpolated_key(self):
        self.assertEqual(self.needed("let r = Rating(value: 3)"), {"rating.pick %lld %lld": "Rating"})

    def test_a_modifier_and_an_extension_of_a_type(self):
        self.assertEqual(self.needed('let t = Text("a").tip("b")'), {"tip.label": "tip"})
        self.assertEqual(self.needed("let r = Row()"), {"row.hint": "Row"})

    def test_a_public_name_counts_when_it_is_called(self):
        self.assertIn("shape.name", self.needed("let r = Row(); let n = Shape.circle.localizedShape"))

    def test_comments_strings_and_the_app_s_own_types_do_not_count(self):
        self.assertEqual(self.needed('// CardList()\nlet s = "Rating"\n'), {})
        self.assertEqual(self.needed("struct Rating {}\nlet r = Rating()"), {})
        self.assertIn("rating.pick %lld %lld", self.needed(
            "import DesignComponents\nstruct Rating { let r = DesignComponents.Rating(value: 3) }"))

    def test_xcstrings(self):
        self.needed("let b = ListBar()")
        self.catalog({"bulk.add": {"ru": unit("Добавить"), "en": unit("Add")}, "bulk.done": {"en": unit("Done")}})
        status, out = self.run_check()
        self.assertEqual(status, 1)
        self.assertIn("1 of the 2", out)
        self.assertIn("bulk.done (ListBar): ru; shows the raw key", out)
        plural = {"variations": {"plural": {"one": unit("Готово"), "other": unit("Готово")}}}
        self.catalog({"bulk.add": {"ru": unit("Добавить"), "en": unit("Add")},
                      "bulk.done": {"ru": plural, "en": unit("Done")}})
        self.assertEqual(self.run_check()[0], 0)

    def test_an_empty_value_is_missing(self):
        self.needed("let b = ListBar()")
        self.catalog({key: {"ru": unit(""), "en": unit("x")} for key in ("bulk.add", "bulk.done")})
        self.assertIn("2 of the 2", self.run_check()[1])

    def test_lproj(self):
        self.needed("let b = ListBar()")
        self.write(self.app, "App/ru.lproj/Localizable.strings",
                   '/* "bulk.done" = "no"; */\n"bulk.add" = "Добавить \\"всё\\"";\n// "bulk.done" = "no";\n')
        self.write(self.app, "App/en.lproj/Localizable.strings", '"bulk.add" = "Add";\n')
        self.write(self.app, "App/en.lproj/Localizable.stringsdict", plistlib.dumps({"bulk.done": {}}).decode())
        status, out = self.run_check(catalog="App")
        self.assertEqual(status, 1)
        self.assertIn("bulk.done (ListBar): ru;", out)
        self.assertNotIn("bulk.add", out)

    def test_all(self):
        self.needed("let b = ListBar()")
        self.assertIn("6 of the 6", self.run_check("--all")[1])

    def test_a_wrong_path_is_an_error_not_a_pass(self):
        self.needed("let b = ListBar()")
        with contextlib.redirect_stderr(io.StringIO()):
            with self.assertRaises(SystemExit):
                self.run_check(catalog="App/Other.xcstrings")
            with self.assertRaises(SystemExit):
                designkit_strings.main(["--root", self.app, "--source", "Nowhere", "--catalog", "App",
                                        "--language", "ru"], designkit=self.designkit)


class ThisCheckoutTests(unittest.TestCase):
    """The check reads the table of docs/localization-keys.md, so the table has to be whole."""

    def test_every_documented_key_is_in_the_sources(self):
        root = designkit_strings.DESIGNKIT
        found = {key for unit in designkit_strings.units(root) for key in unit.keys}
        self.assertEqual(sorted(designkit_strings.documented_keys(root).keys() - found), [])

    def test_every_localized_string_is_documented(self):
        root = designkit_strings.DESIGNKIT
        patterns = [designkit_strings.key_pattern(key) for key in designkit_strings.documented_keys(root)]
        for rel, path in designkit_strings.swift_files(root, ["Sources"], ()):
            code = designkit_strings.without_comments(designkit_strings.read(path))
            for literal in re.findall(r'localized:\s*("(?:[^"\\]|\\.)*")', code):
                with self.subTest(file=rel, key=literal):
                    self.assertTrue(any(p.fullmatch(literal) for p in patterns),
                                    "add the key to docs/localization-keys.md")


if __name__ == "__main__":
    unittest.main()
