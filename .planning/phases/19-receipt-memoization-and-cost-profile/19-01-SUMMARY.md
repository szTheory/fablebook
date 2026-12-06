---
phase: 19-receipt-memoization-and-cost-profile
plan: 01
subsystem: testing
tags: [receipt-cost, suite-profile, evidence, ci-performance]
requires: []
provides:
  - before-change per-call cost of verify_receipt_lines! and assert_receipt! on both lanes
  - ranked 40-test and 20-module profile per lane at seed 19001
  - hosted per-leg totals of the last five successful main runs
affects: [19-02, 19-03, 19-04, 20]
status: complete
actuals:
  tokens: 30000
  tasks: 3
  commits: 3
plan_head_before: d0013d2161fda7dd35878d93383e2729eb21f36c
plan_head_after: b7e54ee1ad22ffd387ba0ade553c998d6a5d9eaa
key-files:
  created:
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/receipt-cost-probe.exs
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/receipt-cost.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/slowest-core.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/slowest-floor.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/suite-totals.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/hosted-legs.tsv
  modified: []
key-decisions:
  - "Reductions, not wall seconds, are the deterministic before/after comparison"
requirements-completed: []
---

# Phase 19 Plan 01: Before-change receipt cost and suite profile Summary

Planning-only evidence taken at unmodified revision `d0013d2`: receipt verification cost per call on both lanes, a ranked seed-19001 suite profile per lane, and hosted per-leg totals.

## Task results

1. **Receipt cost (commit d2f4606).** The committed probe `receipt-cost-probe.exs` was copied into `test/fablebook/`, run per lane and deleted. Each lane passed (`Result: 1 passed` on core). `git ls-files --others --exclude-standard test` printed nothing afterwards. Every rejected wrong-lane call raised `Fablebook.Test.InstalledOtp.Error`.

   | Op (calls 1, 2, 3) | Core seconds | Core reductions (M) | Floor seconds | Floor reductions (M) |
   |---|---|---|---|---|
   | verify_receipt_lines | 2.48, 2.43, 3.47 | 138.8, 139.0, 140.9 | 4.09, 1.82, 3.06 | 135.1, 126.4, 129.4 |
   | assert_receipt | 11.30, 6.91, 6.29 | 605.1, 356.8, 355.2 | 13.21, 6.60, 6.45 | 568.5, 329.9, 329.2 |
   | rejected_wrong_lane (1, 2) | 3.18, 3.03 | 141.0, 140.6 | 3.11, 1.93 | 131.4, 126.7 |

   Cold versus warm: call 1 of each op in a VM is cold. The cold `assert_receipt!` call carries one-time costs (about 250M extra reductions), and calls 2 and 3 are warm at about 355M (core) and 329M (floor) reductions. The planning-time figures were 4.2 to 6.7 s for `assert_receipt!` and 1.4 to 3.0 s for verification. The observed warm values are higher (about 6.3 to 6.9 s), and the machine was busier than at planning time. Wall seconds are observations; reductions are the comparison plan 03 repeats. An `assert_receipt!` call is about 2.5 verifications' worth of reductions (two verifications plus one ownership fingerprint and checks), consistent with the plan's description.

2. **Suite profile (commit 09c93af).** `bin/lane <lane> test --slowest 40 --slowest-modules 20 --seed 19001`, one lane at a time, both exit 0.
   - Core: 668.3 s wall (146.7 s async, 521.5 s sync), `1116 passed (29 properties, 1087 tests), 16 excluded`. This is far above the planning-time 310.1 s. It was most likely machine load (the run overlapped other local activity, including `gh` queries). Treat it as an observation, not the baseline for wall time. The ranking is stable. Slowest tests are the saved-settings receipt acceptance test (38.5 s core, 20.7 s floor) and the debugger installed-wide acceptance test (32.5 s core, 19.9 s floor).
   - Floor: 310.4 s wall (57.3 s async, 253.0 s sync), `29 properties, 1103 tests, 0 failures, 9 excluded`, close to the planning-time 319.0 s.
   - Top modules: `TierSweepDebuggerRemainderTest` (90.2 s core, 45.8 s floor), `HexPublishTest` (82.5 s core), `TierSweepExclusionsTest` (78.1 s core, 38.5 s floor), `TierSweepSavedSettingsTest` (33.4 s floor), `TierSweepAcceptanceTest` (32.9 s floor).
   - Run-to-run spread is not measured here (one run per lane). The core wall time of this run is not suitable for an after-comparison without a rerun on a quiet machine.

3. **Hosted legs and cheap checks (commit b7e54ee).** `hosted-legs.tsv` holds 40 positive-duration leg rows from runs 47611243910, 47613938060, 47614472395, 47615135975 and 47677453709. Critical path (larger lane maximum, seconds) per run: 312, 301, 371, 275, 334. The five-run median is 312 s (5:12), against the v0.14 median of 4:33. The scope gate passed: the tree diff against origin/main touches only `.planning/**` paths, and none are under `test/contract/`. `mix format --check-formatted` exit 0, `MIX_ENV=test mix compile --warnings-as-errors` clean, `mix credo --strict` found no issues, `mix xref` found no cycles, and `bin/lane core test test/planning/planning_state_test.exs --warnings-as-errors` printed `Result: 20 passed`.

## Observed exit statuses

- Task 1 automated check: exit 0 at the tested revision `b7e54ee` (evidence content from `d0013d2`).
- Task 2 automated check: exit 0.
- Task 3 automated check: exit 0 (run in pieces, each exit 0).
- Acceptance grep for `/Users/` or `/home/` in the TSVs printed 0.

## Deviations from Plan

None - plan executed as written. Three commits were made (one per task) instead of one combined evidence commit, per the task commit protocol. `requirements.mark-complete` was not run for SUITE-03 and SUITE-04: this plan delivers only the before half and the profile evidence, so the requirements stay pending for plans 02 to 04.

## Known Stubs

None.

## Threat Flags

None.

## Self-Check: PASSED

All six evidence files exist, commits d2f4606, 09c93af and b7e54ee are ancestors of HEAD, and no probe file remains under `test/`.
