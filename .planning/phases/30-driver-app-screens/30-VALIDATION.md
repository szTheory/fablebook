---
phase: "30"
slug: "driver-app-screens"
status: draft
nyquist_compliant: false
wave_0_complete: false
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
| TBD | TBD | TBD | SHOWCASE-04 | structural | `cd hosts/operator && MIX_ENV=test mix test test/driver_app_test.exs --warnings-as-errors` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-04 | structural (CSS) | same file — role values, Signal only in the lane rule, zero Steel, no Secondary text, block before `.lx-board {` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-05 | structural | same file — every state class covered or waived, `gaps == []` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-05 | structural | same file — source copy and visibly distinct data | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-06 | structural | same file — citations to `persona-driver`/`job-driver`, first pointer `/cases/N` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-06 | structural | same file — identity-stripped SHA-256 pairwise distinctness | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-06 | structural | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs` — orphan/uncovered `[]` | ✅ | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-05 | structural | `cd hosts/operator && MIX_ENV=test mix test test/canon_copy_test.exs` — Driver app scope clean | ✅ | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-04 | structural | `mix test test/fablebook/storybook_value_lint_test.exs` | ✅ | ⬜ pending |
| TBD | TBD | TBD | SHOWCASE-04/05/06 | structural | `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check`; `bin/verify_operator_host_prod` | ✅ | ⬜ pending |
| TBD | TBD | TBD | regression | structural | `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_conformance_test.exs` | ✅ | ⬜ pending |
| — | — | — | Browser proof | e2e | Phase 31 `e2e` leg | **not-run in Phase 30** | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `hosts/operator/test/driver_app_test.exs` — structural, conformance, coverage, citation and pairwise-hash checks.
- [ ] A Driver app scope test inside `hosts/operator/test/canon_copy_test.exs` (additive).
- [ ] The three component modules under `hosts/operator/lib/operator_host/components/` (implementation).

*No framework install is needed; ExUnit and every helper already exist.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Browser proof of the driver screens | SHOWCASE-04 (partly) | Requires the operator `e2e` leg | Phase 31 |
| Owner visual review of the driver screens | SHOWCASE-04 (partly) | Irreducible judgment | Phase 31 |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
