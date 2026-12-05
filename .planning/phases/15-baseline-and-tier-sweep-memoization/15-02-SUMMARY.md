---
phase: 15-baseline-and-tier-sweep-memoization
plan: 02
subsystem: test-infrastructure
tags: [ci, memoization, ets, tier-sweep, test-only]
requires: [15-01]
provides:
  - Memoized assert_remainder_inventory!/3, assert_function_dispositions!/4 and assert_ownership!/3 in Fablebook.Test.DebuggerSettings
affects: [15-03]
tech-stack:
  added: []
  patterns: [one fingerprint per outermost call, fingerprint-taking private variants share cache entries, literal bypass for negative controls]
key-files:
  modified:
    - test/support/debugger_settings.ex
decisions:
  - "Memo.digest/1 keeps the streaming per-field form: 1173 ms vs 1202 ms for the single binary, equal peak RSS"
  - "run_ownership_controls! calls the uncached ownership!/3, so the 26 controls pay no digest"
  - "verify_receipt_lines! is not cached (plan scope); it is the next suspect for the receipt tests"
metrics:
  completed: 2026-12-05
status: complete
actuals:
  tokens: 4000
  tasks: 3
  commits: 2
plan_head_before: c14a3de
plan_head_after: 2bd5dee
---

# Phase 15 Plan 02: Tier-sweep derivation memoization Summary

The inventory, ownership and the four dispositions groups are computed once per equivalent input; the unedited tier-sweep file passes on both lanes with unchanged counts and the core wall time dropped from 313.3 s to 242.9 s (ratio 0.775).

## Tasks

| Task | Commit | Result |
|------|--------|--------|
| 1 Tracer: memoize inventory, measure on the real graph | b50da1f | pass |
| 2 Memoize dispositions (per group) and ownership, one fingerprint per outermost call | 2bd5dee | pass |
| 3 Whole-file after profile on core and floor, ratios | (no code change) | core 0.775; push pending at summary time, see below |

## Verification

- Real graph script (`memo-real.exs`, scratchpad, never committed):
  - Task 1 (`P15_EXPECT_SIZE=1`): exit 0. Inventory first call 5666 ms, second call with fresh evidence and records 1123 ms; table size 1 after first, second and altered-graph calls; the altered graph (omitted export) raised.
  - Task 2 (`P15_EXPECT_SIZE=6`): exit 0. Size 2 after the first inventory call (inventory plus ownership), exactly 6 after the four dispositions groups and both receipt functions (1 inventory, 1 ownership, 4 dispositions); altered graph raised and left the size at 6.
