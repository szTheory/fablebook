---
phase: 19-receipt-memoization-and-cost-profile
plan: 03
subsystem: testing
tags: [receipt-cost, suite-profile, muex, blind-spots, ci-performance]
requires:
  - phase: 19-01
    provides: before-change receipt cost and profile
  - phase: 19-02
    provides: memoized verify_receipt_lines!
provides:
  - after per-call cost of verify_receipt_lines! and assert_receipt! on both lanes
  - after full-suite profile per lane at seed 19001
  - local Muex blind-spot review of six unfloored bundle modules
  - eight named candidate trims for Phase 20
affects: [19-04, 20]
status: complete
actuals:
  tokens: 45000
  tasks: 3
  commits: 3
plan_head_before: f8db24e76a259c02cb7a297324cdd808f6377948
plan_head_after: 8091666d042db989c42588e7d2ed14571754966a
key-files:
  created:
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/slowest-core-after.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/slowest-floor-after.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/muex-blind-spots.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/muex-survivors.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/muex-test-files.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/candidate-trims.tsv
  modified:
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/receipt-cost.tsv
    - .planning/phases/19-receipt-memoization-and-cost-profile/evidence/suite-totals.tsv
    - .planning/CI-PERFORMANCE.md
key-decisions:
  - "The per-call cost win is recorded as measured; a suite wall-time win is not claimed because the new focused file costs about what it saves"
requirements-completed: [SUITE-03, SUITE-04]
---

# Phase 19 Plan 03: After measurements, ranked profile and blind-spot review Summary

The warm `assert_receipt!` call dropped to 0.18 (core) and 0.21 (floor) of its before cost in seconds and 0.29 in reductions, but the full suite is not measurably faster, because plan 02's 14-test file costs about what the memoization saves.

## Per-call cost (same committed probe, tested revision `f8db24e`)

Mean of warm `assert_receipt!` calls 2 and 3 (call 1 is cold in each VM):

| lane | before | after | ratio (s) | before reductions | after reductions | ratio |
|---|---|---|---|---|---|---|
| core | 6.60 s | 1.19 s | 0.18 | 356.0M | 103.2M | 0.29 |
| floor | 6.53 s | 1.35 s | 0.21 | 329.5M | 94.6M | 0.29 |

- `verify_receipt_lines!` after: call 1 is a miss (core 1.70 s / 144M, floor 2.49 s / 136M); calls 2 and 3 are hits (11M to 13M reductions, 0.05 to 0.18 s). So the warm comparison for `assert_receipt!` uses calls 2 and 3; the cold first call dropped from about 600M to 206M to 225M reductions.
- The rejected wrong-lane receipt still costs a full verification each call (131M to 145M reductions); it is never cached.
- The roadmap's 6.6 to 8.7 s per call is the hosted v0.14 audit figure and is kept separate from these local figures in `CI-PERFORMANCE.md`. Wall seconds are observations; reductions are the deterministic comparison.
- The automated gate for Task 1 (16 after rows, ratio at most 0.5 on both lanes in seconds and reductions, 40 test and 20 module rows per lane, 2 suite-total after rows, no untracked file under `test/`) exited 0.

## Suite before and after (seed 19001, one run per lane, exit status 0 on both)

| lane | before (`d0013d2`) | after (`f8db24e`) |
|---|---|---|
| core | 668.3 s (loaded machine, unfit for comparison; planning-time 310.1 s) | 315.9 s, 1130 passed (1101 tests, 29 properties), 16 excluded |
| floor | 310.4 s | 351.7 s, 1117 tests, 29 properties, 0 failures, 9 excluded |

Honest net effect:

- The two receipt-calling tests fell: saved-settings receipt acceptance floor 20.7 s to 7.8 s, core 38.5 s (loaded run) to 9.0 s; debugger installed-wide acceptance floor 19.9 s to 10.3 s, core 32.5 s (loaded run) to 10.0 s.
- The new `ReceiptMemoTest` module costs 23.6 s (core) and 30.9 s (floor). Floor module sums: saving 24.2 s (acceptance 32.9 to 24.8, saved-settings 33.4 to 17.3) against the new 30.9 s, net +6.7 s. Core against the planning-time module figures: saving 27.7 s against 23.6 s, net about -4 s, inside the 3 to 4 percent spread, so core is reported as no measurable change (315.9 s against 310.1 s).
- The floor wall time rose 41.3 s (13 percent), outside the spread; the module sums explain little of it, one run per lane cannot separate load from change, and no cause is claimed. No suite wall-time win is claimed.
- The run-to-run spread was not measured here (one run per lane): recorded as not-run.

