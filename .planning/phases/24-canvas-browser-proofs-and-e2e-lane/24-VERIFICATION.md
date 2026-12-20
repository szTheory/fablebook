---
phase: 24-canvas-browser-proofs-and-e2e-lane
verified: 2026-12-20T00:49:23Z
status: passed
score: "10/10 must-haves verified"
covered_files:
  - .github/workflows/ci.yml
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-01-PLAN.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-01-SUMMARY.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-02-PLAN.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-02-SUMMARY.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-03-PLAN.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-03-SUMMARY.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-04-PLAN.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-04-SUMMARY.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-05-PLAN.md
  - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-05-SUMMARY.md
  - README.md
  - bin/verify_e2e
  - docs/adr/0020-host-apps-dogfood.md
  - hosts/vanilla/README.md
  - hosts/vanilla/assets/js/app.js
  - hosts/vanilla/config/test.exs
  - hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex
  - hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex
  - hosts/vanilla/lib/vanilla_web/router.ex
  - hosts/vanilla/mix.exs
  - hosts/vanilla/mix.lock
  - hosts/vanilla/test/support/adversarial/probe.ex
  - hosts/vanilla/test/test_helper.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_csp_test.exs
  - lib/fablebook/book_live.ex
  - test/fablebook/book_live_csp_nonce_test.exs
covered_digest: "v4:sha256:509b772e01ad95407e6c411bd3f8f0b5f3f1d21259d16ce88dbe534a53b77d3a"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 24: Canvas browser proofs and e2e lane Verification Report

**Phase Goal:** A real browser on hosted CI shows that a Scenario's canvas on `hosts/vanilla` renders with the host's own CSS, fonts, CSP and hook, contains its failures and navigation, and every v0.16 `not-run` row now has an honest verdict.

