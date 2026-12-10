---
phase: 21-fast-lint-job-and-measured-result
plan: 03
subsystem: ci
tags: [ci, lint, hosted-measurement, docs]
requirements: [SUITE-06, SUITE-07]
status: complete
actuals:
  tasks: 3
---

# Phase 21 Plan 03: Measured result and phase completion Summary

The measured result of the merged `lint` job is on record in `.planning/CI-PERFORMANCE.md` and `21-VERIFICATION.md` (status `passed`, branch A): the lint job fails a deliberate Credo error at a median 40 s against the 150 s rule (met), and the hosted critical path shows no measurable change attributable to lint (median 319 s against 293 to 321 s same-era baselines and 273 s at v0.14, the drift pre-existing).

## What changed

- `.planning/CI-PERFORMANCE.md`: new Phase 21 section before the Phase 20 section.
- Hosted evidence TSVs and `21-02-SUMMARY.md` committed.
- `.planning/intent/sources/2026-12-09-03-allow-no-verify-on-lint-probe-branches.md` (INT-20261209-03), add-only.
- `21-VERIFICATION.md`, SUITE-07 flipped, Phase 21 delivery receipt, ROADMAP, STATE, `state.json` and PHASE-MAP via the GSD handlers.

## Bookkeeping finding

SUITE-06 was shown complete early by the Phase 20 docs PR (8c161c1); it is true as of PR #152's merge `549c786`. SUITE-07 is flipped here.

## Deviations

- The plan's scope gate forbade `.planning/intent/`; the owner directed a new add-only intent source for the `--no-verify` probe authorization, which is allowed because no `test/planning` file changes in this PR (ADR 0021).
- The probes were branched from `main` after the merge and pushed with `--no-verify` on throwaway branches only (INT-20261209-03).

Nothing was merged, released, tagged, published or deployed. The docs pull request number, head and hosted result are recorded in the pull request description, not here.
