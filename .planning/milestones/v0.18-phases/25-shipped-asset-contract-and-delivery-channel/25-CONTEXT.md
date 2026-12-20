# Phase 25: Shipped asset contract and delivery channel - Context

**Gathered:** 2026-12-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Ship the UI catalog's chrome stylesheet and the three canvas hooks as committed package assets under `priv/static`, serve both from digest-addressed URLs with immutable caching and the configured CSP nonce, make `csp_nonce_assign_key` a validated router option adopted by the workbench render, and fail CI when a committed asset drifts from its authored source. The `tarball_test` contract change lands in its own test-only PR; implementation lands in separate PRs (ADR 0021). No new dependency, no new CI job, `ci.yml` stays under its cap. Requirements: ASSET-01, ASSET-02, ASSET-03, ASSET-04, ASSET-05, ASSET-06. The real-browser proof is Phase 26 and stays `not-run` here.

</domain>

<decisions>
## Implementation Decisions

### Asset serving and URL contract
- Serve both assets from a plain compile-time-embedded `Fablebook.Assets` module (the LiveDashboard pattern): `@external_resource` plus `File.read!`, lowercase MD5, and two precise `get` routes at `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest` — **Reversibility:** costly — the URL shape is a public contract that hosts, docs, tests and cached URLs depend on, so changing it later is a coordinated host/doc/test change.
- `Fablebook.Assets` sets `content-type: text/css` and `text/javascript`, `cache-control: public, max-age=31536000, immutable`, and answers 404 when the requested digest does not match the shipped bytes; it never serves stale content under an immutable URL.
- `Plug.Static` is rejected for this: it can only put the digest in a `?vsn=` query string for un-digested packaged filenames, which is weaker for caching and does not match ADR 0005's "MD5-hashed URLs".
- The asset base is mount-prefixed (`<mount>/assets`) and computed with `Phoenix.Router.scoped_path/2` in emitted router code, then carried to `BookLive` through a `live_session` session MFA (the LiveDashboard `__session__` pattern). Verified gotcha: `scoped_path/2` raises during macro expansion but works in emitted code inside the scope block; hand-wired hosts pass the same literal base.
- `Fablebook.Assets` exposes the digest and URL builders so the macro, hand-wired hosts and tests all derive the same URLs.

### Hook registration contract
- The shipped bundle is one classic IIFE that assigns `window.FablebookHooks = {FablebookCanvas, FablebookCopyScenario, FablebookJourneySteps}` — **Reversibility:** costly — this is the adopter-facing contract documented in README and `usage-rules.md` and relied on by both hosts; changing it later is a coordinated docs and host change.
- Hosts merge it in one line at LiveSocket construction: `hooks: {...colocatedHooks, ...(window.FablebookHooks || {})}`. The library and installer never edit the host `app.js` (ADR 0019); the installer emits the line as a notice.
- `BookLive.render/1` emits a classic (no `defer`, no `async`) nonce'd `<script src={digest js}>` and a nonce'd `<link rel="stylesheet" href={digest css}>` for the workbench, and the canvas branch emits the script and the stylesheet the canvas document needs. Verified: a classic body script executes before the host's deferred head `app.js`, so the global exists at `new LiveSocket`.
- The bundle must be a classic IIFE, not an ES module, because module scripts are deferred by default and lose the ordering guarantee. No `eval`, no `new Function`, no inline JS, and no inline-style writes (so `style_attr_test` passes unchanged).
- The canvas iframe gets the hooks from the same global through the host root layout's `app.js`; the script tag emitted by the canvas branch runs before that deferred script.

