#!/usr/bin/env python3
"""Checks that an app's string catalogue has DesignKit's string keys the app needs.

DesignKit ships no strings: a component looks its keys up in the app's main bundle
(docs/localization-keys.md). A key the app has not translated shows DesignKit's English
default, or the raw key where there is none, and nothing in the build says so. An app runs this
from the DesignKit version it pins, with the bump:

    python3 <DesignKit>/scripts/designkit_strings.py --source ios/App --source ios/Kit/Sources \
        --catalog ios/App/Localizable.xcstrings --language ru --language en
    python3 <DesignKit>/scripts/designkit_strings.py --source App \
        --catalog App --language ru --language en        # App/<language>.lproj/Localizable.strings

The keys asked for are the ones of docs/localization-keys.md that the app's code can reach: a
key belongs to the declaration in Sources/ whose code names it, and the app needs it when its own
code names that declaration (a type, or a modifier as `.name`), or one that uses it in turn. A
key the app replaces through a parameter (`skipTitle:`) is asked for too: the next call may not.
`--all` asks for every key of the document instead. An extension that shows components reads its
own bundle: check it with a run of its own, its sources and its catalogue.

Options: --root (the app's root, the current folder by default), --source (repeat for each
folder; Debug, previews and tests are skipped, as in designkit_lint.py), --catalog, --language
(repeat for each language the app ships). Exit status 1 when a key is missing in a language.
"""

import argparse
import json
import os
import plistlib
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from designkit_lint import DEFAULT_EXCLUDES, swift_files  # noqa: E402

DESIGNKIT = os.path.dirname(HERE)

# A string literal (multi-line ones first) or a comment, whichever starts first: a // inside a
# string is not a comment, a quote inside a comment opens no string.
STRING_OR_COMMENT = re.compile(r'"""[\s\S]*?"""|"(?:[^"\\\n]|\\.)*"|//[^\n]*|/\*[\s\S]*?\*/')
WORD = re.compile(r"[A-Za-z_]\w*")
MEMBER = re.compile(r"\.([A-Za-z_]\w*)")
TYPE = re.compile(r"\b(?:struct|class|enum|protocol|actor|typealias)\s+(\w+)")
TOP_LEVEL = re.compile(r"\b(struct|class|enum|protocol|actor|typealias|extension|func|var|let)\s+([\w.]+)")
IMPORTS_DESIGNKIT = re.compile(r"^\s*(?:@\w+\s+)?import\s+(?:DesignKit|DesignComponents|DesignTokens|DesignSupport)\b", re.M)
QUALIFIED = re.compile(r"\b(?:DesignComponents|DesignSupport|DesignTokens)\.(\w+)")


def read(path):
    with open(path, encoding="utf-8", errors="replace") as file:
        return file.read()


def without_comments(text):
    return STRING_OR_COMMENT.sub(lambda m: m.group(0) if m.group(0)[0] == '"' else " ", text)


def without_strings(text):
    """The code with each literal emptied; what is interpolated into it is code, and stays."""
    def emptied(match):
        literal = match.group(0)
        if literal[0] != '"':
            return " "
        return '""' + "".join(f" {part} " for part in re.findall(r"\\\(([^\"\n]*)\)", literal))
    return STRING_OR_COMMENT.sub(emptied, text)


# MARK: - DesignKit: keys, and the declarations that need them

def documented_keys(designkit):
    """{key: whether it has an English default} of the table in docs/localization-keys.md."""
    text = read(os.path.join(designkit, "docs", "localization-keys.md"))
    rows = re.findall(r"^\| `([^`]+)` \|.*\|([^|\n]*)\|$", text, re.M)
    return {key: default.strip() != "—" for key, default in rows}


def key_pattern(key):
    """The key as a Swift literal. An argument is written out or interpolated:
    `rating.pick %lld %lld` is "rating.pick %lld %lld" or "rating.pick \\(a) \\(b)"."""
    parts = re.split(r"(%(?:\d+\$)?(?:lld|d|@))", key)
    pattern = "".join(re.escape(part) if i % 2 == 0 else rf"(?:{re.escape(part)}|\\\([^\"]*?\))"
                      for i, part in enumerate(parts))
    return re.compile(f'"{pattern}"')


def declarations(text):
    """The top-level declarations of a Swift file (comments already dropped) as (kind, name, code)."""
    code = STRING_OR_COMMENT.sub(lambda m: '"' + "_" * (len(m.group(0)) - 2) + '"', text)
    starts, depth = [], 0
    for match in re.finditer(r"[{}()\[\]]|" + TOP_LEVEL.pattern, code):
        token = match.group(0)
        if token in "{([":
            depth += 1
        elif token in "})]":
            depth -= 1
        elif depth == 0:
            starts.append((match.start(), match.group(1), match.group(2)))
    ends = [start for start, _, _ in starts[1:]] + [len(text)]
    return [(kind, name, text[start:end]) for (start, kind, name), end in zip(starts, ends)]


def public_members(code):
    """(name, start, end) of each public computed property and method of a declaration: a key in
    one is needed only when something calls it (`IconStyle.localizedPresetName`)."""
    bare = STRING_OR_COMMENT.sub(lambda m: "_" * len(m.group(0)), code)
    for match in re.finditer(r"\bpublic\s+(?:(?:nonisolated|static)\s+)*(?:var|func)\s+(\w+)[^{}=\n]*\{", bare):
        depth, end = 1, match.end()
        while depth and end < len(bare):
            depth += {"{": 1, "}": -1}.get(bare[end], 0)
            end += 1
        if match.group(1) != "body":
            yield match.group(1), match.start(), end


