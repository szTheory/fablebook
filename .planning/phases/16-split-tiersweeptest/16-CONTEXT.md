# Phase 16: Split TierSweepTest - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

The tier-sweep tests live in three or four modules that a partitioned run can spread across legs, with nothing deleted or weakened, and the `core_mix_ci` pin accepts the partition-ready core command. The phase splits `Fablebook.Contract.TierSweepTest` (`test/contract/tier_sweep_test.exs`, lines 1382 to 19361 today: 76 `test` declarations, 379 private helpers, 175 module attributes, one `setup_all` that builds the graph and installs legacy evidence aliases under `.planning`), moves shared helpers into `test/support`, and adjusts the CI shape contract test. It changes `test/**` and planning files only (no `lib/**`, no `.github/**`). It does not add the matrix, change a timeout or touch `ci.yml` (Phase 17). Requirements: CIPATH-03. ([INT-20261205-05](../../intent/sources/2026-12-05-05-approve-ci-critical-path.md), [INT-20261205-06](../../intent/sources/2026-12-05-06-run-v014-gsd-autonomous.md), [ADR 0021](../../../docs/adr/0021-delivery-rules.md))

</domain>

<decisions>
## Implementation Decisions

### Split shape
- The module becomes three or four test modules grouped by what the tests exercise (the existing `@tag` families such as `cn001`, `cn004`, `cn006`, `guard_aggregate_reconciliation`, and the debugger and installed-wide groups), balanced by measured per-test time from the Phase 15 profile so the largest module is no more than about a third of the total. Research confirms the grouping from a tag, helper and per-test-time map.
- Each new module is `async: false`, keeps its tests' bodies byte-for-byte (only the module they sit in changes), and is its own file under `test/contract/` so `mix test --partitions` can place whole files on different legs. The other small modules already in the file (`DebuggerPendingOwnership`, `GeneratorDispatchCoreEvidenceTest`, `ExternalTransformEvidence*`, `ParserTokenizerEvidence*`, `InstalledOtpReceiptTest`) stay where they are unless research shows they must move to keep ownership clear.
- No test is deleted, renamed in a way that loses its identity, skipped or excluded. Parity is proven by a before and after comparison of the full list of test names (module plus test name) and tags for the whole file, and a count comparison per tag.

### Shared helpers
- The 379 private helpers and the module attributes that more than one new module needs move into one or two support modules under `test/support` (public `def`, `@moduledoc false`), or into an ExUnit case template that each new module `use`s. Research decides between the two by measuring how many helpers each module shares and the compile-time cost of copying 379 helpers into each module (a `__using__` that injects them would compile them N times).
- The `setup_all` (graph build plus `GuardAggregateEvidencePaths.install_legacy_read_aliases!`) moves into the shared case template or support function so each module builds its graph once and removes its aliases in `on_exit`. Each module pays one graph build (about 22 s, in parallel across legs). The Phase 15 memo already caches the derivations by content, so extra modules in one VM do not repeat them.
- `async: false` stays everywhere because the alias install writes into the live `.planning` tree; modules never run concurrently inside one VM. Different partitions run in separate checkouts.

### Partition-ready core command (the `core_mix_ci` pin)
- The pin in `test/contract/ci_shape_test.exs` (line 394, `step?(job.("core"), &("run: mix ci" in &1))`) must, after this phase, accept the form Phase 17 will use and still reject every wrong form (`mix test`, a missing `run:` line, a dropped step). Research determines how `mix ci` can receive the partition count (an alias that reads `MIX_TEST_PARTITION` and a count from the environment, or trailing arguments) so that Phase 17 needs no contract-test edit, and the pin accepts exactly that form. If the answer is that `run: mix ci` stays literal and the matrix is expressed through `env`, the pin may stay as is and the phase records why.
- In-memory negative controls cover the loosened pin (wrong command, missing step, extra unknown flags), following the existing `@mutations` list style in `ci_shape_test.exs`.

### Delivery
- One PR with the split, the shared support, the parity check and the pin change, touching `test/**` and `.planning/**` only, so ADR 0021 holds (`test/contract/**` changes without `lib/**` or `.github/**`). If the parity check itself is a new test, it lives outside `test/contract/` or is added in the same PR as only a `test/contract` change, which ADR 0021 allows.
- A closeout PR carries the receipt, verification and learnings, as in Phase 15 (the merge SHA cannot exist inside its own PR, and `prerequisite_receipts` requires it before Phase 17).

