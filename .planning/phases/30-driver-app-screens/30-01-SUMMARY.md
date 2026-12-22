---
phase: 30-driver-app-screens
plan: 01
subsystem: ui
tags: [phoenix-liveview, host-components, fablebook-story, logistify-canon, css-conformance, driver-app]

# Dependency graph
requires:
  - phase: 28-operator-console
    provides: The Logistify Book, the Operator console board pattern, the Driver app Section, and persona-driver/job-driver canon
  - phase: 29-foundations
    provides: The approved Foundations baseline and the board conformance/CSS-guard patterns
provides:
  - OperatorHost.Components.StopScreen.stop/1 with eight stop-screen states
  - OperatorHost.Book.DriverApp Story with eight Scenarios and the no-bulk waiver
  - The .lx-driver CSS section before .lx-board, with driver-scoped conformance guards
  - driver_app_test.exs wired into bin/verify_operator_host
affects: [30-02 hand-over and failed-reason, 30-03 recorded outputs, 31 journey and browser proof]

actuals:
  tokens: 7801
  tasks: 3
  commits: 3

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Host presentational function components under hosts/operator/lib/operator_host/components/"
    - "Story-scoped reasoned waiver for a source-declared no-op state class"
    - "Driver-scoped CSS allowlist and negative-control guard"

key-files:
  created:
    - hosts/operator/lib/operator_host/components/stop_screen.ex
    - hosts/operator/storybook/driver_app.ex
    - hosts/operator/test/driver_app_test.exs
  modified:
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/priv/static/assets/app.css
    - hosts/operator/test/dispatch_board_test.exs
    - bin/verify_operator_host

key-decisions:
  - "Declare the component id driver_app so component_label/1 equals the Driver app Section title and the duplicate heading is suppressed."
  - "Cite /stops/2, /stops/5 and /stops/8 (the actual array indices) rather than the UI-SPEC's /stops/0, /stops/3 and /stops/6."
  - "Keep the driver CSS section before .lx-board so the board's post-.lx-board extraction stays free of the driver Signal hex."
  - "Flip the two dispatch_board_test coverage expectations to [] in the same commit that declares the driver Story."

patterns-established:
  - "Driver-scoped CSS guard: extract the section from .lx-driver to .lx-board and assert type/weight/line-height/target/radius allowlists plus canon role literals."
  - "Negative control seeds a 13px size and a --lx-steel reference into a copy of the driver section and proves the guard rejects them."

requirements-completed: [SHOWCASE-04, SHOWCASE-05]

coverage:
  - id: D1
    description: "The driver next stop renders end to end at a 440px-capped column through the host pipeline, with the source copy, lane and two inert actions."
    requirement: SHOWCASE-04
    verification:
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the driver Canvas renders the next stop through the host pipeline"
        status: pass
    human_judgment: false
  - id: D2
    description: "The stop screen covers completed, empty, loading, offline, long, many and boundary with the source's declared copy, data and accessibility roles."
    requirement: SHOWCASE-05
    verification:
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the completed stop / the empty route / the loading route / the offline route / the long state / the many route / the boundary stop"
        status: pass
    human_judgment: false
  - id: D3
    description: "The driver CSS uses only canon role values and declared type/target values, confines Signal to the next-stop lane rule, refuses Steel and Secondary text, and sits before .lx-board."
    requirement: SHOWCASE-04
    verification:
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the driver CSS uses only the declared type, weight, line-height and target values"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the driver CSS guard rejects a seeded type size and a Steel reference"
        status: pass
    human_judgment: false
  - id: D4
    description: "The driver Story cites persona-driver and job-driver, so the board suite reports no orphan personas or uncovered jobs at this boundary."
    requirement: SHOWCASE-05
    verification:
      - kind: unit
        ref: "hosts/operator/test/dispatch_board_test.exs#operator coverage reports no gaps, the one waiver and the dispatcher citations"
        status: pass
    human_judgment: false

duration: 4min
completed: 2026-12-22
status: complete
---

# Phase 30 Plan 01: Driver stop screen Summary

**The driver stop screen renders eight source-cited states end to end at phone width, with the .lx-driver CSS section and driver-scoped conformance guards.**

## Performance

- **Duration:** 4 min
- **Started:** 2026-12-22T15:20:58Z
- **Completed:** 2026-12-22T15:25:09Z
- **Tasks:** 3
- **Files modified:** 7

## Accomplishments

