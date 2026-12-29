---
phase: 34-coverage-ratchets-screen-states-and-avoided-words
verified: 2026-12-29T23:05:56Z
status: passed
score: 16/16 must-haves verified
covered_files:
  - ".planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-01-PLAN.md"
  - ".planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-01-SUMMARY.md"
  - ".planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-02-PLAN.md"
  - ".planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-02-SUMMARY.md"
  - ".planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-03-PLAN.md"
  - ".planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-03-SUMMARY.md"
  - "bin/verify_operator_host"
  - "hosts/operator/storybook/dispatch_board.ex"
  - "hosts/operator/storybook/operator_book.ex"
  - "hosts/operator/storybook/phase12_controls_demo.ex"
  - "hosts/operator/test/bundle_test.exs"
  - "hosts/operator/test/fixtures/bundles/bulk_reassignment.json"
  - "hosts/operator/test/fixtures/manifest/index.json"
  - "hosts/operator/test/operator_browser_test.exs"
  - "lib/fablebook/catalog.ex"
  - "lib/fablebook/rules.ex"
  - "lib/fablebook/story.ex"
  - "lib/fablebook/testing.ex"
  - "test/fablebook/catalog_coverage_test.exs"
  - "test/fablebook/rules_test.exs"
  - "test/fablebook/story_test.exs"
  - "test/fablebook/testing_ratchets_test.exs"
covered_digest: "v5:sha256:10376c18ab9c157be5efc1b5eb09f3e9eb24ef1c91f3c6e9fb67bf1c7cf0eea6"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 34: Coverage ratchets: screen states and avoided words. Verification Report

**Phase Goal:** Make the Storybook quality manual's two coverage ratchets executable: every Screen
declares loading, failure, empty and a phone width or a reasoned waiver; and rendered copy cannot
gain a glossary `avoid` word, with today's hits baselined so the list can only shrink.
**Verified:** 2026-12-29T23:05:56Z
**Verified revision:** `04ecde27` (branch `phase-34-coverage-ratchets`, PR 197)
**Status:** passed
**Re-verification:** No, initial verification

## Goal Achievement

