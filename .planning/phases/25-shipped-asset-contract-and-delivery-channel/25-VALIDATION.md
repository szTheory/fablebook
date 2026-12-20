---
phase: "25"
slug: "shipped-asset-contract-and-delivery-channel"
status: draft
nyquist_compliant: false
wave_0_complete: false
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
| **Quick run command** | `mix test test/contract/asset_drift_test.exs test/contract/asset_content_test.exs test/fablebook/assets_plug_test.exs test/fablebook/book_live_assets_test.exs test/fablebook/router_canvas_test.exs test/contract/style_attr_test.exs` |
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
| 25-01-01 | 01 | 1 | ASSET-09 (docs part) | — | ADR amendments record the delivery decision; no code claim | docs | `mix test test/planning/canvas_claims_test.exs test/planning/contract_rule_test.exs` | ✅ | ⬜ pending |
| 25-02-01 | 02 | 1 | ASSET-01 | — | Test-only allowlist keeps every other `priv/` path denied | contract | `mix test test/contract/tarball_test.exs --include release` | ✅ (test-only PR) | ⬜ pending |
| 25-02-02 | 02 | 1 | ASSET-04 | — | Session MFA and asset `get` routes accepted without weakening the AST guard | contract | `mix test test/contract/mount_literal_ast_test.exs` | ✅ (test-only PR) | ⬜ pending |
| 25-03-01 | 03 | 1 | ASSET-02 | — | Shipped CSS has the chrome selectors and no host theme/font/body rules | contract | `mix test test/contract/asset_content_test.exs` | ❌ Wave 0 | ⬜ pending |
| 25-03-02 | 03 | 1 | ASSET-06 | — | Drift passes unchanged and fails on a mutated copy | contract | `mix test test/contract/asset_drift_test.exs` | ❌ Wave 0 | ⬜ pending |
| 25-04-01 | 04 | 2 | ASSET-03 | T-25-01 | Bundle defines the three hooks and Phase 24 interception; no inline styles | contract | `mix test test/contract/asset_content_test.exs test/contract/style_attr_test.exs` | ❌ Wave 0 | ⬜ pending |
| 25-04-02 | 04 | 2 | ASSET-04 | T-25-02 | Digest URL, content types, immutable header, stale-digest 404 | unit/plug | `mix test test/fablebook/assets_plug_test.exs` | ❌ Wave 0 | ⬜ pending |
| 25-04-03 | 04 | 2 | ASSET-04 | T-25-03 | Nonce on every Fablebook-authored link/script; classic script before deferred host `app.js` | render | `mix test test/fablebook/book_live_assets_test.exs` | ❌ Wave 0 | ⬜ pending |
| 25-04-04 | 04 | 2 | ASSET-01 | — | Package `files:` includes exactly the two assets; boundary script allowlist stays precise | contract | `mix test test/contract/tarball_test.exs --include release && bin/verify_root_dependency_boundary` | ✅ (updated in plan) | ⬜ pending |
| 25-05-01 | 05 | 2 | ASSET-05 | T-25-04 | `csp_nonce_assign_key` default/custom/unknown typed error; session nonce adoption | unit | `mix test test/fablebook/router_canvas_test.exs test/fablebook/book_live_csp_nonce_test.exs` | ✅ | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `test/contract/asset_content_test.exs` — covers ASSET-02 and ASSET-03.
- [ ] `test/contract/asset_drift_test.exs` — covers ASSET-06.
- [ ] `test/fablebook/assets_plug_test.exs` — covers ASSET-04 headers/404.
- [ ] `test/fablebook/book_live_assets_test.exs` — covers ASSET-04 render tags/nonce.
- [ ] Test-only PR updates `test/contract/tarball_test.exs` and `test/contract/mount_literal_ast_test.exs`.
- [ ] `bin/verify_root_dependency_boundary` allowlist plus positive/negative self-tests for the `mix.exs` package `files:` change.
- [ ] No framework install needed; `LazyHTML` and `Plug.Test` already exist.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None in Phase 25 | — | The browser proof (styled fresh host, hooks mounted, zero console errors) is Phase 26's hosted `e2e` receipt and is recorded `not-run` here, not a human item | — |

*All Phase 25 behaviors have automated verification. Browser-observable behavior is deferred to Phase 26's automated `e2e` lane.*

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 180s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
