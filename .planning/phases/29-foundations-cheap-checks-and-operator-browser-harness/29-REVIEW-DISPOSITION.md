# Phase 29: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| WR-01 — Glossary Avoid column ignores avoid_exceptions | Warning | fixed | `fix(29): address code review warnings` — `avoid_label/2` now subtracts `avoid_exceptions`; catalog and browser tests updated to `order, package` |
| WR-02 — "Canon entries" printed the provenance file count | Warning | fixed | `fix(29): address code review warnings` — label renamed to `Provenance entries`, preserving the plan's decision to render the provenance count (30) |
| WR-03 — Foundations hard-codes Logistify sample copy and the Signal note | Warning | deferred | The v0.19 canon is Logistify-only by owner direction; generalizing Foundations content for any adopter canon is directional work recorded in the phase deferred ideas |
| WR-04 — stale pending patch on catalog reload | Warning | fixed | `fix(29): address code review warnings` — the reload handler clears `book_view_pending_patch` before re-resolving the route |
| WR-05 — source lint passes vacuously on an empty glob | Warning | fixed | `fix(29): address code review warnings` — the test asserts the scanned file set is non-empty |
| IN-01 — unused `attr :info` | Info | fixed | `fix(29): address code review warnings` — removed the attr and its call-site argument |
| IN-02 — `verify_canon --check-source` exits 0 for `not-run` | Info | skipped | Latent only; the mode is not wired into CI and changing its exit semantics is out of this phase's scope |
| IN-03 — `difference_rows/1` trusts an unvalidated shape | Info | skipped | The canon frontmatter parser validates the entry shape before it reaches the component |
| IN-04 — `@contrast_order` duplicates the canon minimums order | Info | skipped | Intentional display order from the UI-SPEC; a shared constant is a later refactor |
| IN-05 — pre-existing `section_reference_check` label | Info | skipped | Pre-existing wording, outside this phase's change set |
| IN-06 — defensive fallbacks are unreachable | Info | skipped | Defensive depth with no behavior cost; removing them would couple the component to canon internals |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
Set `deferred` by hand and put the reason in the Source cell; both are preserved.
