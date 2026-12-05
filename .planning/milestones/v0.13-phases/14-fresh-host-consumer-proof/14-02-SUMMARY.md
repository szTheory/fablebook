---
phase: 14-fresh-host-consumer-proof
plan: 02
subsystem: testing
tags: [smoke, consumer-proof, bundle, nightly]
requires: [14-01]
provides:
  - bin/smoke_consumer renders, bundles and prod-checks a fresh vanilla host and the committed hosts/vanilla
affects: [14-03, 14-04]
status: complete
actuals:
  tokens: 25000
  tasks: 2
  commits: 1
plan_head_before: ebde88372892b709cba18fc0e5ee39ef70f7f1d6
plan_head_after: 613a901
key-files:
  modified: [bin/smoke_consumer]
key-decisions:
  - "check_host runs identically on the generated host and hosts/vanilla; wiring-line parity is grep-checked against both"
  - "Overlay and committed-host reads come from repo_root (the script's own checkout), never --path"
requirements-completed: [QA-04, LLM-01]
---

# Phase 14 Plan 02: Rendering and bundling smoke Summary

`bin/smoke_consumer` now generates a fresh `phx.new 1.8.16` host named `vanilla`, applies the hand wiring and the overlay Book and Stories, compiles with warnings as errors, bundles `vanilla/header/with_subtitle` and `vanilla/icon/check` with no-browser assertions, proves prod has no Fablebook route and no bundle task, then runs the same `check_host` on the committed `hosts/vanilla`.

## Tasks

Both tasks edit the single file `bin/smoke_consumer` and were committed together in 613a901 (the second task's prod and committed-host logic was written into the same script revision; splitting would have left an unverifiable intermediate state).

## Verification (local, Elixir 1.20.4 / OTP 29.1.2)

- `bin/smoke_consumer --path .`: exit 0. Output lines: `generated-host: pass`, `committed-host: pass`, `mounted page render: not-run (no browser lane; dev_routes is off in test)`, `igniter install: not-run (installer phase)`, then `smoke_consumer: pass (path .): dev mounts /dev/fablebook, prod has no Fablebook route, Scenario bundles with capture no-browser` as the single, last pass line. Each host also prints `prod bundle task could not be found, as expected`.
- `bin/smoke_consumer --hex 0.1.0`: exit 0; prints `committed host: not-run (hex mode has no checkout)` and `bundle: not-run (release predates the bundle task)`.
- `mix test test/contract/hex_publish_test.exs test/contract/ci_shape_test.exs`: 132 passed. `git diff --quiet origin/main -- .github test/contract`: exit 0.
- Order check: `SECRET_KEY_BASE=` is at line 69, the first `check_host` call at line 224.
- Acceptance greps: `smoke_host|SmokeHost` count 0; `repo_root` count 7; error-swallowing suffix count 0. Guard mutation: appending `|| true` to a scratch copy's `mix local.rebar --force` line made the grep print 1.
- Negative control (scratch tree in the scratchpad, never committed): the overlay Icon Scenario `check` was changed to `raise("negative control")`. `bin/smoke_consumer --path .` exited 1, last output `** (Mix) bundle generation failed: Scenario execution failed`, and no `smoke_consumer: pass` line printed.

## Deviations from Plan

None in behavior. One bug found and fixed during the run (Rule 1): the first version resolved `--path .` after `cd "$work"`, so the committed-host check printed not-run; `source_dir` is now resolved before the directory change.

## Recorded notes

- Placement (OPEN-QUESTIONS Q42, a recorded deviation from ADR 0020): the bundle and prod-route proof runs only in the nightly job and release pull requests, and stays nightly-only until a later phase. PR A's green required checks do not exercise it, and the dev and test compile of `hosts/vanilla` is not in the `core` job until PR B. The local run above is the evidence PR A merges on; the hosted receipt is the `workflow_dispatch` run of ci.yml on main after PR A merges (plan 14-03 Task 3).
- Release path: `.github/workflows/hex-publish.yml` runs `bin/smoke_consumer --path unpacked` (job timeout 20 minutes). That run now also bundles, so it proves the unpacked tarball can compile a Story and bundle a Scenario. The overlay still comes from this checkout and the committed-host check prints `not-run (--path is not this checkout)` there. Pinned flags are unchanged. Measured cost: a full local `--path .` run, which includes two hosts and cold dependency compiles, completed in a few minutes; the per-host bundling and JSON assertions added seconds. The hosted measurement is recorded by plan 14-03.
- Deferred: the Installer (`igniter install: not-run`) and the `hosts/vanilla` floor lockfile.
- No release, tag, publish or version action was taken.

## Known Stubs

None.

## Threat Flags

None. T-14-04 (overlay from `repo_root`, `cmp` against committed files), T-14-05 (not-run lines, single final pass) and T-14-06 (prod no-route and bundle task absence on both hosts) are mitigated as shown above.

## Self-Check: PASSED
