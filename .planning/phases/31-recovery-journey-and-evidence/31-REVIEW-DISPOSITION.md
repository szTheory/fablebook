# Phase 31: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| WR-01 — step `description`/`action` not type-validated | Warning | fixed | `step_optional_string/5` rejects a non-binary or empty value with `:canon_invalid`; the resolver passes the validated values to `step_map/5` |
| WR-02 — a terminal step's action renders a dead anchor | Warning | fixed | `resolve_steps/3` rejects an action on the final step with `:canon_invalid` |
| IN-01 — sidebar Journeys sorted by id, listing by title | Info | fixed | The sidebar now uses `sorted_journeys/1` |
| IN-02 — unreachable empty-steps branch | Info | fixed | Removed; `Catalog.journey_steps/2` already rejects empty steps |
| IN-03 — unformatted vanilla browser test | Info | fixed | `mix format` applied in `hosts/vanilla` |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
