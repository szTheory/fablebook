---
phase: "28"
slug: "citation-enforcement-and-operator-state-set"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-21"
---

# Phase 28 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit + StreamData (root); ExUnit + PhoenixTest/LazyHTML (operator host) |
| **Config file** | root `mix.exs` `elixirc_paths(:test)`; `hosts/operator/mix.exs` |
| **Quick run command** | `mix test test/fablebook/catalog_citations_test.exs test/fablebook/catalog_coverage_test.exs test/fablebook/story_test.exs --warnings-as-errors` |
| **Quick host command** | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs --warnings-as-errors` |
| **Full suite command** | `mix ci` and `bin/verify_operator_host` |
| **Estimated runtime** | focused ~60 s each; full suites minutes |

---

## Sampling Rate

- **After every task commit:** the quick command for the touched lane.
- **After every plan wave:** `mix ci` and `bin/verify_operator_host`.
- **Before `/gsd-verify-work`:** both full suites, `bin/verify_canon --check-canon`, `mix fablebook.manifest --check`, `bin/verify_operator_host_prod`.
- **Max feedback latency:** 120 seconds.

---

## Per-Task Verification Map

| Requirement | Wave | Test Type | Automated Command | File Exists | Status |
|-------------|------|-----------|-------------------|-------------|--------|
| CANONCORE-04 | 1 | unit/integration | `mix test test/fablebook/catalog_citations_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| CANONCORE-05 | 1 | unit/integration | `mix test test/fablebook/catalog_coverage_test.exs --warnings-as-errors`; `bin/verify_canon --check-canon` | ❌ W0 | ⬜ pending |
| LOGCANON-02 | 1 | unit/integration | `mix test test/fablebook/story_test.exs test/fablebook/catalog_test.exs --warnings-as-errors`; host `canon_test.exs` | ✅ update | ⬜ pending |
| SHOWCASE-02 | 2 | integration + structural | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| SHOWCASE-03 | 2 | integration | host coverage/pairwise test; `bin/verify_operator_host` | ❌ W0 | ⬜ pending |
| all | 3 | recorded output + script | `mix fablebook.manifest --check`; `bin/verify_operator_host_prod`; `bin/verify_canon --check-canon` | ✅ regenerate/update | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `test/fablebook/catalog_citations_test.exs` — positive, broken, missing, warn, waiver, Story-waiver, not-run
- [x] `test/fablebook/catalog_coverage_test.exs` — orphans, uncovered jobs, sections, gaps, waived classes
- [x] `test/fablebook/story_test.exs` / `catalog_test.exs` — `section:` validation and grouping; three new state atoms
- [x] `hosts/operator/test/dispatch_board_test.exs` — nine states, copy, scheme, pairwise render hash
- [x] `hosts/operator/test/coverage_test.exs` (or extend `canon_test.exs`) — operator gaps `[]`, citations, orphans
- [x] A new `test/contract/canon_verify_wiring_test.exs` in its own test-only PR

Existing infrastructure covers the rest; no framework install is needed.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Browser geometry of the nine states at the Canvas width | SHOWCASE-02 | The operator browser harness is Phase 29 | Structural invariants only in Phase 28; record the browser measurement `not-run` with the Phase 29 owner. Never claim a pass. |
| Sidebar section headings (`Operator console`) | LOGCANON-02 | User-visible copy; owner review | Assert the catalog grouping automatically; the visual heading is reviewed with the Phase 31 owner pass. |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 120s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-21
