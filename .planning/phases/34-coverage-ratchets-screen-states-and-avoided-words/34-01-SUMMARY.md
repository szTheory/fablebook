---
phase: 34-coverage-ratchets-screen-states-and-avoided-words
plan: 01
subsystem: testing
tags: [exunit, canon, glossary, ratchet, waivers]

requires:
  - phase: 27
    provides: canon loader with term entries and their `avoid` and `avoid_exceptions`
provides:
  - "`avoided_word` rule in the Scenario rule boundary, on for canon-backed Books"
  - "`generate_tests/2` option `known_findings:`"
  - "Internal `Rules.avoided_words/1`, `Rules.copy_count/2` and `Rules.word_key/1`"
affects: [34-02, 34-03]

actuals:
  tokens: 74000
  basis: touched
  tasks: 3
  commits: 3
commits: 3
plan_head_before: 0caced79da7431e91ae866415a7c5c833e32c3fd
plan_head_after: 73ef97553c0f9cf380ae7ff256b6fa5d048d9bb8

tech-stack:
  added: []
  patterns:
    - "A finding may carry `:message`, printed in output and failures; a Waiver reason always wins over it"

key-files:
  created:
    - test/fablebook/testing_ratchets_test.exs
  modified:
    - lib/fablebook/rules.ex
    - lib/fablebook/testing.ex
    - test/fablebook/rules_test.exs

key-decisions:
  - "Words are folded one way (NFC, lowercase, collapsed spaces) for matching, exceptions and duplicate known findings, through `Rules.word_key/1`"
  - "A word that only Proposal terms list warns; a blank or non-text `avoid` item is a gap even on a Proposal term"
  - "`check_scenario/2` on a compiled selection accepts `known_findings:` for that Scenario and overwrites any caller `avoided_words:`"

patterns-established:
  - "Known findings: an inline literal list, exact per Scenario, never written by the library"

requirements-completed: []

coverage:
  - id: D1
    description: "A canon `avoid` word in rendered copy fails the generated Scenario test, naming the word, term and count without the surrounding copy"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "test/fablebook/testing_ratchets_test.exs#a canon word in rendered copy"
        status: pass
    human_judgment: false
  - id: D2
    description: "Matching covers rendered text and readable attributes with regular plurals, and skips script, style, comments and hidden inputs"
    requirement: "INT-20261222-02"
    verification:
      - kind: unit
        ref: "test/fablebook/rules_test.exs#avoided word matching"
        status: pass
    human_judgment: false
  - id: D3
    description: "Exceptions apply per term, scoped Waivers work, canon-less Books get no finding, unrun checks are gaps and Proposal-only words warn"
    requirement: "INT-20261222-02"
    verification:
      - kind: unit
        ref: "test/fablebook/rules_test.exs#avoided_word findings"
        status: pass
    human_judgment: false
  - id: D4
    description: "Known findings can only shrink, and a malformed, repeated, unknown or waived entry does not compile"
    requirement: "INT-20261222-02"
    verification:
      - kind: integration
        ref: "test/fablebook/testing_ratchets_test.exs#known findings"
        status: pass
      - kind: unit
        ref: "test/fablebook/rules_test.exs#avoided_word findings"
        status: pass
    human_judgment: false

duration: 36min
completed: 2026-12-29
status: complete
---

# Phase 34 Plan 01: Avoided-word ratchet Summary

**A Book's canon `avoid` words now fail its generated Scenario tests, with scoped Waivers and a known-findings list that can only shrink.**

## Performance

- **Duration:** 36 min, about 25 of them waiting on a full local suite on a loaded machine
- **Started:** 2026-12-29T18:33:20Z
- **Completed:** 2026-12-29T19:09:21Z
- **Tasks:** 3
- **Files modified:** 4

## Accomplishments

- `generate_tests/2` on a canon-backed Book fails on a gained `avoid` word, with no new call.
- The scan reports an unrun check as a gap: markup over 262,144 bytes, or a blank or non-text `avoid` item.
- `known_findings:` matches exactly per Scenario. Nothing writes it.

## Task Commits

1. **Task 1: One canon word, from the Book canon to a failing generated test** - `cb36f8e1` (feat)
2. **Task 2: Complete what is scanned, how words match, and what counts as a gap** - `d8bb9a49` (feat)
3. **Task 3: Known findings that can only shrink** - `73ef9755` (feat)

Draft PR: https://github.com/szTheory/fablebook/pull/197

## Verification

| Check | Result |
|-------|--------|
| Rules, testing, ratchets, Story, coverage, style-attr and banned-calls test files | 189 passed |
| `mix format --check-formatted`, `mix credo --strict`, compile-connected xref cycles | clean |
| `bin/pre_push` on push | passed |
| Operator host `bundle`, `scenario_fixture`, `driver_app`, `canon_copy` test files | 63 passed |
| Local root `mix test` | 1561 of 1562 passed, 1 property timed out (below) |
| Hosted CI at 73ef9755 | passed: https://github.com/szTheory/fablebook/actions/runs/52588092959 |

**Local timeout.** The property `redaction a secret in the environment never reaches either file` (`test/fablebook/bundle/task_test.exs:296`) exceeded its 60 s limit. The run took 1489 s with load averages above 75 from other projects' processes, and the property reads compiled beams through code this plan does not touch. Run alone under the same load with timeouts off it passed in 92 s, which shows the assertions hold but not that it fits the limit on an idle machine. The hosted run passed every shard on the same commit, so the limit was left unchanged.

**CI time.** 335 s wall, no queue, longest job `floor (2)` at 326 s, against 333 to 721 s for the five previous successful PR runs. No safe change found from this run.

## TDD Gate Compliance

Each task's tests were run and seen failing before its library change (Task 1: 0 of 3 passed; Task 2: 16 of 27; Task 3: 31 of 43). Test and implementation were committed together, so the history has no separate `test(34-01)` commit before each `feat(34-01)`. The plan is `type: execute` and `workflow.tdd_mode` is off, so no gate blocked; the commits were left as they are rather than rewritten after the push.

## Decisions Made

See `key-decisions`. `known_findings:`, the rule id `avoided_word` and the two default-on checks remain flagged for owner review in 34-CONTEXT.

## Deviations from Plan

No auto-fixed issues. Additions within the plan's intent: `Rules.word_key/1` is `@doc false` public so compile-time duplicate detection folds words as matching does, and a gain over a known count says the Waiver replaces the entry.

## Issues Encountered

- The operator host's generated cases are `register: false`, so its passing suites say nothing about the new rule. A one-off scan of all 24 operator Scenarios through `check_scenario` with persona and job records found 23 passing with no avoided word and 28 words loaded.
- `scenario_empty_controls/primary` is a pre-existing declaration gap that will stop 34-03's planned registered run. Logged in `deferred-items.md` for 34-03.
- Without `authoritative_records`, a citing Scenario stops at the citation gap before any copy is scanned. The verdict is a gap, never a pass.

## User Setup Required

None.

## Next Phase Readiness

34-02 can build on the same test file and `generate_tests/2`. 34-03 needs the empty-controls gap resolved before its D-11 assertion can hold.

## Self-Check: PASSED
