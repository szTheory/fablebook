---
phase: 15-baseline-and-tier-sweep-memoization
plan: 01
subsystem: test-infrastructure
tags: [ci, memoization, ets, test-only]
requires: []
provides:
  - Fablebook.Test.Memo (create!/0, fetch/2, digest/1, fingerprint/5)
affects: [15-02, 15-03]
tech-stack:
  added: []
  patterns: [named public ETS table created in test_helper, content-digest cache keys]
key-files:
  created:
    - test/support/memo.ex
    - test/fablebook/test_memo_test.exs
  modified:
    - test/test_helper.exs
decisions:
  - "Table creation in test_helper is guarded by Code.ensure_loaded?/1 so floor_selection_test's bare subprocess still loads the helper"
metrics:
  completed: 2026-12-05
status: complete
actuals:
  tokens: 6000
  tasks: 3
  commits: 2
plan_head_before: f82c44c434bd854eeaacab28066f4358481fcaa5
plan_head_after: 3667a6ef563b7d71c0bd0bd198ade68f0773a2a4
---

# Phase 15 Plan 01: Memo cache primitive Summary

Test-only `Fablebook.Test.Memo` over one named public ETS table, keyed by content digests, proven sound on synthetic terms before any derivation uses it.

## Tasks

| Task | Commit | Result |
|------|--------|--------|
| 1 Tracer: Memo, guarded table, one hit test | 9b6d55a | pass |
| 2 Soundness: misses, raise-not-cached, fail-open, archive_root, no mutation, digest | 3667a6e | 7 tests pass, seeds 0 and 1 pass |
| 3 Mutation self-check, gates, push, draft PR | (no commit) | PR https://github.com/szTheory/fablebook/pull/138 (draft) |

## Verification

- Mutation (a), fingerprint reduced to a label-only key: focused test failed 2 of 7 (altered key dimensions, archive_root/other-field case). Reverted.
- Mutation (b), a raising derivation stored: failed 2 of 7 (raise-not-cached, table-absent). Reverted; `git diff --quiet HEAD` on both files exits 0.
- format, compile `--warnings-as-errors --force`, credo --strict, xref cycles: pass.
- Core lane: focused, `floor_selection_test`, `planning/contract_rule_test` 24 tests, 0 failures.
- Floor lane (`bin/lane floor test`, Elixir 1.18.5 / OTP 27.3.4.9): 7 tests, 0 failures (required one `bin/lane floor setup`).
- Scope: no diff under lib, .github, test/contract versus origin/main.
- Hosted CI on the draft PR: not-run at summary time.

## Deviations from Plan

None - plan executed as written.

## Known Stubs

None.

## Self-Check: PASSED
