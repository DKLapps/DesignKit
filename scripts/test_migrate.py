#!/usr/bin/env python3
"""Tests of scripts/migrate.py (8.9.0) on a small app built in a temporary folder.
Run: python3 scripts/test_migrate.py (CI's Changelog job runs it)."""

import contextlib
import io
import json
import os
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import migrate  # noqa: E402

OLD = """struct Settings: View {
    var body: some View {
        FormSection(header: "Alerts", style: .glass) {
            ToggleSettingsRow(icon: "moon", title: "Quiet", isOn: $quiet)
            Divider()
            SliderRowSkeleton(showsHint: true)
        }
        SectionHeader("Data", style: .compact)
    }
}
"""


SYMBOLS = """Image(systemName: name)
Label(title, systemImage: "gearshape")
Label(
    String(localized: "x"),
    systemImage: "plus"
)
Button(t, systemImage: "trash") { remove() }
Button("Close", systemImage: "xmark", role: .cancel) { close() }
let image = UIImage(systemName: icon, withConfiguration: config)
Tab("Home", systemImage: "house", value: .home) { HomeView() }
Menu("More", systemImage: "ellipsis") { }
ContentUnavailableView("None", systemImage: "tray", description: Text("Empty"))
StatTile(title: "T", value: "7", systemImage: "fish")
AppShortcut(intent: Log(), phrases: [], shortTitle: "Log", systemImageName: "plus")
"""

def run(root, *args):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        status = migrate.main(["--root", root, "--source", "App", *args])
    return status, out.getvalue()


