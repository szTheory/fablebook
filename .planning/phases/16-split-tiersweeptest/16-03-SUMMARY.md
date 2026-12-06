---
phase: 16-split-tiersweeptest
plan: 03
subsystem: testing
tags: [exunit, partitions, parity, ast-hash]
requires: [16-02]
provides:
  - four async false tier-sweep modules in four test files (6, 11, 4, 55 tests)
  - split.exs layout four (generator and verifier)
  - 16-PARITY.md and TSV evidence (parity, bodies, partitions, per-file core times)
affects: [16-04, 16-05]
key-files:
  created:
    - test/contract/tier_sweep_acceptance_test.exs
    - test/contract/tier_sweep_debugger_remainder_test.exs
    - test/contract/tier_sweep_exclusions_test.exs
    - test/contract/tier_sweep_saved_settings_test.exs
    - .planning/phases/16-split-tiersweeptest/16-PARITY.md
    - .planning/phases/16-split-tiersweeptest/evidence/parity-after.tsv
    - .planning/phases/16-split-tiersweeptest/evidence/bodies-after.tsv
    - .planning/phases/16-split-tiersweeptest/evidence/partitions.tsv
    - .planning/phases/16-split-tiersweeptest/evidence/after-core-times.tsv
  modified:
    - test/contract/tier_sweep_test.exs
    - .planning/phases/16-split-tiersweeptest/evidence/split.exs
decisions:
  - "Four modules named SavedSettings, DebuggerRemainder, Acceptance, Exclusions; file names kept so sorted order places the four large files on four distinct legs at N=4"
status: complete
completed: 2026-12-05
actuals:
  tokens: 60000
  tasks: 3
  commits: 3
plan_head_before: 7116e323826f5d027f3bcd32a49d167bef583d37
plan_head_after: 1ef3d1d4a5d4945f01246517d78d33b109b1e04c
---

# Phase 16 Plan 03: Four-module split Summary

The 76 tests of `TierSweepTest` now live in four `async: false` modules in four files (SavedSettings 6, DebuggerRemainder 11, Acceptance 4, Exclusions 55); the 33 small-module tests stay in `tier_sweep_test.exs`. Name, tag and `tmp_dir` parity with the baseline is exact, all 109 test body hashes are unchanged, and at N=4 the four large files land on four distinct partition legs. CIPATH-03 is not marked complete (Plans 16-04 and 16-05 remain). Draft PR #140 stays draft; branch pushed.

## Commits
- 2034871 split TierSweepTest into four modules over the shared support (generator layout `four`, four new files, reduced `tier_sweep_test.exs`, parity and body TSVs)
- 0089217 record split parity, body and partition evidence (`16-PARITY.md`, `partitions.tsv`)
- 1ef3d1d record per-file core results and timings (`after-core-times.tsv`)

## Evidence
- `split.exs verify --layout four`: `76/76 text-identical`, membership 6, 11, 4, 55; derived attribute and alias sets equal the research lists (the generator asserts it); a second `generate` is idempotent and `test/support` is unchanged.
- Cheap checks: `mix format --check-formatted`, `mix compile --warnings-as-errors --force`, `mix credo --strict` (5 files, no issues) and `mix test --warnings-as-errors --dry-run` over the five files all clean; no warnings.
- Parity: (name, tags, tmp_dir) multiset equals baseline, modules 6/11/4/55/8/4/8/13, 40 tag entries equal, 6 `tmp_dir` rows both sides. Floor listing (Elixir 1.18.5) is `cmp`-identical.
- Bodies: compare exits 0 with exactly the four allowed changed keys; negative controls (missing allowance, missing added prefix, mutated `T`, dropped `T`) all exit 1. The three body edits and four keys are recorded in `16-PARITY.md`.
- Async: loaded-module check lists all four modules as sync and a throwaway `async: true` control as async (control file deleted).
- Partition simulation (sequential, `--dry-run`): predicted legs equal actual for N = 2, 3, 4; legs are disjoint at file level; the union is `cmp`-identical to the unpartitioned 1055-test list; per-file counts equal `suite-counts-before.tsv` apart from the five tier-sweep files (sum 109).
- Not run: the full suite and full `mix ci` (Plan 16-05); hosted CI for the pushed head (informational only here).

