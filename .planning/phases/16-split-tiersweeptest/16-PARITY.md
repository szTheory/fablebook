# Phase 16 parity record: TierSweepTest split

Pre-split commit `2213dbfb8724450b58e22769335ae2452635b2fb`, file blob `886efeec7f559b190b5b008762c1055bf86d1acf` (`test/contract/tier_sweep_test.exs`). Environment for all commands: `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2 MIX_ENV=test` unless the floor lane is named. Commands run from the repository root, serially.

## Module map

76 tests of `Fablebook.Contract.TierSweepTest` now live in four modules, each `use Fablebook.Test.TierSweepCase, async: false`:

| Module | File | Tests |
|--------|------|------:|
| `Fablebook.Contract.TierSweepSavedSettingsTest` | `test/contract/tier_sweep_saved_settings_test.exs` | 6 |
| `Fablebook.Contract.TierSweepDebuggerRemainderTest` | `test/contract/tier_sweep_debugger_remainder_test.exs` | 11 |
| `Fablebook.Contract.TierSweepAcceptanceTest` | `test/contract/tier_sweep_acceptance_test.exs` | 4 |
| `Fablebook.Contract.TierSweepExclusionsTest` | `test/contract/tier_sweep_exclusions_test.exs` | 55 |

76 = 6 + 11 + 4 + 55. The 33 small-module tests stay in `test/contract/tier_sweep_test.exs`, unchanged: generator dispatch 8, external transform 4, parser tokenizer 8, installed OTP receipt 13. 76 + 33 = 109.

`split.exs verify --layout four` prints `76/76 text-identical` (each test, with its `@tag` lines, is text-identical to the pre-split chunk) and the membership counts above. `split.exs generate --layout four` run twice leaves `git status --porcelain` unchanged and `test/support` untouched.

A loaded-module check (`ExUnit.Server.take_async_modules/1` and `take_sync_modules/0` after `Code.require_file` of the four files plus a throwaway module declared `async: true`) listed the throwaway module as async and all four modules as sync; the throwaway file was deleted.

## Parity (name, tags, tmp_dir flag)

- `parity-before.tsv` sha256 `9e32843afeb20faad9e59419e978f0a5baff21c49a481525c9f43e15d1111792`
- `parity-after.tsv` sha256 `cd7ef13e4ec4762c8bb40fe1bec97df63345fb1b2cd060379ce418e2af55474f` (differs only in the module column)
- `diff <(cut -f2- parity-before.tsv | sort) <(cut -f2- parity-after.tsv | sort)` prints nothing.
- Module column after: 6, 11, 4, 55 plus 8, 4, 8, 13; 109 rows.
- Per-tag-entry counts (40 distinct entries) are identical before and after (`cmp` of the two count tables is silent).
- `tmp_dir` flag: 6 `true`, 103 `false`, before and after.
- Floor load check: `MIX_ENV=test bin/lane floor mix run --no-start .planning/phases/16-split-tiersweeptest/evidence/parity.exs <scratch>/parity-floor.tsv <five files>` printed `109 tests, 8 modules` on Elixir 1.18.5 / OTP 27.3.4.9, and the TSV is `cmp`-identical to `parity-after.tsv`.

Commands: `mix run --no-start .planning/phases/16-split-tiersweeptest/evidence/parity.exs .planning/phases/16-split-tiersweeptest/evidence/parity-after.tsv <the five files>`.

## Bodies

`bodies-before.tsv` sha256 `cc92723c68385e89f3655c856d0045ef91c8ea9c360886338b70dc3cb0f8c0c8`; `bodies-after.tsv` sha256 `a3164ccc5bcf533c4784a55ee413b4f96dee1f9ef1e6677027443f5017acbfeb`. After: `T` 109, `H` 439, `A` 155, `M` 3.

```
elixir .planning/phases/16-split-tiersweeptest/evidence/bodies.exs rows .planning/phases/16-split-tiersweeptest/evidence/bodies-after.tsv \
  --group TierSweep=Fablebook.Test.TierSweepSupport \
  --whole Fablebook.Test.DebuggerPendingOwnership,Fablebook.Test.ExternalTransformEvidence,Fablebook.Test.ParserTokenizerEvidence \
  <the five test files> test/support/{debugger_pending_ownership,external_transform_evidence,parser_tokenizer_evidence,tier_sweep_support}.ex
elixir .../bodies.exs compare bodies-before.tsv bodies-after.tsv \
  --changed 'H\tFablebook.Test.ExternalTransformEvidence\tlane_record/1#1' --changed 'H\tTierSweep\toriginal_identity_ledger!/0#0' \
  --changed 'M\tFablebook.Test.DebuggerPendingOwnership' --changed 'M\tFablebook.Test.ExternalTransformEvidence' \
  --added 'A\tTierSweep\tcompile#1' --added 'H\tTierSweep\tsetup_graph/0' --added 'H\tTierSweep\tattribute/1#' --added 'A\tFablebook.Contract.TierSweep'
```

