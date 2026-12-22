---
phase: 29-foundations-cheap-checks-and-operator-browser-harness
plan: 01
subsystem: ui
tags: [foundations, canon, tokens, glossary, personas, jobs, contrast, provenance, liveview, svg]

# Dependency graph
requires:
  - phase: 27-logistify-design-canon
    provides: Catalog.canon, Canon.{Entry,Tokens,Scheme,Contrast,Provenance}, the host design canon
  - phase: 28-canon-citations-and-driver-canon
    provides: citation coverage, Story Sections, the driver persona/job and the ten-case board
provides:
  - Fablebook.CatalogComponents.Foundations.foundations/1 rendering the seven canon sections from catalog.canon
  - the ?view=foundations route, sidebar link, page title and canon-less overview fallback
  - term avoid lists, job titles and the 24-row known-source-differences rule in the operator canon
  - the .book-view-link and .foundations-* chrome CSS with no Signal hex
affects: [29-02, 29-03, foundations-checks, operator-browser-harness]

actuals:
  tokens: 18642
  tasks: 4
  commits: 5

tech-stack:
  added: []
  patterns:
    - SVG presentation attributes carry canon color and type values; no inline style
    - escaped paragraphs split on blank lines, never a Markdown renderer
    - deterministic per-kind ordering in a presentational component
    - canon-less view falls back through a pending-patch assign cleared in resolve_params

