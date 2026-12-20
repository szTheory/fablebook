# Phase 26: Host consumption and browser proof - Research

**Researched:** 2026-12-20
**Domain:** Phoenix LiveView host-app asset consumption, shipped hook registration, browser E2E proof, docs drift
**Confidence:** HIGH for host/routing/asset mechanics; MEDIUM for browser error-collector frame coverage; HIGH for docs/test breakage inventory

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Host consumption
- Both hosts merge the shipped global at LiveSocket construction: `hooks: {...colocatedHooks, ...(window.FablebookHooks || {})}` in vanilla, and `hooks: {...window.FablebookHooks}` in operator, preserving each host's own hooks — **Reversibility:** costly — this is the adopter-facing consumption contract documented in README and `usage-rules.md`, and both hosts depend on it.
- Vanilla deletes the local `fablebookHooks` object and its `announceCanvasState`, `sameDocument` and `destination` helpers from `hosts/vanilla/assets/js/app.js`; the shipped bundle is the single source of truth. Operator deletes its local `FablebookCanvas`, `FablebookCopyScenario` and `FablebookJourneySteps` definitions from `hosts/operator/priv/static/assets/app.js`.
- Operator keeps its host-only behavior: the parent-side canvas status watcher, the mobile `Browse` disclosure and the mobile `Attrs` sheet toggle stay in the host `app.js`. They are not part of the three-hook contract.
- The stylesheet link and the classic script tag are emitted by `BookLive`; hosts do not add a Fablebook `<link>` or `<script>` to their root layouts. The classic script executes before the host's deferred `app.js` on a full document load, so the global exists when the socket is constructed.
- Operator's routes stay hand-wired (it keeps its custom `live_session`, journey-preview session and code reloader). It adds the two asset `get` routes and passes `asset_base` plus the configured nonce key through its `live_session` session, matching the macro's shape.

#### Divergent-copy drift test
- A new contract test proves no divergent hook copy reappears: each host's `app.js` contains the `window.FablebookHooks` merge and defines none of the three hook objects locally; vanilla also contains no local `announceCanvasState`/navigation-interception copy.
- The test is a new `test/contract/**` file (an addition, `A`), so ADR 0021 permits it alongside the host changes; no existing contract test is edited in this phase.
- The test names the host files explicitly, so a host that stops consuming the shipped bundle fails rather than silently drifting.

#### Browser proof
- Add one `@moduletag :browser` test under `hosts/vanilla/test/`; `bin/verify_e2e` already picks up `browser`-tagged files and runs them in the digest-pinned Playwright container. No new CI job and no `ci.yml` change.
- The proof asserts, on a fresh `hosts/vanilla` full page load: a known chrome element's computed style comes from the shipped stylesheet (for example `.ui-catalog` grid columns and `.catalog-sidebar` sticky positioning), `window.FablebookHooks` has all three keys, and each hook actually mounts on its element (`FablebookCanvas` on the canvas document, `FablebookCopyScenario` on the copy action, `FablebookJourneySteps` on the journey steps) as the test navigates the workbench.
- The browser proof collects `console` error events and `pageerror` events from the start of navigation and asserts both are empty at the end. No `Process.sleep`, fixed `setTimeout`, `async: true`, or screenshot diff.
- The receipt is the hosted exact-head CI run in the existing `e2e` lane. Any observation that did not run is `not-run`, never `pass` (ADR 0010). Server-rendered markup alone is not a browser proof.
- The operator host is not in the `e2e` lane; its consumption is proved by the drift test and the host suite, not a browser claim.

#### Docs and decisions
- `README.md` and `usage-rules.md` describe the shipped asset path (`<mount>/assets/css-:digest`, `js-:digest`), the one-line `window.FablebookHooks` merge, and the real router options (`canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`). The README router fence must match the vanilla router so `test/fablebook/install_docs_test.exs` stays green.
- ADR 0005, ADR 0003 and ADR 0019 already record the delivery decision from Phase 25. Phase 26 records the host-consumption consequence in those ADRs only if the wording is stale; no new ADR and no gate change.
- The docs drift test compares the documented router block and asset path against the host files; a divergence fails rather than silently aging.

#### Verification
- ASSET-07: the new contract test proves both hosts merge the global and carry no local hook copy; the host suites stay green.
- ASSET-08: the hosted `e2e` run link is the receipt for computed chrome styles, all three mounts and zero console/page errors; anything unobserved is `not-run`.
- ASSET-09: the docs drift test and the ADR citations prove the docs and decisions match the shipped path and options.
- No browser claim is made for the operator; no new dependency, no new CI job, and `ci.yml` stays under its cap.

#### Decided autonomously
- [Hosts] Q: "Where do hosts add the shipped tags?" → Selected: "BookLive emits them; hosts only merge the global" — a host-local tag is a local edit, and the shipped render already carries the nonce and digest URL.
- [Operator] Q: "Switch operator to the router macro or keep hand-wiring?" → Selected: "Keep hand-wiring; add the two routes and session keys" — the operator's custom session and reloader are host behavior, and the route shape is a small local edit.
- [Drift] Q: "Scan both hosts or only the one in e2e?" → Selected: "Both hosts" — the test is a small addition and covers the requirement directly.
- [Proof] Q: "One browser file or several?" → Selected: "One browser file covering styles, hooks and console/page errors" — one navigation path keeps the proof cheap and deterministic.
- [Docs] Q: "New ADR or amend existing?" → Selected: "Amend only if stale; otherwise docs and tests" — the delivery decision is already recorded.

### Claude's Discretion
- The exact chrome element and computed-style assertion, the workbench navigation path used to mount all three hooks, the console/pageerror collector shape, and the exact docs drift-test assertions.

### Deferred Ideas (OUT OF SCOPE)
- Moving the operator host onto the router macro is not required and would lose its custom session and reloader.
- Shipping the mobile Browse/Attrs disclosure JS from the package is a separate install/DX decision; the UI review records it as a Phase 26 warning to close by keeping the host behavior and documenting it.
- Hardening the tarball test's expected-set derivation remains a test-only follow-up under ADR 0021.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| ASSET-07 | `hosts/vanilla` and `hosts/operator` consume the shipped assets with no hand-written copy, and a drift test fails if a divergent copy reappears. | Host JS edits and CSS removal boundaries are mapped below; the new `test/contract/host_asset_consumption_test.exs` names both host files and includes a negative control. The operator's hand-wired router/session additions are specified. |
| ASSET-08 | In the existing `e2e` lane, a fresh host renders a styled UI catalog from the shipped stylesheet, all three hooks mount, and no console or page errors occur; the receipt is a hosted exact-head CI run. | The browser proof file, computed-style assertions, hook-mount path, journey fixture, and `js_logger` error collector are designed below. `bin/verify_e2e` and the `e2e` CI job already exist; no CI change. |
| ASSET-09 | ADR 0005, ADR 0003 and ADR 0019 record the delivery decision, and `README.md` and `usage-rules.md` match the shipped path and the real router options. | The three ADRs already record the delivery decision; the stale option list in ADR 0005 and the stale copied-hook amendment in ADR 0020 are identified. Exact README/usage-rules additions and the docs drift test are specified. |
</phase_requirements>

