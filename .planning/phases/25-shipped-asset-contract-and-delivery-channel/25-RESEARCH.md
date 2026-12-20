# Phase 25: Shipped asset contract and delivery channel - Research

**Researched:** 2026-12-19
**Domain:** Phoenix library asset packaging, digest-addressed serving, CSP nonce propagation, classic browser hook bundles, CI drift contracts
**Confidence:** HIGH for the in-repo mechanism; LOW/ASSUMED for browser-observable behavior (Phase 26 owns the browser proof)

## User Constraints (from CONTEXT.md)

<user_constraints>

### Locked Decisions

#### Asset serving and URL contract
- Serve both assets from a plain compile-time-embedded `Fablebook.Assets` module (the LiveDashboard pattern): `@external_resource` plus `File.read!`, lowercase MD5, and two precise `get` routes at `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest` — **Reversibility:** costly — the URL shape is a public contract that hosts, docs, tests and cached URLs depend on, so changing it later is a coordinated host/doc/test change.
- `Fablebook.Assets` sets `content-type: text/css` and `text/javascript`, `cache-control: public, max-age=31536000, immutable`, and answers 404 when the requested digest does not match the shipped bytes; it never serves stale content under an immutable URL.
- `Plug.Static` is rejected for this: it can only put the digest in a `?vsn=` query string for un-digested packaged filenames, which is weaker for caching and does not match ADR 0005's "MD5-hashed URLs".
- The asset base is mount-prefixed (`<mount>/assets`) and computed with `Phoenix.Router.scoped_path/2` in emitted router code, then carried to `BookLive` through a `live_session` session MFA (the LiveDashboard `__session__` pattern). Verified gotcha: `scoped_path/2` raises during macro expansion but works in emitted code inside the scope block; hand-wired hosts pass the same literal base.
- `Fablebook.Assets` exposes the digest and URL builders so the macro, hand-wired hosts and tests all derive the same URLs.

#### Hook registration contract
- The shipped bundle is one classic IIFE that assigns `window.FablebookHooks = {FablebookCanvas, FablebookCopyScenario, FablebookJourneySteps}` — **Reversibility:** costly — this is the adopter-facing contract documented in README and `usage-rules.md` and relied on by both hosts; changing it later is a coordinated docs and host change.
- Hosts merge it in one line at LiveSocket construction: `hooks: {...colocatedHooks, ...(window.FablebookHooks || {})}`. The library and installer never edit the host `app.js` (ADR 0019); the installer emits the line as a notice.
- `BookLive.render/1` emits a classic (no `defer`, no `async`) nonce'd `<script src={digest js}>` and a nonce'd `<link rel="stylesheet" href={digest css}>` for the workbench, and the canvas branch emits the script and the stylesheet the canvas document needs. Verified: a classic body script executes before the host's deferred head `app.js`, so the global exists at `new LiveSocket`.
- The bundle must be a classic IIFE, not an ES module, because module scripts are deferred by default and lose the ordering guarantee. No `eval`, no `new Function`, no inline JS, and no inline-style writes (so `style_attr_test` passes unchanged).
- The canvas iframe gets the hooks from the same global through the host root layout's `app.js`; the script tag emitted by the canvas branch runs before that deferred script.

#### CSS extraction boundary
- Authored source lives at `assets/css/fablebook.css` and `assets/js/fablebook.js`; the committed copies live at `priv/static/fablebook.css` and `priv/static/fablebook.js`. Authored sources are not packaged; only `priv/static` ships.
- Move only chrome rules: `.ui-catalog` and its descendants, `.canvas-shell`, `.canvas-document`, `#book-canvas`, `#canvas-status`, and the workbench component, journey, scenario and screen rules. Keep host rules in the host: `:root`, `@font-face`, `body`, `*`, `::selection`, caret and input rules, base `a`/`h1`/`h2`/`p`, the focus-visible outline, `.host-home` and `.primary-link`.
- Base element rules the chrome depends on are re-expressed under `.ui-catalog` in the shipped stylesheet where leaving them global would leak into the host page. The shipped stylesheet contains no host `:root`, font-face, theme or `body` rules.
- The shipped stylesheet is linked in both the workbench and the canvas document, because the canvas needs `.canvas-document` and `#book-canvas` styling after extraction. ADR 0003's placement-CSS channel is amended to a digest-addressed link, not an inline `<style>`.

#### Router option and nonce
- `csp_nonce_assign_key` is a validated literal atom option, default `:csp_nonce`. Unknown router options already raise a typed `CompileError` through NimbleOptions; that behavior is kept and covered by a test.
- The workbench render reads the configured key, not a hardcoded `:csp_nonce`, and carries it on every Fablebook-authored `<link>` and `<script>` tag.
- External script and stylesheet tags carry the nonce as well as inline tags. A host CSP with `'self'` may also allow them, but the nonce makes a nonce-only policy work.
- The `live_session` session MFA reads `conn.assigns[csp_nonce_assign_key]`, so the nonce survives the connected mount; the existing `assign_new` default stays only as a fallback for direct mounts and tests.

#### Drift check and CI shape
- The drift check is a contract test (`test/contract/asset_drift_test.exs`) comparing authored source bytes to the committed `priv/static` bytes. It runs in the existing `mix ci` lane: no new CI job, no new `ci.yml` lines, and the workflow stays under 250 lines.
- A small `bin/build_chrome_assets` copies the two authored files into `priv/static`; the drift test's failure message names it. The copy is byte-for-byte, with no minification or build tool.
- No new dependency: no `tailwind` or `esbuild` Hex packages. The chrome is hand-authored plain CSS and the bundle is hand-authored JS. ADR 0005's build clause is amended to the authored-asset plus drift-check model.

#### Package and contract sequencing
- `mix.exs` package `files:` gains exactly `priv/static/fablebook.css` and `priv/static/fablebook.js`; every other `priv/` path stays denied, including `priv/static/app.js`.
- ADR 0021 sequencing: the first PR changes `test/contract/tarball_test.exs` only (allow exactly the two paths, keep the `priv/static/app.js` rejection control, and sequence the allowlist and exact-set assertion so every PR stays green). The asset and package implementation lands in separate PRs.
- ADR amendments (0005 asset shape and authored-asset drift clause, 0003 placement-CSS channel, 0019 hook registration path) are documentation and may land with or before the implementation; the contract-test PR contains no implementation.
- Phase 26 owns host consumption and the browser proof. Phase 25 must not claim a styled fresh host or mounted hooks from server-side presence alone.

#### Verification
- ASSET-01: the tarball test proves the exact two asset paths ship and every other `priv/` path is rejected.
- ASSET-02: a content test proves the shipped CSS defines the required chrome selectors and contains no `:root`, `@font-face`, or `body` rule.
- ASSET-03: a content test proves the shipped JS defines all three hook names and the Phase 24 navigation interception.
- ASSET-04: plug tests prove the digest URLs, content types, immutable header, and stale-digest 404; render tests prove the nonce appears on the tags.
- ASSET-05: router tests prove the default key, a custom key, and the typed unknown-option error.
- ASSET-06: the drift test passes on an unchanged tree and fails on a mutated copy (negative control).
- Browser-level claims stay `not-run` until Phase 26's hosted `e2e` receipt.