Both ratchets exist, are on by default in `generate_tests`, and run in hosted CI over the operator
host. Two limits on the goal's wording are listed under "Warnings". Neither breaks a must-have.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A generated Scenario test of a canon-backed Book fails on a gained `avoid` word and names the word, term and count | VERIFIED | `testing.ex` puts `Rules.avoided_words(catalog.canon)` into the options; `testing_ratchets_test.exs` asserts the raised message. Ran locally, pass. |
| 2 | Rendered text plus `aria-label`, `title`, `placeholder`, `alt` and shown `value` are matched with regular plurals; script, style, comments and hidden inputs are ignored | VERIFIED | `rules.ex` `copy_segments/1`, `count_word/2`; `rules_test.exs` "avoided word matching". `value` is narrowed to elements that show it (WR-04, recorded against D-07). |
| 3 | Known findings match exactly per Scenario: more fail, fewer fail, an exact match warns, nothing writes the list | VERIFIED | `rules.ex` `word_finding/2`; generated `KnownCases` cover 2/2, 3/2, 1/2 and 0/1. No file write in the diff. |
| 4 | A scoped, reasoned Waiver exempts `avoided_word`; a Book without canon or avoid words gets no finding | VERIFIED | `rules_test.exs` Story and Scenario scope, other-target control, nil canon. |
| 5 | A check that could not run is a gap, never a pass | VERIFIED | Oversize markup and blank or non-text `avoid` item give `:gap`; verdict is not `:pass`. Tested. |
| 6 | A word that only Proposal terms list warns and does not fail | VERIFIED | A new hit warns. A stale known-finding entry for such a word fails since `ba507c89` (D-08: the list only shrinks). The truth is read as "a hit never fails". |
| 7 | A Screen lacking loading, error, empty or phone width without a reasoned Waiver fails a generated test | VERIFIED | `catalog.ex` `screen_report/1`, `testing.ex` `check_screen/2`; fixture `gapped` fails naming all four, `waived` passes. |
| 8 | A Screen also fails for a declared `state_classes` entry with neither Scenario nor Waiver | VERIFIED | `screen_report/1` unions declared classes; `catalog_coverage_test.exs`. |
| 9 | A Waiver for a class or width the Screen now covers fails | VERIFIED | Fixture `outgrown` fails on both stale forms. |
| 10 | `phone_waiver:` is reasoned, Screen-only and checked at compile time | VERIFIED | `story.ex` `validate_phone_waiver!/3`; ten compile-error cases in `story_test.exs`. |
| 11 | Stories of other tiers get no Screen test | VERIFIED | Pattern fixture registers none; `check_screen/2` on it fails closed. |
| 12 | The operator's 24 Scenarios and five Screens run under both ratchets in CI and pass | VERIFIED | Hosted `core (3)` and `floor (3)`: `Including tags: [:ratchet]`, 29 passed. Local rerun: 29 names traced, 29 passed. |
| 13 | Each operator exemption is a written reason on its Story; no `known_findings` | VERIFIED | Waivers in `operator_book.ex`, `dispatch_board.ex`, `phase12_controls_demo.ex`; `RatchetCases` passes only `authoritative_records`. |
| 14 | A check proves the ratchets looked at something | VERIFIED | Non-vacuity test in `bundle_test.exs`; `--only ratchet` in `bin/verify_operator_host`. My probe also injected a word from each Scenario's own markup: 24 of 24 detected. |
| 15 | Arrow keys step through the driver Screen's Scenarios in a real browser; Shift+Arrow is left alone | VERIFIED | Hosted `e2e` on `04ecde27`: operator 29 of 29 passed, and `operator_browser_test.exs` holds exactly 29 tests, including this one. Not rerun locally. |
| 16 | One PR from this branch is green on its exact head | VERIFIED | PR 197 head `04ecde27`, [run 52630876258](https://github.com/szTheory/fablebook/actions/runs/52630876258) success, `CLEAN` and `MERGEABLE`. Not merged yet. |

**Score:** 16/16 truths verified (0 present, behavior-unverified)

### Required Artifacts

The plans list artifacts as prose, so `verify.artifacts` reported `total: 0`. They were checked by
reading the files.

| Artifact | Status | Details |
|----------|--------|---------|
| `lib/fablebook/rules.ex` (`avoided_word`) | VERIFIED | Real scan and comparison; called through `check_scenario/2`. |
| `lib/fablebook/testing.ex` (canon words, `known_findings:`, Screen tests) | VERIFIED | Compile-time entry validation and one test per Screen Story. |
| `lib/fablebook/story.ex`, `lib/fablebook/catalog.ex` | VERIFIED | Option validated, carried into the story map and read by `screen_report/1`. |
| `test/fablebook/testing_ratchets_test.exs` | VERIFIED | Canon-backed and Screen fixtures with generated cases invoked. |
| `hosts/operator/test/bundle_test.exs` (`RatchetCases`) | VERIFIED | Registered and run by tag. |
| `hosts/operator/test/operator_browser_test.exs` (arrow keys) | VERIFIED | Runs in the `e2e` job. |
| `34-UAT.md` | VERIFIED | Commands, results, negative controls and not-run ledger. |

### Key Link Verification

`verify.key-links` returned "Target not referenced in source" for all six, because Elixir links
modules by name, not by path. Each was checked by hand.

| From | To | Status | Details |
|------|----|--------|---------|
| `testing.ex` | `rules.ex` | WIRED | `Map.put(options, :avoided_words, Rules.avoided_words(catalog.canon))`, then `Rules.evaluate/3`. A caller value cannot override it. |
| `testing_ratchets_test.exs` | `testing.ex` | WIRED | `generate_tests` in three fixture modules. |
| `testing.ex` | `catalog.ex` | WIRED | Screen test calls `check_screen/2`, which calls `Catalog.screen_report/1`. |
| `story.ex` | `catalog.ex` | WIRED | `phone_waiver` goes from metadata to the story map. |
| `bundle_test.exs` | `OperatorHost.Book` | WIRED | Registered module; hosted log shows the run. |
| `operator_browser_test.exs` | `assets/js/fablebook.js` | WIRED | `stepScenarios` returns early on `shiftKey` and calls `preventDefault` only when it steps. |

### Data-Flow Trace (Level 4)

| Data | Source | Produces real data | Status |
|------|--------|--------------------|--------|
| Avoided-word list | operator canon term entries | 28 words | FLOWING |
| Scanned markup | rendered Scenario | 24 of 24 non-empty (smallest 75 bytes), 24 of 24 detect an injected gain | FLOWING |

### Behavioral Spot-Checks

Local runs on macOS, Elixir 1.20.4 and OTP 29, with load averages of 140 to 200 on 18 cores from
other work. No limit was changed. Nothing timed out in these runs.

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Library ratchet tests | `mix test` on `testing_ratchets`, `rules`, `story`, `catalog_coverage`, `testing`, `style_attr`, `docs_drift` | 100 passed, 46 s | PASS |
| Operator ratchet cases | `mix test test/bundle_test.exs --only ratchet --trace` | 29 passed, 67 s | PASS |
| Rest of `bundle_test.exs` | `--exclude ratchet` | 17 passed, 222 s | PASS |
| Negative control: nothing runs | `--only no_such_ratchet_tag` | "no test was executed", exit 1 | PASS |
| Operator Screens | `check_screen/2` for every Screen (throwaway script) | five `:ok` | PASS |
| Recorded outputs | strip `line` keys and compare with `origin/main` | equal | PASS |

Not run locally: `mix ci`, `bin/verify_operator_host` as a whole, `bin/verify_e2e`,
`mix dialyzer` and the floor lane. Their receipt is hosted run 52630876258 on the verified head,
reused under `.planning/VERIFICATION.md` item 8 and its INT-20261118-01 section. The local full
gates recorded in `34-UAT.md` failed on timeouts under load at `a5a06390`, before the review fixes.
They are not counted as passes.

### Probe Execution

None declared and none under `scripts/**/tests/`. Not applicable.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| INT-20261222-02 | 34-01, 34-02, 34-03 | Apply the quality manual; here its state-coverage and avoided-word ratchets (items 2 and 3 of the reconciled backlog) | SATISFIED for this phase's two items | Truths 1 to 14. The intent's other manual items are outside this phase. |

`REQUIREMENTS.md` has no row for this intent and maps no further ID to Phase 34.

### Decision Coverage

All trackable CONTEXT.md decisions are honored by shipped artifacts (12 of 12).

### Test Quality Audit

| Test File | Linked Req | Skipped | Circular | Assertion Level | Verdict |
|-----------|-----------|---------|----------|-----------------|---------|
| `testing_ratchets_test.exs` | INT-20261222-02 | 0 | No | Behavioral | OK |
| `rules_test.exs` | INT-20261222-02 | 0 | No | Value | OK |
| `story_test.exs`, `catalog_coverage_test.exs` | INT-20261222-02 | 0 | No | Value | OK |
| `hosts/operator/test/bundle_test.exs` | INT-20261222-02 | 0 | No | Behavioral | OK. Its non-vacuity test asserts only a passing finding, which empty markup would also give; the probe above covers that today. |
| `operator_browser_test.exs` (arrow keys) | Phase 32 residual | 0 | No | Behavioral | OK |

The regenerated Manifest and bundle golden differ from `main` only in line numbers. No file under
`test/contract` or `test/planning` changed.

### Anti-Patterns Found

No `TBD`, `FIXME`, `XXX`, `TODO` or `HACK` in any changed source or test file. No banned call, no
new dependency, no workflow change.

| File | Finding | Severity |
|------|---------|----------|
| `lib/fablebook/rules.ex` | Copy in `data-confirm` and `phx-disable-with` is not scanned (see Warnings) | Warning |
| `lib/fablebook/testing.ex`, `catalog.ex` | The doc overstates stale-Waiver failure (see Warnings) | Warning |
| `lib/fablebook/rules.ex` | `aria-description`, `aria-valuetext`, `option label`, a consonant-plus-y plural ("agencies" for `agency`) and a word split by an inline tag are not matched. No operator avoid word or template is affected today. | Info |
| `lib/fablebook/testing.ex` | An `avoided_word` Waiver hides the word and count, and one that matches nothing never expires (review IN-01, open) | Info |
| `lib/fablebook/rules.ex` | `policy: :draft`, a pre-existing option, turns gained and stale words into warnings for the whole Book. It does not soften Screen tests. | Info |
| `lib/fablebook/rules.ex` | A component with no `attr` or `slot` cannot pass its generated test (open in `deferred-items.md`) | Info |
| `34-VALIDATION.md` | Still `status: draft`; `/gsd-validate-phase` has not run | Info |

### Warnings

1. **Some LiveView copy can still gain an avoided word.** A throwaway probe counted 0 hits for
   `data-confirm="Cancel this order?"` and `phx-disable-with="Saving order"`. Both are shown to
   users. The scanned set is the one the reconciled manual and D-07 name, so truth 2 holds, but the
   goal's "rendered copy cannot gain" reads wider. The operator host uses neither attribute, so its
   zero-hit result is unaffected. Suggested follow-up: add both to the readable attributes.
2. **A Waiver for an unrequired state class never goes stale** (review IN-02, partly open). A
   Screen waiving `:partial` without listing it in `state_classes` passes. The `generate_tests` doc
   says a Waiver "it no longer needs" fails. D-04 and truth 9 cover only classes the Screen now
   covers, which do fail. Either fail such Waivers or narrow the sentence.

Also a matter of definition: a Screen with no `viewports:` counts as supporting phone width (D-02).
The two controls fixtures pass the phone check that way, so the phone half bites only on a Screen
that narrows `viewports:`.

### Security: threat mitigations

No `34-SECURITY.md` exists. This is the verifier's check of the three plans' threat registers, not
a `/gsd-secure-phase` audit.

| Threat | Mitigation checked | State |
|--------|--------------------|-------|
| T-34-01 canon word in a pattern | `Regex.escape/1`; 262,144-byte limit tested before the scan; a near-limit probe still counted | Mitigated |
| T-34-02 `known_findings:` and canon input | Literal-only reader, exact keys; no `Code.eval` or `String.to_atom` in added lines | Mitigated |
| T-34-03 copy in failure output | Messages carry word, term, counts and the authored reason; tests refute the sentence | Mitigated |
| T-34-04 scan that did not run | Gap on oversize and invalid word; canon words replace any caller value | Mitigated |
| T-34-05 `phone_waiver` option | Literal, exact-key, nonblank; compile errors tested | Mitigated |
| T-34-06 unread Book in the Screen check | `check_screen/2` returns an error; tested | Mitigated |
| T-34-07 Waiver hiding a gap | Reason required; a covered class or width goes stale | Mitigated as declared; see warning 2 |
| T-34-08 generated cases that never run | Registered module and tagged run; negative control exits 1 | Mitigated |
| T-34-09 recorded outputs | Line numbers only; `Recorded-Output-Change:` trailers on both commits | Mitigated |
| T-34-10 PII in the record and PR body | No home path or email address apart from the attribution `noreply` trailer | Mitigated |
| T-34-11 merge | Not exercised: PR 197 is unmerged. Merge only on green required checks at the reviewed head. | Pending |
| T-34-SC dependencies | No change to either `mix.exs` or `mix.lock` | Mitigated |

No unmitigated threat found.

## Human Verification Required

N/A. This is a testing and tooling phase with no UI change, and every acceptance criterion has
automated evidence. The owner notes in `34-UAT.md` (the public names `phone_waiver:`,
`known_findings:` and `avoided_word`, and the Waiver sentences) are recorded review flags, not open
UAT items.

## Gaps Summary

No gap blocks the phase goal. Two warnings and the Info items are follow-up candidates.

The phase closes when PR 197 is squash-merged with its `Recorded-Output-Change:` and
`Co-Authored-By:` trailers. Committing this report puts the local branch ahead of the green head
`04ecde27`; if it is pushed, the required checks must pass again on the new head before merging.

---

_Verified: 2026-12-29T23:05:56Z_
_Verifier: Claude (gsd-verifier)_