key-files:
  created:
    - lib/fablebook/catalog_components/foundations.ex
    - hosts/operator/design/product/rules/known-source-differences.md
  modified:
    - lib/fablebook/book_live.ex
    - assets/css/fablebook.css
    - priv/static/fablebook.css
    - hosts/operator/design/provenance.json
    - hosts/operator/design/brand/glossary/*.md
    - hosts/operator/design/product/jobs/job-{dispatcher,driver}.md
    - hosts/operator/test/canon_test.exs
    - hosts/operator/test/catalog_ui_test.exs

key-decisions:
  - "Foundations is a book-level ?view=foundations view beside overview and journeys, reading only catalog.canon."
  - "A canon-less Book hides the link and a direct foundations URL renders the overview and normalizes to ?view=overview with a replace patch."
  - "Token swatches, specimens and contrast samples use SVG presentation attributes; canon prose is escaped paragraphs."
  - "The known-source-differences list is a host-owned rule entry; provenance entries total 30 while the merged canon has 29 entries."
  - "Status badges use 4px 8px padding, the chrome xs token, instead of the UI-SPEC 2px 8px that the spacing gate rejects."

patterns-established:
  - "Presentational catalog section: attrs catalog/canon/info/scenario_path, all data derived from catalog.canon"
  - "Empty sections render their documented sentence; headings are never hidden"
  - "Rows sort deterministically: colors by path, terms/personas/jobs by id, contrast by fixed order, differences by number"

requirements-completed: [LOGCANON-03]

coverage:
  - id: D1
    description: "The ?view=foundations route renders the Tokens section (34 swatches, 6 specimens, 7 role rows) from catalog.canon with the sidebar link and page title."
    requirement: LOGCANON-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#the route renders the Tokens section from the catalog canon"
        status: pass
      - kind: unit
        ref: "test/contract/style_attr_test.exs#lib/ and Fablebook-authored JS carry no inline style"
        status: pass
    human_judgment: false
  - id: D2
    description: "Glossary, personas, jobs, contrast pairs, provenance and known source differences render with deterministic order, the proposal note and documented empty sentences."
    requirement: LOGCANON-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#all seven sections render in the locked order with their content"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#each section renders its documented empty sentence when its kind is absent"
        status: pass
    human_judgment: false
  - id: D3
    description: "The operator canon carries term avoid lists, job titles and the 24-row known-source-differences rule, and provenance lists the new file."
    requirement: LOGCANON-03
    verification:
      - kind: unit
        ref: "hosts/operator/test/canon_test.exs#the known source differences rule parses with 24 rows"
        status: pass
      - kind: unit
        ref: "bin/verify_canon --check-canon"
        status: pass
    human_judgment: false
  - id: D4
    description: "A canon-less Book hides the Foundations link and a direct foundations URL renders the overview and normalizes to ?view=overview with a replace patch."
    requirement: LOGCANON-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#a direct foundations URL renders the overview and normalizes with a replace patch"
        status: pass
    human_judgment: false

duration: 6h 58m
completed: 2026-12-22
status: complete
---

# Phase 29 Plan 01: Foundations view Summary

The UI catalog now renders the resolved Logistify canon at `?view=foundations` — token swatches, type specimens, role values, glossary, persona and job cards linking to citing Scenarios, the eight contrast pairs, provenance and 24 known source differences — from `catalog.canon` alone, with SVG values, escaped prose and no inline styles.

## Performance

- **Duration:** 6h 58m (wall clock)
- **Started:** 2026-12-21T19:01:02Z
- **Completed:** 2026-12-22T01:58:47Z
- **Tasks:** 4
- **Files modified:** 22

## Accomplishments

- Added the library-owned `Fablebook.CatalogComponents.Foundations.foundations/1` presentational component and the `?view=foundations` route with its sidebar link, breadcrumb and page title.
- Rendered the full canon: 34 color swatches under the Light/Dark/Secondary/Signal/Status labels with the Signal note, 6 type specimens, 7 role rows, 12 glossary rows with avoid lists and status badges, 2 persona and 2 job cards with citing-Scenario links, 8 contrast pairs in the fixed display order, provenance with 30 entries and the name-not-cleared notice, and the 24-row known-source-differences table.
- Added the canon data the view needs: `avoid:` lists on every term, `avoid_exceptions: [load]` on shipment, `title:` on both jobs, and the `known-source-differences` rule with its provenance entry.
- Implemented the canon-less fallback: the link is hidden and a direct URL renders the Overview and normalizes to `?view=overview` with `push_patch(replace: true)`.
- Added `.book-view-link` and `.foundations-*` chrome CSS that passes the font-size/weight and 4-multiple spacing gates and carries no Signal hex; regenerated the shipped stylesheet byte-for-byte.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end Foundations route and Tokens section** - `e2a3276` (feat)
2. **Task 2: Host canon data additions and provenance** - `0ab90f3` (feat)
3. **Task 3: Remaining Foundations sections, order, proposal note and empty states** - `58131f8` (feat)
4. **Task 4: Canon-less fallback and URL normalization** - `7d5e057` (feat)
5. **Credo cleanup** - `256af42` (refactor)

**Plan metadata:** final docs commit (this SUMMARY, STATE.md, ROADMAP.md)

## Files Created/Modified

- `lib/fablebook/catalog_components/foundations.ex` - the seven-section presentational component and its helpers.
- `lib/fablebook/book_live.ex` - foundations view clause, `foundations_path/1`, page title, sidebar link, guarded overview collections, render branch and the pending-patch fallback.
- `assets/css/fablebook.css` and `priv/static/fablebook.css` - `.book-view-list`, `.book-view-link` and `.foundations-*` rules.
- `hosts/operator/design/brand/glossary/*.md` - `avoid:` lists (shipment also `avoid_exceptions: [load]`) and plain shipment prose.
- `hosts/operator/design/product/jobs/job-{dispatcher,driver}.md` - job `title:`.
- `hosts/operator/design/product/rules/known-source-differences.md` - the 24-row rule entry.
- `hosts/operator/design/provenance.json` - the new rule file, entries now 30.
- `hosts/operator/test/canon_test.exs` - canon data assertions.
- `hosts/operator/test/catalog_ui_test.exs` - Foundations structural, order, count, link, badge, empty and fallback tests.

## Decisions Made

- Foundations reads only `catalog.canon`; the component never re-reads the design directory or `.cache/`.
- The proposal note keys off any rendered term/persona/job/rule status of `proposal` or `assumed`.
- The canon-less fallback sets a `book_view_pending_patch` assign that `resolve_params/3` clears before `push_patch`, so the patched request cannot patch again.

## Deviations from Plan

### Planned adjustments (recorded in the plan)

1. **Status badge padding** - Used `padding: 4px 8px` (the UI-SPEC `xs` token) instead of the geometry table's `2px 8px`, which the chrome 4-multiple spacing gate rejects.
2. **Provenance count** - The new `known-source-differences.md` makes provenance `entries` 30 against 29 merged canon entries; the renderer prints `length(provenance["entries"])` and the test pins 30, correcting the UI-SPEC's "29 canon entries" note.

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Credo strict flagged deep nesting**
- **Found during:** pre-push verification after Task 4
- **Issue:** `citations_by/2` nested a function inside a function inside an `if`, tripping Credo's refactoring check.
- **Fix:** Built the `{id, scenario}` pairs in a comprehension, then grouped them in a single `Enum.reduce`.
- **Files modified:** `lib/fablebook/catalog_components/foundations.ex`
- **Verification:** `mix credo --strict` found no issues; `catalog_ui_test.exs` still passes.
- **Committed in:** `256af42`

---

**Total deviations:** 2 planned adjustments, 1 auto-fixed (Rule 3)
**Impact on plan:** No scope change; the badge and provenance adjustments were pre-approved in the plan, and the Credo fix is a local style cleanup.

## Issues Encountered

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The Foundations surface is ready for the cheap canon checks (Plan 02/03) and the operator browser leg: every section renders from `catalog.canon` with stable hooks (`foundations-*` classes, `data-kind`, `foundations-*-row`).
- No visual baseline was recorded; the browser leg remains the hosted `e2e` receipt in a later plan.

---
*Phase: 29-foundations-cheap-checks-and-operator-browser-harness*
*Completed: 2026-12-22*
