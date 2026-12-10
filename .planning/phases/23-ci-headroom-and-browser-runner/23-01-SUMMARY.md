---
phase: 23-ci-headroom-and-browser-runner
plan: 01
subsystem: infra
tags: [ci, github-actions, bash]
requires: []
provides:
  - ci.yml at 219 lines (31 under the 250 cap) with every gate intact
  - bin/verify_hex_audit, bin/plt_key, bin/run_mutation_floors, bin/verify_ci_hosts
affects: [phase-24-e2e-job]
actuals:
  tokens: 6000
  tasks: 3
  commits: 3
plan_head_before: 27dac9c580f223d661ead7d3cec5453300087ddf
plan_head_after: a79812115019b2b67637cc9a721d1937e59ef814
key-files:
  created:
    - bin/verify_hex_audit
    - bin/plt_key
    - bin/run_mutation_floors
    - bin/verify_ci_hosts
    - .planning/phases/23-ci-headroom-and-browser-runner/evidence/23-01-ci-headroom.md
  modified:
    - .github/workflows/ci.yml
key-decisions:
  - "Host checks dispatch inside bin/verify_ci_hosts on the job's existing MIX_TEST_PARTITION, failing on unset or unknown input, so no gate silently becomes a no-op"
requirements-completed: [FIDEL-01]
duration: 40min
completed: 2026-12-10
status: complete
---

# Phase 23 Plan 01: CI headroom Summary

**ci.yml shrinks from 247 to 219 lines by moving step bodies into four bin/ scripts, with every job, pin, timeout and contract test unchanged.**

## Accomplishments

- Task 1 (tracer): security job hex pin, version check and audit run from `bin/verify_hex_audit` (243 lines).
- Task 2: `bin/plt_key` (key byte-identical to the old inline key) and `bin/run_mutation_floors`; dropped the default `mix-env: test` input and two duplicate step names (235 lines).
- Task 3: `bin/verify_ci_hosts core|floor` replaces the partition-gated host steps; dispatch proven by dry run (core 2 gives 1 command, core 3 gives 7, floor 3 gives 5, others 0); unset partition and unknown lane exit non-zero (219 lines).
- Gate invariants against origin/main: job ids, `uses:` 21, `timeout-minutes:` 8, `needs:` 1, `runs-on:` 8 all equal; no `test/contract/**` or composite change; four pinned contract files 265 passed.
- Evidence: `evidence/23-01-ci-headroom.md`.

## Commits

- 33a829e ci(23-01): move the hex audit steps into bin/verify_hex_audit
- 3076a26 ci(23-01): move the PLT key and mutation floors into bin scripts
- a798121 ci(23-01): move the core and floor host checks into bin/verify_ci_hosts

## Deviations from Plan

None - plan executed as written. One divergence in the final line count: 219, the planned value, is within the at-most-220 bound.

## Deferred Issues

- **Hex advisory EEF-CVE-2026-121807 (phoenix 1.8.17).** `mix hex.audit` now exits 1 at the repo root and in hosts/vanilla (and so presumably hosts/operator), independent of this plan. The hosted `security` job and core partitions 2 and 3 will fail on it until phoenix is bumped or the advisory is handled. Plan 23-02 must check hosted CI and decide; a gate must not be lowered.
- `test/planning` has two failures not caused by this plan: planning_state_test (cleared by `bin/refresh_planning_state` in 23-02 task 1) and intent_test (23-04-PLAN.md cites the new runner ADR, which does not exist yet; the new runner ADR must be written before or with plan 23-04).
- Not run locally: `bin/verify_hex_audit` (changes the global Hex install), network-bound brand-source fetch, core partition 3 end to end (blocked by the advisory above). Hosted CI is their receipt.

## Known Stubs

None.

## Self-Check: PASSED

All four scripts are mode 100755 in the index; commits 33a829e, 3076a26 and a798121 exist; evidence file present.

Next: `/gsd-execute-phase 23` continues with plan 23-02 (push and hosted CI); first decide how to handle the phoenix 1.8.17 hex advisory.
