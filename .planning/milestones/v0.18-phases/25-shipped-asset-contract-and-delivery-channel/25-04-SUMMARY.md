---
phase: 25-shipped-asset-contract-and-delivery-channel
plan: 04
subsystem: assets
tags: [elixir, phoenix, plug, liveview, csp-nonce, contract-tests, package]

requires: [25-02, 25-03]
provides:
  - "Fablebook.Assets compile-time embed, MD5 digests, digest URL builder and digest-checked Plug"
  - "Asset get routes and live_session session MFA carrying book, asset base and nonce key"
  - "BookLive asset_base adoption and nonce'd stylesheet and classic script tags for every action"
  - "Authored and byte-identical committed three-hook classic bundle (window.FablebookHooks)"
  - "Package files allowlist and dependency-boundary allowance for the two shipped assets"
affects: [25-05, 26]

actuals:
  tokens: 7181
  tasks: 3
  commits: 3
  plan_head_before: f277e8e3b5783baf666a01bef95e151e2b29a715
  plan_head_after: 8bfdc9cd67fd28a23081093e7eb8d52c55a29e7b

tech-stack:
  added: []
  patterns:
    - "Compile-time embedded asset Plug with @external_resource, lowercase MD5 and a digest comparison before serving"
    - "Mount-prefixed asset base computed with Phoenix.Router.scoped_path/2 in emitted router code and carried through a live_session session MFA"
    - "Configured nonce assign key carried in the session so a host key such as :my_nonce reaches BookLive render"
    - "Classic IIFE hook bundle assigned to window.FablebookHooks as the single source of truth"

key-files:
  created:
    - lib/fablebook/assets.ex
    - assets/js/fablebook.js
    - priv/static/fablebook.js
    - test/contract/asset_js_content_test.exs
    - test/fablebook/assets_delivery_test.exs
  modified:
    - lib/fablebook/router.ex
    - lib/fablebook/book_live.ex
    - mix.exs
    - bin/verify_root_dependency_boundary
    - test/fablebook/router_canvas_test.exs

key-decisions:
  - "Compare the path digest to the compile-time hash and 404 on mismatch; never serve different bytes under an immutable URL"
  - "Carry the configured nonce key in the session and read assigns[assigns.csp_nonce_assign_key] so a host-configured key works"
  - "Adopt the session nonce in both mount clauses and keep a nil fallback for direct mounts and tests"
  - "Keep the script classic with no defer, async or module type so it executes before the host's deferred app.js"
  - "Permit only the exact mix.exs package files transition in the boundary script, including the formatter-wrapped lines"

patterns-established:
  - "Digest-checked embedded asset Plug: exact text/css and text/javascript headers, immutable cache, stale-digest 404"
  - "Asset delivery contract tests: plug headers/404 plus rendered tag/nonce assertions in one file"

requirements-completed: [ASSET-01, ASSET-03, ASSET-04]

coverage:
  - id: D1
    description: "The package holds exactly priv/static/fablebook.css and priv/static/fablebook.js and still rejects priv/static/app.js"
    requirement: ASSET-01
    verification:
      - kind: integration
        ref: "mix test test/contract/tarball_test.exs --include release"
        status: pass
    human_judgment: false
  - id: D2
    description: "The shipped bundle defines FablebookCanvas with Phase 24 interception, FablebookCopyScenario and FablebookJourneySteps with no dynamic evaluation and no inline style"
    requirement: ASSET-03
    verification:
      - kind: unit
        ref: "mix test test/contract/asset_js_content_test.exs test/contract/style_attr_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "Digest-addressed CSS and JS responses carry exact content types, immutable caching and a stale-digest 404; rendered link and classic script tags carry the configured nonce for the catalog, canvas and unavailable actions"
    requirement: ASSET-04
    verification:
      - kind: unit
        ref: "mix test test/fablebook/assets_delivery_test.exs test/fablebook/router_canvas_test.exs"
        status: pass
    human_judgment: false

duration: 15min
completed: 2026-12-20
status: complete
---

# Phase 25 Plan 04: Asset Delivery Channel and Hook Bundle Summary

