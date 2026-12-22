---
phase: "30"
slug: "driver-app-screens"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-22"
---

# Phase 30 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (root and `hosts/operator`); no browser runner in this phase |
| **Config file** | root `mix.exs`, `hosts/operator/mix.exs`, `hosts/operator/config/test.exs` |
| **Quick run command** | `cd hosts/operator && MIX_ENV=test mix test test/driver_app_test.exs --warnings-as-errors` |
| **Full suite command** | `bin/verify_operator_host` (host), `mix ci` (root), `bin/verify_canon --check-canon` (lint) |
| **Estimated runtime** | ~30 s focused; host suite ~60 s |

---

## Sampling Rate

- **After every task commit:** `bin/pre_push` plus `cd hosts/operator && mix compile --warnings-as-errors` and the focused host test.
- **After every plan wave:** the driver, board, conformance, copy and canon host tests plus `bin/verify_operator_host`.
- **Before `/gsd-verify-work`:** `mix ci`, `bin/verify_operator_host` and `bin/verify_canon --check-canon` green on the exact head.
- **Max feedback latency:** ~120 seconds for the focused set.

---

## Per-Task Verification Map

Task IDs are filled by the planner; this map fixes the requirement → proof binding.

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 30-01-T1 | 01 | 1 | SHOWCASE-04 | structural | `cd hosts/operator && MIX_ENV=test mix test test/driver_app_test.exs --warnings-as-errors` | ✅ | ✅ green |
| 30-01-T3 | 01 | 1 | SHOWCASE-04 | structural (CSS) | same file — role values, Signal only in the lane rule, zero Steel, no Secondary text, block before `.lx-board {` | ✅ | ✅ green |
| 30-02-T3 | 02 | 2 | SHOWCASE-05 | structural | same file — every state class covered or waived, `gaps == []` | ✅ | ✅ green |
| 30-01-T2 | 01 | 1 | SHOWCASE-05 | structural | same file — source copy and visibly distinct data | ✅ | ✅ green |
| 30-02-T3 | 02 | 2 | SHOWCASE-06 | structural | same file — citations to `persona-driver`/`job-driver`, first pointer `/cases/N` | ✅ | ✅ green |
| 30-02-T3 | 02 | 2 | SHOWCASE-06 | structural | same file — identity-stripped SHA-256 pairwise distinctness | ✅ | ✅ green |
| 30-01-T1 / 30-03-T2 | 01/03 | 1/3 | SHOWCASE-06 | structural | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs` — orphan/uncovered `[]` | ✅ | ✅ green |
| 30-03-T3 | 03 | 3 | SHOWCASE-05 | structural | `cd hosts/operator && MIX_ENV=test mix test test/canon_copy_test.exs` — Driver app scope clean | ✅ | ✅ green |
| 30-02-T1 | 02 | 2 | SHOWCASE-04 | structural | `mix test test/fablebook/storybook_value_lint_test.exs` | ✅ | ✅ green |
| 30-03-T1/T2 | 03 | 3 | SHOWCASE-04/05/06 | structural | `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check`; `bin/verify_operator_host_prod` | ✅ | ✅ green |
| 30-01-T3 | 01 | 1 | regression | structural | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_conformance_test.exs` | ✅ | ✅ green |
| — | — | — | Browser proof | e2e | Phase 31 `e2e` leg | **not-run in Phase 30** | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `hosts/operator/test/driver_app_test.exs` — structural, conformance, coverage, citation and pairwise-hash checks.
- [x] A Driver app scope test inside `hosts/operator/test/canon_copy_test.exs` (additive).
- [x] The three component modules under `hosts/operator/lib/operator_host/components/` (implementation).

*No framework install is needed; ExUnit and every helper already exist.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Browser proof of the driver screens | SHOWCASE-04 (partly) | Requires the operator `e2e` leg | Phase 31 |
| Owner visual review of the driver screens | SHOWCASE-04 (partly) | Irreducible judgment | Phase 31 |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 120s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** validated 2026-12-22
