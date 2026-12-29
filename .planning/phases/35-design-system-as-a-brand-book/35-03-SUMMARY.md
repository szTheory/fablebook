---
phase: 35-design-system-as-a-brand-book
plan: 03
subsystem: ui
tags: [design-system, palette, gamut, svg, canon, look-book, browser-proof]

requires:
  - phase: 35-design-system-as-a-brand-book
    provides: the Look book section and its five operator plates from 35-02
provides:
  - a canon-derived palette view (gamuts, supporting colors, statuses)
  - a proportional gamut band and legend per scheme, supporting fields and a status strip
  - separate Palette, Typography and scale sections in contract order
  - look book plate frames that show each operator screen whole at 1280px and 768px
affects: [35-04, 35-05]

actuals:
  tokens: 100038
  basis: touched
  tasks: 4
  commits: 5

plan_head_before: 7bad3eb0daac06cd2437ed5f2e806bea8028c900
plan_head_after: 060abc553ebe9cba7169a08d971e5ea5fa226766
commits: 5

tech-stack:
  added: []
  patterns:
    - "A section's data is derived by pure functions from the canon, and its component only draws it"
    - "Every canon color is an SVG presentation attribute on one element that carries data-token"

key-files:
  created:
    - lib/fablebook/catalog_components/foundations/format.ex
    - lib/fablebook/catalog_components/foundations/palette.ex
    - test/fablebook/foundations_palette_test.exs
  modified:
    - lib/fablebook/catalog_components/foundations.ex
    - lib/fablebook/book_live.ex
    - assets/css/fablebook.css
    - priv/static/fablebook.css
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/operator_browser_test.exs
    - .planning/intent/OPEN-QUESTIONS.md
    - .planning/phases/35-design-system-as-a-brand-book/35-UI-SPEC.md

key-decisions:
  - "A color's role is its own description without the share sentence; a description inherited from a group or file is never printed as a role."
  - "Plate frames are 408px (desktop) and 520px (phone). Q51 is resolved by precedence of INT-20261223-11, not by a new owner answer."
  - "A browser check fails when any look book plate hides part of its screen at 1280px."

patterns-established: []

requirements-completed: [INT-20261228-05]

coverage:
  - id: D1
    description: "The palette view is derived from the canon: shares, fallbacks, supporting colors and statuses"
    requirement: "INT-20261228-05"
    verification:
      - kind: unit
        ref: "mix test test/fablebook/foundations_palette_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "The Design system page draws a gamut band and legend per scheme, the supporting fields and eight status chips, with each of the 34 color tokens drawn once"
    requirement: "INT-20261228-05"
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#the route renders the palette from the catalog canon"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#an absent color family is omitted"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#Design system presents color, type, spacing and contrast without source bookkeeping"
        status: pass
    human_judgment: false
  - id: D3
    description: "The page reads Palette, Typography, Spacing, corners and motion, Look book, Contrast, then the brand notice"
    requirement: "INT-20261228-05"
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#Design system presents color, type, spacing and contrast without source bookkeeping"
        status: pass
    human_judgment: false
  - id: D4
    description: "The gamut band is full width, hides its percentages on narrow screens and keeps every share in the legend, with no horizontal page scroll"
    verification:
      - kind: e2e
        ref: "bin/verify_e2e#Foundations has no page overflow at 1280 by 720"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#Foundations has no page overflow at 320 by 800"
        status: pass
    human_judgment: false
  - id: D5
    description: "No look book plate cuts its screen off at 1280px"
    verification:
      - kind: e2e
        ref: "bin/verify_e2e#no look book plate cuts its screen off at 1280 by 720"
        status: pass
    human_judgment: false
  - id: D6
    description: "Q51 is recorded as resolved by precedence and the UI-SPEC geometry is annotated as superseded"
    verification:
      - kind: manual_procedural
        ref: "git show 060abc5 -- .planning"
        status: pass
    human_judgment: true
    rationale: "The owner has not answered Q51. The resolution rests on INT-20261223-11 outranking the UI-SPEC, and the owner may change it at the Phase 35 visual review."
  - id: D7
    description: "The palette and the taller plates read well as a brand book page at desktop and narrow widths"
    verification: []
    human_judgment: true
    rationale: "Visual judgment. At 320px the dispatch and loading boards still scroll and the board's column headers overlap; the owner review in 35-05 decides."

duration: 21min
completed: 2026-12-29
status: complete
---

# Phase 35 Plan 03: Palette and Section Order Summary

**The Design system page now leads with how much of a screen each color carries: a proportional band and legend per scheme, supporting fields and a status strip drawn from the canon, followed by Typography and the scale in their own sections, and look book plates that show their screens whole.**

## Performance

