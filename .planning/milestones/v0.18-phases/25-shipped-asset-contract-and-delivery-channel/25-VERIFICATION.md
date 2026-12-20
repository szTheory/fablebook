---
phase: 25-shipped-asset-contract-and-delivery-channel
verified: 2026-12-20T07:49:59Z
status: passed
score: 11/11 must-haves verified
covered_files: [".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-01-PLAN.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-01-SUMMARY.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-02-PLAN.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-02-SUMMARY.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-03-PLAN.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-03-SUMMARY.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-04-PLAN.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-04-SUMMARY.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-05-PLAN.md", ".planning/phases/25-shipped-asset-contract-and-delivery-channel/25-05-SUMMARY.md", "assets/css/fablebook.css", "assets/js/fablebook.js", "bin/build_chrome_assets", "bin/verify_root_dependency_boundary", "docs/adr/0003-iframe-canvas-through-host-pipeline.md", "docs/adr/0005-livedashboard-style-packaging.md", "docs/adr/0019-dx-install-upgrade.md", "lib/fablebook/assets.ex", "lib/fablebook/book_live.ex", "lib/fablebook/router.ex", "mix.exs", "priv/static/fablebook.css", "priv/static/fablebook.js", "test/contract/asset_css_content_test.exs", "test/contract/asset_drift_test.exs", "test/contract/asset_js_content_test.exs", "test/contract/mount_literal_ast_test.exs", "test/contract/tarball_test.exs", "test/fablebook/assets_delivery_test.exs", "test/fablebook/book_live_csp_nonce_test.exs", "test/fablebook/router_canvas_test.exs"]
covered_digest: "v4:sha256:3d95580e79ca01f6ce3ec0f9bb96a1360745c329b8b0bde1e7d1e1d86bf66157"
behavior_unverified: 0
overrides_applied: 0
deferred:
  - truth: "A fresh host renders a styled UI catalog from the shipped stylesheet, all three hooks mount, and no console or page errors occur"
    addressed_in: "Phase 26"
    evidence: "Phase 26 SC2/SC3: 'the fresh hosts/vanilla UI catalog renders with computed chrome styles from the shipped stylesheet' and 'all three hooks mount and the browser reports zero console errors and zero page errors'"
  - truth: "Mobile Browse/Attrs disclosures operate from the shipped bundle"
    addressed_in: "Phase 26"
    evidence: "25-REVIEW-DISPOSITION.md WR-04: the approved UI-SPEC assigns the disclosure behavior to the host; Phase 26 owns host consumption and its browser proof"
advisory:
  - finding: "Tarball test derives its expected asset set from the same package.files list it verifies, so a future removal of both assets from mix.exs would not be caught by that test alone"
    category: other
    reason: "WR-05 deferred in 25-REVIEW-DISPOSITION.md; bin/verify_root_dependency_boundary already rejects a removal relative to origin/main in CI, so the risk is backstopped today"
    evidence_status: "none provided"
---

# Phase 25: Shipped Asset Contract and Delivery Channel Verification Report

