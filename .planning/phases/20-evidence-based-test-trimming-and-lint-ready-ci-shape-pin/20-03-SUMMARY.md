---
phase: 20
plan: 03
subsystem: test-suite
status: complete
requirements: [SUITE-05]
commits: 2
plan_head_before: c0283e3
plan_head_after: 0bfb1e0
---

# Phase 20 Plan 03: receipt-family trims and exclusions explanation Summary

One duplicate bad-footer verification merged away (14 to 13 tests); graph-digest and construction left alone with measured reasons; exclusions lane spread explained without editing the contract test.

## Decisions (details in evidence/trim-decisions.tsv, parity.tsv P20-04..P20-10)

| Candidate | Decision | Measured |
|---|---|---|
| C-receipt-footer | kept (flag for owner review) | removed test 1006 ms median core, 612 ms floor; whole-file wall not separable under host load 10-13 |
| C-receipt-construction | unchanged | construction about 10% of kind tests (max 15%), below 25% |
| C-graph-digest | reverted (no edit) | Memo.digest of graph 78.3M reductions, 1.25 s, 76% of warm call; no sound cheaper key |
| C-exclusions-floor | explained | floor-only 3707 ms vs core-only 2789 ms; rest noise; no edit |
| C-debugger-remainder, C-bundle-task-property, C-builder-sec04 | unchanged | P20-08..P20-10 |

## Evidence

- Mutation proofs (not committed): `count_mismatches: [:x]` fails only the bad-footer kind test; a non-rejecting `reject/1` fails all seven kinds, the order test and the stored-key test.
- Ten core runs (seeds 20501-20510) and one floor run: all exit 0, 13 passed.
- Contract files touched in this plan: none (tier_sweep_exclusions_test.exs, debugger_settings.ex, memo.ex untouched; equal to origin/main).
- Muex floors not argued here; plan 04 measures them.

## Deviations

- Rule keep-measure for C-receipt-footer (median whole-file core drop of at least 1 s) could not be demonstrated by wall time; kept on the per-test removal evidence.

## Self-Check: PASSED
