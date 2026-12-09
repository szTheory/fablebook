---
phase: 19-receipt-memoization-and-cost-profile
plan: 04
source: automated
tested_revision: 8a1aedcbeb522887b9eceaa2d1a19dfc84f6e284
requirements: [SUITE-03, SUITE-04]
status: passed
hosted_run: "https://github.com/szTheory/fablebook/actions/runs/48385071553"
---

# Phase 19 Verification

Every row is `source: automated`. Tested revision `8a1aedc` is the tree the repetition runs executed on; later commits on the branch add only `.planning/**` evidence and this file (no `test/` change). Evidence rows: `evidence/local-runs.tsv`.

## Acceptance map

| Req | Acceptance | Evidence | Result |
|---|---|---|---|
| SUITE-03 | Each distinct receipt verified once per VM; every rejection still reaches the real verifier and is never cached | `test/fablebook/receipt_memo_test.exs` (14 tests: verify-once, warm `assert_receipt!`, lock-digest load once, key composition, foreign-entry independence, accepted/rejected order test). Mutation proofs from 19-02 (constant digest 16 failures, key without lock digests 1, unmemoized verifier 5, cached rejection 9). 20 consecutive core runs of the seven receipt and memo files, seeds 19101 to 19120, each exit 0, "Result: 120 passed, 2 excluded"; 5 floor runs, seeds 19201 to 19205, each exit 0, "122 tests, 0 failures, 2 excluded" | pass, with the order deviation below |
| SUITE-04 | Before and after cost, ranked profile, blind-spot review | `evidence/receipt-cost.tsv` (warm `assert_receipt!` core 6.60 s to 1.19 s, 356.0M to 103.2M reductions; floor 6.53 s to 1.35 s, 329.5M to 94.6M), `evidence/slowest-*.tsv`, `evidence/muex-blind-spots.tsv`, `evidence/candidate-trims.tsv`, the Phase 19 section of `.planning/CI-PERFORMANCE.md`. No suite wall-time win is claimed (19-03: the focused file costs about what the memo saves) | pass |

## Commands and observed results

| Command | Result |
|---|---|
| Scope gate (committed vs origin/main, tracked-dirty, untracked) | only `test/fablebook/receipt_memo_test.exs`, `test/support/installed_otp.ex`, `test/support/sweep_evidence.ex` and `.planning/**`; nothing under `test/contract/`, `lib/`, `docs/`, `.github/`, `bin/`, `mix.exs` |
| `git status --porcelain --untracked-files=all` before runs | empty |
| `bin/lane core test test/planning --warnings-as-errors` | 55 passed (no refresh needed; stop rule not triggered) |
| `mix format --check-formatted` | exit 0 |
| `MIX_ENV=test mix compile --warnings-as-errors` | exit 0 |
| `mix credo --strict` | exit 0, "found no issues" (73 checks, 118 files) |
| `mix xref graph --format cycles --label compile-connected --fail-above 0` | exit 0, "No cycles found" |
| `bin/lane core doctor` / `bin/lane floor doctor` | verified: Elixir 1.20.4 / OTP 29.1.2 and Elixir 1.18.5 / OTP 27.3.4.9 |
| 20 x `bin/lane core test <seven files> --warnings-as-errors --trace --seed N` | 20 of 20 exit 0, 20 distinct seeds, 120 passed, 2 excluded each, about 190 to 212 s each |
| 5 x `bin/lane floor test <seven files> ...` | 5 of 5 exit 0, 5 distinct seeds, 122 tests, 0 failures, 2 excluded each |
| 3 extra core runs, one scheduler (`ELIXIR_ERL_OPTIONS="+S 1:1"`) and permuted file arguments, seeds 19121 to 19123 | 3 of 3 exit 0, 120 passed each (two ran the focused module `mixed`, one `focus-first`) |
| Grep gates from 19-02: `Memo.fetch` and `:installed_receipt` counts in `installed_otp.ex` (1, 1), `Memo.fetch` in `sweep_evidence.ex` (1), `variant` in the focused file (0), tag-wide count pattern (0) | all as expected |

