# Phase 15: Baseline and tier-sweep memoization - Discussion Log

**Date:** 2026-12-05
**Mode:** Autonomous smart discuss (INT-20261205-06). No owner question was needed: the scope, the ADR 0021 ordering and the no-lowered-gate rule were fixed by INT-20261205-05, and every remaining choice is reversible.

| Area | Question | Decision | Why it is reversible |
|---|---|---|---|
| Baseline | Where do samples come from | Existing hosted runs of merged heads | A record, not a change |
| Baseline | May Phase 15 edit the floor timeout | No; Phase 17 sets it | The edit is `.github/**` |
| Memoization | Cache location | Named public ETS table from test_helper.exs | One-line removal |
| Memoization | Cache key | Content hash of lane, graph, evidence, records | Key function is local |
| Memoization | Cache failures | No | Behavior is tested |
| Memoization | Which functions | Profile-driven, starting with assert_remainder_inventory!/3 | Per-function wrapper |
| Delivery | PR shape | One test-only PR with the baseline entry | Splits cleanly if needed |

No grey area was escalated to the Owner. Phase 17 owns the timeout literal and the `.github` change.
