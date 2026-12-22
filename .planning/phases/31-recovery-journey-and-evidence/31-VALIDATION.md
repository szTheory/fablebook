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
- **Red window:** the `e2e` leg is red from plan 31-02's childless sidebar switch through plan 31-04's browser repoint. Record it as red, never as `pass`, and do not merge the phase PR while it is red.
- **Before `/gsd-verify-work`:** `mix ci`, `bin/verify_operator_host`, `bin/verify_vanilla_host`, `bin/verify_e2e` and a hosted exact-head `e2e` run.
- **Max feedback latency:** ~120 seconds for the focused set.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| TBD | 01 | 1 | RECOVERY-01 | unit/structural | canon entry resolves five story-qualified steps; a missing Scenario fails the build | ❌ W0 | ⬜ pending |
| TBD | 01 | 1 | RECOVERY-01 | unit | `Entry.key_lines` carries the line for a typed journey error | ❌ W0 | ⬜ pending |
| TBD | 01 | 1 | RECOVERY-02 | structural | `journey_action_test.exs` matches every declared action to a rendered accessible name, with a negative control | ❌ W0 | ⬜ pending |
| TBD | 02 | 2 | RECOVERY-03 | structural (behavior-neutral move) | `hosts/operator/test/journey_catalog_test.exs` with unchanged Story-route expectations, dispatched in `bin/verify_operator_host` | ❌ W0 | ⬜ pending |
| TBD | 02 | 2 | RECOVERY-02/03 | structural | detail route, listing, sidebar split, five steps with the id and `tabindex="-1"` on each `h3` | ❌ W0 | ⬜ pending |
| TBD | 02 | 2 | RECOVERY-03 | structural | no two Journey steps render identically; zero gaps | ❌ W0 | ⬜ pending |
| TBD | 02 | 2 | RECOVERY-03 | structural | Book title `Logistify` in the catalog and regenerated manifest | ❌ W0 | ⬜ pending |
| TBD | 02 | 2 | RECOVERY-03 | structural | `.scenario-link` assertions retired or re-based onto `.journey-link[aria-current="page"]` with a canon equivalent | ❌ W0 | ⬜ pending |
| TBD | 03 | 3 | RECOVERY-03 | structural | vanilla long-title canon resolves two steps; both routers declare the detail route | ❌ W0 | ⬜ pending |
| TBD | 04 | 4 | RECOVERY-03 | structural | `journey_previews` removed everywhere; Story route renders `Available states`; vanilla browser tests repointed and `e2e` green again | ❌ W0 | ⬜ pending |
| TBD | 05 | 5 | EVID-01 | e2e | `bin/verify_e2e` proves catalog, board, driver and Journey with geometry, fonts, zero errors, 320 px | ❌ W0 | ⬜ pending |
| TBD | 05 | 5 | EVID-02 | evidence | owner-review record: 8 routes, viewports, local screenshots, canon-caught-issues, assumed/proposal confirmation | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Every Wave 0 artifact is created by a named plan task; there is no separate pre-plan scaffolding wave.

- [ ] `hosts/operator/test/journey_catalog_test.exs` — the behavior-neutral move (31-02 task 1), then the detail, listing and sidebar tests (31-02 tasks 2-3).
- [ ] `hosts/operator/test/journey_action_test.exs` — the action-to-screen check (31-01 task 2).
- [ ] Root resolver cases in `test/fablebook/catalog_test.exs` (31-01 task 3).
- [ ] A test-only canon fixture for the long-title regression on the vanilla host (31-03 task 1).
- [ ] The Journey detail route, listing and sidebar tests (31-02 tasks 2-3).
- [ ] The operator browser assertions for the Journey (31-05 task 1).
- [ ] Every new operator test file added to `bin/verify_operator_host`'s explicit list (31-02 task 1, 31-01 task 2).

*No framework install is needed.*

**Flag reconciliation:** `wave_0_complete` and `nyquist_compliant` stay `false` until execution. Both are sign-off assertions, not plan intent: the files above do not exist yet, and the flags flip when their creating tasks land and the sampling-continuity checks pass. The Wave 0 gap is closed by construction because every item names its creating task, so it is not an unknown.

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
- [ ] `nyquist_compliant: true` set in frontmatter (at execution sign-off, with the reason above recorded)
- [ ] `e2e` red window recorded, never `pass`

**Approval:** pending
