---
phase: 20-evidence-based-test-trimming-and-lint-ready-ci-shape-pin
plan: 04
source: automated
tested_revision: a00fe459f66f26c7e6d625a0f0bd2d673340054b
requirements: [SUITE-05]
status: passed
hosted_run: "https://github.com/szTheory/fablebook/actions/runs/48425204911"
---

# Phase 20 Verification

Every row is `source: automated`. Tested revision `a00fe45` is the tree the repetition runs, the p20 full suites and the Muex floors executed on; the base-main runs used the same working tree with `test/` restored from `origin/main` (`fe15efd`) and restored afterwards. Later commits on the branch add only `.planning/**` records (no `test/` change). Evidence: `evidence/local-runs.tsv`, `suite-totals.tsv`, `slowest-core-p20.tsv`, `slowest-floor-p20.tsv`, `parity.tsv`, `muex-floors-local.tsv`, `trim-decisions.tsv`, `trim-measurements.tsv`, `exclusions-lane-explain.tsv`, `receipt-cost-p20.tsv`. Owner direction: INT-20261206-01, INT-20261209-02, INT-20261109-01 (publish).

## Acceptance map

| Criterion | Acceptance | Evidence | Result |
|---|---|---|---|
| Roadmap 1 (parity record) | Before and after test counts reconcile; every removed or merged test names its cover | Parity table below: delta sum 41 equals the suite-total change on core (1132 to 1173) and floor (1148 to 1189). The one merged test (P20-04) names the kind test that still covers it | pass |
| Roadmap 2 (no gate lowered) | No gate, golden, Muex floor or negative control lowered or skipped | `Listed unchanged` below: `max_runs` touched 0 times, `test/mutation_floor.exs` and snapshots not in the diff, the seven altered-receipt kinds and their reasons unchanged, every `@mutations` row and hex and publish case unchanged | pass |
| Roadmap 3 (lint-ready `ci_shape_test.exs`) | The pin accepts a well-formed `lint` job and rejects every wrong form with exactly one rule | Plan 01: 175 tests (134 plus 41), 17 controls per family, boundary pair, gate behavior and 5 mutation proofs. Repetition here: 20 of 20 core and 5 of 5 floor G1 runs and 3 of 3 `+S 1:1` runs exit 0 (the G1 files include `ci_shape_test.exs`) | pass |
| Roadmap 4 (test-only PR, green exact head) | The PR changes `test/**` and planning files only; required checks green on the exact head | Scope: four test files and `.planning/**`; nothing under `lib/`, `docs/`, `.github/`, `bin/`, `mix.exs`, REQUIREMENTS.md, `.planning/intent/`, PHASE-DELIVERIES.json (greps in plan 04 Task 3). Hosted result: see Hosted result | pass (hosted green on the exact head) |
| SUITE-05 | Evidence-based trims with the same assertions; lint-ready shape pin | Trim decisions below; shape pin below | pass locally; hosted pending |

## Parity table

Copied from `evidence/parity.tsv`.

