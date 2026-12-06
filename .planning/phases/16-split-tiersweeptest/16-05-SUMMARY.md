---
phase: 16-split-tiersweeptest
plan: 05
subsystem: testing
tags: [delivery, ci-receipt, hosted-ci]
requires: [16-04]
provides:
  - squash-merged PR #140 on an exact green head
  - hosted sample and the two failed heads recorded in CI-PERFORMANCE.md
  - v0.14 phase 16 delivery receipt
affects: [17]
requirements: [CIPATH-03]
status: complete
completed: 2026-12-06
actuals:
  tasks: 2
---

# Phase 16 Plan 05: Delivery and closeout Summary

PR [#140](https://github.com/szTheory/fablebook/pull/140) squash-merged as `a3d063e8cc460fe33bb1bcb634882ecd30513726` on reviewed head `11154e94d84d9d2d5590d401f82831e468ecf8aa`. The exact-head run [47604368745](https://github.com/szTheory/fablebook/actions/runs/47604368745) passed every required check: `core` 10:10, `floor` 11:26, security 0:28, dialyzer 0:33, `ci-gate` 0:05. The PR changed `test/support/`, `test/contract/` and `.planning/` only; `git diff --name-only 2213dbf..a3d063e -- lib .github mix.exs` is empty.

## Tasks

| Task | Result |
|------|--------|
| 1 Publish, exact-head CI, pinned merge | Done on the third head. Two earlier heads failed (below). |
| 2 Receipt and hosted sample | This closeout PR: CI-PERFORMANCE.md section, PHASE-DELIVERIES.json receipt, PHASE-MAP status, stale count corrected from 73 to 76 in ROADMAP.md and REQUIREMENTS.md (never in `.planning/intent/`), 16-VERIFICATION.md and 16-LEARNINGS.md. |

## Failed and cancelled heads

- `c9c9c008` (run 47590277668): `core` passed in 12:26, but `floor` was cancelled at its 15-minute timeout; the test step had run 773 s without finishing. Each of the four new modules rebuilt the roughly 22 s tier-sweep graph, adding about 114 s to an unpartitioned run locally. Fixed by sharing the graph through `Memo.fetch(:tier_sweep_graph, &build_graph/0)` in `TierSweepSupport.setup_graph` (two modules together 127.6 s against 160.3 s run alone each).
- `d7db21a6` (run 47595422238): `floor` passed in 10:00 but `core` failed in 2:15 on a Credo alias suggestion in this PR's own change. `mix credo --strict` had been skipped before pushing. Fixed in `11154e9`; a light, skippable `bin/pre_push` hook was added at the owner's request.

## Local gates

Local full `mix ci` and the local floor lane were `not-run` deliberately (owner direction INT-20261205-07: scoped local checks, the exact-head hosted run is the receipt). Local per-file core times, cold: acceptance 67.9 s, debugger remainder 90.3 s, exclusions 114.3 s, saved settings 92.4 s, `tier_sweep_test.exs` 13.0 s; sum 377.9 s against 264.3 s before the split.

## Deviations from Plan

- Plan Task 1 called for one full local run per lane before publishing; replaced by scoped checks and the hosted run per INT-20261205-07. Not-run, not pass.
- Task 1 expected one exact-head run; it took three heads (above). No test was weakened, skipped or excluded, no `.github` change was made, and the floor timeout literal is unchanged.
- The closeout lands as one PR after the merge instead of recording its own run durations (they would be a stale-head note commit).

## Observations for the Owner

- The split without a matrix costs about +1:15 on `core` and +2:30 on `floor` against the Phase 15 after sample (8:56 and 8:54) until Phase 17. One sample against a 2 to 3 minute spread; no saving is claimed.
- Floor headroom on the merged head is 3:34 (11:26 against 15:00). Phase 17's matrix is the real fix.

## Known Stubs

None.

## Self-Check: PASSED

PR #140 state `MERGED` with the merge and head hashes above (checked with `gh pr view 140`); run 47604368745 `conclusion: success` with headSha equal to the reviewed head.
