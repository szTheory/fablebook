---
phase: "29"
slug: "foundations-cheap-checks-and-operator-browser-harness"
status: validated
nyquist_compliant: true
wave_0_complete: true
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
| **Estimated runtime** | ~30 s focused; `bin/verify_e2e` 29 s local |

---

## Sampling Rate

- **After every task commit:** `bin/pre_push` set (format, compile, credo, xref, canon, change-scoped tests).
- **After every plan wave:** the focused operator tests plus the root `mix ci` lane.
- **Before `/gsd-verify-work`:** `mix ci`, `bin/verify_operator_host` and a hosted exact-head `e2e` run must be green.
- **Max feedback latency:** ~120 seconds for the focused set.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 29-01-T1 | 01 | 1 | LOGCANON-03 | structural | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-01-T2 | 01 | 1 | LOGCANON-03 | structural | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs test/canon_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-01-T3 | 01 | 1 | LOGCANON-03 | structural | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs test/canon_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-01-T4 | 01 | 1 | LOGCANON-03 | structural | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-02-T1 | 02 | 1 | LOGCANON-04 | structural | `cd hosts/operator && MIX_ENV=test mix test test/canon_conformance_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-02-T2 | 02 | 1 | LOGCANON-04 | structural | `cd hosts/operator && MIX_ENV=test mix test test/canon_conformance_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-02-T3 | 02 | 1 | LOGCANON-04 | structural | `mix test test/fablebook/storybook_value_lint_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-03-T1 | 03 | 2 | LOGCANON-05 | structural | `cd hosts/operator && MIX_ENV=test mix test test/canon_copy_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-03-T2 | 03 | 2 | LOGCANON-05 | structural | `cd hosts/operator && MIX_ENV=test mix test test/canon_copy_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 29-03-T3 | 03 | 2 | LOGCANON-05 | structural | `bin/verify_canon --check-canon && bin/verify_canon --self-test` | ✅ | ✅ green |
| 29-04-T1 | 04 | 2 | EVID precursor | e2e | `bin/verify_e2e` | ✅ | ✅ green (local) |
| 29-04-T2 | 04 | 2 | EVID precursor | e2e | `bin/verify_e2e` | ✅ | ✅ green (local) |
| 29-04-T3 | 04 | 2 | EVID precursor | evidence | `.planning/CI-PERFORMANCE.md` field check | ✅ | ⚠ hosted `not-run` |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠ flaky*

---

## Wave 0 Requirements

All Wave 0 items were delivered during execution:

- [x] `hosts/operator/test/` Foundations structural tests.
- [x] `hosts/operator/test/canon_conformance_test.exs` declaration-block and rendered-board checks.
- [x] `test/fablebook/storybook_value_lint_test.exs` source lint.
- [x] `hosts/operator/test/canon_copy_test.exs` glossary/retired/`thisNotThat` checks.
- [x] `hosts/operator/test/operator_browser_test.exs` plus the test-support logger and `test_helper` wiring.
- [x] `bin/verify_e2e` operator leg.
- [x] `hosts/operator/mix.lock` and `hosts/operator/mix.floor.lock` regenerated.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Owner visual review of Foundations | LOGCANON-03 (partly) | Irreducible judgment of visual quality and product language | Phase 31 puts the owner review to the owner |
| Hosted exact-head `e2e` receipt | EVID precursor | Requires a pushed branch and hosted CI run | Push the phase branch and record the run link, head and duration |

---

## Validation Audit

| Audit Date | Gaps Found | Resolved | Escalated | Run By |
|------------|------------|----------|-----------|--------|
| 2026-12-21 | 0 | 0 | 0 | gsd-validate-phase |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 120s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** validated 2026-12-21
