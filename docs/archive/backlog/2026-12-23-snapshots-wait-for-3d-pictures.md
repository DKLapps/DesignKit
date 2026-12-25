---
status: done
type: bug
priority: 3
size: s
created: 2026-12-23
updated: 2026-12-25
branch: claude/designkit-small-bugs-upo019
pr: PRNUM
---
# Snapshots of the 3D trophies wait until their pictures are drawn

Why: on 2026-12-22 `trophyCup().light` failed in a run whose change had nothing to do with it
(CI run 51063622482, attempt 3). In the failing image the bronze and silver cups were missing and
only their shadows were there; gold and platinum matched, and the next attempt passed. The still
cups and medals are pictures rendered from the 3D object, so the snapshot was most likely taken
before two of them were ready on a slow simulator (inferred, not reproduced). One such failure
costs an hour of a macOS runner that all the apps share.

Done when:
- a snapshot with `TrophyCup`, `TrophyShelf` or `UnlockMedal` (`isLive: false`) is taken only
  after every picture on it is drawn, or fails saying which picture never came;
- the comparison is as strict as before.

Notes: `Gallery/SnapshotTests/SnapshotSupport.swift` (the second render on a difference did not
help here), `Sources/DesignComponents/Media/TrophyCup.swift`, `UnlockMedal.swift`. The same run
also drew `trophyShelf().largeText`, `heroScene().light` and `unlockMedal().light` twice.
Seen again in a recording (run 51360009597, 2026-12-23): it wrote `trophyShelf` with three empty
places over good references, which were put back by hand. A recording needs the same wait.
