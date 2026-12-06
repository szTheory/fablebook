---
phase: 16-split-tiersweeptest
reviewed: 2026-12-05T00:00:00Z
depth: standard
files_reviewed: 12
files_reviewed_list:
  - test/support/tier_sweep_support.ex
  - test/support/tier_sweep_case.ex
  - test/support/debugger_pending_ownership.ex
  - test/support/external_transform_evidence.ex
  - test/support/parser_tokenizer_evidence.ex
  - test/contract/tier_sweep_acceptance_test.exs
  - test/contract/tier_sweep_debugger_remainder_test.exs
  - test/contract/tier_sweep_exclusions_test.exs
  - test/contract/tier_sweep_saved_settings_test.exs
  - test/contract/tier_sweep_test.exs
  - test/contract/ci_shape_test.exs
  - .planning/phases/16-split-tiersweeptest/evidence/split.exs
findings:
  critical: 0
  warning: 0
  info: 4
  total: 4
status: issues_found
---

# Phase 16: Code Review Report

**Depth:** standard. **Status:** issues_found (no blockers, no warnings).

## Summary

The split is faithful. Independent checks:

- Test count: 109 at 2213dbf; 4 + 11 + 55 + 6 + 33 = 109 now. A name-plus-preceding-`@tag` listing sorted from both sides is identical, so nothing is lost, renamed or retagged. All four new modules use `async: false` through the CaseTemplate, which forwards options to `use ExUnit.Case`. No `@tag :skip` or `@moduletag` was added.
- Bodies: I compared the sorted line multiset of the original `TierSweepTest` module (lines 1383-19361) against support plus the four test files. After `defp` to `def` and leading-whitespace normalisation, the only removed lines are the module header, the inline `Code.require_file` (now in the CaseTemplate `using`) and the `current_source` read. That read now targets `test/support/tier_sweep_support.ex`, which is correct because the identity tables moved there. Raw (non-normalised) diff of removed lines shows only formatter re-indentation of continuation and `when` lines; no heredoc or string content changed.
- Attribute rebinding: `@exclusions @exclusions ++ [@escript_debug_exclusion]` stays after the base table (support:3709 after 1484), and nothing in the original read `@exclusions` between those two positions. The two `@debugger_core_source` bindings keep their order. Every test module exposes the post-rebinding value through `attribute(:exclusions)`. `source_table_entries!` matches on `"@exclusions ["`, so the rebinding line cannot be mistaken for the table. `__DIR__` relative paths resolve identically from `test/support` and `test/contract` (`../fixtures`, `../..`, `../../.planning`).
- setup_all/on_exit: `setup_graph/0` builds a graph and registers the alias removal through `on_exit` inside the setup_all process, so it runs at module end. Install skips existing correct symlinks and removal tolerates `:enoent`. Sync modules run serially after the async ones, so module B cannot lose aliases module A still needs.
- ci_shape: `[2-9]|[1-9]\d` with `\A...\z` rejects `--partitions 1`, `04`, `100` and `4x`, and the bare floor form leaves the optional group unmatched so `leg_count` returns nil. Rules are silent only when the job is absent, and the real-file test pins that `core`, `floor` and `ci-gate` exist. Every control builds a synthetic file with `fired == [rule]` equality, so none can pass vacuously. The Phase 17 shape is a positive control.
- Scope: nothing outside `test/**` and `.planning/**`. The PII grep has 8 hits, all in `16-0x-PLAN.md` and all the required `Co-Authored-By: ... noreply@anthropic.com` trailer text or the scan pattern quoted in a criterion. No `/Users/` paths.

## Info

### IN-01: parity.exs cannot detect an async flip

**File:** `.planning/phases/16-split-tiersweeptest/evidence/parity.exs:9-12`
**Issue:** The tool drops `:async` (and `:registered`) from the compared tag map and records only per-test tags, so a module flipped to `async: true` would pass parity. I verified by hand that all four modules use `async: false`, but the recorded evidence cannot prove it.
**Fix:** Emit `mod.__ex_unit__().async` (or `mod.__ex_unit__()[:async]`) as an extra column per module, or one `M` row per module, and compare it in `compare`.

### IN-02: Every helper is now public, so the compiler no longer reports dead ones

**File:** `test/support/tier_sweep_support.ex` (about 270 `def`s, 3711-3740 accessor block)
**Issue:** `defp` to `def` plus `import Fablebook.Test.TierSweepSupport` removes unused-function warnings for this code. I found no unused helper today (scripted reference count), but regressions will be silent. The 29 `attribute/1` clauses are an extra indirection that must be kept in step with each test file's `@attr` list by hand, and a missing clause only fails at test-file compile time.
**Fix:** Optional. Add a small contract test that every `def` in the support module is referenced from a test file, or leave as is and note the trade in the module doc.

### IN-03: Alias install/remove is not safe across concurrent runs in one checkout

**File:** `test/support/tier_sweep_support.ex:3742-3751`, `test/support/guard_aggregate_evidence_paths.ex:104-140`
**Issue:** Serial sync modules within one VM are safe. Two local `MIX_TEST_PARTITION` runs in the same working tree could race between `File.lstat` and `File.ln_s!`, or have one partition's `remove` raise on `"changed during test"`. Hosted CI legs are separate runners, so it only affects local parallel partition runs.
**Fix:** Document that partitions must not share a checkout, or make `ln_s!` tolerate `:eexist` when the target matches.

### IN-04: Each of the four modules pays a full graph build

**File:** `test/support/tier_sweep_case.ex:18-20`
**Issue:** `setup_all` builds the graph per module, so unpartitioned runs do four builds where the original did one. The phase records this as accepted. The exclusions module holds 55 of the 76 split tests (4693 of about 6900 test-file lines), which caps how evenly four partitions can balance.
**Fix:** None required. Consider moving the largest tests from `tier_sweep_exclusions_test.exs` into a fifth module if Phase 17 measurements show one leg dominates.

---

_Reviewed: 2026-12-05T00:00:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
