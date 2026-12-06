---
phase: 17-partition-matrix-and-measured-result
plan: 01
subsystem: ci
tags: [ci, matrix, partitions]
requirements: [CIPATH-04]
status: complete
key-files:
  modified: [.github/workflows/ci.yml, docs/adr/0017-ci-cd-layout.md, .planning/CI-PERFORMANCE.md]
commits: 1
---

# Phase 17 Plan 01: 4-leg partition matrix Summary

`core` and `floor` now run as `core (1..4)` and `floor (1..4)` with `--partitions 4`, timeout 10, host groups gated to leg 3 (operator) and leg 2 (vanilla, core only); PR #142 squash-merged as 731fa2db11faeb8de693f03d3b11cf10fa6dc51a on reviewed head 0dde05bd17c911f521dce3e45d8672b4d7103db7.

## Changes
- `ci.yml` (243 lines): matrix, `MIX_TEST_PARTITION`, names `core (N)` / `floor (N)`, consolidated host-group steps with `if: matrix.partition == 3` (cache, brand self-tests, fetch, pinned check, lock audit, `verify_operator_host`; floor equivalent) and `== 2` (vanilla host). Compiles and test commands unconditional on every leg.
- ADR 0017 line 39 names all legs; CI-PERFORMANCE recompute query uses `startswith`. ADR 0026 left unchanged (phase-scoped history).
- Local checks: pin test passed unedited (134 passed), actionlint clean apart from the known ignored `queue` key message, `bin/pre_push` green. No full local suite (INT-20261205-07). No test file changed since a3d063e, so no local dry-run.

## First hosted run (47607858919, attempt 1, run created 04:22:02Z)
Real check names match the pin. `ci-gate` success, completed 04:26:42Z (4m40s after creation). Leg durations (startedAt to completedAt): core 1 3:30, 2 3:03, 3 4:10, 4 3:44; floor 1 4:33, 2 3:12, 3 4:24, 4 4:10. Longest steps: core 3 host group 62 s, core 2 vanilla 34 s, floor 3 host group 59 s; `mix ci` 189/131/170/202 s on core legs 1-4; floor `mix test` 224/145/153/199 s.

Per-leg Result sums equal the unpartitioned counts:
- core: 294 passed (6p, 288t, 2x) + 265 (3p, 262t, 7x) + 185 (1p, 184t, 0x) + 364 (19p, 345t, 1x) = 1108 passed, 29 properties, 1079 tests, 10 excluded.
- floor: (6p, 290t, 2x) + (3p, 269t, 4x) + (1p, 184t, 1x) + (19p, 346t, 0x) = 29 properties, 1089 tests, 0 failures, 7 excluded.
Baseline used: recorded split-head figures (test tree unchanged since a3d063e).

## Retune decision
No retune. Core leg 3 (4:10) exceeded the next leg (3:44) by 26 s, but the critical path was floor leg 1 (4:33), so moving core digits cannot shorten the gate; skipped to avoid a costly extra run. Floor leg 3 (host group) was not more than 20 s over its next leg in attempt 1 but was the slowest in attempts 2 and 3 (see below). Left for 17-02's next-bottleneck finding.

## Same-head attempts (run 47607858919, head 0dde05b, event pull_request, all 8 legs plus ci-gate success)
| Attempt | Window | core 1/2/3/4 | floor 1/2/3/4 | ci-gate since created |
|---|---|---|---|---|
| 1 | 04:22:02 | 3:30 / 3:03 / 4:10 / 3:44 | 4:33 / 3:12 / 4:24 / 4:10 | 4:40 |
| 2 | 04:51:20 | 3:34 / 3:09 / 4:12 / 3:58 | 3:50 / 3:30 / 4:24 / 4:03 | 4:34 |
| 3 | 04:56:05 | 4:02 / 3:13 / 5:20 / 3:17 | 3:53 / 3:00 / 6:23 / 3:08 | 7:43 (floor 3 started 04:57:16, a 67 s runner queue) |
No failures, no flake rerun needed.

## Merge facts
PR #142, reviewed head 0dde05bd17c911f521dce3e45d8672b4d7103db7, merged 2026-12-06T05:04:11Z with `--match-head-commit`, merge commit 731fa2db11faeb8de693f03d3b11cf10fa6dc51a. No push-triggered run on the squash commit was visible at merge time; none started by us.

## Deviations
- Host groups on legs 3 and 2 instead of the literal leg 1 (planned; leg 1 holds the heaviest module).
- Reruns done before merge as planned. Retune skipped (above).
- Log retrieval: job logs are 50-70 MB (OTP inventory dump), so Result lines were read by streaming each job's log through grep, one at a time.
- Attempt 3 floor leg 3 reached 6:23 (under the 7-minute stop, over 6), partly runner queue; decision for 17-02.

## Self-Check: PASSED
