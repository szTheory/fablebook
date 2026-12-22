---
phase: 30-driver-app-screens
plan: 02
subsystem: ui
tags: [phoenix-liveview, host-components, fablebook-story, logistify-canon, driver-app, delegation, coverage]

# Dependency graph
requires:
  - phase: 30-driver-app-screens
    provides: The StopScreen subject, the driver Story, the .lx-driver CSS section and the driver test from 30-01
provides:
  - OperatorHost.Components.HandOver.hand_over/1
  - OperatorHost.Components.FailedReason.failed_reason/1
  - The screen dispatch clauses in StopScreen.stop/1
  - The ten driver Scenarios with persona/job citations and the no-bulk waiver
  - The driver proof block (coverage, citations, order, pairwise distinctness)
affects: [30-03 recorded outputs, 31 journey and browser proof]

actuals:
  tokens: 5778
  tasks: 3
  commits: 3
plan_head_before: 571f273b2ae599c0b811c4b047f2b1af41648c3d
plan_head_after: ce95f30fbcb9499fdd0a7e46ca74d6537e6acde2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Host component delegation via a screen attr on the Story subject"
    - "Identity-stripped pairwise SHA-256 proof scoped to a Section"
    - "Story module doc recording known source differences without appending canon rows"

key-files:
  created:
    - hosts/operator/lib/operator_host/components/hand_over.ex
    - hosts/operator/lib/operator_host/components/failed_reason.ex
  modified:
    - hosts/operator/lib/operator_host/components/stop_screen.ex
    - hosts/operator/storybook/driver_app.ex
    - hosts/operator/priv/static/assets/app.css
    - hosts/operator/test/driver_app_test.exs

key-decisions:
  - "Delegate screen: :hand_over and :failed from StopScreen.stop/1 and return the delegated root unchanged, so each fragment has exactly one .lx-driver root."
  - "Record the sixteen known source differences in the Story module doc rather than appending rows to the known-source-differences canon entry."
  - "Assert the declared_component_input finding rather than the whole verdict, because persona/job citations report :gap without authoritative records."

patterns-established:
  - "Component source lint extended to the Story module and all three driver components."
  - "Pairwise distinctness scoped to the Driver app Section, including the completed-versus-next-stop pair."

requirements-completed: [SHOWCASE-04, SHOWCASE-05, SHOWCASE-06]

coverage:
  - id: D5
    description: "The hand-over screen renders its own .lx-driver root with the source copy, a decorative signature area and two inert actions through the Story subject."
    requirement: SHOWCASE-04
    verification:
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the hand-over renders its own driver root with the source copy and a decorative signature"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the hand-over Scenario renders the source copy, summary and two inert actions"
        status: pass
    human_judgment: false
  - id: D6
    description: "The failed-reason screen renders What happened? plus the four fixed reasons as inert full-width targets, with no stop shell."
    requirement: SHOWCASE-05
    verification:
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the failed-reason screen renders four inert reason buttons and no stop shell"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the failed-reason Scenario renders the four declared reasons and no stop shell"
        status: pass
    human_judgment: false
  - id: D7
    description: "The ten driver Scenarios are declared in order, cite persona-driver/job-driver and their source case, report no coverage gaps, waive the two bulk classes and render pairwise distinct."
    requirement: SHOWCASE-06
    verification:
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#the ten driver Scenarios are declared in order and cite the persona, job and case"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#Driver app coverage has no gaps and waives the two bulk classes"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/driver_app_test.exs#no two driver Scenarios render identically under an identity-stripped hash"
        status: pass
    human_judgment: false

duration: 5min
completed: 2026-12-22
status: complete
---

# Phase 30 Plan 02: Hand-over, failed-reason and the driver proof Summary

**The driver's hand-over and failed-reason screens render as host-owned components through the Story subject, and the ten Scenarios are proven for citations, coverage, order and pairwise distinctness.**

## Performance

- **Duration:** 5 min
- **Tasks:** 3
- **Files modified:** 6
- **Commits:** 3 (measured from the plan ledger)

## Accomplishments

