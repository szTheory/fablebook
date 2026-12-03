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
| **Quick run command** | `bin/lane core test test/fablebook/render_test.exs --warnings-as-errors` (created by the render plan) |
| **Full suite commands** | See the final delivery gate below. |
| **Estimated runtime** | ~900 seconds for both full root lanes run serially, plus the host production verifier. Hosted core and floor jobs run concurrently. |

## Sampling Rate

- **After every implementation task:** Run its focused check for the changed boundary, targeting 30 seconds or less with a warm build. Record actual timing when setup or compilation makes a run slower.
- **After every plan wave:** Run the relevant focused core and host integration checks.
- **After implementation and focused verification:** Run the final gate in 11-05-03, then obtain the required hosted receipts through shipping.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 11-01-01 | 01 | 1 | RENDER-01, REG-01 | T-11-01 | Compiled Scenario reaches the shared renderer through Canvas and detached use | Unit and host | `bin/lane core test test/fablebook/render_test.exs --warnings-as-errors` | Created in task | Pending |
| 11-01-02 | 01 | 1 | RENDER-01 | T-11-01, T-11-02 | Both authored forms render with typed evidence gaps and digest-sensitive authored content | Unit | `bin/lane core test test/fablebook/render_test.exs test/fablebook/story_test.exs --warnings-as-errors` | Created by 11-01-01 | Pending |
| 11-01-03 | 01 | 1 | REG-01 | — | Direct Screen and separate Journey preserve authored states and visible gaps | Host integration | `cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/catalog_ui_test.exs test/catalog_reload_test.exs test/operator_host_test.exs --warnings-as-errors` | Existing | Pending |
| 11-02-01 | 02 | 2 | TEST-01, MANIFEST-01 | T-11-04 | Catalog preserves stable identity and scoped relative provenance | Unit | `bin/lane core test test/fablebook/catalog_test.exs --warnings-as-errors` | Existing | Pending |
| 11-02-02 | 02 | 2 | RULE-01, TEST-01 | T-11-05 | Rule evaluation distinguishes invalid declarations, missing authority and broken citations | Unit | `bin/lane core test test/fablebook/rules_test.exs --warnings-as-errors` | Created in task | Pending |
| 11-02-03 | 02 | 2 | RULE-01 | T-11-03 | Draft and scoped Waivers keep evidence failures non-passing | Unit | `bin/lane core test test/fablebook/rules_test.exs --warnings-as-errors` | Created by 11-02-02 | Pending |
| 11-03-01 | 03 | 3 | TEST-01, RULE-01 | T-11-07 | Actual ExUnit registrations match compiled Scenario identity and negative controls | ExUnit discovery | `bin/lane core test test/fablebook/testing_test.exs --warnings-as-errors` | Created in task | Pending |
| 11-03-02 | 03 | 3 | TEST-01, TEST-02, RULE-01 | T-11-06 | Independent fixture proves isolated mounting, raw mount outcomes and citation resolution | LiveView integration | `cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/scenario_fixture_test.exs --trace --warnings-as-errors` | Created in task | Pending |
| 11-03-03 | 03 | 3 | TEST-01, TEST-02 | T-11-07 | Existing core and floor host steps include the new fixture | Workflow diff and lane binding | `git diff --check origin/main -- .github/workflows/ci.yml` plus the two-step count in the plan | Existing workflow | Pending |
| 11-04-01 | 04 | 3 | MANIFEST-01 | T-11-08 | Projection emits stable bytes and relative provenance | Unit | `bin/lane core test test/fablebook/manifest_test.exs --warnings-as-errors` | Created in task | Pending |
| 11-04-02 | 04 | 3 | MANIFEST-01, REG-01 | T-11-09 | Fixed operator Manifest drift detects stale, missing and mixed output | Unit and host CLI | `cd hosts/operator && env MIX_ENV=test mix fablebook.manifest --check` | Created in task | Pending |
| 11-05-01 | 05 | 4 | REG-01, MANIFEST-01, TEST-01, RENDER-01 | T-11-10 | Fixed Bundle keeps sanitized deterministic output and shares compiled identity and provenance | Host integration | `cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors` | Existing | Pending |
| 11-05-02 | 05 | 4 | REG-01 | — | Task checks both real inner Canvas states and records evidence on the served revision | Receipt check and browser observation | `test -s .planning/phases/11-render-seam-rules-and-generated-tests/11-INNER-CANVAS.md` | Created in task | Pending |

Each row names its primary focused check. Execute the additional checks and both pinned lane versions specified by the owning plan.

## Final Delivery Gate

| Task ID | Plan | Wave | Requirement | Threat Ref | Verification | Status |
|---------|------|------|-------------|------------|--------------|--------|
| 11-05-03 | 05 | 4 | REG-01 | T-11-11 | `bin/verify_operator_host_prod` followed by `env MIX_ENV=test bin/lane core mix ci` and `env MIX_ENV=test bin/lane floor test --warnings-as-errors --include prod_guard`. Shipping obtains green required hosted checks on the exact reviewed PR revision before merge. | Pending |

Run this gate after all implementation, focused tests and the inner Canvas observation. The full root lanes are expected to take roughly 900 seconds serially and run in the background. The local `act` no-retry stop remains in force.

## Test Scaffolding

The owning test-first tasks create the new render, rules, generated-case, fixture and Manifest test files before implementing their assertions' subject. The browser task uses the existing tooling and creates the receipt checked by its automated command.

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Focused browser pass of the Dispatcher Screen's real Canvas inner surface | REG-01 | The phase needs evidence from the actual host route, iframe, CSS and JavaScript pipeline; isolated rendering and server tests do not establish that boundary. | Run the existing development host in the background; open the direct Dispatcher Screen URL; select both authored Scenarios; confirm the inner Canvas renders with the host layout and no browser errors. Record the URL, selected Scenario IDs and observed gaps. Do not accept a visual baseline or claim Bundle browser evidence. |

## Validation Sign-Off

- [x] All 14 tasks map to their plan, wave and an automated check.
- [x] All implementation tasks have focused automated verification and no watch-mode flags.
- [x] New test files have explicit creation steps in their owning test-first tasks.
- [x] The full lanes and production verifier run only at the final delivery gate.
- [ ] Record executed results and observed timings in the owning evidence artifacts.

**Plan review:** passed independent plan check on 2026-12-03; execution and test results remain pending.