**Phase Goal:** The package ships the UI catalog's chrome stylesheet and hook bundle as committed assets, serves them from digest-addressed URLs with immutable caching and nonce-bearing inline tags, validates `csp_nonce_assign_key`, and fails CI when a committed asset drifts from its source. The `tarball_test` contract change lands in its own test-only PR and the asset/package implementation in separate PRs (ADR 0021); no new CI job is added and `ci.yml` stays under its cap.
**Verified:** 2026-12-20T07:49:59Z
**Status:** passed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| #   | Truth   | Status     | Evidence       |
| --- | ------- | ---------- | -------------- |
| 1   | `mix hex.build` contains exactly `priv/static/fablebook.css` and `priv/static/fablebook.js`, and every other `priv/` path (including `priv/static/app.js`) is rejected | ✓ VERIFIED | `mix test test/contract/tarball_test.exs --include release` → 4 passed (builds and inspects the tarball); `--only fast` rejection control asserts `{:denied, "priv/static/app.js"}`; `mix.exs:77-78` lists exactly the two assets |
| 2   | The shipped stylesheet defines the chrome selectors and carries no host `:root`, font-face, body or host-only rules | ✓ VERIFIED | `mix test test/contract/asset_css_content_test.exs` → 9 passed (required selectors, forbidden-rule helper, seeded control) |
| 3   | The committed `priv/static` copies are byte-identical to the authored sources; the drift test passes unchanged and fails on a mutated copy | ✓ VERIFIED | `cmp` of both CSS and JS pairs identical; `mix test test/contract/asset_drift_test.exs` → passed with a `tmp_dir` mutated-copy control |
| 4   | The shipped hook bundle defines `FablebookCanvas` (Phase 24 navigation interception), `FablebookCopyScenario` and `FablebookJourneySteps` as the single source of truth with no dynamic evaluation | ✓ VERIFIED | `assets/js/fablebook.js:18-138`; `mix test test/contract/asset_js_content_test.exs` → passed (hook names, `fablebook_navigate`, `dataset.copySource`, seeded eval control) |
| 5   | The asset plug serves the current digest with exact `text/css` / `text/javascript` and `cache-control: public, max-age=31536000, immutable`; a stale or unknown digest is a 404 | ✓ VERIFIED | `lib/fablebook/assets.ex:30-47`; `mix test test/fablebook/assets_delivery_test.exs` → passed (headers, exact bytes, stale 404 for both kinds) |
| 6   | A rendered page links the stylesheet and loads the classic script from digest-addressed URLs with the nonce; the script has no `defer`/`async`/`type`; canvas and unavailable actions also carry both tags; a nil base omits them | ✓ VERIFIED | `lib/fablebook/book_live.ex:462-472`; `assets_delivery_test.exs` asserts src/href, nonce, absent defer/async/type, canvas/unavailable and nil-base omission |
| 7   | `csp_nonce_assign_key` is a validated router option (default `:csp_nonce`; nil/true/false rejected; unknown option typed error) and a configured custom key places the host nonce on both tags end to end | ✓ VERIFIED | `lib/fablebook/router.ex:33,70,236-245`; `router_canvas_test.exs` (default/custom/invalid/unknown) and `book_live_csp_nonce_test.exs` (custom-key end-to-end, nil nonce) → 20 passed |
| 8   | The `tarball_test` contract change landed in a test-only PR and the implementation in separate PRs (ADR 0021) | ✓ VERIFIED | PR #177 (`45ff740`) touches `test/contract/*` and docs only — `git diff --stat 45ff740~1 45ff740 -- lib/ .github/ mix.exs bin/` is empty; implementation in #178/#179; `mix test test/planning/contract_rule_test.exs` → 17 passed |
| 9   | No new CI job is added and `ci.yml` stays under its cap | ✓ VERIFIED | `.github/workflows/ci.yml` is 239 lines (≤250) and untouched during the phase (`git log 45ff740~1..HEAD -- .github/workflows/ci.yml` empty); the drift test runs inside the existing `mix ci` core job |
| 10  | ADR 0005, 0003 and 0019 record the delivery decision and the planning guards stay green | ✓ VERIFIED | `grep` needles present (authored/byte-for-byte/drift/digest-addressed; window.FablebookHooks; single Amendments + single Reversal trigger); `mix test test/planning/canvas_claims_test.exs test/planning/contract_rule_test.exs` → 17 passed |
| 11  | The operator host chrome CSS is unchanged (Phase 26 owns removal and consumption) | ✓ VERIFIED | `git log 45ff740~1..HEAD -- hosts/operator/priv/static/assets/app.css` is empty |

**Score:** 11/11 truths verified (0 present, behavior-unverified)

### Deferred Items

Items not yet met but explicitly addressed in later milestone phases.

| # | Item | Addressed In | Evidence |
|---|------|-------------|----------|
| 1 | Fresh host renders styled catalog with all three hooks mounted and zero console/page errors (ASSET-08) | Phase 26 | Phase 26 SC2/SC3 (hosted `e2e` receipt) |
| 2 | Mobile `Browse`/`Attrs` disclosures operate from a shipped script (WR-04) | Phase 26 | `25-REVIEW-DISPOSITION.md` WR-04: the UI-SPEC assigns this to the host |

### Advisory (New Scope, Unevidenced)

| # | Finding | Category | Why Advisory |
|---|---------|----------|--------------|
| 1 | Tarball expected-asset set derives from `package.files` (WR-05) | other | Test-only hardening deferred under ADR 0021; `bin/verify_root_dependency_boundary` backstops a removal in CI today |

### Required Artifacts

