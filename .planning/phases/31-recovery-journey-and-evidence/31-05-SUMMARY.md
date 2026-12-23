---
phase: 31-recovery-journey-and-evidence
plan: 05
subsystem: evidence
tags: [e2e, playwright, operator-host, journey, owner-review, hosted-receipt, evid]

requires:
  - phase: 31-recovery-journey-and-evidence
    plan: 01
    provides: the five-step operator canon Journey and the fail-closed resolver
  - phase: 31-recovery-journey-and-evidence
    plan: 02
    provides: the Journeys listing, the /journeys/:journey_id detail route and the Logistify rename
  - phase: 31-recovery-journey-and-evidence
    plan: 03
    provides: the vanilla long-names canon Journey
  - phase: 31-recovery-journey-and-evidence
    plan: 04
    provides: the canon-only Journey and a restored green e2e leg

provides:
  - the operator e2e leg proving the overview chrome, Journeys listing, five-step detail, five frames, driver and board geometry, 320px fit, fonts and zero errors
  - a generalized frame wait that scrolls lazy frames into view with no timing crutch
  - the hosted exact-head e2e receipt with its measured duration
  - 31-UAT.md with the eight review routes, adversarial pass, canon-caught issues, assumed/proposal prompt and not-run ledger

affects: [31-verification, phase-32]

actuals:
  tokens: 5790
  tasks: 3
  commits: 2
  plan_head_before: 29aa768b110422c8846056210f9c977124e3a9da
  plan_head_after: af1ce73adf34a4cd4ca77deaafbf49e5db15360a

tech-stack:
  added: []
  patterns:
    - "Generalized frame wait: scrollIntoView each lazy iframe inside wait_for_function before reading its contentDocument"
    - "Per-frame font assertion matched to the families the frame's screen actually declares"

key-files:
  created:
    - .planning/phases/31-recovery-journey-and-evidence/31-UAT.md
  modified:
    - hosts/operator/test/operator_browser_test.exs

key-decisions:
  - "The chrome proof moved to ?view=overview and asserts the Book title Logistify, matching the UI-SPEC Browser Proof Contract instead of the old foundations route."
  - "The fonts check asserts Archivo and document.fonts.ready in every frame and Red Hat Mono only on the board frames, because the driver screens declare Archivo only."
  - "Tasks 2 and 3 share 31-UAT.md, so the hosted receipt and the owner review record landed in one docs commit rather than two partial file states."
  - "The owner visual review and the nine assumed/proposal confirmations are recorded as not-run, never as pass."

patterns-established:
  - "A lazy iframe proof scrolls the frame into view inside the wait primitive rather than sleeping."

requirements-completed: [EVID-01]

coverage:
  - id: D1
    description: "The operator e2e leg proves the overview chrome, Journeys listing, five-step detail, five frames, driver and board geometry, 320px fit, fonts ready and zero console/page errors."
    requirement: EVID-01
    verification:
      - kind: e2e
        ref: "bin/verify_e2e (vanilla 11 passed, operator 13 passed)"
        status: pass
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#the Journeys listing renders the canon Journey card"
        status: pass
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#the Journey detail renders five steps with their actions and a terminal step"
        status: pass
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#every Journey frame loads its Canvas after scrolling into view"
        status: pass
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#the driver next stop screen keeps its geometry inside the canvas iframe"
        status: pass
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#the Journey detail keeps its headings and action labels inside the page at 320 by 800"
        status: pass
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#fonts are ready in the parent and every Journey frame"
        status: pass
    human_judgment: false
  - id: D2
    description: "The hosted ci run is green at the exact head and the e2e job URL and duration are recorded with a comparison to prior runs."
    requirement: EVID-01
    verification:
      - kind: e2e
        ref: "gh run view 51216671282 (ci success at fcb2d9f; e2e 165s)"
        status: pass
      - kind: other
        ref: "gh pr checks 194 --watch --fail-fast (exit 0)"
        status: pass
    human_judgment: false
  - id: D3
    description: "31-UAT.md records the eight named routes and viewports, the five adversarial answers, the canon-caught issues table, the assumed/proposal prompt, the not-run ledger and the no-baseline statement."
    requirement: EVID-02
    verification:
      - kind: other
        ref: "the eight named routes are present; no screenshot is staged; no not-run row is recorded as pass"
        status: pass
      - kind: other
        ref: "31-UAT.md owner_review: not-run"
        status: pass
    human_judgment: true

duration: 28min
completed: 2026-12-23
status: complete
---

# Phase 31 Plan 05: Operator browser proof and owner review evidence Summary

**The operator `e2e` leg now proves the whole showcase, the hosted run is green at the exact head, and the owner review record is ready with its review left honestly pending**

## Performance

- **Duration:** 28 min
- **Started:** 2026-12-22T20:00Z
- **Completed:** 2026-12-23T01:27Z
- **Tasks:** 3
- **Files modified:** 2 (one test file, one planning record)

## Accomplishments

