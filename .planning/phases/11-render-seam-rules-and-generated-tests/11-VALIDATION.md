---
phase: "11"
slug: "render-seam-rules-and-generated-tests"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-03"
---

# Phase 11 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit with Phoenix.LiveViewTest / Phoenix.ConnTest |
| **Config file** | `mix.exs` aliases; `hosts/operator/test/test_helper.exs` |
| **Quick run command** | `mix test test/fablebook/render_test.exs` (created by the render plan) |
| **Full suite command** | `env MIX_ENV=test bin/lane core mix ci`; `env MIX_ENV=test bin/lane floor test --warnings-as-errors --include prod_guard` |
| **Estimated runtime** | ~900 seconds for both full lanes run serially; hosted core and floor jobs run concurrently |

## Sampling Rate

- **After every task commit:** Run the focused ExUnit module for the changed boundary.
- **After every plan wave:** Run the relevant core/host integration checks; run both full lanes at the phase delivery gate.
- **Before `$gsd-verify-work`:** Both supported lanes and the focused inner Canvas check must be green.
- **Max feedback latency:** 600 seconds for focused checks; full two-lane feedback is approximately 900 seconds serially.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 11-01-01 | 01 | 1 | RENDER-01 | T-11-01 | Only compiled data/functions render; unsupported subjects stay typed non-passing outcomes | unit/property | `mix test test/fablebook/render_test.exs` | ❌ W0 | ⬜ pending |
| 11-02-01 | 02 | 2 | TEST-01 | — | Generated cases enumerate resolved compiled Scenarios; no request-derived module or atom lookup | unit/integration | `mix test test/fablebook/testing_test.exs` | ❌ W0 | ⬜ pending |
| 11-02-02 | 02 | 2 | TEST-02 | T-11-01 | Isolated mount exercises a fixed independent endpoint/component fixture | LiveView integration | `cd hosts/operator && mix test test/scenario_fixture_test.exs` | ❌ W0 | ⬜ pending |
| 11-03-01 | 03 | 2 | RULE-01 | T-11-02 | Waivers match exact rule and target; missing evidence, crashes and unsupported render remain non-passing | unit/property | `mix test test/fablebook/rules_test.exs` | ❌ W0 | ⬜ pending |
| 11-04-01 | 04 | 3 | MANIFEST-01 | T-11-03 | Manifest emits relative paths and stable metadata only; no timestamps or absolute paths | unit/property | `mix test test/fablebook/manifest_test.exs` | ❌ W0 | ⬜ pending |
| 11-05-01 | 05 | 4 | REG-01 | T-11-04 | Canvas/Story remain development/test only; fixed Bundle stays sanitized and deterministic | host integration | `cd hosts/operator && mix test test/catalog_ui_test.exs test/bundle_test.exs` | ✅ | ⬜ pending |

*Plan/wave assignments are provisional inputs to the planner. Keep the final rows synchronized with accepted PLAN.md tasks; do not add tests only for this table.*

## Wave 0 Requirements

- [ ] `test/fablebook/render_test.exs` — arity-0/arity-1 detached rendering, typed unsupported results, and normalization allowlist.
- [ ] `test/fablebook/testing_test.exs` — per-Scenario generated-test enumeration and earliest failure boundaries.
- [ ] `hosts/operator/test/scenario_fixture_test.exs` — independent component/endpoint fixture, citation source and isolated mount.
- [ ] `test/fablebook/rules_test.exs` — strict/Draft/Waiver scope, reasons/counts, zero-Waiver valid fixture and non-passing evidence gaps.
- [ ] `test/fablebook/manifest_test.exs` — canonical shapes, permuted input byte equality and stale-output rejection.
- [ ] Bind the existing browser tooling to the real Canvas inner surface without adding a browser dependency or a visual baseline.

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Focused browser pass of the Dispatcher Screen's real Canvas inner surface | REG-01 | The phase needs evidence from the actual host route, iframe, CSS and JavaScript pipeline; isolated rendering and server tests do not establish that boundary. | Run the existing development host in the background; open the direct Dispatcher Screen URL; select both authored Scenarios; confirm the inner Canvas renders with the host layout and no browser errors. Record the URL, selected Scenario IDs and observed gaps. Do not accept a visual baseline or claim Bundle browser evidence. |

## Validation Sign-Off

- [ ] All tasks have automated verification or an explicit Wave 0 dependency.
- [ ] Sampling continuity: no 3 consecutive tasks without automated verification.
- [ ] Wave 0 covers each missing test path before its owning plan's implementation.
- [ ] No watch-mode flags.
- [ ] Feedback latency remains bounded for focused checks; full core/floor suites run at the phase gate.
- [ ] `nyquist_compliant: true` set after validating the final PLAN.md coverage.

**Approval:** pending plan validation
