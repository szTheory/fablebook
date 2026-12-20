---
phase: 26-host-consumption-and-browser-proof
plan: 02
subsystem: hosts
tags: [phoenix-liveview, shipped-assets, hooks, csp-nonce, contract-test]

requires:
  - phase: 26-host-consumption-and-browser-proof
    provides: Vanilla consumes window.FablebookHooks with a real-browser proof (plan 26-01)
provides:
  - Operator host merges the shipped hook global and carries no local hook copy
  - Operator asset digest routes, nonce assign and live_session session keys
  - ASSET-07 host-consumption drift contract test with a seeded negative control
affects: [26-03]

actuals:
  tokens: 8515
  tasks: 3
  commits: 3
  plan_head_before: 64f5eae6ba5778d33c961095b8413d0015a55e5d
  plan_head_after: ebf37cff99520ce53d63b41ce19087a5e0f1a31d

tech-stack:
  added: []
  patterns:
    - Spread window.FablebookHooks into the host LiveSocket hooks map instead of copying the three hooks
    - Assign the CSP nonce once in SecurityHeaders and read the same value through the live_session session
    - Contract test names both host files explicitly and seeds a local-copy negative control

key-files:
  created:
    - test/contract/host_asset_consumption_test.exs
  modified:
    - hosts/operator/priv/static/assets/app.js
    - hosts/operator/priv/static/assets/app.css
    - hosts/operator/lib/operator_host.ex
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/test/operator_host_test.exs
    - hosts/operator/test/controls_copy_test.exs
    - bin/verify_operator_host

key-decisions:
  - "Operator keeps its hand-wired live_session and duplicates the four session keys rather than calling the @doc false Fablebook.Router.__session__/4."
  - "The shipped stylesheet serves the operator chrome; the host stylesheet keeps only base, preview, error-page and reduced-motion rules."
  - "Host tests read the shipped fablebook.css/fablebook.js for chrome and copy assertions and keep @app_css for host-only rules."
  - "The drift guard is a new test/contract file (an addition), so no existing contract test is edited."

metrics:
  duration: 13min
  completed: 2026-12-20
  tasks: 3
  files: 8
status: complete
---

# Phase 26 Plan 02: Operator host consumption Summary

**The operator host now spreads `window.FablebookHooks`, serves the shipped stylesheet and classic script from its own digest routes with one shared nonce, and carries no chrome CSS or hook copy, guarded by a new seeded-negative contract test.**

## Performance

- **Duration:** ~13 min
- **Started:** 2026-12-20T10:13:31Z
- **Completed:** 2026-12-20T10:26:56Z
- **Tasks:** 3
- **Files modified:** 8

## Accomplishments

- `hosts/operator/priv/static/assets/app.js` deletes the local `FablebookCanvas`, `FablebookCopyScenario` and `FablebookJourneySteps` definitions plus the now-unused `announceCanvasState` helper and canvas-side status responder, and constructs its hooks map as `const hooks = {...window.FablebookHooks};`. The parent Canvas status watcher and the mobile `Browse` and `Attrs` disclosures stay as host behavior.
- `OperatorHost.SecurityHeaders` assigns `:csp_nonce` with the same value it writes into the CSP header. `OperatorHost.Router` adds `GET /admin/dev/fablebook/assets/css-:digest` and `js-:digest` inside the existing `if dev_routes` block. `OperatorHost.Book.JourneyPreview.session/1` now returns `asset_base`, `csp_nonce_assign_key` and `csp_nonce` alongside `book` and `journey_previews`, so `BookLive` emits the nonce'd digest link and classic script.
- `hosts/operator/priv/static/assets/app.css` drops the entire chrome block (`.ui-catalog` through `.canvas-document`) and the chrome-only responsive rules, keeping the host base rules, the `.empty-state`/`.unavailable-state`/`.text-link` error-page rules, the `.operator-preview`/`.record-facts` preview rules and the global reduced-motion block.
- `operator_host_test.exs` reads the shipped `priv/static/fablebook.css` for chrome assertions (keeping `@app_css` for `a:focus-visible` and the preview rules) and asserts both digest routes return 200 and the catalog HTML carries both URLs. `controls_copy_test.exs` reads the shipped `fablebook.js`/`fablebook.css`, splits the copy hook on `const FablebookCopyScenario = {`, and asserts the shipped `.ui-catalog :where(...):focus-visible` selector.
- `test/contract/host_asset_consumption_test.exs` names both host files, asserts each merges `window.FablebookHooks` and defines none of the three hooks, asserts vanilla has no `announceCanvasState`/navigation copy, and fails if the operator stylesheet still defines a chrome root selector. A seeded local-copy body proves `divergences/1` is non-empty.

## Task Commits

1. **Task 1: Operator merges the shipped global and drops its local hook copy** - `91980cf` (refactor)
2. **Task 2: Add the operator asset routes, nonce assign and session keys** - `d11c8e6` (feat)
3. **Task 3: Remove operator chrome CSS, update host tests, add the drift test** - `ebf37cf` (refactor)

## Files Created/Modified

- `hosts/operator/priv/static/assets/app.js` - shipped-global merge, local copy removed, host behavior retained
- `hosts/operator/priv/static/assets/app.css` - chrome removed; host base, preview, error-page and reduced-motion rules kept
- `hosts/operator/lib/operator_host.ex` - nonce assign, two digest asset routes
- `hosts/operator/storybook/operator_book.ex` - session keys `asset_base`, `csp_nonce_assign_key`, `csp_nonce`
- `hosts/operator/test/operator_host_test.exs` - shipped-CSS chrome reads; digest routes and catalog tags
- `hosts/operator/test/controls_copy_test.exs` - shipped JS/CSS reads; shipped focus selector
- `bin/verify_operator_host` - runs `controls_copy_test` in the operator lane
- `test/contract/host_asset_consumption_test.exs` - new ASSET-07 drift guard with a seeded negative control

## Decisions Made

- The operator stays on its hand-wired `live_session` and duplicates the four session keys rather than depending on the `@doc false` `Fablebook.Router.__session__/4`.
- Chrome CSS ownership moves entirely to the shipped stylesheet; the host keeps only its base, preview, error-page and reduced-motion rules.
- Host tests read the shipped assets for chrome and copy assertions; `@app_css` remains only for host-only rules.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## Verification

- `bin/verify_operator_host` exits 0 (29 host tests, dev/test/prod builds).
- `mix test test/contract/host_asset_consumption_test.exs` exits 0 (3 tests).
- `hosts/operator` local `mix test test/controls_copy_test.exs --warnings-as-errors` exits 0 (6 tests).
- `mix ci` exits 0 (1301 passed, 10 excluded).

## Next Phase Readiness

- ASSET-07 consumption is now proven by the contract test for both hosts; the operator makes no browser claim (proved by the drift test and host suite).
- ASSET-08's hosted exact-head `e2e` receipt and ASSET-09's docs drift remain for plan 26-03.

---

*Phase: 26-host-consumption-and-browser-proof*
*Completed: 2026-12-20*

## Self-Check: PASSED
