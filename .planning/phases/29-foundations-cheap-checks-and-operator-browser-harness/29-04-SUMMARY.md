---
phase: 29-foundations-cheap-checks-and-operator-browser-harness
plan: 04
subsystem: testing
tags: [e2e, playwright, browser, operator-host, foundations, ci-performance]

# Dependency graph
requires:
  - phase: 29-foundations-cheap-checks-and-operator-browser-harness
    provides: the ?view=foundations route, the Foundations component and the operator board canon from 29-01
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    provides: the single digest-pinned e2e job and the vanilla Playwright leg
provides:
  - phoenix_test_playwright 0.19.0 as a test-only operator-host dependency with both locks regenerated
  - OperatorHost.E2e.JsLogger and the browser-tagged operator test
  - the bin/verify_e2e operator dev-server leg
  - the recorded local e2e duration with the hosted exact-head receipt marked not-run
affects: [29-verification, phase-30, phase-31]

actuals:
  tokens: 7212
  tasks: 3
  commits: 3

tech-stack:
  added:
    - phoenix_test_playwright 0.19.0 (operator host, test-only)
    - playwright_ex 0.16.0 and phoenix_test 0.14.0 (resolved test-only)
  patterns:
    - a separate MIX_ENV=dev server process with a readiness poll and exact-PID teardown
    - browser console and page errors collected through a test-only Agent before the first navigation
    - computed-style geometry read from the same-origin canvas iframe's document
    - per-test browser_context_opts for viewport sweeps

key-files:
  created:
    - hosts/operator/test/operator_browser_test.exs
    - hosts/operator/test/support/e2e_js_logger.ex
  modified:
    - hosts/operator/mix.exs
    - hosts/operator/mix.lock
    - hosts/operator/mix.floor.lock
    - hosts/operator/config/test.exs
    - hosts/operator/test/test_helper.exs
    - bin/verify_e2e
    - assets/css/fablebook.css
    - priv/static/fablebook.css
    - .planning/CI-PERFORMANCE.md

key-decisions:
  - "The operator host keeps server: false in test; bin/verify_e2e starts a separate MIX_ENV=dev server and targets it through FABLEBOOK_OPERATOR_E2E_URL (ADR 0027 unchanged)."
  - "Playwright stays in hosts/vanilla/assets; the operator host declares the dependency test-only and adds no Node toolchain."
  - "The operator browser test asserts computed geometry, document.fonts.ready, the canon families inside the iframe, and zero console or page errors; no screenshot baseline is recorded."
  - "The hosted e2e receipt is not-run in this plan; the local 29.11 s run is recorded and no hosted improvement is claimed."

patterns-established:
  - "Operator e2e leg: vanilla leg, operator deps check, dev server with readiness poll, browser tests, exact-PID teardown and a port-free check"
  - "Foundations grid track is minmax(0, 1fr) so sections shrink and only the table wrappers scroll at 320px"

requirements-completed: []

