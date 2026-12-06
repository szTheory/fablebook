# Phase 16: Split TierSweepTest - Discussion Log

**Date:** 2026-12-05
**Mode:** Autonomous smart discuss (INT-20261205-06). No owner question was needed: scope, ADR 0021 ordering and the no-weakening rule were fixed by INT-20261205-05, and the remaining choices are reversible file moves.

| Area | Question | Decision | Why it is reversible |
|---|---|---|---|
| Split shape | Number of modules | Three or four, balanced by measured time | Files can be merged back |
| Split shape | Rewrite test bodies | No, byte-for-byte moves | Mechanical diff |
| Helpers | Where they live | test/support public functions | Moves back into a module |
| Helpers | async | Stay `async: false` | Setting is local |
| Pin | Loosening | Exact partition-ready form only, with controls | Pin is one test line |
| Delivery | PR shape | One test-only PR, then a closeout PR | Splits cleanly |

Open for research: helper dependency map, module grouping and balance, the exact partition-ready command form, and whether the pin needs to change at all.
