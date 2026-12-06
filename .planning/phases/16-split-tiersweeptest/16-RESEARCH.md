# Phase 16: Split TierSweepTest - Research

**Researched:** 2026-12-05
**Domain:** ExUnit file/module splitting, `mix test --partitions`, CI shape contract pin (test-only phase, CIPATH-03)
**Confidence:** HIGH (every number below was measured or read from source this session; Phase 17 YAML form is a recommendation)

Scratch evidence (not committed): `$S` = `/private/tmp/claude-501/s/964306581996/scratchpad/p16`. Files: `analyze.exs`+`tier.json` (AST inventory), `deps.py`, `tests.json`, `inventory.tsv` (76 tests: group, line, core s, floor s, tags), `group_closures.json`, `parity.exs`, `parity-before.tsv` (sha256 `9e32843afeb20faad9e59419e978f0a5baff21c49a481525c9f43e15d1111792`, 109 rows), `part2.py` (partition model), `split_cost.exs`. Plan 01 should copy the scripts it needs into the phase directory.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Split shape: the module becomes three or four test modules grouped by what the tests exercise (the existing `@tag` families such as `cn001`, `cn004`, `cn006`, `guard_aggregate_reconciliation`, and the debugger and installed-wide groups), balanced by measured per-test time from the Phase 15 profile so the largest module is no more than about a third of the total. Research confirms the grouping from a tag, helper and per-test-time map.
- Each new module is `async: false`, keeps its tests' bodies byte-for-byte (only the module they sit in changes), and is its own file under `test/contract/` so `mix test --partitions` can place whole files on different legs. The other small modules already in the file (`DebuggerPendingOwnership`, `GeneratorDispatchCoreEvidenceTest`, `ExternalTransformEvidence*`, `ParserTokenizerEvidence*`, `InstalledOtpReceiptTest`) stay where they are unless research shows they must move to keep ownership clear.
- No test is deleted, renamed in a way that loses its identity, skipped or excluded. Parity is proven by a before and after comparison of the full list of test names (module plus test name) and tags for the whole file, and a count comparison per tag.
- Shared helpers: the 379 private helpers and the module attributes that more than one new module needs move into one or two support modules under `test/support` (public `def`, `@moduledoc false`), or into an ExUnit case template that each new module `use`s. Research decides between the two.
- The `setup_all` (graph build plus `GuardAggregateEvidencePaths.install_legacy_read_aliases!`) moves into the shared case template or support function so each module builds its graph once and removes its aliases in `on_exit`.
- `async: false` stays everywhere because the alias install writes into the live `.planning` tree.
- Pin: `core_mix_ci` must accept the form Phase 17 will use and still reject every wrong form (`mix test`, a missing `run:` line, a dropped step). If `run: mix ci` stays literal the pin may stay as is and the phase records why. In-memory negative controls follow the existing `@mutations` list style.
- Delivery: one PR (split, support, parity check, pin) touching `test/**` and `.planning/**` only (ADR 0021); then a closeout PR with receipt, verification, learnings.

### Claude's Discretion
The names and boundaries of the new modules and support modules, the exact grouping, the parity-check mechanism (a script under `bin/` or a one-off recorded comparison), and how the pin accepts the partition-ready form. The glossary words apply.

### Deferred Ideas (OUT OF SCOPE)
- The partition matrix, the floor timeout literal, `ci-gate` leg handling and the measured critical path (Phase 17).
- Memoizing `assert_receipt!` internals (`verify_receipt_lines!`) if the post-split profile still shows them.
- Replacing the wall-clock `RedactTest` and `CatalogPerformanceTest` assertions with deterministic proxies (ADR 0015), recorded for the Owner.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CIPATH-03 | `TierSweepTest` split into 3-4 modules, same tests, `async: false`, pin accepts partition-ready core command | Grouping table, helper layout, partition table, pin design, parity design below |
| CIPATH-04 | Phase 17 matrix (not this phase) | Pin + Phase 17 handoff form (section Pin design) |
</phase_requirements>

## Project Constraints (from CLAUDE.md)
- Contract tests are never edited in the same PR as `lib/**` or `.github/**` (ADR 0021). Adding (A) a file under `test/contract/` is allowed; modifying (M) one is not, if `.github/**` also changes. [VERIFIED: docs/adr/0021-delivery-rules.md:24 `| \`test/contract/**\` | \`lib/**\` and \`.github/**\` |`]
- Never lower a gate; no test deleted/skipped/excluded; no PII or absolute home paths in git (write `~/`); idiomatic minimal code, no comments restating code.
- Copy-paste beats a new dependency: this phase adds no dependency.
- Before hosted CI run cheap checks first; one PR per phase ends in a merged green PR on the exact reviewed head; end the flow with the next command.
- Named Docker resources etc. not applicable (no Docker).

## Summary

