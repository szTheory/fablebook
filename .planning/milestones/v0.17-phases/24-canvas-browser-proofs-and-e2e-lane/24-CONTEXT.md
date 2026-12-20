# Phase 24: Canvas browser proofs and e2e lane - Context

**Gathered:** 2026-12-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Prove in a real browser, on hosted CI, that a Scenario's canvas on `hosts/vanilla` renders with the host's own CSS and font configuration, raises no `securitypolicyviolation` under a nonce CSP, mounts the `FablebookCanvas` hook, delivers a canvas event to the signed-topic log, contains a failing Scenario's typed panel and a mutating Scenario's styles and DOM, and absorbs link clicks and form submits without leaving the iframe. Ship it as one `e2e` job in `ci.yml` inside the digest-pinned Playwright container. Close v0.16's eight `not-run` rows in a ledger with honest verdicts. Requirements: FIDEL-03, FIDEL-04, FIDEL-05, FIDEL-06, FIDEL-07, FIDEL-08. Runner, pins and host-only placement are already decided by the ADR 0011 Phase 23 amendment; this phase does not re-open them.

</domain>

<decisions>
## Implementation Decisions

### E2E lane
- One `e2e` job in `.github/workflows/ci.yml`, `runs-on: ubuntu-24.04`, `timeout-minutes: 20` (the image pull and host build are unmeasured; a 15-minute cap is too tight for a first hosted run) — **Reversibility:** costly — changing the lane shape later means re-pinning the image, re-measuring the critical path and re-running the hosted receipt.
- `container.image` is the digest-only reference `mcr.microsoft.com/playwright@sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f`, with the tag in a comment; the full tag-plus-digest reference is 127 characters and `ci_shape_test` caps lines at 120. Re-confirm the digest before pinning.
- The job body is checkout, `./.github/actions/setup`, then one `bin/verify_e2e` script. No new `.github/` file; the script lives in `bin/`.
- Append `e2e` to `ci-gate.needs`. The contract derives the expected needs set from every non-schedule job, so this edit needs no contract-test change.
- The pinned image has no `make`/`gcc`. Add a `build-essential` install step (the image runs as root, so no `sudo`) so `lazy_html` can build if the precompiled download misses; give the job its own cache key or disable the `_build` restore, because a container workspace path differs from the host runner's.
- `bin/verify_e2e` is mode 100755, `set -euo pipefail`, unsets `MIX_EXS`/`MIX_LOCKFILE`/`MIX_DEPS_PATH`/`MIX_BUILD_PATH`/`FABLEBOOK_FLOOR`, and runs from `hosts/vanilla`: `mix deps.get --check-locked`, `mix assets.setup`, `mix assets.build`, npm `playwright@1.64.1` into `assets/node_modules`, then `mix test --only browser --warnings-as-errors`. A missing `node`, missing browser executable or failed compile exits non-zero and prints `::error::`.
- `hosts/vanilla/config/runtime.exs` overrides the endpoint port from `PORT` unconditionally, so `bin/verify_e2e` exports a fixed `PORT` and builds `:phoenix_test, :base_url` from it.

### Test harness
- `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}` is added to `hosts/vanilla/mix.exs` only, with the resulting `hosts/vanilla/mix.lock` update. The root `mix.exs`, `mix.lock`, `mix.floor.lock` and the dependency budget stay untouched.
- Browser tests carry `@moduletag :browser`. `hosts/vanilla/test/test_helper.exs` starts `ExUnit.start(exclude: [:browser])` and starts `PhoenixTest.Playwright.Supervisor` plus sets `:phoenix_test, :base_url` only when `FABLEBOOK_E2E=1`. `config/test.exs` sets `server:` from the same variable.
- This exclusion is load-bearing: `bin/verify_vanilla_host` runs the whole host suite from core partition 2, and would otherwise launch a browser with no Node.
- `mix hex.audit` in `bin/verify_vanilla_host` now scans the new test-only lock entries; the phase must show it green.

