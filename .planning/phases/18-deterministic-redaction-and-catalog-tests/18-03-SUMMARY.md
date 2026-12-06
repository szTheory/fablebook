---
phase: 18-deterministic-redaction-and-catalog-tests
plan: 03
subsystem: testing
tags: [markup, entities, reductions, deterministic-proxy, adr-0015]
requires: [18-01, 18-02]
provides:
  - Wall-clock-free MarkupTest and EntitiesTest adversarial properties with controls
affects: [18-05]
tech-stack:
  added: []
  patterns: [reductions ceiling with stand-in and tiny-budget controls]
key-files:
  modified: [test/fablebook/bundle/markup_test.exs, test/fablebook/bundle/entities_test.exs]
key-decisions:
  - "Markup sanitize budget 100_000_000 reductions (4.4x worst 22,609,711); Entities decode budget 5_000_000 (5.0x worst 991,091)"
requirements-completed: [SUITE-08]
status: complete
commits: 2
plan_head_before: a5a2dce
plan_head_after: ce98102
actuals:
  tokens: 6000
  tasks: 3
  commits: 2
---

# Phase 18 Plan 03: Markup and Entities adversarial tests as counted work Summary

Both remaining elapsed-time assertions are now reductions ceilings; the Markup ok-or-error result-shape assertion is kept inside the counted function.

## Commits
- d73caef: Markup adversarial inputs plus stand-in and real-function controls (Task 1).
- ce98102: Entities adversarial decode plus controls (Task 2).

## Calibration (reductions)
| Input | Core | Floor |
|---|---|---|
| Markup `<` x 131,072 | 136,234 | 136,182 |
| Markup `<a ` x 43,000 | 134,049 | 134,049 |
| Markup `&#` x 65,000 | 136,625 | 136,625 |
| Markup `&#x` href | 22,526,151 | 22,609,711 |
| Markup `<p>` x 43,000 | 5,734,760 | 5,783,977 |
| Markup `<!--` x 32,000 | 134,464 | 134,464 |
| Markup 20,000 attributes | 1,990,758 | 2,103,119 |
| Entities `&#` x 65,536 | 991,091 | 985,112 |

Multiples: Markup 100_000_000 / 22,609,711 = 4.42; Entities 5_000_000 / 991,091 = 5.04 (both at least 4.0).

## Control runtimes (observation only, not asserted)
Markup stand-in 273.2 ms; Markup real sanitize under 1_000_000 budget 93.2 ms; Entities stand-in 16.1 ms; Entities real decode under 100_000 budget 3.0 ms. The Markup adversarial test took 196.6 ms.

## Verification (observed)
- `bin/lane core test test/fablebook/bundle/markup_test.exs --warnings-as-errors`: exit 0 (74 passed).
- `bin/lane core test .../entities_test.exs .../markup_test.exs --warnings-as-errors`: exit 0 (115 passed, 1 property).
- Greps: `timer.tc` 0 and clock names 0 in both files; `Work.assert_work_within` 3 each; `match?({:ok, _}, result)` 1.
- Task 3 chain (format, compile warnings-as-errors, credo --strict no issues, xref "No cycles found", five runs of redact, catalog, markup, entities each 284 passed, 0 failures): exit 0.
- `git diff --name-only origin/main..HEAD -- lib docs .github bin mix.exs`: empty. Tree changes only in test/ and .planning/; no test/contract edit.
- Floor lane ran calibration only (1 test, 0 failures), not the full files.
- Muex floor for Markup: not-run locally (weekly hosted run, recorded in plan 05).

## Deviations from Plan
None. The plan-head ledger was created at HEAD a5a2dce before the first commit.

## Known Stubs
None.

## Self-Check: PASSED
Both files modified; commits d73caef and ce98102 are ancestors of HEAD.