### CSS extraction boundary
- Authored source lives at `assets/css/fablebook.css` and `assets/js/fablebook.js`; the committed copies live at `priv/static/fablebook.css` and `priv/static/fablebook.js`. Authored sources are not packaged; only `priv/static` ships.
- Move only chrome rules: `.ui-catalog` and its descendants, `.canvas-shell`, `.canvas-document`, `#book-canvas`, `#canvas-status`, and the workbench component, journey, scenario and screen rules. Keep host rules in the host: `:root`, `@font-face`, `body`, `*`, `::selection`, caret and input rules, base `a`/`h1`/`h2`/`p`, the focus-visible outline, `.host-home` and `.primary-link`.
- Base element rules the chrome depends on are re-expressed under `.ui-catalog` in the shipped stylesheet where leaving them global would leak into the host page. The shipped stylesheet contains no host `:root`, font-face, theme or `body` rules.
- The shipped stylesheet is linked in both the workbench and the canvas document, because the canvas needs `.canvas-document` and `#book-canvas` styling after extraction. ADR 0003's placement-CSS channel is amended to a digest-addressed link, not an inline `<style>`.

### Router option and nonce
- `csp_nonce_assign_key` is a validated literal atom option, default `:csp_nonce`. Unknown router options already raise a typed `CompileError` through NimbleOptions; that behavior is kept and covered by a test.
- The workbench render reads the configured key, not a hardcoded `:csp_nonce`, and carries it on every Fablebook-authored `<link>` and `<script>` tag.
- External script and stylesheet tags carry the nonce as well as inline tags. A host CSP with `'self'` may also allow them, but the nonce makes a nonce-only policy work.
- The `live_session` session MFA reads `conn.assigns[csp_nonce_assign_key]`, so the nonce survives the connected mount; the existing `assign_new` default stays only as a fallback for direct mounts and tests.

### Drift check and CI shape
- The drift check is a contract test (`test/contract/asset_drift_test.exs`) comparing authored source bytes to the committed `priv/static` bytes. It runs in the existing `mix ci` lane: no new CI job, no new `ci.yml` lines, and the workflow stays under 250 lines.
- A small `bin/build_chrome_assets` copies the two authored files into `priv/static`; the drift test's failure message names it. The copy is byte-for-byte, with no minification or build tool.
- No new dependency: no `tailwind` or `esbuild` Hex packages. The chrome is hand-authored plain CSS and the bundle is hand-authored JS. ADR 0005's build clause is amended to the authored-asset plus drift-check model.

### Package and contract sequencing
- `mix.exs` package `files:` gains exactly `priv/static/fablebook.css` and `priv/static/fablebook.js`; every other `priv/` path stays denied, including `priv/static/app.js`.
- ADR 0021 sequencing: the first PR changes `test/contract/tarball_test.exs` only (allow exactly the two paths, keep the `priv/static/app.js` rejection control, and sequence the allowlist and exact-set assertion so every PR stays green). The asset and package implementation lands in separate PRs.
- ADR amendments (0005 asset shape and authored-asset drift clause, 0003 placement-CSS channel, 0019 hook registration path) are documentation and may land with or before the implementation; the contract-test PR contains no implementation.
- Phase 26 owns host consumption and the browser proof. Phase 25 must not claim a styled fresh host or mounted hooks from server-side presence alone.

### Verification
- ASSET-01: the tarball test proves the exact two asset paths ship and every other `priv/` path is rejected.
- ASSET-02: a content test proves the shipped CSS defines the required chrome selectors and contains no `:root`, `@font-face`, or `body` rule.
- ASSET-03: a content test proves the shipped JS defines all three hook names and the Phase 24 navigation interception.
- ASSET-04: plug tests prove the digest URLs, content types, immutable header, and stale-digest 404; render tests prove the nonce appears on the tags.
- ASSET-05: router tests prove the default key, a custom key, and the typed unknown-option error.
- ASSET-06: the drift test passes on an unchanged tree and fails on a mutated copy (negative control).
- Browser-level claims stay `not-run` until Phase 26's hosted `e2e` receipt.

