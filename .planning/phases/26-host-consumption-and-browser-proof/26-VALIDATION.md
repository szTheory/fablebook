---
phase: "26"
slug: "host-consumption-and-browser-proof"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-20"
---

# Phase 26 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (root and both hosts); `phoenix_test_playwright == 0.19.0` in the `e2e` lane |
| **Config file** | `test/test_helper.exs`; `hosts/vanilla/config/test.exs`; `hosts/vanilla/test/test_helper.exs` |
| **Quick run command** | `mix test test/contract/host_asset_consumption_test.exs test/contract/docs_drift_test.exs` |
| **Full suite command** | `mix ci` + `bin/verify_vanilla_host` + `bin/verify_operator_host` + `bin/verify_e2e` |
| **Estimated runtime** | focused set < 30s; hosted `e2e` lane ~2–4 min |

---

## Sampling Rate

- **After every task commit:** `bin/pre_push` plus the focused contract test(s).
- **After every plan wave:** `mix ci`, `bin/verify_vanilla_host`, `bin/verify_operator_host`.
- **Before `/gsd-verify-work`:** `bin/verify_e2e` locally and a hosted exact-head `e2e` run link.
- **Max feedback latency:** 30 seconds for focused checks; the browser lane is the phase gate.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 26-01-01 | 01 | 1 | ASSET-07 | T-26-01 | Both hosts merge `window.FablebookHooks` and define no local hook copy | contract | `mix test test/contract/host_asset_consumption_test.exs` | ✅ | ✅ green |
| 26-01-02 | 01 | 1 | ASSET-07 | — | Vanilla host suite stays green after the merge/deletion | integration | `bin/verify_vanilla_host` | ✅ | ✅ green |
| 26-01-03 | 01 | 1 | ASSET-07 | T-26-02 | Operator suite stays green after the merge, CSS removal and session additions | integration | `bin/verify_operator_host` | ✅ | ✅ green |
| 26-02-01 | 02 | 2 | ASSET-08 | T-26-03 | The shipped hook message carries `search` again; the four recorder tests stay green | browser | `bin/verify_e2e` | ✅ (lane) | ✅ green |
| 26-02-02 | 02 | 2 | ASSET-08 | T-26-04 | Fresh vanilla catalog: computed chrome styles, all three hook mounts, zero console/page errors | browser | `bin/verify_e2e` | ✅ | ✅ green |
| 26-02-03 | 02 | 2 | ASSET-08 | — | Hosted exact-head `e2e` run link is recorded | CI receipt | GitHub Actions `e2e` job | ✅ | ✅ green |
| 26-03-01 | 03 | 2 | ASSET-09 | — | README and `usage-rules.md` match the shipped path, merge and three options | contract | `mix test test/contract/docs_drift_test.exs test/fablebook/install_docs_test.exs` | ✅ | ✅ green |
| 26-03-02 | 03 | 2 | ASSET-09 | — | ADR 0005/0003/0019/0020 wording matches the delivered channel | docs | `mix test test/planning/canvas_claims_test.exs` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `test/contract/host_asset_consumption_test.exs` — ASSET-07 with a seeded-copy negative control.
- [x] `test/contract/docs_drift_test.exs` — ASSET-09 with a negative control.
- [x] `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` — ASSET-08.
- [x] `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` — test-only journey fixture.
- [x] `hosts/vanilla/test/support/e2e_js_logger.ex` plus `Agent` wiring and `js_logger` config.
- [x] Recorder `search` fix in the four `canvas_browser_*.exs` files.
- [x] Operator host test updates (`operator_host_test.exs`, `controls_copy_test.exs`).
- [x] README/usage-rules sections and the ADR wording amendments.
- [x] No framework install; `phoenix_test_playwright`/Playwright already exist.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None | — | The browser proof is automated in the hosted `e2e` lane; any observation that cannot run is `not-run`, not a human item | — |

*All Phase 26 behaviors have automated verification in the existing lanes.*

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 30s for focused checks
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-20

## Validation Audit 2026-12-20

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