- `OperatorHost.Components.StopScreen.stop/1` renders the next stop plus completed, empty, loading, offline, long, many and boundary from literal source data.
- `OperatorHost.Book.DriverApp` declares the eight Scenarios, the twelve state classes and the `bulk_selected`/`bulk_done` no-bulk waiver.
- The `.lx-driver` CSS section sits before `.lx-board`, uses only canon role values, and is guarded by a driver-scoped allowlist with a negative control.
- `driver_app_test.exs` proves the canvas path, every state's copy and structure, the CSS ordering and the color/type constraints, and runs in `bin/verify_operator_host`.
- The board suite stays green because its two coverage expectations flip to `[]` in the same commit that declares the driver Story.

## Task Commits

Each task was committed atomically:

1. **Task 1: The next stop renders end to end at phone width** - `34d01f8` (feat)
2. **Task 2: The stop screen's other seven states** - `40a9638` (feat)
3. **Task 3: Driver geometry, responsive rule and CSS guards** - `6ab499c` (feat)

**Plan metadata:** committed with this SUMMARY (docs: complete plan)

## Files Created/Modified

- `hosts/operator/lib/operator_host/components/stop_screen.ex` - `StopScreen.stop/1`, the Story subject and stop anatomy
- `hosts/operator/storybook/driver_app.ex` - the Driver app Story with eight Scenarios and the waiver
- `hosts/operator/storybook/operator_book.ex` - one `driver_app` component declaration
- `hosts/operator/priv/static/assets/app.css` - the `.lx-driver` section before `.lx-board`
- `hosts/operator/test/driver_app_test.exs` - canvas, state, CSS and negative-control checks
- `hosts/operator/test/dispatch_board_test.exs` - two coverage expectations flipped to `[]`
- `bin/verify_operator_host` - `driver_app_test` added to the second test list

## Decisions Made

- Component id `driver_app` suppresses the duplicate Section heading (`component_label/1` equals the Section title).
- Stop pointers use the real array indices `/stops/2`, `/stops/5`, `/stops/8`, not the UI-SPEC's transcription.
- The driver declaration block omits `--lx-steel` and `--lx-focus`; the driver has no links or focusable controls and the contract requires zero Steel.
- The driver's message, status and skeleton branches were written with the component in Task 1; Task 2 adds only the state data, CSS and tests for them.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Corrected the Signal reference confinement assertion**
- **Found during:** Task 3 (driver CSS guards)
- **Issue:** The first draft asserted exactly one `var(--lx-signal)` occurrence, but the next-stop lane rule legitimately uses it twice (border and background).
- **Fix:** Assert both occurrences are inside the `.lx-driver-stop[data-stop="next"]` rule and that removing that rule leaves zero references.
- **Files modified:** hosts/operator/test/driver_app_test.exs
- **Verification:** `MIX_ENV=test mix test test/driver_app_test.exs --warnings-as-errors` passes 17 tests.
- **Committed in:** `6ab499c` (Task 3 commit)

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** No scope change; the fix makes the confinement check correct rather than one occurrence short.

## Issues Encountered

Expected recorded-output reds, not defects, until plan `30-03` regenerates them:
- `mix fablebook.manifest --check` reports the committed manifest stale (the new Story and component are unrecorded).
- `catalog_reload_test.exs` pins the duplicate-subject diagnostic at position 35; the component entry moves `use Fablebook.Story,` to 41.
- `canon_test.exs` still expects `orphan_personas == ["persona-driver"]` and `uncovered_jobs == ["job-driver"]`.
- `bin/verify_operator_host_prod`'s compiled-ID pin is not yet updated.

`dispatch_board_test.exs` is green because its two expectations flipped inside Task 1.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Plan `30-02` can add `HandOver.hand_over/1` and `FailedReason.failed_reason/1`, the two remaining Scenarios and the `screen` delegation clauses.
- Plan `30-03` owns the recorded-output regeneration (manifest fixtures, reload position pin, compiled-ID pin, `canon_test.exs`) and the Foundations narrow-change assertion.
- Browser proof of geometry, fonts and console errors remains `not-run` in Phase 30; Phase 31 owns the operator `e2e` leg.

---

*Phase: 30-driver-app-screens*
*Completed: 2026-12-22*

## Self-Check: PASSED

- FOUND: hosts/operator/lib/operator_host/components/stop_screen.ex
- FOUND: hosts/operator/storybook/driver_app.ex
- FOUND: hosts/operator/test/driver_app_test.exs
- FOUND: 34d01f8
- FOUND: 40a9638
- FOUND: 6ab499c