coverage:
  - id: D1
    description: "bin/verify_e2e runs the vanilla leg and then starts a separate MIX_ENV=dev operator server, waits for readiness, runs the browser-tagged tests against its URL, kills the exact PID and confirms the port is free."
    requirement: LOGCANON-05
    verification:
      - kind: e2e
        ref: "bin/verify_e2e"
        status: pass
    human_judgment: false
  - id: D2
    description: "The catalog chrome and the shipped stylesheet are applied on a fresh full page load: sticky white sidebar with a 1px #D9D6CE right border, 32/32/48px main padding, white main background, and the shipped stylesheet present."
    verification:
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#the chrome and shipped stylesheet are applied on a fresh full page load"
        status: pass
    human_judgment: false
  - id: D3
    description: "Foundations renders the seven sections in order with 34 swatches, 6 type specimens, 7 role rows, 12 glossary rows, 2 personas, 2 jobs, 8 contrast rows, 24 difference rows, the proposal note, the proposal badges, the shipment avoid list and the provenance commit."
    verification:
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#Foundations renders every canon section with its counts and statuses"
        status: pass
    human_judgment: false
  - id: D4
    description: "Foundations has no horizontal page overflow at 1280x720 and at 320x800."
    verification:
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#Foundations has no page overflow at 1280 by 720"
        status: pass
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#Foundations has no page overflow at 320 by 800"
        status: pass
    human_judgment: false
  - id: D5
    description: "The parent document's document.fonts.ready resolves, and inside the canvas iframe document.fonts.ready resolves and the Archivo and Red Hat Mono families are loaded."
    verification:
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#fonts are ready and the canon families load inside the canvas"
        status: pass
    human_judgment: false
  - id: D6
    description: "Inside the canvas iframe the board top bar is 44px, the rail 156px, a data row 32px with 13px text, the board and document do not overflow, and no console or page error is recorded."
    verification:
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#the operator board keeps its geometry inside the canvas iframe"
        status: pass
    human_judgment: false
  - id: D7
    description: ".planning/CI-PERFORMANCE.md records the local bin/verify_e2e duration and marks every hosted e2e field not-run with the exact-head run as follow-up owner."
    verification:
      - kind: automated
        ref: "the plan's CI performance field-label verify"
        status: pass
    human_judgment: false

duration: 15min
completed: 2026-12-22
status: complete
plan_head_before: c24baae67004d990f3854992fd977f2ce3c2800d
plan_head_after: 29d2bf083705467fa82da951b370127e4e32ae88
commits: 3
---

# Phase 29 Plan 04: Operator Browser Harness Summary

The operator host now has a real browser receipt in the existing `e2e` job: `bin/verify_e2e` runs the vanilla leg, starts a separate `MIX_ENV=dev` operator server, and proves the catalog chrome, all seven Foundations sections, no overflow at two viewports, ready fonts and the board geometry with zero console or page errors — without enabling serving in test.

## Performance

- **Duration:** ~15 min (wall clock)
- **Started:** 2026-12-21 (local session)
- **Completed:** 2026-12-22T03:08Z
- **Tasks:** 3
- **Files modified:** 12
- **Local `bin/verify_e2e`:** 29.11 s (vanilla 11 browser tests in 4.0 s, operator 6 browser tests in 4.7 s)

## Accomplishments

- Added `phoenix_test_playwright == 0.19.0` to the operator host as a test-only dependency, split `elixirc_paths/1` so `test/support` compiles in test, and regenerated both `mix.lock` and `mix.floor.lock`; both pass `mix deps.get --check-locked`.
- Configured `:phoenix_test` against `../vanilla/assets` only when `FABLEBOOK_E2E=1`, kept the test endpoint `server: false`, and mirrored the vanilla helper with `OperatorHost.E2e.Errors` and `OperatorHost.E2e.JsLogger`.
- Added six browser assertions: chrome and shipped stylesheet, Foundations section order/counts/statuses/avoid/provenance, no overflow at 1280×720 and 320×800, parent and iframe `document.fonts.ready` with Archivo and Red Hat Mono, and board geometry (44/156/32/13) inside the same-origin iframe.
- Extended `bin/verify_e2e` with the operator leg: dependency check, dev server on port 4019 with a readiness poll, browser tests against `FABLEBOOK_OPERATOR_E2E_URL`, exact-PID teardown and a port-free check. No CI job, workflow or YAML step was added; `ci.yml` stays at 240 lines with three workflows.
- Recorded the 29.11 s local duration and marked every hosted e2e field `not-run` in `.planning/CI-PERFORMANCE.md`, comparing it with the Phase 24 133 s receipt without claiming an unmeasured improvement.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end operator browser leg with a separate dev server** - `96450ea` (feat)
2. **Task 2: Full operator browser assertions** - `8b93bd2` (test)
3. **Task 3: Record the measured e2e duration and exact-head receipt** - `29d2bf0` (docs)

**Plan metadata:** final docs commit (this SUMMARY, STATE.md, ROADMAP.md)

## Files Created/Modified