`compare` exits 0 and all 109 `T` rows equal. Removed rows: none. Allowed changes: exactly four changed keys from three body edits, and the added `attribute/1` clauses, `setup_graph/0`, the `@compile` attribute and the per-module attribute bindings.

Negative controls (throwaway copies, deleted): dropping two of the four `--changed` keys exits 1; dropping the `setup_graph` and `compile` added prefixes exits 1; a mutated `T` hash exits 1; a removed `T` row exits 1.

### The three body edits and four changed keys

1. `original_identity_ledger!/0`, key `H TierSweep original_identity_ledger!/0#0`. The helper read its own file; it now reads the support file that holds it:

   ```diff
   -    current_source = File.read!(Path.join(root, "test/contract/tier_sweep_test.exs"))
   +    current_source = File.read!(Path.join(root, "test/support/tier_sweep_support.ex"))
   ```

2. `Fablebook.Test.DebuggerPendingOwnership`, key `M Fablebook.Test.DebuggerPendingOwnership`. `@moduledoc false` is added as the first body line (support modules are `@moduledoc false` by convention):

   ```diff
    defmodule Fablebook.Test.DebuggerPendingOwnership do
   +  @moduledoc false
   +
      alias Fablebook.Test.DebuggerSettings
   ```

3. `Fablebook.Test.ExternalTransformEvidence`, keys `M Fablebook.Test.ExternalTransformEvidence` and `H Fablebook.Test.ExternalTransformEvidence lane_record/1#1`. `lane_differences` is wrapped in `Enum.to_list/1`; both strings and their order are unchanged:

   ```diff
   -      lane_differences: [
   -        "BER and PER record/map emission ...",
   -        "PER record generation calls list_to_atom ..."
   -      ]
   +      lane_differences:
   +        Enum.to_list([
   +          "BER and PER record/map emission ...",
   +          "PER record generation calls list_to_atom ..."
   +        ])
   ```

   Reason, recorded verbatim: "Elixir 1.20 infers the literal non-empty `lane_differences` list across the new compile unit and flags the pre-existing always-true `!= []` assertion; the list is wrapped so the inference is unchanged in meaning." The assertion itself is vacuous before and after and is not touched, because that would edit a test body.

## Partition simulation

Sequential `MIX_TEST_PARTITION=p mix test --partitions N --dry-run --include prod_guard --include release --include floor --include core`, one run at a time (about 6 s each). Full per-file table: `evidence/partitions.tsv` (columns N, leg, file, zero-based sorted index among the 57 test files, predicted, actual, tests on that leg). Tier-sweep files sorted indices: acceptance 18, debugger_remainder 19, exclusions 20, saved_settings 21, test 22.

| N | Leg | Tests | Tier-sweep files on the leg (tests) |
|---|-----|------:|-------------------------------------|
| 2 | 1 | 481 | acceptance (4), exclusions (55), test (33) |
| 2 | 2 | 574 | debugger_remainder (11), saved_settings (6) |
| 3 | 1 | 247 | acceptance (4), saved_settings (6) |
| 3 | 2 | 454 | debugger_remainder (11), test (33) |
| 3 | 3 | 354 | exclusions (55) |
| 4 | 1 | 296 | exclusions (55) |
| 4 | 2 | 209 | saved_settings (6) |
| 4 | 3 | 185 | acceptance (4), test (33) |
| 4 | 4 | 365 | debugger_remainder (11) |

Results:
- Predicted file set (`index % N == leg - 1` over `find test -name '*_test.exs' | LC_ALL=C sort`) equals the actual dry-run file set for all nine legs.
- File-level disjointness: no file appears on two legs for N = 2, 3, 4 (57 files each time). Line-level duplicates (25 `file:line` pairs, from generated tests sharing a line) occur identically in the unpartitioned listing.
- The union of legs, sorted line by line, is `cmp`-identical to the unpartitioned dry run (1055 tests) for every N.
- Per-file counts equal `suite-counts-before.tsv` for every file except the five tier-sweep files, which sum to 109 (4 + 11 + 55 + 6 + 33); total 1055.
- At N = 4 the four large files sit on four distinct legs (3, 4, 1, 2 for acceptance, debugger_remainder, exclusions, saved_settings).
- The leg table is a snapshot: a test file added or renamed before `tier_sweep_acceptance_test.exs` in sort order shifts the residues; Phase 17 must record measured legs.