- `OperatorHost.Components.HandOver.hand_over/1` and `OperatorHost.Components.FailedReason.failed_reason/1` render their own `.lx-driver` roots with the source copy and inert actions.
- `StopScreen.stop/1` dispatches `screen: :hand_over` and `screen: :failed` to those components and returns the delegated root unchanged, so no fragment nests a second driver root.
- `OperatorHost.Book.DriverApp` declares all ten Scenarios in source order, each citing `persona-driver`, `job-driver` and its `/cases/N` case, and its module doc records the sixteen known source differences.
- The `.lx-driver` CSS gains the signature area (fixed 160 px height, hairline border, baseline) and the 56 px reason buttons before the board section.
- `driver_app_test.exs` now proves the component structure, the delegation, the signature geometry, the source lint over the components and Story, the ten-Scenario order and citations, zero coverage gaps with the two bulk waivers, the vacuous/`not_run` cases, the identity-stripped pairwise hash and hostile-address escaping.

## Task Commits

Each task was committed atomically:

1. **Task 1: Hand-over and failed-reason components with the screen dispatch** - `bc66618` (feat)
2. **Task 2: The two remaining Scenarios and the Story's known-differences doc** - `1e5e88f` (feat)
3. **Task 3: Coverage, citations, order and pairwise distinctness** - `ce95f30` (feat)

**Plan metadata:** committed with this SUMMARY (docs: complete plan)

## Files Created/Modified

- `hosts/operator/lib/operator_host/components/hand_over.ex` - `HandOver.hand_over/1`
- `hosts/operator/lib/operator_host/components/failed_reason.ex` - `FailedReason.failed_reason/1`
- `hosts/operator/lib/operator_host/components/stop_screen.ex` - the two `screen` dispatch clauses
- `hosts/operator/storybook/driver_app.ex` - `driver_hand_over`, `driver_failed_stop` and the sixteen-item known-differences module doc
- `hosts/operator/priv/static/assets/app.css` - signature and reason-button rules before `.lx-board {`
- `hosts/operator/test/driver_app_test.exs` - the component, Scenario, coverage, citation, order and distinctness checks

## Decisions Made

- The delegated component's root is returned unchanged; the test asserts exactly one `.lx-driver` root per fragment rather than a wrapper.
- The `declared_component_input` finding is asserted directly (status `:pass`) instead of the whole verdict, because the driver Scenarios' persona/job citations report `:gap` when no authoritative records are supplied.
- The known source differences live in the Story module doc, so the Foundations 24-row difference table and its contract test stay unchanged.
- The Story's `@driver_states` list was extended to all ten ids so the no-Steel / no-inline-style fragment check covers the two new screens.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

Expected recorded-output reds, owned by plan `30-03`, not defects:
- `mix fablebook.manifest --check` reports the committed manifest stale (the new Scenarios and components are unrecorded).
- `catalog_reload_test.exs` still pins the duplicate-subject diagnostic at the position `30-01` moved it to; `30-03` records the final line.
- `canon_test.exs` still expects `orphan_personas == ["persona-driver"]` and `uncovered_jobs == ["job-driver"]`.
- `bin/verify_operator_host_prod`'s compiled-ID pin is not yet updated with the ten driver ids.

`dispatch_board_test.exs` is green because its two coverage expectations were flipped in `30-01`.

## Deferred Issues

- **Pre-existing `.lx-driver` class collision:** the driver root class also matches the board's Driver column cells in `app.css`, so the board's cells inherit the driver border, panel ground, `max-width` and font. This predates plan `30-02` (introduced in `30-01`) and needs a class rename on one side; logged in `deferred-items.md` for Phase 31's browser leg.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Plan `30-03` owns the recorded-output regeneration (both manifest fixtures, the reload position pin, the compiled-ID pin, the two `canon_test.exs` driver-absence expectations) and the Foundations narrow-change assertion.
- Browser proof of geometry, fonts and console errors remains `not-run` in Phase 30; Phase 31 owns the operator `e2e` leg.

---

*Phase: 30-driver-app-screens*
*Completed: 2026-12-22*

## Self-Check: PASSED

- FOUND: hosts/operator/lib/operator_host/components/hand_over.ex
- FOUND: hosts/operator/lib/operator_host/components/failed_reason.ex
- FOUND: hosts/operator/storybook/driver_app.ex
- FOUND: hosts/operator/test/driver_app_test.exs
- FOUND: bc66618
- FOUND: 1e5e88f
- FOUND: ce95f30
