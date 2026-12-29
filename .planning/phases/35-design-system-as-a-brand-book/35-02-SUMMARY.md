---
phase: 35-design-system-as-a-brand-book
plan: 02
subsystem: ui
tags: [design-system, look-book, canvas, book-option, liveview, browser-proof]

requires:
  - phase: 35-design-system-as-a-brand-book
    provides: the green local baseline from 35-01
provides:
  - the public Book option look_book
  - a Look book section on the Design system page, one Canvas frame per declared Scenario
  - five operator plates with unit, route and browser proof
affects: [35-03, 35-04, 35-05]

actuals:
  tokens: 115689
  basis: touched
  tasks: 3
  commits: 3

plan_head_before: 25f7895cf949addd9e967464fee870fcc70c454c
plan_head_after: 00850958c92f806f73d57775126295c33d13042d
commits: 3

tech-stack:
  added: []
  patterns:
    - "A Design system section takes a URL function (plate_src) from BookLive instead of building routes itself"
    - "A Book option that names Scenarios by story id and scenario id is resolved at render, and misses are left out"

key-files:
  created:
    - lib/fablebook/catalog_components/foundations/look_book.ex
    - test/fablebook/catalog_look_book_test.exs
  modified:
    - lib/fablebook/catalog.ex
    - lib/fablebook/catalog_components/foundations.ex
    - lib/fablebook/book_live.ex
    - assets/css/fablebook.css
    - priv/static/fablebook.css
    - hosts/operator/storybook/catalog_artwork.ex
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/operator_browser_test.exs
    - README.md

key-decisions:
  - "Plate frames use the plain Canvas path with no fbt token, so a frame first scrolled into view late cannot hold an expired URL."
  - "A phone plate is one whose Story supports only the phone viewport; the look_book declaration carries no layout field."
  - "The frame heights stay at the UI-SPEC values (360px and 480px); the content they cut off is raised as OPEN-QUESTIONS Q51."

patterns-established: []

requirements-completed: [INT-20261228-05]

coverage:
  - id: D1
    description: "The look_book Book option is validated, defaults to an empty list and is carried unchanged"
    requirement: "INT-20261228-05"
    verification:
      - kind: unit
        ref: "mix test test/fablebook/catalog_look_book_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "The operator Design system page shows five real Scenario plates in order, each with a title and provenance"
    requirement: "INT-20261228-05"
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#the look book loads five real Scenarios and repaints them with Appearance"
        status: pass
    human_judgment: false
  - id: D3
    description: "A declaration that names a missing Scenario is left out, and a Book with no resolvable plate shows the empty sentence"
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "Plates follow Appearance, including frames that load after dark is chosen"
    verification:
      - kind: e2e
        ref: "bin/verify_e2e#a plate loaded after Appearance turns dark takes it on load"
        status: pass
    human_judgment: false
  - id: D5
    description: "README names look_book and its entry shape"
    verification:
      - kind: manual_procedural
        ref: "git diff 25f7895..0085095 -- README.md"
        status: pass
    human_judgment: true
    rationale: "No test reads the new paragraph; docs_drift_test only keeps the existing contract strings."
  - id: D6
    description: "The plates read well as a brand book page at desktop and narrow widths"
    verification: []
    human_judgment: true
    rationale: "Visual judgment. Three plates cut content at the bottom and the dispatch board is squeezed at 320px (OPEN-QUESTIONS Q51); the owner review in 35-05 decides."

duration: 25min
completed: 2026-12-29
status: complete
---

# Phase 35 Plan 02: Look Book Summary

**A Book can now declare `look_book:` entries, and the Design system page shows each one as a real Scenario running in the Canvas; the operator Book declares five, proved in a browser in both Appearances.**

## Performance

- **Duration:** 25 min
- **Started:** 2026-12-29T12:19:53Z
- **Completed:** 2026-12-29T12:45:25Z
- **Tasks:** 3
- **Files modified:** 11

## Accomplishments

- Added the Book option `look_book:`, a list of `{title, story_id, scenario_id, component_module}` entries. Any other shape fails the catalog build with `:invalid_attrs`, and no atom is built from input.
- Added the Look book section (`Fablebook.CatalogComponents.Foundations.LookBook`) before Contrast on the Design system page, with a caption per plate and an empty sentence when nothing resolves.
- Declared five operator plates: status chips and rows, primary and secondary actions, empty state, loading, and reason choices.
- Proved that all five frames load, that they turn dark with the Appearance picker, and that a frame loaded afterwards is dark too.
- Documented the option in README step 3.