- Generalized the canvas wait into `wait_for_frame/3`: it resolves the frame by selector, calls `scrollIntoView()` inside `wait_for_function`, then waits for the frame's `contentDocument.querySelector(selector)`. `wait_for_canvas/2` remains the `iframe#book-canvas` wrapper. No sleep or fixed timeout.
- Added browser proofs for the overview chrome, the Journeys listing, the five-step detail, the five step frames loading after scroll, the driver next-stop and failed-reason geometry, the 320px fit, and fonts ready in the parent and every frame. The board geometry and zero-error coverage stay.
- Ran the local gates green: `bin/pre_push` (68), `mix ci` (1500), `bin/verify_operator_host` (136), `bin/verify_vanilla_host` (55), `bin/verify_e2e` (vanilla 11, operator 13).
- Pushed the phase branch and opened PR #194; the hosted `ci` run 51216671282 is green at `fcb2d9f` with `e2e` at 165 s.
- Wrote `31-UAT.md` with the eight review routes and viewports, the five-question adversarial pass, the canon-caught issues table, the nine-entry `assumed`/`proposal` confirmation prompt, the not-run ledger and the no-baseline statement. Captured 15 local review screenshots outside git.

## Task Commits

Each task was committed atomically:

1. **Task 1: Extend the operator browser leg** - `fcb2d9f` (test)
2. **Tasks 2-3: Hosted receipt and owner review record** - `af1ce73` (docs)

**Plan metadata:** see the final docs commit.

## Files Created/Modified

- `hosts/operator/test/operator_browser_test.exs` - the generalized frame wait and the listing, detail, frames, driver, 320, fonts and zero-error proofs
- `.planning/phases/31-recovery-journey-and-evidence/31-UAT.md` - the hosted exact-head receipt and the owner review record

## Decisions Made

- Moved the chrome proof to `?view=overview` and asserted the Book title `Logistify`, so it matches the UI-SPEC Browser Proof Contract; the Foundations route is still covered by the Foundations tests.
- Asserted Archivo and `document.fonts.ready` in every frame, and Red Hat Mono only on the board frames, because the driver screens declare Archivo only.
- Committed Tasks 2 and 3 together: they are one artifact (`31-UAT.md`), and splitting a single file into two partial commits would not have been atomic.
- Left the owner review and the nine confirmations as `not-run`; the record prepares the artifacts but does not perform the owner's judgment.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The plan's per-frame font truth required Red Hat Mono in the driver frames**
- **Found during:** Task 1 (`bin/verify_e2e`)
- **Issue:** The plan truth says `document.fonts.check` passes for "Archivo and Red Hat Mono in the frames", but the driver screens (`stop_screen.ex`, `failed_reason.ex`) declare Archivo only, so `document.fonts.check('13px "Red Hat Mono"')` is false in steps 1-2. The board frames do load Red Hat Mono.
- **Fix:** Asserted `fonts.ready` and Archivo in all five frames, and Red Hat Mono on the three board frames that declare it. The gate is not lowered: every frame is still checked for readiness and its own declared family.
- **Files modified:** `hosts/operator/test/operator_browser_test.exs`
- **Commit:** `fcb2d9f`

## Issues Encountered

- The vanilla browser run logs one pre-existing CSP console message during the full `e2e` run. It comes from the untouched `canvas_browser_*` files, fails no test, and does not reproduce when the operator browser file runs alone; recorded as observed, not as a regression (same as 31-04).
- The hosted `e2e` duration varies with container-cache warmth: 165 s here, 154 s on the prior warm main run, 783 s on the prior cold run. The +11 s over the warm baseline is the intended extra coverage; no safe reduction is identified.

## Owner Review Status

- **EVID-02 is prepared, not performed.** The owner visual review of the eight routes and the confirmation of the nine `assumed`/`proposal` canon entries are recorded as `not-run` in `31-UAT.md`. The record is the hand-off; the owner's decision is recorded in the canon entry status or an intent source, never invented in the UI.
- **EVID-01 is complete:** the hosted exact-head `ci` run is green and the `e2e` job URL and duration are recorded.

## Known Stubs

None.

## Verification

- `bin/pre_push` green (68 tests; canon 19/19).
- `mix ci` green (1500 passed, 34 properties, 10 excluded).
- `bin/verify_operator_host` green (136 passed).
- `bin/verify_vanilla_host` green (55 passed, 11 excluded).
- `bin/verify_e2e` green (vanilla 11, operator 13).
- `! git grep -n -e 'Process\.sleep' -e 'setTimeout' -e 'async: true' -e 'bypass_csp' -- hosts/operator/test/operator_browser_test.exs` matches nothing.
- Hosted `gh pr checks 194 --watch --fail-fast` exit 0; run 51216671282 success at `fcb2d9f`.
- `wc -l .github/workflows/ci.yml` is 240.
- The eight named routes are in `31-UAT.md`; no screenshot is staged or tracked; no not-run row is recorded as pass.
- `git diff` from the plan base touches no `test/contract/**` or `test/planning/**` path.

## Self-Check: PASSED

- Verified `hosts/operator/test/operator_browser_test.exs` and `31-UAT.md` exist.
- Verified commits `fcb2d9f` and `af1ce73` are ancestors of HEAD.