## Muex blind-spot review (local, core lane, one module at a time)

| module | mutants | killed | survived | score | local wall |
|---|---|---|---|---|---|
| builder.ex | 90 | 70 | 0 | 100.0% | about 6 min (with `--mirror credo`) |
| entities.ex | 51 | 33 | 3 | 91.67% | 31 s |
| markdown.ex | 46 | 38 | 0 | 100.0% | 29 s |
| contract.ex | 24 | 12 | 7 | 63.16% | 19 s |
| selector.ex | 37 | 27 | 5 | 84.38% | 27 s |
| bounded.ex | 22 | 15 | 1 | 88.24% | 31 s |
| json.ex | not-run (no mutations generated, even with `--no-filter`) | | | | 1 s |

- Builder first stopped with a Muex sandbox load error (a test resolves `credo/checks/banned_calls.ex` relative to its own directory; exit 1, nothing scored); rerun with `--mirror credo`. The elapsed time for the builder rerun is approximate (about 6 minutes from file timestamps; mutant time sums to 332 s).
- The weekly floors for Markup, Redact, Publish, Tokenizer, Cast and URLState are not-run locally; the hosted weekly run is the receipt. Scheduled runs exist for 2026-12-04, 05 and 06 (47259013747, 47472991676, 47603075243) but those are daily runs and `Run the mutation floors` was skipped in the one inspected; the first weekly run is Monday 2026-12-07, so no weekly receipt exists yet.
- Muex attributes only the first killer; no slowest-40 test file is `mutation-covered`. Task 2's automated checks (7 rows, at least 5 measured, balance identity, no absolute home path) passed.
- Slowest-40 files in `muex-test-files.tsv`: all ten (`tier_sweep_debugger_remainder`, `receipt_memo`, `tier_sweep_acceptance`, `tier_sweep_exclusions`, `tier_sweep_saved_settings`, `intent`, `bundle/task`, `bundle/builder`, `banned_calls`, `bundle/redact`) are listed (builder run executes the whole suite); none are listed with a non-incidental kill.

## Ranked candidate trims (Phase 20 input, `candidate-trims.tsv`, nothing trimmed here)

1. `tier_sweep_debugger_remainder_test.exs` (core 41.6 s, 13.2%; floor 47.4 s, 13.5%), `no-mutation-signal`
2. `hex_publish_test.exs` (34.1 s core, 32.0 s floor), `no-mutation-signal`, bounded concurrency candidate
3. `tier_sweep_exclusions_test.exs` (27.8 s core, 41.1 s floor), `no-mutation-signal`, lane-dependent spread
4. `receipt_memo_test.exs` (23.6 s core, 30.9 s floor), `no-mutation-signal`: cheaper altered-receipt construction, never fewer rejection kinds
5. Residual `Memo.digest` of the whole graph in warm `assert_receipt!` (about 1 s per call), `no-mutation-signal`
6. `planning/intent_test.exs` (12.3 s single test core, 15.5 s module), `no-mutation-signal`
7. `bundle/task_test.exs` redaction property (4.2 s core, 7.6 s floor), `listed-not-killing`
8. `bundle/builder_test.exs` SEC-04 property (3.9 s core, 5.5 s floor), `listed-not-killing`

## Planning-state and scope

- `bin/lane core test test/planning --warnings-as-errors`: 55 passed, no refresh needed.
- Scope: committed diff against origin/main touches only `.planning/**` and `test/**`, none under `test/contract/`; no probe file left in `test/`; working tree clean.

## Deviations from Plan

- **[Rule 3 - Blocking] `--mirror credo` for the builder Muex run, `--no-filter` retry for json.ex**: the builder run stopped at a sandbox load error without the mirror; recorded in `CI-PERFORMANCE.md` as flag differences from the weekly job.
- The plan expected a wall-time observation per lane; the core before run was unusable (loaded machine), so core is compared against the planning-time figure and labelled as such.

## Known Stubs

None.

## Threat Flags

None.

## Self-Check: PASSED

All evidence TSVs and `.planning/CI-PERFORMANCE.md` exist; commits `708bf67`, `bf6ea06` and `8091666` are ancestors of HEAD; no `lib/` or `test/contract/` change.
