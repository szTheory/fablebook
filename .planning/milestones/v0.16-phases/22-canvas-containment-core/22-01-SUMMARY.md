---
phase: 22-canvas-containment-core
plan: 01
subsystem: docs-and-contract-floor
tags: [adr-0003, sec-03, ctain-05, ctain-06, contract-pins]
requires: []
provides:
  - ADR 0003 Amendments (per-tile lazy iframe default)
  - canvas_claims_test (CTAIN-06 guard)
  - canvas_containment_pins_test (CTAIN-01 guard)
affects: [22-02, 22-03, 22-04, 22-05]
key-files:
  created:
    - test/planning/canvas_claims_test.exs
    - test/contract/canvas_containment_pins_test.exs
  modified:
    - docs/adr/0003-iframe-canvas-through-host-pipeline.md
    - FABLEBOOK-SEED.md
    - .planning/PROJECT.md
    - .planning/references/PRODUCT-REQUIREMENTS.md
    - docs/research/QUALITY-PERF-SRE.md
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md
key-decisions:
  - "Cap, token and cannot-convert-component pins land as new (A) contract files inside plans 22-03/22-04 (INT-20261209-06)"
status: complete
commits: 3
plan_head_before: 34eb438268381af9842975c4e05fc02ef827fc68
plan_head_after: 7d262a8c02058033d4b65c299a91c29edbe578a2
actuals:
  tokens: 14000
  tasks: 3
  commits: 3
completed: 2026-12-09
---

# Phase 22 Plan 01: Docs, claims, CTAIN-05 deferral and contract floor Summary

The iframe attribute confinement claim is gone from SEC-03 (three files) and the QUALITY-PERF-SRE checklist, ADR 0003 records per-tile lazy iframes as default, and two added guard files hold the line.

## Commits
- 310bd90 docs: ADR 0003 amendment, four claim locations, claims test
- 26c5398 docs: CTAIN-05 deferral, CTAIN-06 partial note, seven traceability rows, ROADMAP plan list and criterion 5 amendment
- 7d262a8 test: operator/vanilla canvas pins

## Verification
- Claims test red before doc edits (3 of 4 failed, control passed), green after (4/4).
- Pins test 3/3 green; both new files pass together (7 tests, 0 failures).
- All Task 1 and Task 2 grep acceptance counts passed.
- `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict` (after one fix), xref cycles: pass.
- Local run of test/planning and the contract pins: 68/69 pass; the one failure is `planning_state_test` "coherent canonical planning owners" (see Deferred Issues).
- Change set against the merge base has no M/D entry under test/contract, test/planning, lib or .github.
- Full suite: not-run locally (hosted CI is the receipt).

## CTAIN-06 security-guide clause: NOT MET
docs/ has no security guide (ADR 0019 plans guides for 1.0). No guide was created. The clause is deferred by the owner (INT-20261209-06) and recorded as not met, never pass. CTAIN-06 and CTAIN-05 stay unchecked with notes; text intact.

## Deviations from Plan
None in behavior. Refinement: cap/token/`cannot convert component` pins move into plans 22-03/22-04 as new files (accessors do not exist yet; INT-20261209-06). Minor: the claims test matches amendment needles case-insensitively.

## Deferred Issues
`test/planning/planning_state_test.exs:20` fails with roadmap_milestone, snapshot_phases, milestone_key and active_phase_owner errors for v0.16 / phase 22. It fails identically with ROADMAP.md restored to HEAD, so it predates this plan's edits (STATE.md still shows `total_phases: 0` and no v0.16 snapshot key). Not fixed here (out of scope; planning-state/gates data, and test files are never edited). Hosted CI will show it; the orchestrator should reconcile STATE/PLANNING-GATES for the active v0.16 milestone.

## Known Stubs
None.

## Threat Flags
None.

## Self-Check: PASSED
Created files exist; commits 310bd90, 26c5398, 7d262a8 on branch.
