# Phase 28: Citation enforcement and operator state set - Context

**Gathered:** 2026-12-21
**Status:** Ready for planning

<domain>
## Phase Boundary

Resolve and enforce canon citations, complete the operator dispatch board's declared state set, and declare coverage. Phase 28 adds citation existence (`:broken_citation`), `section:` on Stories, the product canon's Operator console and Driver app Sections, the nine remaining console Scenarios on the existing board component, the catalog coverage/orphan report, and `bin/verify_canon` in the lint and pre-push lanes. It does not add Foundations, the operator browser harness, driver screens, the Journey, or the owner review; those are Phases 29 to 31.

</domain>

<decisions>
## Implementation Decisions

### Citation enforcement
- The catalog build resolves persona and job citations against `catalog.canon` after `ensure_unique_ids/1` and before component building. A citation absent from the canon fails with `%Fablebook.Error{type: :broken_citation}` whose `details` name `kind`, `id`, `story_id`, `scenario_id`, `file`, `line` and `fix`.
- An Area or Screen Scenario with no persona/job citation warns while the Book's canon has no persona; once it has one, it fails with `:broken_citation` and `details.issue: :missing_citation`. Primitive and Pattern Scenarios are exempt.
- A Scenario-level `waiver: %{reason: "..."}` suppresses only the missing-citation finding and is counted and visible. A Story-level waiver does not suppress it. Only persona and job citations are enforced; twin citations are ignored.
- A Book without a canon reports the citation check `:not_run`; the catalog build succeeds.
- The existing operator citations migrate in the implementation change set: `ops-lead` → `persona-dispatcher`, `JOB-01`/`JOB-02` → `job-dispatcher`. The two control-demo Screen Scenarios gain a reasoned Scenario waiver. Enforcement and migration land together because `Fablebook.Testing.generate_tests/2` builds the catalog at compile time.
- The `phase12_controls_demo` Scenarios keep their ungrouped position; they are fixture Stories, not product content.

### Sections and the product canon
- `Fablebook.Story` gains a `section:` option (nonempty string or nil); the catalog carries `story.section`; `CatalogComponents` prefers the Story section over the component-declaration section for sidebar grouping and the Book overview.
- The product canon declares the Operator console and Driver app Sections and their personas and jobs: `persona-dispatcher`/`job-dispatcher` and `persona-driver`/`job-driver`. The shipper persona, job and portal stay out of scope.
- Story `section:` values are the canon section titles, `"Operator console"` and `"Driver app"`, not the entry ids. The legacy component declaration keeps its `"Dispatcher"` section as the fallback for components without a Story section.
- The board and the legacy `DispatcherRecovery` Story both use `section: "Operator console"`. The fixture control Stories stay ungrouped.

### Operator state set
- The board component keeps one public `board/1` template and branches inside it on a new explicit `state` attr; the shell is not duplicated. New optional attrs carry `message`, `skeleton_rows`, `pager`, `bulk` and `note`. The existing happy attrs stay exactly as they are, so the happy-state tests remain green.
- The nine remaining console cases become nine Scenarios on the board Story, with ids prefixed to avoid the legacy collisions: `board_empty`, `board_loading`, `board_error`, `board_long`, `board_many`, `board_boundary`, `board_failed_shipment`, `board_bulk_selected`, `board_bulk_done`. The happy Scenario stays `dispatch_board` and first.
- Each Scenario uses the source case's exact copy, ids, values and scheme: `case-console-board` is the only light case; the other nine are dark. The bulk-done state uses `Assigned` as the row status and honestly marks the replacement driver as not provided in the source.
- The `one` state class has no console case and gets a Story-scoped reasoned Waiver naming `:one`: the only single-row console case is the boundary case, whose declared copy is the last-page count and the 500-selection cap and is already the boundary Scenario. No screen is invented.
- The public state classes gain `:failed`, `:bulk_selected` and `:bulk_done` additively; the existing classes are unchanged.
- Every board Scenario cites `persona-dispatcher` and `job-dispatcher`, and its first citation pointer is the source case (`/cases/N`); the copy and data pointers are added to `attrs.citations`. The legacy Scenarios keep their pointer citations and only migrate the Story-level persona/job.
- The board remains a static depiction: no `phx-*`, inert buttons, no keyboard model. Loading gets `aria-busy="true"` with skeleton rows and a `Loading` count; error gets `role="alert"`; empty has no live role.

### Coverage and verification
- The catalog exposes a computed `coverage` map: citation status and findings, orphan personas, uncovered jobs, and per-section state-class coverage with waived classes and gaps. It is report-only in Phase 28; the driver persona/job are declared before their Scenarios (Phase 30), so they appear as orphan/uncovered rather than failing the build.
- The operator section's coverage must have `gaps == []` (the `one` class is waived). Every operator Screen Scenario cites the dispatcher persona and job. A pairwise render-hash test proves no two operator Scenarios render identically.
- `bin/verify_canon --check-canon` runs in the existing `lint` job and in `bin/pre_push`; no new job or workflow, and `ci.yml` stays under 250 lines. The script keeps its fixed-mode contract and adds the notice, section-reference and provenance-entry checks.
- A durable wiring guard is a new contract file landed in its own test-only commit/PR under ADR 0021; the existing `ci_shape_test` and `ci_scripts_test` are not edited.
- Recorded outputs (manifest fixtures, the `bulk_reassignment` bundle golden, the compiled-ID pin) are regenerated in the final commit with a `Recorded-Output-Change:` trailer. `failed_shipment.md` stays unchanged.
- The requirement and roadmap wording "eight of nine console cases are dark" is corrected to "ten console cases: one light, nine dark".