- Digest timings on the real graph: streaming 1173 ms, single deterministic binary 1202 ms; peak RSS 1.709 GB vs 1.717 GB over three digests. Streaming kept; `test/support/memo.ex` unchanged.
- Peak memory (stop gate 1 GB): the real-graph script peaked at 2.87 to 3.00 GB with the memo, against 1.71 to 1.89 GB for a build-only run and 3.53 GB for the identical script with the memo disabled. The memo stores about 5.7 MB per entry and lowered the peak; the growth over build-only is the derivation itself, which exists without the memo. Whole-file core run peak: 5.45 GB (Task 1 inventory subset: 5.29 GB). A before whole-file peak was not measured: `not-run`.
- Unedited control subsets, all exit 0, 0 failures:
  - Task 1: `--only debugger_remainder_inventory`, 4 passed ([L#7918], [L#7927], [L#7994], [L#8072]).
  - Subset (a) `debugger_remainder_inventory`, `debugger_remainder_receipt`, `saved_settings_receipt`: 6 passed ([L#7918], [L#7927], [L#7994], [L#8072], [L#8535], [L#8593]).
  - Subset (b) `debugger_remainder_ownership`, `debugger_remainder_callbacks`, `debugger_installed_wide_acceptance`: 12 passed (includes [L#7484], [L#7611], [L#7799], [L#7838], [L#8144], [L#8175], [L#8416], [L#8685]).
- Aliasing self-check: key temporarily changed to `{:inventory, evidence.lane.name}`; subset (a) failed 2 of 6: "remainder inventory rejects omitted functions, exports, roots and duplicate identities" [L#8072] and "remainder receipt acceptance binds the fresh graph to complete current dispositions" [L#8593]. Reverted with `git checkout`; `git diff --quiet HEAD` on the file exits 0.
- Cheap gates: compile `--warnings-as-errors --force`, format, `credo --strict` (no issues), xref cycles (none), focused cache test and planning contract test (20 passed), `floor_selection_test` (4 passed).
- Scope: `git diff --name-only origin/main -- test/contract lib .github` is empty; `records/1` and `load_delegation!/0` are not cached; no test deleted, skipped, excluded or weakened.

### Whole-file measurements (`mix test test/contract/tier_sweep_test.exs --trace --slowest 30`)

| Metric | Before | After | After / before |
|--------|--------|-------|----------------|
| Core total | 313.3 s | 242.9 s | 0.775 |
| Core top-30 sum | 196.8 s | 133.6 s | 0.679 |
| [L#7799] callbacks dispositions | 14.45 s | 2.42 s | 0.17 |
| [L#8175] remainder reconcile | 26.9 s | 21.4 s | 0.80 |
| [L#8685] installed-wide acceptance | 22.7 s | 15.0 s | 0.66 |
| [L#8416] ownership controls | 17.1 s | 10.7 s | 0.63 |
| [L#8072] inventory altered controls | 12.55 s | 12.79 s | 1.02 (altered inputs recompute by design) |
| [L#8535] saved-settings receipt | 24.1 s | 25.2 s | 1.05 (verify_receipt_lines! plus digest, uncached) |
| [L#8593] remainder receipt | 7.18 s | 5.17 s | 0.72 |
| [L#8852] selected-file audit | 8.95 s | 7.53 s | 0.84 |

Counts: core 107 passed, 2 excluded before and after; floor (Elixir 1.18.5 / OTP 27.3.4.9, `--include prod_guard`) 109 tests, 0 failures, 2 excluded, 294.0 s, top-30 173.3 s. Inventory computations on real inputs collapse from 14 to 1 by construction (the size-6 check shows no extra entry).

Load averages (1 minute): after run 6.06; the before profile was taken earlier in the session and its load was not recorded. A same-session retake on a detached `origin/main` checkout was blocked by the permission classifier and was not attempted. The 0.775 ratio is therefore a single before and a single after under shared machine load; the per-test pattern (hits fall sharply, altered-input and receipt tests flat) corroborates the cause. Floor before ratio: `not-run` (no floor baseline profile was taken; hosted `floor` is the receipt). The stop gate (ratio at or above 0.95) did not trigger.

Receipt finding: `assert_receipt!/4` took 6.6 to 8.7 s on the real graph even with ownership cached, because `InstalledOtp.verify_receipt_lines!` runs twice (about 1.3 to 2.6 s each) and the graph digest costs about 1.2 s. The plan's check that both receipt calls take under half the first inventory time is not met; it is recorded as information. Next suspect for plan 15-03 or a follow-up: memoize `verify_receipt_lines!` by receipt digest.

Commands: `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2 MIX_ENV=test mix test test/contract/tier_sweep_test.exs --trace --slowest 30`; floor: `bin/lane floor doctor` then `bin/lane floor test test/contract/tier_sweep_test.exs --include prod_guard --trace --slowest 30`.

## Deviations from Plan

**1. [Rule 3 - measurement script] Intermediate size expectation.** The plan said the size stays at the expected count after the first inventory call; with the final cache shape the first call stores 2 entries (inventory and ownership). The script expects 2 until the dispositions and receipts run, then 6. The final count of 6 matches the plan.

**2. Receipt timing check recorded, not asserted.** See the receipt finding above; the cause is outside the three wrapped functions and the plan forbids touching the receipt functions.

**3. Before profile not retaken.** A detached `origin/main` retake was denied by the permission classifier, so the existing before profile is the only one (ratio below 0.9, so the plan did not require a retake).

## Known Stubs

None.

## Self-Check: PASSED

- Commits b50da1f and 2bd5dee are ancestors of HEAD.
- `test/support/debugger_settings.ex` carries `Memo.fetch` in three wrappers; `git diff --quiet HEAD` clean before this summary.
