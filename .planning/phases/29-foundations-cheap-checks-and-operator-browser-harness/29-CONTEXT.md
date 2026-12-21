# Phase 29: Foundations, cheap checks and operator browser harness - Context

**Gathered:** 2026-12-21
**Status:** Ready for planning

<domain>
## Phase Boundary

Present the resolved canon in the UI catalog as a Foundations view, enforce that the rendered Logistify UI uses only canon-declared values, run the cheap canon checks in the existing lanes, and put the operator-host browser harness into the existing `e2e` leg. Phase 29 adds a library-owned `?view=foundations` catalog view, a role-value conformance test and source lint, glossary/retired-wording/contrast/`thisNotThat` checks, and an operator-host Playwright leg. It does not add the driver screens, the Journey as a first-class entry, the owner review, Placement, static render, Themes, Directions, `mix fablebook.tokens`, or the shipper portal; those stay in Phases 30 to 31 or later.

</domain>

<decisions>
## Implementation Decisions

### Foundations surface
- Foundations is a new book-level catalog view at `?view=foundations`, beside `?view=overview` and `?view=journeys`. — **Reversibility:** costly — the query shape is a public URL contract pinned by the canonical-URI guard and the catalog UI tests; changing it later touches the router clause, the sidebar link, the canonical query check and every pinned route.
- A Book whose catalog carries no canon hides the Foundations link, and a direct `?view=foundations` URL on such a Book falls back to the overview. No empty Foundations page exists. (Delegated: Claude's discretion.)
- Foundations renders the merged canon (`brand` layered under `product`) from `catalog.canon`, not a second read of the design directory.
- Sections in order: tokens (swatches and type scale), glossary table, personas, jobs, contrast pairs, provenance and source commit, known source differences.
- Token swatches are generated elements with generated classes or SVG, never inline `style`; type specimens use the declared type values; the glossary is a table; persona and job cards link to the Scenarios that cite them.
- Canon prose is rendered as escaped paragraphs split on blank lines. No Markdown renderer is introduced into the catalog view.

### Role-backed CSS and conformance
- `hosts/operator/priv/static/assets/app.css` stays hand-authored; its `--lx-*` declaration blocks remain the single declaration layer. Phase 29 does not generate the CSS.
- A conformance test in the operator host suite parses the `app.css` declaration blocks and fails when a declared color, type or spacing literal is not present in the canon token values.
- A conformance test over the rendered operator board fails when a rendered color, type or spacing value resolves outside the canon.
- A source lint scans `hosts/operator/storybook/*.ex` screen modules and fails on raw `#hex`, `rgb(`, `hsl(`, `px` and `rem` literals; CSS files are out of its scope because they are the declaration layer.
- The known source differences list lives in a host-owned canon `rule` entry and is rendered by Foundations; the UI-SPEC table is its source.

### Cheap canon checks
- Pure canon checks run in the root `mix ci` lane; checks over rendered text and accessible names run in the operator host suite.
- Retired wording is derived from data: glossary entries' rejected terms plus the rejected side of the voice entry's `thisNotThat` pairs.
- The glossary and retired-wording checks inspect rendered text nodes and the accessible names `aria-label`, `title`, `placeholder`, `alt` and `value`.
- The declared contrast pairs are checked against the canon's declared values in the root lane; the rendered board's contrast is covered by the existing board contrast test.
- `bin/verify_canon --check-canon` keeps its fixed-mode contract and gains the entry, token-file, provenance-commit and name-not-cleared checks required by the requirement; the lint and `bin/pre_push` wiring already exists from Phase 28.

### Operator browser harness
- `hosts/operator/mix.exs` gains `phoenix_test_playwright` as a test-only dependency; its `assets_dir` points at `hosts/vanilla/assets`, and the Playwright install stays in that directory. The operator host gains no Node toolchain of its own.
- `bin/verify_e2e` runs the vanilla leg and then the operator leg in the existing `e2e` job; no new job, workflow or CI script is added and `ci.yml` stays under its 250-line cap.
- The operator leg proves the catalog and the operator board with computed geometry (row 32 px, top bar 44 px, rail 156 px, text 13 px), `document.fonts.ready`, and zero console or page errors.
- Phase 29 records no visual baseline and auto-accepts nothing; a screenshot is not an assertion here.
- Measured `e2e` duration is recorded after the first hosted exact-head run and compared with the previous run per the CI performance rule.

### Decided autonomously
- [Foundations] Q: "Where does the content come from?" → Selected: "The merged `catalog.canon` plus its provenance" — the canon already hangs off the catalog; one function.
- [Foundations] Q: "How is canon prose rendered?" → Selected: "Escaped paragraphs split on blank lines" — one helper; the vendored subset can replace it later.
- [Foundations] Q: "Where do the known source differences live?" → Selected: "A host-owned canon `rule` entry" — one data file.
- [Foundations] Q: "Where does the sidebar link sit?" → Selected: "Beside Overview and Journeys" — one link and one clause.
- [CSS] Q: "Generate or hand-author the role declarations?" → Selected: "Keep hand-authored `app.css`, validate it" — generation is additive behind the same test.
- [CSS] Q: "Where does the value check run?" → Selected: "The operator host suite over the rendered board and parsed `app.css`" — test-only.
- [CSS] Q: "What does the source lint scan?" → Selected: "`hosts/operator/storybook/*.ex` only" — CSS is the declaration layer.
- [Checks] Q: "Where do the cheap checks run?" → Selected: "Pure canon checks in root `mix ci`; rendered checks in the operator host suite" — test placement.
- [Checks] Q: "What defines retired wording?" → Selected: "Glossary rejected terms plus the voice `thisNotThat` rejected side" — data-driven.
- [Harness] Q: "Where does Playwright live?" → Selected: "`phoenix_test_playwright` test-only in `hosts/operator`, `assets_dir` at `hosts/vanilla/assets`" — one dep line and one config key.
- [Harness] Q: "How does the e2e lane run both hosts?" → Selected: "Extend `bin/verify_e2e` sequentially" — one script, no new job.
- [Harness] Q: "Visual baselines?" → Selected: "None in Phase 29; geometry and zero-error assertions only" — additive later.

### Claude's Discretion
- Canon-less Books: hide the Foundations link, and fall back to the overview for a direct `?view=foundations` URL.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.BookLive` already routes `?view=overview` and `?view=journeys` through `assign_book_selection/4`, `assign_book_view/4` and `canonical_book_view_uri?/3`; Foundations is a third clause.
- `Fablebook.Catalog` carries `canon: Canon.t() | nil`, the merged entries, scheme, contrast pairs, tokens and provenance.
- `Fablebook.Canon.{Entry,Tokens,Scheme,Contrast,Provenance}` expose kinds, token values, roles, declared contrast pairs and the pinned commit.
- `bin/verify_canon` already has `--check-canon`, `--check-source` and `--self-test`, and Phase 28 wired `--check-canon` into lint and `bin/pre_push`.
- `hosts/operator/priv/static/assets/app.css` holds the `--lx-*` role declarations with raw literals; `OperatorHost.Components.DispatchBoard` uses only `var(--lx-*)`.
- `hosts/vanilla` has the working `PhoenixTest.Playwright` browser suite, `assets/node_modules` and the `playwright` install path used by `bin/verify_e2e`.
- `Fablebook.CatalogComponents.overview/1` is the pattern for a catalog-rendered canon section.

### Established Patterns
- Catalog views are canonicalized by a query check; non-canonical URLs redirect.
- Contract tests under `test/contract/**` and `test/planning/**` are never edited in the implementation PR (ADR 0021).
- No inline styles anywhere; generated classes or SVG carry visual values.
- Recorded outputs change with a `Recorded-Output-Change:` trailer.
- Anything unrun is `not-run`, never `pass`.

### Integration Points
- `lib/fablebook/book_live.ex`, `lib/fablebook/catalog_components.ex`, possibly a new `Fablebook.CatalogComponents` submodule for Foundations.
- `hosts/operator/storybook/*.ex`, `hosts/operator/priv/static/assets/app.css`, `hosts/operator/mix.exs`, `hosts/operator/config/test.exs`.
- `hosts/operator/design/product/rules/` for the known-differences entry.
- `hosts/operator/test/`, `test/contract/`, `test/planning/`, `bin/verify_canon`, `bin/verify_e2e`, `.github/workflows/ci.yml`.

</code_context>

<specifics>
## Specific Ideas

- The eight declared contrast pairs are the canon's; Foundations shows them as pairs with their values, not as a recomputed ratio.
- Foundations shows the pinned source commit `6189eb2f013496644ece948f287d69a6695c1156` (tag `v1.0`) and keeps the name-not-cleared notice.
- The UI catalog is the product name; never "workbench".
- The known source differences table is the Phase 27 UI-SPEC table, moved into canon data.

</specifics>

<deferred>
## Deferred Ideas

- Driver screens: Phase 30. Journey as a first-class entry, browser proof of the Journey and the owner review: Phase 31.
- Generated role CSS, a full Markdown renderer in the catalog, CANON-05/06 full lints, Themes, Directions, `mix fablebook.tokens`, Placement and static render stay directional.

</deferred>
