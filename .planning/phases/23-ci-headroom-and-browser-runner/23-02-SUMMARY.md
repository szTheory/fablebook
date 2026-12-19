---
phase: 23-ci-headroom-and-browser-runner
plan: 02
subsystem: infra
tags: [ci, github-actions, delivery]
requires: [23-01]
provides:
  - PR 166 squash-merged to main (6af9a318e30f207a02cfc56515b9703622349ad7); ci.yml on main is 219 lines
  - hosted exact-head receipt with step-log counts and critical-path timings
  - branch gsd/v0.17-23-runner-decision cut from merged main
affects: [23-03, 23-04, phase-24-e2e-job]
actuals:
  tokens: 15000
  tasks: 3
  commits: 1
plan_head_before: 8beb3c7
plan_head_after: e4471d070686ff7d7b536d587ba5f6cc596238bb
key-files:
  created:
    - .planning/phases/23-ci-headroom-and-browser-runner/evidence/23-02-hosted-receipt.md
  modified:
    - .planning/references/PHASE-DELIVERIES.json
    - .planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json
    - .planning/state.json
key-decisions:
  - "Receipt and SUMMARY stay off the PR branch so the exact-head run is not made stale; they are committed on the next branch"
requirements-completed: [FIDEL-01]
duration: 75min
completed: 2026-12-10
status: complete
---

# Phase 23 Plan 02: Refactor PR delivery Summary

PR 166 delivered the 23-01 CI headroom refactor: the exact-head hosted run (https://github.com/szTheory/fablebook/actions/runs/48599650727) was green on e4471d0, its step logs showed the moved checks on the right legs, and the PR was squash-merged pinned to that head.

## Accomplishments

- Pre-push: planning health clean after a registry fix, `mix test test/contract test/planning` green, `bin/pre_push` green, no `test/contract` diff.
- Step logs confirm: vanilla host passed on core 2 (1), operator host production passed on core 3 and floor 3 (2), `no host checks for` on core 1 and 4 and floor 1, 2 and 4 (5); hex audit and PLT key lines present.
- `ci_shape_test` ran inside the four green core partitions via `mix ci --partitions 4` (whole suite); not named in logs, recorded as such.
- Critical path: wall 348 s against 298 s (pre-refactor main run) and 442 s (PR 165 run); longest job 299 s against 291 s. No job or serial step added; variance exceeds the difference. No safe CI improvement identified.
- Merged 6af9a31; `ci.yml` on origin/main is 219 lines.

## Deviations from Plan

**1. [Rule 3 - Blocking] Planning state needed a registry fix, not only a refresh**
- **Found during:** Task 1
- **Issue:** `bin/refresh_planning_state` left errors: no Phase 22 delivery receipt, Phases 23 and 24 unregistered in `PHASE-MAP.json`, and the intent citation test rejected a citation to the not-yet-written runner ADR.
- **Fix:** appended the observed Phase 22 receipt (PR 163), set Phase 22 delivered, registered Phases 23 and 24 (as the v0.16 start did for 22), reworded the runner-ADR placeholder to "the new runner ADR" in 23-01-SUMMARY, 23-04-PLAN and the 23-01 evidence note. No gate lowered.
- **Commit:** e4471d0

**2. [Process] gh login vanished mid-run**; owner re-authenticated and execution resumed at task 2 step 4. Documented as an interruption, not a plan change.

Two untracked local directories under `.planning/phases/` (03 and 04, preserved recovery evidence) are not in git; they only affected local health checks before the registry fix.

## Known Stubs

None.

## Self-Check: PASSED

PR 166 MERGED, merge commit 6af9a31, `ci.yml` 219 lines on origin/main, receipt present.

Next: `/gsd-execute-phase 23` continues with plan 23-03, the browser runner spike, which stops at one blocking human package-legitimacy checkpoint.
