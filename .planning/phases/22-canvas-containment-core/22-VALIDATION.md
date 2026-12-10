---
phase: "22"
slug: "canvas-containment-core"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-09"
---

# Phase 22 — Validation Strategy

Source: the Validation Architecture section of [22-RESEARCH.md](22-RESEARCH.md). Browser-level isolation and rendered-iframe fidelity are `not-run`; nothing here claims them.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit, StreamData ~> 1.4, Phoenix.LiveViewTest, Phoenix.ConnTest |
| **Config file** | root `mix.exs`, `hosts/vanilla/mix.exs`, `hosts/operator` |
| **Quick run command** | `mix test test/fablebook/canvas_test.exs test/contract/canvas_containment_pins_test.exs` |
| **Vanilla run command** | `cd hosts/vanilla && MIX_ENV=test mix test` (also run by `bin/verify_vanilla_host`) |
| **Full suite command** | `mix ci --partitions 4` locally per lane; hosted exact-head CI is the receipt |

## Sampling Rate

- **After every task commit:** the quick run command, scoped to touched files
- **After every plan wave:** the vanilla run command plus `mix test` on touched root files
- **Before `/gsd-verify-work`:** pre-push cheap checks (format, compile, credo --strict, xref), then hosted CI green on the exact head

## Per-Task Verification Map

| Requirement | Behavior | Test Type | Automated Command | Status |
|-------------|----------|-----------|-------------------|--------|
| CTAIN-01 | Macro emits canvas routes; vanilla serves a Scenario; operator unchanged | routes test + vanilla live/2 | `mix test test/fablebook/router_canvas_test.exs`; vanilla run | ⬜ pending |
| CTAIN-02 | raise, throw, exit, timeout, heap give typed errors; controls render; component crash kills only its canvas | unit + vanilla live/2 | quick; vanilla run | ⬜ pending |
| CTAIN-02 | Caps pinned (2000 ms, 8_000_000 words) | contract (new file, own PR before lib) | `mix test test/contract/canvas_containment_pins_test.exs` | ⬜ pending |
| CTAIN-03 | forged, expired, tampered token rejected; absent accepted; event log string-only, 4096 B, scoped; no atoms (property) | unit + property + vanilla | quick; vanilla run | ⬜ pending |
| CTAIN-04 | unknown event logs "Event recorded"; patch logs "Would navigate to /x"; `layout: false` | vanilla live/2 | vanilla run | ⬜ pending |
| CTAIN-06 | `sandbox` absent as a claim; ADR 0003 amended | grep | `rg -n "sandbox" FABLEBOOK-SEED.md .planning/PROJECT.md .planning/references/PRODUCT-REQUIREMENTS.md docs/research/QUALITY-PERF-SRE.md` | ⬜ pending |
| CTAIN-07 | `ci.yml` <= 250 lines, no new job | existing contract | `mix test test/contract/ci_shape_test.exs` | ⬜ pending |

## Wave 0 Requirements

- [ ] `test/contract/canvas_containment_pins_test.exs`
- [ ] `test/fablebook/canvas_test.exs`, `test/fablebook/router_canvas_test.exs`
- [ ] `hosts/vanilla/test/support/adversarial/` fixtures and `config/test.exs` `dev_routes: true`

## Manual-Only Verifications

| Behavior | Why manual | Instructions |
|----------|-----------|--------------|
| Rendered-iframe fidelity, DOM isolation, navigate/href interception | No browser lane (ci.yml has 3 lines headroom) | Recorded `not-run`; never `pass` |

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
- [ ] `nyquist_compliant: true` set after validate-phase

**Approval:** pending