### Claude's Discretion
- The exact chrome selector list, which base element rules to re-express under `.ui-catalog`, test names and assertion wording, and the `bin/build_chrome_assets` implementation.
- Whether the canvas branch links the full shipped stylesheet or only the canvas-related subset, provided the canvas document is styled.

### Deferred Ideas (OUT OF SCOPE)
- LiveView live navigation into the workbench does not execute a `BookLive`-rendered script; current flows are full document loads. Host root-layout script tags are the hardening path if a real flow needs it.
- Best-effort self-registration into `window.liveSocket` is not the contract; revisit only if adopters cannot edit `app.js`.
- `on_mount` and `live_session_name` router options named in ADR 0005 are not required by ASSET-05 and stay out of this phase.
- The operator's full canvas status protocol on vanilla and font-file fidelity on vanilla remain deferred from Phase 24.

</user_constraints>

## Summary

Phase 25 has almost no external research surface. Every mechanism it needs is already installed in the repo: `Phoenix.LiveDashboard.Assets` proves compile-time embedding plus MD5 plus immutable caching `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex:1-50]`, `Phoenix.LiveDashboard.Router.__session__/…` proves per-request nonce propagation through a `live_session` session MFA `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/router.ex:300-335,357-410]`, and `Phoenix.Router.scoped_path/2` proves the mount-prefixed base `[VERIFIED: hosts/vanilla/deps/phoenix/lib/phoenix/router.ex:1361-1364; probe output "emitted-code scoped_path => /dev/fablebook"]`. I verified each of those against the installed source and with throwaway probes (`mix run`). The phase therefore has a precise, low-risk implementation path.

The real risk is not the mechanism. It is the surrounding contracts. Three existing checks fail the moment the smallest correct diff lands: `test/contract/mount_literal_ast_test.exs` (it pattern-matches the catalog session as a map literal and its `get`-route finder will match the new asset routes) `[VERIFIED: test/contract/mount_literal_ast_test.exs:92-135]`, `bin/verify_root_dependency_boundary` (it rejects every added or removed `mix.exs` line, including the package `files:` change) `[VERIFIED: bin/verify_root_dependency_boundary:160-178]`, and the `tarball_test` exact-set assertion (it must stay green before the assets exist and strict after) `[VERIFIED: test/contract/tarball_test.exs:11-12,139-140]`. All three must be handled by a test-only PR or a script update before/with the implementation. The chrome extraction also has a hard boundary: the operator stylesheet mixes host and chrome rules, and removing chrome from the host in this phase would regress the operator and break its CSS tests `[VERIFIED: hosts/operator/priv/static/assets/app.css:1-1062; hosts/operator/test/operator_host_test.exs:221,372,481,507]`. Phase 25 should author the shipped copy, keep the host copy, and let Phase 26 remove and rewire it.

**Primary recommendation:** Follow the LiveDashboard asset plug and session-MFA patterns exactly, land a test-only PR first that updates `tarball_test` and `mount_literal_ast_test`, and update `bin/verify_root_dependency_boundary` in the implementation PR that changes `mix.exs` package `files:`.

**Provenance convention:** `[VERIFIED: path:lines]` means the source-of-truth file was opened with `Read` this session (or a probe was executed and its output is quoted); `[VERIFIED: probe command]` means a throwaway `mix run` probe produced the quoted output; `[CITED: …]` means referenced documentation; `[ASSUMED]` means training knowledge not verified this session. No web search or package lookup was needed: every mechanism is in the repo or its installed dependencies.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Chrome CSS and hook JS authoring | Source tree (`assets/`) | — | Hand-authored; no build tool, no Node (ADR 0018, CONTEXT). |
| Asset byte storage | Package (`priv/static/`) | — | Only `priv/static` ships; authored sources do not (CONTEXT). |
| Digest computation and URL building | Compile time (`Fablebook.Assets`) | Router macro | One module derives the digest and the URL; the macro and tests call the same builder. |
| Asset serving | API/backend (Phoenix plug) | CDN/browser cache | Embedded bytes, `text/css`/`text/javascript`, immutable cache, stale-digest 404. |
| Mount-prefixed base | Router compile time (`scoped_path/2`) | LiveView session | `scoped_path/2` raises during macro expansion; it works in emitted code inside the scope. |
| Nonce propagation | Frontend server (`live_session` session MFA) | Browser document tags | `conn.assigns[csp_nonce_assign_key]` survives the connected mount via the session. |
| Chrome styling | Browser (stylesheet) | — | Applies in the UI catalog and in the Canvas document; must not leak host rules. |
| Hook registration | Browser (classic IIFE global) | Host `LiveSocket` construction | The host merges `window.FablebookHooks`; the library never edits host `app.js` (ADR 0019). |
| Drift detection | CI test (`mix ci`) | — | A contract test compares authored and committed bytes; no new CI job. |
| Package contract | Build (`mix.exs` + Hex) | CI test | `files:` lists exactly the two assets; `tarball_test` enforces the exact set. |

Tier ownership is derived from the verified mechanisms below: compile-time embedding `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex:1-50]`, the `live_session` session MFA `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/router.ex:300-335]`, and `path_params` being set before the route plug runs `[VERIFIED: hosts/vanilla/deps/phoenix/lib/phoenix/router/route.ex:192-196]`.

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| ASSET-01 | `mix hex.build` includes exactly `priv/static/fablebook.css` and `priv/static/fablebook.js`; every other `priv/` path stays rejected. | `mix.exs:77` package `files:`; `tarball_test.exs` allowlist/denied/packaged logic; verified Hex probe. |
| ASSET-02 | The shipped stylesheet defines the chrome classes and contains no host `:root`, font-face or `body` rules. | Exact extraction boundary from `hosts/operator/priv/static/assets/app.css`; content-test regex strategy. |
| ASSET-03 | The shipped bundle defines `FablebookCanvas` (with Phase 24 interception), `FablebookCopyScenario`, `FablebookJourneySteps`. | Operator and vanilla hook sources; the delta and the bundle assembly. |
| ASSET-04 | Digest-addressed stylesheet and hook bundle with immutable caching; every Fablebook tag carries the configured nonce. | LiveDashboard `Assets` plug and `__session__` MFA patterns; verified probes. |
| ASSET-05 | `csp_nonce_assign_key` is a validated router option (default `:csp_nonce`); unknown options fail typed. | `router.ex:30-33`, `resolve_canvas_options/2`; NimbleOptions probe. |
| ASSET-06 | A CI drift check fails when a committed asset differs from its source and passes unchanged. | New `test/contract/asset_drift_test.exs`; `mix ci` runs it; `bin/build_chrome_assets`. |

Every "Research Support" cell above is backed by a source opened this session; the exact paths and line ranges are repeated in **Sources** below.

## Standard Stack

### Core

