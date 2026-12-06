---
phase: 17-partition-matrix-and-measured-result
plan: 02
subsystem: ci
tags: [ci, measurement, closeout]
requirements: [CIPATH-05]
status: complete
key-files:
  modified: [.planning/CI-PERFORMANCE.md, .planning/references/PHASE-DELIVERIES.json]
  created: [.planning/phases/17-partition-matrix-and-measured-result/evidence/after-legs.tsv]
commits: 1
---

# Phase 17 Plan 02: Measured result and closeout Summary

Three same-head attempts of run 47607858919 (head 0dde05b, all legs green) give a median critical path of 4:33 (range 4:24 to 6:23) against the 11:21 baseline: a saving of 6:48, with the 2 to 3 minute run-to-run spread stated. The 2:00 stop rule did not trigger; nothing was removed or retuned.

## What was recorded
- `CI-PERFORMANCE.md` Phase 17 entry: per-attempt table, step table, comparisons (a) baseline, (b) Phase 16 heads, (c) Phase 15 sample, MODELLED versus measured, timeout headroom, next bottleneck and recommendations.
- `evidence/after-legs.tsv`: 27 rows (24 legs, 3 gates) with queue and since-created seconds.
- `PHASE-DELIVERIES.json`: Phase 17 receipt for PR #142.

## Findings
- Median gate time 4:37 (range 4:30 to 7:38); attempt 3 had a 71 s queue and a slower host on floor leg 3 (6:23).
- Timeout 10 against the longest leg 6:23 is 1.57x: below the plan's 2x target on the worst sample, under the 7-minute re-plan limit. Literal unchanged (out of scope).
- Result sums equal the unpartitioned counts (attempt 1); attempts 2 and 3 counts are `not-run`.
- `nightly` and dispatch paths `not-run`.

## Deviations
- Result counts for attempts 2 and 3 not collected: log downloads (50 to 70 MB each, with terminal escape sequences needing `--allow-escape-sequences`) were too slow to justify; recorded `not-run`.
- Gate and leg seconds come from job timestamps and differ by 2 to 8 s from the whole-second figures in 17-01-SUMMARY.md.
- Host groups on legs 3 and 2 (not leg 1) and reruns before merge: carried from 17-01.

## Self-Check: PASSED