**Verified:** 2026-12-20T00:49:23Z
**Status:** passed
**Code-head hosted run:** [50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412) (event `pull_request`, head `77521a420fd665a0b73546dd19daa5e7a6891c33`, conclusion `success`). The `e2e` job is [155984247736](https://github.com/szTheory/fablebook/actions/runs/50552380412/job/155984247736), 133 s, green. A final-head run [50561031525](https://github.com/szTheory/fablebook/actions/runs/50561031525) on head `5168dc6` was `in_progress` at verification time; its link belongs in the pull request description, not in a file inside the pull request.
**Re-verification:** No — initial verifier pass. The existing `24-VERIFICATION.md` was the plan-24-05 ledger with no `gaps:` section; its eight-row ledger is preserved below and each row was re-checked against the codebase.

**Mode note:** the ROADMAP marks Phase 24 `mvp`, but its goal is a verification outcome, not a user story. No User Flow Coverage table is created; inventing one would fabricate a user-facing flow this phase does not have.

## v0.16 not-run ledger

The eight rows are exactly the v0.16 audit's eight `not-run` rows (`v0.16-MILESTONE-AUDIT.md`, tech-debt item "Eight not-run rows"). Verdict vocabulary is only `pass`, `fail` and `not-run`. The verdicts below are unchanged from the plan-24-05 ledger; every row was re-checked and its evidence still holds. The current head's full browser lane was also re-run locally: `bin/verify_e2e` → `6 passed, 46 excluded`, `e2e verification passed`.

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A Scenario's canvas iframe on `hosts/vanilla` renders with the host's own CSS and font configuration (FIDEL-03). | pass | `canvas_browser_fidelity_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): parsed `app.css`, computed `text-lg`/`font-semibold` (18px/600), the host's configured sans stack on the canvas body, and zero `securitypolicyviolation` on a clean load with a `script-src` positive control. |
| 2 | DOM-level isolation: a failing Scenario's typed panel and a mutating Scenario's styles and DOM stay in their own canvas document while the UI catalog and a sibling canvas stay live (FIDEL-04). | pass | `canvas_browser_containment_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): `[data-canvas-error][data-error-type="render_failed"]` and the counter/host-styled mutation stay in their own documents; the UI catalog and a live sibling page show neither. |
| 3 | Browser navigate/href interception: a same-origin link click and a form submit are absorbed and the canvas keeps its URL (FIDEL-05). | pass | `canvas_browser_navigation_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): both targets are intercepted, the canvas pathname is unchanged, and `#workbench-event-log` records the bounded paths. Interception landed in plan 24-03, so this row is not `fail`. |
| 4 | The `FablebookCanvas` hook mounts on `hosts/vanilla` and a canvas event reaches the signed-topic log (FIDEL-06). | pass | `canvas_browser_fidelity_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): the real `fablebook:canvas` ready `postMessage` names `browser_proofs`, and a plain `phx-click` reaches the log as `Event recorded: canvas_probe`; `canvas_browser_smoke_test.exs` also enters the frame and clicks. |
| 5 | Panel styling without operator CSS. | not-run | Out of scope per roadmap criterion 5: it needs a UI-SPEC and owner review, which this phase does not own. Not a browser-proof gap. |
| 6 | Visible workbench event log. | not-run | Out of scope per roadmap criterion 5: it needs a UI-SPEC and owner review. The log is read through `evaluate` on the existing hidden `#workbench-event-log`; no visible-region proof is claimed. |
| 7 | `bin/verify_operator_host` run locally. | pass | Hosted core partition 3 in [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): hosted core partition 3; local superseded. FIDEL-08 accepts a hosted link, so the local run is not re-claimed. |
| 8 | One-reload observation: `iframe#book-canvas[src]` changes at most once after the initial render and then stays stable. | pass | `canvas_browser_reload_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): a context-level `MutationObserver` records distinct `src` values; at most two (initial plus the token-signed reload), and the list does not grow on the second product-signal read. |

### Row notes

- **Font proof on vanilla (row 1).** Vanilla ships no `@font-face` and no font file. The FIDEL-03 font proof is therefore the host's configured sans stack on the canvas body; a font-file proof is `not-run` on vanilla with that reason. Do not read row 1 as a font-file pass.
- **Rows 5 and 6.** Both remain `not-run` and are out of scope for this phase per roadmap criterion 5. They are not converted into human items or passes.
- **Row 7.** The operator-host check now runs hosted on core partition 3, so the historical local invocation is superseded rather than repeated. FIDEL-08 accepts the hosted link. `bin/verify_ci_hosts core` invokes `bin/verify_operator_host`, and the `core` matrix runs it on every partition including 3.
- **Row 3.** The honest default without the hook change was `fail`; plan 24-03 added the capture-phase interception and the `fablebook_navigate` clause, and the browser proof passes on the code-head run.

### Out-of-scope and not-run

- Panel styling without operator CSS (row 5) and the visible workbench event log (row 6) stay `not-run` for the roadmap criterion-5 reason above.
- A font-file proof on vanilla is `not-run`; vanilla has no `@font-face` or font file.
- The operator host's full parent status protocol on vanilla (`#canvas-status`) is intentionally absent; the vanilla workbench has no consumer. This is a recorded vanilla gap, not a regression, and it is not a pass.
- A global stylesheet-leak proof for Scenario inline `<style>` is out of scope (it needs a nonce mechanism or a CSP exception).

## Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| T1 | FIDEL-03: a real browser on `hosts/vanilla` sees the host's parsed `app.css`, the `browser_proofs` h1's computed `text-lg`/`font-semibold` (18px/600), the host sans stack on the canvas body, and zero `securitypolicyviolation` on a clean load. | ✓ VERIFIED | `canvas_browser_fidelity_test.exs:42-99`; hosted run 50552380412; current-head local e2e lane `6 passed`. |
| T2 | FIDEL-03 positive control: a nonce-less inline script is blocked and recorded, so the collector observes enforcement rather than an empty array. | ✓ VERIFIED | `canvas_browser_fidelity_test.exs:244-276`; the lane logs the expected `script-src` violation and the test asserts it. |
| T3 | FIDEL-04: a failing Scenario's typed `render_failed` panel and a mutating Scenario's styles/DOM stay in their own canvas document; the UI catalog parent and a live sibling canvas keep responding. | ✓ VERIFIED | `canvas_browser_containment_test.exs:34-173`; parent absence checks, second-page sibling/failing pages, connected LiveSockets. |
| T4 | FIDEL-05: a same-origin link click and a form submit are absorbed, the iframe keeps its URL path, and the signed-topic log records `Would navigate to /somewhere` and `/submitted`. | ✓ VERIFIED | `canvas_browser_navigation_test.exs:28-55`; `canvas_url_path/1` compares the canvas document pathname before/after. |
| T5 | FIDEL-06: the real `FablebookCanvas` hook posts `fablebook:canvas` ready with `screen: "browser_proofs"` and a signed `search`, and a plain `phx-click` reaches the signed-topic log as `Event recorded: canvas_probe`. | ✓ VERIFIED | `hosts/vanilla/assets/js/app.js:28-101`; `canvas_browser_fidelity_test.exs:101-133`; `lib/fablebook/book_live.ex:210-220`. |
| T6 | FIDEL-07: exactly one `e2e` job runs the browser proofs on hosted CI in a digest-pinned container, is in `ci-gate.needs`, `ci.yml` is ≤250 lines with exactly 3 workflows, SHA-pinned external actions and `timeout-minutes` on every job. | ✓ VERIFIED | `.github/workflows/ci.yml:178-200` (image digest `sha256:2f05f8a7…8768f`, `timeout-minutes: 20`, `needs` includes `e2e`); `ci.yml` is 239 lines; 3 workflow files; `ci_shape_test` + `ci_scripts_test` pass. |
| T7 | FIDEL-07: the exact-head run's e2e duration, longest job, critical path and queue are measured and recorded, and `CI-PERFORMANCE.md` carries a dated entry. | ✓ VERIFIED | `evidence/24-e2e-receipt.md:13-49` (e2e 133 s, critical path 363 s floor (1), queue ~24 s, gate 394 s); `.planning/CI-PERFORMANCE.md:16-33`. |
| T8 | FIDEL-08: a verification ledger lists each of v0.16's eight `not-run` rows as `pass` with a hosted run link, `fail`, or `not-run` with a reason; nothing is `pass` that did not run. | ✓ VERIFIED | The `## v0.16 not-run ledger` above: eight rows, statuses `pass`/`not-run`, every pass cites run 50552380412. |
| T9 | The normal host suite stays Node-free when `FABLEBOOK_E2E` is unset, so core partitions do not launch Playwright. | ✓ VERIFIED | `hosts/vanilla/test/test_helper.exs:1-6` excludes `:browser` and starts the supervisor only under `FABLEBOOK_E2E=1`; `hosts/vanilla/config/test.exs:5-21` gates `server:` and the Playwright config. Local run without the gate: 28 passed. |
| T10 | The nonce CSP is a runtime no-op when the gate is off, replaces the stock header when on, matches the inline theme script nonce, and the library dead render adopts a host-assigned nonce or nil. | ✓ VERIFIED | `browser_csp.ex:12-30`; `router.ex:13-15,45`; `root.html.heex:11`; `book_live.ex:1092`; `canvas_csp_test.exs` (3 passed) and `book_live_csp_nonce_test.exs` pass. |

**Score:** 10/10 truths verified (0 present, behavior-unverified). The browser behaviours are exercised by tests on the hosted code-head run and by the current head's local e2e lane, so no truth rests on symbol presence alone.

## Required Artifacts

