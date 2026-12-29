---
status: complete
phase: 34-coverage-ratchets-screen-states-and-avoided-words
source: [34-01-SUMMARY.md, 34-02-SUMMARY.md, 34-03-SUMMARY.md]
started: 2026-12-29T19:30:00Z
updated: 2026-12-29T21:53:46Z
---

# Phase 34 evidence record

All acceptance checks are automated. No human UAT item is open. The notes for the owner at
the end are review flags, not tests.

Three local gates did not pass cleanly on this machine because of test timeouts under load.
They are listed under "Full local gates" as failed, not passed. The hosted run on the exact
PR head is the receipt for them, and its link is in the PR body.

## Current Test

number: 7
name: Arrow keys step through a Story's Scenarios
expected: ArrowRight and ArrowLeft move between Scenarios; Shift+ArrowRight is not claimed.
awaiting: nothing

## Tests

### 1. A gained canon `avoid` word fails a generated test
expected: The failure names the word, the term and the count. Known findings can only shrink.
command: `mix test test/fablebook/testing_ratchets_test.exs test/fablebook/rules_test.exs`, rerun inside `mix ci`
commit: a5a06390
source: automated
result: pass

### 2. A Screen Story that skips a situation fails a generated test
expected: Missing loading, error, empty, a declared state class or phone width fails, and so does a stale Waiver.
command: `mix test test/fablebook/testing_ratchets_test.exs test/fablebook/catalog_coverage_test.exs test/fablebook/story_test.exs`, rerun inside `mix ci`
commit: a5a06390
source: automated
result: pass

### 3. The five operator Screens pass the state ratchet with written reasons
expected: `check_screen/2` returns `:ok` for all five.
command: `mix run -e` over every `tier: :screen` Story in `hosts/operator`
commit: b14faa92
source: automated
result: pass

### 4. Recorded outputs moved in line numbers only
expected: The Manifest and the bulk reassignment bundle golden equal `origin/main` once `line` keys are removed.
command: the `python3 -I` comparison in 34-03-PLAN.md
commit: 0746af92
source: automated
result: pass

### 5. All 24 operator Scenarios and five Screens run under both ratchets
expected: 29 generated test names appear as run, and an unregistered module fails the check.
command: `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --only ratchet --trace`
commit: 0746af92
source: automated
result: pass

### 6. The ratchets looked at something
expected: The five Screen Stories and 24 Scenarios are the ones generated, the word list holds `consignee`, and each Scenario has an `avoided_word` finding with status `:pass`.
command: `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs`
commit: 0746af92
source: automated
result: pass

### 7. Arrow keys step through a Story's Scenarios
expected: The previous control is disabled at the first Scenario, Shift+ArrowRight is not claimed, ArrowRight and ArrowLeft move between Scenarios, no console or page error.
command: `mix test --only browser test/operator_browser_test.exs:503` against a task-owned dev server on port 4019
commit: a5a06390
source: automated
result: pass

## Red runs and negative controls

| Check | What was seen |
|-------|---------------|
| Screen ratchet on the operator host before the Waivers (at 76940da2) | `dispatch_board`: phone width. `dispatcher_recovery`: empty, loading, phone width. `scenario_controls` and `scenario_empty_controls`: empty, loading, error. `driver_app` passed. |
| First registered run, before the fixture attr | `scenario_empty_controls/primary` gapped with `declaration_metadata_missing`, and the non-vacuity test failed on it. 44 of 46 passed. |
| `RatchetCases` temporarily set to `register: false` | `--only ratchet` exited 1, no test name appeared, "no test was executed". |
| Arrow-key test with the modifier temporarily removed | Failed with "the stepping handler claimed a Shift+ArrowRight". |

Arrow stepping worked at HEAD. `assets/js/fablebook.js` and `priv/static` are unchanged.

## Full local gates

Run in this order on commit `a5a06390`, natively on macOS with Elixir 1.20.4 and OTP 29.
Other projects' processes held the load average between 75 and 230 on 18 cores.

| Command | Result |
|---------|--------|
| `bin/pre_push` | pass |
| `mix ci` | **fail**: 1576 of 1579 passed, 10 excluded. One property and two tests exceeded 60 s. Every earlier step passed. |
| Those three tests alone, normal limit | **fail**: all three exceeded 60 s again |
| Those three tests alone, `--timeout 900000` | pass: 3 of 3, in 774 s |
| `bin/verify_operator_host`, from the temporary worktree `fablebook-34-reload` with a copy of `.cache/brand_sources`; worktree removed | **fail**: 70 passed, then 29 ratchet cases passed, then 149 of 150; the disposable-project reload test exceeded 60 s. The script stopped before production verification. |
| That reload test alone, normal limit, then `--timeout 600000` | **fail** at 62.6 s, then pass in 113 s |
| `bin/verify_operator_host_prod`, from the same worktree | pass |
| `bin/verify_vanilla_host` | pass: 55 passed, 11 excluded |
| `bin/verify_e2e` | **fail**: vanilla 11 passed; operator 18 of 29. The 11 failures are all the 10 s Playwright navigation timeout. The arrow-key test passed. |
| `mix dialyzer` | pass: 0 errors |
| `git diff --name-only origin/main...HEAD -- test/contract test/planning` | empty; no contract or planning test in the branch (ADR 0021) |

No limit was changed. The longer limits above were command-line diagnostics. No workflow file
changed. `bin/verify_operator_host` gained the tagged ratchet run.

## `act` decision

`act` was **not run**. The recorded no-retry stop stands: the ARM64/amd64 `setup-beam` stop in
`CI-PERFORMANCE.md` (INT-20261120-13). Its cause has not changed.

## Not-run ledger

| Check | State | Reason |
|-------|-------|--------|
| `act` | not-run | Recorded no-retry stop, above. |
| Floor lane (Elixir 1.18 / OTP 27) locally | not-run | Left to the hosted `floor` jobs on the final head. |
| A second local `bin/verify_e2e` | not-run | The load stayed above 200 afterwards. Left to the hosted `e2e` job. |

## Notes for the owner

Claude made these choices. None is an owner ruling, and none blocks.

1. **`phone_waiver:`** is a new public Story option, hard to reverse once adopters write it.
2. **Two checks are now on by default** in `generate_tests`, with the option
   `known_findings:` and the waivable rule id `avoided_word`.
3. **The Waiver sentences** are product statements:
   - "The recovery panel opens on an already loaded shipment; the dispatch board carries loading and empty."
   - "The dispatcher console is a desktop surface; the driver app is the phone surface."
   - "A controls fixture, not product content."
4. **Planner choices:** `phone_waiver:` is Screen-only; a word that only Proposal terms list
   warns; a known-findings entry cannot coexist with an `avoided_word` Waiver; the operator
   host registers `OperatorHost.RatchetCases`.
5. **Added in execution:** `bin/verify_operator_host` runs the ratchet cases by tag, which
   fails when the module is not registered. The empty controls fixture declares one attr,
   `note`, so that its Scenario renders and is scanned.

## Summary

total: 7
passed: 7
issues: 0
pending: 0
skipped: 0
blocked: 0

## Gaps

None in the phase's behaviour. The local timeouts are recorded in `deferred-items.md`.
