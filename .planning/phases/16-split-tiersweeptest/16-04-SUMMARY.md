---
phase: 16-split-tiersweeptest
plan: 04
subsystem: testing
tags: [ci-shape, contract-test, partitions, matrix]
requires: [16-03]
provides:
  - CI shape pin accepting run mix ci with --partitions N and the floor command with optional --partitions N (N 2 to 99)
  - shared partition-matrix rule for core and floor (exact flow list, env line, forbidden forms)
  - Phase 17 handoff section in 16-PARITY.md
affects: [16-05, 17]
key-files:
  modified:
    - test/contract/ci_shape_test.exs
    - .planning/phases/16-split-tiersweeptest/16-PARITY.md
decisions:
  - "Both lanes are pinned in this PR so Phase 17 edits .github/workflows/ci.yml only and no test"
  - "New tests build proofs from base.yml and synthetic text; the real ci.yml is read only for the existing all-rules assertion and one job-id and gate-needs check"
status: complete
completed: 2026-12-05
actuals:
  tokens: 45000
  tasks: 3
  commits: 3
plan_head_before: 3ae804002fb1aa876e3e054b2e44ddf44eac6033
plan_head_after: aa0113a544667768f30a3e2e7580aa50344d518c
---

# Phase 16 Plan 04: CI shape pin for partition-ready lanes Summary

`ci_shape_test.exs` now accepts `run: mix ci --partitions N` for core and `run: mix test --warnings-as-errors --include prod_guard [--partitions N]` for floor (N 2 to 99, no leading zero), and rejects every matrix shape that could pass `ci-gate` while skipping tests. CIPATH-03 is not marked complete (plan 16-05 remains).

## Tasks

| Task | Commit | Result |
|------|--------|--------|
| 1 tracer | daed71c | Red test failed with `:core_mix_ci` at HEAD, exact regex predicate turned it green, `mix test --partitions 4` still fires only `:core_mix_ci` |
| 2 | 7b5c979 | Floor step rule, shared matrix rule, 9 core step tuples, 1 no-matrix tuple, 19 matrix controls per lane, 5 floor step controls, 7 accepted shapes (including the Phase 17 shape), one durable real-file check |
| 3 | aa0113a | Mutation self-check and the pin section of 16-PARITY.md |

## Verification

- `mix format --check-formatted`, `mix compile --warnings-as-errors --force`, `mix credo --strict test/contract/ci_shape_test.exs` (no issues): pass.
- `mix test test/contract/ci_shape_test.exs test/planning/contract_rule_test.exs`: 147 tests, 0 failures. Dry-run count of `ci_shape_test.exs`: 71 before, 134 after.
- Floor lane `bin/lane floor test test/contract/ci_shape_test.exs --warnings-as-errors`: 134 tests, 0 failures.
- Mutations (temporary, reverted, `git diff --quiet HEAD` clean): prefix predicate fails 7 core controls; matrix rule disabled fails 39; range widened to 1 fails both `--partitions 1` controls; forbidden-form checks removed fails 22; `if:` ban on every step fails the Phase 17-shaped positive control; floor rule removed fails all 5 floor controls.
- Durability: no new test rewrites a real `ci.yml` anchor. The Phase 17-shaped text (gated non-test step, leg names, `MIX_ENV` and `MIX_TEST_PARTITION` in one env block, both lanes) passes; the real file passes today.
- Scope: no change under `lib/`, `.github/`, `mix.exs`, `test/fixtures`.
- Not run: full suite, tier-sweep files, hosted CI.

## Deviations from Plan

None to behavior. One plan-internal tension: Task 2's acceptance line says no added line may mention `real_files`, while step 6 requires a durable test over `real_files()["ci.yml"]`. Step 6 was followed; the single added mention is read-only (job ids and gate `needs`, no rewrite).

## Known Stubs

None.

## Self-Check: PASSED

Commits daed71c, 7b5c979, aa0113a exist; `test/contract/ci_shape_test.exs` and 16-PARITY.md contain the described changes.
