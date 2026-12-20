---
phase: "25"
slug: "shipped-asset-contract-and-delivery-channel"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-19"
---

# Phase 25 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (Elixir 1.20.4) |
| **Config file** | `test/test_helper.exs` (no separate config) |
| **Quick run command** | `mix test test/contract/asset_drift_test.exs test/contract/asset_css_content_test.exs test/contract/asset_js_content_test.exs test/fablebook/assets_delivery_test.exs test/fablebook/router_canvas_test.exs test/fablebook/book_live_csp_nonce_test.exs test/contract/style_attr_test.exs` |
| **Full suite command** | `mix ci` (format, compile, credo, xref, docs, tests) |
| **Estimated runtime** | ~180 seconds for the focused set; `mix ci` is the full gate |

---

## Sampling Rate

- **After every task commit:** Run `bin/pre_push` (format, warnings-as-errors compile, `credo --strict`, xref cycles) plus the focused command above.
- **After every plan wave:** Run `mix ci`.
- **Before `/gsd-verify-work`:** Full suite must be green.
- **Max feedback latency:** 180 seconds for focused checks.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 25-01-01 | 01 | 1 | — (ADR part of ASSET-09; README/usage-rules stay with 26-03) | — | ADR amendments record the delivery decision; no code claim | docs | `mix test test/planning/canvas_claims_test.exs test/planning/contract_rule_test.exs` | ✅ | ✅ green |
| 25-02-01 | 02 | 1 | ASSET-01 | — | Test-only allowlist keeps every other `priv/` path denied | contract (fast control) | `mix test test/contract/tarball_test.exs --only fast` | ✅ (test-only PR) | ✅ green |
| 25-02-02 | 02 | 1 | ASSET-04 | — | Session MFA and asset `get` routes accepted without weakening the AST guard | contract | `mix test test/contract/mount_literal_ast_test.exs` | ✅ (test-only PR) | ✅ green |
| 25-03-01 | 03 | 2 | ASSET-02 | — | Shipped CSS has the chrome selectors and no host theme/font/body rules | contract | `mix test test/contract/asset_css_content_test.exs` | ✅ | ✅ green |
| 25-03-02 | 03 | 2 | ASSET-06 | — | Drift passes unchanged and fails on a mutated copy | contract | `mix test test/contract/asset_drift_test.exs` | ✅ | ✅ green |
| 25-04-01 | 04 | 3 | ASSET-04 | T-25-02, T-25-03 | Digest URL, content types, immutable header, stale-digest 404; nonce on the stylesheet link | unit/plug/render | `mix test test/fablebook/assets_delivery_test.exs` | ✅ | ✅ green |
| 25-04-02 | 04 | 3 | ASSET-03 | T-25-01 | Bundle defines the three hooks and Phase 24 interception; no inline styles | contract | `mix test test/contract/asset_js_content_test.exs test/contract/style_attr_test.exs` | ✅ | ✅ green |
| 25-04-03 | 04 | 3 | ASSET-01, ASSET-04 | T-25-12, T-25-13 | Package allowlist exact; asset routes and session MFA; JS tags | contract/unit | `bin/verify_root_dependency_boundary --self-test && mix test test/contract/tarball_test.exs --only fast && mix test test/fablebook/router_canvas_test.exs test/fablebook/assets_delivery_test.exs` | ✅ (boundary script) | ✅ green |
| 25-05-01 | 05 | 4 | ASSET-05 | T-25-04 | Default/custom/unknown typed error; configured key in both session MFAs | unit | `mix test test/fablebook/router_canvas_test.exs` | ✅ | ✅ green |
| 25-05-02 | 05 | 4 | ASSET-05 | T-25-14 | Router-configured custom key puts the host nonce on both tags; nil nonce omits it | render | `mix test test/fablebook/book_live_csp_nonce_test.exs test/fablebook/assets_delivery_test.exs` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `test/contract/asset_css_content_test.exs` — covers ASSET-02.
- [x] `test/contract/asset_js_content_test.exs` — covers ASSET-03.
- [x] `test/contract/asset_drift_test.exs` — covers ASSET-06 (CSS pair in plan 03; the glob covers the JS pair automatically).
- [x] `test/fablebook/assets_delivery_test.exs` — covers ASSET-04 headers/404 and render tags/nonce in one file.
- [x] Test-only PR updates `test/contract/tarball_test.exs` (adds the `@tag :fast` file-checker control) and `test/contract/mount_literal_ast_test.exs`.
- [x] `bin/verify_root_dependency_boundary` allowlist plus positive/negative self-tests for the `mix.exs` package `files:` change.
- [x] No framework install needed; `LazyHTML` and `Plug.Test` already exist.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None in Phase 25 | — | The browser proof (styled fresh host, hooks mounted, zero console errors) is Phase 26's hosted `e2e` receipt and is recorded `not-run` here, not a human item | — |

*All Phase 25 behaviors have automated verification. Browser-observable behavior is deferred to Phase 26's automated `e2e` lane.*

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 180s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-20

## Validation Audit 2026-12-20

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
