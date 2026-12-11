---
bump: minor
---
Under Phosphor, the Apple symbols that Apple draws solid and has no `.fill` of draw filled.

### Changed
- Under `DesignKitTheme.symbols = .phosphor`, `fork.knife`, `airplane`, `airplane.arrival`, `airplane.departure`, `sparkles`, `music.note`, `music.note.list`, `wand.and.stars` and every `figure.` name draw Phosphor's fill in place of its outline, as Apple draws them solid. A category icon such as a fork and knife or a plane now stands filled among `car.fill` and `cart.fill`.

### Gallery and tooling
- `scripts/build_symbols.py`: `SOLID`, the Apple names whose pair is the fill.
