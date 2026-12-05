# Phase 15: Baseline and tier-sweep memoization - Research

**Researched:** 2026-12-05
**Domain:** ExUnit test-support memoization (Elixir/ETS) and hosted-CI timing baseline
**Confidence:** HIGH for call sites, key design and baseline; MEDIUM for projected savings (local, machine under load)

Tags: **[V: cmd/file]** verified this session (file read or command run); **[I]** inferred, not measured.

<user_constraints>
## User Constraints (from 15-CONTEXT.md)

### Locked decisions (verbatim essentials)
- Baseline from existing hosted runs: `gh run view` job `startedAt`/`completedAt` for `core` and `floor` on exact heads of merged PRs #131, #133 to #137 and their post-merge `main` runs, each with run link; at least five heads; min, median, spread; include the 14m55s #136 floor sample; queue time excluded. The floor-headroom verdict is a recorded statement; Phase 17 sets the timeout literal. Record goes in `.planning/CI-PERFORMANCE.md` in the same PR as the memoization. Local before/after tier-sweep profile is recorded as ratios only.
- Cache lives in `test/support` as one small module wrapping a named public `:ets` table created in `test/test_helper.exs`. No `:persistent_term`, no application env, no change under `lib/**`.
- Wrapped functions: only pure derivations in `Fablebook.Test.DebuggerSettings` that profiling shows repeated: `assert_remainder_inventory!/3` first, `records/1` only if the profile shows it.
- Key is a content hash of the real inputs (lane, graph, evidence, records digests), never a lane label alone. Only successful returns stored; a raise stores nothing.
- A new focused test (not in `test/contract/`) proves: same inputs hit; altered graph, wrong lane, omitted root miss; a raising input is not cached and raises again; a returned value is not mutated.
- Existing assertions/tests unchanged; a call-site edit may only be a mechanical rename.
- One PR, `test/**` and `.planning/**` only; no `lib/**`, no `.github/**`; no test deleted, skipped, excluded or weakened; green exact-head CI, squash-merge with `--match-head-commit`; receipt in `PHASE-DELIVERIES.json`.

### Claude's Discretion
Module name/file, final memoized set after profiling, digest function, CI-PERFORMANCE layout, extra samples.

### Deferred (OUT OF SCOPE)
Splitting `TierSweepTest` (Phase 16); partition matrix, floor timeout literal, before/after critical path (Phase 17); memoizing outside `DebuggerSettings` unless the profile shows a material repeat; ADR 0017 amendment.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CIPATH-01 | Exact-head floor/core baseline with verdict | Baseline table below (12 jobs pairs, 10 usable samples), gh commands, verdict draft |
| CIPATH-02 | Tier-sweep derivations computed once, negative controls still fail | Call-site table, key analysis, design, focused test, validation plan |
</phase_requirements>

## Summary

