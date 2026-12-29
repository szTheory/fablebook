---
phase: 34-coverage-ratchets-screen-states-and-avoided-words
plan: 02
subsystem: testing
tags: [exunit, story-dsl, state-classes, ratchet, waivers]

requires:
  - phase: 34-01
    provides: "`test/fablebook/testing_ratchets_test.exs` and the literal option handling in `generate_tests/2`"
provides:
  - "One generated test per Screen Story: loading, error, empty, declared state classes and phone width, or a reasoned Waiver"
  - "Story option `phone_waiver: %{reason: \"...\"}` and Catalog story key `phone_waiver`"
  - "Internal `Catalog.screen_report/1` and `Testing.check_screen/2`"
affects: [34-03]

actuals:
  tokens: 35136
  tasks: 2
  commits: 2
commits: 2
plan_head_before: 89e481ee9dd009a948c3f9f2cf698fd3276f8bc0
plan_head_after: 57d42c1ad6e1a0a063f9fe1d7cf6ab00417372d9

tech-stack:
  added: []
  patterns:
    - "A Story-level ratchet is one generated test, tagged with `story_id` and no `scenario_id`"

key-files:
  created: []
  modified:
    - lib/fablebook/story.ex
    - lib/fablebook/catalog.ex
    - lib/fablebook/testing.ex
    - test/fablebook/testing_ratchets_test.exs
    - test/fablebook/story_test.exs
    - test/fablebook/catalog_coverage_test.exs
    - hosts/operator/test/bundle_test.exs

key-decisions:
  - "`phone_waiver:` is accepted only on a `:screen` Story, so a Waiver can never sit where it exempts nothing"
  - "Every Screen Story gets the test, including one with no Scenarios, and `:policy` does not soften it"
  - "`check_screen/2` fails for a Book that does not build, a missing Story and a Story that is not a Screen"

patterns-established:
  - "Readers of generated cases use `tags[:scenario_id]`, because Screen tests carry no Scenario tag"

requirements-completed: []

coverage:
  - id: D1
    description: "A Screen Story lacking loading, error, empty or phone width fails its generated test, and reasoned Waivers pass it, including a Screen with no Scenarios"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "test/fablebook/testing_ratchets_test.exs#the Screen state ratchet"
        status: pass
    human_judgment: false
  - id: D2
    description: "A declared state class is required too, a list state covers each class, and failed does not stand in for error"
    requirement: "INT-20261222-02"
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#screen_report/1"
        status: pass
    human_judgment: false
  - id: D3
    description: "A Waiver for a state class or a width the Screen covers fails"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "test/fablebook/testing_ratchets_test.exs#a Waiver for something the Screen now covers fails"
        status: pass
    human_judgment: false
  - id: D4
    description: "`phone_waiver:` is a reasoned, Screen-only Story option checked at compile time"
    requirement: "INT-20261222-02"
    verification:
      - kind: unit
        ref: "test/fablebook/story_test.exs#an ill-formed or misplaced phone_waiver reports its declaration"
        status: pass
    human_judgment: false
  - id: D5
    description: "Stories of other tiers get no new test"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "test/fablebook/testing_ratchets_test.exs#only Screen Stories get a Screen test, sourced from the Story declaration"
        status: pass
    human_judgment: false
  - id: D6
    description: "The Story moduledoc and generate_tests doc describe what a Screen must show and both Waiver shapes"
    requirement: "INT-20261222-02"
    verification:
      - kind: other
        ref: "mix docs --warnings-as-errors"
        status: pass
    human_judgment: false

duration: 17min
completed: 2026-12-29
status: complete
---

# Phase 34 Plan 02: Screen state ratchet Summary

**A Screen Story that skips loading, error, empty, a declared state class or phone width now fails a generated test unless the Story records why.**

## Performance

- **Duration:** 17 min
- **Started:** 2026-12-29T19:12:22Z
- **Completed:** 2026-12-29T19:28:52Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments

- `generate_tests/2` registers `Screen {book_id}/{story_id}` for each Screen Story, with no new call.
- The failure names the Story, lists what is missing or stale, and says how to fix or waive it.
- `phone_waiver:` is validated at compile time and documented beside `waiver:`.

## Task Commits

1. **Task 1: A Screen with a gap fails a generated test, and waiving it passes** - `b41cf0ad` (feat)
2. **Task 2: Reject bad phone waivers, cover the report edges and document the option** - `57d42c1a` (feat)

## Verification

| Check | Result |
|-------|--------|
| Every library suite that reads the Catalog or a Story (18 files) | 228 passed |
| Operator `bundle`, `scenario_fixture`, `generic_bundle`, `operator_host`, `canon_copy`, `dispatch_board`, `driver_app` | 131 passed |
| `docs_drift`, `style_attr`, `banned_calls` contracts | 127 passed |
| `mix format --check-formatted`, `mix credo --strict`, compile-connected xref cycles, `mix docs --warnings-as-errors` | clean |
| Contract or planning tests in the branch diff | none |
| Full root `mix test`, browser lane, dialyzer | not run locally; hosted CI is the receipt |

`check_screen/2` over the five operator Screen Stories at this code: `dispatch_board`, `dispatcher_recovery`, `scenario_controls` and `scenario_empty_controls` fail with the gaps the research measured, and `driver_app` passes. 34-03 adds the Waivers. The operator suites stay green meanwhile because their generated cases are `register: false`.

## TDD Gate Compliance

Task 1: the new tests were seen failing before the library change, first as a compile error on the unknown option, then with the bare option added as 5 failures of 17. Task 2: the compile-diagnostic test was seen failing (43 of 44 passed). The report edge cases and the stale-Waiver case passed on first run, because Task 1 had already written the report. Test and implementation share each commit, as in 34-01.

## Decisions Made

See `key-decisions`. `phone_waiver:` and the default-on Screen test remain flagged for owner review in 34-CONTEXT.

## Deviations from Plan

No auto-fixed issues. Two differences from the plan text:

- An end-to-end stale-Waiver case was added to `testing_ratchets_test.exs`, outside Task 2's file list, because a report value alone does not show that the test fails (D-04).
- A computed or variable `phone_waiver` is rejected with the shape message, not "must use literal values": the Story option reader treats call syntax as a literal tuple. This predates the plan and is logged in `deferred-items.md`.

## Issues Encountered

None beyond the reader behaviour above.

## Known Stubs

None.

## User Setup Required

None.

## Next Phase Readiness

34-03 can add the D-10 Waivers and the registered operator run. The `scenario_empty_controls/primary` gap in `deferred-items.md` still applies to its Task 2.

## Self-Check: PASSED
