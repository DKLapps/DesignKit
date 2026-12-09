---
bump: patch
---
The Gallery gets an Icons page in Foundations: the Phosphor set, the candidate to replace SF Symbols in the apps, next to Apple's symbols.

### Gallery and tooling

- Foundations → Icons shows 20 Phosphor icons as custom symbols next to the Apple symbols they would replace: side by side in every weight and scale, in a line of text, in rows, in a real tab bar, a menu, a toolbar and the symbol effects. The components still draw Apple's symbols; the page grows as the icon set plan adds icons (docs/plans/2026-12-08-icon-set-design.md).
- `Icons/phosphor/` holds the set's SVG sources (MIT) and `symbols.json`, the Apple name each icon stands in for; `scripts/build_symbols.py` writes them into the Gallery's asset catalog as custom symbols (`ph.<Apple name>`, `.fill` for the filled one).
- The snapshot `phosphorNextToApple` (`PhosphorSnapshotTests`) shows every Phosphor symbol beside Apple's in four styles, so a symbol that stops compiling draws nothing and fails the test.
