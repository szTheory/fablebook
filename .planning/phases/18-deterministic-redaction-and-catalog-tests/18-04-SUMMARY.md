---
phase: 18-deterministic-redaction-and-catalog-tests
plan: 04
subsystem: testing
tags: [deadlines, completion-based-waits, suite-08, adr-0021]
requires: [18-01, 18-02, 18-03]
provides:
  - Deadline audit table with a disposition per site across test/** and hosts/*/test/**
  - Completion-based or 30 s guarded waits in 14 test files
affects: [18-05]
tech-stack:
  added: []
  patterns: [infinite task timeouts with ExUnit per-test timeout as hang guard, poll to a 30 s guard then assert, new-process-only leak comparison]
key-files:
  modified:
    - test/fablebook/manifest_test.exs
    - test/fablebook/error_test.exs
    - test/fablebook/telemetry_test.exs
    - test/fablebook/render_test.exs
    - test/fablebook/bundle/builder_test.exs
    - test/fablebook/bundle/bounded_test.exs
    - hosts/operator/test/catalog_reload_test.exs
    - hosts/operator/test/controls_url_test.exs
    - hosts/operator/test/controls_tracer_test.exs
    - hosts/operator/test/controls_security_test.exs
    - hosts/operator/test/controls_control_test.exs
    - hosts/operator/test/controls_copy_test.exs
    - hosts/operator/test/catalog_ui_test.exs
key-decisions:
  - "Tokenizer 2,000 ms module timeout kept (disposition a): slowest test 64.2 ms, a 31x margin"
  - "tier_sweep_test.exs:851 is disposition (a): slowest correct run 239.2 ms against a 30,000 ms deadline; contract test not edited (ADR 0021), no new OPEN-QUESTIONS entry needed"
requirements-completed: [SUITE-08]
status: complete
commits: 3
plan_head_before: 13743f1ac6fe759fdf894b982ec270a619fc039f
plan_head_after: 597567d5cd54e514cd2623cf8dcb7fd61834344b
actuals:
  tokens: 9000
  tasks: 3
  commits: 3
---

# Phase 18 Plan 04: Wall-clock deadline audit and conversions Summary

Every explicit wall-clock deadline tighter than the ExUnit default in `test/**` and `hosts/*/test/**` now has a recorded disposition, and the convertible ones wait on completion or a 30 s guard with their original assertions intact.

## Commits
- 0771335: Task 1, `Task.async_stream` `timeout: :infinity` in manifest_test (2) and render_test (1); `Task.await(_, :infinity)` in error_test and telemetry_test.
- d8e2196: Task 2, builder_test and bounded_test conversions (details and the settle fix below).
- 597567d: Task 3, hosts/operator waits: trace deadline removed, `@patch_guard_ms 30_000` on every `assert_patch` and on the `assert_receive` calls in controls_url_test.

## Audit method (reproducible, rerun suite-wide at the final revision)
Run from the repo root over `test hosts/*/test` (hosts/vanilla/test holds support files only):
- `grep -rnE "timeout"` (options, `@tag`, `@moduletag`)
- `grep -rnE "Task\.await|Task\.yield|async_stream|await_many"`
- `grep -rnE -A1 "^\s*after\s*$"` followed by a numeric clause, and `grep -rnE "after [0-9_]+ ->|[0-9_]+ -> flunk"`
- `grep -rnE "Process\.sleep|:timer\."`
- `grep -rnE "assert_receive|refute_receive|assert_patch\(|assert_reply|assert_redirect|render_async|receive do"`
- `grep -rnE "Bounded\.run|settle|wait_until"`, `grep -rnE "monotonic_time|send_after|GenServer\.call"`

Final rerun: every remaining hit is classified below; zero unclassified hits.

## Deadline audit table

Dispositions: (a) cannot fire on a correct run (measured, slowest at most 1/20 of the deadline); (b) completion-based wait; (b') raised to a 30 s guard; NF non-finding with reason; D deferred owner item (contract test).

| # | Site | Construct and old value | Disp. | Measurement or reason |
|---|---|---|---|---|
| 1 | test/fablebook/html/tokenizer_test.exs:5 | `@moduletag timeout: 2_000` | (a) kept | Slowest test per run, 5 runs per lane: core 64.2, 60.8, 62.1, 60.5, 62.8 ms; floor 63.3, 62.0, 59.3, 64.0, 61.9 ms. Worst 64.2 ms x 20 = 1,284 ms <= 2,000 ms. Muex effect on the Tokenizer floor: `not-run` locally (nightly run is the receipt); the module timeout is unchanged so hang-mutant kill time is unchanged. |
| 2 | test/fablebook/manifest_test.exs:226 | `Task.async_stream` `timeout: 5_000` | (b) | `:infinity`; ExUnit per-test timeout is the hang guard |
| 3 | test/fablebook/manifest_test.exs:392 | `Task.async_stream` `timeout: 5_000` | (b) | same |
| 4 | test/fablebook/render_test.exs:330 | `Task.async_stream`, default 5 s | (b) | `timeout: :infinity` (audit addendum) |
| 5 | test/fablebook/error_test.exs:259 | `Task.await(_, 5_000)` | (b) | `:infinity` |
| 6 | test/fablebook/telemetry_test.exs:99 | `Task.await(_, 5_000)` | (b) | `:infinity` |
| 7 | test/fablebook/bundle/builder_test.exs:367 | `timeout: 2_000` on the `:render_failed` case | (b') | option dropped (`[]`), Builder default 10,000 ms applies; the subject raises immediately |
| 8 | test/fablebook/bundle/builder_test.exs:376 | `Process.sleep(50)` then leak assertions | (b') | poll every 10 ms up to 3,000 attempts (30 s), then the original two assertions; a real leak still fails by assertion |
| 9 | test/fablebook/bundle/bounded_test.exs:15-30 | settle loop, 100 attempts | (b') | 3,000 attempts (30 s) |
| 10 | test/fablebook/bundle/bounded_test.exs:41,49,56,62,68,96 | `Bounded.run(..., 500)` | (b') | `@completion_budget_ms 30_000`; children return immediately |
| 11 | test/fablebook/bundle/bounded_test.exs:75, :90, :101 | budgets 50, 50, 20 ms | NF | children never return (`:infinity`) or sleep 200 ms; the correct outcome is `{:error, :timeout}`, slowness cannot flip it |
| 12 | test/fablebook/bundle/bounded_test.exs:102 | `Process.sleep(300)` before mailbox assertion | NF | can only mask a late message, never fail a correct run |
| 13 | test/fablebook/bundle/builder_test.exs:360 | `timeout: 200` on the hang case | NF | child never returns; correct outcome is `:render_timeout` |
| 14 | hosts/operator/test/catalog_reload_test.exs:918-919 | `after 1000 -> flunk` | (b) | clause removed; `:trace_delivered` is the completion signal, ExUnit timeout is the guard |
| 15 | hosts/operator/test/controls_url_test.exs (38, 43, 48, 53, 81, 102, 111, 127) | `assert_patch` default 100 ms | (b') | `@patch_guard_ms 30_000`; returns on arrival |
| 16 | hosts/operator/test/controls_url_test.exs (71, 90, 118, 143) | `assert_receive` default 100 ms | (b') | same guard |
| 17 | hosts/operator/test/controls_tracer_test.exs:22 | `assert_patch` default | (b') | same guard |
| 18 | hosts/operator/test/controls_security_test.exs (13, 27, 33, 42) | `assert_patch` default | (b') | same guard |
| 19 | hosts/operator/test/controls_control_test.exs (52, 92, 114, 145) | `assert_patch` default | (b') | audit addendum; same guard |
| 20 | hosts/operator/test/controls_copy_test.exs (23, 68, 163) | `assert_patch` default | (b') | audit addendum; same guard |
| 21 | hosts/operator/test/catalog_ui_test.exs (651, 676) | `assert_patch(view, path)` default | (b') | audit addendum; same guard |
| 22 | test/contract/tier_sweep_test.exs:851 | `Task.await_many(tasks, 30_000)` | (a) and D | Contract test, not edited (ADR 0021). Slowest correct run of the test (core, 5 runs): 221.6, 235.8, 239.2, 234.1, 223.6 ms; floor 129.3 ms. Worst 239.2 ms <= 1.5 s, so it cannot fire (125x margin). No OPEN-QUESTIONS entry needed (W-1 rule: entry only when above 1.5 s). Q43 already carries the owner item for any later contract-only PR. |
| 23 | test/fablebook/bundle/redact_test.exs 540, 580 (hook timeout 50 ms) and 754 / 911 (2,000 ms sleeping hook) | `timeout: 50` against a hook that sleeps 2,000 ms | NF | expected-timeout cases; margin 40x, correct outcome is the timeout |
| 24 | hosts/operator/test/catalog_ui_test.exs:558-559 | `refute_receive ..., 0` | NF | zero-wait refute |
| 25 | hosts/operator/test/controls_copy_test.exs:87 | `refute_push_event` default 100 ms | NF | a refute passes more easily when slow; cannot fail a correct run |
| 26 | test/fablebook/render_test.exs:193,195; markup_test.exs:299-318; publish_test.exs:299-363; task_test.exs:51-127; redact_test.exs:513-727; bounded_test.exs:77; test/contract/mount_literal_ast_test.exs:80 | `assert_received` / `refute_received` | NF | non-waiting mailbox reads |
| 27 | catalog_reload_test.exs:124,222,247 | `assert_patched`, `refute_redirected` | NF | immediate checks, no wait |
| 28 | `after 0` drains: telemetry_test.exs:278, catalog_performance_test.exs:243, catalog_ui_test.exs:726, catalog_reload_test.exs:832 and :928 | `receive ... after 0` | NF | zero-wait mailbox drain |
| 29 | catalog_performance_test.exs:176, 191, 214; catalog_reload_test.exs:820, 909, 925 | `receive` without `after` | NF | already wait for completion; ExUnit timeout is the guard |
| 30 | `try ... after` cleanup blocks: test/mutation_floor.exs:124, test/contract/controls_security_test.exs:65, banned_calls_test.exs:2663, tier_sweep_exclusions_test.exs:1469, support/debugger_settings.ex:5376, support/sweep_evidence.ex:364, support/tier_sweep_support.ex:4032 and :4649, task_test.exs:376, catalog_performance_test.exs:206, catalog_ui_test.exs:726, catalog_reload_test.exs:256-900 | cleanup, not a deadline | NF | no wall-clock value |
| 31 | Large guards: `@tag timeout: 180_000` (tier_sweep_*, planning/intent_test.exs:144), `@moduletag timeout: 180_000` (tarball_test.exs:8), `600_000` (prod_guard_test.exs:7) | per-test timeouts above the 60 s default | NF | larger than the default |
| 32 | Hang fixtures: bounded_test.exs:75/87 and test/support/fablebook/bundle_fixtures.ex:239 `Process.sleep(:infinity)` | sleep forever | NF | intentional hang subjects |
| 33 | tier_sweep_acceptance_test.exs `System.monotonic_time` (24-227), tier_sweep_support.ex:4038-4409 | elapsed-time recording | NF | measures and records, asserts no deadline (contract and support code, not edited) |
| 34 | test/fablebook/error_test.exs:190 `:render_timeout`; test/contract/ci_shape_test.exs and fixtures `timeout-minutes`; test/support/beam_walker.ex:160 `receive` AST pattern | text or atom matches | NF | not deadlines |
| 35 | hosts/operator/test/operator_host_test.exs:320, bundle_test.exs:641 `_ -> flunk` | case fallbacks | NF | not deadlines |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] bounded_test settle compared the whole process count and flaked at HEAD**
- **Found during:** Task 2 verification (three-file combined run).
- **Issue:** `settle/1` asserted `snapshot() == before` including `:erlang.system_info(:process_count)`. A process alive at the `before` snapshot (a previous test process still tearing down) that exited later made the equality impossible, so the test failed regardless of wait length. Observed at the unmodified HEAD revision: 5 of 12 runs of the three-file combination failed ("86/87 passed"); with the 30 s guard the failure took 37 s instead of 1 s. This contradicts the plan's context claim that the files pass at HEAD, and it is exactly a way a slow runner could fail a correct run (SUITE-08).
- **Fix:** snapshot keeps `Process.list()` and the registered names; settle compares only processes and names that are new since `before` (plus the caller's own links, monitors and messages), keeping the equality check on those. Mutation check: a child left running by the subject still fails the settle assertion (verified with a throwaway spawn, restored).
- **Result:** 14 of 14 consecutive runs of the same three-file combination pass.
- **Files modified:** test/fablebook/bundle/bounded_test.exs
- **Commit:** d8e2196

**2. [Plan addendum] Extra sites from the audit addendum**: render_test.exs:330 and the `assert_patch` calls in controls_control_test, controls_copy_test and catalog_ui_test were converted as the addendum directs (rows 4, 19, 20, 21). Plan 05's file lists and scope gates must include these four files.

## Verification (observed exit statuses)
- Task 1: `bin/lane core test manifest error telemetry render --warnings-as-errors`: exit 0 (29 passed); `mix format --check-formatted`: 0.
- Task 2: `bin/lane core test tokenizer builder bounded --warnings-as-errors`: exit 0 (87 passed, 5 properties); `mix format --check-formatted`: 0. Tokenizer measured on both lanes (floor lane was ready).
- Task 3, from `hosts/operator`: `MIX_ENV=test mix test` (all 85 host tests): exit 0; the plan's four files: exit 0 (15 passed). Five further full host runs (fresh seeds 275346, 316643, 538040, 867645, 136696): 85 passed each.
- Root: `mix format --check-formatted` 0; `MIX_ENV=test mix compile --warnings-as-errors` 0; `mix credo --strict` 0 ("found no issues"); `mix xref graph --format cycles --label compile-connected --fail-above 0` 0 ("No cycles found").
- Five consecutive core-lane runs of the seven files (tokenizer, manifest, builder, bounded, error, telemetry, render): each exit 0, 116 passed (5 properties).
- Acceptance greps all print 0 as required (`timeout: 5_000` in manifest, the two `Task.await(&1, 5_000)`, `timeout: 2_000`, `Process.sleep(50)`, `, 500)`, `wait_until(before, 100)`, `1000 ->`, the default-timeout `assert_patch` and `assert_receive` forms); `Bounded.run(` count in bounded_test: 10 (at least 9; three short expected-timeout budgets present).
- Scope: `git diff --name-only origin/main..HEAD` outside `test/`, `hosts/*/test/` and `.planning/`: none; paths under `test/contract/`: 0; untracked and unstaged paths outside those roots: none.

## Observations for the owner
- `bin/verify_operator_host` runs bundle, operator_host, controls_security, generic_bundle, catalog_ui, catalog_reload and scenario_fixture only. controls_url, controls_tracer, controls_control and controls_copy are not run by any CI command found (`.github/workflows/ci.yml` calls only `bin/verify_operator_host`); they ran locally here. Script not edited.
- Muex Tokenizer floor effect: `not-run` locally; nightly mutation run is the receipt.
- Contract-test item: tier_sweep_test.exs:851 stays unedited (row 22); plan 05 copies this table, the non-findings and this item into 18-VERIFICATION.md.

## Known Stubs
None.

## Threat Flags
None.

## Self-Check: PASSED
Commits 0771335, d8e2196 and 597567d exist; all 13 modified test files present; SUMMARY audit table has no unclassified hits.
