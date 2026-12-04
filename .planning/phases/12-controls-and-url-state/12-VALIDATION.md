---
phase: "12"
slug: "controls-and-url-state"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-04"
---

# Phase 12 — Validation Strategy

> Draft contract for implementation feedback and final phase evidence. Exact task IDs and focused selectors are assigned below; Nyquist sign-off remains pending until execution and a validation audit.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit, StreamData properties, Phoenix LiveViewTest, and Muex mutation testing |
| **Config file** | `mix.exs`, `test/test_helper.exs`, `test/mutation_floor.exs` |
| **Quick run command** | Focused `mix test` selectors for the changed Cast, URLState, LiveView, and contract-boundary tests; exact selectors are assigned in the plans |
| **Full suite command** | `mix ci` plus the required hosted core and floor CI lanes |
| **Estimated runtime** | Focused selectors target under 30 seconds; full CI is roughly 10–14 minutes based on `.planning/CI-PERFORMANCE.md` |

## Sampling Rate

- **After every task commit:** Run the plan's focused ExUnit selector for the changed boundary; run required format, compile, lint, security, and mutation checks when their owning task changes those artifacts.
- **After every plan wave:** Run the plan's complete local validation command and review the exact diff for contract-test separation.
- **Before `$gsd-verify-work`:** Required CI must be green for the exact reviewed PR head; local results do not replace hosted receipts.
- **Max feedback latency:** 30 seconds for focused tests; full CI is an explicit end-of-wave and delivery check.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Exact focused selector/command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|------------------------------|-------------|--------|
| 12-01-T1 | 12-01 | 1 | CTRL-01, CTRL-03 | T-12-01 | A declared binary control name is resolved against compiled metadata; only accepted string values reach URL and Canvas. | unit + connected LiveView tracer | `cd hosts/operator && env MIX_ENV=test mix test test/controls_tracer_test.exs` | No — new host test | ⬜ pending |
| 12-01-T2 | 12-01 | 1 | CTRL-01 | T-12-01, T-12-02 | All declared types enforce UTF-8 byte limits and typed errors; invalid drafts remain separate from accepted Canvas/URL state. | unit/property + LiveView | `MIX_ENV=test mix test test/fablebook/controls/cast_test.exs` | No — new unit test | ⬜ pending |
| 12-01-T2 | 12-01 | 1 | CTRL-01 | T-12-01, T-12-02 | The selected compiled Scenario alone receives accessible controls; empty and invalid states retain the approved Canvas behavior. | connected LiveView + responsive contract | `cd hosts/operator && env MIX_ENV=test mix test test/controls_control_test.exs` | No — new host test | ⬜ pending |
| 12-02-T1 | 12-02 | 2 | CTRL-03, SEC-01 | T-12-03, T-12-04 | Fixed URL keys remain canonical; malformed, duplicate, invalid UTF-8, partial, non-finite, and over-limit `o` values are typed and atomic. | unit/property | `MIX_ENV=test mix test test/fablebook/url_state_test.exs` | No — new unit test | ⬜ pending |
| 12-02-T2 | 12-02 | 2 | CTRL-03, SEC-01 | T-12-03, T-12-04, T-12-05 | Real `handle_params/3` keeps the base Scenario on invalid URL state, escapes hostile text, and restores exact valid state through history. | connected LiveView + history | `cd hosts/operator && env MIX_ENV=test mix test test/controls_url_test.exs` | No — new host test | ⬜ pending |
| 12-03-T1 | 12-03 | 3 | CTRL-06 | T-12-06 | The fixed serializer emits only accepted typed values or compiled presets and safely escapes source literals. | unit | `MIX_ENV=test mix test test/fablebook/controls/draft_scenario_test.exs` | No — new unit test | ⬜ pending |
| 12-03-T2 | 12-03 | 3 | CTRL-06, SEC-01 | T-12-06, T-12-07 | Invalid draft text is excluded and disables copying; clipboard success/failure uses the approved accessible feedback. | connected LiveView + clipboard hook contract | `cd hosts/operator && env MIX_ENV=test mix test test/controls_copy_test.exs` | No — new host test | ⬜ pending |
| 12-03-T3 | 12-03 | 3 | CTRL-06 | T-12-07 | The entire generated source remains selectable within its labelled code block without truncation or page widening. | LiveView markup + style contract | `cd hosts/operator && env MIX_ENV=test mix test test/controls_copy_test.exs` | No — new host test | ⬜ pending |
| 12-04-T1 | 12-04 | 4 | SEC-01 | T-12-08 | Warmed real callback/control paths preserve atom count; XSS stays escaped; Credo-ban removal negative controls fail. | StreamData property + new contract | `MIX_ENV=test mix test test/fablebook/controls/security_boundary_test.exs test/contract/controls_security_test.exs` | No — new property and contract tests | ⬜ pending |
| 12-04-T1 | 12-04 | 4 | SEC-01 | T-12-08 | Connected host URL/control payloads cannot crash or create atoms and never render XSS as markup. | connected LiveView security | `cd hosts/operator && env MIX_ENV=test mix test test/controls_security_test.exs` | No — new host test | ⬜ pending |
| 12-04-T2 | 12-04 | 4 | SEC-01 | T-12-09, T-12-SC | Each module has an independent 80% floor; Muex runs only weekly, by dispatch, or on release-please and fails the release gate below floor. | mutation testing + CI lane | `MIX_ENV=test mix run test/mutation_floor.exs` | No — new floor runner | ⬜ pending |

## SEC-01 Evidence and Mutation Floors

SEC-01 remains Pending until the planned boundary properties, new-only Credo contract, mutation proofs, and required CI evidence are verified. SEC-04 remains Pending and outside this phase.

| Module | Source selector | Initial floor | Scheduled invocation | Failure consequence |
|--------|-----------------|---------------|-----------------------|---------------------|
| `Fablebook.Controls.Cast` | `lib/fablebook/controls/cast.ex` | 80% minimum; may only increase | Weekly schedule, workflow dispatch, and release-please PR through `MIX_ENV=test mix run test/mutation_floor.exs` | Floor breach fails release-please nightly gate; ordinary PR jobs do not run Muex. |
| `Fablebook.URLState` | `lib/fablebook/url_state.ex` | 80% minimum; may only increase | Weekly schedule, workflow dispatch, and release-please PR through `MIX_ENV=test mix run test/mutation_floor.exs` | Floor breach fails release-please nightly gate; ordinary PR jobs do not run Muex. |

## Wave 0 Requirements

- [ ] Add the planned focused tests for Cast, URLState, the real `BookLive.handle_params/3` path, control events, safe copy, and SEC-01 negative controls.
- [ ] Keep `test/contract/**` changes separate from implementation changes in accordance with ADR 0021.
- [ ] Add independent Cast and URLState Muex floors at 80% or higher; future changes may only increase them.
- [ ] Preserve weekly/dispatch/release-only Muex execution and the ordinary-PR no-Muex boundary.

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None currently identified | — | Phase requirements are intended to have automated evidence; visual UAT supplements but does not replace the security and URL tests | Validate the approved Inspector controls, inline errors, clipboard feedback, and history behavior during phase UAT |

## Validation Sign-Off

- [ ] All tasks have an automated verification command or a documented Wave 0 dependency
- [ ] Sampling continuity: no 3 consecutive tasks without automated verification
- [ ] Wave 0 covers all missing test references
- [ ] No watch-mode flags
- [ ] Focused feedback latency is at most 30 seconds
- [ ] `nyquist_compliant: true` set after validation audit

**Approval:** pending
