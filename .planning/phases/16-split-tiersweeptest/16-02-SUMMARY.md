---
phase: 16-split-tiersweeptest
plan: 02
subsystem: testing
tags: [exunit, case-template, support-module, ast-hash]
requires: [16-01]
provides:
  - the three evidence helper modules under test/support
  - Fablebook.Test.TierSweepSupport (379 helper clauses, 102 attributes, attribute/1, setup_graph/0)
  - Fablebook.Test.TierSweepCase template
  - evidence/split.exs deterministic generator and verifier (layout single)
affects: [16-03, 16-04, 16-05]
key-files:
  created:
    - test/support/debugger_pending_ownership.ex
    - test/support/external_transform_evidence.ex
    - test/support/parser_tokenizer_evidence.ex
    - test/support/tier_sweep_support.ex
    - test/support/tier_sweep_case.ex
    - .planning/phases/16-split-tiersweeptest/evidence/split.exs
  modified:
    - test/contract/tier_sweep_test.exs
decisions:
  - "Support module keeps attributes and helpers interleaved in original order so each helper expands the attribute value it saw before; attribute/1 clauses sit after the last attribute"
  - "ExternalTransformEvidence lane_differences wrapped in Enum.to_list/1 (owner-approved narrow edit)"
duration: ~90min
completed: 2026-12-05
status: complete
actuals:
  tokens: 90000
  tasks: 3
  commits: 5
plan_head_before: 1c5de1dc04cbd60c810827d7ecfb814ea676b110
plan_head_after: cdff065913c4e8c8b834ac2dc71e6f623b5bc776
---

# Phase 16 Plan 02: Helper extraction Summary

The 76 tests stay in one module, text-identical to the pre-split file. All 379 helper clauses, 102 attributes and the graph setup now compile once from `test/support`, and the three in-file evidence modules moved there verbatim. Draft PR: https://github.com/szTheory/fablebook/pull/140 (not marked ready).

## Commits
- ebdc8e7 move the three evidence helper modules to test/support
- 923c2c0 record the ExternalTransformEvidence allowed changed keys (plans 16-02, 16-03, evidence README)
- 1b1ea42 deterministic split generator
- 36047bc extract helpers to a support module and case template
- cdff065 alias the support module in the case template (Credo)

## Evidence
- `split.exs verify --layout single`: `76/76 text-identical`, 574 chunks with no gap or overlap (379 helpers, 102 attributes, 76 tests, 17 dropped). Running generate twice leaves the files byte-identical.
- Parity lister over `tier_sweep_test.exs`: `cmp`-identical to `parity-before.tsv` (109 rows).
- Bodies compare exits 0 with exactly four changed keys: `H original_identity_ledger!/0` (self-read path now names the support file), `M DebuggerPendingOwnership` (added `@moduledoc false`), `M ExternalTransformEvidence` and `H ExternalTransformEvidence lane_record/1#1` (see deviation). Additions: `attribute/1` clauses, `setup_graph/0`, the added `@compile`, and the test module's attribute bindings. Without the allowances the compare fails and names every one of them; with only the first two allowed it fails on the External keys.
- Core, `--warnings-as-errors`: tagged selection of 8 tags ran 51 passed (51 baseline rows with those tags), 0 failures; `guard_aggregate_reconciliation` alone 9 passed; compile with `--warnings-as-errors --force`, `mix format --check-formatted`, `credo --strict` on the changed files clean; `test/planning/contract_rule_test.exs` 13 passed.
- Floor (Elixir 1.18.5 / OTP 27.3.4.9 via `bin/lane floor test`): same selection 109 tests, 0 failures, 58 excluded (51 run); line run 0 failures.
- `git diff --name-only origin/main -- lib .github mix.exs` prints nothing. Working tree clean after the runs.
- Not run: the full suite and the whole TierSweepTest (Plan 16-03 runs every split file once).

## Deviations from Plan

**1. [Rule 1 - Bug] Elixir 1.20 flagged a pre-existing always-true assertion once the helper became its own compile unit**
- **Found during:** Task 1 tagged run (`--warnings-as-errors` aborted after 34 passing tests).
- **Issue:** `assert record.lane_differences != []` in ExternalTransformEvidenceTest (old line 802, new test file line 504) compares a literal non-empty list from `ExternalTransformEvidence.lane_record/1`. The warning appeared only in the lister before the split. The plan's private-helper fallback does not apply because a test body reads the value.
- **Fix (owner-approved narrow edit):** `lane_differences:` in `lane_record/1` is wrapped in `Enum.to_list/1`, same two strings in the same order and the same runtime value. No test body, other helper, or other moved module changed.
- **Recorded reason:** Elixir 1.20 infers the literal non-empty `lane_differences` list across the new compile unit and flags the pre-existing always-true `!= []` assertion; the list is wrapped so the inference is unchanged in meaning.
- **Allowance:** bodies compare takes two more named changed keys (`M` and `H lane_record/1#1` of ExternalTransformEvidence); plan texts in 16-02 and 16-03 and the evidence README updated. 16-04 has no changed-key text; 16-PARITY.md (written in 16-03) must list the three body edits and four keys.
- **Observation:** that `!= []` assertion was vacuous before the split. It is not fixed here because that would edit a test body.
- **Commits:** ebdc8e7, 923c2c0

**2. [Plan inaccuracy, no behaviour change] Counts and layout**
- The plan expected 12 `guard_aggregate_reconciliation` tests; the baseline has 9 and the run matched. The single line run of the pending-ownership test executes 4 tests (ExUnit line filtering), not 1; all pass on both lanes.
- Attributes and helpers are emitted interleaved in original order, not attributes first, because helpers expand an attribute at definition time and four attributes are rebound mid-file. `attribute/1` clauses follow the last attribute.
- The `@keep_private` fallback list was not needed and is not in `split.exs`.
- Credo suggested aliasing the support module in the case template; done in cdff065.

## Known Stubs
None.

## Threat Flags
None.

## Self-Check: PASSED