**Both shipped assets now travel end-to-end from committed bytes through `Fablebook.Assets`, the digest routes and the session MFA to nonce'd `BookLive` tags, with the three-hook classic bundle as the single source of truth and exactly the two assets in the package.**

## Performance

- **Duration:** ~15 min
- **Started:** 2026-12-20T06:25:04Z
- **Completed:** 2026-12-20T06:39:24Z
- **Tasks:** 3
- **Files created:** 5
- **Files modified:** 5

## Accomplishments

- Added `Fablebook.Assets` (`@moduledoc false`): compile-time `@external_resource` reads of both committed assets, lowercase MD5 hashes, `current_hash/1`, `url/2`, `init/1` and a `call/2` Plug that serves exact `text/css` / `text/javascript` with `cache-control: public, max-age=31536000, immutable` and returns 404 for a stale digest.
- Emitted the two asset `get` routes in the enclosing scope and replaced the catalog and canvas `live_session` session maps with `{Fablebook.Router, :__session__, [book, scoped_path <> "/assets", :csp_nonce]}`, computing the mount-prefixed base in emitted code.
- Added `Fablebook.Router.__session__/4` (`@doc false`) returning `"book"`, `"asset_base"`, `"csp_nonce_assign_key"` and `"csp_nonce"` from `conn.assigns[nonce_key]`.
- Adopted the asset base and configured nonce key in both `BookLive.mount/3` clauses with `assign_new` before any nil fallback, and rendered a nonce'd stylesheet link and a classic nonce'd script tag outside the action branches for every action.
- Authored `assets/js/fablebook.js` as one classic IIFE assigning `window.FablebookHooks` with `FablebookCanvas` (Phase 24 navigation interception plus the canvas-side status responder), `FablebookCopyScenario` and `FablebookJourneySteps`; copied it byte-for-byte with `bin/build_chrome_assets`.
- Added exactly `priv/static/fablebook.css` and `priv/static/fablebook.js` to the package `files:` allowlist and taught `bin/verify_root_dependency_boundary` to permit only that exact change with positive and negative self-tests.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end stylesheet delivery from committed bytes to rendered tag** - `610877d` (feat)
2. **Task 2: Author and serve the three-hook classic bundle** - `2d00210` (feat)
3. **Task 3: Package the two assets and complete the delivery coverage** - `8bfdc9c` (feat)

**Plan metadata:** see the final docs commit for this plan.

## Files Created/Modified

- `lib/fablebook/assets.ex` - Compile-time embedded CSS/JS, MD5 digests, URL builder and digest-checked Plug.
- `lib/fablebook/router.ex` - Asset get routes, session MFA in catalog and canvas sessions, `__session__/4`.
- `lib/fablebook/book_live.ex` - Asset base and nonce-key adoption, nonce'd link and classic script tags.
- `assets/js/fablebook.js` - Authored three-hook classic IIFE.
- `priv/static/fablebook.js` - Byte-identical committed copy.
- `mix.exs` - Package `files:` allowlist for the two assets.
- `bin/verify_root_dependency_boundary` - Exact package files change allowance plus self-tests.
- `test/contract/asset_js_content_test.exs` - Hook names, interception events, `dataset.copySource` and dynamic-evaluation control.
- `test/fablebook/assets_delivery_test.exs` - Plug headers/404 plus render tags/nonce for CSS and JS.
- `test/fablebook/router_canvas_test.exs` - Asset routes, session MFA and `__session__/4` assertions.

## Decisions Made

- The digest is compared to the compile-time hash and a mismatch is a 404, so an immutable URL never serves different bytes.
- The configured nonce key travels in the session and render reads `assigns[assigns.csp_nonce_assign_key]`, so a host key such as `:my_nonce` works end to end.
- Both mount clauses adopt the session nonce and keep a nil fallback, so a direct mount or test without a session nonce still renders.
- The script is classic (no `defer`, no `async`, no module type) so the global exists before the host's deferred `app.js`; Phase 26 owns the browser proof.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Formatting] The `mix.exs` package `files:` list wraps under `mix format`**
- **Found during:** Task 3
- **Issue:** The plan expected a single new `files:` line, but the added paths push the line past the formatter width, so `mix format` emits `files:` and the `~w(...)` value on two lines.
- **Fix:** The boundary script permits the exact old line, the exact `files:` line and the exact new value line, and its self-tests reject an unapproved `priv/` path.
- **Files modified:** `mix.exs`, `bin/verify_root_dependency_boundary`
- **Commit:** `8bfdc9c`

