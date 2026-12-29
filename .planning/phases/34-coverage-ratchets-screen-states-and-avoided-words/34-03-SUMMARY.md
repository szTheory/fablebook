---
phase: 34-coverage-ratchets-screen-states-and-avoided-words
plan: 03
subsystem: testing
tags: [exunit, operator-host, ratchet, waivers, playwright]

requires:
  - phase: 34-01
    provides: "`avoided_word` rule and `known_findings:` in `generate_tests/2`"
  - phase: 34-02
    provides: "Screen state test and the `phone_waiver:` Story option"
provides:
  - "Both ratchets run in CI over all 24 operator Scenarios and five Screen Stories"
  - "Reasoned Waivers on four operator Screen Stories"
  - "`OperatorHost.RatchetCases`, run by tag from `bin/verify_operator_host`"
  - "Browser proof that the arrow keys step through a Story's Scenarios"
affects: []

actuals:
  tokens: 54000
  tasks: 3
  commits: 3
commits: 3
plan_head_before: 76940da2da1e0875af031261c6ad4f2521184ec6
plan_head_after: a5a06390ef35d5bceaa077b6a258176808598503

tech-stack:
  added: []
  patterns:
    - "A registered test module that must run is also run with `--only` on its tag, which fails when nothing runs"

key-files:
  created:
    - .planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-UAT.md
  modified:
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/storybook/dispatch_board.ex
    - hosts/operator/storybook/phase12_controls_demo.ex
    - hosts/operator/test/bundle_test.exs
    - hosts/operator/test/operator_browser_test.exs
    - hosts/operator/test/fixtures/manifest/index.json
    - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
    - bin/verify_operator_host

key-decisions:
  - "`bin/verify_operator_host` excludes the `ratchet` tag from its first run and then runs only that tag, so an unregistered module fails CI without running the cases twice"
  - "The empty controls fixture component declares one attr, `note`, so its Scenario renders and is scanned; the library rule is unchanged"
  - "No `known_findings:` for the operator host: no Scenario has a hit"

patterns-established:
  - "Proof that generated cases run is their names in a traced run, never `__ex_unit__().tests`, which also lists `register: false` modules"

requirements-completed: []

coverage:
  - id: D1
    description: "All five operator Screen Stories pass the state ratchet, each exemption written on its Story"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs#OperatorHost.RatchetCases"
        status: pass
    human_judgment: false
  - id: D2
    description: "The 29 generated operator cases run under both ratchets, and an unregistered module fails the check"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --only ratchet"
        status: pass
    human_judgment: false
  - id: D3
    description: "A test proves the ratchets looked at the five Screens, the 24 Scenarios and a loaded word list"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs#the ratchet cases cover every operator Scenario and Screen and scan for real words"
        status: pass
    human_judgment: false
  - id: D4
    description: "Arrow keys step through the driver Screen's Scenarios in a real browser, and Shift+Arrow is left alone"
    verification:
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#arrow keys step through the Story's Scenarios"
        status: pass
    human_judgment: false

duration: 135min
completed: 2026-12-29
status: complete
---

# Phase 34 Plan 03: Operator host adoption Summary

**Both ratchets now run in CI over every operator Scenario and Screen Story, with each exemption written on its Story, and the arrow keys are proved in a browser.**

## Performance

- **Duration:** about 135 min, mostly waiting on local gates with a load average of 75 to 230 from other projects
- **Completed:** 2026-12-29
- **Tasks:** 3
- **Files modified:** 8

## Accomplishments

- Four operator Screen Stories carry Waivers with written reasons; `driver_app` needed none.
- `OperatorHost.RatchetCases` registers 24 Scenario and 5 Screen cases with the persona and job records they cite.
- A browser test steps the driver Screen forward and back with the arrow keys.

## Task Commits

1. **Task 1: Record the operator Screen exemptions** - `b14faa92` (feat)
2. **Task 2: Make the operator generated cases run** - `0746af92` (test)
3. **Task 3: Prove the arrow keys** - `a5a06390` (test)

Both `b14faa92` and `0746af92` carry a `Recorded-Output-Change:` trailer. The squash commit must keep it.

## Verification

Full results, red runs and negative controls are in `34-UAT.md`. In short:

| Check | Result |
|-------|--------|
| `bin/pre_push`, `bin/verify_vanilla_host`, `bin/verify_operator_host_prod`, `mix dialyzer` | pass |
| `mix ci` | fail: 1576 of 1579, three 60 s timeouts; the three pass with a longer limit |
| `bin/verify_operator_host` | fail: one 60 s timeout in its last test run; that test passes with a longer limit |
| `bin/verify_e2e` | fail: 11 Playwright 10 s navigation timeouts of 29 operator tests; the arrow-key test passed |

The three failures are time limits under load, with no assertion failure. No limit was changed. The hosted run on the exact PR head is the receipt for them; it had not run when this file was written, and its link goes in the PR body.

## Decisions Made

See `key-decisions`. The `phone_waiver:` option, the default-on checks and the Waiver sentences remain flagged for owner review in `34-UAT.md`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing critical functionality] A durable check that the ratchet module is registered**
- **Found during:** Task 2
- **Issue:** The plan-check amendment requires a check that fails when the module is unregistered. A one-off command would not have caught a later `register: false`.
- **Fix:** `bin/verify_operator_host` runs the `ratchet` tag alone, which exits 1 when no test runs. Seen failing with `register: false`.
- **Files modified:** `bin/verify_operator_host`, `hosts/operator/test/bundle_test.exs`
- **Verification:** `ci_scripts` and `ci_shape` contracts ran inside `mix ci` and passed; no workflow file changed.
- **Committed in:** `0746af92`

**Total deviations:** 1 auto-fixed. It adds no CI job and changes no workflow.

## Issues Encountered

- Four tests exceed their 60 s limit on this loaded machine. None is touched by this phase; logged in `deferred-items.md`.
- `hosts/operator/storybook/operator_book.ex` and `test/operator_browser_test.exs` were already unformatted and were not reformatted.

## Known Stubs

None.

## User Setup Required

None.

## Next Phase Readiness

The phase is complete once the PR's required checks are green on its exact head and it is squash-merged with the `Recorded-Output-Change:` trailer. This plan does not merge.

## Self-Check: PASSED
