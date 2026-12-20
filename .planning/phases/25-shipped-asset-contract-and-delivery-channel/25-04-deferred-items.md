# Phase 25 Plan 04 — Deferred Items

Out-of-scope issues found while executing plan 25-04. Neither is a plan 25-04 code defect.

## 1. ADR 0021 guard fails on the combined phase branch

- **Test:** `test/planning/contract_rule_test.exs` (`no guard file changes in the same change set as the paths it guards`)
- **Evidence:** `{"test/contract/tarball_test.exs", "lib/fablebook/book_live.ex"}` and `{"test/contract/tarball_test.exs", "lib/fablebook/router.ex"}` are reported as violations.
- **Cause:** plan 25-02 modified `test/contract/tarball_test.exs` (status `M`) and plan 25-04 changed `lib/`. The guard diffs the whole branch against `merge-base(origin/main)`, so both appear in one change set.
- **Required resolution:** ADR 0021 and the plan's delivery sequencing require the test-only commit (`185d50a`, `9d19d55`) to ship as its own PR and merge before the implementation PR. The ship step must split the phase branch accordingly; do not revert the test-only change or the `lib/` implementation.
- **Status:** open — delivery sequencing decision for `/gsd-ship`.

## 2. Planning-state coherence test fails on the live planning tree

- **Test:** `test/planning/planning_state_test.exs` (`the current project has coherent canonical planning owners`)
- **Evidence:** `PlanningState.check/1` reports `roadmap_milestone` (`"v0.18"`), `milestone_key` (`nil`), `phase_sequence` (`["25","26"]`) and `active_phase_owner` (`"25"`, `"26"`).
- **Cause:** the v0.18 milestone key and phase owners are absent from the planning delivery/gate references; this is a milestone-start planning-infrastructure gap.
- **Pre-existing:** `.planning/` is byte-identical to the plan base `f277e8e`, so the failure pre-dates plan 25-04.
- **Status:** open — out of scope for this plan; needs a planning-infrastructure fix at the milestone level.