## Summary

Phase 25 already ships the digest-addressed stylesheet and classic hook bundle and emits both from `BookLive`. Phase 26 is a consumption-and-proof phase: both host apps must merge `window.FablebookHooks`, the operator must be wired to the shipped assets through its hand-written router/session, the operator's divergent chrome CSS must be removed, and the existing `e2e` lane must prove the result in a real browser on `hosts/vanilla`. No color, type, spacing, motion or component value changes; the proof reads the approved Phase 25 values, and any visual difference is a regression.

Three non-obvious findings shape the plan:

1. **The shipped `FablebookCanvas` message no longer carries `search`.** The vanilla local copy added `search: window.location.search`; the shipped bundle posts `{ type: "fablebook:canvas", state, screen }` only (`assets/js/fablebook.js:3-9`). Four of the five existing vanilla browser test files read `message.search` to distinguish the signed canvas document (`?fbt=`) from the initial unsigned one. They must be updated to read `event.source.location.search` in the recorder; otherwise the whole `e2e` lane goes red.
2. **The operator still carries the entire chrome CSS.** `hosts/operator/priv/static/assets/app.css` has the chrome from `.ui-catalog` at line 99 through the `.canvas-document` rule ending at line 1062, plus responsive chrome blocks. Phase 25 authored the shipped copy but did not remove the operator copy. It must be removed (keeping host base rules, the host preview rules, `.unavailable-state`/`.text-link` used by the operator error page, and the global reduced-motion rule), and the operator host tests that read `app.css` must read the shipped stylesheet or the served digest route instead.
3. **The vanilla fixture has no Journey previews.** `BookLive` renders `#journey-steps` only when `session["journey_previews"]` has the selected Story. The macro's session MFA (`Fablebook.Router.__session__/4`) does not carry previews. The cheapest ADR-compliant path is a test-only `:browser`-pipeline plug gated on `FABLEBOOK_E2E=1` that puts a small preview map into the Plug session; LiveView merges the Plug session into the LiveView session (`deps/phoenix_live_view/lib/phoenix_live_view/static.ex:62-65,129-131`). No library change, no new public option, no synthetic hook invocation.

**Primary recommendation:** Make the three small host edits first (vanilla merge, operator merge, operator CSS removal), update the operator host tests to read the shipped CSS/served digest routes, then add the two contract tests, the test-only journey-preview plug + `js_logger` collector, and the single browser proof file; finish with the docs sections and the docs drift test.

**Provenance:** every file/line claim below was read in this session and is cited beside the claim; the Assumptions Log lists the few browser behaviors that were not exercised here (iframe error coverage, final event drain, clipboard path, focus timing).

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Shipped stylesheet/script delivery | Library (`Fablebook.Assets`, `Fablebook.BookLive`) | Host router (asset `get` routes + session MFA) | The library owns the bytes, digest URL and tags; a hand-wired host must supply the routes and session keys. |
| Hook registration | Host `app.js` (`LiveSocket` construction) | Library (classic IIFE assigning `window.FablebookHooks`) | The library ships the hook implementations; the host merges the global. Never copy the hooks. |
| Operator routing and nonce | Host (`OperatorHost.Router`, `OperatorHost.SecurityHeaders`, `JourneyPreview.session/1`) | Library (`Fablebook.Assets`, `BookLive`) | The operator keeps its custom `live_session`/reloader; it only adds the two routes and the session keys. |
| Browser proof | Host test (`hosts/vanilla/test/vanilla_web/`) | CI `e2e` lane (`bin/verify_e2e`) | The proof runs on the fresh vanilla host in the digest-pinned Playwright container; the operator makes no browser claim. |
| Divergence guard | New `test/contract/**` test | Host files | The required guard reads both host JS files and fails on a local hook copy; an optional secondary assertion can check that the operator CSS no longer defines the chrome root selectors. |
| Docs and decision record | Repo docs (`README.md`, `usage-rules.md`, `docs/adr/`) | New docs drift test | Docs must match the shipped path and the real router options; ADRs already record the delivery decision. |

## Standard Stack

No new packages. This phase uses only what already exists.

### Core

| Library / Tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| Phoenix LiveView | `~> 1.2.9` (locked by the repo) | `LiveSocket`, `live_session`, LiveView mount/render | The product is a LiveView workbench; the shipped script/global relies on LiveSocket construction. |
| `phoenix_test_playwright` | `== 0.19.0` (host-only, `only: :test, runtime: false`) | Browser proof runner | Already the `e2e` lane runner; exposes `js_logger` and init scripts. |
| `playwright_ex` | resolved by the host lock | `BrowserContext.add_init_script/2`, `Frame.evaluate/2`, `Frame.wait_for_function/2` | Used by the existing browser tests; the proof reuses the same helpers. |
| Playwright | `1.64.1` (npm, installed by `bin/verify_e2e`) | Chromium engine | Digest-pinned CI container `mcr.microsoft.com/playwright@sha256:2f05…8768f`. |

### Supporting

| Tool | Purpose | When to Use |
|------|---------|-------------|
| `Plug.Conn.put_session/3` | Inject test-only journey previews into the LiveView session | Vanilla browser proof only; gated on `FABLEBOOK_E2E=1`. |
| `PlaywrightEx.JsLogger` behaviour | Record `page_error` and console `:error` events from the first navigation | Browser proof error collector. |
| `Agent` (test helper) | Hold recorded browser errors for the proof test | Started in `hosts/vanilla/test/test_helper.exs` when `FABLEBOOK_E2E=1`. |
| `Fablebook.Assets.current_hash/1` | Build the expected digest URL in host tests/proof | Operator host test and browser proof. |

**Installation:** none. No new dependency, no new CI job, no `ci.yml` change.

## Package Legitimacy Audit

No external packages are added in this phase. All tools are already present (`phoenix_test_playwright == 0.19.0`, `playwright_ex`, npm `playwright@1.64.1` installed by `bin/verify_e2e`). No registry lookup is required.

## Host Consumption Findings

### Vanilla `app.js` (`hosts/vanilla/assets/js/app.js`)

Current shape (verified):

- Helpers `announceCanvasState` (line 28), `sameDocument` (line 41), `destination` (line 44).
- Local `const fablebookHooks = {` (line 46) containing only `FablebookCanvas`.
- Merge line (line 108): `hooks: {...colocatedHooks, ...fablebookHooks},`.

Required edit:

- Delete lines 28-102 (the three helpers and the local `fablebookHooks` object).
- Replace line 108 with `hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},`.
- Keep the topbar block (lines 111-114), `liveSocket.connect()` (line 117), the `window.liveSocket` assignment (line 123), and the dev live-reload block (lines 131-158).

Why the load order works: the vanilla root layout loads `app.js` with `defer` (`hosts/vanilla/lib/vanilla_web/components/layouts/root.html.heex:9-10`), while `BookLive` emits a classic (non-deferred) script in the body (`lib/fablebook/book_live.ex:468-472`). The operator root layout likewise loads `app.js` with `defer` (`hosts/operator/lib/operator_host.ex:15-17`). A classic body script executes during parsing, before the deferred script. This is the Phase 25 contract; the browser proof's `window.FablebookHooks` assertion is the evidence.

