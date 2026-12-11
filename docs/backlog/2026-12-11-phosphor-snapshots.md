---
status: idea
type: chore
created: 2026-12-11
updated: 2026-12-11
---
# Snapshot references in Phosphor

Since 9.0.0 Phosphor is the default and all three apps draw it, but the snapshot references stay
in Apple's symbols (`assertComponentSnapshot(symbols: .apple)`), so they check a look no app
ships. Re-recording them in Phosphor changes several hundred PNGs (about 780 in all): one manual
CI run with `record_snapshots: all` and `.phosphor` as the default of `symbols:`. Worth it when
the owner wants the references to show what the apps draw.