| Library / Tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| Elixir | 1.20.4 (OTP 29.1.2) | Language, `Base`, `File`, `Path`, `:crypto` | Repo toolchain; `.tool-versions` pins it. |
| Phoenix | 1.8.18 (installed) | `Phoenix.Router`, `scoped_path/2`, route macros | Existing runtime dep (ADR 0018). |
| Phoenix LiveView | 1.2.18 (installed) | `live_session` session MFA, `BookLive`, HEEx | Existing runtime dep (ADR 0018). |
| Plug | transitive via Phoenix | `Plug.Conn` headers, `send_resp`, `halt` | Already in the prod closure; no new dep. |
| NimbleOptions | 1.1.x (existing) | Router option schema and typed validation | Already used by `Fablebook.Router`. |

### Supporting (tests only)

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| ExUnit | stdlib | Unit/contract tests | Every new test. |
| `LazyHTML` | `~> 0.1.16` (existing) | Parse rendered HTML and query tags | Render tests for `<link>`/`<script>`/nonce. |
| `Plug.Test` | transitive | Build a conn for the asset plug | Plug tests without an endpoint. |

Versions read this session: `.tool-versions` pins `elixir 1.20.4-otp-29` and `erlang 29.1.2` `[VERIFIED: .tool-versions]`; the installed lockfile pins `phoenix_live_view` 1.2.18 and Phoenix 1.8.18 `[VERIFIED: hosts/vanilla/mix.lock:20-25]`; the library's own `mix.exs` declares no new dependency `[VERIFIED: mix.exs:48-62]`.

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Embedded `Fablebook.Assets` plug | `Plug.Static` with `?vsn=` | Rejected: digest belongs in the path; `?vsn=` is weaker for immutable caching (CONTEXT). |
| Hand-authored CSS/JS + drift check | `tailwind`/`esbuild` Hex build | Rejected: new deps, new build step, contradicts the milestone decision (ADR 0018, CONTEXT). |
| Classic IIFE | ES module | Rejected: modules are deferred; the global would not exist at `new LiveSocket`. |
| `live_session` session MFA | Hardcoded `:csp_nonce` or `on_mount` | Rejected: ASSET-05 requires a validated option; the nonce must survive the connected mount. |
| MD5 path digest | SHA-256 | ADR 0005/CONTEXT lock MD5; it is a cache-busting digest, not a security control. |

**Installation:** none. No `mix.exs` dependency changes; `dependency_budget_test` and `bin/verify_root_dependency_boundary` forbid them.

## Package Legitimacy Audit

No external packages are installed or added in this phase. The gate is not applicable. The only `mix.exs` change is the package `files:` allowlist, which `bin/verify_root_dependency_boundary` must explicitly permit (see Pitfall 4).

## Architecture Patterns

### System Architecture Diagram

```
assets/css/fablebook.css ──(bin/build_chrome_assets, byte copy)──> priv/static/fablebook.css
assets/js/fablebook.js   ──(bin/build_chrome_assets, byte copy)──> priv/static/fablebook.js
        │                                                                    │
        │ (asset_drift_test compares bytes)                                  │ (compile-time @external_resource + File.read!)
        ▼                                                                    ▼
test/contract/asset_drift_test.exs                              Fablebook.Assets
                                                                  ├─ @css / @js binaries
                                                                  ├─ current_hash(:css|:js)  (lowercase MD5)
                                                                  └─ url(:css|:js, base)
                                                                         │
Router macro (emitted code inside scope)                                 │
  scoped_path(__MODULE__, path) <> "/assets" ──> live_session session MFA │
  get "<path>/assets/css-:digest" ────────────────────────────────────────┤
  get "<path>/assets/js-:digest"  ────────────────────────────────────────┤
                                                                         ▼
                                                          Fablebook.Assets.call/2
                                                          200 text/css|text/javascript
                                                          cache-control: public, max-age=31536000, immutable
                                                          404 when digest != current_hash
                                                                         │
BookLive.mount(session: book, asset_base, csp_nonce_assign_key, csp_nonce)│
  assign_new(csp_nonce_assign_key, nonce)                                 │
                                                                         ▼
BookLive.render/1
  <link rel="stylesheet" href={Fablebook.Assets.url(:css, asset_base)} nonce={nonce}>
  <script src={Fablebook.Assets.url(:js, asset_base)} nonce={nonce}></script>   (classic, no defer/async)
                                                                         │
Browser: styles the UI catalog and Canvas; script executes during parsing, before the host's deferred app.js
Host app.js (Phase 26): hooks: {...colocatedHooks, ...(window.FablebookHooks || {})}
```

### Recommended Project Structure

```
assets/
├── css/fablebook.css          # authored chrome source
└── js/fablebook.js            # authored classic IIFE hooks
priv/
└── static/
    ├── fablebook.css          # committed copy, byte-identical
    └── fablebook.js           # committed copy, byte-identical
lib/fablebook/
├── assets.ex                  # compile-time embed, MD5, URL builder, Plug
├── router.ex                  # option schema, asset routes, session MFA
└── book_live.ex               # nonce-key adoption, asset tags
bin/build_chrome_assets        # byte copy authored -> committed
test/contract/
├── tarball_test.exs           # test-only PR: conditional exact-set allowlist
├── mount_literal_ast_test.exs # test-only PR: session MFA matcher
├── asset_drift_test.exs       # new in the CSS PR; its glob covers the JS pair
├── asset_css_content_test.exs # new, CSS PR
└── asset_js_content_test.exs  # new, delivery/JS PR
test/fablebook/
├── assets_delivery_test.exs   # new: plug headers/404 plus render tags/nonce
└── router_canvas_test.exs     # add asset-route/session/option tests
```

### Pattern 1: Compile-time embedded asset plug (LiveDashboard)

**What:** Read the committed bytes at compile time, record `@external_resource`, compute a lowercase MD5, and serve the bytes with exact headers.

**When to use:** This phase's two assets.

**Verified source:** `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex:1-50]`

```elixir
css_path = Path.join(__DIR__, "../../../../dist/css/app.css")
@external_resource css_path
@css File.read!(css_path)

@hashes %{
  :css => Base.encode16(:crypto.hash(:md5, @css), case: :lower),
  :js => Base.encode16(:crypto.hash(:md5, @js), case: :lower)
}

def call(conn, asset) do
  {contents, content_type} = contents_and_type(asset)

  conn
  |> put_resp_header("content-type", content_type)
  |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
  |> put_private(:plug_skip_csrf_protection, true)
  |> send_resp(200, contents)
  |> halt()
end

defp contents_and_type(:css), do: {@css, "text/css"}
defp contents_and_type(:js), do: {@js, "text/javascript"}
```

Adaptation for Fablebook: use `Path.join(__DIR__, "../../priv/static/fablebook.css")` (from `lib/fablebook/assets.ex`), add a `url/2` builder, and add a digest check before `send_resp` so a stale digest returns 404. LiveDashboard does **not** validate the digest; Fablebook must (CONTEXT).

### Pattern 2: Session MFA for the per-request nonce and compile-time base

**What:** Emit `live_session` with `session: {Fablebook.Router, :__session__, [book, base, key]}`. `scoped_path/2` is evaluated at router compile time in the emitted code; the MFA runs per request and reads `conn.assigns[key]`.

**When to use:** Both the catalog and canvas `live_session` blocks.

**Verified source:** `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/router.ex:300-335,357-410]`.

