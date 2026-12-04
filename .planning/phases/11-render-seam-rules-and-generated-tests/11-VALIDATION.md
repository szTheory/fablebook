---
phase: "11"
slug: "render-seam-rules-and-generated-tests"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-03"
updated: "2026-12-03"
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
| 11-01-01 | 01 | 1 | RENDER-01, REG-01 | T-11-01 | Compiled Scenario reaches the shared renderer through Canvas and detached use | Unit and host | `bin/lane core test test/fablebook/render_test.exs --warnings-as-errors` | Created in task | Pass — 19 core/floor render and Story tests; host integration passed (11-01-SUMMARY.md) |
| 11-01-02 | 01 | 1 | RENDER-01 | T-11-01, T-11-02 | Both authored forms render with typed evidence gaps and digest-sensitive authored content | Unit | `bin/lane core test test/fablebook/render_test.exs test/fablebook/story_test.exs --warnings-as-errors` | Created by 11-01-01 | Pass — 19 core and 19 floor tests (11-01-SUMMARY.md) |
| 11-01-03 | 01 | 1 | REG-01 | — | Direct Screen and separate Journey preserve authored states and visible gaps | Host integration | `cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/catalog_ui_test.exs test/catalog_reload_test.exs test/operator_host_test.exs --warnings-as-errors` | Existing | Pass — 10 Screen/Journey UI tests and 38 combined host tests (11-01-SUMMARY.md) |
| 11-02-01 | 02 | 2 | TEST-01, MANIFEST-01 | T-11-04 | Catalog preserves stable identity and scoped relative provenance | Unit | `bin/lane core test test/fablebook/catalog_test.exs --warnings-as-errors` | Existing | Pass — 30 core and 30 floor Catalog/Rules/Story tests (11-02-SUMMARY.md) |
| 11-02-02 | 02 | 2 | RULE-01, TEST-01 | T-11-05 | Rule evaluation distinguishes invalid declarations, missing authority and broken citations | Unit | `bin/lane core test test/fablebook/rules_test.exs --warnings-as-errors` | Created in task | Pass — 30 core and 30 floor Catalog/Rules/Story tests (11-02-SUMMARY.md) |
| 11-02-03 | 02 | 2 | RULE-01 | T-11-03 | Draft and scoped Waivers keep evidence failures non-passing | Unit | `bin/lane core test test/fablebook/rules_test.exs --warnings-as-errors` | Created by 11-02-02 | Pass — negative Waiver control and focused suites passed (11-02-SUMMARY.md) |
| 11-03-01 | 03 | 3 | TEST-01, RULE-01 | T-11-07 | Actual ExUnit registrations match compiled Scenario identity and negative controls | ExUnit discovery | `bin/lane core test test/fablebook/testing_test.exs --warnings-as-errors` | Created in task | Pass — plan self-check and final core/floor suites cover generated identity and failure cases (11-03-SUMMARY.md, 11-05-SUMMARY.md) |
| 11-03-02 | 03 | 3 | TEST-01, TEST-02, RULE-01 | T-11-06 | Independent fixture proves isolated mounting, raw mount outcomes and citation resolution | LiveView integration | `cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/scenario_fixture_test.exs --trace --warnings-as-errors` | Created in task | Pass — both pinned host selectors and fixture checks passed (11-03-SUMMARY.md) |
| 11-03-03 | 03 | 3 | TEST-01, TEST-02 | T-11-07 | Existing core and floor host steps include the new fixture | Workflow diff and lane binding | `git diff --check origin/main -- .github/workflows/ci.yml` plus the two-step count in the plan | Existing workflow | Pass — workflow selector/diff checks and both host lanes passed (11-03-SUMMARY.md) |
| 11-04-01 | 04 | 3 | MANIFEST-01 | T-11-08 | Projection emits stable bytes and relative provenance | Unit | `bin/lane core test test/fablebook/manifest_test.exs --warnings-as-errors` | Created in task | Pass — 9 core and 9 floor Manifest tests (11-04-SUMMARY.md) |
| 11-04-02 | 04 | 3 | MANIFEST-01, REG-01 | T-11-09 | Fixed operator Manifest drift detects stale, missing and mixed output | Unit and host CLI | `cd hosts/operator && env MIX_ENV=test mix fablebook.manifest --check` | Created in task | Pass — CLI checks passed in both lanes and repeated output stayed byte-stable (11-04-SUMMARY.md) |
| 11-05-01 | 05 | 4 | REG-01, MANIFEST-01, TEST-01, RENDER-01 | T-11-10 | Fixed Bundle keeps sanitized deterministic output and shares compiled identity and provenance | Host integration | `cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors` | Existing | Pass — 53 host Bundle tests on core and 53 on floor; full root lanes also passed on eac66e4 (11-05-SUMMARY.md) |
| 11-05-02 | 05 | 4 | REG-01 | — | Task checks both real inner Canvas states and records evidence on the served revision | Receipt check and browser observation | `test -s .planning/phases/11-render-seam-rules-and-generated-tests/11-INNER-CANVAS.md` | Created in task | Pass — both iframe states and assets verified; zero console errors (11-INNER-CANVAS.md) |

Each row names its primary focused check. Execute the additional checks and both pinned lane versions specified by the owning plan.

## Final Delivery Gate

| Task ID | Plan | Wave | Requirement | Threat Ref | Verification | Status |
|---------|------|------|-------------|------------|--------------|--------|
| 11-05-03 | 05 | 4 | REG-01 | T-11-11 | `bin/verify_operator_host_prod` followed by `env MIX_ENV=test bin/lane core mix ci` and `env MIX_ENV=test bin/lane floor test --warnings-as-errors --include prod_guard`. Shipping obtains green required hosted checks on the exact reviewed PR revision before merge. | Local pass on eac66e4 — 545 core tests and 555 floor tests; production verifier passed. Hosted checks remain a ship gate. |

The local portion of this gate passed on implementation commit `eac66e4` before the browser observation. No implementation files or dependencies changed afterward. Hosted checks remain pending until the reviewed PR is opened. The local `act` no-retry stop remains in force.

## Test Scaffolding

The owning test-first tasks create the new render, rules, generated-case, fixture and Manifest test files before implementing their assertions' subject. The browser task uses the existing tooling and creates the receipt checked by its automated command.

## Automated UI Verification

| Behavior | Requirement | Method | Result |
|----------|-------------|--------|--------|
| Dispatcher Screen's real Canvas iframe in both authored states | REG-01 | Playwright MCP opened the host route, inspected the iframe document and assets, selected “Twelve shipments reassigned,” and captured network and console results. | Pass — see 11-INNER-CANVAS.md. |

## Validation Sign-Off

- [x] All 14 tasks map to their plan, wave and an automated check.
- [x] All implementation tasks have focused automated verification and no watch-mode flags.
- [x] New test files have explicit creation steps in their owning test-first tasks.
- [x] The full lanes and production verifier run only at the final delivery gate.
- [x] Record executed results and observed timings in the owning evidence artifacts.

**Plan review:** passed independent plan check on 2026-12-03. Local test coverage and browser behavior are recorded; hosted CI receipts remain pending the reviewed PR.

## Validation Audit 2026-12-04

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
