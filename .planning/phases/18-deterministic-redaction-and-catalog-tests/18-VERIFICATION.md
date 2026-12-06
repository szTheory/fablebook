---
phase: 18-deterministic-redaction-and-catalog-tests
plan: 05
source: automated
tested_revision: 610e5f1ff2689191461f3e8cd63a84654dbca7e9
requirements: [SUITE-01, SUITE-02, SUITE-08]
status: local-complete
hosted_run: "pending: filled in the PR description after the exact-head run"
---

# Phase 18 Verification

Every row below is `source: automated`. Tested revision is the planning-registration commit `610e5f1`; the test code is identical to the later commits that add only the evidence and this file. Evidence rows: `evidence/local-runs.tsv`.

## Acceptance map

| Req | Acceptance | Evidence | Result |
|---|---|---|---|
| SUITE-01 | Redaction cost asserted as counted reductions for all 24 prefixes on `string/2` and `detect/2`; no clock | `test/fablebook/bundle/redact_test.exs`: 6 `Work.assert_work_within` sites, 0 `timer.tc`, 0 clock reads; controls: over-budget burn, linear stand-in, no-work floor, real redactor under 1M budget (18-01 summary). 20 consecutive core runs, 20 distinct seeds, each exit 0, 392 passed (25 properties, 367 tests); 5 floor runs exit 0 (25 properties, 367 tests, 0 failures) | pass |
| SUITE-02 | Catalog build: median-of-5 reductions ratio below 15, reductions ceiling for 5,000 Scenarios, zero-Code-call trace, no fixed deadlines | `test/fablebook/catalog_performance_test.exs`: 6 work-assert sites, 0 `timer.tc`, 0 clock reads, 0 `1_500_000`; quadratic and linear controls (18-02 summary). Same 20 core and 5 floor runs | pass |
| SUITE-08 | No test fails a correct run because a runner was slow: Markup and Entities converted to counted work; every explicit deadline tighter than the ExUnit default has a disposition | Markup 3 and Entities 3 work-assert sites, 0 clock reads; audit table below with zero unclassified hits; `grep` of the plan-04 old values (`timeout: 5_000`, `Task.await(&1, 5_000)`, `timeout: 2_000`, `Process.sleep(50)`, `1000 ->`) prints 0 in the six converted files and catalog_reload. Same 20 core and 5 floor runs; 5 host-operator runs of catalog_reload, controls_url, controls_tracer, controls_security exit 0 (15 passed) | pass |

## Commands and observed results

| Command | Result |
|---|---|
| `bin/lane core test test/planning/planning_state_test.exs --warnings-as-errors` at `0e986ec` | red, 19/20 passed (`milestone_key` suite-efficiency, `active_phase_owner` 18 to 21) |
| `bin/refresh_planning_state` (once) | exit 0, changed only the `updated_at` timestamp of `.planning/state.json` (reverted); test still red 19/20, so the stop rule applied |
| Orchestrator planning-only fix `610e5f1` (PHASE-MAP rows) | same test at `610e5f1`: 20 passed |
| Scope gate (committed vs origin/main, tracked-dirty, untracked) | no path outside `test/`, `hosts/*/test/`, `.planning/`; no `test/contract/` path; `git diff --name-only origin/main..HEAD -- lib docs .github bin mix.exs` empty |
| `mix format --check-formatted` | exit 0 |
| `MIX_ENV=test mix compile --warnings-as-errors` | exit 0 |
| `mix credo --strict` | exit 0, "found no issues" (73 checks, 117 files) |
| `mix xref graph --format cycles --label compile-connected --fail-above 0` | exit 0, "No cycles found" |
| `bin/lane core doctor` / `bin/lane floor doctor` | verified: Elixir 1.20.4 / OTP 29.1.2 and Elixir 1.18.5 / OTP 27.3.4.9 |
| 20 x `bin/lane core test <ten files> --warnings-as-errors` | 20 of 20 exit 0, 20 distinct seeds, "Result: 392 passed (25 properties, 367 tests)" each |
| 5 x `bin/lane floor test <ten files> --warnings-as-errors` | 5 of 5 exit 0, 5 distinct seeds, "25 properties, 367 tests, 0 failures" each |
| 5 x `MIX_ENV=test mix test` of four files from `hosts/operator` | 5 of 5 exit 0, "Result: 15 passed" each |

Ten files: redact, catalog_performance, markup, entities, tokenizer, manifest, builder, bounded, error, telemetry. The first floor batch ran with a result-line pattern that missed the floor summary format (exit 0, seeds recorded); it was rerun with the right pattern and only the rerun rows are kept. Floor lane caveat: budgets were calibrated on OTP 29 and OTP 27 locally; the hosted floor legs run the OTP 27 patch the floor lane pins, so a hosted reductions failure is first read for its measured value. Reductions differ by up to about 30x per prefix between OTP 27 and OTP 29.

