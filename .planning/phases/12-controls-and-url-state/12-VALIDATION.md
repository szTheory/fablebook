---
phase: "12"
slug: "controls-and-url-state"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-04"
---

# Phase 12 — Validation Strategy

> Draft contract for implementation feedback and final phase evidence. Plan-specific rows and exact focused selectors are completed after the plan assigns tasks.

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

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| Assigned during planning | TBD | TBD | CTRL-01 | Assigned in plan | Typed controls accept only compiled declarations and return closed errors | property + LiveView | Focused `mix test` selector from plan | No | ⬜ pending |
| Assigned during planning | TBD | TBD | CTRL-03 | Assigned in plan | URL state is bounded, validated atomically, and restored through real `handle_params/3` | property + LiveView | Focused `mix test` selector from plan | No | ⬜ pending |
| Assigned during planning | TBD | TBD | CTRL-06 | Assigned in plan | Draft source uses only typed or compiled values and is copied without file writes | unit + LiveView | Focused `mix test` selector from plan | No | ⬜ pending |
| Assigned during planning | TBD | TBD | SEC-01 | Assigned in plan | Hostile URL/control input cannot create atoms, evaluate code, or bypass HEEx escaping | property + mutation-proven contract | Focused `mix test` selector from plan; required security and Muex jobs | No | ⬜ pending |

## Wave 0 Requirements

- [ ] Add or extend focused tests for Cast, URLState, the real `BookLive.handle_params/3` path, and control events as assigned by the plans.
- [ ] Keep `test/contract/**` changes separate from implementation changes in accordance with ADR 0021.
- [ ] Preserve the required Muex floors for Cast and URLState; mutation floor changes may only increase.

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