class MigrateTests(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        os.makedirs(os.path.join(self.dir.name, "App"))
        self.path = os.path.join(self.dir.name, "App", "Settings.swift")
        with open(self.path, "w") as f:
            f.write(OLD)

    def tearDown(self):
        self.dir.cleanup()

    def text(self):
        with open(self.path) as f:
            return f.read()

    def test_a_dry_run_writes_nothing(self):
        status, out = run(self.dir.name, "--from", "6.1.0", "--to", "8.0.0")
        self.assertEqual(status, 0)
        self.assertIn("Would change 1 files", out)
        self.assertEqual(self.text(), OLD)

    def test_apply_rewrites_and_marks(self):
        run(self.dir.name, "--from", "6.1.0", "--to", "8.0.0", "--apply")
        text = self.text()
        self.assertIn('FormSection(header: "Alerts") {', text)
        self.assertIn('SectionHeader("Data")', text)
        self.assertIn("UniversalRowSkeleton.slider(showsHint: true)", text)
        self.assertIn("// TODO(DesignKit 7.0): ToggleSettingsRow → UniversalRow", text)
        self.assertIn("// TODO(DesignKit 8.0): Inside a FormSection, remove the Divider", text)

    def test_running_twice_adds_no_second_todo(self):
        run(self.dir.name, "--from", "6.1.0", "--to", "8.0.0", "--apply")
        once = self.text()
        run(self.dir.name, "--from", "6.1.0", "--to", "8.0.0", "--apply")
        self.assertEqual(self.text(), once)

    def test_only_the_majors_in_range_run(self):
        run(self.dir.name, "--from", "7.0.0", "--to", "8.0.0", "--apply")
        self.assertNotIn("DesignKit 7.0", self.text())
        self.assertIn("DesignKit 8.0", self.text())

    def test_9_moves_the_colour_names_to_their_roles(self):
        code = """Text("a").foregroundStyle(AppColors.textSecondary)
Circle().fill(AppColors.success)
Capsule().fill(.surfaceNeutral2)
view.background(AppColors.Background.base)
let style: SurfaceNeutral = SurfaceNeutral(.neutral1)
let c = CategoryColors.color(for: name)
Text(amount).foregroundStyle(AppColors.income)
list.refreshable { await load() }
"""
        with open(self.path, "w") as f:
            f.write(code)
        status, _ = run(self.dir.name, "--from", "8.18.0", "--to", "9.0.0", "--apply")
        self.assertEqual(status, 0)
        text = self.text()
        self.assertIn("foregroundStyle(AppColors.Text.secondary)", text)
        self.assertIn("fill(AppColors.Status.positive)", text)
        self.assertIn("fill(AppColors.Background.containerStrong)", text)
        self.assertIn("background(AppColors.Background.page)", text)
        self.assertIn("AppColors.Data.color(for: name)", text)
        self.assertIn("list.dsRefreshable { await load() }", text)
        self.assertIn("// TODO(DesignKit 9.0): AppColors.income", text)
        self.assertIn("// TODO(DesignKit 9.0): SurfaceNeutral is gone", text)

    def test_symbols_rules_move_calls_to_the_symbol_api(self):
        with open(self.path, "w") as f:
            f.write(SYMBOLS)
        status, _ = run(self.dir.name, "--rules", "symbols", "--apply")
        self.assertEqual(status, 0)
        text = self.text()
        self.assertIn("Image(symbol: name)", text)
        self.assertIn('Label(title, symbol: "gearshape")', text)
        self.assertIn('    String(localized: "x"),\n    symbol: "plus"', text)
        self.assertIn('Button(t, symbol: "trash") { remove() }', text)
        self.assertIn('Button("Close", symbol: "xmark", role: .cancel)', text)
        self.assertIn("UIImage.symbol(icon, withConfiguration: config)", text)
        self.assertIn('Tab("Home", symbol: "house", value: .home)', text)
        self.assertIn('Menu("More", symbol: "ellipsis")', text)
        self.assertIn('ContentUnavailableView("None", symbol: "tray", description: Text("Empty"))', text)
        # DesignKit's own parameters and Siri's symbols stay as they are.
        self.assertIn('StatTile(title: "T", value: "7", systemImage: "fish")', text)
        self.assertIn('systemImageName: "plus"', text)
        self.assertNotIn("systemName:", text)

    def test_symbols_rules_leave_calls_without_a_symbol_form(self):
        code = """Tab("Search", systemImage: "magnifyingglass", value: .search, role: .search) { S() }
Toggle("Bold", systemImage: "bold", sources: rows, isOn: \\.isBold)
Menu("Add", systemImage: "plus") { items } primaryAction: { add() }
Menu("Add", systemImage: "plus", content: { items }, primaryAction: { add() })
Image(systemName: "wifi", variableValue: strength)
let i = UIImage(systemName: "star", compatibleWith: traits)
Picker("Sort", systemImage: "arrow.up.arrow.down", selection: $sort) { options }
ControlGroup("Edit", systemImage: "pencil") { buttons }
Toggle("Wi-Fi", systemImage: "wifi", isOn: $on)
"""
        with open(self.path, "w") as f:
            f.write(code)
        status, _ = run(self.dir.name, "--rules", "symbols", "--apply")
        self.assertEqual(status, 0)
        text = self.text()
        for kept in ('Tab("Search", systemImage: "magnifyingglass"', 'Toggle("Bold", systemImage: "bold"',
                     'Menu("Add", systemImage: "plus") { items } primaryAction:',
                     'Menu("Add", systemImage: "plus", content:',
                     'Image(systemName: "wifi", variableValue: strength)',
                     'UIImage(systemName: "star", compatibleWith: traits)',
                     'Picker("Sort", systemImage:', 'ControlGroup("Edit", systemImage:'):
            self.assertIn(kept, text)
        self.assertIn('Toggle("Wi-Fi", symbol: "wifi", isOn: $on)', text)
        self.assertEqual(text.count("// TODO(DesignKit symbols):"), 8)

    def test_9_runs_the_symbols_rules(self):
        with open(self.path, "w") as f:
            f.write(SYMBOLS)
        status, _ = run(self.dir.name, "--from", "8.33.0", "--to", "9.0.0", "--apply")
        self.assertEqual(status, 0)
        self.assertIn("Image(symbol: name)", self.text())
        self.assertNotIn("systemName:", self.text())

    def test_symbols_rules_need_no_versions(self):
        status, out = run(self.dir.name, "--rules", "symbols")
        self.assertEqual(status, 0)
        self.assertEqual(self.text(), OLD)

    def test_every_rules_file_is_valid(self):
        for name in os.listdir(os.path.join(HERE, "migrations")):
            with open(os.path.join(HERE, "migrations", name)) as f:
                rules = json.load(f)
            self.assertTrue(os.path.exists(os.path.join(HERE, "..", rules["guide"])), name)
            migrate.load(os.path.join(HERE, "migrations", name))


if __name__ == "__main__":
    unittest.main()