| Artifact | Expected    | Status | Details |
| -------- | ----------- | ------ | ------- |
| `assets/css/fablebook.css` | Authored chrome stylesheet | ✓ VERIFIED | Non-empty; required selectors, scoped base/reduced-motion, no host rules (content test) |
| `priv/static/fablebook.css` | Byte-identical committed copy | ✓ VERIFIED | `cmp` identical to authored source |
| `assets/js/fablebook.js` | Authored classic IIFE with three hooks | ✓ VERIFIED | Defines `window.FablebookHooks` with the three hooks; no dynamic eval |
| `priv/static/fablebook.js` | Byte-identical committed copy | ✓ VERIFIED | `cmp` identical to authored source |
| `bin/build_chrome_assets` | Byte-copy command | ✓ VERIFIED | Executable; `set -euo pipefail`, `mkdir -p`, plain `cp` |
| `lib/fablebook/assets.ex` | Compile-time embed, MD5 digests, URL builder, digest-checked Plug | ✓ VERIFIED | `@external_resource` + `File.read!`; exact headers; stale 404; CSRF-skip removed (WR-03) |
| `lib/fablebook/router.ex` | Asset routes, session MFA, validated `csp_nonce_assign_key` | ✓ VERIFIED | Routes, `__session__/4`, literal-atom validation, configured key threaded to both MFAs |
| `lib/fablebook/book_live.ex` | asset_base adoption and nonce'd tags for every action | ✓ VERIFIED | Both mount clauses adopt base + key; render emits link and classic script outside action branches |
| `mix.exs` | Package files allowlist for the two assets | ✓ VERIFIED | Exactly the two `priv/static` paths; no new dependency |
| `bin/verify_root_dependency_boundary` | Exact package files change allowance + self-tests | ✓ VERIFIED | `--self-test` prints "policy self-test passed" |
| `test/contract/asset_css_content_test.exs` | ASSET-02 content contract | ✓ VERIFIED | 6 tests incl. seeded forbidden-rule control |
| `test/contract/asset_drift_test.exs` | ASSET-06 drift guard | ✓ VERIFIED | Glob drift check + mutated-copy control |
| `test/contract/asset_js_content_test.exs` | ASSET-03 hook assertions | ✓ VERIFIED | Required needles + eval control |
| `test/fablebook/assets_delivery_test.exs` | ASSET-04 plug headers/404 and render tags/nonce | ✓ VERIFIED | 11 tests across plug and render |
| `test/fablebook/router_canvas_test.exs` | Asset routes, session MFA, option validation | ✓ VERIFIED | 14 tests |
| `test/fablebook/book_live_csp_nonce_test.exs` | Custom-key end-to-end + nil nonce | ✓ VERIFIED | Custom key on both tags; nil omits attribute |
| `test/contract/tarball_test.exs` | Conditional exact-set allowlist + rejection control | ✓ VERIFIED | Release build test passes; fast control denies `priv/static/app.js` |
| `test/contract/mount_literal_ast_test.exs` | Session-shape and asset-route tolerant Book finder | ✓ VERIFIED | Matches map and `{Router, :__session__, [book | _]}` shapes |
| `docs/adr/0005-livedashboard-style-packaging.md` | Authored-asset + drift decision | ✓ VERIFIED | Single Reversal trigger; required terms present |
| `docs/adr/0003-iframe-canvas-through-host-pipeline.md` | Digest-addressed placement-CSS amendment | ✓ VERIFIED | Single Amendments + single Reversal trigger; amendment needles intact |
| `docs/adr/0019-dx-install-upgrade.md` | Hook-registration notice path | ✓ VERIFIED | `window.FablebookHooks` + "Never touches" rule preserved |

### Key Link Verification

| From | To  | Via | Status | Details |
| ---- | --- | --- | ------ | ------- |
| `assets/css/fablebook.css` | `priv/static/fablebook.css` | `bin/build_chrome_assets` byte copy; drift test `File.read!` bytes | ✓ WIRED | Identical bytes; drift test green with negative control |
| `assets/js/fablebook.js` | `priv/static/fablebook.js` | byte copy; drift glob `assets/js/*.js` | ✓ WIRED | Identical bytes |
| `priv/static/fablebook.*` | `lib/fablebook/assets.ex` | `@external_resource` + `File.read!`; `current_hash/1`, `url/2` | ✓ WIRED | Embedded at compile time; digests served |
| `lib/fablebook/assets.ex` | `lib/fablebook/router.ex` | Asset `get` routes and session MFA `asset_base` | ✓ WIRED | `router_canvas_test` asserts routes + MFA |
| `lib/fablebook/router.ex` | `lib/fablebook/book_live.ex` | session MFA → mount `asset_base`, `csp_nonce_assign_key`, `csp_nonce` | ✓ WIRED | End-to-end custom-key render test |
| `mix.exs` | `test/contract/tarball_test.exs` | `package.files` drives expected asset set | ✓ WIRED | Release build test passes with both assets listed |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
| -------- | ------------- | ------ | ------------------ | ------ |
| `BookLive.render/1` stylesheet link | `@asset_base` → `Assets.url(:css, …)` | session `"asset_base"` from router MFA `scoped_path/2` | Yes — mount-prefixed digest URL | ✓ FLOWING |
| `BookLive.render/1` script tag | `@asset_base` → `Assets.url(:js, …)` | session `"asset_base"` | Yes | ✓ FLOWING |
| Nonce attributes | `assigns[assigns.csp_nonce_assign_key]` | session `"csp_nonce"` from `conn.assigns[nonce_key]` | Yes — custom key proven end to end | ✓ FLOWING |
| `Fablebook.Assets.call/2` body | `@css` / `@js` module attributes | `File.read!` of committed `priv/static` files | Yes — exact embedded bytes | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
| -------- | ------- | ------ | ------ |
| Asset contract + delivery suite | `mix test test/contract/asset_css_content_test.exs test/contract/asset_js_content_test.exs test/contract/asset_drift_test.exs test/fablebook/assets_delivery_test.exs` | 25 passed | ✓ PASS |
| Router + nonce suite | `mix test test/fablebook/router_canvas_test.exs test/fablebook/book_live_csp_nonce_test.exs` | 20 passed | ✓ PASS |
| Tarball release build (exact asset set) | `mix test test/contract/tarball_test.exs --include release` | 4 passed | ✓ PASS |
| Tarball fast rejection control | `mix test test/contract/tarball_test.exs --only fast` | 1 passed, 3 excluded | ✓ PASS |
| Boundary script self-test | `bash bin/verify_root_dependency_boundary --self-test` | "policy self-test passed" | ✓ PASS |
| Planning guards (ADR + ADR 0021) | `mix test test/planning/canvas_claims_test.exs test/planning/contract_rule_test.exs` | 17 passed | ✓ PASS |
| Committed bytes identical | `cmp assets/css/fablebook.css priv/static/fablebook.css` and JS | identical | ✓ PASS |

