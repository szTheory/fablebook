---
phase: 15-baseline-and-tier-sweep-memoization
reviewed: 2026-12-05T00:00:00Z
depth: standard
files_reviewed: 5
files_reviewed_list:
  - test/support/memo.ex
  - test/support/debugger_settings.ex
  - test/test_helper.exs
  - test/fablebook/test_memo_test.exs
  - .planning/CI-PERFORMANCE.md
findings:
  critical: 0
  warning: 2
  info: 4
  total: 6
status: issues_found
---

# Phase 15: Code Review Report

**Depth:** standard. **Status:** issues_found (no blockers).

## Summary

The memoization is sound for every control path I traced. Failures are never cached: `fetch` stores only after `fun.()` returns, and nothing rescues. A missing table fails open to an uncached run. `run_ownership_controls!` now calls the private uncached `ownership!/3`, so every negative control still exercises fresh code. Real-input callers go through the cached public functions. The CI-PERFORMANCE numbers recompute correctly. I re-derived the core and floor min, median, max and mean over all 11 rows, and spot-checked `6df2bbf9`, `0748c83b` and `18ed5d86` against `gh run view`; they match. Two key-completeness gaps and four minor items remain.

## Warnings

### WR-01: Key omits archive_root content although ownership can read from it

**File:** `test/support/memo.ex:36`, `test/support/sweep_evidence.ex:749`
**Issue:** `fingerprint` drops `:archive_root` entirely. `SweepEvidence.source_file!` falls back to `Path.join(evidence.archive_root, row["path"])` when the installed file is `:enoent`, and `DebuggerSettings` reaches it through `SweepEvidence.resolve!`. So archive bytes are an input of `ownership!`/inventory that is not keyed. Today every archive is extracted from the same pinned archive, so this is latent. A future test that corrupts an archive file (as `tier_sweep_test.exs:7120` does, via `resolve!` directly) and then calls `assert_ownership!`, `assert_remainder_inventory!` or `assert_function_dispositions!` with otherwise-equal args would hit a stale success. The negative control would pass vacuously.
**Fix:** Either add a digest of the archive manifest and file digests to `extra`, or document and test that those entry points must never receive a mutated archive. The cheapest guard is for `fingerprint` to take `evidence.manifest` into the key whenever it is present.

### WR-02: Silent fail-open guard in test_helper hides a disabled memo

**File:** `test/test_helper.exs:1`
**Issue:** `if Code.ensure_loaded?(Fablebook.Test.Memo), do: ...create!()` skips creation silently. `test/support` is always compiled via `elixirc_paths`, so the guard can only mask a miswired path. The suite would then still pass but lose the whole speedup (and the "14 to 1" inventory claim) with no signal. `create!` also raises `ArgumentError` if the table already exists (for example when the helper is re-run in a long-lived `iex -S mix test`).
**Fix:** Call `Fablebook.Test.Memo.create!()` unconditionally. If idempotence is wanted, make `create!` return early when `:ets.whereis(@table) != :undefined`.

## Info

### IN-01: Test asserts language semantics

**File:** `test/fablebook/test_memo_test.exs:~125`
**Issue:** "a caller modifying a returned value does not change the stored one" tests Erlang immutability, which cannot fail. It adds no regression protection.
**Fix:** Delete it.

### IN-02: Redundant trailing assertion

**File:** `test/fablebook/test_memo_test.exs:~118`
**Issue:** The final `assert_raise` in "with the table absent..." repeats the raise behaviour already covered by the preceding test.
**Fix:** Remove that line.

### IN-03: Per-test archive_root paths inside `installed` defeat sharing

**File:** `test/contract/tier_sweep_test.exs:419,823,1309`
**Issue:** Several tests build `installed` from `Path.join(archive_root, "missing-...")`. `installed` is keyed, so these tests never share entries. This is a safe miss, not a staleness bug. It does mean the "inventory computations on real inputs 14 to 1" figure covers only real-evidence tests.
**Fix:** None required. Note it beside the profile figure.

### IN-04: CI-PERFORMANCE wording

**File:** `.planning/CI-PERFORMANCE.md` (Excluded or extra paragraph)
**Issue:** "floor passed in 13:45 by the earlier research query; the recompute from run history gives 13:45 as well" reads as process narration. The verdict is honest: floor headroom of 0:05 against a 15-minute timeout, the hosted after-sample marked `not-run`, and the floor profile ratio marked `not-run`. No absolute home paths or PII found; the URLs are public repo links. Memo digest design is sound: sorted map reduce, self-delimiting `term_to_binary(:deterministic)` frames, so there are no framing collisions, and structs hash whole. Style: no comments, vocabulary clean.
**Fix:** Reduce the sentence to "floor passed in 13:45".
