# Phase 28 — Research

**Synthesized:** 2026-12-21 from two implementation-ready research lenses (operator state set; citation enforcement, sections and coverage). Both read the pinned source and the current code.

## Summary

Phase 28 has two independent workstreams that meet at the operator host: (1) citation existence, `section:` on Story, the product canon's two Sections and the catalog coverage report; (2) the nine remaining console Scenarios on the existing board component. The enforcement must land with the operator citation migration in one change set because `Fablebook.Testing.generate_tests/2` builds the catalog at compile time.

## Citation enforcement

- Run in `lib/fablebook/catalog.ex` `build_raw/2` after `ensure_unique_ids/1` and before `build_components/3`; `normalize_build_result/1` already passes `%Error{}` through.
- Reuse `Fablebook.Rules.resolve_citations/2` (it must receive both `persona` and `job` maps, even empty) and the existing `%Error{type: :broken_citation}`.
- Absent-from-canon citation: `details` carry `kind`, `id`, `story_id`, `scenario_id`, `file`, `line`, `fix`.
- Missing citation on an Area/Screen Scenario: `:broken_citation` with `details.issue: :missing_citation`; warns while the canon has no persona, errors after the first persona; a Scenario-level `waiver: %{reason: ...}` suppresses only this finding; a Story-level waiver does not.
- A canon-less Book reports `:not_run` for citation, orphan and uncovered checks.
- Add `waiver` to the scenario map and `section` to the story map; add `:section` to `@story_option_keys`, `:waiver` to `@scenario_option_keys`, `Story.state_classes/0`, and the three state atoms `:failed`, `:bulk_selected`, `:bulk_done`.

## Sections and coverage

- `CatalogComponents.section_groups/1` uses `story.section` first, then the component declaration's `section` as fallback; `components/1` and `overview/1` both follow.
- Canon section values are the titles `"Operator console"` and `"Driver app"`.
- The catalog exposes `coverage`: citation status/findings/waiver count, orphan personas, uncovered jobs, and per-section state-class coverage with waived classes and gaps. Report-only in Phase 28; the driver persona/job are declared before their Phase 30 Scenarios.
- The operator section must have `gaps == []` (the `one` class is waived).

## Operator state set

Ten console cases; `case-console-board` is light and the other nine are dark. Nine new Scenarios on the existing Story, `board_`-prefixed:

| Scenario | caseId | state | key copy |
|---|---|---|---|
| `board_empty` | case-console-empty | `:empty` | `No shipments match these filters.` / `Clear a filter or widen the dates.` / `Clear filters` |
| `board_loading` | case-console-loading | `:loading` | `Loading`; five skeleton rows |
| `board_error` | case-console-error | `:error` | `Could not load shipments.` / `The board was last updated at 14:20 CET.` / `Try again` |
| `board_long` | case-console-long-german-label | `:long` | `Zustellfenster überschritten`, `Rückfrage beim Disponenten offen`, `Livraison reportée d’une heure`, `Destinataire prévenu` |
| `board_many` | case-console-many | `:many` | `1 to 50 of 1,284`; Previous/Next |
| `board_boundary` | case-console-boundary | `:boundary` | `1,251 to 1,284 of 1,284` / `500 selected, the most at once.` |
| `board_failed_shipment` | case-console-failed-shipment | `:failed` | `Nobody was at the dock.` / `Reassign` / `Try again` |
| `board_bulk_selected` | case-console-bulk | `:bulk_selected` | `12 selected` / `Reassign` / `Retry` / `Export` |
| `board_bulk_done` | case-console-bulk-done | `:bulk_done` | `12 shipments reassigned.`; row status `Assigned`; driver `Not provided` |

