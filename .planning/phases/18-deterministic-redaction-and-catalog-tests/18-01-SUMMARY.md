---
phase: 18-deterministic-redaction-and-catalog-tests
plan: 01
subsystem: testing
tags: [redact, reductions, deterministic-proxy, adr-0015]
requires: []
provides:
  - Fablebook.Test.Work (reductions/1, assert_work_within/3, burn/1)
  - Counted-work adversarial tests for Redact.string/2 and Redact.detect/2
affects: [18-02, 18-03]
tech-stack:
  added: []
  patterns: [BEAM reductions as deterministic work proxy with floor and rejecting controls]
key-files:
  created: [test/support/work.ex]
  modified: [test/fablebook/bundle/redact_test.exs]
key-decisions:
  - "Budget 100_000_000 reductions (4.93x the floor-lane worst of 20,285,779), unchanged from planning"
requirements-completed: [SUITE-01]
status: complete
commits: 1
plan_head_before: 955c1252bf8d524e617624dfea94ff3dba85a554
plan_head_after: 8d17eb1e150f380639cdfb609c4383d6b54e81a7
actuals:
  tokens: 6000
  tasks: 3
  commits: 1
---

# Phase 18 Plan 01: Redaction work budget Summary

Elapsed-time assertions in `Fablebook.Bundle.RedactTest` are replaced by a BEAM-reductions budget (100M) for all 24 adversarial prefixes on both `string/2` and `detect/2`, with a vacuity floor and four rejecting/accepting controls.

## Commit
- 8d17eb1: test(18-01): assert redaction cost as counted reductions, not wall-clock (Tasks 1 and 2 combined; the 24-prefix generator was written directly, so the single-prefix tracer step had no separate state to commit).

## Calibration (reductions, 128 KB input; string / detect)
Core lane (OTP 29.1.2) worst: 16,645,019 (`-----BEGIN A -----<`, string); cheapest 4,874 (`file://`, detect). Floor lane (OTP 27) worst: 20,285,779 (same prefix, string); cheapest 14,074. Other notable: core `-----BEGIN A ` 5,732,248 / 5,731,346; `SECRET_KEY_BASE=` 4,254,321 / 4,253,459; `xoxb-` 2,822,288 / 706,391; floor `xoxb-` 5,127,932 / 1,225,756; `token=` 1,364,984 / 1,364,997. All 24 prefixes measured on both lanes and within the budget; full per-prefix output matched the plan's table. Budget = 100,000,000 = 4.93x worst on any lane (>= 4.0 rule). Floor 1,000 is below the cheapest legitimate value (4,874).

## Controls (observed local runtime, not asserted)
over-budget burn 271.4 ms; linear stand-in 2.7 ms; no-work 0.02 ms; real redactor under 1M budget 655.3 ms.
Mutation check (assert_raise wrapper removed, not committed), all failed as intended: `spent 101000015 reductions, over the budget of 100000000`; `spent 7 reductions, under the floor of 1000`; `spent 16657065 reductions, over the budget of 1000000`.

## Verification (observed)
- `bin/lane core test redact_test.exs --warnings-as-errors --only describe:"adversarial input"`: 28 passed, exit 0 (output ended "Result: 28 passed, 134 excluded").
- Full file: 162 passed (19 properties, 143 tests), 0 failures (was 158; +4 controls); exit 0.
- format, `MIX_ENV=test mix compile --warnings-as-errors`, `credo --strict` (no issues), xref cycles ("No cycles found"): exit 0; five consecutive core-lane runs each 162 passed; chain exit 0.
- Greps: `timer.tc` 0; clock/micros 0; `Process.sleep` 1 (the `sleepy` hook fixture, kept); `Work.assert_work_within` 6 call sites; `^  def ` in work.ex 3.
- Hang-guard audit: only the `sleepy` fixture sleep (2 s vs 50 ms hook/guard budgets) remains; timeout tests expect the typed timeout, so a slow runner cannot flip them.
- `git diff --name-only origin/main..HEAD -- lib docs .github bin mix.exs`: empty. No test/contract/** touched.

## Deviations from Plan
- Task 1 and Task 2 landed in one commit: the generator over all 24 prefixes was implemented directly rather than a one-prefix tracer first (tracer gate verified end-to-end by the same run). Floor-lane test run of the full file was not performed; the floor lane was measured for calibration only (via `mix run`).
- `--only describe:` run exit code is inferred from the ExUnit result line (pipe to tail); full-file and chain runs captured exit 0.

## Known Stubs
None.

## Self-Check: PASSED
test/support/work.ex present; commit 8d17eb1 is an ancestor of HEAD.
