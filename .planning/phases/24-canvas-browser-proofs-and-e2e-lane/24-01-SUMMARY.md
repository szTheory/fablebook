---
phase: 24-canvas-browser-proofs-and-e2e-lane
plan: 01
subsystem: testing
tags: [phoenix-liveview, playwright, phoenix_test_playwright, csp, github-actions, e2e]

# Dependency graph
requires:
  - phase: 23-ci-headroom-and-browser-runner
    provides: pinned browser runner decision, verified container digest, proven spike wiring
provides:
  - host-only phoenix_test_playwright harness gated on FABLEBOOK_E2E
  - copied FablebookCanvas hook announcing fablebook:canvas ready
  - browser smoke proving ready message, frame entry and a trusted click
  - one digest-pinned e2e CI job running bin/verify_e2e
affects: [24-02, 24-03, 24-04, 24-05]

actuals:
  tokens: 3196
  tasks: 2
  commits: 2

tech-stack:
  added:
    - "phoenix_test_playwright 0.19.0 (hosts/vanilla test only)"
    - "npm playwright 1.64.1 (installed into hosts/vanilla/assets/node_modules, not committed)"
  patterns:
    - "FABLEBOOK_E2E gate: server, Playwright supervisor and base_url stay off in the normal host suite"
    - "context-level Playwright init script records fablebook:canvas messages before any document script"
    - "text-scoped click inside the canvas iframe via within(... enter-frame ...)"

key-files:
  created:
    - hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs
    - bin/verify_e2e
  modified:
    - hosts/vanilla/mix.exs
    - hosts/vanilla/mix.lock
    - hosts/vanilla/config/test.exs
    - hosts/vanilla/test/test_helper.exs
    - hosts/vanilla/assets/js/app.js
    - .github/workflows/ci.yml

key-decisions:
  - "Browser tests tag with `browser: :chromium`; the pinned runner validates the `:browser` tag as its engine option, and `--only browser` still selects it."
  - "A click inside the canvas uses the text-scoped `click/3` because the driver's 2-arity `click/2` ignores `within`."
  - "The copied hook announces readiness only; navigation interception and the parent status protocol are deferred to later plans."

patterns-established:
  - "Guarded browser harness: ExUnit excludes :browser and starts Playwright only when FABLEBOOK_E2E=1"
  - "E2E lane body lives in bin/verify_e2e; the workflow job stays a thin, digest-pinned wrapper"

requirements-completed: [FIDEL-07]

coverage:
  - id: D1
    description: "Host browser harness: test-only dependency, FABLEBOOK_E2E gate, copied readiness hook, and a smoke proving the ready message, frame entry and a click"
    requirement: "FIDEL-07"
    verification:
      - kind: e2e
        ref: "hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs (FABLEBOOK_E2E=1 mix test --only browser: 1 passed)"
        status: pass
      - kind: integration
        ref: "bin/verify_vanilla_host with FABLEBOOK_E2E unset (43 passed, 1 excluded, no Node)"
        status: pass
    human_judgment: false
  - id: D2
    description: "One digest-pinned e2e CI job, in ci-gate.needs, running bin/verify_e2e; ci.yml stays under 250 lines"
    requirement: "FIDEL-07"
    verification:
      - kind: unit
        ref: "test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs (185 passed)"
        status: pass
      - kind: other
        ref: "bin/verify_e2e local run (e2e verification passed)"
        status: pass
    human_judgment: false

# Metrics
duration: 9min
completed: 2026-12-19
status: complete
---

# Phase 24 Plan 01: Canvas browser proofs and e2e lane Summary

**Host-only Playwright harness with a readiness hook and browser smoke, plus one digest-pinned `e2e` CI job that runs `bin/verify_e2e`.**

## Performance

- **Duration:** 9 min
- **Started:** 2026-12-19T21:53:11Z
- **Completed:** 2026-12-19T22:02:03Z
- **Tasks:** 2
- **Files modified:** 8

## Accomplishments

