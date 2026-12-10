---
phase: 18-deterministic-redaction-and-catalog-tests
plan: 02
subsystem: testing
tags: [catalog, reductions, deterministic-proxy, adr-0015]
requires: [18-01]
provides:
  - Fablebook.Test.Work.assert_work_scaling/3
  - Wall-clock-free CatalogPerformanceTest (ratio gate, ceiling, Code-call trace, controls)
affects: [18-05]
tech-stack:
  added: []
  patterns: [median-of-5 reductions ratio with quadratic/linear controls]
key-files:
  modified: [test/support/work.ex, test/fablebook/catalog_performance_test.exs]
key-decisions:
  - "Ceiling 3_000_000 reductions for the 5,000 Scenario build (5.94x the measured worst 504,675)"
requirements-completed: [SUITE-02]
status: complete
commits: 2
plan_head_before: dbab3e7
plan_head_after: 5cdceef
actuals:
  tokens: 9000
  tasks: 3
  commits: 2
---

# Phase 18 Plan 02: Catalog performance as counted work Summary

`Fablebook.CatalogPerformanceTest` no longer reads a clock: build scaling is the median-of-5 reductions ratio (bound 15), the 5,000 Scenario build has a 3,000,000 reduction ceiling, and the zero-Code-call trace remains with its positive control and no fixed deadlines.

## Commits
- 5c9e276: Work.assert_work_scaling/3 plus ratio gate and quadratic/linear controls (Task 1).
- 5cdceef: single module-level fixture, ceiling test with controls, trace deadlines removed, old timing test removed (Task 2).

## Calibration (reductions, 5,000 Scenario build, warm)
Core lane (OTP 29): 487,034 / 504,675 / 485,376 / 487,075 / 485,368 / 487,079. Floor lane (OTP 27): 499,072 / 499,695 / 499,171 / 499,083 / 499,239 / 483,750. Worst 504,675; ceiling 3,000,000 = 5.94x (rule >= 5.0). Observed ratio (500 vs 5,000) about 9.5 to 10.7, bound 15. Both lanes ran the full file: 7 passed.

## Controls (observed local runtime)
Quadratic stand-in (about 25M reductions) 399.5 ms; over-ceiling burn 10.4 ms; linear 1.7 ms; zero-work 0.03 ms. Mutation check (assert_raise removed in a scratch test, not committed): `median reductions 250017 (small) and 25000014 (large) give ratio 99.99, not below 15`.

## Verification (observed)
- `bin/lane core test test/fablebook/catalog_performance_test.exs --warnings-as-errors`: exit 0 (4 tests after Task 1, 7 after Task 2); floor lane exit 0.
- Greps: `timer.tc` 0; clock/elapsed/1_500_000 0; `^ *5_000 ->` 0; Work assert call sites 6; trace assertions 2; leftover `fablebook-catalog-perf` dirs 0; `^  def ` in work.ex 4.
- Task 3 chain (format, compile warnings-as-errors, credo --strict no issues, xref "No cycles found", five paired catalog+redact runs each 169 passed): exit 0.
- `git diff --name-only origin/main..HEAD -- lib docs .github bin mix.exs`: empty.
- The remaining hang guard is ExUnit's per-test timeout (60 s); the trace helpers await result/DOWN and :trace_delivered without deadlines.

## Deviations from Plan
- The plan-head ledger file was absent; `plan_head_before` is the HEAD before the first task commit (dbab3e7).
- ADR 0015 divergence (1.5 s ceiling becomes a reductions ceiling) is for plan 05 to record, as the plan states.

## Known Stubs
None.

## Self-Check: PASSED
Both files present; commits 5c9e276 and 5cdceef are ancestors of HEAD.