class Unit:
    """One top-level declaration: what the code names it by, what it names, the keys it holds."""

    def __init__(self, kind, name, code, patterns):
        bare = without_strings(code)
        self.words = set(WORD.findall(bare))
        self.members = set(MEMBER.findall(bare))
        self.names = {name} if kind != "extension" else set()
        self.extends = name.split(".")[0] if kind == "extension" else None
        self.member_names = set(re.findall(r"\b(?:func|var|let|case)\s+(\w+)", bare)) if self.extends else set()
        self.keys = {}  # key: the public member it is in, or None
        gates = None
        for key, pattern in patterns.items():
            for match in pattern.finditer(code):
                gates = list(public_members(code)) if gates is None else gates
                self.keys[key] = next((member for member, start, end in gates if start < match.start() < end), None)


def units(designkit):
    patterns = {key: key_pattern(key) for key in documented_keys(designkit)}
    found = []
    for _, path in swift_files(designkit, ["Sources"], ()):
        for kind, name, code in declarations(without_comments(read(path))):
            found.append(Unit(kind, name, code, patterns))
    own = {name for unit in found for name in unit.names}
    for unit in found:
        # An extension of DesignKit's own type goes with the type; one of the system's (View) is
        # reached by the names of its members.
        if unit.extends in own:
            unit.names, unit.member_names = {unit.extends}, set()
    return found


def needed_keys(found, words, members):
    """{key: the name the app's code reaches it by} for code with these words and `.members`."""
    by_name, by_member = {}, {}
    for unit in found:
        for name in unit.names:
            by_name.setdefault(name, []).append(unit)
        for name in unit.member_names:
            by_member.setdefault(name, []).append(unit)
    reached, queue, called = {}, [], set(members)

    def follow(words, members, via):
        for table, names in ((by_name, words), (by_member, members)):
            for name in sorted(names & table.keys()):
                queue.extend((unit, via or name) for unit in table[name])

    follow(words, members, None)
    while queue:
        unit, via = queue.pop(0)
        if unit in reached:
            continue
        reached[unit] = via
        called |= unit.members
        follow(unit.words, unit.members, via)
    needed = {}
    for unit, via in reached.items():
        for key, gate in unit.keys.items():
            if gate is None or gate in called:
                needed.setdefault(key, via)
    return needed


# MARK: - The app: what its code names, what its catalogue holds

def app_names(root, sources):
    """(words, members, number of files) of the app's code. A type the app declares itself under DesignKit's name
    counts only in a file that imports DesignKit and does not declare it, or after its module."""
    files = []
    for _, path in swift_files(root, sources, DEFAULT_EXCLUDES):
        code = without_strings(read(path))
        files.append((code, set(TYPE.findall(code)), bool(IMPORTS_DESIGNKIT.search(code))))
    declared = set().union(*(types for _, types, _ in files)) if files else set()
    words, members = set(), set()
    for code, types, imports in files:
        words |= set(WORD.findall(code)) - (types if imports else declared)
        words |= set(QUALIFIED.findall(code))
        members |= set(MEMBER.findall(code))
    return words, members, len(files)


def catalog_keys(path, language):
    """The keys with a value in the language, of a string catalogue or of a folder of .lproj."""
    if path.endswith(".xcstrings"):
        entries = json.loads(read(path)).get("strings", {})
        return {key for key, entry in entries.items() if has_value(entry.get("localizations", {}).get(language))}
    folder, found = os.path.join(path, f"{language}.lproj"), set()
    strings, plurals = (os.path.join(folder, "Localizable" + ext) for ext in (".strings", ".stringsdict"))
    if os.path.isfile(strings):
        pairs = re.findall(r'"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', without_comments(read(strings)))
        found |= {key for key, value in pairs if value}
    if os.path.isfile(plurals):
        with open(plurals, "rb") as file:
            found |= set(plistlib.load(file))
    return found


def has_value(localization):
    """Whether a catalogue's entry for a language holds text: its unit, or a plural's or a device's."""
    if isinstance(localization, dict):
        return bool(localization.get("value")) or any(
            has_value(part) for name, part in localization.items() if name != "value")
    return False


def main(argv=None, designkit=DESIGNKIT):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", default=".")
    parser.add_argument("--source", action="append", required=True)
    parser.add_argument("--catalog", required=True, help="Localizable.xcstrings, or the folder of the .lproj folders")
    parser.add_argument("--language", action="append", required=True)
    parser.add_argument("--all", action="store_true", help="every key of the document, used or not")
    args = parser.parse_args(argv)

    catalog = os.path.join(args.root, args.catalog)
    if not (os.path.isfile(catalog) if catalog.endswith(".xcstrings") else os.path.isdir(catalog)):
        parser.error(f"no catalogue at {args.catalog}")
    words, members, files = app_names(args.root, args.source)
    if not files:
        parser.error(f"no Swift files in {', '.join(args.source)}")
    documented = documented_keys(designkit)
    needed = needed_keys(units(designkit), words, members)
    if args.all:
        needed = {key: needed.get(key) for key in documented}
    have = {language: catalog_keys(catalog, language) for language in args.language}
    missing = {key: [language for language in args.language if key not in have[language]] for key in needed}
    missing = {key: languages for key, languages in sorted(missing.items()) if languages}
    if not missing:
        print(f"{args.catalog}: all {len(needed)} DesignKit keys the code needs, in {', '.join(args.language)}.")
        return 0
    print(f"{args.catalog}: {len(missing)} of the {len(needed)} DesignKit keys the code needs are missing:")
    for key, languages in missing.items():
        via = f" ({needed[key]})" if needed[key] else ""
        shown = "DesignKit's English" if documented[key] else "the raw key"
        print(f"  {key}{via}: {', '.join(languages)}; shows {shown}")
    print("Add them to the catalogue in every language: docs/localization-keys.md says where each is seen, "
          "Gallery/Gallery/Localizable.xcstrings has the English.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
