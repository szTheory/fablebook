---
phase: 15
phase_name: "baseline-and-tier-sweep-memoization"
project: "Fablebook"
generated: "2026-12-05"
counts:
  decisions: 4
  lessons: 5
  patterns: 2
  surprises: 4
missing_artifacts:
  - "15-UAT.md"
---

# Phase 15 Learnings: Baseline and tier-sweep memoization

## Decisions

### Memoize inside the existing entry points, not at the call sites
`assert_remainder_inventory!/3`, `assert_function_dispositions!/4` and `assert_ownership!/3` in `test/support/debugger_settings.ex` wrap their derivation in `Memo.fetch`, so the 20,202-line contract test stays byte-identical and ADR 0021 is never in play. **Source:** 15-CONTEXT.md, 15-02-SUMMARY.md

### The key is a content digest, with `archive_root` removed
`Fablebook.Test.Memo.fingerprint/5` hashes lane, graph, evidence minus `:archive_root`, records and a digest of the delegation file (plus the group for dispositions). `archive_root` is a random per-call temp directory, so keeping it made every call a miss. **Source:** 15-RESEARCH.md

### Negative controls call the uncached derivation directly
`run_ownership_controls!` calls the private `ownership!/3`. Digesting an altered 554 MB graph before missing would have cost about 1 s per control and bought nothing. **Source:** 15-02-SUMMARY.md, plan-check finding 3

### The floor timeout is recorded, not changed
Phase 15 measured 11 exact-head samples and recorded that 15 minutes leaves 5 s at the maximum (14:55). The literal is a `.github` change and belongs to Phase 17. **Source:** 15-CONTEXT.md, CI-PERFORMANCE.md

## Lessons

### Measure the key before trusting the cache
Hashing the graph costs about 1 s and storing it in ETS costs 255 ms to 492 ms, so the cache stores only the 5.7 MB result and recomputes the digest. A guess at "cache the graph" would have lost the saving. **Source:** 15-RESEARCH.md

### A plan check that reads the real files catches what research missed
The checker found that an unconditional `Memo.create!()` in `test/test_helper.exs` would break `floor_selection_test.exs`, which runs the real helper in a bare subprocess, and that 15-03's only CIPATH-01 check already passed at HEAD. Both were fixed before execution. **Source:** plan-check report

### "Passes at HEAD" checks prove nothing
Several planned acceptance commands passed before any change. Every check needs a `[HEAD=fail EXPECT=pass]` or a stated invariant label; a second discriminating check (ETS size 1, then 6) was added. **Source:** 15-02-PLAN.md

### A deliberately broken key is the best soundness test
A label-only key made two of seven focused tests and two of six unedited tier-sweep controls fail, and a store-the-failure wrapper did the same. That is proof the controls exercise the key. **Source:** 15-01-SUMMARY.md, 15-02-SUMMARY.md

### One hosted sample is not a result
Core 8:56 and floor 8:54 against medians of 10:52 and 11:21 look like 0.8, but the spread is 2 to 3 minutes. The honest claim is "consistent with the local 0.775", and Phase 17 owns the real comparison. **Source:** CI-PERFORMANCE.md

## Patterns

### ETS-backed memo that fails open
`Memo.fetch/2` runs the derivation uncached when the table is absent, stores only returns, and has no `rescue`; a raise therefore never reaches `store`. **Source:** test/support/memo.ex

### Guard test-helper additions for the bare-subprocess contract test
Anything added to `test/test_helper.exs` has to load where only a stub `Fablebook.Test.GitDiff` exists. Pair the guard with a test that the table exists in the real suite so a miswired path cannot silently disable the cache. **Source:** 15-REVIEW-FIX.md

## Surprises

### The evidence carries a random path
Every extraction produced a fresh `archive_root`, which silently defeats any whole-evidence key. **Source:** 15-RESEARCH.md

### The delegation rows are not in `records`
They are read from a gz file at call time, so the file digest must be part of the key. **Source:** 15-RESEARCH.md

### Two wall-clock tests flaked on hosted runners
`Fablebook.Bundle.RedactTest` (3,090,429 µs against 3,000,000) failed run 47567626195 and `Fablebook.CatalogPerformanceTest` failed run 47576004588. Both contradict ADR 0015's deterministic-proxy rule and block "final head green" for Phase 17. Not changed here. **Source:** CI-PERFORMANCE.md

### Saving per-call is mostly the inventory
`assert_receipt!` still spends 6.6 to 8.7 s per call (`verify_receipt_lines!` twice plus the graph digest), so the receipt tests are the next memoization candidate if a later profile still shows them. **Source:** 15-02-SUMMARY.md
