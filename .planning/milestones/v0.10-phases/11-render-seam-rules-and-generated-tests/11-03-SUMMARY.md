---
phase: 11-render-seam-rules-and-generated-tests
plan: "03"
subsystem: testing
tags: [elixir, phoenix, liveview, exunit, generated-tests]

# Dependency graph
requires:
  - phase: 11-render-seam-rules-and-generated-tests
    provides: "Compiled Scenario rendering and evidence-aware rules from Plans 11-01 and 11-02"
provides:
  - "One discovered, identity-stable ExUnit case per compiled Scenario"
  - "A test-only isolated LiveView mount helper and independent host fixture for both authored render forms"
  - "Recurring core and floor CI coverage for the generated Scenario fixture"
affects: [11-04-local-manifest, 11-05-delivery-integration]

# Actuals (#2632)
actuals:
  tokens: 8337
  tasks: 3
  commits: 3

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Generate real ExUnit cases from sorted compiled Catalog identities and retain relative source metadata."
    - "Mount compiled Scenario selections through live_isolated/3 with a private, exact-ID session and a test-only endpoint."
    - "Run focused adopter fixtures through the existing pinned host lanes."

key-files:
  created:
    - lib/fablebook/testing.ex
    - lib/fablebook/testing/scenario_live.ex
    - test/fablebook/testing_test.exs
    - hosts/operator/test/scenario_fixture_test.exs
  modified:
    - lib/fablebook/rules.ex
    - .github/workflows/ci.yml

key-decisions:
  - "Only trusted compiled Book modules and exact binary Story/Scenario IDs enter the private test session; request data is never converted to atoms."
  - "Keep the detached mount helper as a call-site macro so the host's pinned live_isolated/3 client and raw Phoenix results remain authoritative."
  - "Use a private Mix home for the floor fixture run so its rebar3 bootstrap does not modify shared caches."

patterns-established:
  - "Generated test names and tags carry full Book/Story/Scenario identity plus project-relative source provenance."
  - "A failed or missing rule selection produces explicit nonpassing evidence instead of an empty generated suite."

requirements-completed: [TEST-01, TEST-02, RULE-01]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "Each resolved authored Scenario registers one named, sorted ExUnit case with stable identity and relative source provenance; rule failures retain their earliest boundary."
    requirement: TEST-01
    verification:
      - kind: unit
        ref: "bin/lane core test test/fablebook/testing_test.exs test/fablebook/rules_test.exs test/fablebook/catalog_test.exs test/fablebook/story_test.exs --max-cases 1 --warnings-as-errors (37 passed)"
        status: pass
      - kind: unit
        ref: "bin/lane floor test test/fablebook/testing_test.exs --warnings-as-errors (7 passed)"
        status: pass
      - kind: unit
        ref: "gsd_run check tdd-red-evidence .gsd/tdd-evidence/11-03/scenario-cases-red.json, scenario-check-red.json, generate-tests-red.json, scenario-boundaries-red.json, mount-scenario-red.json (all RED_EVIDENCE_OK)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Both authored Scenario forms mount on an independent endpoint through the pinned host LiveView test client, with exact selection, isolation, forged-ID rejection, and unchanged redirect results."
    requirement: TEST-02
    verification:
      - kind: integration
        ref: "cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/catalog_ui_test.exs test/catalog_reload_test.exs test/scenario_fixture_test.exs --warnings-as-errors (23 passed)"
        status: pass
      - kind: integration
        ref: "cd hosts/operator && env ASDF_ELIXIR_VERSION=1.18.5-otp-27 ASDF_ERLANG_VERSION=27.3.4.9 FABLEBOOK_FLOOR=1 MIX_ENV=test asdf exec mix test test/catalog_ui_test.exs test/catalog_reload_test.exs test/scenario_fixture_test.exs --warnings-as-errors (23 passed)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The independent fixture and generated cases run in the two existing required operator CI lanes without changing their pins or job structure."
    requirement: RULE-01
    verification:
      - kind: other
        ref: "git diff --check origin/main -- .github/workflows/ci.yml; exact selector count confirmed two host-lane commands include scenario_fixture_test.exs"
        status: pass
    human_judgment: false