- **Duration:** about 21 min
- **Started:** 2026-12-29T12:47:22Z
- **Completed:** 2026-12-29T13:07:24Z
- **Tasks:** 4 (three from the plan and one added by the orchestrator)
- **Files modified:** 11

`actuals.tokens` is chars/4 over the diff, the required reading, the touched source files at the plan base (without the built CSS copy) and about 12,000 characters of verification output.

## Accomplishments

- Moved the value formatters to `Foundations.Format` and added `Foundations.Palette`, whose `view/1` derives gamuts, supporting colors and statuses from the canon.
- Replaced the swatch grid with two gamut bands and legends, four secondary fields, the Signal and Display accent fields and eight status chips. All 34 color tokens are drawn once.
- Split the page into Palette, Typography and scale sections, and headed the last section Contrast.
- Raised the plate frames to 408px and 520px. Before the change the new browser check failed with 46px, 38px and 36px hidden; after it, nothing is hidden at 1280px.

## Task Commits

1. **Task 1: Derive the palette view models from the canon** - `922938f` (test), `6ab829a` (feat)
2. **Task 2: Draw the gamut, the supporting fields and the status strip** - `39a5b5b` (feat)
3. **Task 3: Split the page into sections in contract order** - `701f946` (feat)
4. **Added task: plate frames clip screens (Q51)** - `060abc5` (fix)

## TDD Evidence

Task 1 RED (`922938f`): 14 of 14 tests failed against a stub module, and `check tdd-red-evidence` returned `RED_EVIDENCE_OK` for "the operator canon declares both schemes' shares in core order". The failure was the planned assertion (no gamuts), not a load or fixture error. GREEN (`6ab829a`): 14 passed. No refactor commit.

## Lane Evidence

All runs are local, on macOS, on 2026-12-29. None is hosted CI.

| Check | Head | Result |
|-------|------|--------|
| `bin/verify_e2e` | `060abc5` | pass: vanilla 11, operator 20 |
| `bin/verify_operator_host` (temporary worktree, removed afterwards) | `060abc5` | pass: 69 and 146 tests, then production verification |
| `bin/pre_push` (format, warnings as errors, credo strict, xref, canon, changed tests) | `060abc5` | pass |
| Contract, asset, look book and palette root tests (8 files) | `060abc5` | pass: 52, 4 excluded |
| `test/planning` with the asset and style contract tests | before `060abc5`, same content | pass: 72 |

**Not run:** hosted CI (nothing was pushed), the floor lane (Elixir 1.18 / OTP 27), Dialyzer, the whole root suite, the docs build and release checks.

## Decisions Made

- A description a color inherits from its group or file is not printed as that color's role.
- Plate heights follow Q51's recommendation. No `intent/sources/` entry was written, because the owner said nothing new; the OPEN-QUESTIONS row says the resolution is by precedence.
- The no-clipping check looks at every scrolling or clipping element inside each plate, so it covers any plate a Book adds, not only the three that were cut.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing Critical] Guard against inherited descriptions**
- **Found during:** Task 1
- **Issue:** The token reader copies a group or file description onto tokens that have none, so the legend could have shown it as a color's role.
- **Fix:** `own_description/1` keeps a description only when the token itself declares one.
- **Files modified:** `lib/fablebook/catalog_components/foundations/palette.ex`
- **Verification:** "an inherited description is never printed as a role"
- **Committed in:** `6ab829a`

### Added by the orchestrator

**2. Q51, plate frames clip screens**
- Heights, a browser check, the UI-SPEC annotation and the OPEN-QUESTIONS record, committed separately in `060abc5`.

---

**Total deviations:** 1 auto-fixed (Rule 2), 1 added task.
**Impact on plan:** The plan's own scope is unchanged.

## Issues Encountered

- At 320px the plates still scroll inside their frames: dispatch board 68px (was 116px), loading board 23px (was 71px), and 4px in each phone plate. Narrow widths stay as the UI-SPEC states. The dispatch board's column headers also overlap there.
- The fit at 1280px has 2px to spare on the dispatch board and the hand-over, measured on macOS. A font metric difference on the Linux runner would show up in the new check.
- The owner preview on port 4055 does not reload the library's code, so it still serves the page from before 35-02. It was not restarted.

## Known Stubs

None. The scale section still draws the earlier role list, which 35-04 redraws as planned.

## User Setup Required

None.

## Next Phase Readiness

35-04 can draw the scale and motion demo inside `section :scale` and compact the Contrast section.

## Self-Check: PASSED

The three created files exist, the five commits are ancestors of HEAD, and the coverage block classifies with no errors (5 automated, 2 for a human).

---
*Phase: 35-design-system-as-a-brand-book*
*Completed: 2026-12-29*
