---
phase: 14
phase_name: "fresh-host-consumer-proof"
project: "Fablebook"
generated: "2026-12-05"
counts:
  decisions: 7
  lessons: 9
  patterns: 5
  surprises: 5
missing_artifacts:
  - "14-UAT.md"
---

# Phase 14 Learnings: Fresh-Host Consumer Proof

## Decisions

### The sample Stories are `header` and `icon`, not `button`
The generated `button` component calls `assign_new`, which the bundle task cannot render without a running endpoint, so it cannot be bundled. The Book uses `CoreComponents.header/1` (two Scenarios with slots) and `icon`, and the limit is documented in the README and usage rules.

**Rationale:** the bundle task renders without starting the app; picking components that render purely keeps the proof honest and avoids a library change.
**Source:** 14-RESEARCH.md, 14-CONTEXT.md, OPEN-QUESTIONS Q41

### The generated-host smoke stays nightly-only
`bin/smoke_consumer` runs in the nightly job, with a hosted `workflow_dispatch` receipt before merge. The PR lane runs `bin/verify_vanilla_host` (lock check, hex audit, dev and test compile) plus the docs drift test.

**Rationale:** `ci.yml` has no headroom for a new job and the bundle and prod-route proof is slow; the owner-approved recommendation placed it nightly. Not a lowered gate.
**Source:** 14-02-SUMMARY.md, 14-VALIDATION.md, OPEN-QUESTIONS Q42

### One shared script for the operator-host steps
`bin/verify_operator_host` runs the same two test groups, flags and order in `core` and `floor`, then `exec`s the prod-boundary script. `ci.yml` went from 246 to 230 lines with no gate, lane or job removed.

**Rationale:** the duplicated steps consumed the line cap; a script keeps one definition per behavior.
**Source:** 14-04-SUMMARY.md

### Two PRs plus a docs closeout, sequenced by ADR 0021
PR A (host, smoke, docs, nightly fixes) touched no `lib/`, `test/contract/` or `.github/`; PR B changed only `.github/workflows/ci.yml` and `bin/`. Closeout (review fixes, verification, learnings) is a third docs-and-tests PR.

**Rationale:** ADR 0021 forbids a contract test and the implementation it guards in one PR.
**Source:** 14-CONTEXT.md, 14-03-SUMMARY.md, 14-04-SUMMARY.md

### The nightly timeout literal stays at 30
The hosted nightly measured 1258 s (mutation floors 1105 s, smoke 77 s) on the PR A head, under the plan's 25-minute threshold, so no separate timeout PR.

**Rationale:** raise a timeout only on measurement.
**Source:** 14-03-SUMMARY.md

### The CI critical-path work is a recommended next milestone, not Phase 14 scope
A five-lens fan-out found one 20,202-line contract module is about 54% of a serial test run. The memoize, split and partition-matrix work needs two ADR 0021-ordered PRs and `ci.yml` headroom, so it is recorded as a recommendation.

**Rationale:** it is new scope; the owner asked to close v0.13, then start a proper new milestone.
**Source:** .planning/research/2026-12-05-ci-efficiency-fanout.md, INT-20261205-04

### The tokenizer test module gets a 2 s ExUnit timeout
A mutant that loops forever made the 100% tokenizer floor flaky (killed or timed out depending on timing). A module-level 2 s timeout kills it deterministically. No floor or scoring rule changed.

**Rationale:** the slowest tokenizer test measured 63 to 70 ms locally, about 29x headroom.
**Source:** 14-REVIEW-FIX.md, 14-REVIEW.md WR-03

## Lessons

### Hosted-only code paths hide defects until they are dispatched
The Muex mutation floors had never run on hosted CI. The first dispatch failed in 59 s: the mutant copy has no `.git`, so `test_helper.exs` raised under `CI=1` before any mutant ran. A second latent flake (timed-out tokenizer mutant) appeared only after that. A pre-merge `workflow_dispatch` on the exact head found both before a scheduled run would have.

**Context:** the weekly Muex run was due Mon 2026-12-07.
**Source:** 14-03-SUMMARY.md

### A failed non-PR dispatch has a side effect
The nightly job's failure step files into the open quality-regression issue (#89, an owner gate). The dispatch commented on it. Dispatching a workflow is not free of outward effects.

**Context:** the issue was not touched or closed.
**Source:** 14-03-SUMMARY.md

### Local timings under-predict hosted timings for subprocess-heavy work
The six mutation floors took about 7 to 8 minutes locally and 18m25s hosted (about 2.5x). Estimate hosted cost before sizing a timeout.

**Context:** nightly 1258 s of a 1800 s budget.
**Source:** 14-03-SUMMARY.md, 14-VALIDATION.md

### Profile before optimizing CI
Caching, setup and compile are under 3% of the critical path; the suite is about 95% serial and one test module is 54% of it. Five lenses agreed that only the suite itself is worth attacking.

**Context:** core and floor take 10 to 14.5 minutes; everything else finishes in under a minute.
**Source:** .planning/research/2026-12-05-ci-efficiency-fanout.md