### Probe Execution

| Probe | Command | Result | Status |
| ----- | ------- | ------ | ------ |
| None declared | — | No `scripts/*/tests/probe-*.sh` referenced by the phase | not-run |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
| ----------- | ---------- | ----------- | ------ | -------- |
| ASSET-01 | 25-02, 25-04 | `mix hex.build` includes exactly the two assets; every other `priv/` path rejected | ✓ SATISFIED | Tarball release test + fast rejection control; `mix.exs` allowlist |
| ASSET-02 | 25-03 | Shipped stylesheet defines chrome classes; no host font/theme/body rules | ✓ SATISFIED | `asset_css_content_test` |
| ASSET-03 | 25-04 | Hook bundle defines the three hooks incl. Phase 24 interception | ✓ SATISFIED | `asset_js_content_test` + JS source |
| ASSET-04 | 25-02, 25-04 | Serves from digest URLs with immutable caching; inline tags carry the nonce | ✓ SATISFIED | `assets_delivery_test` + `router_canvas_test` |
| ASSET-05 | 25-05 | `csp_nonce_assign_key` validated option (default `:csp_nonce`), typed error | ✓ SATISFIED | `router_canvas_test` + `book_live_csp_nonce_test` |
| ASSET-06 | 25-03 | CI drift check fails on a difference and passes unchanged | ✓ SATISFIED | `asset_drift_test` + mutated-copy control; runs in `mix ci` |

No orphaned requirements: all six Phase 25 IDs are claimed by plans and satisfied. ASSET-07/08/09 are Phase 26.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
| ---- | ---- | ------- | -------- | ------ |
| — | — | No `TBD`/`FIXME`/`XXX`, no PII or absolute home paths in phase source files | — | None |

### Human Verification Required

None for Phase 25. Every Phase 25 behavior has automated verification. The browser-observable proof (styled fresh host, hooks mounted, zero console/page errors) is Phase 26's hosted `e2e` receipt and is recorded `not-run` here, never `pass`.

### Gaps Summary

No gaps. All eleven must-have truths are verified against the merged codebase on `main`: the two committed assets are byte-identical to their authored sources and drift-guarded; `Fablebook.Assets` embeds and serves them from digest-addressed URLs with exact content types, immutable caching and a stale-digest 404; `BookLive` emits nonce'd link and classic script tags for the catalog, canvas and unavailable actions; `csp_nonce_assign_key` is a validated option proven end to end; the package and boundary allowlist are exact; the test-only contract PR preceded the implementation PR (ADR 0021); and `ci.yml` is unchanged at 239 lines with the drift check running in the existing lane.

Two warnings from `25-REVIEW.md` were deferred (WR-04 mobile disclosure → Phase 26; WR-05 tarball derivation hardening → test-only follow-up, backstopped by the boundary script) and the remaining Info items were accepted or deferred with recorded dispositions. The three code-review fixes (WR-01 reduced-motion animations, WR-02 44px target, WR-03 dead CSRF skip) are present in the merged code.

---

_Verified: 2026-12-20T07:49:59Z_
_Verifier: Claude (gsd-verifier)_