The `verify.artifacts` verb returned `total: 0` for every plan because the plans declare artifacts as bare path strings, which that verb does not parse. Each artifact was verified manually at all levels.

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs` | Browser smoke: frame entry, ready message, click | ✓ VERIFIED | 77 lines; waits on the real `fablebook:canvas` ready message, enters the frame, asserts `#canvas-screen`, dispatches a text-scoped click. Runs in the lane (6 passed). |
| `bin/verify_e2e` | Executable lane body, fail-closed | ✓ VERIFIED | Mode 100755, 42 lines; `set -euo pipefail`, `::error::` on failure, exact `playwright@1.64.1`, `cd … || exit 1` in both subshells, unsets root MIX vars, runs from `hosts/vanilla`. |
| `.github/workflows/ci.yml` | One digest-pinned e2e job, in gate, ≤250 lines | ✓ VERIFIED | 239 lines; `e2e` at 178-197, image digest at 183, `timeout-minutes: 20`, `ci-gate.needs` includes `e2e`; 3 workflows total. |
| `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex` | Gated nonce CSP plug | ✓ VERIFIED | 31 lines; no-op unless `FABLEBOOK_E2E=1`; assigns nonce; replaces header; keeps `frame-ancestors`/`base-uri`/`form-action`/`object-src`; no `'unsafe-inline'` in `script-src`. |
| `hosts/vanilla/test/vanilla_web/canvas_csp_test.exs` | Gate off/on header and nonce proof | ✓ VERIFIED | Passes in the host suite (3 passed as part of 28). |
| `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs` | FIDEL-03 and FIDEL-06 browser proof | ✓ VERIFIED | 287 lines; two tests; parsed stylesheet, computed utilities, font equality, zero violations, positive control, signed ready payload, canvas event log. |
| `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs` | FIDEL-05 browser proof | ✓ VERIFIED | 146 lines; link click and form submit absorbed; pathname unchanged; both log lines asserted. |
| `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs` | FIDEL-04 browser proof | ✓ VERIFIED | 261 lines; parent absence, counter mutation, sibling and failing second pages. |
| `hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs` | Row 8 one-reload observation | ✓ VERIFIED | 158 lines; context-level `MutationObserver`, at most two distinct src values, no growth on the second product signal. |
| `hosts/vanilla/test/support/adversarial/probe.ex` | Test-only `browser_proofs` Scenario | ✓ VERIFIED | `browser_proofs/1` at lines 54-68 renders the host-styled h1, `Probe.probe mode="ok"`, link, form, `phx-click`, mutation target and `Counter`; `test/support` compiles only for `:test`. |
| `lib/fablebook/book_live.ex` | Dead-render nonce adoption and `fablebook_navigate` clause | ✓ VERIFIED | `assign_new(:csp_nonce, fn -> nil end)` at 1092; `fablebook_navigate` clause at 210-217 before the canvas catch-all, `is_binary(path)` guarded, calls `CanvasLog.navigation/2`. |
| `hosts/vanilla/assets/js/app.js` | Copied hook: ready, click/submit interception | ✓ VERIFIED | `FablebookCanvas` at 46-101; capture-phase listeners attached before ready and removed on destroy; excludes `phx-*`, `data-phx-link`, `download`, non-`_self`, modifier keys, non-http(s), cross-origin; same-document links skipped; `formaction` honoured; path+search logged. |
| `test/fablebook/book_live_csp_nonce_test.exs` | Dead-render adoption and nil | ✓ VERIFIED | Passes in the root focused suite (194 passed with contracts and install-docs). |
| `hosts/vanilla/README.md`, `docs/adr/0020-host-apps-dogfood.md` | Test-only wiring record and install/DX follow-up | ✓ VERIFIED | README lines 21-25, 54; ADR lines 34-43 record each item as a test-only fixture deviation and the install/DX follow-up. |
| `evidence/24-e2e-receipt.md`, `.planning/CI-PERFORMANCE.md` | Measured exact-head receipt and dated entry | ✓ VERIFIED | Receipt lines 13-49; CI-PERFORMANCE lines 16-33; same run id and timings. |

## Key Link Verification

