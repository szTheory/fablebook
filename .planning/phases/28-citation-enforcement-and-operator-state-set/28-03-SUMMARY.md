---
phase: 28-citation-enforcement-and-operator-state-set
plan: "03"
subsystem: canon
tags: [canon, sections, personas, jobs, provenance, duplicate-title, operator-grouping]
requires:
  - phase: 28-citation-enforcement-and-operator-state-set
    provides: Story section metadata and catalog coverage from Plans 01 and 02
provides:
  - "Product canon Operator console and Driver app Sections with dispatcher and driver personas and jobs"
  - "Section references on all four product personas and jobs"
  - "Duplicate Section title rejection within a layer and across the merged canon"
  - "Operator board and recovery Stories grouped under Operator console"
affects: [28-04, 28-05, 30]
tech-stack:
  added: []
  patterns:
    - "Strict frontmatter subset for authored canon entries"
    - "Section-title uniqueness checked alongside id uniqueness in Entry.validate_set/1"
    - "Merged-set validation after Layers.merge/2 in Canon.load/1"

actuals:
  tokens: 5478
  tasks: 3
  commits: 5
  plan_head_before: ce64a7f200e0adec11460196b4453fe2af2dd693
  plan_head_after: 3c9032b6b6d81e61fe2e055bb474da8e37c26930

key-files:
  created:
    - hosts/operator/design/product/sections/driver-app.md
    - hosts/operator/design/product/personas/persona-driver.md
    - hosts/operator/design/product/jobs/job-driver.md
  modified:
    - hosts/operator/design/product/personas/persona-dispatcher.md
    - hosts/operator/design/product/jobs/job-dispatcher.md
    - hosts/operator/design/provenance.json
    - hosts/operator/storybook/dispatch_board.ex
    - lib/fablebook/canon/entry.ex
    - lib/fablebook/canon.ex
    - hosts/operator/test/canon_test.exs
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/fixtures/manifest/index.json
    - test/fablebook/canon/entry_test.exs
    - test/fablebook/canon/catalog_integration_test.exs

key-decisions:
  - "Section titles are tracked in a second map in Entry.validate_set/1, leaving the duplicate-id message and behavior unchanged."
  - "Only kind section entries with a nonempty data title participate in title uniqueness; a rule or other entry with a title field is ignored."
  - "Canon.load/1 validates the merged brand and product entries after Layers.merge/2 so a cross-layer title collision fails :canon_invalid."
  - "The driver persona and job are declared before their Phase 30 Scenarios, so coverage reports them as orphan and uncovered without failing the build."
  - "The board Story keeps its component-declaration section Board; the Story section Operator console takes precedence for grouping."
  - "provenance.json lists the three new product files in the product group."

requirements-completed: [LOGCANON-02]

coverage:
  - id: D1
    description: "The product canon declares Operator console and Driver app Sections with nonempty titles"
    requirement: LOGCANON-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/canon_test.exs#the product canon declares the Operator console and Driver app Sections"
        status: pass
    human_judgment: false
  - id: D2
    description: "Dispatcher and driver personas and jobs reference their Sections with the source fields"
    requirement: LOGCANON-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/canon_test.exs#the product personas and jobs reference their Sections"
        status: pass
    human_judgment: false
  - id: D3
    description: "The shipper persona, job and portal are absent and no non-text asset is added"
    requirement: LOGCANON-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/canon_test.exs#the shipper persona, job and portal are absent from the canon"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/canon_test.exs#the font allowlist holds exactly the four files and leaves Schibsted in place"
        status: pass
    human_judgment: false
  - id: D4
    description: "The driver prerequisite is reported as orphan and uncovered and the build succeeds"
    requirement: LOGCANON-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/canon_test.exs#the driver prerequisite is reported as orphan and uncovered, not a build failure"
        status: pass
    human_judgment: false
  - id: D5
    description: "The board and recovery components group under the Operator console heading in the sidebar and overview"
    requirement: LOGCANON-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#the board and recovery components group under the Operator console Section"
        status: pass
    human_judgment: false
  - id: D6
    description: "Two Sections with the same title are rejected naming both files, while distinct titles and non-Section titles pass"
    requirement: LOGCANON-02
    verification:
      - kind: unit
        ref: "test/fablebook/canon/entry_test.exs#rejects two Sections with the same title naming both files"
        status: pass
      - kind: unit
        ref: "test/fablebook/canon/entry_test.exs#validate_set accepts distinct Section titles and ignores non-Section titles"
        status: pass
    human_judgment: false
  - id: D7
    description: "Canon.load/1 rejects a brand and product Section that share a title"
    requirement: LOGCANON-02
    verification:
      - kind: unit
        ref: "test/fablebook/canon/catalog_integration_test.exs#a brand and product Section with the same title fail :canon_invalid"
        status: pass
    human_judgment: false
  - id: D8
    description: "The recorded manifest matches the compiled catalog after the board Story section change"
    requirement: LOGCANON-02
    verification:
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check"
        status: pass
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs test/canon_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false