- Keep one public `board/1` template with a `state` branch; new attrs `message`, `skeleton_rows`, `pager`, `bulk`, `note`; the happy attrs stay exactly as they are.
- Each Scenario cites `persona-dispatcher`/`job-dispatcher`; first pointer `/cases/N`; add copy/data pointers.
- The `one` class gets a Story-scoped reasoned Waiver: no console case declares a one-row board; the boundary case is the nearest single-row evidence and is already distinct.
- Accessibility: loading `aria-busy="true"` with `aria-hidden` skeleton rows; error `role="alert"`; empty no live role; header retained; inert actions `aria-disabled="true"` and `tabindex="-1"`.

## Recorded outputs and pins

- Regenerate `hosts/operator/test/fixtures/manifest/index.json` and `components.json`, and the `bulk_reassignment` bundle golden (citations + source line) with a `Recorded-Output-Change:` trailer; `failed_shipment.md` stays unchanged.
- Update `bin/verify_operator_host_prod`'s exact ID pin; add any new host test file to `bin/verify_operator_host`.
- `bin/verify_canon --check-canon` goes in the existing `lint` job (one line; `ci.yml` 239 → 240, cap 250) and `bin/pre_push`. No `ci_shape_test`/`ci_scripts_test` edit. A new wiring contract file lands in its own test-only PR.

## Pitfalls

1. The contract test `test/contract/canon_source_test.exs` `rendered_template/1` captures only the first `~H`; keep one template.
2. Cross-Story id collisions: the legacy Story already has `failed_shipment`/`bulk_reassignment`; prefix the board ids.
3. `Rules.resolve_citations/2` returns `:gap` if either map is missing; never treat `:gap` as pass.
4. Source gaps: many/bulk/boundary declare counts that exceed their listed ids; bulk-done has no picture and no `/copy` key, and the replacement driver is absent. Render declared copy and known rows; mark `Not provided`.
5. The happy-state tests (five rows, two selected, light, no state markup, CSS geometry/contrast/fonts) must stay green; the `state` attr is explicit and defaults to `:happy`.
6. Coverage must be deterministic and free of map-order dependence.

## Validation Architecture

| Requirement | Automated check | Negative control |
|---|---|---|
| CANONCORE-04 | `test/fablebook/catalog_citations_test.exs` (positive, broken, missing, warn, waiver, Story-waiver, not-run) | cite `persona-missing`; uncited Screen with a canon persona |
| CANONCORE-05 | `catalog_coverage_test.exs` (orphans, uncovered, sections, gaps, waived) + `bin/verify_canon --check-canon` in lint/pre_push | a second canon persona/job cited by nobody |
| LOGCANON-02 | `story_test.exs`/`catalog_test.exs` (`section:`), host `canon_test.exs` (driver persona/job/sections) | non-string/empty section; shipper/portal absent |
| SHOWCASE-02 | host `dispatch_board_test.exs` per-state copy/scheme + pairwise render hash | two identical renditions; wrong scheme |
| SHOWCASE-03 | host coverage test (`gaps == []`, every operator Scenario cites dispatcher, no orphans/broken) | remove a citation; remove the `one` waiver |

Quick commands: `mix test test/fablebook/catalog_citations_test.exs test/fablebook/catalog_coverage_test.exs --warnings-as-errors`; `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs test/canon_test.exs --warnings-as-errors`. Full: `mix ci`, `bin/verify_operator_host`, `bin/verify_canon --check-canon`. Hosted exact-head CI is the phase receipt; the browser geometry remains `not-run` until Phase 29.

## Sources

- `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`, `28-CONTEXT.md`, `27-UI-SPEC.md`, `27-04-SUMMARY.md`
- `lib/fablebook/{catalog,story,rules,catalog_components}.ex`, `lib/fablebook/testing.ex`
- `hosts/operator/storybook/{dispatch_board,operator_book,phase12_controls_demo}.ex`, `hosts/operator/design/**`, host tests and fixtures
- Pinned source `.cache/brand_sources/logistify-brand` at `6189eb2`: `records/logistify/logistify-records.json`, `BRAND.md`, `brand.json`