The `verify.key-links` verb reported false for the conceptual links because it searches for the literal target path inside the source file. Each link was traced manually.

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `hosts/vanilla/test/test_helper.exs` | `hosts/vanilla/config/test.exs` | `FABLEBOOK_E2E` gates the Playwright supervisor, `:base_url` and `server: true` | ✓ WIRED | Both read `System.get_env("FABLEBOOK_E2E") == "1"`; unset excludes `:browser` and leaves the server off. |
| `hosts/vanilla/assets/js/app.js` | `lib/fablebook/book_live.ex` | `phx-hook="FablebookCanvas"` calls `announceCanvasState("ready", dataset.screen)` | ✓ WIRED | `app.js:47` registers the hook; `book_live.ex:942-943` emits `phx-hook="FablebookCanvas"` and `data-screen`. |
| `.github/workflows/ci.yml` | `bin/verify_e2e` | The e2e job's final run step | ✓ WIRED | `ci.yml:197` runs `bin/verify_e2e`. |
| `hosts/vanilla/lib/vanilla_web/router.ex` | `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex` | `pipeline :browser_csp` and `canvas_pipeline: :browser_csp` | ✓ WIRED | `router.ex:13-15` plugs `VanillaWeb.Plugs.BrowserCsp`; `router.ex:45` passes the pipeline to the mount. |
| `hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex` | `lib/fablebook/book_live.ex` | `assigns[:csp_nonce]` adopted by `assign_new` in `assign_defaults/2` | ✓ WIRED | `root.html.heex:11` renders `nonce={assigns[:csp_nonce]}`; `book_live.ex:1092` adopts the conn assign or nil. |
| `hosts/vanilla/assets/js/app.js` | `lib/fablebook/book_live.ex` | Capture-phase listener pushes `fablebook_navigate`; the clause calls `CanvasLog.navigation/2` | ✓ WIRED | `app.js:70,87` push the event; `book_live.ex:210-217` handles it before the catch-all. |
| `lib/fablebook/book_live.ex` | `canvas_browser_navigation_test.exs` | `record/2` broadcasts on the signed canvas topic; `#workbench-event-log` shows the text | ✓ WIRED | `book_live.ex:760-763` renders the log; the test waits for and reads it. |
| `canvas_browser_containment_test.exs` | `hosts/vanilla/test/support/adversarial/probe.ex` | `raises`, `browser_proofs`, `ok_control` fixtures | ✓ WIRED | The test loads the catalog and uses the `raises`/`ok_control` ids; the probe defines both plus `browser_proofs`. |
| `canvas_browser_reload_test.exs` | `lib/fablebook/book_live.ex` | `iframe#book-canvas` src observed by a page-level `MutationObserver` | ✓ WIRED | `book_live.ex:741` renders `id="book-canvas"`; the observer records its `src`. |
| `evidence/24-e2e-receipt.md` | `.planning/CI-PERFORMANCE.md` | Same run id and job timestamps | ✓ WIRED | CI-PERFORMANCE lines 18-33 cite run 50552380412 and the receipt; the receipt cites the same run. |

## Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `canvas_browser_fidelity_test.exs` | `document.styleSheets`, computed `fontSize`/`fontWeight`/`fontFamily` | The host's built `/assets/css/app.css` and the rendered `browser_proofs` h1 | Yes — parsed sheet with `cssRules.length > 0`; 18px/600; canvas body font equals the UI catalog body font | ✓ FLOWING |
| `canvas_browser_fidelity_test.exs` | `window.__fablebookMessages` | The real hook's `fablebook:canvas` ready `postMessage` (payload carries `search`) | Yes — `screen: "browser_proofs"`, `search` includes `fbt=` | ✓ FLOWING |
| `canvas_browser_fidelity_test.exs` | `#workbench-event-log` text | `phx-click="canvas_probe"` → canvas catch-all → `CanvasLog` → signed-topic broadcast → workbench log | Yes — `Event recorded: canvas_probe` | ✓ FLOWING |
| `canvas_browser_navigation_test.exs` | `#workbench-event-log` text and canvas pathname | `fablebook_navigate` push → `CanvasLog.navigation/2` → signed-topic broadcast | Yes — `Would navigate to /somewhere` and `/submitted`; pathname unchanged | ✓ FLOWING |
| `canvas_browser_containment_test.exs` | `[data-counter]`, `[data-mutation-target]`, `[data-canvas-error]` | The `browser_proofs` `Counter`/host-styled div and the `raises` Scenario's render failure | Yes — `count 1` in the canvas, zero in the parent; `render_failed` only in the failing page | ✓ FLOWING |
| `canvas_browser_reload_test.exs` | `window.__fablebookCanvasSrc` | The workbench's `iframe#book-canvas` `src` attribute mutations | Yes — initial unsigned path then token-signed `?fbt=` path; no further growth | ✓ FLOWING |

No static fallback, hardcoded literal, or mock stands in for a real source in these proofs.

## Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Full browser lane on the current head | `bin/verify_e2e` | `6 passed, 46 excluded`; `e2e verification passed` | ✓ PASS |
| Host suite stays Node-free with `FABLEBOOK_E2E` unset | `cd hosts/vanilla && MIX_ENV=test mix test test/vanilla_web/canvas_csp_test.exs test/vanilla_web/canvas_containment_test.exs test/vanilla_web/canvas_events_test.exs` | `28 passed`, `Excluding tags: [:browser]` | ✓ PASS |
| CI shape/scripts contracts, nonce adoption and install-docs drift | `MIX_ENV=test mix test test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs test/fablebook/book_live_csp_nonce_test.exs test/fablebook/install_docs_test.exs` | `194 passed` | ✓ PASS |
| e2e lane shape: one job, digest pin, gate membership, line cap, workflow count | `grep` on `ci.yml`; `awk 'END{print NR}'`; `ls .github/workflows` | 239 lines; `e2e` at 178; digest at 183; `needs` includes `e2e`; 3 workflows | ✓ PASS |
| Code-head hosted run is green | `gh run list --branch gsd/24-canvas-browser-proofs --limit 5` | run 50552380412 `success` on `77521a4`; run 50561031525 on `5168dc6` `in_progress` | ✓ PASS (code head); final head `not-run` yet |

## Probe Execution

N/A — no `scripts/*/tests/probe-*.sh` probe scripts exist for this phase, and the plans declare no shell probes. The word "probe" in this phase names the `Probe` fixture component, not an executable check.

## Test Quality Audit

| Test File | Linked Req | Active | Skipped | Circular | Assertion Level | Verdict |
|-----------|-----------|--------|---------|----------|-----------------|---------|
| `canvas_browser_smoke_test.exs` | FIDEL-07 | 1 | 0 (excluded by tag, run with `--only browser`) | No | Behavioral (ready message, frame entry, click) | ✓ PASS |
| `canvas_browser_fidelity_test.exs` | FIDEL-03, FIDEL-06 | 2 | 0 | No | Value/behavioral (parsed rules, computed px/weight, zero violations, positive control, signed payload, log text) | ✓ PASS |
| `canvas_browser_navigation_test.exs` | FIDEL-05 | 1 | 0 | No | Behavioral (pathname unchanged, two log lines) | ✓ PASS |
| `canvas_browser_containment_test.exs` | FIDEL-04 | 1 | 0 | No | Behavioral (parent absence, counter mutation, sibling/failing documents) | ✓ PASS |
| `canvas_browser_reload_test.exs` | Row 8 | 1 | 0 | No | Behavioral (distinct src list, no growth) | ✓ PASS |
| `canvas_csp_test.exs` | FIDEL-03 | 3 | 0 | No | Value (header text, nonce equality, stock header off) | ✓ PASS |
| `book_live_csp_nonce_test.exs` | FIDEL-03 | 2 | 0 | No | Value (adopted nonce, nil) | ✓ PASS |

**Disabled tests on requirements:** 0. The `@moduletag browser: :chromium` exclusion is the intended gate; `bin/verify_e2e` runs `mix test --only browser`, and `mix test` exits non-zero when no test matches, so the lane cannot pass with zero browser tests.
**Circular patterns detected:** 0.
**Insufficient assertions:** 0.

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| FIDEL-03 | 24-02, 24-03 | Browser asserts the host's real `app.css`/fonts apply and no `securitypolicyviolation` under the nonce CSP. | ✓ SATISFIED | Fidelity test + CSP tests + hosted run 50552380412; local lane 6 passed. |
| FIDEL-04 | 24-04 | Browser asserts a failing Scenario's panel and a mutating Scenario's styles/DOM stay in their own canvas document while the workbench and a sibling canvas respond. | ✓ SATISFIED | Containment test; hosted run; local lane. |
| FIDEL-05 | 24-03 | Browser clicks a link and submits a form; the iframe keeps its URL and the log records `Would navigate to /x`. | ✓ SATISFIED | Navigation test; hosted run; local lane. |
| FIDEL-06 | 24-03 | Browser asserts the `FablebookCanvas` hook mounts and a canvas event reaches the signed-topic log. | ✓ SATISFIED | Fidelity test second case; hook in `app.js`; hosted run; local lane. |
| FIDEL-07 | 24-01, 24-05 | One `e2e` job runs FIDEL-03..06 on hosted CI in a pinned container, in `ci-gate.needs`; `ci.yml` ≤250 lines, 3 workflows, SHA pins, timeouts; critical path measured. | ✓ SATISFIED | `ci.yml` 239 lines, digest pin, gate needs; `ci_shape_test`/`ci_scripts_test` pass; receipt and CI-PERFORMANCE entry. |
| FIDEL-08 | 24-05 | A ledger lists each v0.16 `not-run` row as `pass` with a hosted link, `fail`, or `not-run` with a reason; nothing unrun is `pass`. | ✓ SATISFIED | The eight-row ledger above; every `pass` cites run 50552380412; rows 5-6 are `not-run` with reasons. |

