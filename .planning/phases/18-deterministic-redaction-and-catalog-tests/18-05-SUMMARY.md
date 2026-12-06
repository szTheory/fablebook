---
phase: 18-deterministic-redaction-and-catalog-tests
plan: 05
subsystem: testing
tags: [delivery, evidence, suite-01, suite-02, suite-08]
requires: [18-01, 18-02, 18-03, 18-04]
provides:
  - 20-run core, 5-run floor and 5-run host-operator evidence
  - 18-VERIFICATION.md acceptance map
affects: []
key-files:
  created:
    - .planning/phases/18-deterministic-redaction-and-catalog-tests/evidence/local-runs.tsv
    - .planning/phases/18-deterministic-redaction-and-catalog-tests/18-VERIFICATION.md
status: complete-through-task-2
commits: 1
plan_head_before: 610e5f1ff2689191461f3e8cd63a84654dbca7e9
plan_head_after: the commit that adds this file (see PR head)
actuals:
  tokens: 12000
  tasks: 2
  commits: 1
---

# Phase 18 Plan 05: Repetition evidence and delivery Summary

Ten converted test files pass 20 consecutive core-lane runs on 20 distinct seeds (392 tests each), 5 floor-lane runs and 5 host-operator runs; the evidence and verification record are committed and published to PR #146. Task 3 (merge) was not executed: the owner authorization covers the push only.

## Commits
- The evidence TSV, 18-VERIFICATION.md and this summary land in one docs commit (see the PR head); no test file changed in this plan.

## Deviations from Plan
- **Stop rule exercised.** The planning-state test was red at `0e986ec`; one `bin/refresh_planning_state` did not fix it (only a timestamp changed, reverted). The orchestrator repaired the planning owner map in `610e5f1` (PHASE-MAP rows), after which the test is 20/20. No gate file touched by this plan.
- **Scope gate** allows `hosts/*/test/**` (plan 04 changed host tests); render_test, controls_control, controls_copy and catalog_ui are in the diff.
- **Floor rows rerun.** The first floor batch used a result pattern that missed the floor summary line; reran, kept only the rerun.
- **[Rule 3 - Blocking] Hosted failure on head 2784a2e.** Run 47676024849: core (4) and floor (4) failed `test/planning/intent_test.exs:149` (`uncited_req` SUITE-02, 03, 04, 05, 07: REQUIREMENTS lines without an INT or ADR citation). It was masked locally while the planning-state test was red (the intent test read the archive fallback) and became live once the owner map was repaired. Fix: append the milestone intent citation `(INT-20261206-01)` to those five REQUIREMENTS lines (planning-only); `bin/lane core test test/planning` 55 passed. The fix is a second commit, so the first run's checks are stale and a fresh run on the new head is required.
- **Observation recorded:** controls_url, controls_tracer, controls_control and controls_copy host tests are not run in CI by `bin/verify_operator_host`; script not edited.

## Known Stubs
None.

## Threat Flags
None.

## Self-Check: PASSED
Evidence file has 20 core rows (exit 0, 20 distinct seeds), 5 floor, 5 host-operator; no absolute home path in either evidence file.
