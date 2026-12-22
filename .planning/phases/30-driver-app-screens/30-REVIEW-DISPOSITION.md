# Phase 30: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| CR-01 — committed manifest fixture stale after a Story-doc edit | Critical | fixed | Regenerated `index.json` and `components.json` with `mix fablebook.manifest`; `--check` is current and `bin/verify_operator_host` is green |
| WR-01 — `skeletons` declared as an integer but used as a boolean | Warning | fixed | Attr changed to `:boolean`; the loading Scenario passes `true`; the fixed five-bar skeleton set renders once |
| WR-02 — `message` and `address` could each render an `h1` | Warning | fixed | The address `h1` renders only when no message is set, so a screen never emits two `h1`s |
| IN-01 — primary button text used Panel instead of Paper | Info | fixed | `color: var(--lx-paper)` matches the UI-SPEC |
| IN-02 — `citation_pointer/1` duplicated across three components | Info | skipped | Small helper duplication; sharing it would couple the three components for no behavior gain |
| IN-03 — redundant `:if` on the instruction `:for` | Info | fixed | Removed; `:for` already handles an empty list |
| IN-04 — delegated attrs advertised on the subject | Info | skipped | Required: `Fablebook.Rules.validate_attrs/2` validates every Scenario against the Story subject |
| IN-05 — no dark driver token block | Info | skipped | No pinned driver case declares a dark scheme; a dark block would be invented |
| IN-06 — the Id typography role is unbuilt | Info | skipped | No pinned case renders an id; recorded as Story difference 17 and in the UI-SPEC |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