Verified probe (router compiled in `MIX_ENV=test`) `[VERIFIED: mix run /tmp/probe_session_mfa.exs]`:

```text
session: %{
  extra: %{
    session: {ProbeSessionMFA, :__session__, ["/dev/fablebook/assets", :csp_nonce]}
  },
  name: :probe_catalog
}
```

The `scoped_path/2` call must be in the emitted quote, not the macro body `[VERIFIED: mix run /tmp/probe_scoped_path.exs]`:

```text
emitted-code scoped_path => /dev/fablebook
```

Calling it during macro expansion fails `[VERIFIED: mix run /tmp/probe_scoped_path_macro.exs]`:

```text
** (UndefinedFunctionError) ... Module.get_attribute(nil, ...)
    (phoenix 1.8.18) lib/phoenix/router/scope.ex:295: Phoenix.Router.Scope.get_attribute/2
    expanding macro: ProbeScopedMacro.Macro.call/1
```

### Pattern 3: Classic IIFE hook global

**What:** One IIFE assigns `window.FablebookHooks`; the host merges it at `new LiveSocket`.

**When to use:** `assets/js/fablebook.js` and the committed copy.

**Source to unify:** `[VERIFIED: hosts/vanilla/assets/js/app.js:41-101]` (Phase 24 interception) plus `[VERIFIED: hosts/operator/priv/static/assets/app.js:2-13,203-253,256-269]` (announce, copy hook, journey hook, canvas-side status responder).

```js
(() => {
  const announceCanvasState = (state, screen) => { /* postMessage */ };

  const FablebookCanvas = {
    mounted() {
      const intercept = (event) => { /* Phase 24 interception */ };
      this.intercept = intercept;
      this.el.addEventListener("click", intercept, true);
      this.el.addEventListener("submit", intercept, true);
      announceCanvasState("ready", this.el.dataset.screen);
    },
    destroyed() {
      this.el.removeEventListener("click", this.intercept, true);
      this.el.removeEventListener("submit", this.intercept, true);
    }
  };

  window.FablebookHooks = {
    FablebookCanvas,
    FablebookCopyScenario,
    FablebookJourneySteps
  };
})();
```

The bundle must not contain the parent-side Canvas status watcher, the mobile `Browse`/`Attrs` toggles, LiveSocket construction, CSRF, or topbar. Those stay host-owned (UI-SPEC).

### Anti-Patterns to Avoid

- **`Plug.Static` with `?vsn=`:** moves the digest to the query string and is weaker for immutable caching (CONTEXT).
- **ES module bundle:** deferred by default; the global is not ready at `new LiveSocket`.
- **Inline `<style>` or inline script:** violates ADR 0003's amended channel and `style_attr_test`.
- **Hardcoded `:csp_nonce` in the render:** ASSET-05 requires the configured key.
- **Serving current bytes under a stale digest:** never do this under an immutable URL; 404.
- **Removing chrome from `hosts/operator/priv/static/assets/app.css` in Phase 25:** regresses the operator and breaks its CSS assertions; Phase 26 owns removal and consumption.
- **A second `## Amendments` heading in ADR 0003:** `canvas_claims_test` treats more than one amendments heading as a violation.
- **Editing an existing contract test in the implementation PR:** ADR 0021 forbids it; use the test-only PR.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Static asset serving with immutable caching | A controller or `Plug.Static` wrapper | The LiveDashboard embedded plug pattern | Proven, small, no file I/O per request. |
| Digest computation | A custom hasher or timestamp | `:crypto.hash(:md5, bytes)` + `Base.encode16(..., case: :lower)` | ADR 0005 pattern; deterministic. |
| Mount-prefixed URLs | String concatenation from a guessed mount | `Phoenix.Router.scoped_path/2` in emitted router code | Handles nested scopes; verified. |
| Nonce propagation into the connected mount | Reading `conn` in the LiveView | `live_session` session MFA (LiveDashboard `__session__`) | The documented, proven path. |
| CSP nonce generation | Library-generated nonce | Host pipeline (operator/vanilla) | The host owns the CSP header; the library only reads the assign. |
| Browser hook registration | Editing host `app.js` | One-line merge of `window.FablebookHooks` | ADR 0019; installer emits a notice. |
| Drift detection | A build step or a new CI job | A cheap contract test in `mix ci` | No new CI job; `ci.yml` stays under cap. |

**Key insight:** every mechanism in this phase already has a proven in-repo or installed-dependency implementation. The work is wiring and contract sequencing, not invention.

## Delivery Sequencing (ADR 0021)

ADR 0021's guard (enforced by `test/planning/contract_rule_test.exs:9,41-42`) is:

```
{"test/contract/", ["lib/", ".github/"]}
```

Adding a guard file (`A`) is allowed with `lib/` changes; modifying one (`M`) is not. The phase therefore needs:

| PR | Contents | Why green |
|----|----------|-----------|
| 1. Docs | ADR 0005, ADR 0003, ADR 0019 amendments; local `.claude/CLAUDE.md` note (gitignored) | No code; no guard changes. |
| 2. Test-only | `test/contract/tarball_test.exs` + `test/contract/mount_literal_ast_test.exs` | Only `test/contract/` `M`; no `lib/`/`.github/`. Must be green before the assets exist. |
| 3. CSS | `assets/css/fablebook.css`, `priv/static/fablebook.css`, CSS content test | New files; no existing guard modified. |
| 4. Delivery + JS | `assets/js/fablebook.js`, `priv/static/fablebook.js`, `lib/fablebook/assets.ex`, router asset routes + session MFA, `BookLive` tags, `mix.exs` package `files:`, `bin/verify_root_dependency_boundary`, drift test (new), JS content/plug/render/router tests | Existing contract tests unchanged; new contract tests are `A`. |
| 5. Nonce option | `csp_nonce_assign_key` schema/validation, session nonce, render adoption, tests | `lib/` + normal tests; no existing contract test modified. |

The drift test must land after both authored files exist. If CSS lands in PR 3 and JS in PR 4, put the drift test (covering both) in PR 4. Do not modify an existing drift test alongside an asset it guards.

## Common Pitfalls

### Pitfall 1: `scoped_path/2` in the macro body
**What goes wrong:** `Phoenix.Router.scoped_path(__MODULE__, path)` raises during macro expansion because the enclosing scope has not been registered and `__MODULE__` is not yet an atom.
**Why it happens:** the macro body runs while expanding, before the `scope` block sets the router scope stack.
**How to avoid:** put the call in the emitted `quote` inside the scope block `[VERIFIED: mix run /tmp/probe_scoped_path.exs]`.
**Warning signs:** `Module.get_attribute(nil, ...)` / `UndefinedFunctionError` during compile `[VERIFIED: mix run /tmp/probe_scoped_path_macro.exs]`.

### Pitfall 2: `mount_literal_ast_test` breaks on the session MFA
**What goes wrong:** the contract test matches the catalog session as a map literal and will not find the book in `{Fablebook.Router, :__session__, [book, ...]}`.
**Why it happens:** `find_live_session_book/1` matches only `session: {:%{}, _, [{"book", book}]}` `[VERIFIED: test/contract/mount_literal_ast_test.exs:126]`.
**How to avoid:** in the test-only PR, match both the map and the MFA tuple (`{:{}, _, [_, :__session__, [book | _]]}`) and remove or bypass the `find_router_get_args/1` branch. Keep the assertion that the book is the exact resolved module.

