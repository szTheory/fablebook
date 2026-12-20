---
phase: 24-canvas-browser-proofs-and-e2e-lane
plan: 02
subsystem: testing
tags: [phoenix-liveview, playwright, csp, nonce, tailwind, browser-fidelity]

# Dependency graph
requires:
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 01
    provides: host-only phoenix_test_playwright harness gated on FABLEBOOK_E2E and a proven iframe smoke
  - phase: 23-ci-headroom-and-browser-runner
    provides: pinned browser runner decision and verified container digest
provides:
  - runtime-gated :browser_csp pipeline that assigns a nonce and replaces the stock header
  - BookLive dead render adopts a host-assigned :csp_nonce via assign_new
  - default browser_proofs Scenario exercising host utilities, navigation targets and a LiveComponent
  - FIDEL-03 browser proof of parsed app.css, computed utilities, host font stack and zero CSP violations
affects: [24-03, 24-04, 24-05]

actuals:
  tokens: 4217
  tasks: 2
  commits: 2
  plan_head_before: ea1b9f3bfb182fc6a486d9873c5dfc4f6aa789e8
  plan_head_after: 2382142ec302694afc385905607097f69da68c9f

tech-stack:
  added: []
  patterns:
    - "Runtime no-op CSP plug: the nonce policy applies only when FABLEBOOK_E2E=1"
    - "assign_new(:csp_nonce, fn -> nil end) lets the dead render adopt a conn-assigned nonce"
    - "Context-level init scripts collect securitypolicyviolation and fablebook:canvas messages in every frame"
    - "Cross-document reads go through iframe.contentDocument from the parent because evaluate ignores within"

key-files:
  created:
    - hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex
    - hosts/vanilla/test/vanilla_web/canvas_csp_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs
    - test/fablebook/book_live_csp_nonce_test.exs
  modified:
    - lib/fablebook/book_live.ex
    - hosts/vanilla/lib/vanilla_web/router.ex
    - hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex
    - hosts/vanilla/test/support/adversarial/probe.ex
    - README.md

key-decisions:
  - "The CSP plug replaces the stock header with put_resp_header and assigns the nonce; the policy keeps frame-ancestors/base-uri/form-action and adds nonce script-src/style-src with loopback connect-src."
  - "BookLive.assign_defaults/2 appends assign_new(:csp_nonce, fn -> nil end), inert for hosts that assign no nonce."
  - "The browser proof reads styleSheets, computed styles and violations through the parent contentDocument, because PhoenixTest evaluate always targets the main frame."
  - "The browser_proofs Scenario is the catalog's first Scenario and the default selection; it keeps Probe.probe mode=ok so the existing default-iframe assertion still holds."

requirements-completed: [FIDEL-03]

coverage:
  - id: D1
    description: "Nonce CSP end to end: gate off keeps the stock header, gate on assigns and replaces it, the inline theme script matches, and the dead render adopts the nonce"
    requirement: "FIDEL-03"
    verification:
      - kind: integration
        ref: "hosts/vanilla MIX_ENV=test mix test test/vanilla_web/canvas_csp_test.exs (3 passed)"
        status: pass
      - kind: unit
        ref: "mix test test/fablebook/book_live_csp_nonce_test.exs test/fablebook/install_docs_test.exs test/contract/canvas_containment_pins_test.exs (12 passed)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Browser fidelity: the host app.css is parsed, the browser_proofs h1 computes the host text-lg/font-semibold, the canvas body font stack equals the UI catalog page, and a clean load records zero violations with a script-src positive control"
    requirement: "FIDEL-03"
    verification:
      - kind: e2e
        ref: "FABLEBOOK_E2E=1 PORT=4017 mix test test/vanilla_web/canvas_browser_fidelity_test.exs --only browser (1 passed); full browser lane 2 passed"
        status: pass
      - kind: integration
        ref: "hosts/vanilla MIX_ENV=test mix test (46 passed, 2 excluded, no Node)"
        status: pass
    human_judgment: false

# Metrics
duration: 10min
completed: 2026-12-19
status: complete
---

# Phase 24 Plan 02: Nonce CSP and canvas browser fidelity Summary