duration: 8min
completed: 2026-12-21
status: complete
---

# Phase 28 Plan 03: Product Sections, driver entries and duplicate-title rejection Summary

**The product canon now declares `Operator console` and `Driver app` with dispatcher and driver personas and jobs, the board and recovery Stories group under `Operator console`, and duplicate Section titles fail `:canon_invalid` within a layer and across the merged canon.**

## Performance

- **Duration:** 8 min
- **Started:** 2026-12-21T06:57:03Z
- **Completed:** 2026-12-21T07:04Z
- **Tasks:** 3
- **Commits:** 5
- **Files changed:** 14

## Accomplishments

- Added `driver-app` (`title: "Driver app"`), `persona-driver` (`who: "Drivers"`, `job: "job-driver"`, `section: "driver-app"`) and `job-driver` (`section: "driver-app"`) with the strict frontmatter subset, `status: proposal`, `owner: "Fablebook"` and `reviewed: "2026-12-21"`.
- Added `section: "operator-console"` to `persona-dispatcher` and `job-dispatcher`; all four product personas and jobs now reference their Section.
- Added the three new files to `provenance.json`; `bin/verify_canon --check-canon` still passes with 28 entries.
- Added `section: "Operator console"` to the board Story's `use Fablebook.Story` options; the component declaration keeps `section: "Board"` as the fallback, and the fixture control Stories stay ungrouped.
- The catalog coverage reports `orphan_personas == ["persona-driver"]` and `uncovered_jobs == ["job-driver"]`; the build succeeds, so the Phase 30 prerequisite is visible without failing the host.
- Extended `Entry.validate_set/1` to track Section titles in a second map: two Sections with the same nonempty `title` fail `:canon_invalid` naming both files, with a fix that says to rename or merge the Sections. Distinct titles pass and non-Section `title` fields do not participate.
- `Canon.load/1` validates the merged brand and product entries after `Layers.merge/2`, so a brand Section and a product Section sharing a title are rejected.
- Regenerated `manifest/index.json` for the shifted `dispatch_board` Scenario source line (130 to 131); `components.json` is byte-identical.

## Task Commits

Each task was committed atomically (TDD test then implementation):

1. **Task 1 RED** - `3b50394` (test): pin the product Sections, driver entries and operator grouping
2. **Task 1 GREEN** - `54ab033` (feat): declare the Driver app Section and group the board under Operator console
3. **Task 2 RED** - `97df430` (test): pin duplicate Section title rejection across layers
4. **Task 2 GREEN** - `9081eb5` (feat): reject duplicate Section titles across the merged canon
5. **Task 3 recorded output** - `3c9032b` (test): regenerate the manifest for the board Story section line

**Plan metadata:** committed after this SUMMARY (docs: complete plan)

## Files Created/Modified

