---
phase: 20-evidence-based-test-trimming-and-lint-ready-ci-shape-pin
plan: 02
subsystem: testing
tags: [suite-05, test-cost, hex-publish, intent-corpus]
requires: [20-01]
provides:
  - "HexPublishTest independent fixtures run with bounded ordered concurrency"
  - "IntentTest reads the planning corpus once per module and prefilters the line scan"
key-files:
  modified:
    - test/contract/hex_publish_test.exs
    - test/planning/intent_test.exs
key-decisions:
  - "C-hex-publish kept; the strict 3-run CPU figure breached 10 percent but interleaved pairs showed none (flagged)"
  - "C-intent-corpus kept with both levers"
status: complete
actuals:
  tokens: 50000
  tasks: 3
  commits: 1
plan_head_before: 2a84e56
---

# Phase 20 Plan 02: Cheaper HexPublishTest and IntentTest Summary

Both Phase 19 candidates were made cheaper with the same assertions (commit c0283e3). SUITE-05; ADR 0015, ADR 0021, INT-20261206-01.

## Decisions (trim-decisions.tsv)

| Candidate | Core median wall before to after | Floor median wall before to after | CPU | Decision |
|---|---|---|---|---|
| C-hex-publish | 40.39 to 34.33 s (-15.0%); 4 interleaved pairs 66.1 to 50.8 s (-23%) | 51.11 to 38.66 s (-24.4%) | 3-run core 7.6 to 9.74 s (+28%, noisy); interleaved core 10.73 to 10.02 s (-6.6%); floor 9.72 to 9.13 s (-6.1%) | kept (CPU caveat below) |
| C-intent-corpus | 17.21 to 4.24 s (-75%); lever 1 alone 11.30 s | 13.44 to 4.29 s (-68%); lever 1 alone 7.65 s | core 19.99 to 5.43 s; floor 15.05 to 5.57 s | kept |

Hosted benefit is not measured here; the exact-head hosted run decides.

## HexPublishTest

- Probe of one `fired/2` call (loaded host): ancestry 410 ms, publish fixtures 249 ms, hex fixtures 68 ms, text groups about 2 ms. Ancestry (sequential, shared git repo) dominates, so the independent fixtures cap the gain at about a third.
- Change A only: `fixtures/2` uses `Task.async_stream`, `max_concurrency` `min(System.schedulers_online(), 4)` (one module attribute), `ordered: true`, `timeout: :infinity`; `gate_cases` untouched. Change B (memo) was not needed and not applied.
- 61 tests, every `@mutations` row, `@hex_cases` and `@publish_cases` unchanged.
- Mutation proof (scratch, restored): hex case "not released" expecting `todo=docs` fails with `{:todo, "not released", output: "todo=package\n"...}` through the new path; a publish call list edit fails with `:publish_cmd`.
- Repetition: core seeds 20301 to 20310, 10 of 10 exit 0 (61 passed); `+S 1:1` once, exit 0 (36.2 s). Floor run with intent file: 1 property, 83 tests, 0 failures.
- CPU rule deviation: the prescribed 3-run core median CPU rose 28 percent, but the host had load 8 to 12 from unrelated processes and individual before/after runs overlapped (before 7.5 to 9.0 and after 7.36 to 10.29). Four interleaved A/B pairs (recorded as stages `ab-before` and `ab-after`) show CPU down 6.6 percent. Kept on the controlled evidence; owner may overrule.

## IntentTest

- Probe: corpus read about 1.0 s each (six reads per module), `PlanningState.check` 11 ms, scan 9.1 s over 1386 files and 407 MB.
- Lever 1: `setup_all` reads the corpus once, three real-corpus tests take the context; `corpus()` appears once. Lever 2: `line_citations/3` skips lines without `INT-` or `ADR` and delegates to `scan_line/3`; citation test 9.2 s to 2.4 s (-74% of what remained, bar 25%).
- 22 tests with names and controls untouched, plus one StreamData property (default runs) proving prefilter equals unfiltered scan: 23 total.
- Mutation proof (scratch, restored): prefilter on `INT-` only fails the property and the two ADR controls; ignoring ADR numbers fails the two ADR controls.
- Repetition: core seeds 20401 to 20410, 10 of 10 exit 0.

## Scope and bookkeeping

Changed paths: the two test files and `.planning/` evidence only. Nothing under lib, .github, docs, bin, mix.exs, `.planning/intent`, REQUIREMENTS.md or PHASE-DELIVERIES.json. Because `test/planning/intent_test.exs` changed, the SUITE-05 status flip, delivery receipt, ROADMAP and STATE completion ride a post-merge docs-only PR (the Phase 19 #149 pattern, plan 04) that must land before Phase 21 executes (ADR 0021).

Checks: format, compile warnings-as-errors, credo strict, xref cycles all clean; `bin/lane core test test/planning` 56 passed (1 property, 55 tests).

## Deviations

- Added interleaved A/B rows (`ab-before`, `ab-after`) beyond the 3-run protocol because host noise made the CPU comparison unreliable.
- Revision column shows `+wip` on rows measured with uncommitted edits.
- The first before-run attempt had a parsing bug in the scratch measuring script; all before rows were re-measured and the TSV rebuilt.
- 20-01-SUMMARY.md and this file are left uncommitted until plan 04.
