---
phase: 13-library-scenario-bundle
plan: 01
subsystem: dependencies-and-definition-tests
tags: [adr, lazy_html, test-only, prod-guard, adr-0021]
requires: []
provides:
  - ADR 0030 (test-only lazy_html oracle, vendored tokenizer, transient-process reading)
  - root test-only lazy_html dependency in both lockfiles
  - prod-absence refutation for Mix.Tasks.Fablebook.Bundle
affects: [13-02, 13-03, 13-04, 13-05]
tech-stack:
  added: [lazy_html (test-only), cc_precompiler, elixir_make, fine]
  patterns: [definition-first contract tests, exact-string dependency allowlist]
key-files:
  created:
    - docs/adr/0030-bundle-tokenizer-test-oracle.md
  modified:
    - docs/adr/README.md
    - docs/adr/0018-dependency-budget.md
    - mix.exs
    - mix.lock
    - mix.floor.lock
    - bin/verify_root_dependency_boundary
    - test/support/sweep_evidence.ex
    - hosts/operator/test/bundle_test.exs
    - test/contract/prod_guard_test.exs
key-decisions:
  - "ADR 0030 supersedes the ADR 0028 clause freezing the root lockfiles; root test-only lazy_html only"
  - "redact/1 callback dropped and selector is at least three segments (recorded in 13-CONTEXT.md amendments)"
requirements-completed: [LLM-04, SEC-04]
duration: 40 min
completed: 2026-12-05
status: complete
commits: 3
plan_head_before: a56ec4e35c9a9d6b483478e9b4525dd73c53ee5d
plan_head_after: 0b31b66113ce235540a3c5be7e9b0953bf8b996e
actuals:
  tokens: 18000
  tasks: 3
  commits: 3
---

# Phase 13 Plan 01: Definition and dependency PR (PR-A) Summary

PR-A content: ADR 0030 plus a test-only `lazy_html` oracle dependency with exact-string guards, and two definition-first test edits, with no `lib/` or `.github/` change.

## Accomplishments

- ADR 0030 accepted and indexed; ADR 0018 vendored list and Q20 amendment record `Fablebook.HTML.Tokenizer`.
- Root `mix.exs` declares `lazy_html ~> 0.1.16` as `only: :test, runtime: false`; both root lockfiles gain exactly four lines (4 added, 0 deleted), copied from the host lockfile.
- `bin/verify_root_dependency_boundary` allows exactly the five new strings and its self-test rejects `runtime: true`, wrong checksum, wrong version and a deleted line; `test/support/sweep_evidence.ex` strips the four lock entries.
- v0.8 sibling-Scenario assertion removed from the operator bundle test; the prod guard now refutes `Mix.Tasks.Fablebook.Bundle` in a prod build.

## Task Commits

1. Task 1: `8b966d8` docs(13-01): ADR 0030, ADR 0018 amendment, ADR README row
2. Task 2: `e71e52a` chore(13-01): test-only lazy_html with coupled guards
3. Task 3: `0b31b66` test(13-01): definition-first test edits

## Verification

| Command | Result |
|---|---|
| `bin/planning_health` | pass |
| `mix format --check-formatted` | pass |
| `mix compile --warnings-as-errors` | pass |
| `bin/verify_root_dependency_boundary` (self-test and delta) | pass |
| `mix test test/contract/sweep_evidence_lock_test.exs test/contract/dependency_budget_test.exs` | 12 passed |
| `mix test test/planning` | 55 passed |
| `cd hosts/operator && mix test test/bundle_test.exs --warnings-as-errors` | 16 passed |
| `mix test test/contract/prod_guard_test.exs --include prod_guard` | 1 passed |
| `mix test test/contract/tier_sweep_test.exs` | 107 passed, 2 excluded |
| `mix credo --strict` | no issues |
| `FABLEBOOK_FLOOR=1 mix deps.get --check-locked` | pass |
| Cheap contract set with `--include prod_guard --include release` | 202 of 203 passed; 1 environmental failure (see below) |
| `mix deps.unlock --check-unused` | not-run reliably: the first run followed the floor `deps.get` and reported lock mismatch; it was not re-run after restoring the core deps |
| `mix ci`, `bin/lane floor test` | not-run (left to hosted CI on the exact head) |
| Hosted CI on the exact PR head | not-run (the orchestrator publishes) |

`git diff --name-only origin/main...HEAD` lists no `lib/` or `.github/` path.

## Deviations from Plan

None - plan executed exactly as written, with one environmental finding.

**Environmental finding (not a regression):** `test/contract/tarball_test.exs` fails locally with `missing: "lib/.DS_Store"`. The file is a gitignored, untracked macOS artifact dated 2026-12-01, absent from a clean checkout and from CI. It was left in place (not created by this plan). The test is reported as fail-locally, not pass.

**Plan assumption note:** running `FABLEBOOK_FLOOR=1 mix deps.get` rewrites `deps/` to floor versions; `mix deps.get` was re-run afterwards to restore the core lane before further tests.

## Known Stubs

None.

## Threat Flags

None.

## Self-Check: PASSED

Files and the three commits above exist on the branch; `commits:` measured from the ledger.