**2. [Rule 2 - Correctness] Direct render calls without the new assigns would raise**
- **Found during:** Task 1
- **Issue:** `render/1` is also called directly in tests with assigns that predate `asset_base` and `csp_nonce_assign_key`; a bare `@asset_base` would raise on a missing key.
- **Fix:** `render/1` seeds `asset_base: nil` and `csp_nonce_assign_key: :csp_nonce` with `Map.put_new/3`, matching the existing `selected_entry` guard.
- **Files modified:** `lib/fablebook/book_live.ex`
- **Commit:** `610877d`

**3. [Rule 2 - Security] The no-Book page must also carry the nonce**
- **Found during:** Task 1
- **Issue:** The plan only named the base assign for the no-book mount clause; without adopting the configured nonce key there, a no-Book page with an asset base would render a link with a nil nonce.
- **Fix:** The no-book clause adopts the configured nonce key and the session nonce with the same nil fallback as the book clause (T-25-03).
- **Files modified:** `lib/fablebook/book_live.ex`
- **Commit:** `610877d`

## Verification Evidence

- `mix test test/fablebook/assets_delivery_test.exs test/fablebook/router_canvas_test.exs test/contract/asset_js_content_test.exs test/contract/asset_drift_test.exs test/contract/style_attr_test.exs` → 32 passed.
- `bin/verify_root_dependency_boundary --self-test` → passed (includes the exact package files allowance and an unapproved `priv/` rejection).
- `mix test test/contract/tarball_test.exs --include release` → 4 passed.
- `mix test test/contract/tarball_test.exs --only fast` → 1 passed, 3 excluded.
- `MIX_ENV=test mix compile --warnings-as-errors` → clean.
- `mix format --check-formatted` → clean.
- `mix credo --strict` → 0 issues.
- `mix xref graph --format cycles --label compile-connected --fail-above 0` → no cycles.
- `git diff --name-only f277e8e..HEAD` → exactly the ten plan files; `.github/workflows/ci.yml` unchanged.
- Browser-level styling and hook-mount behavior are `not-run`; ASSET-08 is Phase 26.

## Deferred Issues

Two planning-gate tests fail in the full suite; neither is a plan 25-04 code defect. Full records are in `25-04-deferred-items.md`.

1. `test/planning/contract_rule_test.exs` fails on the combined phase branch: plan 25-02's modified `test/contract/tarball_test.exs` and plan 25-04's `lib/` changes share one change set. ADR 0021 and the plan's delivery sequencing require the test-only commit to ship as its own PR and merge before the implementation PR. The ship step must split it.
2. `test/planning/planning_state_test.exs` fails on the live planning tree (`roadmap_milestone`, `milestone_key` nil, `phase_sequence` for `["25","26"]`, active owners for 25/26). `.planning/` is unchanged from the plan base `f277e8e`, so it pre-dates this plan and is out of scope.

## Known Stubs

None.

## Threat Flags

None. The new surface (asset routes, package allowlist, nonce'd tags) is already covered by the plan threat register T-25-01, T-25-02, T-25-03, T-25-12 and T-25-13.

## Next Phase Readiness

- Plan 25-05 can add the `csp_nonce_assign_key` router option and its validation; the session MFA and render already read the configured key, so the option only replaces the literal `:csp_nonce` arguments.
- Phase 26 owns host consumption, removing the chrome from the operator stylesheet, the one-line `window.FablebookHooks` merge and the browser proof (ASSET-07, ASSET-08).

---

*Phase: 25-shipped-asset-contract-and-delivery-channel*
*Completed: 2026-12-20*

## Self-Check: PASSED
- All five created files exist.
- Task commits `610877d`, `2d00210` and `8bfdc9c` are ancestors of HEAD.
- The plan diff lists exactly the ten files in `files_modified`.