# Metrics
duration: 33min
completed: 2026-12-03
status: complete
---

# Phase 11 Plan 03: Generated Scenario Tests Summary

**Compiled Scenarios now produce named ExUnit cases and mount through an independent LiveView fixture on both pinned host lanes.**

## Performance

- **Duration:** 33 min
- **Started:** 2026-12-03T16:59:00-05:00
- **Completed:** 2026-12-03T17:32:00-05:00
- **Tasks:** 3
- **Files modified:** 6

## Accomplishments

- Added `Fablebook.Testing.scenario_cases/2`, `check_scenario/2`, and `generate_tests/1,2`. Generated cases have stable full identities and relative source tags; an empty generated suite raises during compilation.
- Added `mount_scenario/2` and `Fablebook.Testing.ScenarioLive`, using the shared renderer and exact compiled IDs. A standalone host fixture proves both attrs/slots and HEEx forms, separate-connection isolation, forged-ID rejection, zero Waivers for valid evidence, and parity with Phoenix's raw redirect result.
- Added the fixture test file to the existing core and floor operator CI commands without changing their job structure, toolchain pins, or flags.
- Corrected unknown-slot findings to report `unknown_slot` rather than the attribute rule.

## Task Commits

1. **Task 1: Register one named ExUnit case per compiled Scenario** - `8e7d20d` (feature)
2. **Task 2: Mount both authored Scenario forms through an independent endpoint** - `c55e626` (feature)
3. **Task 3: Include the focused new host tests in the existing required jobs** - `a0f1558` (CI)

**Plan metadata:** recorded in the subsequent progress-state commit.

## Files Created/Modified

- `lib/fablebook/testing.ex` - Generated cases, descriptors, rule checks, and the isolated mount macro.
- `lib/fablebook/testing/scenario_live.ex` - Test-only LiveView for exact compiled Scenario selections.
- `test/fablebook/testing_test.exs` - Generated identity, provenance, and rule-boundary checks.
- `hosts/operator/test/scenario_fixture_test.exs` - Independent endpoint, component, Book/Story fixture, generated cases, and mount checks.
- `lib/fablebook/rules.ex` - Correct unknown-slot rule identity.
- `.github/workflows/ci.yml` - Adds the fixture to both existing operator lanes.

## Decisions Made

- The private session carries only the compiled Book module and exact binary IDs. Scenario resolution rechecks those IDs against the compiled Book.
- The mount helper expands at the test call site to use the host's pinned Phoenix client and returns the raw Phoenix result unchanged.
- The floor test's private Mix home was bootstrapped with Hex/rebar3; shared project caches were left intact.

## Deviations from Plan

One planned-boundary defect was corrected: unknown slots initially shared the invalid-attribute error identity. The regression test exposed it; the evaluator now emits `unknown_slot` and the focused rule suite passes. No scope was added.

## Issues Encountered

- The first full floor host run stalled because the disposable task Mix home lacked rebar3 and the compiler subprocess waited on its prompt. After installing rebar3 into that private home, the complete combined floor selector passed. No task-owned test process remained after the failed attempts.
- Final hosted CI receipts remain a ship gate and are not claimed here.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 11-03 is ready for Plan 11-04. Generated tests, rule evidence, and the independent fixture are available to the local Manifest work; both pinned host selectors pass locally.

## Self-Check: PASSED

- All three task commits are present on this branch, and all six created/modified implementation artifacts are present.
- The plan's acceptance criteria are exercised by the generated-case unit checks and the two pinned host fixture runs; both generated authored forms mount and preserve exact selection, failure, and redirect behavior.
- Plan verification commands passed, including both existing host selectors with the fixture, the focused core and floor test suites, format checks, and workflow selector/diff checks.
- Summary structure and coverage classify as valid; all three deliverables have passing automated evidence.

---
*Phase: 11-render-seam-rules-and-generated-tests*
*Completed: 2026-12-03*