### Decided autonomously
- [Split shape] Q: "How many modules?" → Selected: "Three or four, balanced by measured time" — the roadmap bound; four balances better if the profile supports it, and a module can be merged back by moving a file.
- [Split shape] Q: "Rewrite any test bodies?" → Selected: "No; move bodies byte-for-byte" — the review and parity check stay mechanical.
- [Shared helpers] Q: "Where do helpers live?" → Selected: "test/support, public functions" — the helpers are already pure functions of their arguments and can be compiled once.
- [Shared helpers] Q: "Flip any module to async?" → Selected: "No" — the alias install writes into the live tree.
- [Pin] Q: "How is the pin loosened?" → Selected: "To the exact partition-ready form only, with negative controls" — a wildcard would lower the gate.
- [Delivery] Q: "One PR or several?" → Selected: "One test-only PR, then a closeout PR" — the split, helpers and pin are one reviewable move and ADR 0021 allows it.

### Amended by research (16-RESEARCH.md, verified)
- Four modules, each its own `test/contract/tier_sweep_<name>_test.exs` (saved_settings, debugger_remainder, acceptance, exclusions); the 33 small tests stay in `tier_sweep_test.exs`. The largest group is about 32% of core time; three modules cannot get under a third.
- The three helper modules defined inside the test file (`DebuggerPendingOwnership`, `ExternalTransformEvidence`, `ParserTokenizerEvidence`) move to `test/support`, because a partitioned leg loads only its own files. The earlier "stay where they are" decision is superseded.
- Helpers and attributes move into one `test/support` module that the tests `import`, with a thin `ExUnit.CaseTemplate` for `setup_all`; test bodies stay byte-for-byte. One test that reads the contract file as text for its exclusion tables gets a path edit to the support file.
- `mix ci --partitions N` works with no `mix.exs` change (Mix appends trailing arguments to the last alias step). The pin change, plus a rule that any `core` matrix is exactly `partition: [1, ..., N]`, lands in this phase because ADR 0021 forbids Phase 17 from editing `ci_shape_test.exs`. Phase 17 runs `run: mix ci --partitions N` with `MIX_TEST_PARTITION` from the matrix.
- Partition assignment is `rem(file index in sorted order, N) == MIX_TEST_PARTITION - 1`; file names are chosen to balance legs.

### Claude's Discretion
The names and boundaries of the new modules and support modules, the exact grouping, the parity-check mechanism (a script under `bin/` or a one-off recorded comparison), and how the pin accepts the partition-ready form. The glossary words apply.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `test/contract/tier_sweep_test.exs` (20,202 lines): module `Fablebook.Contract.TierSweepTest` from line 1382 to 19361, `setup_all` at line 3708 of that slice, plus the smaller evidence modules and helper modules around it.
- Phase 15 `Fablebook.Test.Memo` and the memoized `DebuggerSettings` entry points; the before profile `p15-baseline-core.txt` and the after profile give per-test times.
- `test/contract/ci_shape_test.exs` with its `@mutations` list and `core_mix_ci` pin at line 394; `test/contract/floor_selection_test.exs` loads the real `test/test_helper.exs` in a bare subprocess.

### Established Patterns
- Contract tests are `async: false` and shared state is written under `.planning`.
- Tests are selected by tags (`--only debugger_remainder_inventory`, and so on); the split must keep every tag on its test so those selections keep working.
- Lanes: core runs `mix ci`, floor runs `mix test --warnings-as-errors --include prod_guard`.

### Integration Points
- `mix test --partitions N` assigns whole test files round-robin by file path hash (research confirms the exact assignment in the installed Elixir 1.18 and 1.20 sources), so the split must produce files, not just modules.
- `mix.exs` `ci` alias and `test_ignore_filters`.

</code_context>

<specifics>
## Specific Ideas

Risks for planning: the 379 private helpers have an unknown cross-test dependency graph; compile time of the split files; partition balance depends on file-level hashing (a hash of the path, so file names matter); a `@tag :tmp_dir` and `ExUnit` tag usage must survive the move; `Code.ensure_loaded?` guard in `test_helper.exs` stays.

</specifics>

<deferred>
## Deferred Ideas

- The partition matrix, the floor timeout literal, `ci-gate` leg handling and the measured critical path (Phase 17).
- Memoizing `assert_receipt!` internals (`verify_receipt_lines!`) if the post-split profile still shows them.
- Replacing the wall-clock `RedactTest` and `CatalogPerformanceTest` assertions with deterministic proxies (ADR 0015), recorded for the Owner.

</deferred>