### Decided autonomously
- [Enforcement] Q: "Where does citation resolution run?" → Selected: "In `build_raw/2` after unique ids and before components" — additive step in one function.
- [Enforcement] Q: "How is a missing citation distinguished from a broken one?" → Selected: "One `:broken_citation` type, with `details.issue: :missing_citation` for the missing case" — no new error type.
- [Enforcement] Q: "What suppresses a missing citation?" → Selected: "A Scenario-level waiver with a reason only" — the existing waiver shape.
- [Enforcement] Q: "What does a canon-less Book report?" → Selected: "`:not_run` for citation, orphan and uncovered checks" — no build failure.
- [Enforcement] Q: "When do the operator citations migrate?" → Selected: "In the implementation change set" — compile-time catalog generation requires it.
- [Sections] Q: "Is `section:` required?" → Selected: "Optional; nil means ungrouped" — fixture Stories stay valid.
- [Sections] Q: "Which section values do Stories use?" → Selected: "The canon titles `Operator console` and `Driver app`" — readable sidebar copy.
- [Board] Q: "One template or many?" → Selected: "One public template with a `state` branch" — keeps the existing contract scan and the shell single.
- [Board] Q: "How are the new Scenario ids formed?" → Selected: "`board_`-prefixed ids" — avoids the legacy cross-Story id collision.
- [Board] Q: "How is the `one` class covered?" → Selected: "A Story-scoped reasoned Waiver" — no invented screen.
- [Board] Q: "Which status does bulk-done show?" → Selected: "`Assigned` (neutral chip) from the flow outcome" — the flow is cited and the base case row is `Failed`.
- [Board] Q: "How are scheme values expressed?" → Selected: "`data-scheme` plus host CSS attribute selectors" — locked by the Phase 27 UI-SPEC.
- [Coverage] Q: "Is coverage a page or data?" → Selected: "A computed catalog map, report-only in Phase 28" — no new UI.
- [Coverage] Q: "Do orphan personas fail the build?" → Selected: "No; report them until their Scenarios exist" — the driver prerequisite lands in Phase 30.
- [Verification] Q: "Where does `bin/verify_canon` run?" → Selected: "The existing `lint` job and `bin/pre_push`" — no new job.
- [Verification] Q: "How is the wiring guarded?" → Selected: "A new contract file in its own test-only PR" — ADR 0021 separation.

### Claude's Discretion
None — every question was decided autonomously from the source, the milestone requirements and the prior phase's locked decisions.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.Rules.resolve_citations/2` already returns the `:broken_citation` shape and must receive both persona and job maps (even empty).
- `Fablebook.Catalog.build_raw/2`, `build_story/2`, `build_scenario/5` are the exact seams; `normalize_build_result/1` already passes `%Error{}` through.
- `Fablebook.CatalogComponents.tier_groups/1`/`section_groups/1` already group by section; only the section source changes.
- `OperatorHost.Components.DispatchBoard.board/1` and its `%{attrs: ...}` Scenario shape are the base for the nine states.
- `bin/verify_canon` already has `--check-canon`, `--check-source` and `--self-test`; the lint wiring is one line.

### Established Patterns
- Stories are compiled modules sorted by name; the board Story stays first.
- Scenario metadata is literal keyword metadata; the waiver shape is `%{reason: "..."}`.
- Recorded outputs carry a `Recorded-Output-Change:` trailer.
- Contract tests are never edited in the implementation PR; new ones land separately.

### Integration Points
- `lib/fablebook/{catalog,story,rules,catalog_components}.ex`.
- `hosts/operator/storybook/dispatch_board.ex`, `operator_book.ex`, `phase12_controls_demo.ex`, `hosts/operator/design/product/**`.
- `hosts/operator/test/{dispatch_board,operator_host,catalog_ui,catalog_reload,canon}_test.exs`, manifest and bundle fixtures, `bin/verify_operator_host*`.
- `.github/workflows/ci.yml` (lint), `bin/pre_push`, `bin/verify_canon`.

</code_context>

<specifics>
## Specific Ideas

- Ten console cases: `case-console-board` (light) plus nine dark cases. The exact copy is in the Phase 28 research and the pinned records.
- The board's happy state stays the opening Canvas and the first Scenario.
- The UI catalog is the product name; never "workbench".
- The name-not-cleared notice stays in the Book description and provenance, and the board footer.

</specifics>

<deferred>
## Deferred Ideas

- Foundations, token/glossary/persona cards, the cheap canon lints and the operator browser harness: Phase 29.
- Driver screens: Phase 30. Journey, browser proof and owner review: Phase 31.
- A compile-time citation `CompileError`; a coverage page in the UI catalog; retiring the legacy Scenarios (Phase 31 repoints the Journey).
- Full JOURNEY-02 checks, the shipper portal, the three-Book split, Placement and static render.

</deferred>
