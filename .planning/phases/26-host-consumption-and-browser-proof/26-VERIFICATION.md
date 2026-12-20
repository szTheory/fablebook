---
phase: 26-host-consumption-and-browser-proof
verified: 2026-12-20T11:38:12Z
status: human_needed
score: 24/28 must-haves verified
covered_files: [".planning/phases/26-host-consumption-and-browser-proof/26-01-PLAN.md", ".planning/phases/26-host-consumption-and-browser-proof/26-01-SUMMARY.md", ".planning/phases/26-host-consumption-and-browser-proof/26-02-PLAN.md", ".planning/phases/26-host-consumption-and-browser-proof/26-02-SUMMARY.md", ".planning/phases/26-host-consumption-and-browser-proof/26-03-PLAN.md", ".planning/phases/26-host-consumption-and-browser-proof/26-03-SUMMARY.md", "README.md", "assets/css/fablebook.css", "assets/js/fablebook.js", "bin/verify_operator_host", "docs/adr/0005-livedashboard-style-packaging.md", "docs/adr/0020-host-apps-dogfood.md", "hosts/operator/lib/operator_host.ex", "hosts/operator/priv/static/assets/app.css", "hosts/operator/priv/static/assets/app.js", "hosts/operator/storybook/operator_book.ex", "hosts/operator/test/controls_copy_test.exs", "hosts/operator/test/operator_host_test.exs", "hosts/vanilla/assets/js/app.js", "hosts/vanilla/config/test.exs", "hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex", "hosts/vanilla/lib/vanilla_web/router.ex", "hosts/vanilla/test/support/e2e_js_logger.ex", "hosts/vanilla/test/test_helper.exs", "hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs", "hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs", "hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs", "hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs", "hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs", "lib/fablebook/assets.ex", "lib/fablebook/book_live.ex", "priv/static/fablebook.css", "priv/static/fablebook.js", "test/contract/docs_drift_test.exs", "test/contract/host_asset_consumption_test.exs", "usage-rules.md"]
covered_digest: "v4:sha256:876be03748af0c2c5f33e64087cd330f12a8ecf9bb3c6b8fb0490a045f70218d"
behavior_unverified: 0
overrides_applied: 0
coincidental_reliance_items:
  - truth: "The browser reports zero console error events and zero pageerror events for the fresh catalog proof"
    reason: incidental-ordering
    harden: "VanillaWeb.E2e.Errors is one global named Agent reset in the new proof's setup; a late error from a prior browser test could land after the reset. Key the Agent by test PID or reset it in an on_exit per test."
human_verification:
  - test: "Open the fresh hosts/vanilla UI catalog in a browser at a 320px-wide viewport and scroll the sidebar."
    expected: "The sidebar scrolls independently and the page has no horizontal overflow at 320px."
    why_human: "The e2e proof runs at the default desktop viewport; no automated check exercises 320px overflow. Plan 26-01 tags this verification: backstop and the approved 26-UI-SPEC keeps it a backstop (insufficient_spec — held-out test recommended)."
  - test: "Render a host with zero, one, and many Books/Journeys/Scenarios and inspect the sidebar and overview structures."
    expected: "The same sidebar and overview structures render with a single current-selection cue in every cardinality."
    why_human: "No automated test renders all three cardinalities side by side; verification: backstop (insufficient_spec — held-out test recommended)."
  - test: "Render long Book, Journey, Scenario, component and Step names."
    expected: "Names wrap without truncation or widening the page."
    why_human: "The shipped CSS uses overflow-wrap: anywhere, but no browser test feeds long names; verification: backstop (insufficient_spec — held-out test recommended)."
  - test: "Trigger the expired-token, render-failure, render-timeout and memory-limit states and read the rendered panels."
    expected: "Each state renders its documented heading and copy (\"This Canvas link has expired\", \"Screen unavailable\", \"This Scenario could not be rendered.\", timeout and memory-limit copy)."
    why_human: "The error-panel copy is code-present (lib/fablebook/book_live.ex:1777-1789) but no test asserts it and the browser proof does not visit these states; verification: backstop (insufficient_spec — held-out test recommended)."
---

# Phase 26: Host Consumption and Browser Proof Verification Report