### Decided autonomously
- [Serving] Q: "Embedded plug or Plug.Static?" → Selected: "Embedded `Fablebook.Assets` plug" — a module-internal choice; the URL shape is decided separately and the module can be replaced locally.
- [Serving] Q: "Digest in the path or the query string?" → Selected: "Path segment, `css-:digest` and `js-:digest`" — follows ADR 0005 and LiveDashboard; changing it later stays inside the same module and its callers.
- [CSS] Q: "Where do authored sources live?" → Selected: "`assets/css` and `assets/js`" — an internal layout choice; moving two files is local and cheap.
- [Drift] Q: "New CI job or contract test?" → Selected: "Contract test in the existing lane" — deleting or moving a test is local and cheap.
- [Bundle] Q: "IIFE or ES module?" → Selected: "Classic IIFE" — a file-level choice; the load-order reason is documented, and swapping the wrapper is local.
- [Naming] Q: "Asset route and helper names?" → Selected: "`css-:digest`, `js-:digest`, `Fablebook.Assets`" — internal names, cheap to rename before release.
- [Package] Q: "Ship the authored sources in the Hex package?" → Selected: "No; ship only `priv/static`" — a one-line package list change.

### Claude's Discretion
- The exact chrome selector list, which base element rules to re-express under `.ui-catalog`, test names and assertion wording, and the `bin/build_chrome_assets` implementation.
- Whether the canvas branch links the full shipped stylesheet or only the canvas-related subset, provided the canvas document is styled.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.Router` already validates options with NimbleOptions and raises typed `CompileError`s; `canvas_pipeline` and `canvas_root_layout` are the current options.
- `Fablebook.BookLive` already assigns `:csp_nonce` and renders the workbench and canvas branches from one `render/1`.
- `Phoenix.LiveDashboard.Assets` (in the vanilla host's deps) is the proven compile-time-embed plus MD5 plus immutable-cache pattern; its `__session__` is the proven nonce-passing pattern.
- `Phoenix.Router.scoped_path/2` is available in emitted router code and yields the mount-prefixed path.
- `test/contract/style_attr_test.exs` already scans `assets/js/**/*.{js,mjs,ts}`.
- `bin/verify_e2e` and the `e2e` lane already exist; Phase 26 extends them, not Phase 25.

### Established Patterns
- Contract tests live in `test/contract/` and are changed in their own PRs (ADR 0021).
- CI bodies live in `bin/verify_*` scripts; `ci.yml` is at 239/250 lines.
- The operator host hand-wires its router and root layout in `hosts/operator/lib/operator_host.ex`; vanilla uses the `fablebook/3` macro.
- Both hosts load `app.js` with `defer` in the root layout `<head>`.

### Integration Points
- `lib/fablebook/router.ex` (option schema, asset routes, session MFA), `lib/fablebook/book_live.ex` (nonce key and render tags), `lib/fablebook/assets.ex` (new), `assets/css/fablebook.css` and `assets/js/fablebook.js` (new authored sources), `priv/static/` (new committed copies), `mix.exs` package `files:`, `test/contract/tarball_test.exs` (test-only PR), `test/contract/asset_drift_test.exs` (new), `test/fablebook/router_canvas_test.exs`, `docs/adr/0005`, `docs/adr/0003`, `docs/adr/0019`.

</code_context>

<specifics>
## Specific Ideas

- Use the LiveDashboard asset module and `__session__` pattern rather than inventing a new delivery mechanism.
- Keep the contract-test change isolated so every PR is green while the allowlist and the implementation land in sequence.
- The shipped CSS and JS must stay byte-identical to their authored sources; the drift test is the guard, not a build step.

</specifics>

<deferred>
## Deferred Ideas

- LiveView live navigation into the workbench does not execute a `BookLive`-rendered script; current flows are full document loads. Host root-layout script tags are the hardening path if a real flow needs it.
- Best-effort self-registration into `window.liveSocket` is not the contract; revisit only if adopters cannot edit `app.js`.
- `on_mount` and `live_session_name` router options named in ADR 0005 are not required by ASSET-05 and stay out of this phase.
- The operator's full canvas status protocol on vanilla and font-file fidelity on vanilla remain deferred from Phase 24.

</deferred>
