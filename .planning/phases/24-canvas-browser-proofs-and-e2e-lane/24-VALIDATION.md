---
phase: "24"
slug: "canvas-browser-proofs-and-e2e-lane"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-19"
---

# Phase 24 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> Seeded from `24-RESEARCH.md` § Validation Architecture. `validate-phase` fills the per-task rows after execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit + `phoenix_test_playwright == 0.19.0` (host `:test` only) |
| **Config file** | `hosts/vanilla/config/test.exs`, `hosts/vanilla/test/test_helper.exs` |
| **Quick run command** | `cd hosts/vanilla && FABLEBOOK_E2E=1 PORT=4017 MIX_ENV=test mix test --only browser --warnings-as-errors` |
| **Full suite command** | `bin/verify_e2e` |
| **Root contract command** | `mix test test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs test/fablebook/install_docs_test.exs test/contract/canvas_containment_pins_test.exs` |
| **Estimated runtime** | ~60–120 s locally; ~4–7 min in the pinned container |

---

## Sampling Rate

- **After every task commit:** `cd hosts/vanilla && MIX_ENV=test mix compile --warnings-as-errors`, plus the focused `mix test --only browser` file being edited.
- **After every plan wave:** `bin/verify_e2e` locally, plus the root contract command above.
- **Before `/gsd-verify-work`:** `bin/verify_e2e` green locally, the exact-head hosted `e2e` job green and `ci-gate` green.
- **Max feedback latency:** ~120 s locally.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| TBD | TBD | 0 | FIDEL-03 | T-24-01 | Nonce CSP is a no-op unless `FABLEBOOK_E2E=1`; header keeps `frame-ancestors 'self'` | unit/integration | `cd hosts/vanilla && MIX_ENV=test mix test test/vanilla_web/canvas_csp_test.exs` | ❌ W0 | ⬜ pending |
| TBD | TBD | 0 | FIDEL-03 | T-24-01 | Dead render adopts a host-assigned `:csp_nonce`, nil when unset | unit | `mix test test/fablebook/book_live_csp_nonce_test.exs` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | FIDEL-03 | T-24-01 | Parsed `app.css`, computed utility styles, host font stack, zero `securitypolicyviolation` with a positive control | browser | `mix test --only browser` (`canvas_browser_fidelity_test.exs`) | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | FIDEL-04 | T-24-02 | Failing panel and mutation stay in their own document; workbench and sibling stay live | browser | `mix test --only browser` (`canvas_browser_containment_test.exs`) | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | FIDEL-05 | T-24-03 | Link/form interception never performs server navigation; only a bounded path is logged | browser | `mix test --only browser` (`canvas_browser_navigation_test.exs`) | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | FIDEL-06 | T-24-04 | Ready postMessage and a canvas event reach the signed-topic log | browser | `mix test --only browser` (`canvas_browser_fidelity_test.exs`) | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | FIDEL-07 | T-24-05 | `e2e` job is digest-pinned, timed out, and in `ci-gate.needs`; line cap holds | contract | `mix test test/contract/ci_shape_test.exs test/contract/ci_scripts_test.exs` | ✅ existing | ⬜ pending |
| TBD | TBD | TBD | FIDEL-07 | — | Exact-head hosted critical path measured and recorded | recorded | `gh run view <id> --json jobs` → `24-VERIFICATION.md` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | FIDEL-08 | — | Eight-row ledger with `pass`/`fail`/`not-run` and hosted links | recorded | review of `24-VERIFICATION.md` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `hosts/vanilla/test/vanilla_web/canvas_csp_test.exs` — FIDEL-03 header/nonce/gate proof.
- [ ] `lib/fablebook/book_live.ex` — `assign_new(:csp_nonce, fn -> nil end)` in `assign_defaults/2`, covered by `test/fablebook/book_live_csp_nonce_test.exs`.
- [ ] `hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs` — FIDEL-03 + FIDEL-06.
- [ ] `hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs` — row 8 one-reload observation of `iframe#book-canvas[src]`.
- [ ] `hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs` — FIDEL-04.
- [ ] `hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs` — FIDEL-05.
- [ ] A Wave 0 smoke test (may be folded into the fidelity module): `visit`, wait for the `fablebook:canvas` ready message, `within(... enter-frame ...)` `assert_has("#canvas-screen")`, click one element.
- [ ] `hosts/vanilla/test/support/adversarial/probe.ex` — `mutation` and `navigation` Scenarios.
- [ ] `bin/verify_e2e` (mode 100755).
- [ ] `24-VERIFICATION.md` — eight-row ledger.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None | — | All phase behaviors have automated verification. | — |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