### Nonce CSP on vanilla
- Add a `:browser_csp` pipeline and pass `canvas_pipeline: :browser_csp` on the single existing `fablebook "/fablebook", VanillaWeb.Storybook` mount line, using the macro's real `canvas_pipeline` option. The plug is a runtime no-op unless `FABLEBOOK_E2E=1`, so the dev host and the normal host suite keep Phoenix's stock CSP.
- The plug must `assign(conn, :csp_nonce, nonce)`; the operator precedent generates a nonce but never assigns it, so copying it alone leaves the layout without a nonce. The directive set keeps `frame-ancestors 'self'` and `base-uri 'self'`, allows the LiveView socket via `connect-src`, and carries `script-src`/`style-src` with the nonce. The inline theme script in `root.html.heex` carries `nonce={assigns[:csp_nonce]}`.
- The mount line keeps the `fablebook "/fablebook", VanillaWeb.Storybook` prefix so `canvas_containment_pins_test.exs` still matches one mount and no canvas route. Do not wrap the mount in a compile-time `if`; that would make the pin count two.
- `README.md` quotes the router block and `test/fablebook/install_docs_test.exs` requires the fence to match the real file, so the README fence and its prose change in the same PR as the router. `hosts/vanilla/README.md`'s hand-wired diff list gains the new plug, pipeline, nonce, hook and test config.
- ADR 0020 calls vanilla "literal `phx.new` output"; this test-only wiring needs a dated amendment section recording it. The amendment records a fixture deviation, not a lowered gate.

### Hook and status
- Copy `FablebookCanvas` and `announceCanvasState` from the operator host into `hosts/vanilla/assets/js/app.js`, merged into the existing hooks object. This is ADR 0018 copy-paste; a library-shipped hook asset is a later installer/DX change.
- FIDEL-06's hook-mount evidence is the real `fablebook:canvas` ready `postMessage` recorded by a page-level init script, not a test-only DOM attribute. Do not port the operator's full parent status protocol; the vanilla workbench has no `#canvas-status` consumer, and leaving it absent is a known vanilla gap, not a regression.
- The library emits `phx-hook="FablebookCanvas"` but ships no registration, so an adopter must copy it or run the installer. Record this as an install/DX follow-up; do not build the installer wiring in this phase.

### Navigation interception (new product behavior)
- FIDEL-05 requires the canvas to absorb a plain link click and a form submit. Today nothing intercepts them, so the honest verdict without this change is `fail`. The hook gains a capture-phase listener on its own element for same-origin anchors and forms, calling `preventDefault()` and `pushEvent("fablebook_navigate", %{path: ...})`.
- The listener excludes `phx-click`, `phx-submit`, `data-phx-link`, `download`, `target`, modifier-key clicks and non-http(s) schemes, so LiveView's own bindings are untouched and nothing is double-logged.
- The listener attaches in `mounted/0` and is removed in `destroyed/0`; it must not leak on canvas re-render.
- The server clause goes immediately before the canvas catch-all at `lib/fablebook/book_live.ex:211`; anywhere later is unreachable and logs `Event recorded: fablebook_navigate` instead of `Would navigate to /x`. It calls the existing `CanvasLog.navigation/2`.
- A test-only navigation Scenario supplies a same-origin `<a href>` and a `<form action>`; none exists today.

### Isolation and reload proofs
- FIDEL-04 needs a test-only mutating Scenario. Under the nonce CSP an inline `<style>` is blocked, so mutation uses a host class with a distinctive computed style plus the existing `Counter` DOM mutation. The failing Scenario reuses the existing `raises` fixture.
- The "sibling canvas" is a second page opened at another canvas URL, because the workbench renders one canvas iframe and the vanilla book configures no journey previews.
- Row 8 ("one-reload observation") is proved by a page-level `MutationObserver` on `iframe#book-canvas[src]`: at most one change after the initial render, then stable.

### Fidelity evidence
- FIDEL-03 asserts the CSP response shape, a parsed `app.css` stylesheet, a known utility's computed style (`text-lg`/`font-semibold` on the Header `h1`), and the host's configured sans stack on the iframe body.
- Vanilla ships no `@font-face` and no font file. Asserting the host's configured stack is the honest "fonts applied" proof on vanilla; a font-file proof belongs to `hosts/operator` and is recorded `not-run` on vanilla with that reason. Do not claim a font-file pass.
- The `securitypolicyviolation` collector is a page-level init script installed before navigation, reading the iframe's own `contentWindow` array. A positive control injects a nonce-less inline script and asserts a violation, proving the listener observes the CSP rather than an empty array. `bypass_csp` is never set.

### Ledger
- The ledger is `24-VERIFICATION.md`, following the phase-ledger convention. The v0.16 audit is historical and is not rewritten; the v0.17 milestone audit and the PR description cross-reference it.
- Rows 1, 2, 3, 4 and 8 are `pass` only with the hosted e2e run link; row 3 is `fail` if interception does not land; rows 5 (panel styling) and 6 (visible event log) stay `not-run` as out of scope per roadmap criterion 5. Row 7 (`bin/verify_operator_host` run locally) is `pass` annotated "hosted core partition 3; local superseded", because the check now runs hosted and FIDEL-08 accepts a hosted link.
- A file inside the PR cannot cite its own final-head run: cite the code-head e2e run and put the final-head link in the PR description.

