---
phase: 16-split-tiersweeptest
plan: 01
subsystem: testing
tags: [exunit, parity, ast-hash, evidence]
requires: []
provides:
  - parity lister and baseline of 109 test names and tags
  - AST body-hash tool (rows and compare) and baseline
  - whole-suite per-file test counts and core timing baseline
affects: [16-02, 16-03, 16-05]
key-files:
  created:
    - .planning/phases/16-split-tiersweeptest/evidence/parity.exs
    - .planning/phases/16-split-tiersweeptest/evidence/bodies.exs
    - .planning/phases/16-split-tiersweeptest/evidence/parity-before.tsv
    - .planning/phases/16-split-tiersweeptest/evidence/bodies-before.tsv
    - .planning/phases/16-split-tiersweeptest/evidence/suite-counts-before.tsv
    - .planning/phases/16-split-tiersweeptest/evidence/baseline-core-times.tsv
    - .planning/phases/16-split-tiersweeptest/evidence/README.md
decisions: []
duration: ~40min
completed: 2026-12-05
status: complete
actuals:
  tokens: 25000
  tasks: 3
  commits: 3
plan_head_before: c845b4cf05de118fdc33c184fbbbf560bc7dd22c
plan_head_after: 66c5308cfcedcb64aad10ec51a499f6e554c9438
---

# Phase 16 Plan 01: Pre-split baseline and proof tools Summary

Baseline of 109 tests (names, tags, body hashes) taken from the unmodified pre-split tree, with a lister and an AST compare tool that fail on any unlisted difference. Draft PR: https://github.com/szTheory/fablebook/pull/140

## Commits
- 2264dbb parity lister and baseline
- e11905d body hash tool and baseline
- 66c5308 suite counts, core timing, README

## Acceptance results
- parity-before.tsv: 109 rows, sha256 equals 9e32843a...1792 (pass); module split 76/13/8/8/4; no duplicate test names; second run cmp-identical; tag-removal mutant changes exactly 1 row.
- bodies-before.tsv: T 109, H TierSweep 379, A TierSweep 102, M 3 (pass); second run cmp-identical; self-compare exits 0.
- compare negative controls (pass): body plus helper edit gives 2 changed keys, exit 1 with none or one allowed, exit 0 with both; vacuous allowance exit 1; dropped test exit 1 under all allowances; rename exit 1 with matching `--added`; added `defp` exit 1 until a covering prefix.
- suite-counts-before.tsv: TOTAL 1055, tier_sweep_test.exs 109 (pass).
- Core timing run: `107 passed, 2 excluded`, 264.3 s, 0 `warning:` lines (pass).
- `bin/planning_health` exit 0; `mix test test/planning` 55 passed; PII grep over evidence empty; diff against origin/main touches only `.planning/`.
- Floor lane: not-run (floor line copied from Phase 15 SUMMARY; hosted floor job is the receipt).

## Deviations from Plan
**1. [Rule 1 - Plan inconsistency] baseline-core-times.tsv timed rows**: the plan asked for 109 test rows from `--trace`, but trace prints only the 107 tests that ran. The 2 excluded floor-only EX-010 tests are added as rows with line `-` and seconds `excluded`, giving 109 rows plus SUMMARY. Documented in the README.

Otherwise none. `--changed`/`--added` keys use a literal `\t` for tab on the command line.

## Known Stubs
None.

## Self-Check: PASSED
All seven evidence files exist; commits 2264dbb, e11905d, 66c5308 are ancestors of HEAD.