## Measured per-file core times (each file alone, cold, `--warnings-as-errors --trace`, Elixir 1.20.4 / OTP 29.1.2)

| File | Tests run | `Finished in` | Sum of test times | Research test-time prediction |
|------|----------:|--------------:|------------------:|------------------------------:|
| acceptance | 4 | 67.9 s | 43.8 s | 28.1 s |
| debugger_remainder | 11 | 90.3 s | 53.6 s | 45.3 s |
| exclusions | 53 (+2 excluded `:floor`) | 114.3 s | 37.0 s | 29.1 s |
| saved_settings | 6 | 92.4 s | 57.9 s | 39.4 s |
| tier_sweep_test (small) | 33 | 13.0 s | 11.2 s | n/a |

- Tier-sweep test time totals 192.3 s (baseline TierSweepTest 147.4 s). The largest module is SavedSettings at 30.1 percent of it (bound about one third; research 31.9 percent). Order by share: SavedSettings 30.1, DebuggerRemainder 27.9, Acceptance 22.8, Exclusions 19.2.
- Sum of the five `Finished in` values: 377.9 s. Baseline single-file `Finished in`: 264.3 s. Difference: +113.6 s of serial cost, from one graph build and load per cold module (file time minus test time: acceptance 24 s, debugger_remainder 37 s, saved_settings 35 s, exclusions 77 s) and cold per-test caches. This is a measurement, not a gate; unpartitioned runs pay it and Phase 17's matrix removes it. Plan 16-05 must budget the unpartitioned floor and core suites for it.
- Per-leg dry-run test counts: N=2 481/574, N=3 247/454/354, N=4 296/209/185/365. Predicted legs equal actual legs; a time prediction per leg from the table above (largest tier-sweep file per leg at N=4: Exclusions on leg 1, SavedSettings on 2, Acceptance plus small on 3, DebuggerRemainder on 4) is for Plan 16-05 and Phase 17 to confirm with hosted legs.
- Floor lane (Elixir 1.18.5 / OTP 27.3.4.9, `bin/lane floor test`, `--warnings-as-errors`): one cheap test per new file by line, 1 run and 0 failures each (6/11/4/55 listed, the rest excluded by the line filter); `tier_sweep_test.exs` with the four tags: 33 tests, 0 failures. No warnings.

## Deviations from Plan

**1. [Plan inaccuracy] `ls test/contract/tier_sweep_*_test.exs` lists 4 files, not 5**
- The glob requires a segment between `tier_sweep_` and `_test.exs`, so `tier_sweep_test.exs` does not match. Five files exist (`ls test/contract/tier_sweep_*.exs`). The first commit omitted the reduced `tier_sweep_test.exs` for that reason and was amended before any push; no test or check was affected.

**2. [Rule 3 - Blocking] Generator verify and unit counting for single-module files**
- `Split.units/2` assumed a `__block__` top-level AST; the four new files each hold one module. Fixed in `split.exs` (single module accepted). Evidence tool only.

**3. Plan text overrides carried from 16-02 (as instructed)**
- Four changed keys (not two), the `Enum.to_list/1` wrap, and the interleaved support module are recorded in `16-PARITY.md`.

**4. Measured times exceed the research model**
- Per-module test time sums are higher than the research prediction (192.3 s against 141.9 s for the four modules) and the file totals include 24 to 77 s of setup each. The plan's assumption was the share bound, which holds (30.1 percent); the repeat-setup cost is recorded, no fallback needed.

## Known Stubs
None.

## Threat Flags
None.

## Self-Check: PASSED
- Files exist: four new test files, `16-PARITY.md`, `parity-after.tsv`, `bodies-after.tsv`, `partitions.tsv`, `after-core-times.tsv`.
- Commits 2034871, 0089217, 1ef3d1d are ancestors of HEAD; `git diff --name-only origin/main -- lib .github mix.exs` prints nothing.
