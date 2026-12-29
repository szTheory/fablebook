---
phase: 34-coverage-ratchets-screen-states-and-avoided-words
reviewed: 2026-12-29T22:17:47Z
depth: standard
files_reviewed: 16
files_reviewed_list:
  - bin/verify_operator_host
  - hosts/operator/storybook/dispatch_board.ex
  - hosts/operator/storybook/operator_book.ex
  - hosts/operator/storybook/phase12_controls_demo.ex
  - hosts/operator/test/bundle_test.exs
  - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
  - hosts/operator/test/fixtures/manifest/index.json
  - hosts/operator/test/operator_browser_test.exs
  - lib/fablebook/catalog.ex
  - lib/fablebook/rules.ex
  - lib/fablebook/story.ex
  - lib/fablebook/testing.ex
  - test/fablebook/catalog_coverage_test.exs
  - test/fablebook/rules_test.exs
  - test/fablebook/story_test.exs
  - test/fablebook/testing_ratchets_test.exs
findings:
  critical: 1
  warning: 4
  info: 5
  total: 10
  necessity: 0
status: issues_found
---

# Phase 34: Code Review Report

**Reviewed:** 2026-12-29T22:17:47Z
**Depth:** standard (with call tracing across `rules.ex`, `testing.ex` and `catalog.ex`)
**Files Reviewed:** 16
**Status:** issues_found

## Summary

The diff `origin/main...HEAD`, without `.planning/`, was reviewed. The Screen state ratchet holds up. The avoided-word ratchet has one silent false pass (CR-01) and three gaps in what it counts or remembers.

CR-01 and WR-01 to WR-04 were each reproduced with a throwaway script. The Info items come from reading the code, except IN-02 (first half) and IN-03, which were also reproduced.

Checks run:

- Targeted library tests (ratchets, rules, story, coverage, testing, banned calls, style attribute, docs drift): 208 of 209 passed. The one failure is a 60 s ExUnit timeout in `test/contract/banned_calls_test.exs:1535` under a load average near 150. It was not re-run, so it is not a pass.
- `mix test test/bundle_test.exs --only ratchet` in `hosts/operator`: 29 passed.
- Both recorded outputs differ from `origin/main` only in `line` values.
- Not run: the browser arrow-key test (read only), `mix ci`, Credo and Dialyzer.

No file under `test/contract/` or `test/planning/` changed.

## Narrative Findings (AI reviewer)

## Critical Issues

### CR-01: `avoided_word` passes without reading the copy when a comment mentions `<script>` or `<style>`

**File:** `lib/fablebook/rules.ex:559-564`

**Issue:** `copy_segments/1` strips `script` and `style` blocks first and comments second. A comment that contains `<script` or `<style` is therefore read as the start of a block, and everything up to the next real closing tag is deleted, including visible copy. The rule then reports `:pass`.

Reproduced with a real HEEx component:

```heex
<!-- the hook <script> lives in app.js -->
<p>Your order is waiting.</p>
<script>window.x = 1</script>
```

With `avoid: [order]` the finding is `pass`. Deleting only the comment line turns it into `fail: found 1, known 0`. This breaks the phase promise that rendered copy cannot gain an `avoid` word, and ADR 0010 (unread copy is never a pass).

The same ordering exists in `placeholder_status/1` (lines 607-609) and `visible_text/1` (lines 635-638). That predates this phase, and the new code copied it.

**Fix:** Remove both kinds in one pass, so whichever opens first wins, as in HTML. This was checked against the comment-first and script-first cases.

```elixir
@unread_blocks ~r/<!--.*?-->|<(script|style)\b(?:[^>"']|"[^"]*"|'[^']*')*>.*?<\/\1\s*>/isu
```

Replace the two `Regex.replace/3` steps with this one in all three functions, and add a `copy_count` test for the markup above.

## Warnings

### WR-01: A known finding for a Proposal-only word never goes stale

**File:** `lib/fablebook/rules.ex:502-512`

**Issue:** `status` depends only on `enforced?`. For a word that only Proposal terms list, an entry with `count: 3` against zero hits yields `{:warning, :known_finding_stale}` and the Scenario passes. The list can then never be forced to shrink, and a later regrowth up to 3 passes as "known". This contradicts D-08 and the public docs ("fewer hits fail until the count is lowered or the entry is removed", `testing.ex:144-146`).

**Fix:** Keep the advisory status for new hits only.

```elixir
status = if enforced? or found < known, do: :fail, else: :warning
```

Add a Proposal-term fixture test for both directions.

### WR-02: `check_scenario/2` applies another Scenario's known findings

**File:** `lib/fablebook/testing.ex:46-56`, `lib/fablebook/rules.ex:463-476`

**Issue:** `compared_words/2` keys entries by word alone and ignores their `story` and `scenario`. Only the `generate_tests` macro filters them (`scenario_options/3`). `check_scenario/2` is public and accepts the same documented list. Passing an entry for Scenario `some_other` while checking `dirty` reported the hit in `dirty` as `warning ... found 1, known 1`. A new hit is accepted as known, and entries for other words elsewhere fail as stale.

