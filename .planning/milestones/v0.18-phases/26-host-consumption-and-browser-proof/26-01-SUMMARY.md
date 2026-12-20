---
phase: 26-host-consumption-and-browser-proof
plan: 01
subsystem: testing
tags: [phoenix-liveview, playwright, e2e, shipped-assets, hooks, csrf]

requires:
  - phase: 25-shipped-asset-contract-and-delivery-channel
    provides: Digest-addressed shipped stylesheet and classic hook bundle emitted by BookLive
provides:
  - Vanilla host consumes window.FablebookHooks with no local hook copy
  - Browser proof of computed chrome styles, three hook mounts and zero console/page errors
  - Test-only journey preview fixture and hand-wired workbench sub-routes
  - Shipped canvas message restores the search field; committed bundle rebuilt
  - Asset plug opts the public JS bundle out of the CSRF cross-origin-JS guard
affects: [26-02, 26-03]

actuals:
  tokens: 5200
  tasks: 3
  commits: 3
  plan_head_before: 64e0af5df94bb944f564d0b39a5cbbe9cf4df313
  plan_head_after: 8089681eff3280b277848e6c3824267c3e3cd235

tech-stack:
  added: []
  patterns:
    - Merge window.FablebookHooks into LiveSocket hooks; never copy the three hooks
    - Env-gated test-only Plug session fixture for a real Journey preview
    - PlaywrightEx.JsLogger recorder into a named test Agent for console/page errors
    - Derive canvas message search from event.source.location.search with a data.search fallback

key-files:
  created:
    - hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs
    - hosts/vanilla/test/support/e2e_js_logger.ex
    - hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex
  modified:
    - hosts/vanilla/assets/js/app.js
    - assets/js/fablebook.js
    - priv/static/fablebook.js
    - lib/fablebook/assets.ex
    - hosts/vanilla/lib/vanilla_web/router.ex
    - hosts/vanilla/config/test.exs
    - hosts/vanilla/test/test_helper.exs
    - hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs

key-decisions:
  - "Vanilla merges window.FablebookHooks at LiveSocket construction and deletes its local FablebookCanvas copy plus helpers (locked decision)."
  - "Restore search on the shipped fablebook:canvas message and rebuild the committed bundle via bin/build_chrome_assets; the four recorders derive search from event.source.location.search with a data.search fallback."
  - "Serve the Journey proof through an env-gated Plug session fixture and a hand-wired live_session, not a new library router option or Book key."
  - "Opt the public JS asset out of Plug.CSRFProtection's cross-origin-JS guard in Fablebook.Assets so the browser's own <script src> loads."

patterns-established:
  - "One browser file proves computed chrome, all three hook mounts and zero console/page errors on a fresh full page load."
  - "Hook-mount proofs use hook-only effects (clipboard terminal outcome, selected-Step focus), never server-rendered presence alone."

requirements-completed: [ASSET-07, ASSET-08]

coverage:
  - id: D1
    description: "Vanilla consumes the shipped classic hook bundle: window.FablebookHooks registered, local hook copy removed, all three hooks mount on BookLive elements"
    requirement: ASSET-07
    verification:
      - kind: e2e
        ref: "hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs#the shipped stylesheet and hooks are applied on a fresh full page load"
        status: pass
      - kind: integration
        ref: "bin/verify_vanilla_host"
        status: pass
    human_judgment: false
  - id: D2
    description: "Browser proof reads the shipped stylesheet's computed chrome values and asserts zero console/page errors"
    requirement: ASSET-08
    verification:
      - kind: e2e
        ref: "bin/verify_e2e (local Chromium)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Hosted exact-head e2e receipt for ASSET-08 (the CI run link is the recorded receipt per ADR 0010)"
    requirement: ASSET-08
    verification: []
    human_judgment: true
    rationale: "The hosted CI run link does not exist until the branch is pushed; the local e2e run supplements but does not replace the exact-head receipt."

duration: 19min
completed: 2026-12-20
status: complete
---

# Phase 26 Plan 01: Host consumption and browser proof Summary

**Vanilla consumes the shipped hook bundle and a real Chromium proof asserts the shipped stylesheet's computed chrome, all three hook mounts and zero console/page errors.**

## Performance

- **Duration:** ~19 min
- **Started:** 2026-12-20T09:48:22Z
- **Completed:** 2026-12-20T10:07:41Z
- **Tasks:** 3
- **Files modified:** 14

## Accomplishments