`Fablebook.Contract.TierSweepTest` is lines 1382-19360 of `test/contract/tier_sweep_test.exs`: 76 tests (not 73; ROADMAP's 73 is stale), one `setup_all`, no `@moduletag`, 379 `defp` clauses (270 distinct name/arity), 100 distinct module attribute names set in 102 `@attr` forms. Physical layout [VERIFIED: `$S/analyze.exs`]: attributes 1399-5100, `setup_all` 5089, then tests and `defp`s interleaved from 5105 to 19359. The whole file has 109 tests in 5 modules [VERIFIED: `$S/parity-before.tsv`].

Four modules balance well: largest is 31.9 % of tier-sweep core time (45.3 of 141.9 s) and 29.6 % on floor. Three modules cannot (a merged acceptance+exclusions module would be 40 %). The shared-helper decision is **public `def` functions plus all attributes in ONE support module (`import`ed), and a thin `ExUnit.CaseTemplate` that only injects `import`, the `BannedCalls` load guard, and `setup_all`**. This keeps test bodies byte-for-byte (helper calls and `@attr` reads unchanged) and compiles 379 clauses once, not four times. Three non-test helper modules defined inside the test file (`DebuggerPendingOwnership`, `ExternalTransformEvidence`, `ParserTokenizerEvidence`) MUST move to `test/support`, because partitioned legs load only their own files and the moved helpers call them.

The pin needs a change: `mix ci --partitions N` works with `run: mix ci` shape because Mix appends trailing alias arguments to the last alias step only (verified in source and with a scratch project), while the partition number comes from `MIX_TEST_PARTITION`. No `mix.exs` change is needed and the `@ci_test_step` alias pin stays intact. Because Phase 17 edits `.github/**`, it cannot modify `ci_shape_test.exs` (ADR 0021), so this phase must land the exact accepted form and a matrix-completeness rule.

**Primary recommendation:** Name the four files `tier_sweep_{acceptance,debugger_remainder,exclusions,saved_settings}_test.exs` (sorted order makes `acceptance` share a leg with the heaviest unrelated files at N=4), put attrs+helpers in `Fablebook.Test.TierSweepSupport`, prove parity with a compile-and-introspect TSV diff plus an AST body-equality check, and accept exactly `run: mix ci` or `run: mix ci --partitions N` with a complete `partition: [1, ..., N]` matrix.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Test grouping and file placement | `test/contract/*.exs` | - | `mix test --partitions` assigns whole files |
| Shared helpers, data tables, graph build | `test/support/*.ex` (compiled via `elixirc_paths(:test)`) | - | compiled once; [VERIFIED: mix.exs:40 `defp elixirc_paths(:test), do: ["lib", "test/support"]`] |
| Graph build / alias install per module | CaseTemplate `setup_all` | support function | each module needs the graph; `on_exit` removes aliases |
| CI shape pin | `test/contract/ci_shape_test.exs` + `test/fixtures/ci_shape/base.yml` | - | in-memory mutations of the fixture |
| Partition arithmetic | Mix (`Mix.Tasks.Test`) | CI env `MIX_TEST_PARTITION` | not ours; read-only fact |

## Standard Stack

None new. ExUnit (`ExUnit.Case`, `ExUnit.CaseTemplate`) of Elixir 1.20.4 / 1.18.5, existing `Fablebook.Test.*` support modules, existing `Fablebook.Test.Memo`. No dependency, no ADR needed. **Package Legitimacy Audit:** not applicable (no packages installed).

## 1. Inventory (Q1)

Full per-test table (group, line, core s, floor s, needs-graph, tags, name): `$S/inventory.tsv`. Source of times: Phase 15 after-profiles `p15-after-core.txt` / `p15-after-floor.txt` (parsed by `$S/prof.py`; core 141.9 s, floor 187.0 s for the 76 tests; core whole-file wall 242.9 s, so about 93 s is setup_all, load and trace printing, not attributable per test). Tag families [VERIFIED: `$S/tier.json`]: `guard_aggregate_reconciliation` 12 (+ `_preflight`, `_records` 3, `_bundle`, `_sources`, `_callers`), `debugger_remainder_ownership` 11, `timeout: 180_000` 8, `tmp_dir` 6, `audit_readiness` 5, `debugger_remainder_inventory` 4, `cn001` 4, `cn004` 4, `cn002/cn003/cn006` 2 each, `core` 2, `floor` 2, `saved_settings_audit` 2, `inets_trace_integration` 2, and 20 singleton tags. Exclusion tags: `:core` and `:floor` on lines 10098, 10446 (core) and 10191, 10307 (floor). No `@moduletag`. One `setup_all` at line 5089:

```elixir
setup_all do
  graph = build_graph()
  phase_evidence_aliases = GuardAggregateEvidencePaths.install_legacy_read_aliases!()
  on_exit(fn -> GuardAggregateEvidencePaths.remove_legacy_read_aliases!(phase_evidence_aliases) end)
  {:ok, graph: graph}
end
```

Measured costs [VERIFIED: commands run this session]: compile+load of the whole file 21.6 s (`$S/ctime.exs`, 3.2 MB beam); `mix test test/contract/tier_sweep_test.exs:5571` (one 0.3 s test) takes 46.8 s real, so setup_all is about 22 s on this machine (CONTEXT's figure holds) with a 3.5 GB peak. Graph is a 554 MB term (15-LEARNINGS.md).

**Helper dependency map** (`$S/deps.py`, `$S/group_closures.json`; call graph over `Code.string_to_quoted`, pipes unpiped, captures and default arities handled). 282 reachable name/arity entries (270 definitions plus default-arity aliases). Reachability by group, where S = `setup_all` closure:

| Reached from | Helpers | Notes |
|---|---|---|
| only `exclusions` | 199 | the call-name, EX, guard-aggregate machinery |
| only S (graph build) | 33 | `build_graph/0,1`, `discover`, inventory records |
| S + exclusions | 14 | |
| S + acceptance + exclusions | 10 | |
| acceptance only / saved_settings only | 20 / 2 | `debugger_remainder` owns none |
| acceptance+saved_settings / acceptance+exclusions | 2 / 2 | |

Helpers used by tests in more than one candidate group (14): `covered?/3, debugger_graph_candidates/1, disposition/4, dispositions/4, do_walk/4, exact_mfa_exclusion_reason/2, exclusion_match?/3, exclusion_reason/3, known_reason/1, parse_only?/1, reach/3, rewrite_settings_meta_receipt/2, undisposed/4, walk/2`; plus the 57-function `setup_all` closure shared by all four. 82 distinct helpers are called directly from test bodies (`original_identity_ledger!/0` from 23 tests).
Attributes: 100 names; 66 only `exclusions`, 14 only `acceptance`, 5 are reached from all groups plus S (`exclusions` among them). Attributes read **directly in test bodies** (these need an `@attr` line in each test module): saved_settings `debugger_baseline_active_modules, exclusions, saved_settings_expected_exclusion_matches`; debugger_remainder `debugger_remainder_guard_mfas, exclusions`; acceptance `debugger_active_modules, debugger_audit, debugger_expected_family_mfas, debugger_explicit_roots, debugger_selected_file_mfa, escript_debug_exclusion, escript_debug_mfa, escript_debug_source_assertions_by_lane, exclusions`; exclusions `boundary_exclusions, call_name_exclusions, cn006_expected_matches_by_lane, creator_audit, creator_expected_lanes, ct_make_audit, ct_make_expected_mfas, ct_make_source_by_lane, elixir_apps, exclusions, floor_roots, leex_expected_mfas, leex_source_assertions_by_lane, logger_family_specs`.

Order-dependent attributes [VERIFIED: tier_sweep_test.exs:2279,2572,2864,5100]: `@debugger_core_source` is set at 2279 then redefined from itself at 2572; `@exclusions` is set at 2864 then `@exclusions @exclusions ++ [@escript_debug_exclusion]` at 5100. There is no `accumulate: true` or `register_attribute` in the file. All 102 `@attr` forms end at line 5100 and every `defp` starts at 5344 or later, so every helper and test sees final values. Rule: move the attributes (1399-5100) verbatim and in order into the support module, with every `defp` after them; expose the final value through an accessor placed after the last attribute.

## 2. Grouping into four modules (Q2)

Membership (by current file line; `exclusions` takes all remaining tests):

| Module (file) | Tests | Core s (share) | Floor s (share) | Lines |
|---|---|---|---|---|
| `Fablebook.Contract.TierSweepSavedSettingsTest` (`tier_sweep_saved_settings_test.exs`) | 6 | 39.4 (27.8 %) | 50.6 (27.1 %) | 7039, 7064, 7129, 8388, 8416, 8535 |
| `Fablebook.Contract.TierSweepDebuggerRemainderTest` (`tier_sweep_debugger_remainder_test.exs`) | 11 | 45.3 (31.9 %) | 55.3 (29.6 %) | 7368, 7484, 7611, 7799, 7838, 7918, 7927, 7994, 8072, 8144, 8175 |
| `Fablebook.Contract.TierSweepAcceptanceTest` (`tier_sweep_acceptance_test.exs`) | 4 | 28.1 (19.8 %) | 33.2 (17.8 %) | 8593, 8685, 8852, 9137 |
| `Fablebook.Contract.TierSweepExclusionsTest` (`tier_sweep_exclusions_test.exs`) | 55 | 29.1 (20.5 %) | 47.9 (25.6 %) | all other lines, 5105-12149 (guard aggregate, audit readiness, CT, CN-001..006, EX-xxx, inets traces, barrier/exclusion checks) |

Sums equal 141.9 s core and 187.0 s floor. Tag preservation: `--only debugger_remainder_ownership` still spans two files (8416 sits in saved_settings by subject). Graph need: saved_settings 3 of 6 tests, debugger_remainder 9 of 11, acceptance 4 of 4, exclusions 39 of 55 use the context graph, so every module keeps the shared `setup_all`.

**Achievable balance.** Atoms: 8535 (25.2 s core / 31.0 s floor, 17.8 % / 16.6 % alone), 8175 (21.4/17.7), 8685 (15.0/17.8), 8072 (12.8/15.0), 8416 (10.7/14.7). Four modules at 28-32 % of tests-only time is the practical optimum while keeping tag families intact; a single atom is 17.8 % so a perfect 25 % split is impossible without moving heavy tests away from their subject. Each module also adds one setup_all (about 22 s hosted, about 22 s measured here; 3.5 GB peak per VM).

**Small modules stay** in `tier_sweep_test.exs` (`GeneratorDispatchCoreEvidenceTest` 8, `ExternalTransformEvidenceTest` 4, `ParserTokenizerEvidenceTest` 8, `InstalledOtpReceiptTest` 13; about 7.8 s core), with one required change: the three in-file helper modules move out (Section 3). `InstalledOtpReceiptTest` uses `DebuggerPendingOwnership` [VERIFIED: tier_sweep_test.exs:19364 `alias Fablebook.Test.{BeamWalker, DebuggerPendingOwnership, InstalledOtp, SweepEvidence}`].

### Partition assignment (verified source)

`filter_by_partition` [VERIFIED: ~/.asdf/installs/elixir/1.20.4-otp-29/lib/mix/lib/mix/tasks/test.ex:1035-1051; identical in 1.18.5-otp-27 test.ex:817-833, `diff` shows only a trailing `color_opts` line]:

```elixir
for {file, index} <- Enum.with_index(Enum.sort(files)),
    rem(index, total) == partition,
    do: file
```
with `partition = System.get_env("MIX_TEST_PARTITION")` required in `1..total`; `total` comes only from `--partitions`. So assignment is `rem(sorted_index, N)` over ALL test files (53 today, 57 after), not a path hash. Any new test file sorted earlier shifts the residues of everything after it, so the table below is a snapshot, not a contract. Consecutive sorted names land on distinct legs for N >= block size.

Sorted indices after the split: `hex_publish` 10, `prod_guard` 14, `acceptance` 18, `debugger_remainder` 19, `exclusions` 20, `saved_settings` 21, `tier_sweep_test` 22, `intent_test` 55. Order `acceptance < debugger_remainder < exclusions < saved_settings < tier_sweep_test` was the best of all 24 permutations of the four names in `$S/part2.py` (worst permutation: max leg 127 s core and 135 s floor at N=4, against 112 and 116).

Model (core seconds; setup_all 22 s per module added; other files scaled from the pre-Phase-15 full profile `exunit-full.log`, factor 206/340, so only the ratios matter; async modules overlap, so other-file times are upper bounds):

| N | Before: legs (core s) | After: legs (core s) | After: floor s |
|---|---|---|---|
| 1 | 265 (floor 310) | 331 | 375 |
| 2 | 239 / 26 | 176 / 155 | 200 / 176 |
| 3 | 196 / 40 / 29 | 128 / 135 / 69 | 144 / 144 / 87 |
| 4 | 13 / 5 / 225 / 21 | 65 / 67 / 112 / 88 | 83 / 78 / 116 / 98 |

After N=4 composition (core): leg1 `exclusions` 51; leg2 `saved_settings` 61; leg3 `hex_publish` 35 + `prod_guard` 13 + `acceptance` 50; leg4 `debugger_remainder` 67 + `intent` 15. Leg `(f mod N)+1` of the ten slowest other files, before then after (N=2/3/4): hex_publish 35 s (1,2,3 / 1,2,3), intent 15 (2,1,4 / 2,2,4), prod_guard 14 (1,3,3 / 1,3,3), task_test 4 (2,3,2 / 2,1,2), builder 4 (1,3,1 / 1,1,1), ci_health 3 (1,2,1 / 1,2,1), canary_toolchain 3 (1,1,3 / 1,2,3), banned_calls 3 (2,1,4 / 2,1,4), catalog_performance 3 (1,3,1 / 1,1,1), redact 2 (2,1,4 / 2,2,4). The non-tier heavy files are `hex_publish_test.exs` 58.5 s, `intent_test.exs` 24.2 s, `prod_guard_test.exs` 22.2 s (loaded-machine, pre-memo run). Largest remaining legs after the split: the `debugger_remainder` leg. Per-leg fixed work in `mix ci` (format, credo, docs, compile --force) is Phase 17's to gate.

## 3. Shared-helper mechanism (Q3)

**Recommendation: (a) helpers and attributes as public functions/attributes of one support module, plus a thin case template.** Reasons, all measured or read:

1. Copy-injection (b) compiles 379 clauses four times. Measured: moving only attributes+helpers (defp to def, 11,265 lines) into a support module compiled in 3.7 s, and the 76 tests importing it compiled in about 10 s (`$S/split_cost.exs`; the experiment lacked the alias lines so it is indicative), versus 21.6 s for today's single file. Support is compiled once by `mix compile` (already run with `--force` in `mix ci`, and in the floor job before `mix test`), not once per module per leg.
2. Test bodies stay byte-for-byte: `import Fablebook.Test.TierSweepSupport` keeps `build_graph()`-style unqualified calls valid. No helper name clashes with `Kernel`, `Kernel.SpecialForms`, `ExUnit.Assertions`, `ExUnit.Callbacks`, `ExUnit.Case` [VERIFIED: `$S/conflict.exs` printed `import conflicts: []`]. An `import` of a module with at least one used call produces no unused-import warning.
3. All 379 clauses become `def`, so no unused-`defp` warnings can appear. The support module needs `import ExUnit.Assertions` (helpers call `assert`; `Fablebook.Test.DebuggerSettings` already does [VERIFIED: test/support/debugger_settings.ex:4 `import ExUnit.Assertions`]) and `@compile {:no_warn_undefined, [Fablebook.Credo.BannedCalls, :xref]}` (52 helper call sites use `BannedCalls`; the module is loaded only at test-file load).
4. `__DIR__` depth is unchanged: `test/support` and `test/contract` are both two levels below the root, so every `Path.expand("../../...", __DIR__)` and `Path.expand("../fixtures/...", __DIR__)` still resolves. The only path that must change is the self-read inside `original_identity_ledger!` (line 15668, `File.read!(Path.join(root, "test/contract/tier_sweep_test.exs"))`): `source_table_entries!` text-searches that file for `@call_name_exclusions [`, `@exclusions [`, `@boundary_exclusions [`, `@call_name_lane_specific [`, `@boundary_lane_specific [` [VERIFIED: tier_sweep_test.exs:15881-15882 `needle = "@" <> attribute <> " ["`]. After the move those tables live in the support file, so change that one path to `test/support/tier_sweep_support.ex`. This is a helper edit, not a test-body edit. Keep each table's first `@name [` literal textually intact (the test also does `Enum.take(@exclusions, length(current_tables["EX"]))` against the pre-5100 table).

Support layout (Layout 1, chosen): `test/support/tier_sweep_support.ex` = lines 1399-5100 attributes, then every `defp` as `def` in original order, then `def attribute(name)` clauses for the direct-read attributes listed in Section 1 (one generic accessor avoids bare zero-arity names that would shadow variables in tests). Each test module sets only the attributes its bodies read, e.g. `@exclusions TierSweepSupport.attribute(:exclusions)`. An attribute set but unread is a compile warning, so lists must be exact per module. Rejected Layout 2 (keep the 199 exclusions-only helpers and 66 attributes private in the exclusions file, move only the 61 shared helpers): smaller public surface, but the self-read helper would then need two source files and the dependency split is fragile.

Template (`test/support/tier_sweep_case.ex`, `use ExUnit.CaseTemplate`): `ExUnit.CaseTemplate` supports `setup_all` and `using` [VERIFIED: ~/.asdf/installs/elixir/1.20.4-otp-29/lib/ex_unit/lib/ex_unit/case_template.ex:20 "The `setup` and `setup_all` callbacks that you define in `MyCase`", :92-93 `setup_all context do unquote(module).__ex_unit__(:setup_all, context)`]. Template `using` block: `import Fablebook.Test.TierSweepSupport` and `Code.ensure_loaded?(BannedCalls) || Code.require_file(Path.expand("../../credo/checks/banned_calls.ex", __DIR__))` (inside `quote`, `__DIR__` expands to the test file's directory, as before). Template `setup_all` calls `TierSweepSupport.setup_graph()` (graph + alias install, `on_exit` removal; context `{:ok, graph: graph}` as today). Use `use Fablebook.Test.TierSweepCase, async: false` (options go to `ExUnit.Case`) and keep `alias` lines per module (unused aliases warn): saved_settings `BannedCalls, DebuggerPendingOwnership, DebuggerSettings, InstalledOtp, SweepEvidence`; debugger_remainder and acceptance `BannedCalls, DebuggerSettings, SweepEvidence`; exclusions `BannedCalls, GuardAggregateEvidencePaths, GuardAggregateReconciliationEvidence, InetsTraceCoreEvidence, InetsTraceFloorEvidence, InetsTraceIntegrationEvidence, InstalledOtp, SweepEvidence` (from `$S/aliases.exs`; `setup_all` itself uses `GuardAggregateEvidencePaths`, which moves into support).

**Three helper modules must move to `test/support`:** `Fablebook.Test.DebuggerPendingOwnership` (file lines 1-58), `Fablebook.Test.ExternalTransformEvidence` (424-661), `Fablebook.Test.ParserTokenizerEvidence` (841-1102). TierSweepTest helpers reference them (`DebuggerPendingOwnership` from lines 13211, 13261 and tests 7039, 8416; `ExternalTransformEvidence` from 14221, 14674; `ParserTokenizerEvidence` from 14188). Defined in the test file they exist only on the leg that loads that file, and support would compile with undefined-module warnings. Module names unchanged, so every alias and the remaining small test modules keep working. CONTEXT said they stay "unless research shows they must move"; research shows they must.

Memo option (decide in planning, measured effect): `Fablebook.Test.Memo.fetch({:tier_sweep_graph, lane}, &build_graph/0)` would let modules sharing a VM (any leg with two or more files, N = 2 or 3) build the graph once; ETS store of the graph costs 255-492 ms and the cache holds 554 MB for the rest of the VM [CITED: 15-LEARNINGS.md]. At N = 4 each leg has one module and it saves nothing. Recommend: do not include in this phase; revisit with the Phase 17 profile.

## 4. Pin design (Q4)

**Exact current code** [VERIFIED: test/contract/ci_shape_test.exs:394 and 143-152, 37-120]:

```elixir
check(step?(job.("core"), &("run: mix ci" in &1)), {:core_mix_ci, "core", nil}) ++
...
{:core_mix_ci, "ci.yml", "      - run: mix ci\n", "      - run: mix test\n"},
```
`steps/1` returns each step as a list of trimmed lines, so `"run: mix ci" in step` is an exact-line test. Real file: `- run: mix ci` at ci.yml:48; floor runs `- run: mix test --warnings-as-errors --include prod_guard` at ci.yml:83; **no contract test pins the floor `run:` line** [VERIFIED: grep `floor` and `prod_guard` in ci_shape_test.exs only hits wiring/exclude checks]. `base.yml` has no `floor` job and no matrix, and `ci.yml` is 230 lines against the 250-line rule (ci_shape_test.exs:298).

**How `mix ci` gets the count** [VERIFIED]: `--partitions` is an integer flag on `mix test`; the index is read only from `MIX_TEST_PARTITION` (test.ex:1035-1056: `{partition, ""} when partition in 1..total//1`, else raises "The MIX_TEST_PARTITION environment variable must be set..."). The count cannot come from the environment. Mix appends alias arguments only to the last step [VERIFIED: ~/.asdf/installs/elixir/1.20.4-otp-29/lib/mix/lib/mix/task.ex:608-609 `defp join_args(args, alias_args, []), do: args ++ alias_args` / `defp join_args(args, _alias_args, _), do: args`; same in 1.18.5 task.ex:593-594]. Scratch project run (`$S/aliasproj`, Elixir 1.20.4): `MIX_TEST_PARTITION=3 mix ci --partitions 4` printed `{:first, [], "3"}`, then `{:last, ["--partitions", "4"], "3"}`, with the middle string step unaffected. The last step of `ci` is the pinned string `"test --warnings-as-errors --include prod_guard --include release"` [VERIFIED: mix.exs:61-69, ci_shape_test.exs:15 `@ci_test_step`], so no `mix.exs` edit is needed and the alias pin keeps holding. **Therefore: `run: mix ci` becomes `run: mix ci --partitions N` with `MIX_TEST_PARTITION: ${{ matrix.partition }}`; a literal `run: mix ci` cannot carry the count.**

**Proposed predicate** (accept exactly two forms; flags other than `--partitions N` fail):

```elixir
@core_ci_partitions ~r/\Arun: mix ci --partitions ([2-9]|[1-9]\d)\z/
defp core_ci_step?(step),
  do: "run: mix ci" in step or Enum.any?(step, &Regex.match?(@core_ci_partitions, &1))
```
and replace line 394 with `check(step?(job.("core"), &core_ci_step?/1), {:core_mix_ci, "core", nil})`. Add a new rule `:core_partition_matrix`: when the core step has `--partitions N`, the core job body must contain trimmed lines `MIX_TEST_PARTITION: ${{ matrix.partition }}` and `partition: [1, 2, ..., N]` (flow list, exact) and no `partition:` list otherwise. This closes the silent hazard the loosening creates: a matrix of `[1, 2, 3]` with `--partitions 4` would pass `ci-gate` while one quarter of the files never run (a wrong or missing `MIX_TEST_PARTITION` fails loudly, a dropped leg does not).

**In-memory controls** (follow `@mutations` style; `fired/1` asserts exactly one rule), starting from `base.yml` with `from = "      - run: mix ci\n"`:
- passes (new tests next to "gate comments and blank lines..."): `run: mix ci --partitions 4` plus `strategy:`/`matrix:`/`partition: [1, 2, 3, 4]` plus the env line returns `[]` on both `base_files()` and `real_files()`-shape (real file only after Phase 17, so base only now).
- `core_mix_ci`: `run: mix test`; `run: mix test --partitions 4`; `run: mix ci --partitions 1`; `run: mix ci --partitions 4 --exclude slow`; `run: mix ci --only tier_sweep`; `run: mix ci -- --partitions 4`; missing `run:` line (existing `{:ci_health_shape...}` style: delete the step); `run: mix ci --partitions 4x`.
- `core_partition_matrix`: `--partitions 4` with no matrix; matrix `[1, 2, 3]`; matrix `[1, 2, 3, 4, 5]`; matrix without the env line.
Existing mutation 1 for `core_mix_ci` (`mix ci` to `mix test`) must keep firing exactly that rule; the `{:node, ...}` mutation also anchors on `"      - run: mix ci\n"`, so keep `base.yml`'s step literal.

**Phase 17 handoff (exact form the pin accepts):** core job id stays `core`; `strategy: {fail-fast: false, matrix: {partition: [1, 2, 3, 4]}}` (block YAML), job `env` line `MIX_TEST_PARTITION: ${{ matrix.partition }}`, step `run: mix ci --partitions 4`, literal integer `timeout-minutes` (existing rule), `ci.yml` <= 250 lines (a 4-leg matrix on both lanes costs about 12 lines: 230 to about 242). `ci-gate` rule `key(body, "strategy") == nil` applies to the gate job only. Floor (REVISED, Plan 16-04): no floor pin exists today, but CIPATH-04 and the roadmap make Phase 17 `.github`-only and ADR 0021 forbids it from editing `ci_shape_test.exs`, so Phase 16 adds the floor rule now: a floor job (when present) must have the step `run: mix test --warnings-as-errors --include prod_guard`, optionally with ` --partitions N` (N 2 to 99), and a partitioned floor gets the same exact-matrix, env-line and forbidden-form rules as core (`exclude:`, `include:`, job or step `if:`, any non-flow-list `partition` form). Phase 17 therefore needs no test edit, and every new ci_shape test is built from `base.yml` and synthetic text (no rewrite of real-file anchors) so it passes on both today's and Phase 17's `ci.yml`. All the lint-ish `mix ci` steps (format, credo, docs, `compile --force`) would run per leg; gating them is Phase 17's call.

## 5. ADR 0021 guard and repository references (Q5)

Guard [VERIFIED: test/planning/contract_rule_test.exs:6-9]: `@pairs [{"test/contract/", ["lib/", ".github/"]}, {"test/planning/", [".planning/intent/", ".planning/REQUIREMENTS.md"]}]`, evaluated over `GitDiff.changes/1` = `git diff --no-renames --name-status -z base` [VERIFIED: test/support/git_diff.ex:15-18]; `A` is allowed (contract_rule_test.exs "an added contract test together with a lib/ change is allowed"). A PR with `M test/contract/tier_sweep_test.exs`, `M test/contract/ci_shape_test.exs`, `A test/contract/tier_sweep_*_test.exs`, `A test/support/*.ex`, `M test/fixtures/ci_shape/base.yml` (if needed), and `.planning/**` is allowed. Keep out `lib/**`, `.github/**`, `mix.exs` (not guarded but CONTEXT forbids), `test/planning/**` (paired with `.planning/intent/**` if an INT entry is added; `.planning/REQUIREMENTS.md` edits are fine with `test/contract` changes).

Nothing else keys on the path [VERIFIED: grep for `tier_sweep_test`/`TierSweepTest` over `bin`, `.github`, `mix.exs`, `docs`, `test`, `lib`, `hosts`]: the only live hits are the self-read at tier_sweep_test.exs:15668 and `docs/research/CI-ACTION-OPTIMIZATION.md` prose; the rest are historical `.planning` records (milestone archives pinned by hash/command text, not executed). `test/mutation_floor.exs` and `test_ignore_filters` do not name it; `test_ignore_filters` excludes `test/support/` and `test/fixtures/` so new `.ex` files are never loaded as tests, and `*_test.exs` files under `test/contract/` load automatically [VERIFIED: mix.exs:18-22]. No contract-test registry exists. `mix credo --strict` includes `test/` (`.credo.exs` `included: ["lib/", "test/", ...]`), `mix format` inputs include `test` (`.formatter.exs`), so generated files must be formatted (`defp` to `def` can change line wrapping; run `mix format` once, tests are unaffected because indentation is unchanged). `Fablebook.Credo.BannedCalls` is restricted to `lib/` and `mix.exs`, so support files are not scanned by it.

## 6. Parity proof (Q6)

`mix test --dry-run` exists only since Elixir 1.19 [VERIFIED: test.ex:124 "`--dry-run` *(since v1.19.0)*"], so it is unavailable on the 1.18.5 floor, and it prints `file:line` only (verified on `floor_selection_test.exs`), no names or tags. Use introspection instead: `$S/parity.exs` (run `MIX_ENV=test mix run --no-start parity.exs out.tsv <files...>`) calls `Code.require_file/1` with `ExUnit.start(autorun: false)` and reads `Mod.__ex_unit__().tests`, the same seam `floor_selection_test.exs` uses. Result for the current file in 15.7 s: 109 tests, 5 modules (TierSweepTest 76, InstalledOtpReceiptTest 13, GeneratorDispatchCoreEvidenceTest 8, ParserTokenizerEvidenceTest 8, ExternalTransformEvidenceTest 4), deterministic across two runs. Columns: module, test name, sorted tags (minus `file, line, module, test, test_type, describe, describe_line, async, registered, tmp_dir_path`), `tmp_dir` flag. A `mix run` load prints one existing Elixir 1.20 type warning at tier_sweep_test.exs:802 (`assert record.lane_differences != []`); `mix test` does not show it.

Design:
1. Plan 01 records `parity-before.tsv` from commit 2213dbf (done in scratch; sha256 above) in the phase directory with a README line giving the command.
2. After the split run the same script over the five test files; compare **multisets of (test name, tags)** after dropping the module column: `sort` both, strip column 1, `diff` must be empty (109 rows). Then show the module-to-count map: 76 = 6 + 11 + 4 + 55.
3. Per-tag counts: `awk -F'\t' '{print $3}' | sort | uniq -c` before vs after must match (before: 22 `[]`, `inventory_support` 8, `generator_dispatch_011118` 9, `parser_tokenizer_011116` 8, `external_transform_011117` 4, TierSweep tags per Section 1). Include the `tmp_dir` flag column (6 tests).
4. Body equality (stronger than names): a second script strips metadata with `Code.string_to_quoted/1` and compares, for every test, `:erlang.phash2` of the `test` AST in the before file vs the new file (key = test name); and for every helper, the `defp` AST vs the `def` AST with the head kind normalised, plus attribute forms. Mechanical, about 40 lines; it is what makes "byte-for-byte" checkable by a reviewer.
5. Record: `16-PARITY.md` (counts, shas, commands) plus the two TSVs in the phase directory; also compare the dry-run union for partitions: `for p in 1 2 3 4; do MIX_TEST_PARTITION=$p mix test --partitions 4 --dry-run; done` lines must be disjoint and union to the unpartitioned dry-run (local, 1.20.4 only).

Graph cost per module (Q6 tail): setup_all about 22 s (measured above); `Memo` is an ETS table created in `test_helper.exs`, shared across modules in one VM, but it currently caches derivations, not the graph (15-LEARNINGS.md), so each module in a VM rebuilds the graph unless Memo wraps it (see Section 3).

## Architecture Patterns

```
git diff base ──► ContractRuleTest (A allowed)
test/support/                       test/contract/
  tier_sweep_support.ex  (attrs+def)   tier_sweep_acceptance_test.exs       (4)
  tier_sweep_case.ex     (template)    tier_sweep_debugger_remainder_test.exs (11)
  debugger_pending_ownership.ex        tier_sweep_exclusions_test.exs        (55)
  external_transform_evidence.ex       tier_sweep_saved_settings_test.exs     (6)
  parser_tokenizer_evidence.ex         tier_sweep_test.exs  (small modules, 33 tests)
mix test --partitions N: sorted files, rem(index, N) == MIX_TEST_PARTITION-1
```
Pattern: each test module is `use Fablebook.Test.TierSweepCase, async: false` + per-module `alias` + exact `@attr TierSweepSupport.attribute(:name)` lines + original tests. Splitter script (throwaway, phase dir) drives all moves from `$S/tier.json` line ranges so no hand editing; `git diff --color-moved` shows the moves.

## Don't Hand-Roll
| Problem | Don't build | Use instead |
|---|---|---|
| Per-file setup/imports | macro that injects helpers | `ExUnit.CaseTemplate` with `import` + `setup_all` |
| Partition assignment | custom file hashing | Mix's `rem(index, total)` over sorted files; steer by file names |
| Parity listing | parsing test output | `__ex_unit__().tests` introspection |
| Count from env | alias function reading env | trailing `--partitions N` appended by Mix to the last alias step |

## Common Pitfalls

1. **Helper modules defined inside the test file** (`DebuggerPendingOwnership`, `ExternalTransformEvidence`, `ParserTokenizerEvidence`) vanish on legs that skip that file. Move to `test/support` first (Plan 02); verify with `MIX_TEST_PARTITION=k mix test --partitions 4 --dry-run` per leg and a real run of one non-`tier_sweep_test.exs` file alone.
2. **Self-reading source test** (line 15668) points at the old file; update to the support file and keep the `@name [` table literals intact.
3. **Unused attribute/alias warnings** under `--warnings-as-errors`: set exactly the attributes and aliases each module reads (lists in Sections 1 and 3).
4. **Support compile on Elixir 1.20.4 type checker.** 1.20 infers function types from compiled dependencies, so turning `defp` into `def` may surface new cross-module type warnings in test modules [CITED: Elixir v1.20 changelog "Whole-body type inference"; whether it fires here is [ASSUMED] until compiled]. Check with `mix compile --warnings-as-errors --force` on 1.20.4 and the compile of each test file; fallback: keep the offending exclusive helper private in the exclusions module. The floor lane (1.18.5) has no such check.
5. **Partitions racing in one checkout.** `setup_all` writes legacy aliases into the live `.planning` tree (`GuardAggregateEvidencePaths.install_legacy_read_aliases!`). Modules are serial inside one VM (`async: false`) and the aliases are removed in `on_exit`, but two `MIX_TEST_PARTITION` runs in the same checkout would race. Hosted legs are separate checkouts; never run partitions concurrently locally.
6. **Residue drift.** Adding any test file sorted before `tier_sweep_acceptance_test.exs` changes which leg shares with `hex_publish`/`prod_guard`; Phase 17 should record measured legs, not rely on this table.
7. **ROADMAP says 73 tests; actual is 76** (109 for the whole file). The parity baseline is 76; fix the roadmap wording in the closeout.
8. **Order independence.** Tests are already run with random seeds and share only the read-only graph and Memo ETS; the six `@tag :tmp_dir` tests depend on ExUnit's per-module `tmp/` path, not on the module name [VERIFIED: grep `tmp_dir` bodies only join paths; `tmp/` is gitignored? `.gitignore:6` is `/tmp/`]. Nothing uses `Code.require_file` of siblings, `__ENV__.file`, `System.put_env`, or `File.cd`; the only compile-time `Code.require_file` is the `BannedCalls` guard.
9. **Hosted compile on floor 1.18.5**: support must stay 1.18-compatible (no 1.19+ syntax); `ExUnit.CaseTemplate` exists there.
10. **Do not edit `ci_shape_test.exs` in the same PR as `.github/**`** (Phase 17) - the reason the matrix completeness rule belongs here.

## Code Examples

Test module header (exclusions shown; attributes per Section 1):
```elixir
defmodule Fablebook.Contract.TierSweepAcceptanceTest do
  use Fablebook.Test.TierSweepCase, async: false

  alias Fablebook.Credo.BannedCalls
  alias Fablebook.Test.{DebuggerSettings, SweepEvidence}
  alias Fablebook.Test.TierSweepSupport

  @debugger_active_modules TierSweepSupport.attribute(:debugger_active_modules)
  @exclusions TierSweepSupport.attribute(:exclusions)
  # ...only the attributes this file's test bodies read
  # tests moved unchanged
end
```
Partition check:
```bash
export ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2 MIX_ENV=test
for p in 1 2 3 4; do MIX_TEST_PARTITION=$p mix test --partitions 4 --dry-run | grep '^test/'; done | sort | uniq -d   # must be empty
```

## State of the Art
| Old | Current | Impact |
|---|---|---|
| One 20k-line module on one leg | Four files spread by `rem(index, N)` | critical path 225 to about 112 s (model) at N=4 |
| `--dry-run` | since 1.19 only | parity uses introspection, dry-run only for the partition check on 1.20.4 |

## Assumptions Log
| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `def` conversion may add new 1.20 cross-module type warnings | Pitfall 4 | extra helper left private; small |
| A2 | Hosted setup_all about 22 s per module and the scaled other-file times | Section 2 | leg estimates shift; legs measured in Phase 17 |
| A3 | Phase 17 will use a literal `--partitions N` with a flow-list matrix | Section 4 | Phase 17 must match the pin or add a new test file |
| A4 | Alias-install write into live `.planning` is safe across separate hosted checkouts | Pitfall 5 | a leg race would be visible as flaky read of `.planning/phases/03*` |

## Open Questions (RESOLVED)
1. **(RESOLVED)** **Add the matrix-completeness rule now, or only loosen the pin?** Added in Plan 16-04, extended with forbidden-form checks (`exclude:`, `include:`, job and step `if:`, odd `partition` forms) for both lanes.
2. **(RESOLVED)** **Wrap the graph in `Memo`?** No, in this phase (orchestrator decision D1); Plan 16-05 stops for the owner if the hosted floor job exceeds its timeout, and the graph memo is then one option among several.
3. **(RESOLVED)** **Name `tier_sweep_test.exs`'s remaining small modules differently?** Keep the file name (fewer diffs, sorted position 22).
4. **(RESOLVED)** **A floor-leg completeness pin.** Added to `ci_shape_test.exs` in Plan 16-04 (floor step rule plus the shared matrix rule, with in-memory controls using a synthetic floor job inserted into `base.yml`); Phase 17 adds no contract file and edits no test.

## Environment Availability
| Dependency | Required By | Available | Version | Fallback |
|---|---|---|---|---|
| Elixir/OTP latest | all checks | yes | 1.20.4 / 29.1.2 (`.tool-versions`) | - |
| Elixir/OTP floor | floor local run | yes | 1.18.5-otp-27 installed under asdf | hosted floor job |
| `act`, Docker | optional workflow dry run | not probed | - | not needed (no workflow change) |

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.20.4 / 1.18.5) |
| Config file | `test/test_helper.exs` (excludes `:floor` unless `FABLEBOOK_FLOOR`, `:core` on floor) |
| Quick run | `mix test test/contract/ci_shape_test.exs` |
| Full suite | `mix ci` (core) / `mix test --warnings-as-errors --include prod_guard` with `FABLEBOOK_FLOOR=1` (floor, `bin/lane floor test ...`) |

### Phase Requirements to Test Map
| Req | Behavior | Test type | Command | Exists |
|---|---|---|---|---|
| CIPATH-03 | 109 tests, tags unchanged | introspection diff | `mix run --no-start parity.exs after.tsv <5 files>`; `diff <(cut -f2- before.tsv|sort) <(cut -f2- after.tsv|sort)` | Wave 0 |
| CIPATH-03 | bodies and helpers unchanged | AST compare script | phase-dir script | Wave 0 |
| CIPATH-03 | pin accepts and rejects | unit | `mix test test/contract/ci_shape_test.exs` | exists, extend |
| CIPATH-03 | partition coverage | dry-run | loop above (1.20.4) | Wave 0 |

### Sampling Rate (cheap first; env `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2 MIX_ENV=test`)
1. `mix format --check-formatted` and `mix credo --strict <new files>` (seconds).
2. `mix compile --warnings-as-errors --force` (support only; catches unused attrs/aliases, type warnings).
3. Parity script (about 16 s) plus AST body-equality script.
4. `mix test test/contract/ci_shape_test.exs test/planning/contract_rule_test.exs` (second needs a `git diff` base).
5. `mix test --warnings-as-errors test/contract/tier_sweep_acceptance_test.exs` (one file about 50 s; run the others, then `tier_sweep_test.exs`, then the four files together once, `--seed 0` and a random seed).
6. Floor: `FABLEBOOK_FLOOR=1 bin/lane floor test ...` on 1.18.5, hosted floor is the receipt.
7. Phase gate: hosted exact-head `core`, `floor` green; compare the PR's `core` run time to the 8:56/8:54 Phase 15 samples (record, do not gate on it).

### Wave 0 Gaps
- [ ] copy `$S/parity.exs`, `analyze.exs`, the AST-equality script and `parity-before.tsv` into the phase directory
- [ ] splitter script that regenerates the files from line ranges

## Security Domain
Test-only change; no input handling, auth, crypto or network added. ASVS V5 (input validation) is unaffected. The one relevant control: the `.planning` alias install/remove must stay paired in `on_exit` so a failed module does not leave symlinks in the live tree.

## Sources
### Primary (HIGH)
- `test/contract/tier_sweep_test.exs` (AST via `Code.string_to_quoted`, lines cited), `test/contract/ci_shape_test.exs`, `test/planning/contract_rule_test.exs`, `test/support/git_diff.ex`, `mix.exs`, `.credo.exs`, `.formatter.exs`, `.github/workflows/ci.yml`, `test/test_helper.exs`, `test/support/memo.ex`
- Elixir 1.20.4 and 1.18.5 sources under `~/.asdf/installs/elixir/`: `lib/mix/lib/mix/tasks/test.ex`, `lib/mix/lib/mix/task.ex`, `lib/ex_unit/lib/ex_unit/case_template.ex`, `runner.ex`
- Phase 15 artifacts: `15-LEARNINGS.md`, scratch profiles `p15-baseline-core.txt`, `p15-after-core.txt`, `p15-after-floor.txt`, `exunit-full.log`; `docs/adr/0021-delivery-rules.md`; `.planning/research/2026-12-05-ci-efficiency-fanout.md`
### Secondary / Assumed
- Hosted timings (8:56/8:54) from `.planning/CI-PERFORMANCE.md`; Elixir v1.20 changelog (scratch `cl-v1.20.md`).

## Metadata
**Confidence:** stack HIGH (none new); grouping HIGH (measured); partition table MEDIUM (model on scaled profile); pin HIGH (source + scratch run).
**Research date:** 2026-12-05 | **Valid until:** until a test file is added or renamed (residues shift), or Phase 17 begins.

## Recommended plan breakdown (each <= 3 days)
1. **Parity harness and baseline**: commit scripts, `parity-before.tsv` (sha above), AST-equality check, README of commands.
2. **Support extraction, still one module**: move the three in-file helper modules, create `TierSweepSupport` and `TierSweepCase`, point the existing `TierSweepTest` at them; fix the self-read path; compile warning-free on 1.20.4.
3. **Split into four files**: splitter output, per-module attributes/aliases, remove the old module; parity, AST and dry-run partition checks; per-file local runs on both lanes.
4. **Pin**: predicate, `:core_partition_matrix` rule, positive and negative controls, fixture variants; `ci_shape_test.exs` green.
5. **Delivery**: push, PR (test/** and .planning/** only), exact-head hosted green, CI-PERFORMANCE entry with the measured per-file times; closeout PR (receipt, verification, learnings) separate.
