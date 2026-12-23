# The syncs from Tenra's copy, until 2026-10-01

History. Until DesignKit 0.3.0 the design system lived in Tenra too, and each sync is a row below.
Since then DesignKit is the only place it lives (CLAUDE.md, "Source of Truth").

DesignKit was synced FROM Tenra's own copy: three-way merge per file (base = the Tenra commit of the
previous sync, theirs = Tenra `main`, ours = DesignKit), keeping DesignKit's `public` API and
parameterization. The log below records those syncs.

| Date | Tenra commit | Notes |
|---|---|---|
| 2026-06-10 | `4392be3` (2026-06-04) | v0 extraction |
| 2026-09-30 | `74a12c5` (2026-09-26) | 20 changed files merged; 36 new files (components, charts, helpers); 5 retired components deprecated; docs ported |
| 2026-10-01 | `b23782c` | Last sync: Tenra's copy removed, Tenra consumes DesignKit 0.3.0 (its unit tests for formatting, the expression evaluator and the calculator model moved here) |
