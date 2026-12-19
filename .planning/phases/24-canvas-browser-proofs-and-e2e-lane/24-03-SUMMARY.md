---
phase: 24-canvas-browser-proofs-and-e2e-lane
plan: 03
subsystem: testing
tags: [phoenix-liveview, playwright, navigation-interception, signed-topic, browser-proofs]

# Dependency graph
requires:
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 01
    provides: host-only Playwright harness gated on FABLEBOOK_E2E, copied readiness hook, browser smoke
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 02
    provides: nonce CSP, default browser_proofs Scenario with link, form and probe, FIDEL-03 proof
provides:
  - capture-phase navigation interception in the FablebookCanvas hook (click and submit)
  - fablebook_navigate server clause that records a bounded path via CanvasLog.navigation/2
  - FIDEL-05 browser proof that a link click and a form submit are absorbed and logged
  - FIDEL-06 browser proof of the real hook ready postMessage and an independent canvas event in the signed-topic log
affects: [24-04, 24-05]

actuals:
  tokens: 3015
  tasks: 2
  commits: 5
  plan_head_before: f4966312034007375683d1f1f4b934295fec316a
  plan_head_after: caff71aeefb0fa3f365058d7610dadd9b91f074f

tech-stack:
  added: []
  patterns:
    - "Capture-phase click/submit listener on the hook element, attached before ready and removed on destroy"
    - "Exclusion set: phx-*, data-phx-link, download, non-_self target, modifier keys, non-http(s), cross-origin"
    - "fablebook_navigate clause placed before the canvas catch-all so the path is logged, not the event name"
    - "Browser tests wait for the signed canvas document ready (source URL carries fbt), not the first ready"

key-files:
  created:
    - hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs
  modified:
    - hosts/vanilla/assets/js/app.js
    - lib/fablebook/book_live.ex
    - hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs

key-decisions:
  - "The canvas iframe loads twice (unsigned dead render, then token-signed on connect), so browser tests wait for the signed document's own ready message before clicking."
  - "Navigation interception logs only url.pathname; the server never navigates, keeping the iframe on its URL."
  - "The FIDEL-06 event proof uses a plain phx-click absorbed by the canvas catch-all, independent of navigation interception."

patterns-established:
  - "Signed-document readiness: require both iframe.contentDocument.location fbt= and a ready message whose source URL carries fbt="

requirements-completed: [FIDEL-05, FIDEL-06]

coverage:
  - id: D1
    description: "A same-origin link click and a form submit inside the Canvas are absorbed; the iframe src is unchanged and the signed-topic log records the two paths"
    requirement: "FIDEL-05"
    verification:
      - kind: e2e
        ref: "hosts/vanilla FABLEBOOK_E2E=1 PORT=4017 mix test test/vanilla_web/canvas_browser_navigation_test.exs --only browser (1 passed, 3 consecutive runs)"
        status: pass
      - kind: integration
        ref: "hosts/vanilla mix test test/vanilla_web/canvas_events_test.exs (13 passed); full host suite 46 passed, 4 excluded"
        status: pass
    human_judgment: false
  - id: D2
    description: "The real fablebook:canvas ready postMessage names browser_proofs, and a plain phx-click reaches the signed-topic log as Event recorded: canvas_probe, with FIDEL-03 still passing"
    requirement: "FIDEL-06"
    verification:
      - kind: e2e
        ref: "hosts/vanilla FABLEBOOK_E2E=1 PORT=4017 mix test test/vanilla_web/canvas_browser_fidelity_test.exs --only browser (2 passed); full browser lane 4 passed"
        status: pass
      - kind: unit
        ref: "root mix test test/fablebook/ (654 passed, 32 properties)"
        status: pass
    human_judgment: false

# Metrics
duration: 30min
completed: 2026-12-19
status: complete
---

# Phase 24 Plan 03: Canvas navigation interception and FIDEL-06 proofs Summary

**The FablebookCanvas hook absorbs same-origin link clicks and form submits and records "Would navigate to /x" on the signed topic, with browser proofs of the real ready postMessage and an independent canvas event reaching the log.**

## Performance

- **Duration:** 30 min
- **Started:** 2026-12-19T22:19:00Z
- **Completed:** 2026-12-19T22:48:53Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments

