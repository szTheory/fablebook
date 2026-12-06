# Phase 16 evidence: pre-split TierSweepTest baseline

Baseline of `test/contract/tier_sweep_test.exs` taken before any code moves. Pre-split commit `2213dbfb8724450b58e22769335ae2452635b2fb`; file blob `886efeec7f559b190b5b008762c1055bf86d1acf`. The tree at baseline time was identical to that commit for `test/`, `lib/`, `mix.exs` and `mix.lock`.

Environment: `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2 MIX_ENV=test`. Commands run from the repository root.

## Files and commands

| File | Produced by |
|------|-------------|
| `parity.exs` | lister, no test is run |
| `parity-before.tsv` | `mix run --no-start .planning/phases/16-split-tiersweeptest/evidence/parity.exs OUT test/contract/tier_sweep_test.exs` |
| `bodies.exs` | AST hash tool, plain `elixir` (parse only) |
| `bodies-before.tsv` | `elixir bodies.exs rows OUT --group TierSweep=Fablebook.Contract.TierSweepTest --whole Fablebook.Test.DebuggerPendingOwnership,Fablebook.Test.ExternalTransformEvidence,Fablebook.Test.ParserTokenizerEvidence test/contract/tier_sweep_test.exs` |
| compare | `elixir bodies.exs compare BEFORE AFTER [--changed KEY]... [--added PREFIX]...` (keys use `\t` for tab) |
| `suite-counts-before.tsv` | `mix test --dry-run --include prod_guard --include release --include floor --include core`, reduced to `file<TAB>count` plus `TOTAL` |
| `baseline-core-times.tsv` | `mix test test/contract/tier_sweep_test.exs --trace --warnings-as-errors` (serial, core lane) |

Allowed changed keys after the split (recorded in Plan 16-02): the `H` key of `original_identity_ledger!/0`, the `M` key of `Fablebook.Test.DebuggerPendingOwnership` (added `@moduledoc false`), and the `M` and `H lane_record/1#1` keys of `Fablebook.Test.ExternalTransformEvidence`. Reason for the last two: Elixir 1.20 infers the literal non-empty `lane_differences` list across the new compile unit and flags the pre-existing always-true `!= []` assertion; the list is wrapped so the inference is unchanged in meaning. Any other changed key fails compare.

After the split, rows mode uses `--group TierSweep=Fablebook.Test.TierSweepSupport`. `split.exs` (Plan 16-02) reads the pre-split file from git, never from the working tree. Scratch copies, mutants and raw logs are not committed.

## Results

- `parity-before.tsv`: 109 rows, sha256 `9e32843afeb20faad9e59419e978f0a5baff21c49a481525c9f43e15d1111792` (TierSweepTest 76, InstalledOtpReceiptTest 13, GeneratorDispatchCoreEvidenceTest 8, ParserTokenizerEvidenceTest 8, ExternalTransformEvidenceTest 4). Test names are unique across the file. A second run is byte-identical. Removing one `@tag` changes exactly 1 row.
- `bodies-before.tsv`: `T` 109, `H` TierSweep group 379, `A` TierSweep group 102, `M` 3 (plus per-module `H` and `A` rows for the small modules). A second run is byte-identical; self-compare exits 0.
- Negative controls for compare (throwaway copies, deleted): a body edit plus a helper edit gives exactly 2 changed keys, exit 1 with no or one allowance and exit 0 with both; an allowance for an unchanged key exits 1; a dropped test exits 1 under every allowance; a renamed test exits 1 even with a matching `--added`; an added `defp` exits 1 until a covering `--added` prefix is given.
- `suite-counts-before.tsv`: `TOTAL` 1055, `test/contract/tier_sweep_test.exs` 109.
- Core timing run: `Result: 107 passed, 2 excluded`, `Finished in 264.3 seconds`. Counting convention: the 109-test set is the 107 run plus the 2 excluded (`:floor`-only EX-010 tests), so excluded tests are inside the 109 and outside the 107. `baseline-core-times.tsv` lists 107 timed rows, the 2 excluded rows with `-` and `excluded`, and a `SUMMARY` row. Count of `warning:` lines in the full core output: 0. Floor was not run (`not-run`); the floor line `109 tests, 0 failures, 2 excluded` is copied from the Phase 15 floor summary.
- Baseline warning: running the lister prints one Elixir 1.20 type warning from `ExternalTransformEvidenceTest` (`tier_sweep_test.exs:802`) that `mix test` does not show. Not fixed.