### Operator `app.js` (`hosts/operator/priv/static/assets/app.js`)

Current shape (verified):

- `announceCanvasState` helper at line 2.
- Parent-side canvas status watcher at lines 15-127 (uses `[data-canvas-frame]` / `[data-canvas-status]`).
- Mobile `Browse` disclosure at lines 129-163 (`#catalog-navigation-toggle` / `#catalog-navigation`).
- Mobile `Attrs` sheet at lines 165-201 (`#scenario-attrs-toggle` / `#scenario-inspector`).
- `const canvasScreen = document.querySelector("#canvas-screen");` at line 203.
- Local `const hooks = {` at line 204 containing `FablebookJourneySteps` (205), `FablebookCanvas` (226), `FablebookCopyScenario` (232).
- Canvas-side status responder at lines 256-269.
- LiveSocket construction at lines 271-280 with `hooks,` at line 274.

Required edit:

- Keep the parent watcher and mobile disclosures (lines 15-201).
- Delete the `announceCanvasState` helper (lines 2-13), the local `hooks` object and the `canvasScreen` responder (lines 203-269).
- Replace the local `hooks` object with `const hooks = {...window.FablebookHooks};`.
- Keep the LiveSocket block (lines 271-280). `{...undefined}` is valid JS and yields `{}` on pages with no Fablebook script (e.g. the host home page).

Important: the shipped `FablebookCanvas` already includes the canvas-side status responder (`assets/js/fablebook.js:57-82`), so the operator's `canvasScreen` message listener is redundant after the switch. The parent-side watcher must stay; it is host behavior.

### Operator router and session (`hosts/operator/lib/operator_host.ex`)

Current shape (verified):

- `live_session :operator_book, session: {OperatorHost.Book.JourneyPreview, :session, []} do` at line 143.
- Live routes at lines 144-152, all under `scope "/admin/dev"` with `pipe_through(:browser)` (lines 139-142).
- `OperatorHost.SecurityHeaders.call/2` generates a nonce and sets the CSP header (lines 62-75) but does **not** assign it to `conn.assigns`.

Required edits:

1. In `OperatorHost.SecurityHeaders.call/2`, add `assign(conn, :csp_nonce, nonce)` so the session MFA can read the same nonce that appears in the header.
2. In `scope "/admin/dev"`, add the two asset routes:
   - `get("/fablebook/assets/css-:digest", Fablebook.Assets, :css, as: :fablebook_asset_css)`
   - `get("/fablebook/assets/js-:digest", Fablebook.Assets, :js, as: :fablebook_asset_js)`
3. In `OperatorHost.Book.JourneyPreview.session/1`, keep `"book"` and `"journey_previews"`, and add:
   - `"asset_base" => "/admin/dev/fablebook/assets"`
   - `"csp_nonce_assign_key" => :csp_nonce`
   - `"csp_nonce" => conn.assigns[:csp_nonce]`
   (Change the ignored `_conn` to `conn`.)
   Alternatively call `Fablebook.Router.__session__/4` and merge `"journey_previews"`; duplicating the four keys is the more explicit host-owned choice and avoids depending on a `@doc false` function.

Why this is the exact shape: `BookLive.mount/3` reads `Map.get(session, "asset_base")` and `Map.get(session, "csp_nonce_assign_key", :csp_nonce)` (`lib/fablebook/book_live.ex:11-20`), and `render/1` emits the tags only when `@asset_base` is set (`lib/fablebook/book_live.ex:462-472`). The macro's `__session__/4` returns exactly those keys (`lib/fablebook/router.ex:112-121`).

### Operator CSS removal (`hosts/operator/priv/static/assets/app.css`)

Verified boundaries:

- Host base to keep: lines 1-98 (`:root`, `@font-face`, `*`, `body`, `::selection`, input caret, `a`, focus-visible, `h1`, `h2`, `p`, `.host-home`, `.primary-link`).
- Chrome to remove: line 99 (`.ui-catalog {`) through the `.canvas-document` rule that ends at line 1062, **except** keep the host-used `.empty-state, .unavailable-state { ... }` block (lines ~806-813) and `.text-link { ... }` (lines ~815-821) because `OperatorHost.ErrorHTML` renders them without the shipped stylesheet.
- Host preview rules to keep: line 1064 (`.operator-preview {`) through line 1175 (`.illustrative-notice { ... }`), plus `.record-facts`, `.empty-scenario`, `.illustrative-*`, `.status-word`.
- `@media (max-width: 767px)` block (line 1177): remove the chrome rules (`.ui-catalog`, `.catalog-*`, `.journey-*`, `.scenario-*`, `.screen-*`, `.book-overview-*`, `.canvas-shell`, `.canvas-document`, `.breadcrumbs`), keep `.operator-preview` and `.record-facts`.
- `@media (min-width: 1280px)` block (line 1315): all chrome (`.screen-view`, `.screen-heading`, `.canvas-shell`, `.scenario-inspector`) — remove.
- `@media (prefers-reduced-motion: reduce)` block (line 1340): host-owned global — keep.

Also remove `.scenario-copy-source:focus-visible` from the host `a:focus-visible, ...` selector list (the shipped CSS covers it under `.ui-catalog`), but keep the host global focus rule for the host home/error pages.

The shipped CSS has every removed chrome selector, including `.scenario-state-error`, `.scenario-attrs-empty p`, `.scenario-copy-*`, `.journey-*`, `.canvas-shell`, `#book-canvas`, `.visually-hidden`, and `.canvas-document` (`priv/static/fablebook.css`).

The locked drift test is hook-focused (merge present, no local hook definitions). A cheap optional secondary assertion is to fail if `hosts/operator/priv/static/assets/app.css` still contains a chrome root selector such as `.ui-catalog`, `.catalog-sidebar`, `.catalog-main`, `.canvas-shell`, or `#book-canvas`; do not include `.empty-state`, `.unavailable-state` or `.text-link`, which the host error page still needs.

### Existing tests that will break

**Operator host suite (runs in CI via `bin/verify_operator_host`):**

- `hosts/operator/test/operator_host_test.exs` test "catalog chrome meets the approved contrast, target, type, and spacing scales" (line 220) reads `@app_css` and asserts chrome declarations. Update to read `priv/static/fablebook.css` (repo-root shipped CSS) for chrome, and keep the host CSS read only for `a:focus-visible`/base rules.
- Same file, test "the Canvas status stays accessible without a visible label or loading line" (line 356) reads `.visually-hidden` from `@app_css`; update that assertion to the shipped CSS. The `app_js` assertion for `status.classList.toggle(...)` stays (parent watcher remains).
- Same file, test "main surfaces stay white and selected sidebar items keep the bookmark marker" (line 506) reads `@app_css` for `.catalog-main`, `.canvas-document`, `.journey-link`, `.scenario-link`; update to the shipped CSS.
- Same file, test "scenario fact collections preserve zero, one, and many long rows" (line 431) reads `.operator-preview`/`.record-facts`; those stay in the host CSS, so it remains green.
- Same file, test "the host serves same-origin assets used by the root layout" (line 767) should add the two digest routes using `Fablebook.Assets.current_hash/1`, and assert the catalog/canvas HTML contains the shipped link/script with the digest URLs.

