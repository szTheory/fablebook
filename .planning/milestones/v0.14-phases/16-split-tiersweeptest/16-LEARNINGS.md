---
phase: 16
phase_name: "split-tiersweeptest"
project: "Fablebook"
generated: "2026-12-06"
counts:
  decisions: 4
  lessons: 6
  patterns: 2
  surprises: 4
missing_artifacts:
  - "16-UAT.md"
  - "16-SECURITY.md"
  - "16-VALIDATION.md"
---

# Phase 16 Learnings: Split TierSweepTest

## Decisions

### Four modules, file names chosen for the partition
`SavedSettings` (6), `DebuggerRemainder` (11), `Acceptance` (4) and `Exclusions` (55) each `use Fablebook.Test.TierSweepCase, async: false`. ExUnit partitions by sorted file index, so the file names put the four large files on four distinct legs at N=4. **Source:** 16-03-SUMMARY.md, evidence/partitions.tsv

### Pin both lanes in this PR
`ci_shape_test.exs` accepts `mix ci --partitions N` and the floor command with an optional `--partitions N` (N 2 to 99), so Phase 17 edits `.github/workflows/ci.yml` only and never a test (ADR 0021). **Source:** 16-04-SUMMARY.md

### The graph is shared across modules, not rebuilt per module
`TierSweepSupport.setup_graph` goes through `Memo.fetch(:tier_sweep_graph, &build_graph/0)`. Research had recommended against it; the first hosted floor run proved otherwise. **Source:** CI-PERFORMANCE.md, run 47590277668

### Parity is a committed comparison, not a claim
76 tests in four modules plus 33 unchanged gives 109; name, tags and `tmp_dir` multisets, AST body hashes and per-tag counts are identical before and after. **Source:** 16-PARITY.md

## Lessons

### Splitting a suite multiplies its fixed cost
Each module builds the roughly 22 s graph, so an unpartitioned run got slower (sum of per-file local times 377.9 s against 264.3 s). The saving exists only with the matrix. A split phase must either share the setup or ship with the partitioning. **Source:** 16-03-SUMMARY.md

### A job with 3:34 of headroom is one extra module from a timeout
The floor was at 14:55 of 15:00 in the Phase 15 baseline. The first split head ran 773 s of tests, never finished and was cancelled. Phase 15's verdict was correct and was ignored by the first push. **Source:** CI-PERFORMANCE.md

### Run the cheap gates before every push
`mix credo --strict` was skipped and the hosted `core` failed in 2:15 on an alias suggestion in my own change. A light, skippable `bin/pre_push` hook (format, compile with warnings as errors, credo, xref cycles, changed test files) now exists. **Source:** d7db21a6, run 47595422238

### Elixir 1.20's type checker reaches into test helpers
A type warning on a vacuous assertion forced an edit to a helper. `--warnings-as-errors` on the latest lane means a harmless-looking assertion can block a mechanical move. **Source:** 16-02-SUMMARY.md

### The plan checker catches time bombs in a pin test
The plan checker caught a time bomb in the pin test before it shipped. The new controls build their proofs from `base.yml` and synthetic text, with one durable real-file check. **Source:** 16-04-SUMMARY.md, 16-REVIEW.md

### Owner direction on speed: scoped local, hosted receipt
INT-20261205-07 asks for fast CI and judgment over gate ceremony: scoped local checks, the exact-head hosted run is the receipt, and full local lanes are reported `not-run` with that reason. **Source:** .planning/intent/sources/2026-12-05-07-fast-ci-and-judgment-over-gate-ceremony.md

## Patterns

### Generator plus verifier for a mechanical split
`split.exs generate` and `verify` (run twice, `git status` unchanged) moved 76 tests with text-identical bodies and made the parity claim reproducible. **Source:** evidence/split.exs

### Fixture proofs from synthetic text
Contract controls build their proofs from `base.yml` and synthetic strings so they cannot silently follow the real workflow when it changes. **Source:** test/contract/ci_shape_test.exs

## Surprises

### The unpartitioned run got slower, not faster
About +1:15 on core and +2:30 on floor against Phase 15's after sample. Expected in principle, larger than hoped in practice. **Source:** CI-PERFORMANCE.md

### Three heads to green
One cancelled floor, one Credo failure, then green. Two of the three were avoidable with cheaper pre-push checks. **Source:** 16-05-SUMMARY.md

### Sorted file index decides the leg
Partition assignment follows the sorted file index of the test files, so renaming a file can move work between legs. **Source:** evidence/partitions.tsv

### The Phase 15 flake candidates did not appear
Neither `RedactTest` nor `CatalogPerformanceTest` failed on the final head, but they stay open for Phase 17's "final head green". **Source:** 15-LEARNINGS.md