### Flakiness and honesty
- Forbidden: `Process.sleep`, fixed `setTimeout` waits, `async: true`, screenshot diffs, text-only selectors where an id exists. Use `wait_for_function`/`wait_for_selector` and product ready signals.
- A check that did not run is `not-run`, never `pass`. A red `e2e` job fails `ci-gate`; `continue-on-error`, `|| true` and `if: false` are contract-forbidden.

### Decided autonomously
- [CI] Q: "Shard the e2e job?" → Selected: "No; one job" — a matrix would duplicate the image pull and host compile for four proofs
- [CI] Q: "Cache node_modules?" → Selected: "No; one exact package install is seconds and a cache adds stale-version risk" — removing a cache is local and cheap
- [CI] Q: "Which ExUnit tag?" → Selected: ":browser with --only browser" — the tag name is internal and reversible
- [CI] Q: "Where does the e2e script live?" → Selected: "bin/verify_e2e" — `ci_shape_test` forbids a new `.github/` file and the line budget is tight
- [Harness] Q: "Separate MIX_ENV for e2e?" → Selected: "No; FABLEBOOK_E2E=1 gates the test env" — a new env would need its own config and dep resolution
- [Hook] Q: "Test-only mount attribute or real postMessage?" → Selected: "Real postMessage via init script" — a test-only attribute proves nothing about the product
- [Ledger] Q: "New milestone-level ledger file or the phase verification file?" → Selected: "24-VERIFICATION.md" — follows the phase-ledger convention and archives with the phase

### Claude's Discretion
- Exact assertion wording, selector choices and the order of the four browser proof modules.
- Whether the mutating Scenario lives in `storybook/` or `test/support/adversarial/`; it must be available to the browser test and must not ship in prod.
- The exact `connect-src` origins for the LiveView socket in the test CSP.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `lib/fablebook/router.ex:31,158` already supports `canvas_pipeline:`, with a test at `test/fablebook/router_canvas_test.exs:144`.
- `CanvasLog.navigation/2` and its `"Would navigate to "` text already exist (`lib/fablebook/canvas_log.ex:32,62`).
- The canvas catch-all `handle_event/3` records and broadcasts on the signed topic (`lib/fablebook/book_live.ex:211`), and the workbench receives it (`:196-201`).
- Existing adversarial fixtures: `ok_control`, `raises`, `throws`, `exits`, `times_out`, `exhausts_heap` in `hosts/vanilla/test/support/adversarial/probe.ex`; the `Counter` component mutates DOM.
- The operator host's hook and `announceCanvasState` are the copy source (`hosts/operator/priv/static/assets/app.js:2-13,226-231`).
- `test/contract/ci_shape_test.exs:12` already admits an `e2e` Node job; `:769` derives `ci-gate` needs; `:543-548` accepts a digest-pinned image.

### Established Patterns
- `bin/verify_*` scripts own moved CI bodies and are dispatched by partition (`bin/verify_ci_hosts`).
- `bin/verify_vanilla_host` unsets root `MIX_*` vars and runs the host suite; it is the core-lane path that must stay Node-free.
- Phase 23's spike patch (`evidence/23-spike-vanilla.patch`) is the proven `phoenix_test_playwright` wiring shape.

### Integration Points
- `.github/workflows/ci.yml:180` (`ci-gate.needs`), `hosts/vanilla/config/test.exs`, `hosts/vanilla/test/test_helper.exs`, `hosts/vanilla/lib/vanilla_web/router.ex`, `hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex`, `hosts/vanilla/assets/js/app.js`, `lib/fablebook/book_live.ex:211`.

</code_context>

<specifics>
## Specific Ideas

No specific requirements - open to standard approaches. Local `act` cannot run the pinned amd64 container on this machine; hosted CI is the receipt.

</specifics>

<deferred>
## Deferred Ideas

- Library-shipped canvas hook asset and installer wiring (adopter gap; install/DX phase).
- The operator's full parent status protocol on vanilla (`#canvas-status`), unless FIDEL-06 needs it.
- A global stylesheet-leak proof for Scenario inline `<style>`, which needs a nonce mechanism or a CSP exception.
- Real `@font-face` fidelity on `hosts/operator`.

</deferred>
