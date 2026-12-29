---
phase: 34-coverage-ratchets-screen-states-and-avoided-words
fixed_at: 2026-12-29T22:39:12Z
review_path: .planning/phases/34-coverage-ratchets-screen-states-and-avoided-words/34-REVIEW.md
iteration: 1
findings_in_scope: 10
fixed: 7
skipped: 3
status: partial
---

# Phase 34: Code Review Fix Report

**Fixed at:** 2026-12-29T22:39:12Z
**Source review:** `34-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 10 (1 critical, 4 warnings, 5 info)
- Fixed: 7 (CR-01, WR-01 to WR-04, IN-03, IN-04)
- Skipped: 3 (IN-01, IN-02 in part, IN-05)

Work was done in the main checkout on `phase-34-coverage-ratchets`, one commit per finding. CR-01, WR-01 to WR-04 and the IN-02 wording each have a test that failed before the change and passes after it (source: automated). No file under `test/contract/` or `test/planning/` changed, and no timeout or gate changed.

## Fixed Issues

### CR-01: `avoided_word` passes without reading the copy when a comment mentions `<script>` or `<style>`

**Files modified:** `lib/fablebook/rules.ex`, `test/fablebook/rules_test.exs`
**Commit:** e9f8ff46
**Applied fix:** Comments and script and style blocks are removed in one pass, in the word scan and both placeholder functions. The suggested pattern was extended to keep whole tags, because a quoted value such as `title="<!--"` hid copy the same way.

### WR-01: A known finding for a Proposal-only word never goes stale

**Files modified:** `lib/fablebook/rules.ex`, `lib/fablebook/testing.ex`, `test/fablebook/rules_test.exs`
**Commit:** ba507c89
**Applied fix:** Fewer hits than known fail for every word. Only a new hit of a Proposal-only word is advice. The existing test that expected the warning was corrected, and the `generate_tests` docs say the same.

### WR-02: `check_scenario/2` applies another Scenario's known findings

**Files modified:** `lib/fablebook/testing.ex`, `test/fablebook/testing_ratchets_test.exs`
**Commit:** e8b739e4
**Applied fix:** As suggested. An entry that names another Story or Scenario is ignored, and an entry without those keys behaves as before.

### WR-03: Named character references are matched as words

**Files modified:** `lib/fablebook/rules.ex`, `test/fablebook/rules_test.exs`
**Commit:** 58700196
**Applied fix:** One pass decodes known names and blanks unknown ones. Latin-1 accented letters are composed, and `&shy;` is dropped so the word around it is matched. These are read in `rules.ex` rather than added to `Fablebook.Bundle.Entities`, which redaction also uses to refuse references it cannot read.

### WR-04: `value` is scanned where it is a machine identifier, not copy

**Files modified:** `lib/fablebook/rules.ex`, `lib/fablebook/testing.ex`, `test/fablebook/rules_test.exs`, `34-CONTEXT.md`
**Commit:** a6073886
**Applied fix:** `value` is read on an input that shows it and on a `datalist` option, whose value the browser lists as a suggestion. Besides `hidden`, `checkbox` and `radio`, the types `password`, `color`, `range`, `file` and `image` show no value text and are skipped. The narrowing is recorded against D-07.

### IN-03: `check_scenario/2` with a Scenario map skips the rule without saying so

**Files modified:** `lib/fablebook/testing.ex`
**Commit:** 0e55d40d
**Applied fix:** The `@doc` says which form runs `avoided_word`.

### IN-04: The zero-attr gap was worked around in the fixture and closed as resolved

**Files modified:** `deferred-items.md`
**Commit:** 43ea0d75
**Applied fix:** A separate open item records the library behaviour.

## Skipped Issues

### IN-01: An `avoided_word` Waiver hides what it covers and never expires

**File:** `lib/fablebook/testing.ex:585`, `lib/fablebook/rules.ex:533-537`
**Reason:** Not trivial. The finding message ends in advice to record a Waiver, so printing it on a waived finding needs new wording, and failing an unused Waiver is a new failing condition.
**Original issue:** A waived finding prints only the reason, later gains under the same Waiver are invisible, and a Waiver that matches nothing is accepted.

### IN-02: Screen Waiver shrinking and its advice are incomplete

**File:** `lib/fablebook/catalog.ex:1763`, `lib/fablebook/testing.ex:343-347`
**Reason:** Partly fixed. The advice half is done in 6a945804: the suggested `states:` now keeps the ones already waived. Failing a waived class that the Screen does not require is not done, because it changes what the gate rejects.
**Original issue:** A waived class that is neither required nor covered passes forever.

### IN-05: The non-vacuity test repeats the ratchet records and hard-codes the Scenario count

**File:** `hosts/operator/test/bundle_test.exs:15-24`, `:61-70`, `:77`
**Reason:** Declined. A count derived from the same `Catalog.build/1` that generates the cases would agree even when Scenarios disappear, which weakens the guard.
**Original issue:** A new persona, job or Scenario needs edits in more than one place.

## Seen while fixing, not changed

- `label` on `option` and `optgroup` is visible copy, but D-07 does not list it, so it is not scanned.
- A literal or numeric soft hyphen (`&#173;`) still splits a word. Only the named `&shy;` is joined.

## Verification

All local checks ran in the main checkout, with other projects holding the load average between 85 and 185.

The first `bin/pre_push`, on `43ea0d75`, exited 0, but Credo had skipped 16 files it could not parse in time, including `rules.ex`. The pre-push hook then refused the push on an alias order in that file, fixed in aa873d3e. A full `mix credo --strict` on aa873d3e checked all 176 files with no issues. The test results below are from `43ea0d75`; aa873d3e only reorders two aliases.

| Command | Result |
|---------|--------|
| `bin/pre_push` | pass apart from the partial Credo run above: format, compile, xref cycles, canon 19 of 19, 81 tests in the changed files |
| `mix test` on `testing_test`, `entities_test`, `style_attr_test`, `docs_drift_test`, `banned_calls_test` and `test/planning` | 235 passed |
| `mix test test/bundle_test.exs --only ratchet` in `hosts/operator` | 29 passed |
| `mix test test/bundle_test.exs --exclude ratchet` in `hosts/operator` | 17 passed |

Not run locally: `mix ci`, `bin/verify_operator_host` as a whole, `bin/verify_e2e`, Dialyzer and the floor lane. The hosted run on the pushed head is their receipt and is linked from PR 197.

---

_Fixed: 2026-12-29T22:39:12Z_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
