# Phase 34: Coverage ratchets: screen states and avoided words - Context

**Gathered:** 2026-12-29
**Status:** Ready for planning, with two planning-data preconditions before execution (see Preconditions)
**Mode:** Autonomous, as directed by the launching task. Every D-NN below is a Claude decision, not an owner ruling. The owner can overrule any of them.

<domain>
## Phase Boundary

Make two coverage ratchets from the Storybook quality manual executable (INT-20261222-02):

1. Every Screen Story covers loading, failure, empty and a phone width, or carries a reasoned Waiver.
2. Rendered copy cannot gain a glossary `avoid` word. Known findings can only shrink.

The phase also takes one residual from Phase 32: a browser assertion that the arrow keys step through a Story's Scenarios.

No UI surface changes, no new runtime dependency, no new CI job or workflow, no gate lowered.
</domain>

<decisions>
## Implementation Decisions

### Where the ratchets run
- **D-01:** Both ratchets run inside `Fablebook.Testing.generate_tests/2`, on by default. A host that already calls it gets both with no new call. No new public module, no new public function, no new CI job and no new operator test file. ADR 0024 lists both rules as defaults and rejects opt-in strictness; ADR 0014 names `generate_tests` as the adopter's test entry.
  - Rejected: separate opt-in assertion functions (opt-in rules never get switched on), a Catalog build or compile failure (blocks drafting a Story), `bin/verify_canon` (loads canon only, hard-coded to the operator host), an operator-only test (adopters get nothing).