### Pitfall 3: asset `get` routes break the same contract test's `get` finder
**What goes wrong:** `find_router_get_args/1` returns the first `get` call; with the new asset routes it returns `["/fablebook/assets/css-:digest", ...]`, which does not match the existing case clause and raises `CaseClauseError`.
**Why it happens:** the test's `mounted_book/1` tries `find_router_get_args/1` first and only falls back on `nil` `[VERIFIED: test/contract/mount_literal_ast_test.exs:92-95,120-121]`.
**How to avoid:** the test-only PR should stop relying on `find_router_get_args/1` for the book and find the book in the session (map or MFA). This is verified by reading the test; the implementation PR must not touch it.

### Pitfall 4: `bin/verify_root_dependency_boundary` rejects the `mix.exs` package change
**What goes wrong:** every added line in `mix.exs` must match a tiny whitelist; every removed line must match a lock-only security-patch allowlist. Changing `files:` fails CI in the `core` and `floor` jobs and in `bin/verify_operator_host_prod`.
**Why it happens:** `check_dependency_delta/0` treats all `+`/`-` lines as dependency changes `[VERIFIED: bin/verify_root_dependency_boundary:160-178]`.
**How to avoid:** update the script in the same PR as the `mix.exs` change: add an `allowed_package_files_change/2` (or extend the existing allowlist) for the exact old/new `files:` lines, add positive and negative self-test cases (adding `priv/static/app.js` must still fail), and keep the self-test green.

### Pitfall 5: tarball test sequencing
**What goes wrong:** adding the assets to `expected_files` in the test-only PR fails because the files do not exist yet; leaving them out after the implementation weakens ASSET-01.
**Why it happens:** `expected_files/0` currently enumerates `lib` + `@top_level` + `hex_metadata.config` `[VERIFIED: test/contract/tarball_test.exs:11-12,139-140]`.
**How to avoid:** in the test-only PR, add `@assets ~w(priv/static/fablebook.css priv/static/fablebook.js)`; make `expected_files/0` include each asset only when `File.regular?/1` is true; exempt `@assets` from `denied?/1`; add `@assets` to `packaged?/1`; keep the `priv/static/app.js` rejection control. Before the assets exist the test is green; after they exist it is strict (a missing asset from the tarball fails).

### Pitfall 6: removing chrome from the operator host too early
**What goes wrong:** the operator loses chrome styling and its tests that read `hosts/operator/priv/static/assets/app.css` fail (`operator_host_test.exs` asserts `.catalog-main`, `.canvas-document`, bookmark markers, `.visually-hidden`, etc.).
**Why it happens:** Phase 26 owns host consumption (ASSET-07); Phase 25 only authors the shipped copy `[VERIFIED: .planning/REQUIREMENTS.md:24; hosts/operator/test/operator_host_test.exs:221,372,481,507]`.
**How to avoid:** keep the chrome rules in the operator CSS in Phase 25. Author `assets/css/fablebook.css` by copying the chrome subset. Phase 26 removes the host copy and wires consumption.

