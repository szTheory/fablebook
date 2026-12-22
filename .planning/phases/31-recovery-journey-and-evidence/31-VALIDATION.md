---
phase: "31"
slug: "recovery-journey-and-evidence"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-22"
---

# Phase 31 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (root and hosts); `PhoenixTest.Playwright` for the operator browser leg |
| **Config file** | root `mix.exs`, `hosts/operator/mix.exs`, `hosts/operator/config/test.exs` |
| **Quick run command** | `cd hosts/operator && MIX_ENV=test mix test <changed test files> --warnings-as-errors` |
| **Full suite command** | `mix ci`, `bin/verify_operator_host`, `bin/verify_e2e` |
| **Estimated runtime** | ~30 s focused; `bin/verify_e2e` ~30 s local |

---

## Sampling Rate

- **After every task commit:** `bin/pre_push` plus the focused host test.
- **After every plan wave:** the journey, catalog, board, driver, canon and copy host tests plus `bin/verify_operator_host`.
- **Before `/gsd-verify-work`:** `mix ci`, `bin/verify_operator_host`, `bin/verify_e2e` and a hosted exact-head `e2e` run.
- **Max feedback latency:** ~120 seconds for the focused set.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| TBD | 01 | 1 | RECOVERY-01 | unit/structural | canon entry resolves five story-qualified steps; a missing Scenario fails the build | ❌ W0 | ⬜ pending |
| TBD | 01 | 1 | RECOVERY-01 | unit | `Entry.key_lines` carries the line for a typed journey error | ❌ W0 | ⬜ pending |
| TBD | 02 | 2 | RECOVERY-03 | structural (test-only move) | `hosts/operator/test/journey_catalog_test.exs` with unchanged Story-route expectations | ❌ W0 | ⬜ pending |
| TBD | 03 | 3 | RECOVERY-02/03 | structural | detail route, listing, sidebar split, five steps, action-to-screen check | ❌ W0 | ⬜ pending |
| TBD | 03 | 3 | RECOVERY-03 | structural | no two Journey steps render identically; zero gaps | ❌ W0 | ⬜ pending |
| TBD | 03 | 3 | RECOVERY-03 | structural | Book title `Logistify` in the catalog and regenerated manifest | ❌ W0 | ⬜ pending |
| TBD | 04 | 4 | RECOVERY-03 | structural | vanilla long-title canon resolves two steps; both routers declare the detail route | ❌ W0 | ⬜ pending |
| TBD | 05 | 5 | RECOVERY-03 | structural | `journey_previews` removed everywhere; Story route renders `Available states`; vanilla browser tests repointed | ❌ W0 | ⬜ pending |
| TBD | 06 | 6 | EVID-01 | e2e | `bin/verify_e2e` proves catalog, board, driver and Journey with geometry, fonts, zero errors, 320 px | ❌ W0 | ⬜ pending |
| TBD | 06 | 6 | EVID-02 | evidence | owner-review record: 8 routes, viewports, local screenshots, canon-caught-issues, assumed/proposal confirmation | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `hosts/operator/test/journey_catalog_test.exs` (the test-only move).
- [ ] A test-only canon fixture for the long-title regression on the vanilla host.
- [ ] The Journey detail route, listing and sidebar tests.
- [ ] The operator browser assertions for the Journey.
- [ ] Every new operator test file added to `bin/verify_operator_host`'s explicit list.

*No framework install is needed.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Owner visual review of the showcase | EVID-02 | Irreducible judgment and owner authority | Named routes and viewports from the UI-SPEC, local screenshots, adversarial pass, canon-caught-issues report, `assumed`/`proposal` confirmation |
| Confirming `assumed`/`proposal` canon entries | EVID-02 | ADR 0012 keeps agent-written entries proposal until a person confirms | Recorded in the canon entry status or an intent source |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