| id | file | test or property | action | still covered by | before | after | delta |
|---|---|---|---|---|---|---|---|
| P20-01 | test/contract/ci_shape_test.exs | lint controls (positive, negative, boundary, gate behavior) | added | n/a | 134 | 175 | +41 |
| P20-02 | test/contract/hex_publish_test.exs | 61 mutation, ordering and hygiene tests | cheaper (same assertions) | the same 61 tests | 61 | 61 | 0 |
| P20-03 | test/planning/intent_test.exs | 3 real-corpus tests (one shared corpus read, prefiltered scan) | cheaper (same assertions) | the same 22 tests | 22 | 22 | 0 |
| P20-03a | test/planning/intent_test.exs | property: a line without INT- or ADR is skipped without changing any verdict | added | n/a (equivalence property) | 22 | 23 | +1 |
| P20-04 | test/fablebook/receipt_memo_test.exs | a bad footer is rejected by the digest alone | merged | the altered-receipt kind test for "bad footer", which now also asserts reason `:receipt_footer`, the work bound, `count_mismatches == []`, `stored(altered) == 0` and that the original still passes | 14 | 13 | -1 |
| P20-05 | test/fablebook/receipt_memo_test.exs | seven altered-receipt kind tests and the order test | unchanged | the same 13 tests | 13 | 13 | 0 |
| P20-06 | test/fablebook/debugger_settings_memo_test.exs | 3 memo adverse controls | unchanged | the same 3 tests | 3 | 3 | 0 |
| P20-07 | test/contract/tier_sweep_exclusions_test.exs | 55 tests incl. floor-only EX-010 witnesses | unchanged (explained) | the same 55 tests | 55 | 55 | 0 |
| P20-08 | test/contract/tier_sweep_debugger_remainder_test.exs | 11 remainder tests | unchanged | the same 11 tests | 11 | 11 | 0 |
| P20-09 | test/fablebook/bundle/task_test.exs | property: a secret in the environment never reaches either file | unchanged | the same 23 tests and properties | 23 | 23 | 0 |
| P20-10 | test/fablebook/bundle/builder_test.exs | SEC-04 end to end property | unchanged | the same 22 tests and properties | 22 | 22 | 0 |

Reconciliation, `suite-totals.tsv` (properties plus tests, same seed 19001):

| lane | base-main | p20 | change | delta sum |
|---|---|---|---|---|
| core | 1132 (29 properties, 1103 tests), 16 excluded | 1173 (30 properties, 1143 tests), 16 excluded | +41 | +41 |
| floor | 1148 (29 properties, 1119 tests), 9 excluded | 1189 (30 properties, 1159 tests), 9 excluded | +41 | +41 |

Excluded counts are equal before and after on each lane, so no test moved into an excluded tag.

### Merged test, per-test evidence (P20-04, plan 03)

The removed standalone test verified the same altered receipt as the bad-footer kind test, a second full rejected verification (about 110M reductions). Its measured cost before the merge: core 1041, 1006 and 988 ms (median 1006 ms); floor 598, 662 and 612 ms (median 612 ms). The merged kind test did not get slower (core 1569, 1402, 1336 ms before; 1467, 1574, 1614 ms after, same noise band). The whole-file wall median could not show the saving (core 69.17 to 75.19 s, floor 61.77 to 75.85 s, host load 10 to 13, about 55 s of shared graph setup), so the keep rule (median whole-file drop of at least 1 s) was not demonstrable by wall time; it is kept on the per-test removal evidence and flagged for owner review. Mutation proofs (plan 03): `count_mismatches: [:x]` fails only the bad-footer kind; a non-rejecting `reject/1` fails all seven kinds, the order test and the stored-key test.

### Listed unchanged

| Item | Shown by |
|---|---|
| Negative controls and mutation rows | `git diff origin/main..HEAD -- test` removes no `@mutations`, `@hex_cases` or `@publish_cases` row; the removed `for` lines in hex_publish_test.exs are the old sequential loops replaced by the bounded ordered stream over the same case lists; the seven altered-receipt kinds and their reasons are re-listed in the table form and carried through the kind test |
| Goldens and snapshots | `git diff --name-only origin/main..HEAD` has no path under `test/snapshots/` or any golden or fixture file |
| Muex floors (Markup 100, Redact 100, Publish 82) | `test/mutation_floor.exs` not in the diff (0 paths); values read from the unchanged file |
| StreamData `max_runs` | `git diff origin/main..HEAD -- test` lines containing `max_runs`: 0 |
| Gates | no path under `.github/`, `bin/`, `mix.exs`, `lib/`, `docs/` in the diff |

## Commands and observed results

All at tested revision `a00fe45` unless stated. Plans 01 to 03 results are quoted from their SUMMARY files.