### Pitfall 7: unscoped base rules leak into the Canvas subject
**What goes wrong:** an unscoped `h1`/`p`/`*` rule in the shipped stylesheet changes the Canvas subject's computed styles and breaks the vanilla browser fidelity assertions (e.g. `fontSize == "18px"`, `fontWeight == "600"`).
**Why it happens:** the Canvas document contains the subject's own markup; ADR 0003 requires the host's styles to win there `[VERIFIED: hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs:42-95]`.
**How to avoid:** re-express base rules under `.ui-catalog` (and narrowly under `.canvas-document` for Fablebook's own unavailable/error panels). Scope `prefers-reduced-motion` to `.ui-catalog`/`.canvas-document` descendants, not `*`.

### Pitfall 8: `nonce` is dropped by a premature `assign_new`
**What goes wrong:** if `assign_defaults/2` pre-assigns `:csp_nonce` to nil, a later `assign_new(key, fn -> session_nonce end)` cannot set the session value.
**Why it happens:** `assign_new/3` only assigns when the key is absent `[VERIFIED: lib/fablebook/book_live.ex:1092]`.
**How to avoid:** assign the configured key with `assign_new(key, fn -> Map.get(session, "csp_nonce") end)` before any nil fallback; the existing `assign_new` private in the dead-render test must still win. Keep the fallback only for direct mounts/tests.

### Pitfall 9: content-type charset mismatch
**What goes wrong:** `put_resp_content_type("text/css")` emits `text/css; charset=utf-8`, which does not match the required exact `text/css`.
**How to avoid:** use `put_resp_header("content-type", "text/css")` / `"text/javascript"` `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex:35-42]`.

### Pitfall 10: ADR 0003's second amendments heading
**What goes wrong:** `test/planning/canvas_claims_test.exs` treats more than one `^## Amendments` heading as a violation.
**How to avoid:** use a singular `## Amendment (asset delivery, 2026-12-19)` heading, or append a bullet to the existing amendments block `[VERIFIED: test/planning/canvas_claims_test.exs:50-70]`. Do not add a second `## Reversal trigger`.

### Pitfall 11: `.claude/CLAUDE.md` is not tracked
**What goes wrong:** planning a commit for `.claude/CLAUDE.md` produces no diff in the PR.
**Why it happens:** `.gitignore:22` ignores `/.claude/`; `git ls-files .claude` is empty `[VERIFIED: .gitignore:22; git check-ignore .claude/CLAUDE.md]`.
**How to avoid:** update the local file if present, but treat ADR 0005 as the tracked source of truth. Do not make the phase depend on a commit to an ignored file.

### Pitfall 12: `style_attr_test` scans the authored JS
**What goes wrong:** `style=`, `setAttribute("style"`, or `cssText` in `assets/js/fablebook.js` fails `test/contract/style_attr_test.exs`.
**How to avoid:** the hook bundle uses no inline styles; CSSOM property writes are allowed by the test but avoid them too `[VERIFIED: test/contract/style_attr_test.exs:22-30]`.

## Code Examples

### Digest-addressed plug (adapted, verified pattern) `[VERIFIED: hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex:1-50]`

```elixir
defmodule Fablebook.Assets do
  @moduledoc false
  import Plug.Conn

  css_path = Path.join(__DIR__, "../../priv/static/fablebook.css")
  @external_resource css_path
  @css File.read!(css_path)

  js_path = Path.join(__DIR__, "../../priv/static/fablebook.js")
  @external_resource js_path
  @js File.read!(js_path)

  @hashes %{
    css: Base.encode16(:crypto.hash(:md5, @css), case: :lower),
    js: Base.encode16(:crypto.hash(:md5, @js), case: :lower)
  }

  def current_hash(kind) when kind in [:css, :js], do: @hashes[kind]

  def url(kind, base) when kind in [:css, :js] and is_binary(base),
    do: base <> "/" <> asset_name(kind) <> "-" <> current_hash(kind)

  def init(kind) when kind in [:css, :js], do: kind

  def call(conn, kind) when kind in [:css, :js] do
    {contents, content_type} = contents_and_type(kind)

    if conn.path_params["digest"] == current_hash(kind) do
      conn
      |> put_resp_header("content-type", content_type)
      |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
      |> put_private(:plug_skip_csrf_protection, true)
      |> send_resp(200, contents)
      |> halt()
    else
      conn
      |> send_resp(404, "Not Found")
      |> halt()
    end
  end

  defp contents_and_type(:css), do: {@css, "text/css"}
  defp contents_and_type(:js), do: {@js, "text/javascript"}
  defp asset_name(:css), do: "css"
  defp asset_name(:js), do: "js"
end
```

The exact implementation is Claude's discretion; the contract is the headers, the digest check, and the URL builder. The `@css`/`@js` module attributes are inlined at compile time, so `contents_and_type/1` reads them without runtime attribute lookup.

### Emitted router code (verified shape) `[VERIFIED: mix run /tmp/probe_session_mfa.exs; mix run /tmp/probe_scoped_path.exs]`

```elixir
quote do
  require Phoenix.Router
  require Phoenix.LiveView.Router

  # asset routes live in the enclosing scope, not the canvas pipeline scope
  Phoenix.Router.get(unquote(path) <> "/assets/css-:digest", Fablebook.Assets, :css,
    as: :fablebook_asset_css)

  Phoenix.Router.get(unquote(path) <> "/assets/js-:digest", Fablebook.Assets, :js,
    as: :fablebook_asset_js)

  Phoenix.LiveView.Router.live_session :fablebook_catalog,
    session: {Fablebook.Router, :__session__,
      [unquote(book), Phoenix.Router.scoped_path(__MODULE__, unquote(path)) <> "/assets", unquote(nonce_key)]} do
    Phoenix.LiveView.Router.live(unquote(path), Fablebook.BookLive, :catalog, as: :fablebook)
  end

  unquote(canvas_session)
end
```

`scoped_path/2` is evaluated at router compile time because the `quote` body runs inside the enclosing `scope` block. Verified: it returns `/dev/fablebook`; appending `/assets` gives `/dev/fablebook/assets`.

### Render tags (verified nil behavior) `[VERIFIED: mix run /tmp/probe_nonce_attr.exs]`

```heex
<link :if={@asset_base} rel="stylesheet" href={Fablebook.Assets.url(:css, @asset_base)} nonce={assigns[assigns.csp_nonce_assign_key]} />
<script :if={@asset_base} src={Fablebook.Assets.url(:js, @asset_base)} nonce={assigns[assigns.csp_nonce_assign_key]}></script>
```

Verified: `nonce={nil}` omits the attribute; `nonce={"abc"}` renders `nonce="abc"`. The script is classic: no `defer`, no `async`, no `type="module"`.

### Tarball test sequencing (test-only PR) `[VERIFIED: test/contract/tarball_test.exs:11-12,139-140; mix hex.build probe]`

```elixir
@assets ~w(priv/static/fablebook.css priv/static/fablebook.js)

defp expected_files do
  lib = for path <- Path.wildcard("lib/**", match_dot: true), File.regular?(path), do: path
  assets = Enum.filter(@assets, &File.regular?/1)
  Enum.sort(lib ++ @top_level ++ assets ++ ["hex_metadata.config"])
end

defp denied?(file) do
  file not in @assets and
    (String.starts_with?(file, @denied_prefixes) or Path.extname(file) in @denied_extensions or
       Path.basename(file) == ".DS_Store" or String.starts_with?(Path.basename(file), ".env"))
end

defp packaged?(file),
  do: file in @assets or file == "lib" or String.starts_with?(file, "lib/") or file in @top_level
```

### Drift test (new file, implementation PR)

```elixir
defmodule Fablebook.Contract.AssetDriftTest do
  use ExUnit.Case, async: true

  @pairs [
    {"assets/css/fablebook.css", "priv/static/fablebook.css"},
    {"assets/js/fablebook.js", "priv/static/fablebook.js"}
  ]

  test "committed assets are byte-identical to their authored sources" do
    for {authored, committed} <- @pairs do
      assert File.read!(committed) == File.read!(authored),
        "#{committed} drifted from #{authored}; run bin/build_chrome_assets"
    end
  end

  @tag :tmp_dir
  test "the comparison detects a mutated copy", %{tmp_dir: dir} do
    {authored, committed} = hd(@pairs)
    copy = Path.join(dir, "copy.css")
    File.cp!(authored, copy)
    File.write!(copy, File.read!(authored) <> "\n/* mutated */\n")

    refute File.read!(copy) == File.read!(authored)
  end
end
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Built `priv/static` with `tailwind`/`esbuild` Hex packages | Authored `assets/` copied byte-for-byte to `priv/static`, drift-checked | Phase 25 (ADR 0005 amendment) | No new deps, no build step, no Node. |
| Inline `<style>` for placement CSS | Digest-addressed stylesheet link | Phase 25 (ADR 0003 amendment) | `style_attr_test` stays unchanged. |
| Host-owned hook copies | Shipped classic IIFE `window.FablebookHooks` | Phase 25 ships; Phase 26 consumes | Single source of truth. |
| Hardcoded `:csp_nonce` | Validated `csp_nonce_assign_key` router option | Phase 25 | Nonce survives the connected mount. |

**Deprecated/outdated:** none introduced by this phase. ADR 0005's build clause and ADR 0003's inline `<style>` channel are amended, not silently contradicted.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 `[ASSUMED]` | The existing `e2e` lane (which runs on every PR) stays green with the shipped CSS/JS added, because the stylesheet is scoped and the script is additive. | Pitfalls / Validation | A browser test fails; Phase 25's PR is red. Mitigation: scope base rules; Phase 26 owns the browser proof. |
| A2 `[ASSUMED]` | A classic body script executes before a deferred head script. | Architecture | The global is not ready at `new LiveSocket`; hooks do not register. Phase 26's browser proof is the real evidence. |
| A3 `[CITED: ADR 0005; 25-CONTEXT.md]` | MD5 is acceptable as a cache-busting digest. | Standard Stack | Security review concern; it is not an integrity/authentication control. ADR 0005/CONTEXT lock it. |
| A4 `[VERIFIED: hosts/operator/lib/operator_host.ex:55-75]` | The operator host's CSP nonce is not assigned today, so its nonce attribute is nil until Phase 26. | Security | A nonce-only CSP would not work on the operator host in Phase 25. Phase 26 owns host consumption. |
| A5 `[VERIFIED: test/planning/contract_rule_test.exs:41-42]` | The implementation PR's new contract tests (`A`) are allowed alongside `lib/` changes. | Delivery Sequencing | ADR 0021's mechanical guard rejects only `M`/`D`. |

**If this table is empty:** it is not; the browser-ordering and e2e-stability claims are the residual risks.

## Open Questions (RESOLVED)

1. **Should the shipped stylesheet link be emitted on the `:unavailable` action?**
   - What we know: the Canvas unavailable page uses `.unavailable-state`, which the shipped sheet can style.
   - What's unclear: whether the extra link is wanted on the top-level workbench unavailable page.
   - Recommendation: emit the link/script for every render when `asset_base` is present; it is harmless and keeps one code path.
   - RESOLVED: emit the link and script for every render when `asset_base` is present, including `:unavailable` and `:canvas`; one code path. Plan 25-04 Task 1 implements it and asserts the `:unavailable` case.

2. **Should `asset_base` default to `nil` or `"/assets"` for hand-wired mounts?**
   - What we know: the operator host hand-wires its router and has no asset routes in Phase 25.
   - What's unclear: whether a broken `/assets/css-...` URL is worse than no tag.
   - Recommendation: default to `nil` and omit the tags; the macro path always passes the base. Phase 26 wires the hand-wired host.
   - RESOLVED: default `asset_base` to `nil` and omit both tags; the macro path always passes the mount-prefixed base, and Phase 26 wires the hand-wired host. Plan 25-04 Task 1 implements the nil-base omission.

3. **Full shipped stylesheet in the Canvas document or a subset?**
   - What we know: the UI-SPEC leaves this to discretion; the Canvas needs `.canvas-document`/`#book-canvas`.
   - Recommendation: link the full stylesheet. One asset, one drift check, and the scoped rules cannot leak into the subject.
   - RESOLVED: link the full shipped stylesheet in the Canvas document; one asset, one drift check, and the scoped rules cannot leak into the subject. Plan 25-04 Task 1 emits the same link on the canvas branch.

4. **Does the canvas-side status-request responder belong in `FablebookCanvas`?**
   - What we know: the operator's canvas-side responder (`app.js:256-269`) answers the parent watcher; the parent watcher stays host-owned.
   - Recommendation: include the canvas-side responder in `FablebookCanvas.mounted` and remove it on destroy. It is canvas-side behavior, not the parent watcher.
   - RESOLVED: include the canvas-side responder in `FablebookCanvas.mounted` and remove it on destroy; the parent watcher stays host-owned. Plan 25-04 Task 2 authors it.

5. **Should `csp_nonce_assign_key` reject `nil`/`true`/`false`?**
   - What we know: NimbleOptions `:atom` accepts them.
   - Recommendation: reject them in `literal_option/3` with a message naming the option; a nonce assign key of `nil` is meaningless.
   - RESOLVED: reject `nil`, `true` and `false` in `literal_option/3` with a caller-located `CompileError` naming `csp_nonce_assign_key`. Plan 25-05 Task 1 implements and tests it.

6. **MD5 versus SHA-256?**
   - What we know: ADR 0005 and CONTEXT lock MD5 (LiveDashboard pattern).
   - Recommendation: keep MD5, document that it is a cache-busting digest, not a security control.
   - RESOLVED: keep lowercase MD5 as a cache-busting digest only, never an integrity or authentication control, and record that in ADR 0005. Plan 25-01 Task 1 amends the ADR; plan 25-04 Task 1 implements the digest.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir | All code/tests | ✓ | 1.20.4 (OTP 29) | — |
| Mix | All tasks | ✓ | 1.20.4 | — |
| Bash + `cp` | `bin/build_chrome_assets` | ✓ | system | — |
| Hex | `mix hex.build` (tarball test) | ✓ | bundled with Mix | — |
| Node/npm/Playwright | Existing `e2e` lane on the PR (not Phase 25's own evidence) | ✓ in the e2e container | Playwright 1.64.1 | Phase 25 does not add browser claims; Phase 26 owns the receipt. |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.20.4) |
| Config file | `test/test_helper.exs` (no separate config) |
| Quick run command | `mix test test/contract/asset_drift_test.exs test/contract/asset_css_content_test.exs test/contract/asset_js_content_test.exs test/fablebook/assets_delivery_test.exs test/fablebook/router_canvas_test.exs test/contract/style_attr_test.exs` |
| Full suite command | `mix ci` (format, compile, credo, xref, docs, tests) |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|--------------|
| ASSET-01 | Exact two assets ship; other `priv/` paths rejected | contract (release) | `mix test test/contract/tarball_test.exs --include release` | ❌ test-only PR updates it |
| ASSET-02 | Required chrome selectors present; no `:root`/`@font-face`/`body` | contract | `mix test test/contract/asset_css_content_test.exs` | ❌ Wave 0 |
| ASSET-03 | Three hook names + Phase 24 interception + no inline styles | contract | `mix test test/contract/asset_js_content_test.exs test/contract/style_attr_test.exs` | ❌ Wave 0 |
| ASSET-04 | Digest URL, content types, immutable header, stale 404, nonce on tags | unit/plug/render | `mix test test/fablebook/assets_delivery_test.exs` | ❌ Wave 0 |
| ASSET-04/05 | Asset routes, session MFA, default/custom/unknown option | unit | `mix test test/fablebook/router_canvas_test.exs` | ✅ (add tests) |
| ASSET-06 | Drift passes unchanged, fails on mutated copy | contract | `mix test test/contract/asset_drift_test.exs` | ❌ Wave 0 |

### Sampling Rate

- **Per task commit:** `bin/pre_push` (format, warnings-as-errors compile, `credo --strict`, xref cycles) plus the focused command above.
- **Per wave merge:** `mix ci`.
- **Phase gate:** `mix ci` green locally and a hosted exact-head CI run on the PR.

### Wave 0 Gaps

- [ ] `test/contract/asset_drift_test.exs` — covers ASSET-06 (CSS pair in the CSS PR; the glob covers the JS pair automatically).
- [ ] `test/contract/asset_css_content_test.exs` — covers ASSET-02.
- [ ] `test/contract/asset_js_content_test.exs` — covers ASSET-03.
- [ ] `test/fablebook/assets_delivery_test.exs` — covers ASSET-04 headers/404 and render tags/nonce.
- [ ] Test-only PR updates `test/contract/tarball_test.exs` (ASSET-01 sequencing) and `test/contract/mount_literal_ast_test.exs` (session MFA + asset `get` routes).
- [ ] `bin/verify_root_dependency_boundary` allowlist + self-test update for the `mix.exs` package `files:` change.
- [ ] No framework install needed; `LazyHTML` and `Plug.Test` already exist.

## Security Domain

`security_enforcement` is enabled (`security_asvs_level: 1`). This phase is a dev-only asset delivery channel.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | Dev-only routes; the macro raises in prod. |
| V3 Session Management | yes (indirect) | Phoenix-signed LiveView session carries the nonce; the `live_session` MFA reads `conn.assigns`. |
| V4 Access Control | no | Public static bytes; no sensitive data. |
| V5 Input Validation | yes | NimbleOptions + literal-atom guard for `csp_nonce_assign_key`; digest path param compared to the shipped hash and 404 otherwise. |
| V6 Cryptography | yes (limited) | MD5 is a cache-busting digest, not an integrity/authentication control; the nonce is generated by the host, never by the library. |

### Known Threat Patterns for Phoenix asset delivery

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Stale or poisoned asset under an immutable URL | Tampering | Content-addressed digest; 404 on mismatch; bytes embedded at compile time. |
| Path traversal via the digest segment | Tampering | The digest is compared to an in-memory hash; it is never used as a file path. |
| XSS via the hook bundle | Tampering | Static hand-authored JS; no `eval`, no `new Function`, no inline styles; CSP nonce on the script tag. |
| CSP bypass | Elevation of privilege | Nonce on every Fablebook-authored `<link>`/`<script>`; do not add `unsafe-inline`; the host owns the policy. |
| Assign clobbering via `csp_nonce_assign_key` | Tampering | Use `assign_new/3` for the configured key; document that it must name a nonce assign. |
| Prod exposure | Information disclosure | The macro raises in `MIX_ENV=prod`; the asset routes are emitted only in the non-prod branch. |

## Sources

### Primary (HIGH confidence)

All files below were opened with `Read` this session; the line ranges are the source-of-truth locations. Key discrete values are quoted verbatim in the body above.

- `lib/fablebook/router.ex:30-33, 52-88, 90-140` — option schema, catalog/canvas `live_session`, current map session.
- `lib/fablebook/book_live.ex:11-28, 439-989, 1048-1093` — mount, render branches, `assign_new(:csp_nonce)` fallback.
- `test/contract/tarball_test.exs:11-12, 139-140` — `@top_level`, `@denied_prefixes`, `packaged?/1`.
- `test/contract/mount_literal_ast_test.exs:92-135` — `find_router_get_args/1` and the map-session matcher.
- `bin/verify_root_dependency_boundary:160-178` — added/removed line handling.
- `hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex` — embedded plug, MD5, immutable headers.
- `hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/router.ex:300-335, 357-410` — session MFA and nonce read.
- `hosts/vanilla/deps/phoenix/lib/phoenix/router/route.ex:192-196` — `path_params` set before the plug call.
- `hosts/vanilla/deps/phoenix/lib/phoenix/router.ex:1361-1364` and `scope.ex:240-249` — `scoped_path/2` / `full_path/2`.
- `hosts/operator/priv/static/assets/app.css:1-97, 99-1062, 1064-1175, 1177-1313, 1315-1339, 1340-1347` — host/chrome boundary.
- `hosts/operator/priv/static/assets/app.js:2-13, 203-253, 256-269` — announce, copy hook, journey hook, canvas-side responder.
- `hosts/vanilla/assets/js/app.js:41-101` — Phase 24 navigation interception.
- `hosts/operator/lib/operator_host.ex:55-75` — CSP header without a `:csp_nonce` assign.
- `hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex:12-30` — `:csp_nonce` assign in e2e mode.
- `mix.exs:77` — package `files:` list.
- `test/planning/canvas_claims_test.exs:50-70` — ADR 0003 amendments guard.
- `test/planning/contract_rule_test.exs:9, 41-42` — ADR 0021 guard and `A` allowance.
- `.gitignore:22` — `/.claude/` is ignored.

### Verified probes (HIGH confidence)

- `MIX_ENV=test mix run /tmp/probe_scoped_path.exs` → `emitted-code scoped_path => /dev/fablebook`.
- `MIX_ENV=test mix run /tmp/probe_scoped_path_macro.exs` → `Module.get_attribute(nil, ...)` during macro expansion.
- `MIX_ENV=test mix run /tmp/probe_session_mfa.exs` → `session: %{extra: %{session: {ProbeSessionMFA, :__session__, ["/dev/fablebook/assets", :csp_nonce]}}, name: :probe_catalog}`.
- `MIX_ENV=test mix run /tmp/probe_nimble.exs` → default `[csp_nonce_assign_key: :csp_nonce]`; custom; `invalid value for :csp_nonce_assign_key option: expected atom`; `unknown options [:unknown]`.
- `MIX_ENV=test mix run /tmp/probe_nonce_attr.exs` → nil omits `nonce`; a string renders `nonce="abc"`.
- `mix hex.build --unpack` probe → explicit `priv/static/x.css`/`x.js` appear in the tarball and in `hex_metadata.config` `files`.
- `MIX_ENV=test mix run /tmp/probe_live_meta.exs` → `live_session` metadata stores the MFA at `extra.session`.

### Verbatim in-repo values (the quotes behind the `[VERIFIED]` tags)

```text
mix.exs:77
      files: ~w(lib mix.exs .formatter.exs README.md LICENSE CHANGELOG.md usage-rules.md)

test/contract/tarball_test.exs:11-12
  @top_level ~w(mix.exs .formatter.exs README.md LICENSE CHANGELOG.md usage-rules.md)
  @denied_prefixes ~w(storybook/ design/ hosts/ test/ bench/ docs/ .planning/ priv/)

test/contract/tarball_test.exs:139-140
  defp packaged?(file),
    do: file == "lib" or String.starts_with?(file, "lib/") or file in @top_level

test/contract/mount_literal_ast_test.exs:126
        {{:., _, [_router, :live_session]}, _, [_, [session: {:%{}, _, [{"book", book}]}], _]} =

bin/verify_root_dependency_boundary:165-172
        +*)
          allowed_test_only_change "$file" "$line" ||
            fail "unexpected root dependency addition in $file"
          ;;
        -*)
          allowed_security_patch_removal "$file" "$line" ||
            fail "unexpected root dependency removal or modification in $file"
          ;;

lib/fablebook/router.ex:30-33
  @canvas_options_schema [
    canvas_pipeline: [type: :atom],
    canvas_root_layout: [type: {:or, [{:tuple, [:atom, :atom]}, {:in, [false]}]}]
  ]

lib/fablebook/book_live.ex:1092
    |> assign_new(:csp_nonce, fn -> nil end)

hosts/operator/priv/static/assets/app.css:99
.ui-catalog {

hosts/operator/priv/static/assets/app.css:1058
.canvas-document {

hosts/vanilla/deps/phoenix_live_dashboard/lib/phoenix/live_dashboard/controllers/assets.ex:35-42
    conn
    |> put_resp_header("content-type", content_type)
    |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
    |> put_private(:plug_skip_csrf_protection, true)
    |> send_resp(200, contents)
    |> halt()
```

### Secondary (MEDIUM confidence)

- WHATWG HTML script ordering (classic vs deferred): well-known but not fetched this session; Phase 26's browser proof is the authoritative receipt.

### Tertiary (LOW confidence)

- None. No web search or external package lookup was needed; all findings are in-repo or installed-dependency source plus executed probes.

## Metadata

**Confidence breakdown:**

- Standard stack: HIGH — no new dependencies; installed versions read from the repo.
- Architecture: HIGH — the LiveDashboard patterns are read from installed source; `scoped_path`, the session MFA, NimbleOptions, nil nonce, and Hex `files:` were probed.
- Pitfalls: HIGH — the failing tests and scripts were read line by line; the `mount_literal_ast_test` failure is inferred from the exact matcher and the new AST shape.
- Browser behavior: LOW/ASSUMED — the classic-script ordering and e2e stability are Phase 26's browser proof; Phase 25 records them as contract constraints, not passed checks (ADR 0010).

**Research date:** 2026-12-19
**Valid until:** 2027-01-18 (stable in-repo mechanisms; revisit if Phoenix/LiveView versions change).