## ADR 0015 divergence

ADR 0015's Catalog build row reads "t(5000)/t(500) < 15 (median of 5); 5000 scenarios <= 1.5 s". Phase 18 keeps the ratio bound 15 on median reductions and replaces the 1.5 s ceiling with a 3,000,000 reductions ceiling (5.94x the measured worst 504,675), per INT-20261206-01 and SUITE-02. The ADR amendment is a docs/ change outside this test-only PR and is routed as OPEN-QUESTIONS Q44 (a docs-only follow-up after merge).

## Muex

Floors Markup 100, Redact 100 and Publish 82 are `not-run` locally for this change. The receipt is the weekly hosted Muex run (first observation Monday 2026-12-07; the run after merge is the post-change observation). The converted tests keep the result-shape assertion that kills mutants (Markup ok-or-error shape inside the counted function). Tokenizer Muex effect: `not-run` locally (module timeout unchanged at 2,000 ms, slowest test 64.2 ms).

## Deadline audit (plan 18-04) and hang guards

The full 35-row audit table, with dispositions (a) cannot fire on a correct run, (b) completion-based, (b') 30 s guard, NF non-finding, D deferred, is in `18-04-SUMMARY.md` and is the record of this phase; the rerun commands are listed there and every hit is classified. Dispositions by count: converted to completion wait or 30 s guard in 14 test files (manifest, error, telemetry, render, builder, bounded, and operator catalog_reload, controls_url, controls_tracer, controls_security, controls_control, controls_copy, catalog_ui); kept with measurement: tokenizer 2,000 ms module timeout (worst test 64.2 ms) and `tier_sweep_test.exs:851` (worst 239.2 ms against 30,000 ms).

Hang-guard and fail-closed wait list: ExUnit's per-test timeout (60 s) guards every `:infinity` task wait and `:trace_delivered`/DOWN receive; `@completion_budget_ms 30_000` in bounded_test; 30 s settle poll in bounded_test and builder_test (a real leak still fails by assertion); `@patch_guard_ms 30_000` on host `assert_patch` and `assert_receive`; Builder default 10,000 ms on the `:render_failed` case.

Expected-timeout non-findings: `Bounded.run` budgets 50, 50 and 20 ms and the builder `timeout: 200` case (children never return, so slowness cannot flip the typed timeout result); redact hook timeout 50 ms against a 2,000 ms sleeping hook (40x margin); `Process.sleep(300)` before a mailbox assertion (can only mask a late message); zero-wait refutes and `receive ... after 0` drains. No fixed wall-clock deadline that a correct run can miss remains, and no sleep substitutes for a completion signal.

Owner item: `test/contract/tier_sweep_test.exs:851` (`Task.await_many` 30,000 ms) is not edited (ADR 0021); Q43 carries it for a later contract-only PR.

## Observations for the Owner

- The PEM-prefix redaction cost scales about 12x for 4x input at HEAD, so the Redact budget guards a ceiling and not linearity.
- CI coverage: `bin/verify_operator_host` runs bundle, operator_host, controls_security, generic_bundle, catalog_ui, catalog_reload and scenario_fixture host tests only. The `controls_url`, `controls_tracer`, `controls_control` and `controls_copy` host tests are not run by any CI command (found in `.github/workflows/ci.yml`). They passed locally here; the script is not edited in this test-only PR.
- A bounded_test settle flake existed at the pre-change HEAD (5 of 12 runs failed); fixed in plan 04 by comparing only new processes (14 of 14 runs pass afterwards).

## Control runtimes (observed, not asserted)

Redact: over-budget burn 271.4 ms, linear stand-in 2.7 ms, no-work 0.02 ms, real redactor under 1M budget 655.3 ms. Catalog: quadratic stand-in 399.5 ms, over-ceiling burn 10.4 ms, linear 1.7 ms, zero-work 0.03 ms. Markup stand-in 273.2 ms, real sanitize under 1M budget 93.2 ms; Entities stand-in 16.1 ms, real decode under 100k budget 3.0 ms.

## Hosted attempts

- Head `2784a2e`, run 47676024849: core 1 to 3, floor 1 to 3, security and dialyzer green; core (4) and floor (4) failed `test/planning/intent_test.exs:149` (five REQUIREMENTS lines lacked an INT citation, exposed once the planning state was coherent). Fixed by adding `(INT-20261206-01)` to SUITE-02, 03, 04, 05, 07 in REQUIREMENTS.md; `bin/lane core test test/planning`: 55 passed. That run is stale for the new head.

## Hosted result

pending: filled in the PR description after the exact-head run.
