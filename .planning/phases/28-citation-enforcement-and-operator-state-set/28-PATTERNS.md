# Phase 28 — Pattern Map

Phase 28 extends Phase 27's code. The closest analogs are the Phase 27 files; use them rather than inventing new shapes.

| New/modified file | Closest analog | Pattern to reuse |
|---|---|---|
| `lib/fablebook/catalog.ex` (citation step, coverage) | `lib/fablebook/catalog.ex` `build_raw/2`, `build_story/2`, `build_scenario/5`; `27-PATTERNS.md` | `with` chain; `%Error{}` pass-through; `reduce_while` normalizers |
| `lib/fablebook/story.ex` (`:section`, `:waiver`, state classes) | `lib/fablebook/story.ex` option validation; `27-01-PLAN.md` | closed-key sets, duplicate-key rejection, literal checks, `waiver.reason` shape |
| `lib/fablebook/rules.ex` (citation resolution reuse) | `Rules.resolve_citations/2`; `27-PATTERNS.md` | reuse the existing `:broken_citation`; do not add a second resolver |
| `lib/fablebook/catalog_components.ex` (story section grouping) | `tier_groups/1` / `section_groups/1` | one `entry_section/1` precedence helper |
| `hosts/operator/storybook/dispatch_board.ex` (nine states) | the existing `board/1` and `phase12_controls_demo.ex` | one public template with `:if` branches; private helpers; `%{attrs: ...}` Scenario shape |
| `hosts/operator/priv/static/assets/app.css` (state blocks) | the existing `.lx-board` block and Phase 27 UI-SPEC | `--lx-*` roles only; component-geometry exceptions documented |
| `hosts/operator/test/dispatch_board_test.exs` (states) | the existing 18 board tests; `operator_host_test.exs` contrast/CSS helpers | source-copy assertions, CSS declaration helpers, pairwise render hash |
| `bin/verify_canon` (notice/section/provenance checks) | `bin/verify_canon` `check_canon/0`; `bin/verify_logistify_source` | fixed modes, bounded reads, `not-run` honesty |
| `.github/workflows/ci.yml`, `bin/pre_push` (wiring) | the existing lint step and pre-push steps | one line each; no new job |
| `test/contract/canon_verify_wiring_test.exs` (new, own PR) | `test/contract/canon_source_test.exs` | source scan, exact-path allowlist |

Key pins to respect: `CatalogComponents` uses `entry.section` today; the Story section takes precedence. The board's happy attrs and the legacy `DispatcherRecovery` Story's pointer citations stay unchanged except for the persona/job migration. Recorded outputs use the `Recorded-Output-Change:` trailer.