Seven files: receipt_memo, test_memo, debugger_settings_memo, tier_sweep, tier_sweep_saved_settings, tier_sweep_acceptance, tier_sweep_exclusions.

## Deviation: the storers-first module order was not reachable

The plan asked for at least 3 runs in which the focused module runs after the modules that store other valid receipts (`InstalledOtpReceiptTest`, `TierSweepExclusionsTest`). All 20 default core runs, and the 5 floor runs, ran `Fablebook.ReceiptMemoTest` before both (`focus-first`). ExUnit does not reorder synchronous modules by seed: a `--dry-run` over seeds 19101 to 19104 and over two permutations of the file arguments gave one identical module order, set by load order (`TierSweepExclusionsTest` registers last). Extending to 40 seeds therefore cannot change the result, and it was not done. With one scheduler and a permuted argument list the focused module ran after `InstalledOtpReceiptTest` and `TierSweepSavedSettingsTest` but still before `TierSweepExclusionsTest` (`mixed`, 2 runs, both green). The fully storers-first order is `not-run`, not `pass`. The per-receipt property it was meant to cover is asserted deterministically by the foreign-entry and order tests in `receipt_memo_test.exs`, which count entries by the receipt's own content digest, so the result does not depend on which module ran first. The plan's row gate for 3 storers-first rows is unmet and is reported to the orchestrator.

## Adverse-control audit

Each control reaches the real verifier through `receipt_memo_test.exs` and is never cached (`assert stored(altered) == 0`); none of these tests was edited by this phase and no contract test exists in the diff. Rejection reasons: wrong lane `receipt_lane`; wrong lock digest `receipt_lock_identity`; duplicate beam `receipt_beam_records`; missing beam `receipt_source_records`; wrong total `receipt_metrics`; broken link `receipt_links`; bad footer `receipt_footer`. The saved-settings rejections stay in `tier_sweep_saved_settings_test.exs` and `tier_sweep_acceptance_test.exs` (unmodified); the order test (rejected, accepted, rejected, accepted) proves a rejected input is never cached and a corrected input passes before and after.

## Muex

Weekly floors for Markup, Redact, Publish, Tokenizer, Cast and URLState are `not-run` locally for this change. The local run over the unfloored Bundle modules (19-03) is the blind-spot review. Observation for the owner: the weekly hosted run of Monday 2026-12-07 (run 47756621457, head `cf6dbcc`, before any Phase 19 change) concluded failure at "Run the mutation floors"; the later daily runs (47978487927, 48221234992) succeeded with that step skipped. That failure predates this PR and is not triaged here.

## Residual cost and Phase 20 handoff

Ranked candidate trims are in `evidence/candidate-trims.tsv`: `tier_sweep_debugger_remainder_test` (core 41.6 s), `hex_publish_test` (34.1 s), `tier_sweep_exclusions_test` (27.8 s), the focused file itself (23.6 s, cheaper altered-receipt construction, never fewer rejection kinds), the whole-graph `Memo.digest` that remains inside the ownership fingerprint of each warm `assert_receipt!` (about 1 s per call), `planning/intent_test`, and two listed-not-killing property tests.

## ADR 0021

No contract test was edited. The implementation edited is `test/support/installed_otp.ex` and `test/support/sweep_evidence.ex`; the new test is `test/fablebook/receipt_memo_test.exs`.

## Batching

Hosted run link and per-leg durations go in the PR description. The CI-PERFORMANCE.md hosted row and the SUITE-03/04, ROADMAP and STATE status flips ride the Phase 20 PR or the orchestrator's completion step, so this PR needs no follow-up commit.

## Hosted result

Exact head `bb04ac5` (PR #147, merge `3a1bf96`): all required checks green, run https://github.com/szTheory/fablebook/actions/runs/48385071553. Critical path 5m18s (core 3); core 2m37s to 5m18s, floor 3m11s to 4m14s, security 33s, dialyzer 27s. The storers-first row gate stays `not-run` as recorded above; status is `passed` because SUITE-03 and SUITE-04 acceptance holds.