**Operator non-CI test (local only):**

- `hosts/operator/test/controls_copy_test.exs` reads `priv/static/assets/app.js` for the copy hook (line 109) and `priv/static/assets/app.css` for copy CSS (line 184). Update both reads to the shipped `priv/static/fablebook.js` / `fablebook.css`, and update the block-splitting logic (`"FablebookCopyScenario:"` → the shipped `const FablebookCopyScenario = {` form). This file is not in `bin/verify_operator_host`, but it must stay green for local runs.

**Vanilla browser tests (e2e lane):**

- Four of the five files in `hosts/vanilla/test/vanilla_web/canvas_browser_*.exs` record `search: data.search || ""` (for example `canvas_browser_fidelity_test.exs:36`). The shipped hook omits `search`, so `assert_canvas_ready_signed` never sees `fbt=`. Change the recorder to `search: (event.source && event.source.location && event.source.location.search) || ""` in:
  - `canvas_browser_containment_test.exs:22`
  - `canvas_browser_fidelity_test.exs:36`
  - `canvas_browser_navigation_test.exs:22`
  - `canvas_browser_reload_test.exs:44`
  - (`canvas_browser_smoke_test.exs` does not read `search` and needs no change)
  This is a one-line change per file and preserves the existing assertions.

## Browser Proof Findings

### Lane and file

- `bin/verify_e2e` runs `mix test --only browser --warnings-as-errors` in `hosts/vanilla` after `npm install playwright@1.64.1` and `mix assets.build`.
- `ci.yml` `e2e` job (lines 178-197) runs `bin/verify_e2e` in `mcr.microsoft.com/playwright@sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f`; `ci-gate` requires `e2e`. No CI change.
- New file: `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs`, `use PhoenixTest.Playwright.Case, async: false`, `@moduletag browser: :chromium`.

### Journey fixture (cheapest ADR-compliant path)

Recommendation: a test-only plug in the vanilla `:browser` pipeline.

- New `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` (or a similarly named `@moduledoc false` plug) with `call/2` that, only when `System.get_env("FABLEBOOK_E2E") == "1"`, does:
  `put_session(conn, "journey_previews", %{"header" => %{description: "...", steps: [%{title: "...", description: "...", scenario_id: "title_only"}, %{title: "...", description: "...", scenario_id: "with_subtitle"}]}})`
- Add the plug to the `:browser` pipeline after `plug :fetch_session` in `hosts/vanilla/lib/vanilla_web/router.ex`.
- Why it works: LiveView's static render reads `Plug.Conn.get_session(conn)` and merges it with the router `session:` map (`deps/phoenix_live_view/lib/phoenix_live_view/static.ex:62-65,129-131`); `BookLive.mount/3` reads `session["journey_previews"]` (`lib/fablebook/book_live.ex:17`). The macro's session map has no `"journey_previews"` key, so the Plug session value survives the merge.
- Why not a macro option or Book key: a new public router option would contradict the approved UI-SPEC's three-option docs contract; a Book key would require a library `normalize_book/2` change (`lib/fablebook/catalog.ex:334-361` drops unknown keys) and a public contract addition.
- Preview keys must match the vanilla Book: Book id `"vanilla"` (`hosts/vanilla/storybook/book.ex:6`), Story id `"header"` (derived from `VanillaWeb.Storybook.Header`), scenario ids `"title_only"` and `"with_subtitle"` (`hosts/vanilla/storybook/header.ex`).
- Navigate to `/dev/fablebook/book/vanilla/journey/header?scenario=title_only`. `BookLive` renders `#journey-steps` with `data-selected-step="journey-step-1"` and the hook focuses `#journey-step-1 h3`.

### Error collector

Recommendation: a custom `js_logger` recorder, with the init-script collector as the documented fallback.

- PlaywrightEx logs both `page_error` and `console` events through the configured `js_logger` (`deps/playwright_ex/lib/playwright_ex/processes/connection.ex:718-726`); console `"error"` maps to `:error` (`:731-733`). The page event subscription list does **not** include `page_error` (`deps/playwright_ex/lib/playwright_ex/channels/page.ex:100-110`), so a page subscription alone cannot capture page errors.
- Add `hosts/vanilla/test/support/e2e_js_logger.ex` implementing `PlaywrightEx.JsLogger`: record `level == :error` into a named `Agent`, then delegate to `PhoenixTest.Playwright.JsLogger.log/3` so normal logging is preserved.
- Start `Agent.start_link(fn -> [] end, name: VanillaWeb.E2e.Errors)` in `hosts/vanilla/test/test_helper.exs` when `FABLEBOOK_E2E=1`, before `PhoenixTest.Playwright.Supervisor.start_link()`.
- Set `config :phoenix_test, playwright: [js_logger: VanillaWeb.E2e.JsLogger, ...]` in `hosts/vanilla/config/test.exs` when `e2e?`.
- In the proof test, reset the Agent in `setup`, then assert `Agent.get(..., & &1) == []` after the final DOM assertion plus one `js(conn, "() => true")` round-trip (Playwright protocol events are ordered with page commands, so prior console/pageerror events should be delivered before the round-trip returns). This is the only place the plan may need to verify the race; if it proves flaky, the fallback is an init script that forwards `error`/`unhandledrejection`/`console.error` into `window.top.__fablebookErrors`, combined with the console subscription.

### Computed-style assertions (verified values)

Use `getComputedStyle` in the main frame after the workbench loads:

| Target | Assertion | Shipped CSS source |
|--------|-----------|--------------------|
| `.ui-catalog` | `display: "grid"`; first `gridTemplateColumns` token `"256px"` | `priv/static/fablebook.css:39-43` (`grid-template-columns: 256px minmax(0, 1fr);`) |
| `.catalog-sidebar` | `position: "sticky"`; `backgroundColor: "rgb(255, 255, 255)"`; `borderRightWidth: "1px"`; `borderRightColor: "rgb(217, 214, 206)"` | `priv/static/fablebook.css:45-56` (`border-right: 1px solid #d9d6ce; background: #fff;`) |
| `.catalog-main` | `paddingTop: "32px"`; `paddingLeft: "32px"`; `backgroundColor: "rgb(255, 255, 255)"` | `priv/static/fablebook.css:366-369` (`padding: 32px 32px 48px; background: #fff;`) |
| `.canvas-shell` | `padding: "24px"`; `borderTopWidth: "1px"` | `priv/static/fablebook.css:964-968` |
| `#book-canvas` | `minHeight: "680px"` | `priv/static/fablebook.css:990-996` |

Note: Chromium resolves `grid-template-columns` to used pixel tracks; compare the first token (`"256px"`), not the literal `minmax(...)`.

Also assert the loaded stylesheet href ends with `/dev/fablebook/assets/css-#{Fablebook.Assets.current_hash(:css)}` and has rules, so the proof shows the shipped stylesheet is the source, not merely that the values happen to match.

