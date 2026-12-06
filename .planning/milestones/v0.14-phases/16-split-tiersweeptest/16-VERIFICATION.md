---
phase: 16-split-tiersweeptest
verified: 2026-12-06T04:30:00Z
status: passed
score: 4/4 must-haves verified
covered_files:
  - .planning/CI-PERFORMANCE.md
  - .planning/phases/16-split-tiersweeptest/16-01-PLAN.md
  - .planning/phases/16-split-tiersweeptest/16-01-SUMMARY.md
  - .planning/phases/16-split-tiersweeptest/16-02-PLAN.md
  - .planning/phases/16-split-tiersweeptest/16-02-SUMMARY.md
  - .planning/phases/16-split-tiersweeptest/16-03-PLAN.md
  - .planning/phases/16-split-tiersweeptest/16-03-SUMMARY.md
  - .planning/phases/16-split-tiersweeptest/16-04-PLAN.md
  - .planning/phases/16-split-tiersweeptest/16-04-SUMMARY.md
  - .planning/phases/16-split-tiersweeptest/16-05-PLAN.md
  - .planning/phases/16-split-tiersweeptest/16-PARITY.md
  - test/contract/ci_shape_test.exs
  - test/contract/tier_sweep_acceptance_test.exs
  - test/contract/tier_sweep_debugger_remainder_test.exs
  - test/contract/tier_sweep_exclusions_test.exs
  - test/contract/tier_sweep_saved_settings_test.exs
  - test/contract/tier_sweep_test.exs
  - test/support/tier_sweep_case.ex
  - test/support/tier_sweep_support.ex
covered_digest: "v4:sha256:7c2e43d62fc1dceaa49cfc292ce10a1a743dcd8d326c767860edf08b03e2e9af"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 16: Split TierSweepTest Verification Report

**Phase Goal:** The tier-sweep tests live in three or four modules that a partitioned run can spread across legs, with nothing deleted or weakened.
**Status:** passed. **Re-verification:** No. Verified from the merged tree `a3d063e` by direct inspection, not by a spawned verifier.

## Observable Truths

| # | Truth (ROADMAP SC) | Status | Evidence |
|---|--------------------|--------|----------|
| 1 | `TierSweepTest` replaced by three or four modules with the same tests, shown by comparison | VERIFIED | Four modules with 6, 11, 4 and 55 `test "` entries (76) plus 33 left in `tier_sweep_test.exs` = 109, equal to the 109 recorded at 18ed5d8 and 2213dbf. `16-PARITY.md` records `76/76 text-identical`, parity name/tags/tmp_dir multiset equality, AST body hashes and per-tag counts with sha256 of the committed TSVs. The roadmap's 73 was a stale count and is corrected to 76 (109 in the file). |
| 2 | Each module keeps shared `.planning` writes safe under `async: false`; suite passes on both lanes | VERIFIED | All four files `use Fablebook.Test.TierSweepCase, async: false` (grep). Hosted exact-head run 47604368745 on head 11154e9: `core` and `floor` success. Local full `mix ci` and local floor: not-run, by owner direction INT-20261205-07; the hosted run is the receipt. |
| 3 | `core_mix_ci` pin accepts the partition-ready command and rejects `mix test`, a missing `run:` and other wrong forms, with in-memory negative controls | VERIFIED | `ci_shape_test.exs` carries `@core_partitions`, `@floor_step`, matrix and env-line rules with controls (16-04-SUMMARY.md: 19 matrix controls per lane, 5 floor step controls, 7 accepted shapes); the pin test passed in the hosted run. |
| 4 | Merged PR changes `test/**` and planning only; exact-head required checks green | VERIFIED | `git diff --name-only 2213dbf..a3d063e` lists only `.planning/`, `test/contract/` and `test/support/` paths; `-- lib .github mix.exs` is empty. PR #140 `MERGED`, run 47604368745 headSha equals reviewed head 11154e9, `core`, `floor`, `dialyzer`, `security`, `ci-gate` success. |

**Score:** 4/4

## Local checks

| Check | Result |
|-------|--------|
| `bin/pre_push` and `bin/planning_health` on the closeout tree | see PR description |
| Local full `mix ci` | not-run (INT-20261205-05/07: hosted exact-head run is the receipt) |
| Local floor lane | not-run (same reason) |

## Requirements

| Req | Status |
|-----|--------|
| CIPATH-03 | SATISFIED |

## Anti-patterns / notes (non-blocking)

- Two earlier PR heads failed: `c9c9c008` (floor cancelled at the 15-minute timeout) and `d7db21a6` (core failed on a Credo suggestion). Both are recorded in `CI-PERFORMANCE.md` and `16-LEARNINGS.md`; the tests were not weakened.
- The unpartitioned run is slower by about 1:15 (core) and 2:30 (floor) than the Phase 15 after sample; floor headroom is 3:34. The saving belongs to Phase 17's matrix.
- `ci_shape_test.exs` was edited in this phase's PR; that is allowed because the PR changed no `lib/**` or `.github/**` file (ADR 0021).

## Human verification

None required.