- `hosts/operator/design/product/sections/driver-app.md` - New Driver app Section, canon data only in Phase 28
- `hosts/operator/design/product/personas/persona-driver.md` - Driver persona with `who`, `job` and `section`
- `hosts/operator/design/product/jobs/job-driver.md` - Driver job with the source job text and `section`
- `hosts/operator/design/product/personas/persona-dispatcher.md` - Added `section: "operator-console"`
- `hosts/operator/design/product/jobs/job-dispatcher.md` - Added `section: "operator-console"`
- `hosts/operator/design/provenance.json` - Listed the three new product entries
- `hosts/operator/storybook/dispatch_board.ex` - Added `section: "Operator console"` to the Story options
- `lib/fablebook/canon/entry.ex` - Section-title uniqueness in `validate_set/1` with `duplicate_title/2`
- `lib/fablebook/canon.ex` - Merged-set validation after `Layers.merge/2`
- `hosts/operator/test/canon_test.exs` - Section, persona/job, shipper-absence and coverage assertions
- `hosts/operator/test/catalog_ui_test.exs` - Sidebar and overview grouping assertions
- `hosts/operator/test/fixtures/manifest/index.json` - Regenerated source line
- `test/fablebook/canon/entry_test.exs` - Duplicate Section title and non-Section title tests
- `test/fablebook/canon/catalog_integration_test.exs` - Cross-layer title collision test

## Decisions Made

- **Separate title map.** `validate_set/1` keeps id uniqueness and title uniqueness independent, so the existing duplicate-id message and line-1 details are unchanged.
- **Nonempty Section title only.** Only `kind: section` entries with a nonempty binary `title` participate; this keeps other kinds' `title`-like fields out of the check.
- **Merged validation at the canon boundary.** `Canon.load/1` validates the merged entries so cross-layer collisions are caught even when each layer is individually valid.
- **Driver entries land before their Scenarios.** The coverage report shows the orphan persona and uncovered job rather than failing the build, matching the Phase 30 sequencing.
- **Declaration fallback preserved.** The board component declaration still carries `section: "Board"`; the Story section takes precedence for grouping, so components without a Story section keep their declaration group.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- None.

## Verification

| Check | Result |
|-------|--------|
| `cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs test/catalog_ui_test.exs --warnings-as-errors` | pass (27 tests) |
| `mix test test/fablebook/canon/entry_test.exs test/fablebook/canon/catalog_integration_test.exs --warnings-as-errors` | pass (40 tests) |
| `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check` | "Manifest is current" |
| `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs test/canon_test.exs --warnings-as-errors` | pass (32 tests) |
| `bin/verify_canon --check-canon` | pass (12/12 checks; 28 entries) |
| `mix test test/fablebook/canon test/fablebook/catalog_test.exs test/fablebook/catalog_coverage_test.exs test/fablebook/catalog_citations_test.exs --warnings-as-errors` | pass (163 tests, 1 property) |
| `cd hosts/operator && MIX_ENV=test mix test --warnings-as-errors` | pass (120 tests) |
| `mix format --check-formatted` | pass |

## Known Stubs

None.

## Threat Flags

None beyond the plan's threat model. Only source-derived Markdown entries were added; no shipper persona/job/portal, no non-text asset, no new network or auth surface. Section titles are compared as exact strings; no atoms are created from input.

## Next Phase Readiness

- Plan 28-04 can add the nine board Scenarios and the `:one` waiver; the board Story already carries `section: "Operator console"`.
- Plan 28-05 can extend `bin/verify_canon` with the provenance-entry and section-reference checks; the three new files are already listed in `provenance.json`.
- The driver persona and job are ready for the Phase 30 driver screens; they currently report as orphan and uncovered by design.

## Visual review note

The visual section heading is reviewed with the Phase 31 owner pass; this plan asserts the catalog grouping and the rendered heading string only.

---

*Phase: 28-citation-enforcement-and-operator-state-set*
*Completed: 2026-12-21*

## Self-Check: PASSED

- SUMMARY.md exists at the phase directory.
- All 5 plan commits are ancestors of HEAD.
- The three new canon files exist.