### An "ordered subsequence" drift test is weaker than its name
The first drift test matched README lines anywhere in order, so `end` and `]` matched later in the file and a line moved out of its block still passed. The review and the validation audit both found it; the fix requires contiguous runs and bounded elisions, then a second review found the elision marker itself could hollow a fence out.

**Context:** every new matcher needs an in-memory negative control that fails when the matcher is broken.
**Source:** 14-REVIEW.md WR-01, 14-REVIEW-2.md, 14-VALIDATION.md G1

### A verdict line must name what did not run
`smoke_consumer: pass` was printed even with two steps `not-run`. The honesty rule is satisfied only if the verdict itself lists them; the fix puts `not-run: ...` in the verdict and rejects `--checksum` outside `--hex`.

**Context:** CLAUDE.md honesty rule.
**Source:** 14-REVIEW.md WR-02

### Threat IDs must be unique across a phase's plans
`T-14-13` was claimed by two plans, which hard-stops execute-phase before any dispatch. Renumber the later plan's register when planning, not at execution.

**Context:** caught by the pre-dispatch gate.
**Source:** 14-03-PLAN.md, 14-04-PLAN.md

### Check the remote branch name before the first push
The first draft PR was opened from a branch name that already existed on the remote with a pre-squash head, so the push was rejected and the PR showed the wrong head. A force push was denied by the permission classifier, so the work moved to a fresh branch name and the mis-headed draft was closed.

**Context:** the stale remote branch came from an earlier milestone-start PR that had been squash-merged.
**Source:** PR #132 and #133 history

### Local environment traps that cost time
`lib/.DS_Store` (git-ignored) fails the tarball allowlist test locally while hosted CI passes. Scripts that `cd` into a temp dir need `ASDF_ELIXIR_VERSION` and `ASDF_ERLANG_VERSION` or asdf exits 126. `gh pr checks` immediately after opening a PR reports "no checks" for a few seconds, so a watcher that treats that as completion exits early.

**Context:** hit during execution and verification.
**Source:** 14-03-SUMMARY.md, 14-VALIDATION.md N4

## Patterns

### Pre-merge workflow_dispatch on the exact head
When a lane runs only on schedule or release PRs, dispatch the workflow on the PR head before merging and record run URL, head SHA and per-step durations as the receipt.

**When to use:** any change whose proof lives in a job the PR lane skips.
**Source:** 14-03-SUMMARY.md

### Merge pinned to the reviewed head
`gh pr merge --squash --match-head-commit <sha>` after `ci-gate` is green on that head; put receipts in a later commit so the checked head never goes stale.

**When to use:** every delivery PR.
**Source:** 14-04-SUMMARY.md, 14-SECURITY.md T-14-13 and T-14-14

### In-memory negative controls for new checkers
A checker is proven by feeding it a broken input in memory (a moved line, a swapped pair, an all-elision fence) and asserting rejection, without ever editing a repo file.

**When to use:** drift tests, guards, anything that claims to fail.
**Source:** 14-03-SUMMARY.md, 14-REVIEW-FIX.md

### Fan-out lenses, then one synthesis
Run independent read-only lenses in parallel from a shared fact base (measured data and hard constraints), include one adversarial or governance lens, and synthesize one ranked recommendation with a forbidden list.

**When to use:** milestone starts and efficiency work.
**Source:** .planning/research/2026-12-05-ci-efficiency-fanout.md

### Two-loop review cap with test-verified fixes
Review, fix, re-review once; fixes found by the second review are verified by tests, not a third review.

**When to use:** phase closeout.
**Source:** 14-REVIEW-2.md

## Surprises

### Generated host resolved newer than the floor
`hosts/vanilla/mix.lock` resolved Phoenix 1.8.17 and LiveView 1.2.15, so the host runs the latest patch rather than the project floor.

**Impact:** the host proves compatibility at the top of the range, not the floor; the floor lockfile stays deferred.
**Source:** 14-01-SUMMARY.md

### `phx.new` runs `git init`
The nested `.git` has to be removed before the generated host is committed.

**Impact:** a gitlink check is part of the host verification.
**Source:** 14-RESEARCH.md

### The first smoke run failed on its own path handling
Resolving `--path .` after a `cd` skipped the committed-host check.

**Impact:** `source_dir` is resolved before changing directory.
**Source:** 14-02-SUMMARY.md

### Hosted durations vary a lot on identical code
Hosted core and floor durations ranged from 10 to 14.5 minutes across runs of the same code, so a single run proves nothing about a CI change.

**Impact:** compare several exact-head runs before and after any pipeline change.
**Source:** .planning/CI-PERFORMANCE.md

### Floor-lane headroom is thinner than the core lane
PR B's floor took 12m57s against a 15-minute timeout, about 2 minutes of headroom.

**Impact:** a future partition matrix or added step should be measured against the floor lane first.
**Source:** 14-VALIDATION.md N3
