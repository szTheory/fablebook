# Phase 26: Host consumption and browser proof - Context

**Gathered:** 2026-12-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Both host apps consume the shipped stylesheet and hooks with no hand-written hook copies, and the existing `e2e` lane proves on a fresh `hosts/vanilla` that the UI catalog renders with computed chrome styles from the shipped stylesheet, all three hooks mount, and the browser reports zero console and page errors. ADR 0005, ADR 0003 and ADR 0019 record the delivery decision, and `README.md` and `usage-rules.md` match the shipped path and the real router options. Requirements: ASSET-07, ASSET-08, ASSET-09. Phase 25 delivered the delivery channel; this phase consumes it.

</domain>

<decisions>
## Implementation Decisions

### Host consumption
- Both hosts merge the shipped global at LiveSocket construction: `hooks: {...colocatedHooks, ...(window.FablebookHooks || {})}` in vanilla, and `hooks: {...window.FablebookHooks}` in operator, preserving each host's own hooks — **Reversibility:** costly — this is the adopter-facing consumption contract documented in README and `usage-rules.md`, and both hosts depend on it.
- Vanilla deletes the local `fablebookHooks` object and its `announceCanvasState`, `sameDocument` and `destination` helpers from `hosts/vanilla/assets/js/app.js`; the shipped bundle is the single source of truth. Operator deletes its local `FablebookCanvas`, `FablebookCopyScenario` and `FablebookJourneySteps` definitions from `hosts/operator/priv/static/assets/app.js`.
- Operator keeps its host-only behavior: the parent-side canvas status watcher, the mobile `Browse` disclosure and the mobile `Attrs` sheet toggle stay in the host `app.js`. They are not part of the three-hook contract.
- The stylesheet link and the classic script tag are emitted by `BookLive`; hosts do not add a Fablebook `<link>` or `<script>` to their root layouts. The classic script executes before the host's deferred `app.js` on a full document load, so the global exists when the socket is constructed.
- Operator's routes stay hand-wired (it keeps its custom `live_session`, journey-preview session and code reloader). It adds the two asset `get` routes and passes `asset_base` plus the configured nonce key through its `live_session` session, matching the macro's shape.

### Divergent-copy drift test
- A new contract test proves no divergent hook copy reappears: each host's `app.js` contains the `window.FablebookHooks` merge and defines none of the three hook objects locally; vanilla also contains no local `announceCanvasState`/navigation-interception copy.
- The test is a new `test/contract/**` file (an addition, `A`), so ADR 0021 permits it alongside the host changes; no existing contract test is edited in this phase.
- The test names the host files explicitly, so a host that stops consuming the shipped bundle fails rather than silently drifting.

### Browser proof
- Add one `@moduletag :browser` test under `hosts/vanilla/test/`; `bin/verify_e2e` already picks up `browser`-tagged files and runs them in the digest-pinned Playwright container. No new CI job and no `ci.yml` change.
- The proof asserts, on a fresh `hosts/vanilla` full page load: a known chrome element's computed style comes from the shipped stylesheet (for example `.ui-catalog` grid columns and `.catalog-sidebar` sticky positioning), `window.FablebookHooks` has all three keys, and each hook actually mounts on its element (`FablebookCanvas` on the canvas document, `FablebookCopyScenario` on the copy action, `FablebookJourneySteps` on the journey steps) as the test navigates the workbench.
- The browser proof collects `console` error events and `pageerror` events from the start of navigation and asserts both are empty at the end. No `Process.sleep`, fixed `setTimeout`, `async: true`, or screenshot diff.
- The receipt is the hosted exact-head CI run in the existing `e2e` lane. Any observation that did not run is `not-run`, never `pass` (ADR 0010). Server-rendered markup alone is not a browser proof.
- The operator host is not in the `e2e` lane; its consumption is proved by the drift test and the host suite, not a browser claim.

### Docs and decisions
- `README.md` and `usage-rules.md` describe the shipped asset path (`<mount>/assets/css-:digest`, `js-:digest`), the one-line `window.FablebookHooks` merge, and the real router options (`canvas_pipeline`, `canvas_root_layout`, `csp_nonce_assign_key`). The README router fence must match the vanilla router so `test/fablebook/install_docs_test.exs` stays green.
- ADR 0005, ADR 0003 and ADR 0019 already record the delivery decision from Phase 25. Phase 26 records the host-consumption consequence in those ADRs only if the wording is stale; no new ADR and no gate change.
- The docs drift test compares the documented router block and asset path against the host files; a divergence fails rather than silently aging.

