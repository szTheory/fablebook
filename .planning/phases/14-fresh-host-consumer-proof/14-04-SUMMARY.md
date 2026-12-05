---
phase: 14-fresh-host-consumer-proof
plan: 04
subsystem: ci
tags: [ci, headroom, vanilla-host]
requires: [14-01, 14-02, 14-03]
provides:
  - bin/verify_operator_host shared by core and floor
  - core step that compiles hosts/vanilla (dev and test)
affects: [ci]
status: complete
actuals:
  tokens: 9000
  tasks: 2
  commits: 2
plan_head_before: 16207c5
plan_head_after: a6801114b7551c73cadb89b5f30731cf5c12fc4e
key-files:
  created: [bin/verify_operator_host]
  modified: [.github/workflows/ci.yml, .planning/CI-PERFORMANCE.md]
key-decisions:
  - "The vanilla check joins core only; floor is unchanged apart from the shared script"
  - "core timeout-minutes 15 to 20; the nightly literal stays 30 (hosted nightly measured 1258 s on the PR A head)"
  - "No cache step added; the per-host cache key stays deferred (ADR 0020 deviation, OPEN-QUESTIONS Q42)"
requirements-completed: [CI-01, QA-04]
---

# Phase 14 Plan 04: CI headroom and vanilla check Summary

`ci.yml` drops from 246 to 230 lines (cap 250) by folding the repeated operator-host steps of `core` and `floor` into `bin/verify_operator_host`, `core` now runs `bin/verify_vanilla_host` before `mix ci`, and the nightly mutation step is labelled `Run the mutation floors`. Every job, lane, gate and test file is kept.

## Tasks

| Task | Commit | Notes |
| ---- | ------ | ----- |
| 1 `bin/verify_operator_host` | df1a5bb | same two test groups, flags and order, then `exec verify_operator_host_prod`; no lane variable touched |
| 2 `ci.yml` | a680111 | one `Check the operator host` step in core, one `Check the operator host against floor pins` step in floor, `Check the vanilla host` in core, core timeout 20, nightly label; CI-PERFORMANCE.md updated in the same commit |
| 3 Delivery of PR B | skipped | orchestrator-only |

## Verification (local, Elixir 1.20.4 / OTP 29.1.2)

- `bash -n` on both scripts: exit 0. Acceptance greps: operator script group counts 1/1/1, `FABLEBOOK_FLOOR` 0, swallow constructs 0; ci.yml: operator step 2, vanilla step 1, mutation label 1, old label 0, `paths:` 0, workflow files 3, core `timeout-minutes: 20` 1, no line over 120 characters.
- `mix test test/contract/ci_shape_test.exs`: 71 passed, unedited. `git diff origin/main` touches no `test/contract` or `test/fixtures/ci_shape`; the `ci-gate` job text is byte-identical to origin/main; `mix.exs`, `mix.lock`, `mix.floor.lock` unchanged; `bin/verify_root_dependency_boundary`: exit 0.
- `actionlint .github/workflows/ci.yml`: only the known `queue` key diagnostic that the `security` job already ignores.
- `MIX_ENV=test bin/verify_operator_host` (core lane): exit 0, 23 tests in the last group, production boundary passed.
- `FABLEBOOK_FLOOR=1 MIX_ENV=test bin/verify_operator_host` after floor `deps.get --check-locked`: exit 0. That `deps.get` printed "Found packages with security advisories" for the operator floor pins; it exited 0 and is pre-existing, not part of this plan.
- `bin/verify_vanilla_host`: exit 0 (warm deps), "No retired or security advisory packages found".
- Guard mutations on scratch copies: removing `run: mix ci` made its grep print 0; adding `paths:` under `pull_request` made that grep print 1; a fourth workflow file made the count 4.

## Measured times and boundaries

- PR A hosted: PR checks `core` 10m25s, `floor` 11m23s; pre-merge dispatch `core` 790 s, `floor` 651 s, `nightly` 1258 s (under the 25-minute threshold, so no nightly raise). Recorded in `.planning/CI-PERFORMANCE.md` with a pointer to `.planning/research/2026-12-05-ci-efficiency-fanout.md`.
- PR B exact-head receipts (run 47559711502, head 26b10e7): `core` 10m19s, `floor` 12m57s (15-minute timeout, 2m03s headroom), `Check the vanilla host` 32 s, `Check the operator host` 56 s on core and 67 s on floor, `ci-gate` pass. The pre-merge nightly dispatch for this phase ran on PR A's head (run 47557318178, nightly 1258 s), so `core` was revisited against that receipt: no change to the nightly timeout literal.
- PR B: #134, squash-merged as bd5c577 with `gh pr merge --squash --match-head-commit 26b10e732224aa7292a1c8172bde93c9ffe4657f` after `ci-gate` went green on that exact head. No commit followed the checks. Post-merge push run on main: 47561062261.
- Evidence boundary: until this PR merges, `core` does not run the dev and test compile of `hosts/vanilla`; PR A's receipt proves that compile through the core step only after PR B. The bundle and prod-route smoke stays nightly and release pull request only until a later phase (Q42).
- Cache-key deferral: ADR 0020 names a per-host cache key; the operator host has none either. The vanilla step does a cold `deps.get` and compile. This is the ADR 0020 deviation recorded as OPEN-QUESTIONS Q42, together with the deferred floor lockfile and Installer for `hosts/vanilla`. No cache step was added.
- The local `act` no-retry stop (STATE.md inherited stops, CI-PERFORMANCE.md) stays in force; `act` was not run.

## Deviations from Plan

None. The plan's optional cache step was not needed and was not applied.

## Known Stubs

None.

## Self-Check: PASSED

`bin/verify_operator_host` exists and is executable; commits df1a5bb and a680111 are on `gsd/v0.13-ci-headroom`.