- `hosts/vanilla/assets/js/app.js` merges `window.FablebookHooks` and carries no local hook object; the shipped bundle is the single source of truth.
- The shipped `fablebook:canvas` message restores `search: window.location.search`; `bin/build_chrome_assets` refreshed the committed `priv/static/fablebook.js` byte-for-byte.
- New `VanillaWeb.HostConsumptionBrowserTest` proves on a fresh full page load: `.ui-catalog` grid, `.catalog-sidebar` sticky white with the `1px` hairline, `.catalog-main` and `.canvas-shell` padding, `#book-canvas` min-height, the digest stylesheet as the source, all three `window.FablebookHooks` keys, the Canvas ready message matching `#book-canvas`'s `data-screen`, a terminal copy outcome, and the selected Journey Step's `h3` focus — all with an empty console/page-error collection.
- `VanillaWeb.Plugs.E2eJourneyPreview` and `VanillaWeb.Book.JourneyPreview.session/1` supply the real `#journey-steps` element through a hand-wired `live_session` mirroring the operator's session shape.
- The four existing canvas browser recorders derive `search` from `event.source.location.search` with a `data.search` fallback, independent of the message field.

## Task Commits

1. **Task 1: Fresh vanilla host loads the shipped bundle and the browser proves the consumption path** - `a490fa8` (feat)
2. **Task 2: Hand-wired workbench routes, Journey fixture, copy and Journey hook mounts** - `4f939bb` (feat)
3. **Task 3: Harden the four existing canvas recorders** - `8089681` (test)

## Files Created/Modified

- `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` - the single browser proof
- `hosts/vanilla/test/support/e2e_js_logger.ex` - console/page-error recorder into `VanillaWeb.E2e.Errors`
- `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` - env-gated Plug session fixture and workbench session MFA
- `hosts/vanilla/assets/js/app.js` - shipped-global merge, local copy removed
- `hosts/vanilla/lib/vanilla_web/router.ex` - fixture plug and `:vanilla_workbench` live_session
- `assets/js/fablebook.js`, `priv/static/fablebook.js` - restored `search` on the canvas message
- `lib/fablebook/assets.ex` - CSRF opt-out for the public JS bundle (deviation)
- `hosts/vanilla/config/test.exs`, `hosts/vanilla/test/test_helper.exs` - `js_logger` config and error Agent
- `hosts/vanilla/test/vanilla_web/canvas_browser_{containment,fidelity,navigation,reload}_test.exs` - recorder `search` hardening

## Decisions Made

- The Journey proof uses a host-only, env-gated Plug session fixture plus a hand-wired `live_session`; no public router option or Book contract key is added.
- Hook mounts are proven by hook-only effects (clipboard terminal outcome; selected-Step focus), not server-rendered presence.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Shipped JS asset returned 403 under the host's CSRF protection**
- **Found during:** Task 1 (browser proof)
- **Issue:** The `Fablebook.Assets` route inherits the host `:browser` pipeline's `protect_from_forgery`. `Plug.CSRFProtection`'s `before_send` guard rejects any GET `text/javascript` response as cross-origin script embedding, so the browser's own `<script src="/dev/fablebook/assets/js-<hash>">` got a 403 with an HTML body. The shipped hooks never loaded; the proof's zero-error assertion surfaced it. The committed CSS was unaffected (not a flagged content type).
- **Fix:** `Fablebook.Assets.call/2` marks the JS response with `Plug.Conn.put_private(:plug_skip_csrf_protection, true)`. The bundle is public and immutable with no user data, so the cross-origin-JS guard is irrelevant; this is the only route-level escape available to a plug that serves JS inside an inherited pipeline. CSS is unchanged.
- **Files modified:** `lib/fablebook/assets.ex`
- **Verification:** `bin/verify_e2e` (7 browser tests) and the root suite (`mix test`, 1292 passed) pass; `test/fablebook/assets_delivery_test.exs` and `test/fablebook/book_live_csp_nonce_test.exs` pass.
- **Committed in:** `a490fa8` (Task 1 commit)

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** The fix was required for ASSET-08 (the shipped bundle must actually load). It is a minimal library correctness change, not scope creep.

## Issues Encountered

- The host asset bundle is rebuilt by `mix assets.build`; a bare `mix test` run uses the previously built `app.js`, which briefly showed "unknown hook found" until the bundle was rebuilt. `bin/verify_e2e` always rebuilds.
- Port 4000 is held by Docker on this machine; the e2e lane uses `PORT=4017`.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- ASSET-08 is proven locally; the hosted exact-head `e2e` run link is the recorded receipt and is `not-run` until the branch is pushed (ADR 0010).
- ASSET-07 stays Pending in REQUIREMENTS.md: this plan consumes the shipped bundle in `hosts/vanilla` only; the operator host and the divergence drift test land in plan 26-02.
- The consumption contract (merge `window.FablebookHooks`, no local copy) is in place for plan 26-02's drift test and the operator host.
- The Journey fixture and hand-wired workbench routes are test-only and gated on `FABLEBOOK_E2E=1`.

---
*Phase: 26-host-consumption-and-browser-proof*
*Completed: 2026-12-20*

## Self-Check: PASSED
