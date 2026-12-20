# 23-01 CI headroom evidence

Base commit (origin/main): 07e8b77ad722f0c07a322095f50d6e523ac78a6d
Plan base (branch HEAD before the plan): 27dac9c580f223d661ead7d3cec5453300087ddf

`ci.yml` lines: 247 before, 219 after (28 lines freed; 31 under the 250 cap).

## Moves

| Move | Lines saved |
|------|-------------|
| security: hex pin, version check, audit to `bin/verify_hex_audit` | 4 (247 to 243) |
| dialyzer PLT key to `bin/plt_key`; nightly mutation floors to `bin/run_mutation_floors`; drop default `mix-env: test` in ci-health; drop two duplicate step names | 8 (243 to 235) |
| core partitions 2 and 3 and floor partition 3 host checks to `bin/verify_ci_hosts` | 16 (235 to 219) |

## Dispatch smoke (FABLEBOOK_CI_HOSTS_DRY_RUN=1)

| Lane | Partition | Commands printed | Expected |
|------|-----------|------------------|----------|
| core | 1 | 0 | 0 |
| core | 2 | 1 | 1 |
| core | 3 | 7 | 7 |
| core | 4 | 0 | 0 |
| floor | 1, 2, 4 | 0 | 0 |
| floor | 3 | 5 | 5 |

Unset MIX_TEST_PARTITION and an unknown lane both exit non-zero (failsafe-ok).
Partitions without checks print `no host checks for <lane> partition <n>`.

## Unchanged-gate comparison against origin/main

- Job ids: identical.
- Counts of `uses:` 21/21, `timeout-minutes:` 8/8, `needs:` 1/1, `runs-on:` 8/8.
- `git diff --name-status origin/main -- test/contract .github/actions`: empty.
- Only changed `.github` file: `.github/workflows/ci.yml`.
- PLT key from `bin/plt_key` equals the removed inline key (`key=plt-Linux-X64-0d8e4f1d2fbde0cd-495d116eff12af21`).
- Four pinned contract files: 265 passed, 1 excluded, before and after.
- `bin/pre_push`: format, compile, credo --strict and xref all green.

## Local runs

ran: bin/fetch_brand_sources --self-test exit 0
ran: bin/verify_logistify_source --self-test exit 0
ran: bin/verify_operator_host exit 0 (23 tests passed, production verification passed)
ran: MIX_TEST_PARTITION=2 bin/verify_ci_hosts core exit 1 reason: the delegated `hex.audit` in hosts/vanilla reports advisory EEF-CVE-2026-121807 (phoenix 1.8.17, published after the lock was pinned); the same `mix hex.audit` fails identically at the repo root and when run directly in hosts/vanilla, so the failure is not caused by the move
not-run: bin/verify_hex_audit reason: `mix local.hex 2.6.0 --force` would change the global Hex install; the hosted security job is its real run
not-run: bin/fetch_brand_sources and bin/verify_logistify_source --check-pinned reason: network-bound pinned fetch, left to the hosted core partition 3 step
not-run: MIX_TEST_PARTITION=3 bin/verify_ci_hosts core reason: its hosts/operator `hex.audit` step hits the same advisory as above
ran: MIX_ENV=test mix test test/contract test/planning exit 2: every test/contract test passed; 2 test/planning failures, both outside this plan: planning_state_test (state_body_phase and phase owner errors, cleared by bin/refresh_planning_state in plan 23-02 task 1) and intent_test (23-04-PLAN.md cites the new runner ADR, which does not exist yet)
