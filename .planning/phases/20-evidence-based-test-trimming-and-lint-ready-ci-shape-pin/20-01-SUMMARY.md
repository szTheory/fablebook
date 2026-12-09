---
phase: 20-evidence-based-test-trimming-and-lint-ready-ci-shape-pin
plan: 01
subsystem: testing
tags: [ci-shape, contract-test, lint-job, jq, suite-05]
requires: []
provides:
  - "conditional lint rule in test/contract/ci_shape_test.exs (SUITE-05 prerequisite for SUITE-06)"
  - "evidence/parity.tsv with the P20-01 row"
affects: [phase-21-lint-job, 20-02, 20-03, 20-04]
tech-stack:
  added: []
  patterns: ["in-memory workflow text mutation controls in two families", "pinned gate script evaluated with bash and jq"]
key-files:
  created:
    - .planning/phases/20-evidence-based-test-trimming-and-lint-ready-ci-shape-pin/evidence/parity.tsv
  modified:
    - test/contract/ci_shape_test.exs
key-decisions:
  - "An absent lint job is accepted by design; Phase 21's own acceptance must check the job id exists"
  - "Two commits of the plan's Tasks 1 and 2 were delivered as one test commit because both edit one file and were developed together"
requirements-completed: []
duration: ~1h
completed: 2026-12-09
status: complete
actuals:
  tokens: 40000
  tasks: 3
  commits: 1
plan_head_before: 6bef652
plan_head_after: 2a84e56adc6d272437a6554e19bd78ad6f639710
---

# Phase 20 Plan 01: Lint-ready ci_shape pin Summary

`test/contract/ci_shape_test.exs` now accepts a well-formed `lint` job in `.github/workflows/ci.yml` and in the ci-gate `needs`, still accepts today's ci.yml unchanged, and rejects every wrong form with exactly one rule, so Phase 21 can add the job in a `.github`-only PR (ADR 0021). Cites: SUITE-05 prerequisite for SUITE-06, ADR 0017 (three workflows, 250 lines, SHA pins, one required gate), ADR 0021, INT-20261206-01, INT-20261209-02.

## What changed

- New `lint_violations/1`, chained into `ci_violations/1` (the one existing line edited; the diff against origin/main removes exactly one line). It applies only when a `lint` job exists: `:lint_if` (job-level `if`), `:lint_needs` (a `needs` key) and `:lint_command` (one per missing command among format check, compile with warnings as errors, credo strict, xref cycles; matched per `&&`/`;` segment with optional `run:` and `NAME=value` prefixes). Timeout, pinning, bypass, the 250-line cap and gate membership reuse the existing rules.
- 17 lint controls in two families, `base` (committed fixture plus an inserted job) and `real` (the real ci.yml text, lint inserted only when absent, blank lines compacted, `:ci_lines` tolerated): 3 positive (well-formed, block-list gate needs, lint last in needs) and 14 negative, including both readings of a missing lint (`:ci_gate_needs`). Every negative asserts `mutated != original`; the positive asserts the lint job exists.
- Boundary pair on the base fixture: exactly 250 newlines passes, 251 fires exactly `:ci_lines`.
- Gate behavior: the pinned `@ci_gate_script` run with bash and jq on synthetic needs: lint success exits 0; failure, skipped and cancelled exit non-zero; plus a test that the real ci-gate step is the pinned script.

## Results

- Red first: before the rule existed, 12 of 175 failed, exactly the `:lint_if`, `:lint_needs` and four `:lint_command` controls in both families.
- `bin/lane core test test/contract/ci_shape_test.exs --warnings-as-errors`: 175 passed (134 existing plus 41 new: 34 family controls, 2 boundary, 4 gate, 1 pinned-step). 41 distinct `lint control` names (base 19 incl. boundary, real 17, gate 5).
- Repetition: core seeds 20101 to 20120, 20 of 20 exit 0 (175 passed each); floor seeds 20201 to 20205, 5 of 5 exit 0 (175 tests, 0 failures).
- `mix format --check-formatted`, `MIX_ENV=test mix compile --warnings-as-errors`, `mix credo --strict` (no issues), `mix xref graph --format cycles --label compile-connected --fail-above 0` (no cycles), `bin/lane core test test/planning --warnings-as-errors` (55 passed): all pass.
- Scope: changed paths are `test/contract/ci_shape_test.exs` and `.planning/**` only. Nothing under lib, .github, docs, bin, mix.exs, .planning/intent, REQUIREMENTS.md or PHASE-DELIVERIES.json.

## Mutation proofs (not committed)

| Clause disabled | Controls failed | Restored green |
|-----------------|-----------------|----------------|
| `:lint_if` check replaced by `check(true, ...)` | "lint with a job level if" (base, real); nothing else | 175 passed |
| `:lint_needs` check replaced by `check(true, ...)` | "lint with a needs key" (base, real); nothing else | 175 passed |
| all `:lint_command` results suppressed | the four "lint without ..." controls in both families (8); nothing else | 175 passed |
| xref entry removed from the command list | "lint without the xref cycles check" (base, real); nothing else | 175 passed |
| gate-run script tolerating a skipped lint (scratch edit of the jq test's copy) | "lint control (gate): ci-gate skipped"; nothing else | 175 passed |

A first attempt that edited `@ci_gate_script` itself failed 99 tests because the pinned script no longer matched the real file; it was restored and replaced by the scoped scratch edit above.

## Deviations from Plan

**1. [Format] Control 13 replacement carries a newline.** The plan's literal replacement `((.key == "nightly" or .key == "lint") and` pushes the gate line over the 120-character rule (`:line_length` would also fire), so the replacement splits the line (`... .key == "lint")\n            and`). It still fires exactly `:ci_gate_step`.

**2. [Scope] Extra controls.** Beyond the 14 named, the families add a block-list gate needs positive, a lint-last positive and a block-list missing-lint negative (17 per family), so `needs` shapes beyond the flow list at the head are covered.

**3. [Process] One code commit for Tasks 1 and 2.** Both tasks edit the same file and were developed together; the red-first run and mutation proofs are recorded above. Commit `2a84e56` also holds `parity.tsv` (Task 3).

Otherwise the plan executed as written. No auth gates, no stubs, no new threat surface.

## Residual and Phase 21 note

- An absent lint job is accepted by design (today's ci.yml has none). Phase 21's own acceptance must grep for the `lint` job id; this plan never records that as a pass.
- Size note for Phase 21: ci.yml is 243 lines with 7 blank separators; a minimal lint job is 12 lines, so the file plus lint is 255 (cap 250). Removing all 7 blank separators lands at 248; use a `MIX_ENV=test` command prefix rather than a job-level `env:` block (2 more lines).

## Draft PR

A draft PR was opened under standing authorization INT-20261109-01 to give the new jq and bash controls an early hosted signal on the core and floor legs. The PR number, head and hosted result live in the PR description and the orchestrator report, not in this file.

## Self-Check: PASSED

parity.tsv present with one `P20-01` row (134 before, 175 after, delta 41); commit `2a84e56` is an ancestor of HEAD.
