---
phase: 35-design-system-as-a-brand-book
plan: 01
subsystem: testing
tags: [baseline, planning-owners, host-tests, chrome-css, spacing-gate]

requires:
  - phase: 31-recovery-journey-and-evidence
    provides: the Logistify Journey, Personas and driver screens that the stale host assertions describe
provides:
  - Phase 35 registered in the planning owners
  - operator host and browser assertions that match recorded owner direction
  - chrome CSS back on the 4px spacing grid
  - a recorded local green run of every lane the plan names
affects: [35-02, 35-03, 35-04, 35-05]

actuals:
  tokens: 20758
  basis: touched
  tasks: 3
  commits: 3

plan_head_before: a135edd9ca70ba579a062359020bea136c8e209d
plan_head_after: a8c4ba8e27e90480ce33812917ecdb7dd5fa9b1b
commits: 3

tech-stack:
  added: []
  patterns:
    - "The operator host lane runs from a temporary worktree only after the gitignored pinned brand source cache is copied into it"

key-files:
  created: []
  modified:
    - .planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/journey_catalog_test.exs
    - hosts/operator/test/driver_app_test.exs
    - hosts/operator/test/operator_browser_test.exs
    - assets/css/fablebook.css
    - priv/static/fablebook.css

key-decisions:
  - "Only PHASE-MAP.json needed the Phase 35 entry: state.json already listed it."
  - "The operator host lane's temporary worktree gets a copy of .cache/brand_sources, the local equivalent of the CI restore through bin/fetch_brand_sources."

patterns-established: []

requirements-completed: [INT-20261228-05]

coverage:
  - id: D1
    description: "Phase 35 is registered with the planning owners"
    verification:
      - kind: unit
        ref: "mix test test/planning --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D2
    description: "The five stale host assertions and the Journey step browser proof match recorded owner direction"
    verification:
      - kind: integration
        ref: "bin/verify_operator_host"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#the sidebar tracks the selected Journey step through fragment navigation"
        status: pass
    human_judgment: false
  - id: D3
    description: "Chrome CSS spacing is on the 4px grid, with the gate unchanged"
    verification:
      - kind: integration
        ref: "hosts/operator/test/operator_host_test.exs#catalog chrome meets the approved contrast, target, type, and spacing scales"
        status: pass
      - kind: unit
        ref: "mix test test/contract/asset_drift_test.exs (inside the root suite run)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Every local lane the plan names passes on commit a8c4ba8"
    verification:
      - kind: other
        ref: "mix test --warnings-as-errors; bin/verify_operator_host; bin/verify_vanilla_host; bin/verify_e2e"
        status: pass
    human_judgment: false

duration: 13min
completed: 2026-12-29
status: complete
---

# Phase 35 Plan 01: Green Baseline Summary

**The branch passes the planning, root, operator host, vanilla host and browser lanes again: Phase 35 has a planning owner, the host tests describe the UI the owner asked for, and two chrome rules are back on the 4px grid.**

## Performance

- **Duration:** 13 min
- **Started:** 2026-12-29T12:03:36Z
- **Completed:** 2026-12-29T12:17:29Z
- **Tasks:** 3
- **Files modified:** 7

## Accomplishments

- Added the `logistify-showcase:35` owner entry, which clears the `active_phase_owner` planning failure.
- Updated the review line, sidebar Journeys and Canvas fill assertions, and the Journey step browser proof, each to its recorded intent.
- Changed `.foundations-type-meta` (10px to 8px) and `.persona-tasks h3` (6px to 8px), then rebuilt `priv/static/fablebook.css`.
- Ran every local lane the plan names to a zero exit on commit `a8c4ba8`.

## Task Commits

1. **Task 1: Register Phase 35 with the planning owners** - `882a05f` (chore)
2. **Task 2: Bring the five stale host assertions up to recorded owner direction** - `f5f76cc` (test)
3. **Task 3: Fix the chrome spacing violations** - `a8c4ba8` (fix)

## Lane Evidence

All runs are local, on 2026-12-29. None is hosted CI.

| Lane | Command | Result | Tested commit |
|------|---------|--------|---------------|
| Planning tests | `mix test test/planning --warnings-as-errors` | 60 passed (1 property, 59 tests) | working tree of `882a05f` |
| Pre-push checks | `bin/pre_push` (format, warnings-as-errors compile, `credo --strict`, xref cycles, canon check) | exit 0, no Credo issues, no cycles, canon 19/19 | `a8c4ba8` |
| Root suite | `mix test --warnings-as-errors` | 1494 passed (34 properties, 1460 tests), 16 excluded, 574.7 s | `a8c4ba8` |
| Operator host | `bin/verify_operator_host` in the `fablebook-35-reload` worktree | 69 passed, 142 passed, production verification passed, exit 0 (second run, see Deviations) | `a8c4ba8` |
| Vanilla host | `bin/verify_vanilla_host` | 55 passed, 11 browser tests excluded, exit 0 | `a8c4ba8` |
| Browser | `bin/verify_e2e` | vanilla 11 passed, operator 17 passed, exit 0 | `a8c4ba8` |

The root suite ran at the same time as the operator and vanilla lanes, so its duration is not comparable with the 351.6 s in 35-RESEARCH.md.

After the lanes, the preview on port 4055 was still listening and returned HTTP 200 for the Design system view. `git worktree list` no longer shows `fablebook-35-reload`.

**Not run:**

- Hosted CI: nothing was pushed.
- Floor lane (Elixir 1.18, OTP 27).
- The 16 root tests excluded by the `floor`, `prod_guard` and `release` tags.
- Dialyzer and the ExDoc build.
- A rendered visual look at the two spacing changes. The owner review in 35-05 covers the Design system view.

## Requirements

`requirements-completed` copies the plan's `requirements` field, as the template asks. This plan does **not** deliver INT-20261228-05: no Design system markup changed. Plans 35-02 to 35-05 deliver it.

## Decisions Made

- `state.json` already listed Phase 35, so Task 1 changed only `PHASE-MAP.json`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] The temporary worktree had no pinned brand source**
- **Found during:** Task 3 (operator host lane)
- **Issue:** `.cache/brand_sources` is gitignored, so the worktree command in the plan produced 60/69 passed. The nine failures were a missing `logistify-records.json` or "Pinned source verification failed". The script stopped there, so the second test group and the production checks did not run.
- **Fix:** Copied the local `.cache/brand_sources` (logistify-brand at `6189eb2`, the pinned commit) into the worktree before the lane, then reran the whole lane.
- **Files modified:** none
- **Verification:** the rerun exited 0 with 69 and 142 tests passed and production verification passed.
- **Committed in:** not applicable (environment only)

---

**Total deviations:** 1 auto-fixed (1 blocking).
**Impact on plan:** No repository change and no gate change. Any later plan that reuses the worktree command needs the same copy step.

## Issues Encountered

None beyond the deviation above.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- 35-02 can start from a green branch.
- Add `mkdir -p "$wt/.cache" && cp -R .cache/brand_sources "$wt/.cache/brand_sources"` to any later run of the operator host lane from a worktree.
- The browser test name "the sidebar tracks the selected Journey step through fragment navigation" now covers the Journey page step index, since the sidebar lists no steps. Only its selectors changed here.

## Self-Check: PASSED

Commits `882a05f`, `f5f76cc` and `a8c4ba8` are ancestors of `HEAD`, the modified files exist, and `uat.classify-coverage` read all four coverage entries without errors.

---
*Phase: 35-design-system-as-a-brand-book*
*Completed: 2026-12-29*
