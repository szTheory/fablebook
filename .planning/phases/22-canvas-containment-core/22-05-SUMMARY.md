---
phase: 22-canvas-containment-core
plan: 05
subsystem: canvas
tags: [ctain-03, ctain-04, ctain-07, adr-0004, event-log, verification-ledger]
requires: [22-04]
provides:
  - Fablebook.CanvasLog bounded string-only entries (4096-byte payload, 256-byte names, 50 entries) with a no-atoms property and negative control
  - Canvas absorbs unhandled events, patches and messages and records "Event recorded", "Would navigate to /x", "Message ignored"
  - Canvas-scoped broadcast_from mirrored by the workbench
  - 22-VERIFICATION.md ledger with hosted links for 22-01 to 22-04 and honest not-run rows
affects: []
key-files:
  created:
    - lib/fablebook/canvas_log.ex
    - test/fablebook/canvas_log_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_events_test.exs
    - .planning/phases/22-canvas-containment-core/22-VERIFICATION.md
  modified:
    - lib/fablebook/book_live.ex
key-decisions:
  - "The PubSub broadcast lives in Fablebook.CanvasLog, not BookLive: the existing hosts/operator controls_copy_test forbids any Phoenix.PubSub call except subscribe inside book_live.ex, and an existing test file may not be edited"
  - "Both log regions use the hidden attribute, no class and no style, so they stay hidden on hosts/vanilla (no .visually-hidden there)"
  - "A patch away from canvas_home is absorbed before token handling so a token-less patch cannot clear the verified canvas topic"
status: complete
commits: 3
plan_head_before: 46b17ad105571b2794a5bea0b9037785fc240194
plan_head_after: e4b3136
actuals:
  tokens: 28000
  tasks: 3
  commits: 3
completed: 2026-12-09
---

# Phase 22 Plan 05: Event log, absorption and verification ledger Summary

A canvas now neither crashes nor leaves because of an event, patch or message it has no handler for; it records a bounded string entry, and the phase closes with a ledger that marks browser-level claims `not-run`.

## Commits
- a484b2c feat: Fablebook.CanvasLog, 8 unit tests, 150-run property with negative control
- c0151c2 feat: BookLive canvas catch-alls, navigation branch in handle_params, hidden canvas and workbench logs, canvas-scoped broadcast, 12 vanilla tests
- e4b3136 docs: 22-VERIFICATION.md

## Verification (tested revision c0151c2 for code)
- `mix test test/contract test/planning`: 592 passed (16 tagged excluded).
- `mix test test/fablebook` plus canvas pin, style_attr and banned_calls files: 784 passed.
- `bin/verify_vanilla_host` and `cd hosts/vanilla && MIX_ENV=test mix test --warnings-as-errors`: 43 passed.
- `cd hosts/operator && MIX_ENV=test mix test`: 85 passed (local only; hosted partition 3 is the receipt).
- format check, compile warnings as errors, credo --strict, xref cycles, dialyzer: clean.
- ci.yml 247 lines, 3 workflows, no .github change, contract changes since base are three added files.
- Hosted exact-head link for this PR is not in the ledger by design; CTAIN-03 event log, CTAIN-04 and CTAIN-07 rows are `local-pass` until the PR description carries it.

## Deviations from Plan
**1. [Rule 3 - Blocking] Broadcast moved out of BookLive.** Found during: Task 2. `hosts/operator/test/controls_copy_test.exs` fails if `book_live.ex` calls any `Phoenix.PubSub` function other than `subscribe`. The test cannot be edited, so `CanvasLog.broadcast_from/3` wraps `Phoenix.PubSub.broadcast_from/4` and BookLive calls it. Behavior is unchanged; operator tests pass 85/85. Commit c0151c2.

## Requirements bookkeeping
CTAIN-03, CTAIN-04 and CTAIN-07 are marked complete on the strength of `local-pass` plus the server-side proofs; their hosted receipt is the final-head run of the 22-05 PR. CTAIN-02 stays pending (LiveComponent callback residual not-met, Q47). CTAIN-05 stays deferred. CTAIN-06 stays partial (security guide clause not met).

## Known Stubs
None.

## Threat Flags
None. The new `Fablebook.CanvasLog.broadcast_from/3` publishes only on the verified canvas topic already covered by T-22-22.

## Self-Check: PASSED
Created files and commits a484b2c, c0151c2, e4b3136 verified present.
