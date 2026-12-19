---
phase: 24-canvas-browser-proofs-and-e2e-lane
plan: 04
subsystem: testing
tags: [phoenix-liveview, playwright, browser-containment, cross-document, mutation-observer]

# Dependency graph
requires:
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 01
    provides: host-only Playwright harness gated on FABLEBOOK_E2E, browser smoke, ready hook
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 02
    provides: nonce CSP, default browser_proofs Scenario with counter and mutation target
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 03
    provides: navigation interception, signed-ready wait pattern, signed-topic event log
provides:
  - FIDEL-04 browser proof that a failing panel and a mutation stay in their own canvas documents
  - sibling-page and failing-page proofs across separate documents in one browser context
  - row 8 one-reload observation of the iframe#book-canvas src
affects: [24-05]

actuals:
  tokens: 3738
  tasks: 2
  commits: 3
  plan_head_before: 3294c13139b4e15a27634da8d1c2e28aecfae209
  plan_head_after: 9c00cf78725fe6c011378ac303c1483a16ce35f8

tech-stack:
  added: []
  patterns:
    - "Second page via BrowserContext.new_page/2 in the same context; navigate its main frame with Frame.goto/2"
    - "Cross-document absence checks read document.querySelectorAll from the parent main frame"
    - "Context-level MutationObserver on iframe#book-canvas[src] records distinct src values only"

key-files:
  created:
    - hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs
  modified: []

key-decisions:
  - "Browser modules tag `browser: :chromium`, not a bare `:browser`, following the Phase 24 harness decision."
  - "The sibling and failing canvases are real second pages in the same context, each navigated at a direct canvas URL."
  - "The reload observation waits on the signed ready message and a second product signal (socket connected + rendered text), never a fixed timeout."

requirements-completed: [FIDEL-04]

coverage:
  - id: D1
    description: "FIDEL-04: the failing Scenario's render_failed panel and the browser_proofs counter/host-styled mutation stay in their own canvas documents; the UI catalog parent and a sibling canvas stay live."
    requirement: "FIDEL-04"
    verification:
      - kind: e2e
        ref: "hosts/vanilla FABLEBOOK_E2E=1 PORT=4017 mix test test/vanilla_web/canvas_browser_containment_test.exs --only browser (1 passed, 3 consecutive runs)"
        status: pass
      - kind: e2e
        ref: "hosts/vanilla FABLEBOOK_E2E=1 PORT=4017 mix test --only browser (6 passed)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Row 8: the iframe#book-canvas src changes at most once after the initial render and does not grow on the second product-signal read."
    requirement: null
    verification:
      - kind: e2e
        ref: "hosts/vanilla FABLEBOOK_E2E=1 PORT=4017 mix test test/vanilla_web/canvas_browser_reload_test.exs --only browser (1 passed, 3 consecutive runs)"
        status: pass
    human_judgment: false

# Metrics
duration: 4min
completed: 2026-12-19
status: complete
---

# Phase 24 Plan 04: Canvas browser containment and reload Summary

**Real-browser FIDEL-04 containment proof (failing panel, mutating canvas and a live sibling in separate documents) and the row 8 one-reload observation of the canvas iframe src.**

## Performance

- **Duration:** 4 min
- **Started:** 2026-12-19T22:55:02Z
- **Completed:** 2026-12-19T22:59:03Z
- **Tasks:** 2
- **Files modified:** 2 (both created)

## Accomplishments

- Added `canvas_browser_containment_test.exs`: the `browser_proofs` Scenario's `#canvas-probe`, `[data-counter]` and `[data-mutation-target]` are asserted inside its own canvas document, the parent UI catalog contains none of them, the host `text-lg`/`font-semibold` computed styles are 18px/600, a `bump` click raises the counter to `count 1` without leaking to the parent, and the workbench LiveSocket stays connected.
- Opened a sibling canvas (`ok_control`) and a failing canvas (`raises`) as real second pages in the same browser context. The sibling shows `probe ok` and a connected LiveSocket; the failing page shows `[data-canvas-error][data-error-type="render_failed"]` in its own document. The failing page has no counter; the sibling has no error panel; the parent UI catalog has no error panel and still shows `browser_proofs`.
- Added `canvas_browser_reload_test.exs`: a context-level `MutationObserver` records distinct `iframe#book-canvas` `src` values into `window.__fablebookCanvasSrc`; the test asserts at most two values, that the last value's path is a canvas path, that the canvas rendered, and that the array does not grow on the second product-signal read.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end containment — failing panel, mutating canvas and a live sibling** - `be07ddc` (test)
2. **Task 2: Row 8 — one-reload observation of the canvas iframe src** - `15a9cf6` (test)
3. **Task 1 formatting** - `9c00cf7` (style)

**Plan metadata:** committed with the planning update after this SUMMARY.

## Files Created/Modified

- `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs` — FIDEL-04 browser proof
- `hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs` — row 8 one-reload observation

## Decisions Made

- **Tag form:** `@moduletag browser: :chromium`, following the Phase 24 harness decision; a bare `:browser` is rejected by the pinned runner as an engine value.
- **Sibling and failing pages:** real second pages created with `PlaywrightEx.BrowserContext.new_page/2` in the same context and navigated with `PlaywrightEx.Frame.goto/2` to direct canvas URLs, so they are separate documents that stay live while the UI catalog is exercised.
- **Reload second signal:** the second read waits on `liveSocket.isConnected()` plus a rendered `#canvas-screen`, not a fixed timeout.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The reload observer shadowed its `record` helper**
- **Found during:** Task 2 (writing the init script)
- **Issue:** the `MutationObserver` callback parameter was named `record`, shadowing the `record` function, so the observer could not record anything.
- **Fix:** renamed the loop variable to `mutation`.
- **Files modified:** `hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs`
- **Verification:** reload test passed 3 consecutive runs.
- **Committed in:** `15a9cf6`

**2. [Rule 1 - Bug] Formatter split one long assertion**
- **Found during:** the pre-summary format check
- **Issue:** `mix format --check-formatted` flagged one assertion line in the containment test.
- **Fix:** ran `mix format`.
- **Files modified:** `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs`
- **Verification:** `mix format --check-formatted` exits 0.
- **Committed in:** `9c00cf7`

---

**Total deviations:** 2 auto-fixed (2 test-code issues)
**Impact on plan:** No scope change; the plan's acceptance criteria hold.

## Issues Encountered

- The UI catalog still logs the pre-existing `unknown hook found for "FablebookCopyScenario"` console error, unrelated to this plan.
- The fidelity test's CSP positive control logs the expected blocked inline-script violation; that log is the proof the listener observes enforcement.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- FIDEL-04 has a local browser proof. The hosted `e2e` receipt and the exact-head critical-path measurement remain Plan 5's ledger and the PR; FIDEL-04's hosted evidence is therefore still pending.
- The row 8 observation is recorded locally; Plan 5's `24-VERIFICATION.md` should cite the code-head hosted run link.

---
*Phase: 24-canvas-browser-proofs-and-e2e-lane*
*Completed: 2026-12-19*

## Self-Check: PASSED