**Fix:** Filter in the map clause of `check_scenario/2`, which both paths use. An entry without `story` or `scenario` keeps the current behaviour.

```elixir
rule_options =
  Map.replace_lazy(rule_options, :known_findings, fn entries ->
    Enum.filter(entries, fn known ->
      Map.get(known, :story, entry.story_id) == entry.story_id and
        Map.get(known, :scenario, entry.id) == entry.id
    end)
  end)
```

### WR-03: Named character references are matched as words

**File:** `lib/fablebook/rules.ex:577-584`

**Issue:** `decode_copy/1` decodes numeric and space references and four named ones. Any other named reference in template text stays as letters between `&` and `;`, which are word boundaries:

- `<button>&times;</button>` counts one hit for the word `times`.
- `&copy; 2026` counts one hit for `copy`.
- `Zur&uuml;ck` counts no hit for `zurück`.

The first two fail a test over copy that does not contain the word. The third is a false pass. `Fablebook.Bundle.Entities.decode/1` already decodes most of these names.

**Fix:** Replace the four `String.replace/3` calls with one pass that decodes known names and blanks unknown ones.

```elixir
@named_reference ~r/&[A-Za-z][A-Za-z0-9]*;/

defp decode_copy(copy) do
  Regex.replace(@named_reference, decode_character_references(copy), fn reference ->
    case Entities.decode(reference) do
      ^reference -> " "
      decoded -> decoded
    end
  end)
end
```

Add `alias Fablebook.Bundle.Entities`. This keeps `&amp;lt;` as literal text. Accented names such as `&uuml;` still need adding to the `Entities` table to close the false pass.

### WR-04: `value` is scanned where it is a machine identifier, not copy

**File:** `lib/fablebook/rules.ex:46`, `lib/fablebook/rules.ex:566-569`

**Issue:** Every `value` attribute is counted, including `<option>`, `<button>`, checkbox and radio values that are never shown. `<option value="account">Shipper</option>` fails for the word `account`, and `value="order_asc"` would match `order` because `_` is a boundary. The failure names no location. The ways out are a Waiver, which then hides every avoided word on that Scenario or Story, or a known finding that records a non-problem. The test at `rules_test.exs` is named "counts readable attributes and no machine values", and hidden inputs are already skipped for this reason.

**Fix:** Count `value` only on `<input>` elements that display it (not `hidden`, `checkbox` or `radio`). Keep the other four attributes on every element. D-07 lists `value` without this limit, so record the narrowing there.

## Info

### IN-01: An `avoided_word` Waiver hides what it covers and never expires

**File:** `lib/fablebook/testing.ex:585`, `lib/fablebook/rules.ex:533-537`

**Issue:** A waived finding prints only the Waiver reason, so the word and count disappear and several words give identical lines. A later gain under the same Waiver is invisible. A Waiver that matches nothing is accepted silently. The new-hit message suggests a Waiver and does not mention `known_findings:`, which is the path that shrinks.

**Fix:** Print the finding message along with the reason. Name `known_findings:` in the new-hit message. Consider failing an `avoided_word` Waiver that waived nothing.

### IN-02: Screen Waiver shrinking and its advice are incomplete

**File:** `lib/fablebook/catalog.ex:1763`, `lib/fablebook/testing.ex:343-347`

**Issue:** A waived class that is neither required nor covered (for example `:partial` on a Screen that does not list it) passes forever, although `generate_tests` says a Waiver "it no longer needs" fails. Also, the suggested `waiver: %{..., states: [...]}` lists only the missing classes. Following it on a Story that already has a Waiver, such as the dispatch board with `[:one]`, drops the existing class or repeats the `waiver:` option.

**Fix:** Treat waived classes outside `required` as stale, with its own wording. Suggest the union of the already waived and the missing classes.

### IN-03: `check_scenario/2` with a Scenario map skips the rule without saying so

**File:** `lib/fablebook/testing.ex:46-51`

**Issue:** The map form has no canon, so it returns `:pass` with no `avoided_word` finding at all. A caller cannot tell "clean" from "not run".

**Fix:** State in the `@doc` that only the `{book, story_id, scenario_id}` form runs `avoided_word`.

### IN-04: The zero-attr gap was worked around in the fixture and closed as resolved

**File:** `hosts/operator/storybook/phase12_controls_demo.ex:66`

**Issue:** `attr(:note, ...)` exists only so that the gate can render the component. The library behaviour is unchanged: a function component with no `attr` or `slot` declaration gets `declaration_metadata_missing`, so an adopter's generated test cannot pass and its copy is never scanned. The fail is loud, not a false pass, but `deferred-items.md` marks the item resolved.

**Fix:** Keep a follow-up open for the library behaviour.

### IN-05: The non-vacuity test repeats the ratchet records and hard-codes the Scenario count

**File:** `hosts/operator/test/bundle_test.exs:15-24`, `:61-70`, `:77`

**Issue:** The authoritative records are written twice and the count `24` is literal, so a new persona, job or Scenario needs edits in more than one place. A mismatch fails loudly, so this is upkeep only.

**Fix:** Derive the expected count from `Catalog.build/1`. The literal in the macro call has to stay.

---

_Reviewed: 2026-12-29T22:17:47Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