| Command | Result |
|---|---|
| `git status --porcelain --untracked-files=all` before and after each baseline swap | clean apart from the swapped, staged `test/` files during a swap (4 `M` rows: the four changed test files) and the untracked evidence TSVs; restored with `git checkout HEAD -- test/` |
| `git diff --name-status origin/main..HEAD -- test` | 4 rows, all `M`: ci_shape_test, hex_publish_test, receipt_memo_test, intent_test (no test file added or deleted) |
| `bin/lane core doctor` / `bin/lane floor doctor` | verified: Elixir 1.20.4 / OTP 29.1.2 and Elixir 1.18.5 / OTP 27.3.4.9 |
| Plan 01: `bin/lane core test test/contract/ci_shape_test.exs`, 20 core seeds 20101 to 20120, 5 floor seeds 20201 to 20205 | 20 of 20 and 5 of 5 exit 0 (175 tests) |
| Plan 02 / 03 repetition (hex and intent seeds 20301 to 20310 and 20401 to 20410; receipt_memo seeds 20501 to 20510) | all exit 0 |
| G1: 20 x `bin/lane core test test/contract/ci_shape_test.exs test/contract/hex_publish_test.exs test/planning/intent_test.exs --warnings-as-errors --seed N`, seeds 20601 to 20620 | 20 of 20 exit 0, `Result: 259 passed (1 property, 258 tests)` each |
| G1 floor, seeds 20701 to 20705 | 5 of 5 exit 0, `1 property, 258 tests, 0 failures` each |
| G1S: 3 core runs under `ELIXIR_ERL_OPTIONS="+S 1:1"`, seeds 20621 to 20623 | 3 of 3 exit 0, 259 passed each |
| G2: `test/fablebook/receipt_memo_test.exs` (the only G2 file plan 03 changed; debugger_settings_memo_test, tier_sweep_exclusions_test and debugger_settings.ex are equal to origin/main), 5 core seeds 20801 to 20805, 2 floor seeds 20901 and 20902 | 5 of 5 and 2 of 2 exit 0, 13 passed / 13 tests, 0 failures |
| `bin/lane core test --warnings-as-errors --slowest 40 --slowest-modules 20 --seed 19001`, base-main then p20 | both exit 0; 395.7 s and 327.3 s; 1132 and 1173 total |
| the same on floor | both exit 0; 355.3 s and 394.2 s; 1148 and 1189 total |
| `MIX_ENV=test CI= bin/lane core mix muex --files lib/fablebook/bundle/markup.ex --fail-at 100 --format json --output <scratch>/markup.json` | exit 0, score 100.0, total 94, complete |
| the same for `redact.ex` (floor 100) | exit 0, score 100.0, total 155, complete |
| the same for `publish.ex` (floor 82) | exit 0, score 82.03, total 158, complete |
| `bin/lane core test test/planning --warnings-as-errors`, `mix format --check-formatted`, `MIX_ENV=test mix compile --warnings-as-errors`, `mix credo --strict`, `mix xref graph --format cycles --label compile-connected --fail-above 0` | see the final-gates record in the plan 04 SUMMARY and the PR description (run last, on the final tree) |

## Contract files touched

Every `test/contract` path in `git diff --name-only origin/main..HEAD`:

| Path | Why ADR 0021 allows it |
|---|---|
| test/contract/ci_shape_test.exs | The change set has no `lib/**` and no `.github/**` path, so the contract test is not edited alongside the implementation it guards. The change adds the conditional lint rule and controls; the one existing line edited chains the new rule into `ci_violations/1`. Phase 21 adds the lint job in a separate `.github`-only PR |
| test/contract/hex_publish_test.exs | Same: no `lib/**` or `.github/**` path in the change set. The change runs the same fixtures with bounded ordered concurrency; the case lists and every assertion are unchanged |

`test/planning/intent_test.exs` is modified, so ADR 0021 pairing also forbids `.planning/intent/**` and `.planning/REQUIREMENTS.md` in this change set; neither is touched (diff against origin/main for those paths and PHASE-DELIVERIES.json prints nothing).