The repeated pure work is in `test/support/debugger_settings.ex`: `assert_remainder_inventory!/3` (about 5.8-6.1 s each, recomputed with no internal cache: inventory#1 6116 ms, inventory#2 6154 ms [V: measure.exs run]), `assert_ownership!/3` (4.2 s, nested inside the inventory), and `assert_function_dispositions!/4` (9.6-12.0 s per group, each starting with a full inventory). Inside `tier_sweep_test.exs` there are 14 inventory-equivalent computations on the real inputs (4 direct, 8 via the dispositions groups, 2 via `assert_remainder_receipt!/4`) that collapse to one, plus 7 calls with deliberately altered inputs that must still recompute and raise. `records/1` costs 31 ms [V] and must NOT be memoized.

Three non-obvious facts decide the design. (1) `evidence` carries a random per-call `archive_root` temp dir (`extract_files!` uses `:crypto.strong_rand_bytes`, `sweep_evidence.ex:691-693`), so a key over the whole evidence never hits; evidence minus `:archive_root` is identical across calls (measured `true`) and neither inventory, ownership nor any dispositions result mentions the path (measured `false` for all). (2) The graph is enormous: 69,238,238 words (about 554 MB) flat, 374 MB as a binary, so it must never be stored in ETS (insert 492 ms, lookup 255 ms) and hashing it costs about 1.0 s per call. (3) `records` does not contain the delegation rows unless a negative control injects them; the default rows come from `load_delegation!/0` reading a file at call time (`debugger_settings.ex:1375-1377`, `assert_ownership!` `:2669-2672`), so the key must also include that file's digest.

**Primary recommendation:** add `Fablebook.Test.Memo` (ETS in `test/test_helper.exs`) and memoize inside `DebuggerSettings` (call sites untouched): `assert_remainder_inventory!/3`, `assert_function_dispositions!/4` (key adds `group`), and `assert_ownership!/3`. Key = `{name, lane, sha256(graph), sha256(evidence minus :archive_root), sha256(records), sha256(delegation file)}`, computed once per outermost call; store only successful returns.

## Standard Stack

None new. Uses OTP only: `:ets`, `:crypto` (already used by `test/support/sweep_evidence.ex`), `:erlang.term_to_binary/2` with `:deterministic` (OTP 24+, so valid on the floor lane OTP 27). No Hex dependency, no ADR needed. [V: test/support/sweep_evidence.ex uses `:crypto.strong_rand_bytes`; CLAUDE.md dependency rule]

## Architectural Responsibility Map

| Capability | Primary tier | Rationale |
|------------|--------------|-----------|
| Cache table lifetime | `test/test_helper.exs` (mix process, lives for the run) | One-line removal undoes it; no process in library/host |
| Cache logic | `test/support/memo.ex` (new) | Compiled via `elixirc_paths(:test)` [V: mix.exs:40] |
| Derivation entry points | `test/support/debugger_settings.ex` | Memoizing here keeps all call sites untouched |
| Soundness proof | `test/fablebook/…_test.exs` | Not `test/contract/`, not `test/planning/` (see ADR 0021 below) |

## Architecture Patterns

### Recommended: wrap the existing public functions, hash once per outermost call

```elixir
# test/support/memo.ex
defmodule Fablebook.Test.Memo do
  @moduledoc false
  @table __MODULE__

  def create!, do: :ets.new(@table, [:named_table, :public, :set, read_concurrency: true])

  # Raising fun/0 propagates before :ets.insert, so failures are never stored.
  # No table (e.g. a script outside test_helper) fails open to the uncached path.
  def fetch(key, fun) do
    with true <- :ets.whereis(@table) != :undefined,
         [{^key, value}] <- :ets.lookup(@table, key) do
      value
    else
      _ ->
        value = fun.()
        if :ets.whereis(@table) != :undefined, do: :ets.insert(@table, {key, value})
        value
    end
  end

  # Streaming digest: peak transient memory is the largest map field, not 374 MB.
  def digest(map) when is_map(map) and not is_struct(map) do
    map
    |> Enum.sort()
    |> Enum.reduce(:crypto.hash_init(:sha256), fn {k, v}, ctx ->
      ctx |> :crypto.hash_update(bin(k)) |> :crypto.hash_update(bin(v))
    end)
    |> :crypto.hash_final()
  end

  def digest(term), do: :crypto.hash(:sha256, bin(term))
  defp bin(term), do: :erlang.term_to_binary(term, [:deterministic])
end
```

```elixir
# in DebuggerSettings: public name keeps its arity; body moves to a private compute
def assert_remainder_inventory!(graph, evidence, records),
  do: Memo.fetch(key(:inventory, graph, evidence, records), fn -> compute_inventory!(graph, evidence, records) end)

# key/4 = {name, evidence.lane.name, digest(graph), digest(Map.delete(evidence, :archive_root)),
#          digest(records), delegation_digest()}  and for dispositions {…, group}
```

```elixir
# test/test_helper.exs (first line, before ExUnit.start)
Fablebook.Test.Memo.create!()
```

**Avoid rehashing the 554 MB graph on nested calls.** `assert_function_dispositions!` calls the inventory, which calls `assert_ownership!`. Compute the fingerprint tuple once in the outermost public function and pass it to private `*_with(fp, graph, evidence, records)` variants for the inner calls; otherwise one dispositions miss pays 3 graph digests (about 3 s) [I]. If the planner prefers the smaller diff, accept nested hashing and re-measure.

**`assert_receipt!` needs no key of its own.** It calls `assert_ownership!(Map.put(graph, :receipt_lines, receipt_lines), …)` (`:1292-1293`); for real inputs `receipt_lines == graph.receipt_lines`, so the put graph equals `graph` (measured `put same receipt_lines identical term: true`) and hits the ownership entry. `assert_remainder_receipt!/4` likewise guards `receipt_lines == graph.receipt_lines` before calling the inventory (`:1325-1334`), so wrong-lane/runtime/lock/empty receipts raise before any cached call.

### Anti-patterns
- Key on `evidence` whole (never hits, random `archive_root`); key on lane label only (aliases negative controls); store `graph` in ETS (554 MB copy per lookup, 255 ms); cache a rescued value; `:erlang.phash2` alone as a content identity (see key analysis); a `Process`-dictionary or `Agent` cache (does not span test processes).

## Don't Hand-Roll

| Problem | Don't build | Use instead |
|---------|-------------|-------------|
| Content identity | Custom structural hash | `:crypto` sha256 over `term_to_binary(term, [:deterministic])` |
| Cross-test shared store | Agent/GenServer/process dictionary | Named public ETS table, created in `test_helper.exs` |
| Run-wide singleton | `:persistent_term`, app env | Forbidden by CONTEXT; ETS is sufficient (inventory lookup 1-4 ms) |
| Race handling | Locks/`:global` | None needed: all `TierSweepTest` modules are `async: false` [V: tier_sweep_test.exs:1383, :19363]; a concurrent double compute is benign (identical value inserted twice) |

## Call-site table (question 1)

Inputs at every site: `graph` = `ctx.graph` (built once in `setup_all` via `build_graph()`, `:5089-5091`) unless noted; `evidence = SweepEvidence.source_roots!()` fresh per test (equal modulo `archive_root`); `records = DebuggerSettings.records(lane)` fresh per test (equal terms). [V: tier_sweep_test.exs reads at the lines shown]

| Line | Function | Inputs | Real or altered | Notes |
|------|----------|--------|-----------------|-------|
| 7491 | dispositions `:monitor` | g, e, record | real | |
| 7653 | dispositions `:trace` | g, e, record | real | |
| 7809 | inventory | g, e, record | real | then 7812 dispositions `:callbacks` real |
| 7844 | inventory | g, e, record | real | then 7847 dispositions `:interpreter` real |
| 7933 | inventory | g, e, record | real | |
| 8078 | inventory | g, e, record | real | |
| 8094 | inventory | `incomplete_inspection` (graph with a function removed) | altered | must raise `function universe` |
| 8109 | inventory | `incomplete_exports` (graph minus an export) | altered | must raise |
| 8127 | inventory | `omitted_root_record` (records + `delegation_records` minus owner roots) | altered | must raise |
| 8139 | inventory | `duplicated_record` (delegation rows + duplicate) | altered | must raise `duplicate typed identities` |
| 8164 | dispositions `:monitor` | `forged` records (one source branch trace changed) | altered | must raise `branch route trace` |
| 8185 | dispositions x4 groups (loop) | g, e, record | real; repeats of 7491, 7653, 7812, 7847 | |
| 8547 | `assert_receipt!` | g, e, records, `graph.receipt_lines` | real | |
| 8559, 8568, 8577 | `assert_receipt!` | `[]`, wrong lane, wrong lock receipts | altered | raise `InstalledOtp.Error` in `verify_receipt_lines!`/guard before any cached call |
| 8583 | `assert_receipt!` | `wrong_source_records` | altered | reaches ownership, must raise |
| 8607 | `assert_remainder_receipt!` | real receipt | real | |
| 8629-8654 | `assert_remainder_receipt!` | `[]`, wrong lane/runtime/lock | altered | raise at the `receipt_lines == graph.receipt_lines` guard |
| 8660, 8669 | `assert_remainder_receipt!` | `wrong_source_records`; `delegation_records: []` | altered | reach inventory, must raise |
| 8698 + 13299/13301/13304 | `assert_ownership!`, `assert_receipt!`, `assert_remainder_receipt!` (via `assert_debugger_installed_wide_acceptance!`) | real | real | the other 3 invocations (8715, 8744, 8782) raise earlier (audit/parent-owner asserts) or use `drifted_settings_records` (altered delegation) |
| `records/1` (15 sites) | records | lane name | pure | 31 ms each [V]; do not memoize |

**Counts (real vs altered):** inventory-equivalent computations on the real input: 4 direct + 8 via dispositions + 2 via remainder receipt = **14 real** (collapse to 1); dispositions on the real input: 8 calls over 4 distinct groups (4 repeats); `assert_ownership!` on real input outside the inventory: 3 (`assert_receipt!` x2, direct x1). Altered-input calls that reach the heavy path and must recompute: 4 (inventory) + 1 (dispositions) + 2 (remainder receipt) + 1 (assert_receipt!) + 1 (drifted delegation at 8782) = **9**. [I for the exact count of early-raise controls; V for the listed lines]

**Side effects a cache would skip.** Reads of installed OTP debugger sources (`File.lstat`, `File.read!`, `:1581-1598`, `:2248`), `load_delegation!/0` (gz file read, 43 ms), `:code.add_patha` in a later helper (`:5328`, not on the cached paths). None of the callers uses a side effect: each only inspects the returned map or `assert_raise`. The installed sources are validated against manifest sha256 and are immutable during a run [I]; the delegation file is an archived milestone file `.planning/milestones/v0.1-phases/…/01.1.1.3.1-OWNERSHIP.jsonl.gz` that no test writes [V: grep of `File.write`/`rm` on `delegation` in tier_sweep_test.exs returned nothing]. Include the delegation digest in the key anyway, because the default rows are a hidden input.

## Cache key analysis (question 2)

Existing identities found [V: sweep_evidence.ex:315-345, tier_sweep_test.exs:12159-12330, debugger_settings.ex:1275-1298]:
- `evidence` has `lock_sha256`, `runtime_lock_sha256`, `lock_overlay`, `manifest`, `lane`, `installed`, `otp_inventory` (27,296 words, about 218 KB). These are real identities, but the whole map must be digested (cheap, under 1 ms) so any change misses.
- The graph carries `lock_sha256` and `receipt_lines` (the receipt footer sha256 is a true content identity of the installed OTP inventory), but a negative control alters `inspected` or `full_exported` WITHOUT changing either (`:8085-8109`). A receipt/lock-only key would alias the altered graph and silently skip a must-raise control. Do not use it.

Measured on the real core-lane graph (local, under load from a concurrent profile) [V: p15m/out.txt]:

| Operation | Cost |
|-----------|------|
| `:erlang.term_to_binary(graph)` | 789 ms, 373,724,934 bytes |
| sha256 of that binary | 278 ms |
| `term_to_binary` + sha256 | 964 ms (1107 ms with `[:deterministic]`) |
| `:erlang.phash2(graph, 2^32)` | 396-417 ms |
| `digest(evidence minus archive_root)`, `digest(records)` | under 1 ms each |
| ETS insert / lookup of inventory (717,144 words, about 5.7 MB) | 2 ms / 1-4 ms |
| ETS insert / lookup of the graph | 492 ms / 255 ms (never do this) |

Compared with the work saved, a graph digest of about 1.0 s per top-level call is 17 percent of one inventory (about 5.8 s), so hits pay about 1.0 s and save about 4.8 s. `phash2` is 2.5x cheaper but only 32 bits: it is a hash, not a content identity, and CONTEXT locks "content hash"; reject it as the primary key. The streaming per-field digest sketched above should be slightly cheaper in peak memory than one 374 MB binary [I, unmeasured]; the planner should measure it and fall back to the single-binary sha256 if it is not faster. Memory risk: the profile process already holds about 4 GB RSS [V: ps], so check peak RSS before and after with `/usr/bin/time -l`.

**Aliasing warnings.** (a) Never include `evidence.archive_root` in the key (never hits) and never omit anything else from evidence (omitting `installed` or `otp_inventory` could alias a wrong runtime). (b) The excluded `archive_root` is sound only because the extracted archive is fixed by `@archive_sha` verified in `load_archive!` (`sweep_evidence.ex:350-354`) and the cached results provably do not embed the path. (c) `Map.delete(evidence, :archive_root)` must not delete other keys; assert in the focused test. (d) Key must include `group` for dispositions and a function name so `:inventory`, `:ownership`, `:dispositions` never collide. (e) Digest maps by sorted `{key, value}` pairs with `:deterministic`; plain `term_to_binary` without it is not guaranteed stable for equal large maps [I].

## Floor vs core (question 4)

No test using the target functions carries `@tag :core` or `@tag :floor`; the only lane tags in the module are on the inets-trace tests (`:10096`, `:10189`, `:10304`, `:10443`) [V: grep]. The lane comes from `FABLEBOOK_FLOOR` via `SweepEvidence.lane!/1` (`sweep_evidence.ex:304-312`), so the same tests run on both lanes with `evidence.lane.name` in the key and in the returned inventory. The floor runs OTP 27/Elixir 1.18; `:erlang.term_to_binary/2` `:deterministic`, `:crypto.hash_init/update/final` and `:ets.whereis/1` all exist there [I: OTP release notes knowledge, not run locally]. `test_helper.exs` is shared by both lanes (excludes `:core` when `FABLEBOOK_FLOOR` is set). Locally I could only measure the core lane (Elixir 1.20.4/OTP 29.1.2); the floor lane is first exercised by hosted CI or a local `FABLEBOOK_FLOOR=1` run with the floor toolchain.

## Common Pitfalls

1. **Whole-evidence key.** Zero hits, no failure; the focused test must assert a hit across two `source_roots!()` calls.
2. **Aliased altered graph** via a receipt/lock-only key (above). The focused test must include an altered-graph miss built like `incomplete_inspection`.
3. **Caching a raise by `rescue`/`try` in the wrapper.** Use no rescue; let the exception escape `fetch/2` before `insert`.
4. **Hidden disk input** (delegation file) omitted from key.
5. **Hash dominates.** Nested memoized calls each rehash the graph (about 1 s). Compute the fingerprint once and pass it down.
6. **Compile gate.** `test/support` compiles under `mix compile --warnings-as-errors --force` in `mix ci` [V: mix.exs:59-64]; keep the module warning-free on Elixir 1.20 and 1.18, `@moduledoc false`, no restating comments (CLAUDE.md).
7. **ADR 0021 pairing rule** (next section): a new test under `test/planning/` plus a `.planning/REQUIREMENTS.md` or `.planning/intent/` edit in the same PR fails `ContractRuleTest`.
8. **`ctx.graph` is copied into every test process** (554 MB message copy per test, existing cost, not removed by this phase) [I]; Phase 16 or a later phase may address it.
9. **Flaky unrelated failure.** Main push run 47567626195 (head `12f60957`, post-merge #136) failed `core` on `Fablebook.Bundle.RedactTest` "128 KB ... finishes in bounded time", a timing-bound test [V: gh run view --log-failed]. If it recurs during this phase, rerun is not a quality-gate change; do not edit it here.

## ADR 0021 and where the focused test lives (question 5)

`test/planning/contract_rule_test.exs` pairs path prefixes: `{"test/contract/", ["lib/", ".github/"]}` and `{"test/planning/", [".planning/intent/", ".planning/REQUIREMENTS.md"]}`; it computes `GitDiff.changes(diff_base)` against the PR merge base and fails if both sides of a pair changed (`contract_rule_test.exs:8-21`, `git_diff.ex:15-20`) [V]. Consequences for this PR:
- `test/support/**` is in neither guarded prefix, so editing `debugger_settings.ex`, adding `memo.ex`, and editing `test/test_helper.exs` is allowed with the planning edits.
- `test/contract/tier_sweep_test.exs` must not be edited at all (recommended; zero call-site edits make this free). Even a mechanical rename would be legal only because the PR touches no `lib/**` and no `.github/**`; avoid it anyway so the unedited file is the proof.
- Put the focused test at `test/fablebook/test_memo_test.exs` (not `test/contract/`, not `test/planning/`). `test/fablebook` already holds unit tests [V: ls]. Updating `.planning/REQUIREMENTS.md` (CIPATH checkboxes) in the same PR is then allowed.
- The test exercises `Fablebook.Test.Memo` with small synthetic terms (milliseconds), not the 554 MB graph: hit on equal key; miss when graph/lane/record/delegation digest differs; `Memo.digest(Map.delete(evidence, :archive_root))` equal for two evidences differing only in `archive_root`; raising `fun` stores nothing and raises again (count calls with an Agent or `:counters`); fail-open when the table is absent; stored value `==` the original (no mutation). One further `@tag :slow`-free integration assertion is optional: calling `DebuggerSettings.assert_remainder_inventory!` twice on a real graph costs about 20 s and belongs only to the existing tier-sweep tests.

## Baseline samples (question 6)

Commands (read-only, run this session) [V]:

```bash
gh pr view <N> --json number,mergedAt,headRefOid,mergeCommit
gh run list --workflow ci.yml --commit <sha> --json databaseId,event,conclusion,headBranch
gh run view <run-id> --json event,conclusion,headSha,jobs -q '. as $r | .jobs[]
  | select(.name=="core" or .name=="floor")
  | [$r.event, ($r.headSha[0:8]), .name, .conclusion, .startedAt, .completedAt,
     ((.completedAt|fromdateiso8601)-(.startedAt|fromdateiso8601))] | @tsv'
```
(In-progress runs have `completedAt` of `0001-01-01T00:00:00Z`, which breaks `fromdateiso8601`; skip them.) Duration is job `startedAt` to `completedAt` only, so queue time is excluded. All rows below have both jobs `success`.

| Head | Source | Run | core | floor |
|------|--------|-----|------|-------|
| `6df2bbf9` (#131) | PR | [47538762020](https://github.com/szTheory/fablebook/actions/runs/47538762020) | 9:40 | 13:52 |
| `53f61854` (#133) | PR | [47557316300](https://github.com/szTheory/fablebook/actions/runs/47557316300) | 10:25 | 11:23 |
| `26b10e73` (#134) | PR | [47559711502](https://github.com/szTheory/fablebook/actions/runs/47559711502) | 10:19 | 12:57 |
| `63d85098` (#135) | PR | [47562589739](https://github.com/szTheory/fablebook/actions/runs/47562589739) | 11:31 | 10:58 |
| `0748c83b` (#136) | PR | [47566124897](https://github.com/szTheory/fablebook/actions/runs/47566124897) | 11:00 | **14:55** |
| `26e8ae5b` (#137) | PR | [47568871792](https://github.com/szTheory/fablebook/actions/runs/47568871792) | 13:28 | 11:21 |
| `0a40930e` (#131 merge) | main push | [47540157731](https://github.com/szTheory/fablebook/actions/runs/47540157731) | 13:34 | 11:01 |
| `7549ae9b` (#133 merge) | main push | [47559457952](https://github.com/szTheory/fablebook/actions/runs/47559457952) | 12:30 | 11:04 |
| `bd5c577c` (#134 merge) | main push | [47561062261](https://github.com/szTheory/fablebook/actions/runs/47561062261) | 10:30 | 14:05 |
| `c88d2b01` (#135 merge) | main push | [47564600340](https://github.com/szTheory/fablebook/actions/runs/47564600340) | 10:28 | 11:21 |

Extra same-head dispatch runs (not in stats): `53f61854` [47557318178](https://github.com/szTheory/fablebook/actions/runs/47557318178) core 13:10, floor 10:51; `63d85098` [47562588960](https://github.com/szTheory/fablebook/actions/runs/47562588960) core 10:35, floor 11:06. Excluded: `12f60957` main push [47567626195](https://github.com/szTheory/fablebook/actions/runs/47567626195) (core failed on the flaky `RedactTest`; floor 13:45); `6df2bbf9` re-run [47550116157](https://github.com/szTheory/fablebook/actions/runs/47550116157) (failure); `18ed5d86` main push [47570229488](https://github.com/szTheory/fablebook/actions/runs/47570229488) (in progress when queried; re-query at write time and add it if complete).

**Statistics over the 10 rows (seconds converted back to m:ss):**

| Job | min | median | max | mean |
|-----|-----|--------|-----|------|
| core | 9:40 | 10:45 | 13:34 | 11:20 |
| floor | 10:58 | 11:22 | 14:55 | 12:17 |

Timeout literals (read-only) [V: .github/workflows/ci.yml:21,52]: `core` 20, `floor` 15 minutes.

**Draft verdict wording:** "Floor completed in 10:58 to 14:55 (median 11:22) on ten exact-head runs against a 15-minute `timeout-minutes`. The maximum, PR #136, left 5 seconds of headroom; two further runs exceeded 13:50 (13:52, 14:05), and the median leaves 3:38. The 15-minute floor timeout therefore does not have enough headroom for run-to-run variance of up to about 4 minutes; one slower runner would cancel a green job. Core's maximum of 13:34 leaves 6:26 under its 20-minute literal. This phase does not change either literal; Phase 17 decides from these samples and the post-memoization measurement." The jump on #136 was a docs-only change, so the spread is runner variance, not content [V: CI-PERFORMANCE.md existing Phase 11/12 entries show similar floor swings of up to 2:26].

**CI-PERFORMANCE.md entry layout** (matches existing `## Hosted … — YYYY-MM-DD` entries: one heading, a lead sentence with run links, a table, then a short conclusion; no new top-level section):

```markdown
## Hosted v0.14 Phase 15 baseline and tier-sweep memoization — 2026-12-05

Exact-head `core` and `floor` job durations (job start to completion, queue excluded) from existing hosted runs of #131, #133 to #137 and their `main` runs: [table of the 10 rows with run links].
core min/median/max 9:40 / 10:45 / 13:34; floor 10:58 / 11:22 / 14:55. Verdict: [wording above]. No `.github/**` change here.

Local `test/contract/tier_sweep_test.exs --slowest 30` before and after memoization, as ratios only (machine under load): [after/before wall time, inventory computations 14 -> 1].
The PR's own exact-head `core`/`floor` times go in the 15 SUMMARY once its CI is green; the measured critical-path comparison is Phase 17.
```

## Validation Architecture (question 7)

| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.20.4 / OTP 29.1.2 locally; hosted floor 1.18 / OTP 27) |
| Config | `test/test_helper.exs`, `mix.exs` `elixirc_paths(:test)` |
| Env prefix | `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2 MIX_ENV=test` |

Cheapest first (no full suite, which another local profile is using):

1. **Compile (seconds):** `<env> mix compile --warnings-as-errors --force`
2. **Format:** `<env> mix format --check-formatted test/support/memo.ex test/support/debugger_settings.ex test/test_helper.exs test/fablebook/test_memo_test.exs`
3. **Focused cache test (milliseconds):** `<env> mix test test/fablebook/test_memo_test.exs`
4. **Guard rules for this diff:** `<env> mix test test/planning/contract_rule_test.exs` (needs `diff_base`; run with `git fetch origin main` current).
5. **Unedited existing negative controls, one lane, cheapest groups first** (each loads the 554 MB graph in `setup_all`, about 20 s plus compile): `<env> mix test test/contract/tier_sweep_test.exs --only debugger_remainder_inventory --only debugger_remainder_receipt --only saved_settings_receipt` then `--only debugger_remainder_ownership`. Tags exist [V: tier_sweep_test.exs `@tag` lines 7916-8700]. These contain all 9 altered-input controls.
6. **Before/after profile (ratios only):** `<env> mix test test/contract/tier_sweep_test.exs --slowest 30`, once on `main` (existing scratch profile) and once on the branch.
7. **Floor-lane spot check** with the floor toolchain: `FABLEBOOK_FLOOR=1 <floor env> mix test --include prod_guard --only debugger_remainder_inventory` (not run here; hosted CI is the receipt).
8. **Phase gate:** hosted exact-head green `core`, `floor`, `ci-gate`; verify `git diff --name-only origin/main` shows only `test/support`, `test/test_helper.exs`, `test/fablebook`, `.planning/**`.

Phase requirements to tests: CIPATH-02 hit/miss/raise/no-mutation, `test/fablebook/test_memo_test.exs` (Wave 0, new); controls unchanged, step 5; CIPATH-01, the table and verdict in `.planning/CI-PERFORMANCE.md` (manual review of cited run links, reproducible with the gh commands above).

Wave 0 gaps: `test/support/memo.ex`, `test/fablebook/test_memo_test.exs`. No framework install.

## Security Domain

Test-only code with no input from outside the repo: ASVS V5/V6 not applicable beyond "no secrets, no PII": run links and short SHAs only, no absolute home paths (write `~/`). No eval, no atoms from input (ADR 0004): keys are binaries/atoms literal in code. ETS is public but local to the test VM.

## Open Questions

1. **Hash cost versus projected savings.** Measured: inventory about 5.8 s, graph digest about 1.0 s. Projection (local, under load, [I]): 13 inventory hits save about 62 s, 4 dispositions repeats about 15 s, 3 extra ownership calls about 12 s, minus about 9 altered-input digests (+9 s) and 3-4 hits' digests, so roughly 70-85 s locally per lane, about 10-14 percent of a 10-12 minute hosted lane. Modest; the planner should state this as the expected size and record the real hosted delta. Recommendation: proceed (Phase 16/17 compose with it).
2. **Streaming digest versus single binary:** unmeasured peak memory and speed. Measure both in the first task; keep the simpler one if equal.
3. **`SweepEvidence.source_roots!/0` per test** (149 ms) and `InstalledOtp.verify_receipt_lines!/1` (about 3 s inside `assert_receipt!`, called twice per call) are further repeats outside the profile-confirmed set. Out of scope unless the post-change profile shows them; do not add them speculatively.
4. **Floor lane behavior is inferred**, not run locally; hosted CI is the first evidence.
5. **Does anything need the 4 dispositions results kept?** Each stores its embedded inventory (about 5.7 MB each, about 25-30 MB total); acceptable [I].

## Sources

- Files read this session: `.planning/phases/15-…/15-CONTEXT.md`, `test/support/debugger_settings.ex` (1040-1075, 1275-1420, 1570-1700, 2013-2060, 2669-2700, 5000-5020), `test/support/sweep_evidence.ex` (300-420, 691-709), `test/contract/tier_sweep_test.exs` (call-site lines above; 5089-5100; 12159-12330; 13262-13310), `test/test_helper.exs`, `test/planning/contract_rule_test.exs`, `test/support/git_diff.ex`, `test/contract/ci_shape_test.exs` (620-640), `mix.exs`, `.planning/CI-PERFORMANCE.md`, `.planning/research/2026-12-05-ci-critical-path-recommendation.md`, `.github/workflows/ci.yml` (timeout lines).
- Measurements: scratch scripts `p15m/measure.exs` and `p15m/measure2.exs` in the session scratchpad loaded a transformed copy of `tier_sweep_test.exs` (private `build_graph` made public in the copy only; repo untouched) against a copied `_build/test`; core lane only. Outputs: `p15m/out.txt`, `p15m/out2.txt`.
- Profile `p15-baseline-core.txt` has no "Top 30 slowest" section (the run was still going); only per-test timings seen: remainder inventory test 6795.9 ms.
- GitHub: `gh pr view`, `gh run list`, `gh run view --json jobs` on szTheory/fablebook, queried 2026-12-05.