### Hook-mount assertions

1. `window.FablebookHooks` keys: sorted equals `["FablebookCanvas", "FablebookCopyScenario", "FablebookJourneySteps"]` (shipped global at `assets/js/fablebook.js:134-138`).
2. `FablebookCanvas`: install the existing `fablebook:canvas` message recorder before `visit`; wait until the parent has a message with `state: "ready"` and `screen` equal to `#book-canvas`'s `data-screen`.
3. `FablebookCopyScenario`: click `#scenario-copy-action`; wait for `.scenario-copy-success` or `.scenario-copy-failure`; assert `#scenario-copy-action` does not remain `aria-busy="true"` with no outcome. Headless Chromium without clipboard permission will usually take the failure path; the UI-SPEC accepts either terminal outcome.
4. `FablebookJourneySteps`: visit the journey URL; assert `#journey-steps[data-selected-step="journey-step-1"]`; wait until `document.activeElement === document.querySelector("#journey-step-1 h3")`.

Focus timing note: the step iframes may load after the hook's `requestAnimationFrame` focus. The hook's `revealStep` returns early on an unchanged `data-selected-step`, so it will not re-focus. If the first run shows the focus being stolen by a lazy iframe, the honest fallback is to assert the hook ran on the real element (for example the h3 has `tabindex="-1"` and `#journey-steps` is present) and record the focus observation as `not-run` rather than weaken the mount claim. Verify on the first hosted `e2e` run.

## Docs and ADR Findings

### `README.md`

Current gaps:

- No shipped asset path, hook merge, or router-option docs.
- `README.md:118` is stale. It says rendering a mounted page is `not-run` in CI because `dev_routes` is off in the test environment and there is no browser lane. The `e2e` lane exists and `dev_routes` is on in `hosts/vanilla/config/test.exs`. Update it to state that the `e2e` lane renders a mounted page on `hosts/vanilla` in the digest-pinned Playwright container, and that the operator host makes no browser claim.
- The router fence (lines 11-22) must stay byte-compatible with `hosts/vanilla/lib/vanilla_web/router.ex`; `test/fablebook/install_docs_test.exs` enforces it.