- `hosts/operator/mix.exs` — test-only Playwright dependency and the `:dev`/`:test` elixirc paths split.
- `hosts/operator/mix.lock`, `hosts/operator/mix.floor.lock` — regenerated with the new dependency.
- `hosts/operator/config/test.exs` — `:phoenix_test` config with `assets_dir: "../vanilla/assets"`.
- `hosts/operator/test/test_helper.exs` — browser exclusion, error Agent, Playwright supervisor and base URL.
- `hosts/operator/test/support/e2e_js_logger.ex` — `OperatorHost.E2e.JsLogger`.
- `hosts/operator/test/operator_browser_test.exs` — the six browser proofs.
- `bin/verify_e2e` — the operator dev-server leg after the vanilla leg.
- `assets/css/fablebook.css`, `priv/static/fablebook.css` — shrinkable `.foundations` grid track.
- `.planning/CI-PERFORMANCE.md` — the Hosted Phase 29 e2e lane section.

## Decisions Made

- The operator test endpoint stays `server: false`; the browser targets a separately started dev listener, so ADR 0027 needs no amendment.
- `bin/verify_e2e` unsets `FABLEBOOK_FLOOR` for the operator dev server so the core lane's Bandit dependency is used, and keeps Playwright in `hosts/vanilla/assets`.
- The board assertions read computed styles through `iframe#book-canvas`'s same-origin `contentDocument` because `PlaywrightEx.Frame.child_frames/1` does not exist in `playwright_ex 0.16.0`.
- Viewport sweeps use per-test `browser_context_opts` because `playwright_ex` exposes no `Page.set_viewport_size`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Foundations page overflowed horizontally at 320px**
- **Found during:** Task 2 browser verification.
- **Issue:** `.foundations` was a grid with an implicit `auto` track, so its widest section's min-content (the type row's 320px second column at desktop) forced a 372.5px track; the page scrolled to 389px at a 320px viewport.
- **Fix:** Added `grid-template-columns: minmax(0, 1fr)` to `.foundations` so sections shrink to the container and only the `.foundations-table-scroll` wrappers scroll, matching the UI-SPEC responsive contract. Regenerated `priv/static/fablebook.css`.
- **Files modified:** `assets/css/fablebook.css`, `priv/static/fablebook.css`.
- **Verification:** the 320×800 browser test passes; `test/contract/asset_drift_test.exs` and `hosts/operator/test/operator_host_test.exs` pass.
- **Committed in:** `8b93bd2`

---

**Total deviations:** 1 auto-fixed (Rule 1)
**Impact on plan:** The fix is one CSS declaration and restores the documented no-overflow behavior; no gate, contract or baseline changed.

## Issues Encountered

The operator dev server and the test run share the operator host's `_build/operator_host/<lane>/build` directory, so the dev server's code reloader can briefly recompile when the test run compiles. The browser tests passed on every run (including the full `bin/verify_e2e`), and the script kills the exact PID and confirms the port is free.

## Known Stubs

None.

## Threat Flags

None. The threat-model mitigations hold: no browser context sets `bypass_csp`, the JsLogger and Agent are test-only, and the Playwright package is pinned to the version already locked and exercised by `hosts/vanilla`.

## TDD Note

The plan frontmatter is `type: execute`, so the plan-level TDD gate does not apply. The tracer task was test-first within the wiring: the browser test was added before the harness could run, its RED was a missing-dependency/load failure (not a valid behavioral RED), and the GREEN is the passing `bin/verify_e2e` leg. The tracer feedback gate re-ran the automated verify after the task and it passed.

## Next Phase Readiness

- The operator browser leg is ready for the hosted exact-head `e2e` receipt; replace the `not-run` fields in `.planning/CI-PERFORMANCE.md` with the run link, head and duration.
- Phase 30 can add driver-screen Scenarios to the same browser leg; the `browser` tag and the operator server leg are in place.
- No visual baseline was recorded and nothing was auto-accepted.

---
*Phase: 29-foundations-cheap-checks-and-operator-browser-harness*
*Completed: 2026-12-22*

## Self-Check: PASSED