### Verification
- ASSET-07: the new contract test proves both hosts merge the global and carry no local hook copy; the host suites stay green.
- ASSET-08: the hosted `e2e` run link is the receipt for computed chrome styles, all three mounts and zero console/page errors; anything unobserved is `not-run`.
- ASSET-09: the docs drift test and the ADR citations prove the docs and decisions match the shipped path and options.
- No browser claim is made for the operator; no new dependency, no new CI job, and `ci.yml` stays under its cap.

### Decided autonomously
- [Hosts] Q: "Where do hosts add the shipped tags?" → Selected: "BookLive emits them; hosts only merge the global" — a host-local tag is a local edit, and the shipped render already carries the nonce and digest URL.
- [Operator] Q: "Switch operator to the router macro or keep hand-wiring?" → Selected: "Keep hand-wiring; add the two routes and session keys" — the operator's custom session and reloader are host behavior, and the route shape is a small local edit.
- [Drift] Q: "Scan both hosts or only the one in e2e?" → Selected: "Both hosts" — the test is a small addition and covers the requirement directly.
- [Proof] Q: "One browser file or several?" → Selected: "One browser file covering styles, hooks and console/page errors" — one navigation path keeps the proof cheap and deterministic.
- [Docs] Q: "New ADR or amend existing?" → Selected: "Amend only if stale; otherwise docs and tests" — the delivery decision is already recorded.

### Claude's Discretion
- The exact chrome element and computed-style assertion, the workbench navigation path used to mount all three hooks, the console/pageerror collector shape, and the exact docs drift-test assertions.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `BookLive` already emits the nonce'd stylesheet link and classic script for the workbench and canvas.
- `Fablebook.Assets` exposes the digest and URL builders; the operator can add `get` routes with the same plug/action shape.
- `bin/verify_e2e` already runs `mix test --only browser` in the pinned Playwright container; new `browser`-tagged files are picked up with no `ci.yml` line.
- The operator's host-only parent status watcher and mobile disclosures are already isolated in its `app.js`.
- `test/fablebook/install_docs_test.exs` already requires the README router fence to match the vanilla router.

### Established Patterns
- Host JS merges hooks at `new LiveSocket` construction; the shipped bundle is a classic IIFE on `window.FablebookHooks`.
- Contract tests live in `test/contract/`; new files are additions and may land with host changes.
- The `e2e` lane is the only browser receipt and runs on `hosts/vanilla`.

### Integration Points
- `hosts/vanilla/assets/js/app.js`, `hosts/operator/priv/static/assets/app.js`, `hosts/operator/lib/operator_host.ex` (routes and session), `hosts/vanilla/test/` (new browser test), `README.md`, `usage-rules.md`, `docs/adr/0005`, `docs/adr/0003`, `docs/adr/0019`, and a new `test/contract/host_asset_consumption_test.exs`.

</code_context>

<specifics>
## Specific Ideas

- The shipped bundle is the single source of truth; the drift test must fail if a host reintroduces a local hook copy.
- The browser proof must observe the hooks actually mounting, not just the presence of the global.
- The e2e receipt is a hosted exact-head CI link; local Playwright runs supplement but do not replace it.

</specifics>

<deferred>
## Deferred Ideas

- Moving the operator host onto the router macro is not required and would lose its custom session and reloader.
- The `fablebook` router macro defines only the catalog and canvas routes; a host hand-wires the `:book`, `:journey`, `:screen` and `:unavailable` workbench sub-routes (the operator precedent, now followed by `hosts/vanilla`). Extending the macro to emit those workbench routes is a deferred follow-up, not a Phase 26 library change.
- Shipping the mobile Browse/Attrs disclosure JS from the package is a separate install/DX decision; the UI review records it as a Phase 26 warning to close by keeping the host behavior and documenting it.
- Hardening the tarball test's expected-set derivation remains a test-only follow-up under ADR 0021.

</deferred>
