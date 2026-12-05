---
phase: "15"
slug: baseline-and-tier-sweep-memoization
status: partial
nyquist_compliant: false
wave_0_complete: true
created: "2026-12-05"
validated: "2026-12-05"
audited_head: ef5ccd7
base_head: 18ed5d8
---

# Phase 15 — Validation Strategy

Audited at `ef5ccd7` (squash of PR #138) against base `18ed5d8`. Requirements: CIPATH-01, CIPATH-02. Plan 15-03 Tasks 2 and 3 (closeout PR, receipt, hosted after sample) were not executed at this head; ROADMAP shows 2/3.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit via Mix |
| **Env** | `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2 MIX_ENV=test` |
| **Cheap suite** | `mix test test/fablebook/test_memo_test.exs test/fablebook/debugger_settings_memo_test.exs test/planning` |
| **Heavy, not run in this audit** | `mix test test/contract/tier_sweep_test.exs` (core 242.9 s locally, 536 s hosted core job); floor via `bin/lane floor test --warnings-as-errors --include prod_guard` |

## Per-Requirement and Per-Success-Criterion Map

"Base" is whether the check fails at `18ed5d8`. "Invariant" means it passes at both heads by design (a guard, not a change detector).

| ID | Behavior | Automated check (exact command) | Base | Last observed at `ef5ccd7` |
|----|----------|---------------------------------|------|----------------------------|
| CIPATH-01 / SC1 | At least five exact-head `core` and `floor` durations with run links | `s=$(awk '/^## Hosted v0.14 Phase 15 /{f=1;next} /^## /{f=0} f' .planning/CI-PERFORMANCE.md); printf '%s\n' "$s" \| grep -o 'actions/runs/[0-9]*' \| sort -u \| wc -l` | fails (section absent, 0 bytes) | 15 distinct runs (11 sampled rows) |
| CIPATH-01 / SC1 | The 14m55s floor sample (run 47566124897) is present | `printf '%s\n' "$s" \| grep -c '47566124897'` and `grep -c '14:55'` | fails | 1 and 3 |
| CIPATH-01 / SC1 | Headroom verdict stated | `printf '%s\n' "$s" \| grep -c 'does not have enough headroom'` | fails | 1 |
| CIPATH-01 | Numbers are real, not recalled | Recompute from `gh run view <id> --json jobs` (`completedAt` minus `startedAt`) for the 11 run ids | not meaningful | core n=11 min 9:40 median 10:52 max 13:34; floor n=11 min 10:57 median 11:21 max 14:55; all match the record. Literals `timeout-minutes: 20` and `15` match `.github/workflows/ci.yml` |
| CIPATH-01 | Flake observation is real | `gh run view 47567626195 --log-failed \| grep -E '3090429\|bounded time'` | n/a | RedactTest `left: 3090429` confirmed |
| CIPATH-01 | No PII in the entry | `printf '%s\n' "$s" \| grep -qE '/Users/\|[A-Za-z0-9._-]+@[A-Za-z0-9.-]+\.[a-z]{2,}'` (must exit 1) | invariant | no match |
| CIPATH-02 / SC2 | Memo primitive: hit computes once, every altered key dimension recomputes, raise is not cached, absent table fails open, stored value is immutable, `archive_root` is the only dropped field | `mix test test/fablebook/test_memo_test.exs` | fails: 7 of 7 (`Fablebook.Test.Memo` undefined) | 7 passed; seeds 0, 1, 2 pass |
| CIPATH-02 / SC2 | Wrong-lane control bypasses the cache and still fails, on the real `assert_remainder_inventory!` and `assert_function_dispositions!` wrappers; repeats raise again and leave the memo table size unchanged | `mix test test/fablebook/debugger_settings_memo_test.exs` | fails: 3 of 3 (run on an `18ed5d8` snapshot with the test copied in) | 3 passed (added by this audit) |
| CIPATH-02 / SC2 | Omitted-root control bypasses the cache and still fails on `assert_remainder_inventory!` and `assert_ownership!`; real-records omitted root changes the key | same file | fails | passed |
| CIPATH-02 / SC2 | Altered-graph control (omitted export, omitted active module) | `test/contract/tier_sweep_test.exs` controls [L#8072], [L#8416] (`run_ownership_controls!` calls uncached `ownership!/3`) | invariant (file unchanged) | not-run here (heavy). Recorded in 15-02-SUMMARY: subsets 6 and 12 tests, 0 failures; aliasing mutation made 2 of 6 fail; hosted `core` and `floor` green on `ac0c2366` |
| CIPATH-02 / SC2 | Derivation computed once per equivalent input on real inputs | Real-graph script `memo-real.exs` (table size 1, then 6) and whole-file timing | n/a | not committed, not re-run: see Gaps |
| CIPATH-02 / SC2 | The three public wrappers go through the cache (structural) | `grep -c 'Memo.fetch' test/support/debugger_settings.ex` (and `grep -c Memo` at base) | 0 | 3 |
| CIPATH-02 / SC3 | No test deleted, skipped, excluded or weakened | `git diff 18ed5d8 ef5ccd7 -- test/contract \| wc -l` (must be 0); `git diff --diff-filter=D --name-only 18ed5d8 ef5ccd7 \| wc -l` (must be 0); `git diff 18ed5d8 ef5ccd7 -- test \| grep -E '^\+.*(@tag :skip\|@moduletag\|exclude:\|ExUnit.configure\|skip:)'` (no match) | invariant | 0, 0, no match. `tier_sweep_test.exs` is byte-identical (109 `test "` entries, same name digest at both heads); only 4 non-test lines removed, all in `test/support` |
| CIPATH-02 / SC3 | Full suite passes on both lanes | Hosted run [47577640215](https://github.com/szTheory/fablebook/actions/runs/47577640215) on head `ac0c2366` | n/a | `core` success 8:56 (536 s), `floor` success 8:54 (534 s), `ci-gate` success. Local floor: 109 tests, 0 failures (15-02-SUMMARY) |
| CIPATH-02 / SC3 | Measured local reduction recorded | `grep -c '0.775' .planning/CI-PERFORMANCE.md` in the Phase 15 section | fails | present (242.9 s over 313.3 s; single before and after, loaded machine) |
| CIPATH-02 / SC3 | Measured hosted reduction recorded | `printf '%s\n' "$s" \| grep -c 'Hosted after sample: `not-run`'` (must become 0) | invariant | still `not-run` in the record: see Gaps |
| CIPATH-02 / SC4 | PR is test-and-planning only | `git diff --name-only 18ed5d8 ef5ccd7 \| grep -vE '^(test/support/\|test/test_helper.exs\|test/fablebook/\|\.planning/)'` (must be empty) and `git diff --name-only 18ed5d8 ef5ccd7 -- lib .github test/contract` (must be empty) | invariant | both empty (16 paths) |
| CIPATH-02 / SC4 | Exact-head required checks green | `gh pr view 138 --json statusCheckRollup,headRefOid` and `gh run list --commit ac0c23661f3465e86f107417ff344e54d4240fbf` | n/a | `core`, `floor`, `dialyzer`, `security`, `ci-gate` SUCCESS; run head equals PR head |

## Cheap Runs This Audit

| Command | Result |
|---------|--------|
| `mix compile --warnings-as-errors` | exit 0 |
| `mix format --check-formatted` | exit 0 |
| `mix test test/fablebook/test_memo_test.exs test/planning` | 62 passed (7 memo, 55 planning) |
| `mix test test/fablebook/debugger_settings_memo_test.exs test/fablebook/test_memo_test.exs --seed 0,1,2` | 10 passed on each seed |
| Same two files on an `18ed5d8` snapshot (`git archive`, scratch copy, removed) | 0 of 10 passed |
| Credo and dialyzer on the added file | not-run (outside the audit's cheap-run list; `.credo.exs` includes `test/`) |

## Gaps

1. **Derivation-once on real inputs has no committed automated check (SC2).** The cache hit on real graph inputs is evidenced by an uncommitted scratchpad script (table size 1 then 6), the whole-file timing ratio and the human-run subsets. The primitive and the wrapper rejection paths are now covered cheaply; a deterministic hit-count assertion on the real graph needs the multi-minute graph build. Closure: a size or hit-count assertion in a later test-only change that is not a `test/contract/` edit, or accept the whole-file timing plus hosted runs as the evidence and say so in `15-VERIFICATION.md`.
2. **Hosted reduction is not recorded in the repo (SC3).** `CI-PERFORMANCE.md` still reads `not-run` for the hosted after sample. The PR's own exact-head run shows core 8:56 and floor 8:54 against baseline medians 10:52 and 11:21 (one sample, spread about 3 to 4 minutes, so a first indication only). Closure: plan 15-03 Task 3 (docs-only closeout PR with receipt, `15-03-SUMMARY.md`, ROADMAP 3/3, REQUIREMENTS). Not editable in this audit.
3. **Local ratio is weak evidence.** One before and one after under shared load; floor before ratio is `not-run`; before-run memory peak is `not-run` (15-02-SUMMARY).
4. **Phase receipt absent.** `PHASE-DELIVERIES.json` has no Phase 15 row at `ef5ccd7` (Task 3).
5. **Post-merge `main` CI run 47578523012 was in progress** at audit time; not counted.

## Verdict

`nyquist_compliant: false`. CIPATH-01 is fully automated and verified against live run history. CIPATH-02 SC4 and the no-test-weakened half of SC3 are verified by invariant guards and green exact-head hosted checks. SC2 is covered at the primitive and rejection-control level but not by a committed real-input hit check (gap 1), and the hosted half of SC3 is open until the closeout PR (gap 2). No BLOCKER: every executed test passed; no implementation bug was found.

## Files Added by This Audit (uncommitted)

- `test/fablebook/debugger_settings_memo_test.exs`