- Added `phoenix_test_playwright == 0.19.0` to `hosts/vanilla` only, leaving the root dependency files and lock untouched.
- Gated the endpoint server, the Playwright supervisor and `:base_url` on `FABLEBOOK_E2E=1`, so `bin/verify_vanilla_host` stays Node-free (43 passed, 1 excluded).
- Copied the `FablebookCanvas` hook and `announceCanvasState` into the vanilla `app.js`; the canvas announces `fablebook:canvas` ready.
- Added a browser smoke that waits on the product ready message, enters `iframe#book-canvas`, asserts `#canvas-screen` and dispatches a trusted click.
- Added `bin/verify_e2e` and one `e2e` job pinned to the Playwright digest `sha256:2f05f8a7…8768f`, in `ci-gate.needs`, with `ci.yml` at 236 lines.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end browser smoke — harness, hook readiness, frame traversal and one click** - `c036f3a` (feat)
2. **Task 2: One digest-pinned e2e job and bin/verify_e2e** - `47e0a85` (feat)

**Plan metadata:** committed with the planning update after this SUMMARY.

## Files Created/Modified

- `hosts/vanilla/mix.exs` - test-only `phoenix_test_playwright == 0.19.0` pin
- `hosts/vanilla/mix.lock` - adds `phoenix_test`, `phoenix_test_playwright`, `playwright_ex`
- `hosts/vanilla/config/test.exs` - `e2e?` gate for `server:`, guarded `:phoenix_test` config
- `hosts/vanilla/test/test_helper.exs` - `ExUnit.start(exclude: [:browser])`, gated supervisor and `base_url`
- `hosts/vanilla/assets/js/app.js` - `announceCanvasState` and the readiness-only `FablebookCanvas` hook
- `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs` - the Wave 0 browser smoke
- `bin/verify_e2e` - the e2e lane body (mode 100755)
- `.github/workflows/ci.yml` - `e2e` job and `ci-gate.needs`

## Decisions Made

- **Tag form:** `@moduletag browser: :chromium` instead of a bare `@moduletag :browser`. The pinned runner validates the `:browser` tag against its engine option, so `true` is rejected; `:chromium` is the package default and `--only browser` still selects it.
- **Click form:** the text-scoped `click/3` inside the frame, because the driver's 2-arity `click/2` ignores `within`.
- **Hook scope:** readiness announcement only; navigation interception and the operator status protocol stay for later plans.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Bare `:browser` module tag rejected by the pinned runner**
- **Found during:** Task 1 (browser smoke)
- **Issue:** `@moduletag :browser` becomes `browser: true`, which `phoenix_test_playwright` validates as a browser engine and rejects (`expected one of [:android, :chromium, …]`).
- **Fix:** used `@moduletag browser: :chromium`, the package default; `--only browser` still selects the module.
- **Files modified:** `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs`
- **Verification:** focused smoke passed.
- **Committed in:** `c036f3a`

**2. [Rule 1 - Bug] 2-arity `click/2` ignores `within`**
- **Found during:** Task 1 (browser smoke)
- **Issue:** `PhoenixTest.Playwright.click/2` passes the selector straight to `Frame.click` on the main frame; the `within(... enter-frame ...)` scope is dropped, so `#canvas-screen` is never found.
- **Fix:** used the text-scoped `click(conn, "#canvas-screen", "probe ok")`, which applies `maybe_within()` and resolves inside the frame.
- **Files modified:** `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs`
- **Verification:** focused smoke passed; `bin/verify_e2e` passed.
- **Committed in:** `c036f3a`

---

**Total deviations:** 2 auto-fixed (2 bugs)
**Impact on plan:** Both fixes were required for the smoke to run against the pinned driver. No scope change; the plan's acceptance criteria still hold.

## Issues Encountered

- The UI catalog logs a pre-existing `unknown hook found for "FablebookCopyScenario"` console error. It is unrelated to this plan (the library emits the hook but vanilla does not register it) and does not fail the test. Left unchanged.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The browser lane, harness gate and `bin/verify_e2e` are ready for Plans 2–4 to add the fidelity, containment and navigation proofs.
- The hosted `e2e` receipt and the exact-head critical-path measurement are not run here; they belong to Plan 5's ledger and the PR. FIDEL-07's hosted evidence is therefore still pending.

---
*Phase: 24-canvas-browser-proofs-and-e2e-lane*
*Completed: 2026-12-19*

## Self-Check: PASSED