**A runtime-gated nonce CSP wired through the host pipeline, the library dead render and the root layout, plus a real-browser FIDEL-03 proof of the host's parsed CSS, computed utility styles, font stack and zero violations.**

## Performance

- **Duration:** 10 min
- **Started:** 2026-12-19T22:07:19Z
- **Completed:** 2026-12-19T22:17:01Z
- **Tasks:** 2
- **Files modified:** 9

## Accomplishments

- Added `VanillaWeb.Plugs.BrowserCsp`, a runtime no-op unless `FABLEBOOK_E2E=1`, that assigns `:csp_nonce` and replaces the stock CSP header with a nonce policy keeping `frame-ancestors`, `base-uri` and `form-action`.
- Added the `:browser_csp` pipeline and passed `canvas_pipeline: :browser_csp` on the single `fablebook` mount without changing the pinned prefix.
- Carried the nonce on the inline theme script and made `BookLive.assign_defaults/2` adopt a host-assigned `:csp_nonce` via `assign_new/3`.
- Proved the gate off/on shapes with a ConnCase test and the dead render with a focused root test.
- Added the default `browser_proofs` Scenario and a browser test asserting the parsed `app.css`, `18px`/`600` computed utilities, equal font stack, zero violations and a blocked nonce-less inline script.

## Task Commits

Each task was committed atomically:

1. **Task 1: Nonce CSP end to end — plug, pipeline, layout nonce and the library dead render** — `2bad9d6` (feat)
2. **Task 2: FIDEL-03 browser fidelity — default browser_proofs Scenario, parsed stylesheet, computed styles, font stack and zero violations** — `2382142` (feat)

**Plan metadata:** committed with the planning update after this SUMMARY.

## Files Created/Modified

- `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex` — the gated nonce CSP plug
- `hosts/vanilla/lib/vanilla_web/router.ex` — `:browser_csp` pipeline and `canvas_pipeline` option
- `hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex` — `nonce={assigns[:csp_nonce]}` on the inline theme script
- `lib/fablebook/book_live.ex` — `assign_new(:csp_nonce, fn -> nil end)` in `assign_defaults/2`
- `hosts/vanilla/test/vanilla_web/canvas_csp_test.exs` — gate off/on header and nonce proof
- `test/fablebook/book_live_csp_nonce_test.exs` — dead-render adoption and nil proof
- `hosts/vanilla/test/support/adversarial/probe.ex` — `browser_proofs` Scenario
- `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs` — FIDEL-03 browser proof
- `README.md` — router fence and prose moved with the host line

## Decisions Made

- **CSP replacement, not append:** `put_resp_header/3` replaces Phoenix's stock header; the policy adds nonce `script-src`/`style-src` and loopback `connect-src` while keeping `frame-ancestors 'self'`, `base-uri 'self'`, `form-action 'self'` and `object-src 'none'`.
- **Library adoption is one inert line:** `assign_new(:csp_nonce, fn -> nil end)` copies a conn assign only when a host provides one, so the dev host and normal suite are unchanged.
- **Cross-document reads via the parent:** the fidelity test reads `iframe.contentDocument` for stylesheets, computed styles and violations, because `PhoenixTest.Playwright.evaluate/4` always targets the main frame even inside `within`.
- **Default Scenario swap:** `browser_proofs` is defined before `ok_control` and includes `Probe.probe mode="ok"`, so it becomes the default selection without breaking the existing default-iframe `probe ok` assertion.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- The UI catalog still logs a pre-existing `unknown hook found for "FablebookCopyScenario"` console error, unrelated to this plan. It does not fail any test. Left unchanged.
- The positive control intentionally logs a `script-src` CSP violation in the browser output; that log is the proof that enforcement was observed.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The nonce CSP, the layout nonce and the default `browser_proofs` Scenario are ready for Plans 3–4 to add navigation, containment and hook/event proofs.
- The FIDEL-03 browser proof passes locally. The hosted `e2e` receipt and the exact-head critical-path measurement remain Plan 5's ledger and the PR.

---

*Phase: 24-canvas-browser-proofs-and-e2e-lane*
*Completed: 2026-12-19*

## Self-Check: PASSED
