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
- Full floor suite: 515 passed, 0 failures, 6 excluded. The floor compile and forced no-optional-dependencies compile both passed.
- Core and floor operator UI/reload suites: 15 passed in each lane. Core and floor bundle/operator-host suites: 33 passed in each lane. The production-boundary verifier passed in both lanes.
- Full core CI passed in a task-owned clean candidate copy: 505 passed, 10 excluded. The primary checkout's run encountered only its ignored local macOS .DS_Store in the tarball expected-file enumeration; the release contract correctly excludes that untracked file. The user file was preserved unchanged.
- The bounded local upstream canary passed 8 tests on implementation commit 2461f745ada71e40e1fc55a7800916810c4d21d2 against LiveView main efd5bd368d4b15d99c07784b7aeaf72604d95c0f and phx_new 1.8.17. The hosted workflow_dispatch on PR head 11e6f9606560e1f378170ff05b284eb0ec9f986f stopped at the setup-beam version-format check before the upstream tests ran: setup-beam returns a v prefix for Elixir and OTP- for Erlang. The helper now normalizes those exact prefixes; a new contract test passes both raw and setup-beam forms and rejects mismatches in core. The replacement exact-head hosted dispatch is pending.
- Root dependency locks still match main. The test-only LazyHTML dependency remains confined to the operator host and its host-specific locks, as approved in Plan 10-01.
- The first PR CI run on pre-fix head 11e6f9606560e1f378170ff05b284eb0ec9f986f passed core, floor, dialyzer, security, and the required gate: https://github.com/szTheory/fablebook/actions/runs/46888048674. A new PR CI run is required after the canary helper fix.
- The independent code review was clean across 32 files before the follow-up. The follow-up only normalizes the documented setup-beam version prefixes and adds a core/floor-safe contract regression; the focused contract suite passes in both lanes. The Plan 10-04 browser review remains current because this fix did not change navigation or presentation; its screenshot capture limitation is preserved in that receipt.

## Remaining Delivery Gates

Commit the reviewed candidate, run the bounded upstream LiveView canary on that exact head, push the phase branch, and obtain green exact-head hosted PR CI. Preserve the local act no-retry stop. After merge, record immutable delivery receipts and close the selected milestone without changing the guard, security, release, or deployment boundaries.

## Scope and Safety

No production package pins, root locks, guard work, release, deployment, or wider milestone scope changed. The open guard aggregate, blocked Walking Skeleton, unauthorized guard implementation, denied and unconsumed R9, Pending SEC-01 and SEC-04, existing floor advisories, and local act stop remain unchanged.
