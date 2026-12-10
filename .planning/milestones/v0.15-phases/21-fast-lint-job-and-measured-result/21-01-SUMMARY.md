---
phase: 21-fast-lint-job-and-measured-result
plan: 01
subsystem: ci
tags: [ci, lint, github-actions]
requirements: [SUITE-06]
key-files:
  modified:
    - .github/workflows/ci.yml
  created:
    - .planning/phases/21-fast-lint-job-and-measured-result/evidence/local-lint.tsv
status: complete
plan_head_before: d729944
actuals:
  tasks: 3
  commits: 2
---

# Phase 21 Plan 01: Fast lint job Summary

A parallel `lint` job (format, compile with warnings as errors, credo strict, xref cycles) is in `ci.yml` and in the `ci-gate` needs, at 247 lines, with no test edited. Nothing is pushed.

## What changed

- `.github/workflows/ci.yml`: new first job `lint` (ubuntu-24.04, `timeout-minutes: 10`, SHA-pinned checkout with flow-style `with: { persist-credentials: false }`, default-input setup action, four `run` steps each prefixed `MIX_ENV="test"`). No needs, if, env, permissions.
- `ci-gate` needs: `[lint, core, floor, dialyzer, security, nightly]`; gate script untouched.
- 7 blank lines removed: 243 -> 236 -> 247 lines.

## Findings

- Quoted `MIX_ENV="test"`: unquoted form fires SC2209 four times under actionlint (planning-time evidence); quoted form passes actionlint and still matches the `ci_shape_test` lint rule.
- Flow-style `with:` required: a 248-line block-style variant fails `gate comments and blank lines do not change the verdict` (251 lines).

## Results (revision daf79c6 for ci.yml; exit statuses observed)

| Check | Result |
|---|---|
| Task 1 automated command (greps + ci_shape_test) | pass, 175 tests, final line count 247 |
| actionlint with hosted ignore | exit 0 |
| yamllint | exit 0 |
| zizmor offline, pinned image, task-named container | exit 0, no findings; no `fablebook-21` container left |
| ci_shape_test + ci_health_test (unedited) | 200 passed |
| `mix format --check-formatted`, `compile --warnings-as-errors`, `credo --strict`, `xref ... --fail-above 0` | all exit 0 |
| `bin/lane core test test/planning` | 56 passed |
| `act` | not-run (INT-20261120-13 ARM64/amd64 setup-beam stop, cause unchanged) |

## Local timings (local machine only, not hosted figures)

format 0.78 s, compile 7.58 s (forced cold project compile; hosted has no `--force`), credo 2.29 s, xref 0.59 s. Details in `evidence/local-lint.tsv`.

## Residuals for plan 02

- On a PR only deps are cached, so the project compiles cold; confirm the setup cache hit in the hosted log.
- No `_build` PR caching (Owner-gated, ADR 0017).
- Hosted timing and the first-failure time are plan 02's to measure.

## Deviations from Plan

None - plan executed as written.

## Self-Check: PASSED
