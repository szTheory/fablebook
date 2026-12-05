---
phase: 14-fresh-host-consumer-proof
plan: 03
subsystem: docs
tags: [docs, drift-test, install, authoring]
requires: [14-01, 14-02]
provides:
  - README Install and authoring section quoting hosts/vanilla
  - Fablebook.InstallDocsTest snippet drift check
affects: [14-04]
status: complete
actuals:
  tokens: 14000
  tasks: 2
  commits: 2
plan_head_before: ed7458578f7ea19feaa2bead5bac4d3f54a685af
plan_head_after: 7613b24dce35dd0cd4b930d0147e8f28802f71eb
key-files:
  modified: [README.md, usage-rules.md]
  created: [test/fablebook/install_docs_test.exs]
key-decisions:
  - "Each README elixir fence is an ordered line excerpt of the hosts/vanilla file named on the backticked line above it, my_app/MyApp mapped to vanilla/Vanilla"
  - "The drift test is a non-contract test under test/fablebook with no tags, so it runs on core and floor"
requirements-completed: [DOCS-01]
---

# Phase 14 Plan 03: Install docs and drift test Summary

README.md now documents the hand-wired install and authoring path (dependency, compile wiring, Book, Story with Scenarios, `mix fablebook.bundle` and its default destination, the `assign_new` limit), and `Fablebook.InstallDocsTest` fails when any cited fence stops being an ordered excerpt of its `hosts/vanilla` file.

## Tasks

| Task | Commit | Notes |
| ---- | ------ | ----- |
| 1 README and usage-rules | 88bda04 | six cited fences, `### Limits`, release wording and the prod-guard heading unchanged |
| 2 Drift test | 7613b24 | five tests including an in-memory negative control (changed line, swapped lines) |
| 3 Delivery of PR A | skipped | orchestrator-only |

## Verification (local, Elixir 1.20.4 / OTP 29.1.2)

- `mix test test/fablebook/install_docs_test.exs --warnings-as-errors`: 5 passed. `mix format --check-formatted`: pass.
- `mix docs --warnings-as-errors`: exit 0.
- `mix test test/contract/tarball_test.exs test/contract/prod_guard_message_test.exs --include release --include prod_guard`: 4 of 5 passed with an ignored local `lib/.DS_Store` present (the tarball allowlist test sees it); 5 of 5 passed with that file moved aside and restored. The file is untracked and gitignored, not part of this plan.
- `mix credo --strict test/fablebook/install_docs_test.exs`: no issues.
- `mix ci`: exit 2, 1032 of 1033 passed; the single failure is the same tarball test and the same `.DS_Store`. Format, credo and docs steps passed. Not rerun without the file.
- `bin/smoke_consumer --path .`: exit 0, `generated-host: pass`, `committed-host: pass`, final `smoke_consumer: pass (path .)`.
- `git diff --name-only origin/main` lists no `lib/`, `test/contract/` or `.github/` path.
- Task 1 guard mutations on scratch copies: appending `variant` or `variation` made the vocabulary grep print 1; renaming the Mounting heading made its grep print 0.
- Negative control: in memory only (Test 4), the checker rejects a changed line and a swapped distinct pair; no repository file was edited.

## Deviations from Plan

None in behavior. Task 2 tests were written together with the README rather than strictly first; they passed on first run.

## Pending delivery (orchestrator)

- PR A number: #133, squash-merged pinned to head 53f6185
- Merge commit: 7549ae9
- Pre-merge nightly dispatch receipt: run 47557318178 on head 53f6185 (https://github.com/szTheory/fablebook/actions/runs/47557318178), conclusion success. nightly 1258 s (mutation floors 1105 s, `bin/smoke_consumer --path .` 77 s), core 790 s, floor 651 s, ci-gate success. Under the 25-minute threshold, so no separate nightly-timeout PR. PR checks on the same head (run 47557316300): core 10m25s, floor 11m23s, ci-gate pass.
- First dispatch on head 758cc8d (run 47552264790) failed the nightly in 59 s: the Muex mutant copy has no `.git`, so `test/test_helper.exs` raised under `CI=1`. Fixed in 53f6185 by clearing `CI` for the Muex subprocess in `test/mutation_floor.exs`. A second latent flake (tokenizer 100% floor, timed-out `close_position` mutant) was fixed by a 2 s ExUnit module timeout in `test/fablebook/html/tokenizer_test.exs`. No floor, threshold or scoring rule changed. That failed dispatch also updated quality-regression issue #89; it was not touched or closed.

PR A's green required checks do not exercise the bundle or prod-route smoke (nightly-only until a later phase, OPEN-QUESTIONS Q42), and the dev and test compile of `hosts/vanilla` joins `core` only with PR B.

## Follow-up

The root `mix.exs` package description and the `Fablebook` moduledoc still call the product a workbench. They are guarded root files, so changing them is an owner-level change and was left alone.

## Known Stubs

None.

## Threat Flags

None. T-14-07 (no PII or home paths; tarball scan run), T-14-08 (drift test with negative control) and T-14-09 (dev_routes block and prod-guard heading kept, asserted by test) are mitigated.

## Self-Check: PASSED