### Screen state ratchet
- **D-02:** It applies to `tier: :screen` Stories. Required: `:loading`, `:error` (the manual's "failure"), `:empty` and a phone width. A state class is met only by a Scenario that carries it, or by the Story's `waiver:` states. `:failed` does not stand in for `:error`. Phone width is met when `:phone` is in the Story's `viewports:`, or `viewports:` is absent (all widths).
- **D-03:** Every class a Screen lists in `state_classes` must also have a Scenario or a Waiver (ADR 0024: "Coverage gaps | warning; error on Screens"). Non-Screen tiers are unchanged.
- **D-04:** The ratchet shrinks. A waived class that a Scenario now covers fails, and so does a phone waiver on a Story that supports phone.
- **D-05:** The phone waiver is a new Story option, `phone_waiver: %{reason: "..."}`. State waivers keep the existing `waiver: %{reason: ..., states: [...]}`. **Public DSL, flagged for owner review.**
  - Rejected: `viewports:` inside `waiver:` (one reason would cover two unrelated exemptions, and the dispatch board needs two reasons), `waiver:` as a list (changes an existing type and its consumers), `:phone` as a state class (a width is not a situation), waivers in test options (not declared on the Story, so not in Catalog data), deriving the exemption from `platform: :desktop` (silent, no written reason).
  - This departs from the manual's "per-Book waiver list": ADR 0024 and GLOSSARY scope a Waiver to one Story, Scenario or canon entry.

### Avoided-word ratchet
- **D-06:** It is a per-Scenario rule, `avoided_word`, in the existing rule boundary. The words come from the Book canon's term entries: for each term, `avoid` minus that same term's `avoid_exceptions`. A Book without canon, or with no avoid words, gets no finding. A scoped, reasoned waiver works through the existing `waivers:` option.
- **D-07:** Scanned copy is all rendered text (not script, style or comments; hidden elements included) plus `aria-label`, `title`, `placeholder`, `alt` and `value`. Hidden inputs are skipped, because a CSRF token could match a short word at random. Matching is case-insensitive, NFC, whitespace-collapsed, on Unicode word boundaries, and includes the regular plural (`s`, or `es` after s, x, z, ch, sh). Markup over the existing 262,144-byte limit is a gap, never a pass. Failure output names the word, the term and the count, not the surrounding copy.
  - `retired` wording is not added: no term declares it and it has no consumer.
  - **Narrowed 2026-12-29 (code review WR-04, a Claude decision):** `value` is read only where an element shows it, which is an `input` whose `type` is not `hidden`, `checkbox`, `radio`, `password`, `color`, `range`, `file` or `image`, and a `datalist` option. Everywhere else, such as an option or button, it is a machine identifier. `aria-label`, `title`, `placeholder` and `alt` are still read on every element.
- **D-08:** Known findings are an inline literal list in the host's test: `generate_tests(Book, known_findings: [%{story: "...", scenario: "...", word: "...", count: 1, reason: "..."}])`. Each Scenario must match its entries exactly. More hits fail, and fewer hits fail until the entry is lowered or removed. A known hit is reported as a warning. A malformed, duplicate or unknown-Scenario entry is a compile error. Nothing writes or updates the list automatically. Use "known findings", never "baseline" or "allowlist" (GLOSSARY).
- **D-09:** Today's hits are zero (measured 2026-12-29 over all 24 operator Scenarios and 28 words, plurals included). The operator host therefore passes no `known_findings`. Do not invent entries. The gain and shrink paths are proven with library fixtures.

### Operator host adoption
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

### Arrow-key residual
- **D-12:** Add one test to `hosts/operator/test/operator_browser_test.exs` (existing e2e lane). On the driver Screen route, ArrowRight moves to the next Scenario and ArrowLeft returns. Cover ignored input too: a Shift+ArrowRight event is left unclaimed (not `defaultPrevented`), and the previous control is disabled at the first Scenario. Test only, no library change.

### Claude's Discretion
- Internal placement of the Screen coverage function (next to `section_coverage` in `Fablebook.Catalog` is recommended).
- Finding and failure message wording, following the manual's rule that a failure reads as instructions (what is wrong, how to fix, how to record an exception).
- Plan split. Recommended: 34-01 avoided words end to end; 34-02 Screen states, `phone_waiver`, operator waivers and the arrow-key assertion.
</decisions>

## Preconditions before execution

Both are planning data, found by running the health check this session.

1. `bin/planning_health --stage execute --phase 34` fails with `prerequisite_not_delivered: logistify-showcase:33`. ROADMAP says Phase 34 depends on Phase 31; `.planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json` says `logistify-showcase:33`, which is blocked on Q49. Set it to `logistify-showcase:31`.
2. `.planning/references/PHASE-DELIVERIES.json` has no Phase 31 record although PR #194 is merged. Append it: `pr` 194, `reviewed_head` `e3998ec015e17936965058ae1e04052cb3a08eae`, `merge_commit` `000772a60f3b5601a0f0d02e044890a00f2cceab`, `ci_run` `https://github.com/szTheory/fablebook/actions/runs/52385615748`.

With both applied to a scratch copy, the only remaining execute error was `plans_missing`.

Later, not blocking this phase: receipts must be contiguous from 1, so a Phase 34 receipt cannot be appended until 31, 32 and 33 have records. Phases 32 and 33 have no PR of their own.

## Flagged for owner review (not blocking)

- New public Story option `phone_waiver:` (D-05). Hard to reverse once adopters write it.
- `generate_tests` gains two checks that are on by default, a `known_findings:` option and a waivable rule id `avoided_word` (D-01, D-06, D-08). ADR 0019 allows breaking changes in 0.x minor releases.
- The waiver reasons in D-10 are product statements written by Claude.

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

- `.planning/ROADMAP.md`, Phases 32 and 34 - goal, dependency, the arrow-key residual.
- `.planning/intent/sources/2026-12-22-02-apply-the-storybook-quality-manual.md` - INT-20261222-02.
- `.planning/references/STORYBOOK-QUALITY-MANUAL.md` - the two ratchets (items 2 and 3).
- `docs/adr/0024-strict-by-default-with-waivers.md` - default severities, scoped Waivers only.
- `docs/adr/0014-testing-strategy.md` - `generate_tests` as the adopter entry.
- `docs/adr/0012-canon-format.md` - glossary frontmatter (`avoid`, `avoid_exceptions`).
- `docs/adr/0021-delivery-rules.md` - contract tests are not edited with what they guard; at most five plans.
- `docs/adr/0018-dependency-budget.md`, `docs/adr/0004-no-eval-no-new-atoms.md`.
- `GLOSSARY.md` - State class, Waiver, Coverage, Gap, Finding, Known findings, Ratchet.
- `.planning/VERIFICATION.md` - automate acceptance; a check that did not run is `not-run`.

No UI-SPEC applies: no UI surface changes.
</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable assets
- `lib/fablebook/testing.ex` - `generate_tests/2`, literal-only option reader, failure formatting.
- `lib/fablebook/rules.ex` - rule ids, scoped waivers, `:draft` policy, copy extraction regexes and character-reference decoding.
- `lib/fablebook/catalog.ex` - `section_coverage`, `story_covered_states`, `story_waived_states`.
- `lib/fablebook/story.ex` - Story option validation, state classes, viewports.
- `hosts/operator/test/canon_copy_test.exs` - existing copy check for two sections.

### Established patterns
- Waivers are reasoned, scoped and literal. Stale in-test waivers already fail in `hosts/operator/test/demo_fidelity_test.exs`.
- Internal modules are `@moduledoc false`; helpers called by macro output are `@doc false`.

### Integration points
- `hosts/operator/test/bundle_test.exs` already calls `generate_tests(OperatorHost.Book)` and runs in CI, so no CI wiring changes. The library change and the operator waivers must land together or that suite goes red.
</code_context>

<specifics>
## Specific Ideas

The manual's ratchet recipe applies to both: record existing violations with reasons, fail on anything new, fail when a recorded one no longer occurs, prove the check looked at something, and write the failure message as instructions.
</specifics>

<deferred>
## Deferred Ideas

- Wire `demo_fidelity_test`, `controls_control_test`, `controls_tracer_test` and `controls_url_test` into `bin/verify_operator_host`. CI never runs them. All 16 tests passed locally on 2026-12-29. Recommended as a small quick task.
- Show Story waivers and phone waivers in the UI catalog and in coverage reports (ADR 0024 asks for a badge).
- `retired` wording as its own zero-tolerance word source, once a term declares it.
- GLOSSARY's State class list omits `failed`, `bulk_selected` and `bulk_done`, which the code has.
- Phase 35 `deferred-items.md`: the 320px leader-line, specimen-column and loading-board skeleton defects, and the unpinned two-column type layout. None is a coverage-ratchet item. The two unformatted operator test files are also left as they are; do not reformat `operator_browser_test.exs` wholesale while adding the D-12 test.
- Manual item 4, the known-bug Scenario index.
</deferred>

---

*Phase: 34-coverage-ratchets-screen-states-and-avoided-words*
*Context gathered: 2026-12-29*