Helper placement: `grep -rlE '^defmodule Fablebook\.Test\.(DebuggerPendingOwnership|ExternalTransformEvidence|ParserTokenizerEvidence|TierSweepSupport|TierSweepCase) ' test` lists only the five `test/support` files.

## Pin and Phase 17 handoff

Pin: `test/contract/ci_shape_test.exs` (plan 16-04, tests only; no `lib/`, `.github/`, `mix.exs` or fixture change).

Why the count is written in the workflow: `mix ci --partitions N` needs no `mix.exs` change because Mix appends trailing alias arguments to the last alias step only. The partition index is read only from `MIX_TEST_PARTITION`; the count cannot come from the environment.

Accepted forms (N from 2 to 99, no leading zero):
- core job: `run: mix ci` or `run: mix ci --partitions N`.
- floor job (checked when the job exists): `run: mix test --warnings-as-errors --include prod_guard`, with or without `--partitions N`.
- a partitioned job (either lane) must have exactly one matching test step, a `strategy` key, a `matrix:` line, exactly one `partition: [1, 2, ..., N]` flow list, exactly one `MIX_TEST_PARTITION: ${{ matrix.partition }}` line in the job and no other `MIX_TEST_PARTITION:` line. `name:` may be unset or start with the job id. An `if:` on a non-test step (for example gating `bin/verify_operator_host` on `matrix.partition == 1`) is allowed.
- an unpartitioned job may carry no `partition:` line.

Rejected forms (each has a negative control that fires only its own rule): `mix test`, `mix test --partitions N`, `--partitions 1`, `04`, `100`, `4x`, extra flags, a stray `--` separator, a deleted run line; on floor a wrong command or a dropped `--include prod_guard`; on both lanes a short, long, descending or unspaced matrix list, a missing env line, an env line reading another matrix key, `exclude:`, `include:`, a job-level `if:`, an `if:` on a matching test step, a second `- partition:` entry, a scalar or block-list `partition`, a matrix list without the flag, a duplicated matching test step, a constant `MIX_TEST_PARTITION` line, and a job `name:` that does not start with the job id.

Not pinned: `fail-fast`, the lint steps `mix ci` repeats on every leg, the floor compile steps, and any gate for a skipped leg beyond the existing `ci-gate` rule. The 250-line limit stays enforced by the existing rule against the real file in Phase 17's own PR.

Phase 17 edits `.github/workflows/ci.yml` only and needs no test edit: both lanes are pinned here, and every new test builds its proof from `base.yml` and synthetic text (the only real-file uses are the existing all-rules assertion and a read-only check that job ids `core`, `floor`, `ci-gate` exist and the gate needs `core` and `floor`), so each passes on today's workflow and on Phase 17's.

Handoff for Phase 17:
1. The floor command stays exactly as today, `mix test --warnings-as-errors --include prod_guard`, with `--partitions N` appended and nothing else. "Release include" in the ROADMAP and CIPATH-04 means core's `mix ci` alias (`--include prod_guard --include release` in its last step), not a flag on the floor line.
2. Required-check names: keep the job ids `core` and `floor`; name legs `core (${{ matrix.partition }})` and `floor (${{ matrix.partition }})` or leave `name:` unset (the pin rejects any other leg name). Read the real check-run names from the first hosted run before touching branch protection or the agent-merge rule. Amend the ADR 0017 agent-merge wording to "all N legs present and green plus ci-gate". Change the CI-PERFORMANCE recompute query to select jobs by `startswith("core")` and `startswith("floor")` and take the maximum over legs as the job duration. Not done in this plan: ADR 0017 and the intent files are untouched.

Mutation self-check (local, temporary edits, all reverted; `git diff --quiet HEAD` clean afterwards):
- prefix predicate (`run: mix ci` prefix match): 7 core step controls fail.
- matrix rule returning nothing: 39 control tests fail (every matrix control on both lanes plus the no-matrix tuple).
- range widened to accept 1: the core and floor `--partitions 1` controls fail.
- forbidden-form checks removed (and list/env equality weakened to membership): 22 controls fail (exclude, include, job and step `if:`, extra `- partition:`, stray list, duplicate step, constant env, name prefix); the exact-list controls still pass.
- `if:` ban widened to every step: the Phase 17-shaped positive control fails.
- floor step rule removed: all 5 floor step controls fail.
