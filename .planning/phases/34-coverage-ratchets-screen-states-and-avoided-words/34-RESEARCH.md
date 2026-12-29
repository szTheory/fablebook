# Phase 34: Coverage ratchets: screen states and avoided words - Research

**Researched:** 2026-12-29
**Domain:** Elixir test-layer checks over a compiled Book (no new libraries)
**Confidence:** HIGH for the current code and data; MEDIUM for the design choices, which are autonomous and unreviewed

<user_constraints>
## User Constraints (from CONTEXT.md)

CONTEXT.md was written in autonomous mode. The decisions below are Claude's, not owner rulings.

### Locked Decisions

#### Where the ratchets run
- **D-01:** Both ratchets run inside `Fablebook.Testing.generate_tests/2`, on by default. A host that already calls it gets both with no new call. No new public module, no new public function, no new CI job and no new operator test file. ADR 0024 lists both rules as defaults and rejects opt-in strictness; ADR 0014 names `generate_tests` as the adopter's test entry.
  - Rejected: separate opt-in assertion functions (opt-in rules never get switched on), a Catalog build or compile failure (blocks drafting a Story), `bin/verify_canon` (loads canon only, hard-coded to the operator host), an operator-only test (adopters get nothing).

#### Screen state ratchet
- **D-02:** It applies to `tier: :screen` Stories. Required: `:loading`, `:error` (the manual's "failure"), `:empty` and a phone width. A state class is met only by a Scenario that carries it, or by the Story's `waiver:` states. `:failed` does not stand in for `:error`. Phone width is met when `:phone` is in the Story's `viewports:`, or `viewports:` is absent (all widths).
- **D-03:** Every class a Screen lists in `state_classes` must also have a Scenario or a Waiver (ADR 0024: "Coverage gaps | warning; error on Screens"). Non-Screen tiers are unchanged.
- **D-04:** The ratchet shrinks. A waived class that a Scenario now covers fails, and so does a phone waiver on a Story that supports phone.
- **D-05:** The phone waiver is a new Story option, `phone_waiver: %{reason: "..."}`. State waivers keep the existing `waiver: %{reason: ..., states: [...]}`. **Public DSL, flagged for owner review.**
  - Rejected: `viewports:` inside `waiver:` (one reason would cover two unrelated exemptions, and the dispatch board needs two reasons), `waiver:` as a list (changes an existing type and its consumers), `:phone` as a state class (a width is not a situation), waivers in test options (not declared on the Story, so not in Catalog data), deriving the exemption from `platform: :desktop` (silent, no written reason).
  - This departs from the manual's "per-Book waiver list": ADR 0024 and GLOSSARY scope a Waiver to one Story, Scenario or canon entry.

#### Avoided-word ratchet
- **D-06:** It is a per-Scenario rule, `avoided_word`, in the existing rule boundary. The words come from the Book canon's term entries: for each term, `avoid` minus that same term's `avoid_exceptions`. A Book without canon, or with no avoid words, gets no finding. A scoped, reasoned waiver works through the existing `waivers:` option.
- **D-07:** Scanned copy is all rendered text (not script, style or comments; hidden elements included) plus `aria-label`, `title`, `placeholder`, `alt` and `value`. Hidden inputs are skipped, because a CSRF token could match a short word at random. Matching is case-insensitive, NFC, whitespace-collapsed, on Unicode word boundaries, and includes the regular plural (`s`, or `es` after s, x, z, ch, sh). Markup over the existing 262,144-byte limit is a gap, never a pass. Failure output names the word, the term and the count, not the surrounding copy.
  - `retired` wording is not added: no term declares it and it has no consumer.
- **D-08:** Known findings are an inline literal list in the host's test: `generate_tests(Book, known_findings: [%{story: "...", scenario: "...", word: "...", count: 1, reason: "..."}])`. Each Scenario must match its entries exactly. More hits fail, and fewer hits fail until the entry is lowered or removed. A known hit is reported as a warning. A malformed, duplicate or unknown-Scenario entry is a compile error. Nothing writes or updates the list automatically. Use "known findings", never "baseline" or "allowlist" (GLOSSARY).
- **D-09:** Today's hits are zero (measured 2026-12-29 over all 24 operator Scenarios and 28 words, plurals included). The operator host therefore passes no `known_findings`. Do not invent entries. The gain and shrink paths are proven with library fixtures.

#### Operator host adoption
- **D-10:** Waivers to add, each with its reason on the Story:

  | Story | `waiver:` states | `phone_waiver:` |
  |---|---|---|
  | `OperatorHost.Book.DispatcherRecovery` | `[:loading, :empty]` | yes |
  | `OperatorHost.Book.DispatchBoard` | unchanged (`[:one]`) | yes |
  | `OperatorHost.Book.ScenarioControls` | `[:loading, :error, :empty]` | no (all widths) |
  | `OperatorHost.Book.ScenarioEmptyControls` | `[:loading, :error, :empty]` | no (all widths) |
  | `OperatorHost.Book.DriverApp` | unchanged | no (phone only) |

  Suggested reasons: recovery panel, "The recovery panel opens on an already loaded shipment; the dispatch board carries loading and empty." Console phone, "The dispatcher console is a desktop surface; the driver app is the phone surface." Fixtures, "A controls fixture, not product content."
- **D-11:** Keep `canon_copy_test.exs` as it is (it also covers the voice "Not this:" phrases). Add one host assertion that the ratchets are not vacuous: the five Screen Stories are the ones checked, and the derived word list is non-empty and contains a known word.

#### Arrow-key residual
- **D-12:** Add one test to `hosts/operator/test/operator_browser_test.exs` (existing e2e lane). On the driver Screen route, ArrowRight moves to the next Scenario and ArrowLeft returns. Cover ignored input too: a Shift+ArrowRight event is left unclaimed (not `defaultPrevented`), and the previous control is disabled at the first Scenario. Test only, no library change.

### Claude's Discretion
- Internal placement of the Screen coverage function (next to `section_coverage` in `Fablebook.Catalog` is recommended).
- Finding and failure message wording, following the manual's rule that a failure reads as instructions (what is wrong, how to fix, how to record an exception).
- Plan split. Recommended: 34-01 avoided words end to end; 34-02 Screen states, `phone_waiver`, operator waivers and the arrow-key assertion.

### Deferred Ideas (OUT OF SCOPE)
- Wire `demo_fidelity_test`, `controls_control_test`, `controls_tracer_test` and `controls_url_test` into `bin/verify_operator_host`. CI never runs them. All 16 tests passed locally on 2026-12-29. Recommended as a small quick task.
- Show Story waivers and phone waivers in the UI catalog and in coverage reports (ADR 0024 asks for a badge).
- `retired` wording as its own zero-tolerance word source, once a term declares it.
- GLOSSARY's State class list omits `failed`, `bulk_selected` and `bulk_done`, which the code has.
- Phase 35 `deferred-items.md`: the 320px leader-line, specimen-column and loading-board skeleton defects, and the unpinned two-column type layout. None is a coverage-ratchet item. The two unformatted operator test files are also left as they are; do not reformat `operator_browser_test.exs` wholesale while adding the D-12 test.
- Manual item 4, the known-bug Scenario index.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| INT-20261222-02 | Apply the Storybook quality manual's ideas, sanity-checked against what fits Fablebook. For this phase: the state-coverage ratchet and the avoided-word lint (manual reference items 2 and 3) | Rule boundary, `generate_tests`, Catalog coverage helpers and canon terms already exist; current data measured; design in D-01 to D-11 |
| Phase 32 residual (ROADMAP) | Browser assertion for arrow-key Scenario stepping | Handler and markup located; test shape in Code Examples (D-12) |
</phase_requirements>

## Summary

Both ratchets are small additions to code that already exists. `Fablebook.Testing.generate_tests/2` already registers one test per Scenario and runs it through `Fablebook.Rules`, which has scoped reasoned waivers, strict and draft policy, and rendered-copy extraction. The Catalog already computes covered and waived state classes. The operator host already calls `generate_tests(OperatorHost.Book)` in a CI lane. So the work needs no new dependency, module namespace on the public side, CI job or workflow.

Measured today: the operator Book has no avoided-word hit, so the "baseline" is empty and the ratchet starts at zero tolerance for this host. Four of its five Screen Stories fail the state requirement and need reasoned waivers (the console Screens for phone, the recovery panel for loading and empty, two controls fixtures for three states). One thing does not exist in the DSL: a way to waive a phone width. D-05 adds `phone_waiver:`.

Execution is currently blocked by planning data, not by code. The health check rejects `--stage execute --phase 34` because the phase map makes Phase 34 depend on Phase 33, while ROADMAP says Phase 31, and Phase 31 has no delivery record (see CONTEXT "Preconditions").

**Primary recommendation:** add an `avoided_word` rule and a Screen-state test inside `generate_tests`, add `phone_waiver:` to Story, adopt the waivers in the operator host in the same commit that turns the Screen check on, and add one arrow-key browser test.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Avoided-word detection | Library test layer (`Fablebook.Rules`) | Canon loader | A rule over rendered Scenario markup; `check_scenario` already owns rule evaluation |
| Screen state requirement | Library test layer (`Fablebook.Testing`) | Catalog (pure computation) | Needs compiled Story data only, no rendering |
| Phone waiver declaration | Story DSL (compile time) | Catalog story map | Exemptions are declared where the Story declares `viewports:` |
| Known findings | Host test module | - | The host owns its debt; the library only compares |
| Arrow-key stepping proof | Browser (operator e2e) | - | The behaviour is a `keydown` handler in chrome JavaScript |

## Project Constraints (from CLAUDE.md)

- Vocabulary comes from `GLOSSARY.md`. Never call a Scenario a "variant" or "variation"; never call the Canvas a "sandbox".
- No runtime eval, no atoms created from input (ADR 0004).
- Copy-paste beats a new dependency; a new one needs an ADR (ADR 0018).
- Never lower a quality gate to finish a phase; split the phase instead.
- Never edit a contract test in the same PR as the implementation it guards (ADR 0021).
- Never auto-accept a visual baseline.
- No email addresses or absolute home paths in git (write `~/`).
- Code is idiomatic, minimal and self-documenting; no comments that restate the code.
- At most 5 plans; the phase ends in a merged green PR; evidence is a CI run link.
- Automate acceptance checks (`.planning/VERIFICATION.md`); run cheap consistency checks before long suites.
- Follow GSD workflow entry points for file changes. Do not commit or push (instruction from the launching task for this research step).

## Verified In-Repo Facts

**State classes** [VERIFIED: lib/fablebook/story.ex:41-57]
```elixir
  @state_classes [
    :happy,
    :empty,
    :one,
    :many,
    :boundary,
    :loading,
    :error,
    :denied,
    :stale,
    :long,
    :intl,
    :huge,
    :failed,
    :bulk_selected,
    :bulk_done
  ]
```

**Story options and viewports** [VERIFIED: lib/fablebook/story.ex:15-24,38-39]
```elixir
  @story_option_keys [
    :subject,
    :tier,
    :controls,
    :waiver,
    :section,
    :state_classes,
    :viewports,
    :platform
  ]
  @viewports [:phone, :tablet, :laptop, :fill]
  @platforms [:mobile, :desktop, :web]
```
`phone_waiver` is not there; it is new.

**Story waiver shapes** [VERIFIED: lib/fablebook/story.ex:351-366]
```elixir
  defp validate_waiver!(nil, _env), do: :ok
  defp validate_waiver!(%{reason: reason, states: states} = waiver, env)
       when map_size(waiver) == 2 and is_binary(reason) and is_list(states) do
  defp validate_waiver!(%{reason: reason} = waiver, env)
       when map_size(waiver) == 1 and is_binary(reason) do
  defp validate_waiver!(waiver, env),
    do: compile_error!(env, waiver, "waiver must be a Story-scoped map with a nonempty reason")
```

**Catalog coverage** [VERIFIED: lib/fablebook/catalog.ex:1752-1781]
```elixir
      gaps = sort_states((applicable -- covered) -- waived)
  defp story_waived_states(%{waiver: %{states: states}}) when is_list(states), do: states
  defp story_waived_states(_story), do: []
```
`applicable` is the union of declared `state_classes` per section, so a Screen that never declares `:loading` has no gap today. That is the hole this ratchet closes. The Catalog story map is built at `lib/fablebook/catalog.ex:1003-1019` and carries `waiver`, `state_classes`, `viewports`, `platform`; `phone_waiver` must be added there and to `@type story`.

**Rule ids and options** [VERIFIED: lib/fablebook/rules.ex:8-19]
```elixir
  @rule_required_situation "required_situation"
  @rule_declared_component_input "declared_component_input"
  @rule_citation_resolution "citation_resolution"
  @rule_visible_placeholder_copy "visible_placeholder_copy"
  @known_options [:authoritative_records, :policy, :waivers]
  @max_markup_bytes 262_144
```
and [VERIFIED: lib/fablebook/rules.ex:682-685]
```elixir
  defp valid_options?(options) do
    Enum.all?(Map.keys(options), &(&1 in @known_options)) and
      Map.get(options, :policy, :strict) in [:strict, :draft]
  end
```
A waiver is `%{rule_id:, scope: {:story, id} | {:scenario, story_id, scenario_id}, reason:}` and applies only to `:fail` findings. `verdict` turns only `:fail` and `:gap` into a non-pass, so a `:warning` passes.

**`generate_tests`** [VERIFIED: lib/fablebook/testing.ex:122-193] registers one test per compiled Scenario, passes every option except `source_root` to `check_scenario` (`runtime_options = options |> Keyword.delete(:source_root) |> Map.new()`), raises `CompileError` on an empty suite, and reads options as literals only (`"generate_tests/2 options must use literal data; runtime expressions are not evaluated"`). Lists, maps, strings and integers are accepted. `check_scenario({book, story, scenario}, options)` builds the Catalog, so canon is available there; the entry-map form has no canon.

**Failure output** [VERIFIED: lib/fablebook/testing.ex:370-379] `format_finding/1` prints the waiver reason or `inspect(finding.issue || finding.error || finding.status)`. It ignores the `:detail` key the placeholder rule sets, so the instruction text needs a change here.

**ADR 0024** [VERIFIED: docs/adr/0024-strict-by-default-with-waivers.md:5,19,22]
- "Every rule is on by default. The only way around one is a **Waiver**: a declared exemption with a written reason, scoped to one story, scenario or canon entry"
- "| Glossary "avoid" words and retired wording absent from rendered copy | error once terms exist |"
- "| Coverage gaps | warning; error on Screens |"

**GLOSSARY** [VERIFIED: GLOSSARY.md:316-321]
- "**Known findings**: Findings already accepted as existing. The set may only shrink. _Avoid_: baseline, allowlist"
- "**Ratchet**: The rule that known findings may only shrink and never grow."

**Arrow keys** [VERIFIED: assets/js/fablebook.js:330-354,393] `document.addEventListener("keydown", stepScenarios)`; it returns early on `defaultPrevented`, meta, ctrl, alt, shift, and on `INPUT`, `TEXTAREA`, `SELECT` or `contentEditable` targets, then clicks `[data-scenario-step="previous"|"next"]`. At either end that element is a disabled `<button>` (`lib/fablebook/book_live.ex`, `view-stepping` group).

## Current State (measured 2026-12-29)

[VERIFIED: throwaway `mix run` probes against `OperatorHost.Book`, kept outside the repository]

| Screen Story | Missing states | Phone width | Stale waiver |
|---|---|---|---|
| `dispatch_board` | none | missing | none |
| `dispatcher_recovery` | loading, empty | missing | none |
| `driver_app` | none | supported | none |
| `scenario_controls` | loading, error, empty | supported | none |
| `scenario_empty_controls` | loading, error, empty | supported | none |

- Avoided words: 28 unique words, 24 Scenarios, 0 hits (exact, and again with the plural and extraction rules below). A positive control that added "shipment" to the word list produced hits, so the probe was not vacuous. All 24 render; the largest is 5,378 bytes.
- Baseline test runs at HEAD: `bundle`, `dispatch_board`, `canon_copy`, `driver_app`, `scenario_fixture` operator files, 100 passed; `rules`, `testing`, `story`, `catalog_coverage` library files, 39 passed; the four operator files CI does not run, 16 passed.
- `bin/planning_health --stage plan --phase 34`: no errors. `--stage execute`: `plans_missing`, `prerequisite_not_delivered: logistify-showcase:33`.

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| ExUnit | Elixir 1.20.4 | Test registration and assertions | Already what `generate_tests` emits |
| `Regex` (stdlib) | Elixir 1.20.4 | Word-boundary matching | Already used by `Rules` and `bundle/redact.ex` with `Regex.compile!` |
| `phoenix_test_playwright` | `== 0.19.0` (existing host pin) | The arrow-key browser test | Already the operator e2e runner |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Regex copy extraction in `Rules` | `Fablebook.HTML.Tokenizer` (as `canon_copy_test` does) | Exact attribute names, but a 131,072-byte limit and rejection of stray `<`, doctype or XML prologs, each of which would be an unwaivable gap |
| Regex copy extraction | Reusing `Rules.visible_text/1` unchanged | It concatenates text runs with no separator, so adjacent elements glue words together and hide hits |
| Plural tolerance | Listing plurals in `avoid` | Predictable, but "Orders" passes until someone notices |

**Installation:** none.

## Package Legitimacy Audit

This phase installs no external package.

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

## Architecture Patterns

### System Architecture Diagram

```
host test module: generate_tests(Book, known_findings: [...], waivers: [...])
      |
      |  compile time
      |-- literal option reader --> validate entry shape, duplicates, Scenario exists
      |                             (CompileError)
      |-- Catalog.build(Book) ----> stories, scenarios, canon
      |
      |-- one test per Scenario --> check_scenario({book, story, scenario})
      |                                words = per term: avoid -- avoid_exceptions
      |                                Rules.evaluate
      |                                  situation -> inputs -> citations -> render
      |                                  -> placeholder rule
      |                                  -> avoided_word rule
      |                                       copy segments -> count per word
      |                                       count == known ? :pass / :warning : :fail
      |                                  -> waivers, policy -> verdict
      |
      '-- one test per Screen Story -> Catalog screen report (no rendering)
                                        missing | stale | phone -> flunk with instructions
```

### Component Responsibilities

| File | Change |
|------|--------|
| `lib/fablebook/rules.ex` | `avoided_word` in `@rule_ids`; internal options for words and the Scenario's known entries; copy segments and matching |
| `lib/fablebook/testing.ex` | Derive words from canon; split `known_findings` out of runtime options; validate it; register Screen tests; print detail; extend `@doc` |
| `lib/fablebook/story.ex` | `phone_waiver` option, validation, metadata; moduledoc |
| `lib/fablebook/catalog.ex` | Carry `phone_waiver`; `@doc false` Screen report reusing the state helpers |
| `test/fablebook/{rules,testing,story,catalog_coverage}_test.exs` | New cases |
| `hosts/operator/storybook/{operator_book,dispatch_board,phase12_controls_demo}.ex` | Waivers per D-10 |
| `hosts/operator/test/` | Non-vacuity assertion; arrow-key browser test |

### Pattern 1: One rule boundary
**What:** The word check is a finding like any other, so waivers, `:draft` policy, output and verdict come for free. Append the finding only when the word list is non-empty, so canon-less Books and existing result shapes do not change.

### Pattern 2: Exact-match ratchet per Scenario
**What:** Compare found counts with known counts for that one Scenario. Greater is a gain, smaller is stale; both fail. No global aggregation state and no baseline file. The one case a per-Scenario test cannot see (an entry naming a Scenario that no longer exists) is caught at compile time.

### Pattern 3: Waivers live with what they exempt
**What:** State and phone exemptions on the Story; word exemptions in `waivers:` scoped to a Story or Scenario. A waiver is a deliberate exemption; a known finding is debt to remove.

### Anti-Patterns to Avoid
- **Scanning source files:** the manual's recipe says parse code, not text; Fablebook has the rendered output, so scan that.
- **Auto-writing the known list** or an "update" flag: the same hazard as auto-accepting a baseline.
- **A global opt-out** (`avoided_words: false`, an ignore list in test options): ADR 0024 rejects it.
- **Printing matched copy in failures:** adopter Scenario data may be sensitive; print word, term and count.
- **Changing `@copy_attributes` while there:** narrowing it would loosen the placeholder gate. Give the new rule its own pattern.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Exemptions from the word rule | A second ignore mechanism | Existing `waivers:` in `Rules` | Scoped, reasoned, counted |
| Covered and waived classes | A new traversal | `story_covered_states`, `story_waived_states` in Catalog | Already handle atom or list `state:` |
| Scenario enumeration | Source globbing | `scenario_cases/2` and `Catalog.build/1` | Compiled truth |
| Character references | An entity library | `decode_character_references/1` in `Rules`, plus the five HEEx escapes | No dependency |
| Known-findings file format | JSON or `.exs` data file | Literal option to `generate_tests` | No parser, no eval (ADR 0004) |

## Common Pitfalls

### Pitfall 1: Test options leak into `Rules`
**What goes wrong:** every Scenario returns a `:gap` with `invalid_options`.
**Why:** `runtime_options` passes through and `valid_options?/1` rejects unknown keys.
**Avoid:** take `known_findings` out in the macro, pass only that Scenario's entries, and add the keys to `@known_options`.

### Pitfall 2: Exact matching misses plurals
The positive control found "shipment" as an exact word but not inside "search shipments" or "all shipments". Match the regular plural (D-07). `es` must be limited to s, x, z, ch and sh, or the avoid word "HU" would match "Hues".

### Pitfall 3: Words glued or split
Concatenating text runs turns `<span>Stop</span><span>run</span>` into "Stoprun". Replace each tag with a space. The trade-off is that a multi-word term can form across two elements ("Dispatch" heading, then "Order 1"); the failure is visible and waivable.

### Pitfall 4: Machine values counted as copy
`\b` in `@copy_attributes` also matches `data-value=` and `phx-value=`. A hidden CSRF input's random token can match a two or three letter word and make the test flaky. Use a lookbehind that rejects `-`, `:` and word characters, and drop hidden inputs.

### Pitfall 5: Exceptions applied globally
`canon_copy_test.exs` computes `union(avoid) -- union(avoid_exceptions)`, so one term's exception un-bans the word for every term. Subtract per term.

### Pitfall 6: Malformed canon words
Canon entry validation does not type-check `avoid`. A blank string would match everywhere and a non-string would raise. Wrap with `List.wrap/1`, and treat blank or non-binary words as a gap.

### Pitfall 7: One `waiver:` map per Story
The dispatch board already waives `:one` with its own reason. Folding the phone exemption into that map would destroy one of the two reasons. Keep `phone_waiver` separate. Note also that `compile.fablebook` accepts any map with `:reason` as a LiveView subject waiver (`lib/mix/tasks/compile.fablebook.ex:335`); a separate key does not widen that.

### Pitfall 8: The host goes red between commits
`bundle_test.exs` calls `generate_tests(OperatorHost.Book)`. The Screen test and the D-10 waivers must land together. This also gives a free red run: before the waivers, exactly four Stories should fail.

### Pitfall 9: Browser keys and negative assertions
Keys pressed inside the Canvas iframe never reach the parent handler, so press on the parent `body`. "Nothing happened" cannot be waited for, and pressing an ignored key followed by a real one can hide a bug, because both may click the same link before the patch lands. Assert that the ignored event was not `defaultPrevented`.

### Pitfall 10: Planning preflight and receipts
See CONTEXT "Preconditions". Delivery receipts must be exactly 1..N [VERIFIED: test/support/planning_state.ex:360-361 `if phase_numbers == [], do: [], else: Enum.to_list(1..length(phase_numbers))`], so do not append a Phase 34 receipt before 31 to 33 exist.

## Code Examples

### Copy segments and counting
[VERIFIED: run standalone on 16 synthetic cases, all as expected, and on the 24 operator Scenarios with 0 hits] Adapt into `Rules`, reusing its `@hidden_blocks`, `@comments`, `@tag_token` and reference decoding.

```elixir
@hidden_input ~r/<input\b(?=(?:[^>"']|"[^"]*"|'[^']*')*?\stype\s*=\s*["']?hidden\b)(?:[^>"']|"[^"]*"|'[^']*')*>/iu
@attribute_copy ~r/(?<![\w:-])(?:aria-label|title|alt|placeholder|value)\s*=\s*(?:"([^"]*)"|'([^']*)')/iu
@named %{"&amp;" => "&", "&lt;" => "<", "&gt;" => ">", "&quot;" => "\"", "&#39;" => "'", "&nbsp;" => " "}

def segments(markup) do
  cleaned =
    markup
    |> then(&Regex.replace(@hidden_blocks, &1, " "))
    |> then(&Regex.replace(@comments, &1, " "))
    |> then(&Regex.replace(@hidden_input, &1, " "))

  text = Regex.replace(@tag_token, cleaned, " ")

  attributes =
    for captures <- Regex.scan(@attribute_copy, cleaned, capture: :all_but_first),
        do: Enum.find(captures, "", &(&1 != ""))

  Enum.map([text | attributes], &normalize/1)
end

def normalize(value) do
  value
  |> then(&Regex.replace(~r/&(?:amp|lt|gt|quot|nbsp|#39);/, &1, fn match -> @named[match] end))
  |> :unicode.characters_to_nfc_binary()
  |> String.downcase()
  |> String.replace(~r/[\s\p{Z}]+/u, " ")
end

def pattern(word) do
  word = normalize(word)
  suffix = if String.ends_with?(word, ~w(s x z ch sh)), do: "(?:es)?", else: "s?"
  Regex.compile!("(?<![\\p{L}\\p{N}])#{Regex.escape(word)}#{suffix}(?![\\p{L}\\p{N}])", "u")
end

def count(markup, word),
  do: markup |> segments() |> Enum.map(&length(Regex.scan(pattern(word), &1))) |> Enum.sum()
```
Cases to carry into unit tests: plural; phrase split by a newline; phrase split by an inline tag; adjacent elements; `aria-label`; `data-value` and `phx-value` ignored; hidden input ignored; "Hues" is not "HU"; "HUs" is; script and comment ignored; "Border" is not "order"; `&nbsp;`; hyphen boundary ("Drop-off" matches "drop"); cross-element phrase (matches, documented).

### Known findings, host side (proposed shape, D-08; the ids are illustrative)
```elixir
Fablebook.Testing.generate_tests(MyAppWeb.Book,
  known_findings: [
    %{
      story: "dispatch_board",
      scenario: "board_error",
      word: "order",
      count: 1,
      reason: "Quoted carrier message; the copy change is scheduled."
    }
  ]
)
```
`word` is the canon word, not the surface form, so "order" and "Orders" count together. Two terms may avoid the same word: match it once and name both. Overlapping words ("dispatch order" and "order") each count.

### Screen report (proposed, D-02 to D-05)
```elixir
@screen_states [:loading, :error, :empty]

@doc false
def screen_report(%{tier: :screen} = story) do
  covered = story_covered_states(story)
  waived = story_waived_states(story)
  declared = story_state_classes(story)

  %{
    missing: (Enum.uniq(@screen_states ++ declared) -- covered) -- waived,
    stale: Enum.filter(waived, &(&1 in covered)),
    phone?: :phone in (Map.get(story, :viewports) || Fablebook.Story.viewports()),
    phone_waived?: is_map(Map.get(story, :phone_waiver))
  }
end
```
Fails when `missing` or `stale` is non-empty, when neither phone flag is true, or when both are. Message outline: name the Story; list what is missing; say "add a Scenario with `state:`, or `waiver: %{reason: ..., states: [...]}`; for phone width add `:phone` to `viewports:` or `phone_waiver: %{reason: ...}`".

### Arrow-key browser test (proposed, D-12; not run)
```elixir
test "arrow keys step through the Story's Scenarios", %{conn: conn} do
  conn = visit(conn, "#{@book_path}/screen/driver_app?scenario=driver_next_stop")
  assert_has(conn, ~s(.phx-connected button[data-scenario-step=previous][disabled]))

  assert js(conn, """
         () => document.body.dispatchEvent(new KeyboardEvent("keydown",
           { key: "ArrowRight", shiftKey: true, bubbles: true, cancelable: true }))
         """),
         "a modified arrow key was claimed by the stepping handler"

  press(conn, "body", "ArrowRight")
  assert_has(conn, "a[data-scenario-step=previous]")

  wait_for_function(
    conn,
    ~s|() => location.search.includes("scenario=driver_completed")|,
    "ArrowRight did not move to the second Scenario"
  )

  press(conn, "body", "ArrowLeft")

  wait_for_function(
    conn,
    ~s|() => location.search.includes("scenario=driver_next_stop")|,
    "ArrowLeft did not return to the first Scenario"
  )

  assert_no_errors()
end
```
`press` comes from `PhoenixTest.Playwright`; `wait_for_function/3` is a private helper at `hosts/operator/test/operator_browser_test.exs:1114`. `dispatchEvent` returns `true` only when no handler called `preventDefault`, and the handler calls it only when it steps, so the ignored case is synchronous and cannot race a patch. The same technique covers a focused input (dispatch from the input element on a controls fixture).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Arrow-key stepping works in a real browser at HEAD (code read only; no browser run this session) | Code Examples | A fix in `assets/js` plus a `priv/static` rebuild joins the phase |
| A2 | `press(conn, "body", "ArrowRight")` delivers a `keydown` with a non-input target | Code Examples | Use another focus target or a JS-dispatched event |
| A3 | Regex tag stripping is adequate for adopter markup (tested on synthetic cases and the operator Book only) | Code Examples | An adopter false positive, visible and waivable |
| A4 | English regular plurals are enough; irregular and non-English plurals are listed in `avoid` | D-07 | Some plural uses pass |
| A5 | One `Catalog.build` per generated test stays cheap for large Books (timed on 24 Scenarios only) | Architecture | Slow adopter suites; build words once per module |
| A6 | The D-10 waiver sentences describe the product correctly | D-10 | Reword; no behaviour change |

## Open Questions

None that block planning. The choices that could be the owner's are recorded as autonomous decisions in `34-CONTEXT.md` and listed there under "Flagged for owner review". OPEN-QUESTIONS Q49 concerns Phase 33; it affects Phase 34 only through the phase-map dependency described in "Preconditions".

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / OTP | All tests | yes | 1.20.4 / 29 | - |
| Node | e2e lane | yes | 26.10.0 | - |
| Playwright npm module | e2e lane | yes (installed under `hosts/vanilla/assets`) | 1.64.1 | `bin/verify_e2e` installs it |
| Chromium cache | e2e lane | yes (not launched this session) | several revisions | hosted e2e job |
| Ports 4017, 4019 | `bin/verify_e2e` | free at research time | - | `PORT`, `FABLEBOOK_OPERATOR_PORT` |

**Missing dependencies with no fallback:** none.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit (Elixir 1.20.4); `phoenix_test_playwright` 0.19.0 for the browser test |
| Config file | `test/test_helper.exs`; `hosts/operator/test/test_helper.exs` (excludes `:browser`) |
| Quick run command | `mix test test/fablebook/rules_test.exs test/fablebook/testing_test.exs test/fablebook/story_test.exs test/fablebook/catalog_coverage_test.exs` |
| Host quick run | `cd hosts/operator && mix test test/bundle_test.exs` |
| Full suite command | `bin/pre_push && mix test && bin/verify_operator_host && bin/verify_e2e` |

`bin/pre_push` does not run the operator suite, so host changes need the explicit command.

### Phase Requirements to Test Map
All rows serve INT-20261222-02 except the last.

| Behavior | Test Type | Command (file) | File Exists? |
|----------|-----------|----------------|-------------|
| A new avoided word fails, naming word, term and count | unit | `mix test test/fablebook/rules_test.exs` | file yes, cases Wave 0 |
| Gain over a known count fails; fewer hits fail; exact match passes with a warning | unit | same | cases Wave 0 |
| Matching table (Code Examples cases), per-term exceptions, blank word, oversize gap | unit | same | cases Wave 0 |
| Scoped `waivers:` waives `avoided_word`; canon-less Book gets no finding | unit | same | cases Wave 0 |
| `generate_tests` runs both checks for a canon-backed fixture Book; bad `known_findings` raise `CompileError` | integration | `mix test test/fablebook/testing_test.exs` | cases Wave 0 |
| Screen missing loading, error, empty or phone fails; waivers satisfy; stale fails; absent `viewports` counts phone; declared gap fails; other tiers ignored | unit | `mix test test/fablebook/catalog_coverage_test.exs` | cases Wave 0 |
| `phone_waiver` shapes accepted and rejected at compile time | unit | `mix test test/fablebook/story_test.exs` | cases Wave 0 |
| Operator Book passes both ratchets; the five Screens and a non-empty word list are what was checked | host integration | `cd hosts/operator && mix test test/bundle_test.exs` | file yes, assertion Wave 0 |
| Arrow keys step; ignored keys do not (Phase 32 residual) | e2e | `bin/verify_e2e` | file yes, test Wave 0 |

### Red before green
- Library: seed a fixture word and a fixture Screen with a gap, and see each new test fail first.
- Host: run `bundle_test.exs` after enabling the Screen test and before adding waivers; expect failures for `dispatch_board`, `dispatcher_recovery`, `scenario_controls` and `scenario_empty_controls`, and none for `driver_app`.

### Sampling Rate
- **Per task commit:** quick run, plus the host quick run when a Story or the macro changed.
- **Per wave merge:** `mix test` and `bin/verify_operator_host`.
- **Phase gate:** `bin/pre_push`, the full command, then one green hosted run on the final head.

### Wave 0 Gaps
- [ ] A canon-backed fixture with `avoid` frontmatter. No fixture under `test/` declares it today. Copy `test/fixtures/canon` into a directory under `_build/` and add `avoid:` to the copied `brand/glossary/shipment.md`, as `test/fablebook/catalog_citations_test.exs:52-56` does for its missing-persona case, rather than editing the shared fixtures.
- [ ] A fixture Screen Story with a state gap and no phone width.
- Framework install: none.

No contract test needs editing, so ADR 0021 forces no PR split. New library tests go in `test/fablebook/`. `CHANGELOG.md` is managed by release-please (`release-please-config.json`), so use a `feat:` commit rather than a hand edit.

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | - |
| V3 Session Management | no | - |
| V4 Access Control | no | - |
| V5 Input Validation | yes | Exact-key, typed validation of `known_findings` and `phone_waiver`; reject blank words; literal-only option reader |
| V6 Cryptography | no | - |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Canon word treated as a pattern | Tampering, Denial of service | `Regex.escape/1` inside a fixed pattern |
| Code or atoms from test options or canon | Elevation of privilege | Existing literal reader; no eval; no new atoms (ADR 0004) |
| Scenario data echoed into CI logs | Information disclosure | Print word, term and count only |
| A check that could not run reported as pass | Repudiation | Gap on oversize or render failure (ADR 0010) |

## Sources

### Primary (HIGH confidence)
- Repository files read this session: `lib/fablebook/{story,rules,testing,catalog,book_live,render}.ex`, `lib/fablebook/html/tokenizer.ex`, `assets/js/fablebook.js`, `hosts/operator/{storybook,test}`, `bin/{verify_operator_host,verify_e2e}`, `test/support/planning_state.ex`, `GLOSSARY.md`, ADRs 0014, 0018, 0019, 0021, 0024, ROADMAP, the phase map, INT-20261222-02 and the manual reference.
- Local probes, test runs and `bin/planning_health` output, 2026-12-29.
- GitHub CLI, PR #194 and #196 merge facts.

No web or Context7 lookup was made: the phase adds no library and no unfamiliar API.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - nothing new is added.
- Architecture: MEDIUM - grounded in the existing code, but the public shapes are unreviewed and no prototype ran through `generate_tests` itself.
- Pitfalls: HIGH for those read or reproduced here; MEDIUM for the browser ones.

**Research date:** 2026-12-29
**Valid until:** 2027-01-28, or until Story options, `Rules` or the operator Stories change.