**Phase Goal:** Both host apps consume the shipped stylesheet and hooks with no hand-written copies, and the existing `e2e` lane proves on a fresh host that the UI catalog renders styled with all three hooks mounted and zero console or page errors. ADR 0005, ADR 0003 and ADR 0019 record the delivery decision, and the docs match the shipped path and router options.
**Verified:** 2026-12-20T11:38:12Z
**Status:** human_needed
**Re-verification:** No — initial verification

## Goal Achievement

The phase goal (ROADMAP success criteria 1–5, requirements ASSET-07/08/09) is achieved and independently re-proved in this session: both hosts merge `window.FablebookHooks` with no local copy, the browser `e2e` lane renders the shipped stylesheet's computed chrome with all three hooks mounted and an empty console/page-error collection, the hosted exact-head `e2e` jobs are green, and the docs/ADRs match the shipped path and the three real router options with a passing drift test. The only outstanding items are four inherited Phase 25 UI-contract invariants that the approved 26-UI-SPEC explicitly parks as `verification: backstop`; they are non-inferable and unproven by this phase's automated evidence, so they route to human verification rather than a silent pass.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | SC1: `hosts/vanilla` and `hosts/operator` load the shipped stylesheet and register all three hooks from the shipped bundle; neither defines a local hook copy; a drift test fails on a divergent copy | ✓ VERIFIED | `hosts/vanilla/assets/js/app.js:32` `hooks: {...colocatedHooks, ...(window.FablebookHooks \|\| {})},`; `hosts/operator/priv/static/assets/app.js:190` `const hooks = {...window.FablebookHooks};`; no `const Fablebook{Canvas,CopyScenario,JourneySteps}` in either; `mix test test/contract/host_asset_consumption_test.exs` → 3 passed incl. seeded-copy negative control |
| 2 | SC2: fresh `hosts/vanilla` UI catalog renders with computed chrome styles from the shipped stylesheet | ✓ VERIFIED | `bin/verify_e2e` (local, PORT=4017) → 8 passed; proof asserts `.ui-catalog` grid/256px, sticky white `.catalog-sidebar` with 1px `rgb(217,214,206)` border, `.catalog-main` 32px/white, `.canvas-shell` 24px/1px, `#book-canvas` 680px, and a sheet whose href ends with `/dev/fablebook/assets/css-<hash>` with `rules > 0` |
| 3 | SC3: all three hooks mount and the browser reports zero console and zero page errors | ✓ VERIFIED | e2e 8 passed; proof asserts `Object.keys(window.FablebookHooks).sort() == [FablebookCanvas, FablebookCopyScenario, FablebookJourneySteps]`, Canvas ready message screen == `#book-canvas` data-screen, copy terminal outcome, Journey `#journey-step-1 h3` focus, then `Agent.get(VanillaWeb.E2e.Errors, & &1) == []` |
| 4 | SC4: the proof's receipt is a hosted exact-head CI run in the `e2e` lane; unobserved = `not-run`, never `pass` | ✓ VERIFIED | `gh run view`: PR #180 run 50614551650 (head b70cf9d) `e2e: success`; PR #181 run 50619078223 (head 65cbf3be, tree identical to merge 345d243) `e2e: success`; PR #182 run 50619118484 (head 3c95a13e) `success`. Local e2e also passed |
| 5 | SC5: ADR 0005, ADR 0003 and ADR 0019 record the delivery decision; README and usage-rules match the shipped path and options, drift-tested against host files | ✓ VERIFIED | ADR 0005:16-17 implemented/deferred bullets; ADR 0003:39 digest-addressed stylesheet amendment; ADR 0019:15 hook-merge line; README:121-133 + usage-rules:5-10; `mix test test/contract/docs_drift_test.exs test/fablebook/install_docs_test.exs test/planning/canvas_claims_test.exs` → passed |
| 6 | Vanilla `app.js` contains the exact merge line and defines no local hook object | ✓ VERIFIED | `hosts/vanilla/assets/js/app.js:32`; grep finds no local hook definitions |
| 7 | Operator `app.js` merges `window.FablebookHooks`, defines none of the three hooks locally, and keeps the parent Canvas status watcher plus mobile `Browse`/`Attrs` disclosures | ✓ VERIFIED | `hosts/operator/priv/static/assets/app.js:190`; status watcher `:2-114`, Browse `:116-150`, Attrs `:152-188` intact; contract test passes |
| 8 | `OperatorHost.SecurityHeaders` assigns the same nonce it writes into the CSP header; `JourneyPreview.session/1` carries `asset_base`, `csp_nonce_assign_key`, `csp_nonce` | ✓ VERIFIED | `hosts/operator/lib/operator_host.ex:64-77`; `hosts/operator/storybook/operator_book.ex:142-144`; `operator_host_test.exs:788-792` asserts the header nonce equals the tag nonce |
| 9 | Operator adds `GET /admin/dev/fablebook/assets/css-:digest` and `js-:digest` inside `if dev_routes`; catalog HTML contains both digest URLs | ✓ VERIFIED | `hosts/operator/lib/operator_host.ex:144-145`; `operator_host_test.exs:770-792` asserts both routes 200 and both URLs in the catalog |
| 10 | Operator `app.css` no longer defines the chrome root selectors; keeps host base, preview, `.empty-state`/`.unavailable-state`/`.text-link`, and reduced-motion rules | ✓ VERIFIED | grep of `hosts/operator/priv/static/assets/app.css`: no `.ui-catalog`/`.catalog-sidebar`/`.catalog-main`/`.canvas-shell`/`#book-canvas`; `.operator-preview`, `.record-facts`, `.empty-state`, `.unavailable-state`, `.text-link`, `prefers-reduced-motion` present; contract test passes |
| 11 | `test/contract/host_asset_consumption_test.exs` fails on a seeded local hook copy and passes on both real hosts | ✓ VERIFIED | Test passes 3/3; `divergences/1` negative control is non-empty for the seeded body |
| 12 | Operator host suite and local `controls_copy_test.exs` stay green reading the shipped `priv/static/fablebook.css`/`fablebook.js` | ✓ VERIFIED | `bin/verify_operator_host` → 29 passed + prod verification; `controls_copy_test.exs` reads the shipped JS/CSS and asserts the shipped `.ui-catalog :where(...):focus-visible` selector |
| 13 | Vanilla router hand-wires the workbench sub-routes in a `live_session` with the operator session shape (`book`, `asset_base`, `csp_nonce_assign_key`, `csp_nonce`) | ✓ VERIFIED | `hosts/vanilla/lib/vanilla_web/router.ex:48-54`; `e2e_journey_preview.ex:41-49` |
| 14 | Shipped `fablebook:canvas` message carries `search: window.location.search`; the four recorders derive `search` from `event.source.location.search` with a `data.search` fallback | ✓ VERIFIED | `assets/js/fablebook.js:8`; all four `canvas_browser_*` recorders contain `event.source && event.source.location && event.source.location.search`; `cmp -s assets/js/fablebook.js priv/static/fablebook.js` identical |
| 15 | README's stale `not-run` browser-lane statement is replaced with the `e2e` lane statement; operator makes no browser claim | ✓ VERIFIED | `README.md:118` |
| 16 | ADR 0005 lists the three implemented options and marks `on_mount`, `live_session_name`, `as` deferred; ADR 0020 has a dated Phase 26 amendment; ADR 0003 and ADR 0019 unchanged | ✓ VERIFIED | ADR 0005:16-17; ADR 0020:45; `git diff f0fbad9..HEAD -- docs/adr/0003-* docs/adr/0019-*` empty |
| 17 | `test/contract/docs_drift_test.exs` fails on a seeded doc/host divergence, passes on the real pair, and asserts the ADR 0005/0020 content | ✓ VERIFIED | Test passes 10/10; `merge_documented?/2` returns false when the fence is absent (#182 hardening) |
| 18 | The docs use `GLOSSARY.md` vocabulary; no Scenario is called a variant or variation | ✓ VERIFIED | grep of README, usage-rules, ADR 0005, ADR 0020 for variant/variation/sandbox → none |
| 19 | The loaded stylesheet's href ends with `/dev/fablebook/assets/css-<current_hash>` and has parsed rules | ✓ VERIFIED | Proof assertion `:136-139`; e2e passed |
| 20 | Vanilla's chrome selectors win over the host's own CSS for the computed values, asserted as computed values not source presence | ✓ VERIFIED | Proof uses `getComputedStyle` for every value and asserts the digest href source; e2e passed |
| 21 | FablebookCanvas mounts on the real `#canvas-screen`; the parent receives a ready message whose screen matches `#book-canvas`'s `data-screen` | ✓ VERIFIED | Hook on `#canvas-screen` (`book_live.ex:976-977`); proof `assert_canvas_mounts/1` asserts message screen == data-screen; e2e passed |
| 22 | FablebookCopyScenario mounts on `#scenario-copy-action`; a click produces a terminal outcome (stuck `aria-busy` is failure) | ✓ VERIFIED | Proof `assert_copy_hook_mounts/1` waits for `.scenario-copy-success, .scenario-copy-failure`; e2e passed |
| 23 | FablebookJourneySteps mounts on `#journey-steps`; the selected Step's `h3` receives focus (hook-only effect) | ✓ VERIFIED | Proof `assert_journey_hook_mounts/1` waits for `document.activeElement === document.querySelector("#journey-step-1 h3")`; e2e passed |
| 24 | Empty, loading, partial and error states inherit the approved Phase 25 contract; this phase adds no state copy | ✓ VERIFIED | Shipped CSS/JS copy unchanged (PR #181 only added `.unavailable-page`/`.unavailable-state h1` styling and restored the approved curly apostrophe; no new state copy) |
| 25 | **Backstop:** the sidebar scrolls independently at short viewports and the page has no horizontal overflow at 320px | ⚠️ INSUFFICIENT_SPEC | `verification: backstop`; e2e runs desktop viewport; no held-out test or directly observed behavior — see Human Verification 1 |
| 26 | **Backstop:** zero, one, or many Books/Journeys/Scenarios render in the same sidebar and overview structures with a single current-selection cue | ⚠️ INSUFFICIENT_SPEC | `verification: backstop`; no test renders all cardinalities — see Human Verification 2 |
| 27 | **Backstop:** long Book/Journey/Scenario/component/Step names wrap without truncation or widening the page | ⚠️ INSUFFICIENT_SPEC | `verification: backstop`; no browser test feeds long names — see Human Verification 3 |
| 28 | **Backstop:** expired-token, render-failure, timeout and memory-limit states render the documented headings and copy | ⚠️ INSUFFICIENT_SPEC | `verification: backstop`; error-panel copy is code-present (`book_live.ex:1777-1789`) but unasserted and unvisited by the proof — see Human Verification 4 |

**Score:** 24/28 truths verified (0 present, behavior-unverified; 4 insufficient-spec backstops)

### Deferred / Accepted Review Items (not phase-goal gaps)

| Item | Disposition | Evidence |
|------|-------------|----------|
| WR-03: vanilla catalog and workbench routes live in different `live_session`s (sidebar `patch` becomes a remount) | Deferred — the macro workbench route/session design; does not break any phase success criterion | `26-REVIEW.md` WR-03; README documents the hand-wired session; all routes reachable and proved |
| WR-02: operator dev reloader registers a compiler callback on every request | Deferred — predates Phase 26; robustness item, not a phase-goal claim | `26-REVIEW.md` WR-02 |
| Vanilla fixture lacks the host-owned mobile `Browse`/`Attrs` disclosure JS | Accepted — the approved 26-UI-SPEC assigns the disclosures to the host and README says so; vanilla is the desktop e2e host | `26-UI-REVIEW.md` Pillar 6 warning; `26-UI-SPEC.md:213-217` |
| IN-02 (recorder duplication), IN-03 (test secret_key_base), IN-04 (multi-alias guard) | Accepted Info — no goal impact | `26-REVIEW.md` Info |

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` | Single browser proof: computed chrome, three hook mounts, zero errors | ✓ VERIFIED | `@moduletag browser: :chromium`, `async: false`, no `Process.sleep`/`setTimeout`/`assert_screenshot`; 2 tests, both pass in e2e |
| `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` | Env-gated journey fixture + session MFA | ✓ VERIFIED | `put_session` gated on `FABLEBOOK_E2E=1`; `session/1` returns the five keys |
| `hosts/vanilla/test/support/e2e_js_logger.ex` | Console/page-error recorder into a named Agent | ✓ VERIFIED | `@behaviour PlaywrightEx.JsLogger`; `log(:error,...)` updates `VanillaWeb.E2e.Errors` and delegates |
| `hosts/vanilla/assets/js/app.js` | Shipped-global merge, no local hook object | ✓ VERIFIED | Line 32 |
| `hosts/operator/priv/static/assets/app.js` | Shipped-global merge, host behavior kept | ✓ VERIFIED | Line 190 |
| `hosts/operator/lib/operator_host.ex` | Nonce assign, two asset routes, host layout | ✓ VERIFIED | Lines 64-77, 144-145 |
| `hosts/operator/storybook/operator_book.ex` | Session keys `asset_base`, `csp_nonce_assign_key`, `csp_nonce` | ✓ VERIFIED | Lines 142-144 |
| `hosts/operator/priv/static/assets/app.css` | Host base/preview/error/reduced-motion only | ✓ VERIFIED | No chrome root selectors |
| `test/contract/host_asset_consumption_test.exs` | ASSET-07 drift guard with seeded negative control | ✓ VERIFIED | 3 passed |
| `test/contract/docs_drift_test.exs` | ASSET-09 docs-to-host drift guard | ✓ VERIFIED | 10 passed |
| `assets/js/fablebook.js` / `priv/static/fablebook.js` | Message `search` restored; byte-identical copy | ✓ VERIFIED | Line 8; `cmp` identical |
| `README.md` / `usage-rules.md` | Shipped path, merge, three options | ✓ VERIFIED | README:121-133; usage-rules:5-10 |
| `docs/adr/0005-...md` / `docs/adr/0020-...md` | Implemented/deferred options; dated Phase 26 amendment | ✓ VERIFIED | ADR 0005:16-17; ADR 0020:45 |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `lib/fablebook/book_live.ex` | `assets/js/fablebook.js` | BookLive emits the classic non-deferred script; `window.FablebookHooks` exists before the deferred host `app.js` | ✓ WIRED | Hooks mount (proves the global was set at LiveSocket construction); e2e passed |
| `hosts/vanilla/lib/vanilla_web/router.ex` | `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` | `:browser` puts `journey_previews`; `:vanilla_workbench` session MFA carries it + book/asset_base/nonce keys | ✓ WIRED | Journey route renders `#journey-steps` and the hook focuses the Step `h3` |
| `hosts/vanilla/config/test.exs` | `hosts/vanilla/test/support/e2e_js_logger.ex` | `playwright: [js_logger: VanillaWeb.E2e.JsLogger]`; Agent started in `test_helper.exs` | ✓ WIRED | Error collection asserted empty |
| `hosts/operator/lib/operator_host.ex` | `lib/fablebook/book_live.ex` | session carries `asset_base` + `csp_nonce`; BookLive emits digest link/script | ✓ WIRED | Catalog HTML contains both digest URLs with the header nonce |
| `hosts/operator/priv/static/assets/app.js` | `assets/js/fablebook.js` | spreads `window.FablebookHooks` instead of defining hooks | ✓ WIRED | Contract test |
| `hosts/operator/priv/static/assets/app.css` | `priv/static/fablebook.css` | chrome removed from host; served by shipped link | ✓ WIRED | No chrome selectors in host CSS |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| Browser proof computed styles | `getComputedStyle(...)` | Live DOM styled by the shipped digest stylesheet | Yes — asserts digest href + parsed rules | ✓ FLOWING |
| Canvas ready message | `window.__fablebookMessages` | `FablebookCanvas` hook `postMessage` from the real iframe document | Yes — screen matches `#book-canvas` data-screen | ✓ FLOWING |
| Console/page errors | `VanillaWeb.E2e.Errors` Agent | `PlaywrightEx` console/pageerror events | Yes — asserted empty after the run | ✓ FLOWING |
| Operator catalog digest URLs | catalog HTML | `Fablebook.Assets.current_hash/1` | Yes — asserted in `operator_host_test.exs` | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Contract + docs + install + asset-drift + canvas-claims | `mix test test/contract/host_asset_consumption_test.exs test/contract/docs_drift_test.exs test/fablebook/install_docs_test.exs test/contract/asset_drift_test.exs test/planning/canvas_claims_test.exs` | 25 passed | ✓ PASS |
| Vanilla host suite | `bin/verify_vanilla_host` | 46 passed, 8 excluded; hex audit clean | ✓ PASS |
| Operator host suite | `bin/verify_operator_host` | 29 passed; prod verification passed | ✓ PASS |
| Browser `e2e` lane (local) | `PORT=4017 bin/verify_e2e` | 8 passed, 46 excluded (the one CSP console line is the intentional fidelity positive control, not the new proof) | ✓ PASS |
| Hosted `e2e` receipt (#181) | `gh run view 50619078223` | `e2e: success`; all jobs success | ✓ PASS (hosted) |

### Probe Execution

No `scripts/*/tests/probe-*.sh` probes exist for this phase; the `e2e` lane is the browser proof and was run both locally and hosted. Not applicable.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| ASSET-07 | 26-01, 26-02 | Both hosts consume the shipped assets with no hand-written copy; a drift test fails on a divergent copy | ✓ SATISFIED | Merge lines in both hosts, no local hook objects, `host_asset_consumption_test.exs` 3 passed incl. seeded control; both host suites green |
| ASSET-08 | 26-01 | In the existing `e2e` lane a fresh host renders a styled catalog, all three hooks mount, zero console/page errors; hosted exact-head receipt | ✓ SATISFIED | Local e2e 8 passed; hosted runs 50614551650 and 50619078223 `e2e: success` |
| ASSET-09 | 26-03 | ADR 0005/0003/0019 record the delivery decision; README and usage-rules match the shipped path and options | ✓ SATISFIED | ADR amendments present; `docs_drift_test.exs` + `install_docs_test.exs` pass |

No orphaned Phase 26 requirements: REQUIREMENTS.md maps exactly ASSET-07/08/09 to Phase 26 and all three plans declare them.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| — | — | No `TBD`/`FIXME`/`XXX` debt markers in any phase-modified file | ℹ️ Info | None |
| — | — | No placeholder/stub/empty-implementation patterns in the proof or host changes | ℹ️ Info | None |
| `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` | 30 | `search` recorder omits the `\|\| data.search` fallback the four sibling recorders carry (IN-02) | ℹ️ Info | Harmless (the message now carries `search`); duplication noted |
| `hosts/vanilla/config/test.exs` | 9 | Committed test-only `secret_key_base` (IN-03) | ℹ️ Info | Standard `phx.new` test pattern; server binds 127.0.0.1 |

### Human Verification Required

1. **320px sidebar and horizontal overflow**
   **Test:** Open the fresh `hosts/vanilla` catalog at a 320px-wide viewport and scroll the sidebar.
   **Expected:** The sidebar scrolls independently and the page has no horizontal overflow.
   **Why human:** The e2e proof runs the desktop viewport; `verification: backstop`, no held-out test (insufficient_spec).

2. **Zero/one/many cardinality**
   **Test:** Render a host with zero, one, and many Books/Journeys/Scenarios.
   **Expected:** The same sidebar/overview structures with a single current-selection cue.
   **Why human:** No automated test renders all three cardinalities; `verification: backstop` (insufficient_spec).

3. **Long-name wrapping**
   **Test:** Render long Book/Journey/Scenario/component/Step names.
   **Expected:** Names wrap without truncation or widening the page.
   **Why human:** `overflow-wrap: anywhere` is present but no browser test feeds long names; `verification: backstop` (insufficient_spec).

4. **Typed error-state copy**
   **Test:** Trigger expired-token, render-failure, render-timeout and memory-limit states.
   **Expected:** Each renders its documented heading and copy.
   **Why human:** Copy is code-present (`book_live.ex:1777-1789`) but unasserted and unvisited by the proof; `verification: backstop` (insufficient_spec).

### Gaps Summary

No must-have is FAILED: no artifact is missing or a stub, no key link is broken, no blocker anti-pattern exists, and no truth is behaviour-present-but-unverified. The phase goal and all three requirements are met with re-run evidence plus hosted receipts.

The four open items are inherited Phase 25 UI-contract invariants that the approved `26-UI-SPEC` explicitly keeps as `verification: backstop` (the e2e proof runs the desktop viewport). They are non-inferable and unproven by this phase's evidence, so they are reported for human verification (`insufficient_spec`, held-out test recommended) rather than silently passed. No code change is implied; a held-out browser/property test would convert them to VERIFIED.

Bookkeeping: `ROADMAP.md:146` still shows Phase 26 as "In Progress" while REQUIREMENTS.md marks ASSET-07/08/09 Complete — the orchestrator should mark the phase complete once the human items are dispositioned.

---

_Verified: 2026-12-20T11:38:12Z_
_Verifier: Claude (gsd-verifier)_
