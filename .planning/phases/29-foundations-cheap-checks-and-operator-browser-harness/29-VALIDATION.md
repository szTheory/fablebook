---
phase: "29"
slug: "foundations-cheap-checks-and-operator-browser-harness"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-21"
---

# Phase 29 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (Elixir 1.20.4); `PhoenixTest.Playwright` 0.19.0 for the browser leg |
| **Config file** | root `mix.exs`, `hosts/operator/mix.exs`, `hosts/operator/config/test.exs` |
| **Quick run command** | `MIX_ENV=test mix test <changed test files> --warnings-as-errors` (root or `hosts/operator`) |
| **Full suite command** | `mix ci` (root), `bin/verify_operator_host`, `bin/verify_e2e` |
| **Estimated runtime** | ~90 s focused; `mix ci` and the operator suite are longer; `e2e` is minutes |

---

## Sampling Rate

- **After every task commit:** `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict`, `mix xref graph --format cycles --label compile-connected --fail-above 0`, `bin/verify_canon --check-canon` (the `bin/pre_push` set).
- **After every plan wave:** the focused operator tests plus the root `mix ci` lane.
- **Before `/gsd-verify-work`:** `mix ci`, `bin/verify_operator_host` and a hosted exact-head `e2e` run must be green.
- **Max feedback latency:** ~120 seconds for the focused set.

---

## Per-Task Verification Map

Task IDs are filled by the planner; this map fixes the requirement → proof binding.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| TBD | TBD | TBD | LOGCANON-03 | T-29-01 | Canon prose rendered escaped, never raw | structural | operator `catalog_ui_test.exs` Foundations tests | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-03 | — | Canon-less Book hides the link and normalizes the URL | structural | operator catalog test | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-03 | T-29-02 | No `style=` and no `phx-*` in Foundations | structural | root `test/contract/style_attr_test.exs` | ✅ | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-04 | — | Every `--lx-*` literal is a canon value | structural | operator conformance test | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-04 | — | Every rendered board value resolves to canon or a documented exception | structural | operator conformance test | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-04 | — | No raw hex/rgb/hsl/px/rem in screen modules | structural | root source lint | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-05 | — | Retired wording and `thisNotThat` absent from rendered board text and accessible names | structural | operator copy test | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-05 | — | Eight contrast pairs meet their stated minimums | structural | `bin/verify_canon --check-canon` + root test | ✅ | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-05 | T-29-03 | Every entry, token file, provenance commit and notice validated | structural | `bin/verify_canon --check-canon` | ✅ / extend | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-05 / EVID precursor | — | Chrome, Foundations, board geometry, fonts ready, overflow, zero console/page errors | e2e | `bin/verify_e2e` operator leg | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | LOGCANON-05 | — | `e2e` duration measured and compared | evidence | hosted exact-head run + `CI-PERFORMANCE.md` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `hosts/operator/test/` Foundations structural tests (section order, counts, links, badges, empty states).
- [ ] `hosts/operator/test/` declaration-block and rendered-board conformance tests.
- [ ] Root source-lint test over `hosts/operator/storybook/*.ex`.
- [ ] `hosts/operator/test/` glossary, retired-wording and `thisNotThat` copy test.
- [ ] `hosts/operator/test/operator_browser_test.exs` (browser tag) plus the `test/support` logger and `test_helper` wiring.
- [ ] `bin/verify_e2e` operator leg.
- [ ] `hosts/operator/mix.lock` and `hosts/operator/mix.floor.lock` regenerated for the test-only Playwright dependency.

*No framework install gap: ExUnit and `phoenix_test_playwright` are already available.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Owner visual review of Foundations | LOGCANON-03 (partly) | Irreducible judgment of visual quality and product language | Phase 31 puts the owner review to the owner; Phase 29 records rendered evidence only |

*Everything else in this phase has automated verification.*

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
