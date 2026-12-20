---
phase: "24"
slug: "canvas-browser-proofs-and-e2e-lane"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-19"
validated: "2026-12-19"
---

# Phase 24 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit + `phoenix_test_playwright == 0.19.0` (host `:test` only) |
| **Config file** | `hosts/vanilla/config/test.exs`, `hosts/vanilla/test/test_helper.exs` |
| **Quick run command** | `cd hosts/vanilla && FABLEBOOK_E2E=1 PORT=4017 MIX_ENV=test mix test --only browser --warnings-as-errors` |
| **Full suite command** | `bin/verify_e2e` |
| **Root contract command** | `mix test test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs test/fablebook/install_docs_test.exs test/contract/canvas_containment_pins_test.exs` |
| **Estimated runtime** | ~13 s for the browser lane locally; ~133 s for the `e2e` job hosted |

---

## Sampling Rate

- **After every task commit:** `cd hosts/vanilla && MIX_ENV=test mix compile --warnings-as-errors`, plus the focused `mix test --only browser` file being edited.
- **After every plan wave:** `bin/verify_e2e` locally, plus the root contract command above.
- **Before `/gsd-verify-work`:** `bin/verify_e2e` green locally, the exact-head hosted `e2e` job green and `ci-gate` green.
- **Max feedback latency:** ~120 s locally for the full browser lane; the focused files are ~13 s.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 24-01-01 | 01 | 1 | FIDEL-07 | T-24-01 | The harness never disables the page CSP; the host suite stays Node-free | browser + host | `cd hosts/vanilla && … mix test test/vanilla_web/canvas_browser_smoke_test.exs --only browser … && env -u FABLEBOOK_E2E bin/verify_vanilla_host` | ✅ | ✅ green |
| 24-01-02 | 01 | 1 | FIDEL-07 | T-24-02, T-24-10 | Digest-pinned image, exact npm pin, `ci-gate.needs`, ≤250 lines | contract | `bash -n bin/verify_e2e && … && mix test test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs` | ✅ | ✅ green |
| 24-02-01 | 02 | 2 | FIDEL-03 | T-24-03, T-24-04 | Nonce CSP replaces the stock header only when the gate is on; the dead render adopts the host nonce | unit/integration | `cd hosts/vanilla && mix test test/vanilla_web/canvas_csp_test.exs && … mix test test/fablebook/book_live_csp_nonce_test.exs …` | ✅ | ✅ green |
| 24-02-02 | 02 | 2 | FIDEL-03 | T-24-03 | Parsed host stylesheet, computed utilities, font stack, zero violations with a positive control | browser | `… mix test test/vanilla_web/canvas_browser_fidelity_test.exs --only browser …` | ✅ | ✅ green |
| 24-03-01 | 03 | 3 | FIDEL-05 | T-24-05, T-24-06 | Same-origin http(s) only; `phx-*`/`data-phx-link`/`download`/target/modifier exclusions; record-only server clause | browser | `… mix test test/vanilla_web/canvas_browser_navigation_test.exs --only browser …` | ✅ | ✅ green |
| 24-03-02 | 03 | 3 | FIDEL-06 | T-24-06 | Real ready postMessage and an independent canvas event on the signed topic | browser | `… mix test test/vanilla_web/canvas_browser_fidelity_test.exs --only browser …` | ✅ | ✅ green |
| 24-04-01 | 04 | 4 | FIDEL-04 | T-24-07, T-24-08 | Failing panel and mutation stay in their own documents; the UI catalog and sibling stay live | browser | `… mix test test/vanilla_web/canvas_browser_containment_test.exs --only browser …` | ✅ | ✅ green |
| 24-04-02 | 04 | 4 | FIDEL-04 | T-24-07 | At most one `src` change, then stable | browser | `… mix test test/vanilla_web/canvas_browser_reload_test.exs --only browser …` | ✅ | ✅ green |
| 24-05-01 | 05 | 5 | FIDEL-08 | T-24-09 | Host README and ADR 0020 record the test-only wiring; docs agree on the test inventory | docs + contract | `mix test test/fablebook/install_docs_test.exs && …` | ✅ | ✅ green |
| 24-05-02 | 05 | 5 | FIDEL-08 | T-24-09 | Eight rows, `pass`/`fail`/`not-run` only, hosted links on passes, rows 5 and 6 `not-run` | recorded | ledger structural check | ✅ | ✅ green |
| 24-05-03 | 05 | 5 | FIDEL-07 | T-24-09 | Exact-head e2e duration, critical path and queue recorded | recorded | receipt + `CI-PERFORMANCE.md` greps | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `hosts/vanilla/test/vanilla_web/canvas_csp_test.exs` — FIDEL-03 header/nonce/gate proof.
- [x] `lib/fablebook/book_live.ex` — `assign_new(:csp_nonce, fn -> nil end)`, covered by `test/fablebook/book_live_csp_nonce_test.exs`.
- [x] `hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs` — Wave 0 smoke.
- [x] `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs` — FIDEL-03 + FIDEL-06.
- [x] `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs` — FIDEL-04.
- [x] `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs` — FIDEL-05.
- [x] `hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs` — row 8.
- [x] `hosts/vanilla/test/support/adversarial/probe.ex` — `browser_proofs` Scenario.
- [x] `bin/verify_e2e` (mode 100755).
- [x] `24-VERIFICATION.md` — eight-row ledger.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None | — | All phase behaviors have automated verification. | — |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 120s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** validated 2026-12-19

---

## Validation Audit Trail

| Date | Tasks | Covered | Gaps | Note |
|------|-------|---------|------|------|
| 2026-12-19 | 11 | 11 | 0 | Every task carries a runnable `<automated>` verify with a `<fails_when>`; no gap closure needed. |
