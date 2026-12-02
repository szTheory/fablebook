---
phase: 10-story-model-and-catalog
plan: "05"
subsystem: telemetry-errors-and-integrated-verification
tags: [elixir, telemetry, catalog, compatibility, liveview]
requires:
  - phase: 10-01
    provides: connected Book reload and the documented LiveView test client
  - phase: 10-02
    provides: typed Story errors and deterministic Catalog diagnostics
  - phase: 10-03
    provides: ComponentInfo reflection and compatibility contract
  - phase: 10-04
    provides: connected Catalog UI and browser review
provides:
  - Catalog lifecycle events with a closed metadata allowlist
  - Safe typed failures contained inside the telemetry span callback
  - Integrated core/floor Catalog, reload, bundle, and production-boundary evidence
affects: []
requirements-completed: []
status: in-progress
---

# Phase 10 Plan 05 — Telemetry and Integrated Verification

Catalog loads now publish the documented start/stop lifecycle through the public application boundary. Runtime reader failures are converted to closed typed errors before they can reach telemetry observers. The connected Book and fixed bundle use the instrumented load path, and the domain model documents the shipped event subset and a usable metrics recipe.

## Verification

- Core focused telemetry, error, and 5,000-Scenario performance tests: 13 passed. Median build times were 145 μs for 500 Scenarios and 1,436 μs for 5,000, a 9.9× ratio.
- Floor focused telemetry, error, and performance tests: 13 passed. Median build times were 170 μs and 1,682 μs, a 9.89× ratio.
- Full floor suite before the canary regression move: 515 passed, 0 failures, 6 excluded. The floor compile and forced no-optional-dependencies compile both passed. After the move, the full pinned floor suite passed 516 tests with 0 failures and 7 core-only tests excluded.
- Core and floor operator UI/reload suites: 15 passed in each lane. Core and floor bundle/operator-host suites: 33 passed in each lane. The production-boundary verifier passed in both lanes.
- After the canary regression was moved out of the guarded contract directory, full core CI passed in a task-owned clean candidate copy: 506 passed, 10 excluded (ExUnit 497.2 seconds). The full floor run passed 516 tests with 0 failures and 7 excluded (ExUnit 513.2 seconds). The primary checkout's earlier run encountered its ignored local macOS `.DS_Store` in the tarball expected-file enumeration; the release contract excludes that untracked file. The user file remains unchanged.
- The bounded local upstream canary passed 8 tests on implementation commit 2461f745ada71e40e1fc55a7800916810c4d21d2 against LiveView main `efd5bd368d4b15d99c07784b7aeaf72604d95c0f` and phx_new 1.8.17. The first hosted `workflow_dispatch` on PR head `11e6f9606560e1f378170ff05b284eb0ec9f986f` stopped at setup-beam's version format before upstream tests; setup-beam returns `v` for Elixir and `OTP-` for Erlang. The helper normalizes those prefixes, and the exact-head hosted dispatch on `db3f12995f4e85912ec15f8372f6e139420f24bb` passed all 8 upstream tests in [run 46890742493](https://github.com/szTheory/fablebook/actions/runs/46890742493). The repository lockfiles stayed unchanged.
- Root dependency locks still match main. The test-only LazyHTML dependency remains confined to the operator host and its host-specific locks, as approved in Plan 10-01.
- The PR CI run on pre-fix head `11e6f9606560e1f378170ff05b284eb0ec9f986f` passed core, floor, dialyzer, security, and the required gate: [run 46888048674](https://github.com/szTheory/fablebook/actions/runs/46888048674). PR CI on `db3f12995f4e85912ec15f8372f6e139420f24bb` failed in core and floor because the new regression had been placed under `test/contract/` in the same change set as the workflow it guards. The focused contract-rule suite passes all 13 tests; the final source tree restores that contract file and puts the regression in core-only `test/fablebook/canary_toolchain_test.exs`. The empty-description compile diagnostic in the job annotations is an expected negative case in the passing reload suite, not a separate suite failure. Exact-head PR CI and the full workflow-dispatch canary both passed on candidate `7a0717207382788ae9b274c21967c3d640f4ba1b`: [PR CI run 46954260370](https://github.com/szTheory/fablebook/actions/runs/46954260370) and [dispatch run 46954325117](https://github.com/szTheory/fablebook/actions/runs/46954325117). The canary passed 8 tests against LiveView `efd5bd368d4b15d99c07784b7aeaf72604d95c0f`, left tracked repository lockfiles unchanged, and removed its temporary files.
- The focused five-file source review is clean; the earlier clean 32-file review is preserved in `10-REVIEW-BASELINE.md`. The final heading and typography changes alter presentation semantics, so the older browser observations are not current for them. A repeat capture attempt is recorded in `10-BROWSER-REVIEW.md`; no new screenshots or keyboard observations were obtained.

## Remaining Delivery Gates

The final UI/accessibility correction is committed as `a636b7f6044d3ae5166a5b04037dec76f5736a98`, based on live main `4c4222648c8eb3e74ce35111cefcd205d00445d5`. The UI audit scores 21/24: heading order and typography are fixed, and the Ink select boundary is retained for its tested 3:1 contrast; current screenshots remain unavailable. The security auditor closed 13/14 unique threats. T-10-13 remains open at medium severity because the final UI edits lack current browser/keyboard evidence; it is below the configured high blocking threshold, with no risk acceptance implied.

The Nyquist audit added exact TEL-03 diagnostic snapshots in `test/fablebook/story_test.exs` and `hosts/operator/test/catalog_reload_test.exs`. The focused Story suite passed 11 tests and the reload suite passed 7 tests after the assertion was made independent of its display label. The test-only review is clean; neither change touches implementation code. These test additions are after candidate `7a0717207382788ae9b274c21967c3d640f4ba1b`, so final-head hosted PR CI and upstream dispatch must be rerun after the planning updates are pushed.

Fresh final-source verification passed before the exact TEL-03 assertions were added: core `mix ci` ran 506 tests with 10 excluded; floor ran 516 tests with 7 excluded; all 48 operator bundle/UI/reload/host tests passed in both lanes; and `bin/verify_operator_host_prod` passed in core and floor. The follow-up assertions pass locally: 11 Story tests and 7 operator reload tests. Exact-head PR CI [46965910099](https://github.com/szTheory/fablebook/actions/runs/46965910099) and workflow dispatch [46965952568](https://github.com/szTheory/fablebook/actions/runs/46965952568) passed on `d7651e5`. Dispatch canary passed 8 tests against LiveView `efd5bd368d4b15d99c07784b7aeaf72604d95c0f`, left tracked locks unchanged, and removed its temporary files. The handoff update committed after those runs requires another exact-head CI and dispatch before merge. Preserve the local `act` no-retry stop. Do not merge or close the phase unless its manual browser requirement is resolved; then carry immutable delivery receipts and close the selected milestone without changing the guard, security, release, or deployment boundaries.

## Scope and Safety

No production package pins, root locks, guard work, release, deployment, or wider milestone scope changed. The open guard aggregate, blocked Walking Skeleton, unauthorized guard implementation, denied and unconsumed R9, Pending SEC-01 and SEC-04, existing floor advisories, and local act stop remain unchanged.