- Added a capture-phase `click`/`submit` listener to the `FablebookCanvas` hook, attached before `ready` is announced and removed in `destroyed/0` so a re-created `#canvas-screen` does not leak a second listener.
- The listener excludes `phx-click`, `phx-submit`, `data-phx-link`, `download`, non-`_self` targets, modifier-key clicks, non-http(s) schemes and cross-origin URLs; accepted targets call `preventDefault()` and push `fablebook_navigate` with the path only.
- Added the `fablebook_navigate` `handle_event/3` clause immediately before the canvas catch-all, guarded by `is_binary(path)`, calling the existing `CanvasLog.navigation/2` (no new logging code).
- Created `canvas_browser_navigation_test.exs` proving both targets are absorbed, the iframe `src` is unchanged and `#workbench-event-log` records both paths.
- Extended `canvas_browser_fidelity_test.exs` with the FIDEL-06 proof: the recorded `fablebook:canvas` ready message names `browser_proofs`, and clicking `#canvas-probe` reaches the log as `Event recorded: canvas_probe`.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end navigation interception - hook listener, server clause, signed-topic log** - `a5358b9` (feat)
2. **Task 2: FIDEL-06 - real hook ready message and an independent canvas event on the signed topic** - `3f31fa5` (test)
3. **Task 1 hardening: assert the canvas URL path across the token bucket** - `caff71a` (fix)

The measured range `plan_head_before..plan_head_after` (5 commits) also contains two planning-metadata commits (`aad4d96` SUMMARY/state/roadmap/requirements, `ec3ba43` state projection).

**Plan metadata:** committed with the planning update after this SUMMARY.

## Files Created/Modified

- `hosts/vanilla/assets/js/app.js` - capture-phase click/submit interception on the hook element
- `lib/fablebook/book_live.ex` - `fablebook_navigate` clause before the canvas catch-all
- `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs` - FIDEL-05 browser proof
- `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs` - FIDEL-06 assertions and signed-ready helper

## Decisions Made

- **Signed-document readiness:** the workbench first renders the canvas iframe without a token, then re-signs the src on connect, so the canvas document reloads once. The first `ready` message comes from the unsigned document; clicking then races the reload. Tests wait for the ready message whose source URL carries `fbt=` (and that the current `contentDocument` URL carries `fbt=`) before interacting.
- **Path only:** interception pushes `url.pathname`, never the full URL, query or hash; the server never navigates, so the iframe keeps its URL and only a bounded intent is logged.
- **Independent event proof:** the FIDEL-06 event uses a plain `phx-click` absorbed by the canvas catch-all, so it does not depend on navigation interception.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Browser click raced the canvas token reload**
- **Found during:** Task 1 (navigation test) and Task 2 (fidelity FIDEL-06)
- **Issue:** The plan said to wait for the ready message, but the canvas iframe loads twice (unsigned dead render, then token-signed on connect). The first `ready` came from the unsigned document, which has no signed topic, so a click there pushed `fablebook_navigate` with no broadcast and the log never updated. Playwright's click also landed on a document that was being replaced.
- **Fix:** Wait for the signed document's own ready: require `iframe.contentDocument.location.search` to include `fbt=` and a `fablebook:canvas` ready message whose source URL carries `fbt=`. Applied to both the navigation and fidelity tests.
- **Files modified:** `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs`, `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs`
- **Verification:** navigation test passed 3 consecutive runs; fidelity tests passed 3 runs; full browser lane 4 passed.
- **Committed in:** `a5358b9`, `3f31fa5`

**2. [Rule 1 - Bug] Full-src comparison could flake across the token bucket**
- **Found during:** Task 1 (navigation test)
- **Issue:** The plan said to assert the iframe `src` is unchanged. The `fbt` token is signed with a 60-second bucket, and the workbench re-mints it on every event re-render, so comparing the full `src` across a minute boundary could fail even though the canvas never navigated.
- **Fix:** compare the canvas document's URL pathname (the stable identity) before and after each click; this is the honest "keeps its URL" proof and is immune to the bucket boundary.
- **Files modified:** `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs`
- **Verification:** navigation test passed 3 consecutive runs.
- **Committed in:** `caff71a`

---

**Total deviations:** 2 auto-fixed (2 test-correctness bugs)
**Impact on plan:** No scope change. The product behavior matches the plan; both fixes harden the browser tests against the canvas token-reload timing.

## Issues Encountered

- The UI catalog still logs the pre-existing `unknown hook found for "FablebookCopyScenario"` console error, unrelated to this plan. The FIDEL-03 positive control logs the expected `script-src` CSP violation. Neither fails a test.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The navigation interception, the `fablebook_navigate` clause and the FIDEL-05/FIDEL-06 browser proofs are ready for Plan 4 (containment and isolation) and Plan 5 (ledger and hosted receipt).
- The hosted `e2e` receipt for FIDEL-05 and FIDEL-06 remains Plan 5's ledger and the PR; only local browser proofs are recorded here.

---

*Phase: 24-canvas-browser-proofs-and-e2e-lane*
*Completed: 2026-12-19*

## Self-Check: PASSED