## Task Commits

1. **Task 1: One plate end to end** - `3cc1f19` (feat)
2. **Task 2: All five plates, phone frames, partial and empty states, Appearance** - `1dbe9c7` (feat)
3. **Task 3: Pin the Book option contract and document it** - `0085095` (test)

The Task 1 tracer gate reran the route, contract and browser checks before Task 2 began; all passed.

## Lane Evidence

All runs are local, on 2026-12-29. None is hosted CI.

| Lane | Command | Result | Tested tree |
|------|---------|--------|-------------|
| Route and component tests | `MIX_ENV=test mix test test/catalog_ui_test.exs --warnings-as-errors` in `hosts/operator` | 34 passed | committed as `1dbe9c7` |
| Option contract and docs drift | `mix test test/fablebook/catalog_look_book_test.exs test/contract/docs_drift_test.exs --warnings-as-errors` | 12 passed | committed as `0085095` |
| Browser | `bin/verify_e2e` | vanilla 11 passed, operator 19 passed, exit 0 | committed as `1dbe9c7` |
| Pre-push checks | `bin/pre_push` | exit 0, canon 19/19 | `0085095` |
| Contract, planning and catalog root tests | `mix test test/contract test/planning test/fablebook/catalog*_test.exs --warnings-as-errors` | 684 passed (1 property, 683 tests), 16 excluded, 551.5 s, exit 0 | `0085095` |
| Operator host | `bin/verify_operator_host` in the `fablebook-35-reload` worktree | 69 passed, 145 passed, production verification passed, exit 0; worktree removed | `0085095` |
| Vanilla host | `bin/verify_vanilla_host` | 55 passed, 11 browser tests excluded, exit 0 | `0085095` |

**Not run:**

- Hosted CI: nothing was pushed.
- The full root suite.
- Floor lane (Elixir 1.18, OTP 27).
- Dialyzer and the ExDoc build.
- Owner visual review, which belongs to 35-05.

## Decisions Made

- Plate frames use `canvas_path/2` with no token.
- Phone framing follows the Story's declared viewports, so the public option stays at four fields.
- Frame heights were left at the contract values and the cut-off content was raised as Q51.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - CLAUDE.md] Recorded a conflict between the plate heights and intent**
- **Found during:** Task 2
- **Issue:** INT-20261223-11 says screens are not cut off at a hard bottom edge. At 1280px wide the contract heights hide 46px of the dispatch board, 38px of the hand-over screen and 36px of the loading board.
- **Fix:** Added OPEN-QUESTIONS Q51 with a recommendation (408px and 520px). The CSS follows the UI-SPEC unchanged.
- **Files modified:** .planning/intent/OPEN-QUESTIONS.md
- **Committed in:** the plan metadata commit

---

**Total deviations:** 1 (CLAUDE.md-driven record).
**Impact on plan:** No scope or gate change.

## Issues Encountered

- The route test first failed on a trailing space in the frame's `class` attribute. The test helper now trims it.
- The late-frame browser test needs a 320x480 viewport. Headless Chromium loads `loading="lazy"` frames within about 4000px, so all five load at once at 1280x720 and at 1280x480.
- At that width the Appearance picker is inside the collapsed Browse navigation, so the test opens Browse first.

## Observations for the 35-05 review

- At desktop sizes `loading="lazy"` defers nothing in headless Chromium: all five Canvas LiveViews load with the page. The plan's threat T-35-06 accepts this for a local dev tool.
- The late-frame test proves the behaviour, not which mechanism gives it. The Canvas document applies the stored theme itself, and the page also themes frames on `load`. With the stored value read disabled, the late frame stayed light.
- Plates 1, 2 and 4 cut content at the bottom (Q51). At 320px the dispatch board's column headers overlap.
- Phone frames sit centred at 390px while their captions stay left-aligned, as the UI-SPEC anatomy describes.
- A Book without `look_book:` still shows the Look book heading with `No Scenarios are available for the look book.`, as the UI-SPEC states. The vanilla Book is one.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- 35-03 finishes the section list in `foundation_sections/1`; `:lookbook` sits between `:tokens` and `:contrast`.
- Q51 is open for the visual review.

## Self-Check: PASSED

Commits `3cc1f19`, `1dbe9c7` and `0085095` are ancestors of `HEAD`, the created files exist, and `uat.classify-coverage` read all six coverage entries with no errors (D1 to D4 automated, D5 and D6 for a human).

---
*Phase: 35-design-system-as-a-brand-book*
*Completed: 2026-12-29*