Add a short "Shipped assets and hooks" section (prose + a `javascript` fence, no new `elixir` fence, so `install_docs_test`'s fence/citation count stays valid) covering:
- `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest` are emitted by Fablebook; do not add your own Fablebook `<link>` or `<script>`.
- The one-line merge `hooks: {...colocatedHooks, ...(window.FablebookHooks || {})}`; note the operator-style `{...window.FablebookHooks}` merge.
- The three real options: `canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`.
- Host-owned mobile `Browse`/`Attrs` disclosures and the parent Canvas status watcher.

### `usage-rules.md`

Current stale line (`usage-rules.md:5`) says the macro takes a path and a Book module, and no options.

Replace it with the three real options and add: "Merge `window.FablebookHooks` into your `LiveSocket` hooks; never copy the three hooks into your app."

Keep the existing release wording and the `mix fablebook.bundle` / `__fablebook_book__/0` lines that `install_docs_test` checks.

### ADRs

- ADR 0005 (`docs/adr/0005-livedashboard-style-packaging.md:16-19`) already records authored assets copied byte-for-byte, digest URLs, nonce tags and the drift test. Its option list (line 15) is stale: it names `on_mount`, `live_session_name` and `as`, which are not implemented. Amend the list to the three real options (and mark the others deferred) so docs and decision record agree.
- ADR 0003 (`docs/adr/0003-iframe-canvas-through-host-pipeline.md:39`) already records the digest-addressed placement-CSS link. No change needed.
- ADR 0019 (`docs/adr/0019-dx-install-upgrade.md:15`) already records the `window.FablebookHooks` notice. No change needed.
- ADR 0020 (`docs/adr/0020-host-apps-dogfood.md:40-43`) is stale: it says the vanilla host copies `FablebookCanvas`/`announceCanvasState` from the operator "rather than imported from a shipped asset", and calls a shipped hook asset a follow-up. Phase 25 shipped it and Phase 26 consumes it. Add a short Phase 26 amendment superseding those two statements. This is a wording correction, not a new ADR or gate change.

### Docs drift test

New `test/contract/docs_drift_test.exs` (an `A` addition, ADR 0021-allowed):

- Assert `README.md` and `usage-rules.md` mention `assets/css-` and `assets/js-`.
- Assert the documented hook merge line equals the vanilla `app.js` line (trim whitespace) and that the docs mention `window.FablebookHooks`.
- Assert both docs name `canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`, and that `lib/fablebook/router.ex` contains the same three schema keys.
- Assert `hosts/operator/lib/operator_host.ex` contains the two asset route paths, `"asset_base"` and `"csp_nonce_assign_key"`; assert the vanilla router uses the macro (the existing `install_docs_test` already compares the fence).
- Assert neither root layout contains a Fablebook asset tag.
- Include a negative control: a helper that returns divergences for a seeded doc/host pair, and assert it is non-empty.

## Architecture Patterns

### System Architecture Diagram

```
Browser (workbench document)
  │  GET /dev/fablebook (or /admin/dev/fablebook)
  ▼
Host router ──► live_session session MFA ──► BookLive.mount/3
  │                                            │
  │  GET <mount>/assets/css-:digest            ├─ assigns asset_base, nonce key, journey_previews
  │  GET <mount>/assets/js-:digest             ├─ renders nonce'd <link> + classic <script>
  ▼                                            └─ renders .ui-catalog + #book-canvas iframe
Fablebook.Assets (compile-time bytes, MD5)
  │
  ▼
Browser parses body: classic script sets window.FablebookHooks
  │
  ▼
Deferred host app.js: new LiveSocket({ hooks: {...hostColocated, ...window.FablebookHooks} })
  │
  ▼
Hooks mount: FablebookCanvas (#canvas-screen), FablebookCopyScenario (#scenario-copy-action),
             FablebookJourneySteps (#journey-steps)
  │
  ▼
E2E proof: computed styles + hook mounts + zero console/page errors
```

### Recommended Project Structure (changed/new files)

```
hosts/vanilla/
├── assets/js/app.js                     # delete local hook/helpers; merge window.FablebookHooks
├── lib/vanilla_web/router.ex            # add test-only journey-preview plug to :browser
├── lib/vanilla_web/plugs/e2e_journey_preview.ex   # new, env-gated session preview
├── config/test.exs                      # js_logger: VanillaWeb.E2e.JsLogger (e2e only)
└── test/
    ├── test_helper.exs                  # start Agent when FABLEBOOK_E2E=1
    ├── support/e2e_js_logger.ex         # new error recorder
    └── vanilla_web/
        ├── host_consumption_browser_test.exs      # new proof
        └── canvas_browser_*.exs                   # recorder search fix (5 files)

hosts/operator/
├── priv/static/assets/app.js            # delete local hooks/responder; merge global
├── priv/static/assets/app.css           # remove chrome; keep host base/preview/error rules
├── lib/operator_host.ex                 # nonce assign, asset routes, session keys
└── test/
    ├── operator_host_test.exs           # read shipped CSS; assert digest routes
    └── controls_copy_test.exs           # read shipped JS/CSS

test/contract/
├── host_asset_consumption_test.exs      # new
└── docs_drift_test.exs                  # new

README.md, usage-rules.md, docs/adr/0005..., docs/adr/0020...  # docs + stale wording
```

### Pattern 1: Merge the shipped global at LiveSocket construction

**What:** The library ships one classic IIFE assigning `window.FablebookHooks`; each host spreads it into its own `hooks` map.
**When to use:** Every Host app, including the two repo hosts.
**Example (vanilla):**
```javascript
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},
})
```
**Example (operator):**
```javascript
const hooks = {...window.FablebookHooks};
```

### Pattern 2: Hand-wired host mirrors the macro session shape

**What:** The operator keeps its own `live_session` and supplies the same four session keys the macro supplies.
**Example:**
```elixir
def session(conn) do
  %{
    "book" => OperatorHost.Book,
    "journey_previews" => journey_previews(),
    "asset_base" => "/admin/dev/fablebook/assets",
    "csp_nonce_assign_key" => :csp_nonce,
    "csp_nonce" => conn.assigns[:csp_nonce]
  }
end
```

### Pattern 3: Test-only session preview for a real Journey

**What:** A `:browser`-pipeline plug gated on `FABLEBOOK_E2E=1` puts synthetic previews into the Plug session; LiveView merges the Plug session into the LiveView session.
**When to use:** The vanilla browser proof needs a real `#journey-steps` element without adding a public router option or Book contract key.

### Pattern 4: `js_logger` error recorder

**What:** A custom `PlaywrightEx.JsLogger` records `:error` level messages (page errors and console errors) into a test-owned `Agent`, then delegates to the default logger.
**When to use:** The proof needs to observe errors from before navigation, including load-time failures, without polling or sleeps.

### Anti-Patterns to Avoid

- **Copying the three hooks into a host:** the shipped bundle is the single source of truth; the drift test fails on a reintroduced copy.
- **Adding a host-local Fablebook `<link>`/`<script>`:** `BookLive` already emits the nonce'd digest tags; a second tag risks a second nonce/digest source.
- **Synthesizing a `phx-hook` element in the test:** the UI-SPEC requires real mounts; use the session preview fixture.
- **Asserting `message.search`:** the shipped hook omits it; read `event.source.location.search`.
- **Reading the operator `app.css` for chrome after removal:** read the shipped CSS or the served digest route.
- **Using `Process.sleep`/fixed `setTimeout` in the proof:** use the runner's wait primitives.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Digest asset URL | Hand-built `"/assets/css-" <> hash` | `Fablebook.Assets.url/2` and `current_hash/1` | One source of truth for path shape and digest. |
| Session nonce plumbing | A second nonce generator in the host session | `conn.assigns[:csp_nonce]` assigned by the host security plug | The header and tags must use the same nonce. |
| Browser error collection | Ad-hoc `console.error` monkey-patching only | `PlaywrightEx.JsLogger` (records `page_error` and console errors) | Page errors are not in the page event subscription list. |
| Journey previews | A synthetic hook element in the test | Test-only Plug session preview + a real `BookLive` Journey route | The proof must observe a real element rendered by `BookLive`. |
| Computed-style proof | Screenshot diff | `getComputedStyle` assertions | Deterministic, no baseline, no visual-baseline gate. |
| Docs router drift | A second copy of the router fence comparison | `test/fablebook/install_docs_test.exs` already compares the README fence to the vanilla router | Avoid duplicating the checker; the new test focuses on asset path, merge, options. |

## Common Pitfalls

### Pitfall 1: The shipped hook's message has no `search`

**What goes wrong:** Four existing vanilla browser tests wait for a ready message whose `search` includes `fbt=`; the shipped message has no `search`, so the wait times out.
**Why it happens:** The vanilla local copy added `search`; the operator-style shipped bundle never did.
**How to avoid:** Record `event.source.location.search` in the recorder.
**Warning signs:** `canvas never announced ready` / `canvas never announced its signed ready message`.

### Pitfall 2: Removing operator chrome CSS breaks the host error page

**What goes wrong:** `OperatorHost.ErrorHTML` uses `.unavailable-state` and `.text-link` but only links `/assets/app.css`; a wholesale chrome deletion leaves the error page unstyled.
**Why it happens:** Those selectors are also part of the shipped chrome.
**How to avoid:** Keep `.empty-state, .unavailable-state` and `.text-link` in the host CSS; keep the host base and preview rules; remove only the chrome rules the shipped stylesheet covers.

### Pitfall 3: Operator session without `asset_base` renders no shipped tags

**What goes wrong:** `BookLive.render/1` gates the `<link>`/`<script>` on `@asset_base`; the operator's `JourneyPreview.session/1` currently returns only `"book"` and `"journey_previews"`.
**How to avoid:** Add `asset_base`, `csp_nonce_assign_key` and `csp_nonce` to the session map, and assign the nonce in `SecurityHeaders`.

### Pitfall 4: Computed `grid-template-columns` is resolved

**What goes wrong:** `getComputedStyle(...).gridTemplateColumns` returns used tracks (e.g. `"256px 1024px"`), not `"256px minmax(0, 1fr)"`.
**How to avoid:** Compare the first token to `"256px"`.

### Pitfall 5: The journey preview keys must match the Book

**What goes wrong:** A preview under the wrong Story id or a step referencing a missing scenario id renders no `#journey-steps` or no selected step.
**How to avoid:** Use Book `"vanilla"`, Story `"header"`, scenario ids `"title_only"`/`"with_subtitle"`, and navigate to `/dev/fablebook/book/vanilla/journey/header?scenario=title_only`.

### Pitfall 6: The error collector must start before navigation

**What goes wrong:** Installing the collector after `visit` misses load-time errors.
**How to avoid:** Reset the `Agent` in `setup`; the `js_logger` is active from page creation, before the first navigation.

### Pitfall 7: Operator host tests read the removed CSS

**What goes wrong:** `operator_host_test.exs` (and `controls_copy_test.exs`) read `priv/static/assets/app.css` for chrome declarations and the local copy hook from `app.js`.
**How to avoid:** Update those reads to the shipped `priv/static/fablebook.css`/`.js` or the served digest route; keep host-only assertions (`.operator-preview`, `.record-facts`, the parent watcher) on the host files.

### Pitfall 8: A new `elixir` fence in the docs needs a host citation

**What goes wrong:** `test/fablebook/install_docs_test.exs` requires every `elixir` fence in `README.md`/`usage-rules.md` to cite a `hosts/vanilla/...` file and match it.
**How to avoid:** Use prose and a `javascript` fence for the hook merge; do not add an uncited `elixir` fence.

## Code Examples

### Vanilla merge line (target)
```javascript
// Source: 26-UI-SPEC.md Host Consumption Contract
hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},
```

### Operator merge line (target)
```javascript
// Source: 26-UI-SPEC.md Host Consumption Contract
const hooks = {...window.FablebookHooks};
```

### Operator session additions
```elixir
# Source: hosts/operator/lib/operator_host.ex (existing session MFA) + lib/fablebook/router.ex:112-121
def session(conn) do
  %{
    "book" => OperatorHost.Book,
    "journey_previews" => previews(),
    "asset_base" => "/admin/dev/fablebook/assets",
    "csp_nonce_assign_key" => :csp_nonce,
    "csp_nonce" => conn.assigns[:csp_nonce]
  }
end
```

### Test-only journey preview plug (shape)
```elixir
# Source: Plug.Conn.put_session/3 + LiveView static.ex:62-65,129-131
def call(conn, _opts) do
  if System.get_env("FABLEBOOK_E2E") == "1" do
    put_session(conn, "journey_previews", %{
      "header" => %{
        description: "A header walks from a title-only state to a subtitle.",
        steps: [
          %{title: "Start with a title", description: "The title-only header.", scenario_id: "title_only"},
          %{title: "Add a subtitle", description: "The header with a subtitle.", scenario_id: "with_subtitle"}
        ]
      }
    })
  else
    conn
  end
end
```

### Recorder fix (four vanilla browser tests)
```javascript
// Source: existing @message_recorder; replace `search: data.search || ""`
window.__fablebookMessages.push({
  type: data.type,
  state: data.state,
  screen: data.screen,
  search: (event.source && event.source.location && event.source.location.search) || ""
})
```

### `js_logger` recorder (shape)
```elixir
# Source: PlaywrightEx.JsLogger behaviour + connection.ex:718-726
defmodule VanillaWeb.E2e.JsLogger do
  @behaviour PlaywrightEx.JsLogger

  def log(:error, text, msg) do
    Agent.update(VanillaWeb.E2e.Errors, &[{text, msg} | &1])
    PhoenixTest.Playwright.JsLogger.log(:error, text, msg)
  end

  def log(level, text, msg), do: PhoenixTest.Playwright.JsLogger.log(level, text, msg)
end
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Vanilla copies `FablebookCanvas` + helpers into `app.js` | Merge `window.FablebookHooks` from the shipped classic bundle | Phase 25 shipped the bundle; Phase 26 consumes it | One source of truth; navigation interception and the status responder ship together. |
| Operator carries its own chrome CSS | Link the shipped digest stylesheet; keep host base/preview/error rules | Phase 25 authored the shipped CSS; Phase 26 removes the copy | No divergent chrome; computed styles come from the shipped file. |
| Operator hook copy lacked interception | Shipped `FablebookCanvas` includes Phase 24 interception | Phase 25 | Operator behavior improves without a host edit. |
| Server-rendered asset presence as proof | Real-browser computed styles + hook mounts + zero errors | Phase 24/26 | ASSET-08 is only `pass` with the hosted `e2e` receipt. |

**Deprecated/outdated:**
- `README.md:118` "no browser lane" statement.
- `usage-rules.md:5` "no options" statement.
- ADR 0020's "Copied hook" bullet and "install/DX follow-up" paragraph.
- ADR 0005's six-option list.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `PlaywrightEx.JsLogger` receives `page_error` and console `:error` events from iframes as well as the main frame. | Browser Proof Findings | If iframe errors are not logged, the proof may miss a canvas-frame error; fallback is an init script forwarding frame errors to `window.top`. |
| A2 | A final `js(conn, "() => true")` round-trip is enough to drain prior console/pageerror events into the Agent. | Browser Proof Findings | A rare race could make the zero-error assertion flaky; fallback is the init-script collector plus a short `wait_for_function` on an error counter. |
| A3 | Headless Chromium without clipboard permission takes the copy-failure path (accepted by the UI-SPEC). | Browser Proof Findings | If the click is blocked or no outcome appears, the proof fails; granting `clipboard-write` in the browser context is a fallback. |
| A4 | The test-only Plug-session preview is acceptable as a host fixture deviation (like the test-only nonce CSP). | Browser Proof Findings | If the owner rejects a session-cookie fixture, the alternative is a small library `__session__/4` extension or a macro option, both larger changes. |
| A5 | The journey hook's `requestAnimationFrame` focus survives the lazy step-iframe loads. | Browser Proof Findings | If an iframe steals focus, the focus assertion could time out; the fallback is to assert the real mount and record the focus observation as `not-run`. |

## Open Questions (RESOLVED)

1. **Should ADR 0020 and ADR 0005 be amended in this phase?**
   - What we know: ADR 0020's Phase 24 amendment says the vanilla host copies the hook and calls a shipped hook asset a follow-up; ADR 0005 lists six options while only three exist.
   - What's unclear: whether the planner treats these as "stale wording" under the CONTEXT's "amend only if stale" rule.
   - Recommendation: amend both with short dated amendments; they are documentation-only and prevent a false decision record.
   - RESOLVED: amend both ADRs with short dated Phase 26 amendments; implemented by 26-03 Task 2.

2. **Does the `js_logger` recorder see iframe page errors?**
   - What we know: console events are connection-wide; `page_error` is logged by the connection.
   - What's unclear: whether Playwright emits `page_error` for iframe uncaught exceptions on the page channel.
   - Recommendation: ship the `js_logger` recorder; if the proof needs stronger frame coverage, add the init-script collector as a second, independent signal.
   - RESOLVED: ship the `js_logger` recorder and the empty-collection assertion; keep the init-script collector as the documented fallback if the hosted run shows frame errors are missed; implemented by 26-01 Task 1.

3. **Should the browser context grant `clipboard-write`?**
   - What we know: the UI-SPEC accepts either the success or failure terminal outcome.
   - What's unclear: whether headless Chromium's default context rejects the write consistently.
   - Recommendation: do not add permissions; assert the terminal outcome. Add `permissions: ["clipboard-write"]` only if the failure path proves unstable.
   - RESOLVED: do not add permissions; assert either terminal copy outcome and treat a stuck `aria-busy="true"` as a failure; implemented by 26-01 Task 2.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir / Mix | Host suites, contract tests | ✓ | repo toolchain | — |
| Node | `bin/verify_e2e` browser runner | ✓ (CI container / local) | — | — |
| npm | `playwright@1.64.1` install in `bin/verify_e2e` | ✓ | — | — |
| Playwright Chromium | Browser proof | ✓ (digest-pinned container in CI; npm install locally) | 1.64.1 | Hosted `e2e` lane is the receipt |
| Docker | Local `e2e` container parity | optional | — | Local npm Playwright supplements; hosted CI is the receipt |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none for the phase; local browser runs supplement the hosted receipt.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (root `mix test`), host ExUnit (`hosts/vanilla`, `hosts/operator`), `phoenix_test_playwright == 0.19.0` in the `e2e` lane |
| Config file | `test/test_helper.exs`; `hosts/vanilla/config/test.exs`; `hosts/vanilla/test/test_helper.exs` |
| Quick run command | `mix test test/contract/host_asset_consumption_test.exs test/contract/docs_drift_test.exs` |
| Full suite command | `mix ci` (root) + `bin/verify_vanilla_host` + `bin/verify_operator_host` + `bin/verify_e2e` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| ASSET-07 | Both hosts merge `window.FablebookHooks` and define no local hook/chrome copy; negative control fails on a seeded copy | contract | `mix test test/contract/host_asset_consumption_test.exs` | ❌ Wave 0 |
| ASSET-07 | Vanilla host suite stays green after the merge/deletion | integration | `bin/verify_vanilla_host` | ✅ |
| ASSET-07 | Operator host suite stays green after the merge/CSS removal/session additions | integration | `bin/verify_operator_host` | ✅ |
| ASSET-08 | Fresh vanilla catalog computed chrome styles, three hook mounts, zero console/page errors | browser e2e | `bin/verify_e2e` | ❌ Wave 0 (new proof file) |
| ASSET-08 | Hosted exact-head `e2e` run link is recorded | CI receipt | GitHub Actions `e2e` job | ✅ lane exists |
| ASSET-09 | README/usage-rules match the shipped path, merge and three options | contract | `mix test test/contract/docs_drift_test.exs test/fablebook/install_docs_test.exs` | ❌ Wave 0 (new docs test) |
| ASSET-09 | ADR 0005/0003/0019 record the delivery decision (and stale wording amended) | docs review | manual/recorded in phase summary | ✅ (ADRs exist) |

### Sampling Rate

- **Per task commit:** `bin/pre_push` plus the focused contract test(s).
- **Per wave merge:** `mix ci`; `bin/verify_vanilla_host`; `bin/verify_operator_host`.
- **Phase gate:** `bin/verify_e2e` locally, then the hosted exact-head `e2e` run link; full suite green before `/gsd-verify-work`.

### Wave 0 Gaps

- [ ] `test/contract/host_asset_consumption_test.exs` — ASSET-07, with a negative control.
- [ ] `test/contract/docs_drift_test.exs` — ASSET-09, with a negative control.
- [ ] `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` — ASSET-08.
- [ ] `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` — journey fixture.
- [ ] `hosts/vanilla/test/support/e2e_js_logger.ex` + `Agent` in `test_helper.exs` + `js_logger` config — error collector.
- [ ] Recorder `search` fix in four `canvas_browser_*.exs` files.
- [ ] Operator host test updates (`operator_host_test.exs`, `controls_copy_test.exs`).
- [ ] README/usage-rules sections and the ADR wording amendments.
- [ ] No framework install; `phoenix_test_playwright`/Playwright already exist in the `e2e` lane.

## Security Domain

`security_enforcement` is enabled by default (not explicitly disabled in config).

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No auth surface in this phase. |
| V3 Session Management | limited | Test-only Plug-session journey previews; the cookie is signed by `Plug.Session`; no production session change. |
| V4 Access Control | yes | Fablebook routes remain inside the `dev_routes` block; the operator asset `get` routes are dev-only. |
| V5 Input Validation | yes | Journey previews are compile-time literals; no user input is parsed. |
| V6 Cryptography | yes | CSP nonce uses `:crypto.strong_rand_bytes/1` (existing); MD5 is a cache-busting digest, not an integrity control (ADR 0005). |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| CSP nonce mismatch between header and tag | Tampering | Assign the nonce once in `SecurityHeaders`; session MFA reads the same `conn.assigns[:csp_nonce]`. |
| Stale digest serving different bytes | Tampering | `Fablebook.Assets.call/2` compares the path digest and 404s (Phase 25). |
| Session cookie tampering | Tampering | `Plug.Session` signs the cookie; the preview value is test-only and synthetic. |
| Asset route reachable in prod | Information Disclosure | Routes are inside `if dev_routes`; the macro's prod guard remains. |
| Console error leakage in the proof | Information Disclosure | The `js_logger` records only test output; no PII is emitted. |

## Sources

### Primary (HIGH confidence)

- `hosts/vanilla/assets/js/app.js` (helpers 28-44, local hook 46-102, merge 108) — verified by reading.
- `hosts/operator/priv/static/assets/app.js` (watcher 15-127, mobile 129-201, hooks 203-254, responder 256-269, LiveSocket 271-280) — verified by reading.
- `hosts/operator/lib/operator_host.ex` (SecurityHeaders 54-77, router 139-156, JourneyPreview via `operator_book.ex:104-143`) — verified by reading.
- `hosts/operator/priv/static/assets/app.css` (host base 1-98, chrome 99-1062, preview 1064-1175, media 1177/1315/1340) — verified by reading.
- `lib/fablebook/book_live.ex` (mount 11-20, tags 462-472, journey_steps 1028-1076) — verified by reading.
- `lib/fablebook/router.ex` (asset routes 78-85, `__session__/4` 112-121) — verified by reading.
- `lib/fablebook/assets.ex` (`url/2` 22-24, `call/2` 30-44) — verified by reading.
- `assets/js/fablebook.js` (message shape 3-9, canvas hook 18-87, journey 89-109, copy 111-131, global 134-138) — verified by reading.
- `priv/static/fablebook.css` (computed values at 39-56, 366-369, 964-996) — verified by reading.
- `hosts/vanilla/test/vanilla_web/canvas_browser_*.exs` (`search: data.search || ""` at 22/36/22/44) — verified by reading.
- `hosts/operator/test/operator_host_test.exs` (CSS reads at 221, 372, 481, 507; asset test 767) and `controls_copy_test.exs` (109, 184) — verified by reading.
- `deps/phoenix_live_view/lib/phoenix_live_view/static.ex` (`maybe_get_session` 62-65, `load_session` 129-131) — verified by reading.
- `deps/playwright_ex/lib/playwright_ex/processes/connection.ex` (`page_error`/`console` logging 718-726) and `channels/page.ex` (subscription list 100-110) — verified by reading.
- `bin/verify_e2e`, `.github/workflows/ci.yml` (`e2e` 178-197, `ci-gate` 198-215) — verified by reading.
- `test/fablebook/install_docs_test.exs` (fence/citation rules) — verified by reading.
- `README.md:9,19,118`; `usage-rules.md:5` — verified by reading.
- `docs/adr/0005-livedashboard-style-packaging.md:15-19`, `docs/adr/0003-iframe-canvas-through-host-pipeline.md:39`, `docs/adr/0019-dx-install-upgrade.md:15`, `docs/adr/0020-host-apps-dogfood.md:40-43`, `docs/adr/0021-delivery-rules.md:20-26` — verified by reading.

### Secondary (MEDIUM confidence)

- Playwright/`js_logger` iframe coverage (A1) — inferred from the connection logging every protocol message; not exercised in this session.
- The final round-trip drain (A2) — inferred from Playwright protocol ordering; the plan should verify on the first run.

### Tertiary (LOW confidence)

- Headless clipboard behavior (A3) — not exercised; the UI-SPEC accepts either outcome.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new packages; existing host/test toolchain verified.
- Host/routing/asset mechanics: HIGH — all values read from source; session merge verified in LiveView source.
- Browser proof design: MEDIUM — computed values and hook mounts verified; iframe error coverage and the final drain need first-run confirmation.
- Docs/test breakage inventory: HIGH — every failing test and stale doc line was read.

**Research date:** 2026-12-20
**Valid until:** 2027-01-19 (30 days; stable host/test surface, no fast-moving dependency changes)