## Lint-ready shape pin

- Rule: `lint_violations/1` applies only when a `lint` job exists in `.github/workflows/ci.yml`: `:lint_if`, `:lint_needs` and one `:lint_command` per missing command (format check, compile with warnings as errors, credo strict, xref cycles), plus the existing timeout, pinning, bypass, 250-line cap and gate-membership rules.
- Controls: 17 per family, `base` and `real`, 3 positive and 14 negative, including both readings of a missing lint (`:ci_gate_needs`); each negative asserts `mutated != original`. Boundary pair: 250 newlines passes, 251 fires exactly `:ci_lines`. Gate behavior: the pinned `@ci_gate_script` run with bash and jq (success exits 0; failure, skipped and cancelled exit non-zero).
- Mutation proofs (plan 01): five clause-disabling edits, each failing exactly the matching controls and nothing else, restored to 175 passed.
- Residual 1, absent lint: an absent lint job is accepted by design (today's ci.yml has none). Phase 21's own acceptance must grep for the `lint` job id; this phase never records an absent job as a pass.
- Residual 2, size: ci.yml has 243 lines with 7 blank separator lines; a minimal lint job needs 12 lines (255 total, cap 250). Phase 21 must remove all 7 blank separators (248) and use a `MIX_ENV=test` command prefix instead of a job-level `env:` (2 more lines), without removing a gate.

## Trim decisions

| Candidate | Decision | Measured |
|---|---|---|
| C-hex-publish | kept | core wall median 40.39 to 34.33 s (-15.0%), 4 interleaved pairs 66.1 to 50.8 s (-23%); floor 51.11 to 38.66 s (-24.4%). CPU exception below |
| C-intent-corpus | kept | core 17.21 to 4.24 s, floor 13.44 to 4.29 s; CPU core 19.99 to 5.43 s, floor 15.05 to 5.57 s |
| C-receipt-footer | kept (owner review) | per-test evidence above |
| C-receipt-construction | unchanged | construction about 10% of the kind tests, at most 15% for any kind, below the 25% bar |
| C-graph-digest | reverted (no edit) | `Memo.digest` of the whole graph 78.3M reductions, 1.25 s, 76% of the warm call; every sound key must hash every byte, so no cheaper key exists |
| C-exclusions-floor | explained | floor-only witnesses 3707 ms against core-only 2789 ms account for 918 ms of the 9.85 s top-40 difference; the rest is shared tests inside a 6 s run-to-run range under load 11 to 13 (`exclusions-lane-explain.tsv`) |
| C-debugger-remainder, C-bundle-task-property, C-builder-sec04 | unchanged | kept per CONTEXT [Candidates]; no-mutation-signal and listed-not-killing are not evidence to delete |

CPU keep-rule exception (plan 02, C-hex-publish): the prescribed 3-run core CPU median rose from 7.6 to 9.74 s (+28%), which breaches the 10% growth limit, but the host had load 8 to 12 from unrelated processes and individual before and after runs overlapped (before 7.5 to 9.0 s, after 7.36 to 10.29 s). Four interleaved A/B pairs show core CPU median 10.73 to 10.02 s (-6.6%) and floor 9.72 to 9.13 s (-6.1%). The change is kept on the controlled interleaved evidence; the owner accepted it as kept. The hosted effect is unmeasured here.

### Suite wall and module seconds (paired, seed 19001)

| Measure | core base-main | core p20 | floor base-main | floor p20 |
|---|---|---|---|---|
| Finished in | 395.7 s (89.4 s async, 306.3 s sync) | 327.3 s (38.5 s async, 288.8 s sync) | 355.3 s (69.3 s async, 286.0 s sync) | 394.2 s (45.0 s async, 349.2 s sync) |
| HexPublishTest | 55.07 s | 24.55 s | 42.48 s | 28.37 s |
| IntentTest | 18.84 s | 2.19 s | 15.96 s | 2.48 s |
| ReceiptMemoTest | 25.83 s | 23.16 s | 26.22 s | 34.96 s |
| TierSweepExclusionsTest (unedited) | 27.83 s | 34.81 s | 40.31 s | 52.28 s |
| installed-wide acceptance test | 13.37 s | 10.73 s | 11.29 s | 11.16 s |
| saved-settings receipt acceptance test | 11.81 s | 10.68 s | 7.21 s | 7.44 s |

Reading: the two lanes move in opposite directions (core 17.3% faster, floor 10.9% slower), both outside the 3 to 4 percent spread, and the untouched `TierSweepExclusionsTest` moves by +7.0 s on core and +12.0 s on floor and the async phase on core differs by 51 s with no code change in between, so host load dominates. No net suite wall win is claimed on either lane. The module-level reductions that the changed tests show (HexPublishTest -30.5 s core and -14.1 s floor; IntentTest -16.7 s core and -13.5 s floor) are the measured effects; ReceiptMemoTest on floor is +8.7 s on a load swing and cannot carry the footer merge's saving (about 0.6 s).

## Muex

Measured locally at the final tree, one at a time, with `MIX_ENV=test CI=` and reports outside git (`evidence/muex-floors-local.tsv`):

| Module | Floor | Score | Total | Partial | Exit | Status |
|---|---|---|---|---|---|---|
| Fablebook.Bundle.Markup | 100 | 100.0 | 94 (76 killed, 0 survived, 5 invalid, 13 equivalent) | no | 0 | pass |
| Fablebook.Bundle.Redact | 100 | 100.0 | 155 (131 killed, 0 survived, 10 invalid, 14 equivalent) | no | 0 | pass |
| Fablebook.Bundle.Publish | 82 | 82.03 | 158 (105 killed, 23 survived, 11 invalid, 19 equivalent) | no | 0 | pass (0.03 above the floor) |
| Fablebook.HTML.Tokenizer | 100 | | | | | not-run locally (weekly lane only) |
| Fablebook.Controls.Cast | 80 | | | | | not-run locally (weekly lane only) |
| Fablebook.URLState | 80 | | | | | not-run locally (weekly lane only) |

For each of the three passes the report's mutation list length equals its total and every mutation targets the named source, mirroring `test/mutation_floor.exs`, which was not edited and not run whole.

Context: the hosted weekly run of 2026-12-07 aborted at its first floor, Controls.Cast 48.82 below 80 with 52 mutants timed out, so it never reached Markup, Redact or Publish and is no receipt for them. That Cast result stays untriaged here (out of Phase 20 scope; Cast is not changed and its floor is not measured locally). The three passes above are local measurements, not an invariance argument. Publish passes with a margin of 0.03 points, so any later change to publish.ex or its tests deserves a fresh measurement.

## Batching

The hosted run link, the head SHA and the per-leg durations go in the PR description, never in a commit after CI starts. This branch does not run `requirements.mark-complete` or `phase complete` and never changes `.planning/REQUIREMENTS.md`, `.planning/intent/**` or `.planning/references/PHASE-DELIVERIES.json`, because `test/planning/intent_test.exs` is modified (ADR 0021). The SUITE-05 status flip, the Phase 20 delivery receipt and the ROADMAP and STATE completion ride a post-merge docs-only PR (the Phase 19 #149 pattern) that lands before Phase 21 executes.

## Hosted result

Exact head `f2c974d` (PR #150, merge `a5ad039`): all required checks green, run https://github.com/szTheory/fablebook/actions/runs/48425204911. Legs: core 2m39s to 4m54s, floor 2m13s to 5m21s, security 39s, dialyzer 24s; critical path about 5m27s against 5m18s for Phase 19 and the v0.14 median of 4:33. No hosted wall-time win is claimed.