**Orphaned requirements:** none. REQUIREMENTS.md maps only FIDEL-03 through FIDEL-08 to Phase 24, and every ID appears in at least one plan's `requirements` field.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| — | — | No `TBD`/`FIXME`/`XXX` in any phase-modified file | — | Debt-marker gate clean. |
| — | — | No empty implementations, hardcoded-empty rendered data, or placeholder returns in the browser tests or hook | — | The fixtures are test-only by design (T-24-08), not stubs. |
| `hosts/vanilla/assets/js/app.js` | 38-39 | `catch (_error)` around `postMessage` | ℹ️ Info | Deliberate: a parent that is gone keeps its own loading status; the review accepted it. |
| console output | — | `unknown hook found for "FablebookCopyScenario"` | ℹ️ Info | Pre-existing and unrelated to this phase; it does not fail any test. The expected `script-src` positive-control violation is the proof of enforcement. |

No 🛑 Blocker and no ⚠️ Warning anti-patterns. No gate, lane, job, test or coverage item was removed or weakened.

## Decision Coverage

Decision coverage: not evaluated — `check.decision-coverage-verify` skipped with reason "no trackable decisions". `24-CONTEXT.md` has no `<decisions>` block with trackable entries, so there is no count to report.

## Human Verification

N/A — this is a verification/CI infrastructure phase with no user-facing elements. All acceptance criteria are verified programmatically by the browser lane, the host suite and the CI contracts. No truth is ⚠️ PRESENT_BEHAVIOR_UNVERIFIED: every browser behaviour is exercised by a test on the hosted code-head run and re-run locally on the current head. Rows 5 and 6 are `not-run` by roadmap criterion 5, not deferred human checks.

## Recorded Deviations

These are recorded, not re-litigated:

- **`@moduletag browser: :chromium`** — the pinned runner validates the `:browser` tag as an engine value and rejects `true`; `:chromium` is the package default and `--only browser` still selects the module.
- **`Frame.click/3` is text-scoped inside the frame** — the 2-arity `click/2` ignores `conn.within`, so the tests use the text-scoped form.
- **The canvas loads twice** (unsigned dead render, then re-signed on connect); the ready payload carries its own `search` so the signed document is identified, and the tests wait for the signed ready before interacting.
- **Vanilla has no `@font-face`** — the font proof is the host's configured sans stack; a font-file proof is `not-run` on vanilla.

## Residual Notes

- **Final-head hosted receipt.** The cited hosted run predates the review-fix commits `3843a1c`, `5104070` and `5168dc6`. The current head (`5168dc6`) passes the full browser lane locally (`6 passed, 46 excluded`), and the final-head hosted run `50561031525` was in progress at verification time. Its link belongs in the pull request description; it is not a gap in the phase implementation.
- **CR-01 regression coverage.** The review's CR-01 fix (same-document links skipped, `pathname + search` logged, `formaction` honoured) is present in `app.js` and exercised by the existing navigation proof, but no dedicated fragment/query-bearing regression case was added. This is an ℹ️ Info hardening note, not a phase-goal gap.
- **IN-05 reload assertion.** `canvas_browser_reload_test.exs` asserts `length(first) <= 2`; the disposition accepted this because the test also asserts the last value's canvas path and no growth. A zero-change observation cannot pass vacuously because the canvas must render and the last value must match the canvas path.
- **Pre-existing console error.** `FablebookCopyScenario` is emitted by the library but not registered by vanilla; the phase's install/DX follow-up records the missing shipped hook registration.

## Gaps Summary

No gaps. The phase goal is achieved in the codebase: the browser proofs exist, are wired into the one digest-pinned `e2e` job in `ci-gate.needs`, passed on hosted CI at the code head, and pass on the current head locally; the eight v0.16 `not-run` rows have honest verdicts with hosted evidence, and the two out-of-scope rows stay `not-run` with reasons.

---

_Verified: 2026-12-20T00:49:23Z_
_Verifier: Claude (gsd-verifier)_
