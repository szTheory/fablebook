# Phase 15: Baseline and tier-sweep memoization - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

The floor and core hosted durations are measured on exact heads, and the tier-sweep tests compute each equivalent derivation once while every negative control still fails. The phase delivers a recorded baseline of at least five exact-head `core` and `floor` durations (including the 14m55s floor sample on PR #136) with a stated verdict on floor-timeout headroom, and a memoization of the repeated pure derivations in `test/support`, keyed on the real inputs. It changes `test/**` and planning files only. It does not split `TierSweepTest` (Phase 16), touch `.github/**`, change a timeout or add a matrix (Phase 17), or remove, skip, exclude or weaken a test. Requirements: CIPATH-01, CIPATH-02. ([INT-20261205-05](../../intent/sources/2026-12-05-05-approve-ci-critical-path.md), [INT-20261205-06](../../intent/sources/2026-12-05-06-run-v014-gsd-autonomous.md), [ADR 0021](../../../docs/adr/0021-delivery-rules.md))

</domain>

<decisions>
## Implementation Decisions

### Baseline (CIPATH-01)
- Durations come from the hosted run history: `gh run view` job `startedAt` and `completedAt` for `core` and `floor` on the exact heads of recent merged PRs and `main` runs (#131, #133 to #137 and their post-merge `main` runs), each with its run link. At least five heads, the minimum, the median and the spread, and the 14m55s sample on #136 are recorded. Queue time is excluded: only job start to completion counts.
- The verdict on floor headroom is a recorded statement, not a change. Phase 17 sets the timeout literal from it. Phase 15 does not edit `.github/**`.
- The record goes in `.planning/CI-PERFORMANCE.md` in the same PR as the memoization, as one entry per CLAUDE.md ("record measured CI durations ... batched with the substantive PR"). A local before and after profile of `test/contract/tier_sweep_test.exs` is recorded as ratios only, because local runs are under load.

### Memoization (CIPATH-02)
- The cache lives in `test/support` as one small module wrapping a named public `:ets` table created in `test/test_helper.exs`, so it spans the test run and needs no process in the library or the host. No `:persistent_term`, no application env and no change under `lib/**`.
- The wrapped functions are only the pure derivations in `Fablebook.Test.DebuggerSettings` that profiling shows repeated: `assert_remainder_inventory!/3` (called by every `assert_function_dispositions!/4` group and by the remainder tests), and `records/1` if the profile shows it. Their results are pure functions of `graph`, `evidence`, `records` and, for receipts, `receipt_lines`.
- The cache key is a content hash of the real inputs (lane name, a digest of the graph, evidence and records terms), never a lane label alone. A different graph, lane, record set or receipt line set is a different key and recomputes. Only successful returns are stored; a raise stores nothing, so every negative control (omitted roots, duplicated record, incomplete inspection or exports, wrong lane, wrong lock, wrong runtime) recomputes and fails exactly as before.
- A new focused test proves the cache is sound: the same inputs hit, an altered graph, wrong lane and omitted root miss, a raising input is not cached and raises again on the second call, and a returned value is not mutated by callers. This test is not in `test/contract/`.
- Existing assertions and tests are unchanged. If a call site needs an edit, it only switches to the cached entry point; the edit is a mechanical rename, reviewed against the unedited assertions.

### Delivery
- One PR changes `test/**` and `.planning/**` only (no `lib/**` and no `.github/**`), so ADR 0021 holds; it stays on one branch from `main` with the INT-20261205-06 record. Exact-head required checks are green before squash-merge, with `--match-head-commit`.
- A phase receipt records the PR, reviewed head, merge commit and CI run in `PHASE-DELIVERIES.json`.

### Decided autonomously
- [Baseline] Q: "Where do the five samples come from?" → Selected: "Existing hosted runs of merged heads, not new runs" — no extra CI minutes, and each sample is already an exact-head receipt.
- [Baseline] Q: "May Phase 15 edit the floor timeout?" → Selected: "No; record the verdict and let Phase 17 set the literal" — the timeout is a `.github/**` change that must ship apart from test changes.
- [Memoization] Q: "Where does the cache live?" → Selected: "A named public ETS table created in test_helper.exs" — it is test-only and a one-line removal undoes it.
- [Memoization] Q: "What is the cache key?" → Selected: "A content hash of lane, graph, evidence and records" — a label-only key could mask a negative control.
- [Memoization] Q: "Are failures cached?" → Selected: "No, only successful returns" — keeps every negative control meaningful.
- [Memoization] Q: "Which functions are memoized?" → Selected: "Those the profile shows as repeated and pure, starting with assert_remainder_inventory!/3" — the profile decides, so no function is cached on a guess.
- [Delivery] Q: "One PR or two?" → Selected: "One test-only PR with the baseline entry" — both halves are test and planning only, and one exact-head CI run covers them.

### Claude's Discretion
The cache module's name and file, the exact set of memoized functions after profiling, the digest function (`:erlang.phash2/2` or `:crypto.hash/2` over `:erlang.term_to_binary/1`), the layout of the CI-PERFORMANCE entry, and how many samples beyond five are recorded. The Owner's standing direction (phase structure and equivalent technical wording are Claude's call) covers these; the glossary words apply.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `test/support/debugger_settings.ex` (6,368 lines) holds the derivations: `assert_remainder_inventory!/3` (line 1624), `assert_function_dispositions!/4` (line 2013, which calls the inventory first), `assert_receipt!/4` and `assert_remainder_receipt!/4`, `records/1` and `load_delegation!/0`.
- `test/contract/tier_sweep_test.exs` (20,202 lines) defines one large `Fablebook.Contract.TierSweepTest` module (line 1382, 109 `test` declarations in the file, `setup_all` at line 5089 builds `ctx.graph`) plus smaller evidence modules. The remainder inventory is recomputed at about 20 call sites, including every negative control.
- `test/test_helper.exs` already holds run-wide setup (exclude tags, diff base, optional TAP formatter), so creating a table there follows the existing pattern.

### Established Patterns
- Contract tests are `async: false` and shared state is written under `.planning`; nothing here changes that.
- Negative controls construct altered `graph`, `records` or `receipt_lines` in memory and assert a raise; they are the invariant to protect.
- Elixir style: idiomatic, minimal, no comments that restate code.

### Integration Points
- `mix ci` runs `mix test` for `core`; the floor lane runs `mix test --warnings-as-errors --include prod_guard`. Both load `test/test_helper.exs`.
- The local lanes need `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2`.

</code_context>

<specifics>
## Specific Ideas

A local baseline profile of `test/contract/tier_sweep_test.exs` with `--slowest 30` is in the session scratchpad and decides the final memoization targets. Risks to verify in planning: that hashing the graph term is much cheaper than recomputing the inventory (measure it), that the floor lane (older Elixir) behaves the same, and that no test relies on the recomputation side effects (for example reading files that a negative control changes).

</specifics>

<deferred>
## Deferred Ideas

- Splitting `TierSweepTest` into modules and loosening the `core_mix_ci` pin (Phase 16).
- The partition matrix, the floor timeout literal and the measured before and after critical path (Phase 17).
- Memoizing derivations outside `DebuggerSettings` unless the profile shows a material repeat.
- An ADR 0017 amendment for a `_build` cache or a parallel `host` job (owner).

</deferred>
