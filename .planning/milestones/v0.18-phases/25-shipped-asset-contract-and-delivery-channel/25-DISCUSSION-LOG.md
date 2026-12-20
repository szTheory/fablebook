# Phase 25: Shipped asset contract and delivery channel - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-19
**Phase:** 25-shipped-asset-contract-and-delivery-channel
**Areas discussed:** Asset serving and URL contract, Hook registration contract, CSS extraction boundary, Router option and nonce, Drift check and CI shape, Package and contract sequencing

---

## Asset serving and URL contract

Research lens: how a Phoenix library serves its own static assets, checked against LiveDashboard's installed source, Plug.Static's installed source, Phoenix's digester, CSP3/HTML nonce propagation, and the HTML script-ordering rules.

| Option | Description | Selected |
|--------|-------------|----------|
| Embedded `Fablebook.Assets` plug + digest-path `get` routes | Compile-time `File.read!` and MD5, two precise routes, immutable caching, stale-digest 404; LiveDashboard pattern | ✓ |
| `Plug.Static` forward with `?vsn=<md5>` | Serves the packaged files from disk; the digest lives in the query string | |
| Embedded plug behind a catch-all `forward` | Lower-level variant with manual path matching and no route helpers | |

**User's choice:** Decided under the owner's standing fan-out-and-auto-follow direction (INT-20261028-17) and the milestone selection (INT-20261219-04); no separate prompt.
**Notes:** `Plug.Static` cannot serve path-digested names for un-digested packaged files, so it would move the digest into a query string. LiveDashboard is the closest proven prior art and matches ADR 0005's wording. Verified gotcha: `Phoenix.Router.scoped_path/2` raises during macro expansion but works in emitted router code inside the scope block, so the mount-prefixed base is computed there and carried through the session MFA.

---

## Hook registration contract

Research lens: how LiveDashboard, LiveDebugger, phoenix_storybook and Oban Web register client hooks for adopters; WHATWG script ordering; LiveView hook lookup timing.

| Option | Description | Selected |
|--------|-------------|----------|
| `window.FablebookHooks` global merged by the host's one-line `hooks:` entry | Classic IIFE rendered from a nonce'd digest URL; deterministic before the deferred `app.js`; installer never edits `app.js` | ✓ |
| Build-time import from `deps/fablebook/priv/static/fablebook.js` | Bundled by the host's esbuild; couples the host to a deep dep path and to a build step | |
| Self-registering bundle onto `window.liveSocket` | No host edit, but racy against the initial join patch and fragile | |
| `window.liveSocket` setter interception | Deterministic only through an undocumented global; fails on the operator host as written | |

**User's choice:** Decided under INT-20261028-17; no separate prompt.
**Notes:** A classic body script executes during parsing, before a deferred head script, so the global exists at `new LiveSocket`. Module scripts are deferred by default and would lose that guarantee. The known gap is live navigation into the workbench: a script inserted by a DOM patch does not execute; current flows are full document loads, so it is recorded as deferred hardening rather than scope creep.

---

## CSS extraction boundary

| Option | Description | Selected |
|--------|-------------|----------|
| Move only chrome rules; keep host theme, font-face, body and base resets in the host | Authored `assets/css/fablebook.css` mirrors the chrome portion of the operator stylesheet | ✓ |
| Move the whole operator stylesheet into the package | Ships host theme and fonts to every adopter | |
| Scope every rule under `.ui-catalog` in the shipped file | Strong isolation but a large rewrite with no requirement behind it | |

**User's choice:** Decided under INT-20261028-17; no separate prompt.
**Notes:** ASSET-02 forbids host-specific `:root`, font-face and body rules. Base element rules the chrome depends on are re-expressed under `.ui-catalog` where leaving them global would leak into the host page. The canvas document needs `.canvas-document` and `#book-canvas` styling, so the shipped stylesheet is linked there too; ADR 0003 is amended to a digest-addressed link rather than an inline `<style>`.

---

## Router option and nonce

| Option | Description | Selected |
|--------|-------------|----------|
| Validated literal atom `csp_nonce_assign_key`, default `:csp_nonce`, session MFA reads `conn.assigns[key]` | Keeps the typed unknown-option error and survives the connected mount | ✓ |
| Hardcoded `:csp_nonce` | Rejected by ASSET-05 | |
| Map-valued key set (separate style/script keys) | More surface than the requirement needs | |

**User's choice:** Decided under INT-20261028-17; no separate prompt.
**Notes:** Unknown options already raise a typed `CompileError` through NimbleOptions; that behavior is kept and tested. External `<link>` and `<script>` tags carry the nonce as well as inline tags, so a nonce-only host policy works.

---

## Drift check and CI shape

| Option | Description | Selected |
|--------|-------------|----------|
| Contract test comparing authored and committed bytes in the existing `mix ci` lane | No new job, no `ci.yml` lines, runs on every PR | ✓ |
| New CI job or step in `ci.yml` | `ci.yml` is at 239/250 lines and the setup action is at its cap | |
| Build-time generation with `tailwind`/`esbuild` Hex packages | Adds dependencies and contradicts the milestone's no-new-dependency decision | |

**User's choice:** Decided under INT-20261028-17; no separate prompt.
**Notes:** `bin/build_chrome_assets` copies the two authored files byte-for-byte; the drift test is the guard and its failure message names the script.

---

## Package and contract sequencing

| Option | Description | Selected |
|--------|-------------|----------|
| Test-only PR first, then implementation PRs | ADR 0021 separation; every PR stays green | ✓ |
| One PR changing the contract test and the implementation | Forbidden by ADR 0021 | |
| Implementation first, contract test after | Leaves the tarball contract red between PRs | |

**User's choice:** Fixed by ADR 0021 and the milestone decision (INT-20261219-04); no separate prompt.
**Notes:** The allowlist and exact-set assertion are sequenced so the test-only PR is green before the assets exist and strict after they land.

---

## Claude's Discretion

- Exact chrome selector list, which base element rules to re-express under `.ui-catalog`, test names and assertion wording, and the `bin/build_chrome_assets` implementation.
- Whether the canvas branch links the full shipped stylesheet or only the canvas-related subset, provided the canvas document is styled.

## Deferred Ideas

- LiveView live navigation into the workbench does not execute a `BookLive`-rendered script; host root-layout tags are the hardening path if a real flow needs it.
- Best-effort self-registration into `window.liveSocket` is not the contract.
- `on_mount` and `live_session_name` router options named in ADR 0005 stay out of this phase.
- The operator's canvas status protocol on vanilla and font-file fidelity on vanilla remain deferred from Phase 24.
