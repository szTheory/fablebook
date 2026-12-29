---
phase: 35-design-system-as-a-brand-book
plan: 04
subsystem: ui
tags: [design-system, spacing, corners, motion, reduced-motion, contrast, svg, canon, browser-proof]

requires:
  - phase: 35-design-system-as-a-brand-book
    provides: the Spacing, corners and motion and Contrast sections split out in 35-03
provides:
  - a canon-derived scale view (spacing bars, remaining space values, corner chips, motion demo values)
  - a CSS-only motion demo with a reduced-motion rest state
  - a compact contrast strip with a text mark per scheme
affects: [35-05]

actuals:
  tokens: 96006
  basis: touched
  tasks: 3
  commits: 4

plan_head_before: 60677b34ee07fbdb3178837f715d354f300c0d63
plan_head_after: ff5340be0bf42164e720c629facdfbfcb3ecbc68
commits: 4

tech-stack:
  added: []
  patterns:
    - "A canon value that CSS must repeat is pinned to the operator canon by a root test"

key-files:
  created:
    - lib/fablebook/catalog_components/foundations/scale.ex
    - test/fablebook/foundations_scale_test.exs
  modified:
    - lib/fablebook/catalog_components/foundations.ex
    - assets/css/fablebook.css
    - priv/static/fablebook.css
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/operator_browser_test.exs

key-decisions:
  - "Bar widths and corner radii are written as the canon's own values with units (4px), not bare numbers, so a rem value would not be read as pixels."
  - "Scale tokens are selected by path and declared type, so a token of another type under the same path is left out and cannot break the page."
  - "When the demo's two tokens are not both declared, the one that is declared joins the quiet line."
  - "The minimum is stated once per contrast row; the ratio and mark are stated per scheme."

patterns-established: []

requirements-completed: [INT-20261228-05]

coverage:
  - id: D1
    description: "Four spacing bars at their real width, the other seven space values as a caption, and three corner chips with the console mark"
    requirement: "INT-20261228-05"
    verification:
      - kind: unit
        ref: "mix test test/fablebook/foundations_scale_test.exs#the operator canon draws four bars and captions the other space values by number"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#the route renders the palette from the catalog canon"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#Design system presents color, type, spacing and contrast without source bookkeeping"
        status: pass
    human_judgment: false
  - id: D2
    description: "Each scale group renders only with tokens, and the empty sentence appears only when all are empty"
    requirement: "INT-20261228-05"
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#a scale group renders only when the canon declares its tokens"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#each section renders its documented empty sentence when its kind is absent"
        status: pass
    human_judgment: false
  - id: D3
    description: "The motion demo moves with the canon's 200 ms and enter easing, and rests under reduced motion with the caption saying so"
    requirement: "INT-20261228-05"
    verification:
      - kind: unit
        ref: "mix test test/fablebook/foundations_scale_test.exs#the stylesheet moves for the canon's duration with the canon's easing"
        status: pass
      - kind: unit
        ref: "mix test test/fablebook/foundations_scale_test.exs#there is no demo without both of its tokens, and the declared one stays listed"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#the motion demo plays when motion is allowed"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#the motion demo rests under reduced motion"
        status: pass
    human_judgment: false
  - id: D4
    description: "One contrast row per reported pair, with a ratio and a text mark per scheme; a failing or unstated pair keeps its row"
    requirement: "INT-20261228-05"
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#each contrast row states its ratio and a text mark for both schemes"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#a pair below its minimum or without a stated ratio keeps its row"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/catalog_ui_test.exs#a pair the canon does not report drops only its row"
        status: pass
      - kind: e2e
        ref: "bin/verify_e2e#Design system presents color, type, spacing and contrast without source bookkeeping"
        status: pass
    human_judgment: false
  - id: D5
    description: "The four spacing bars share one row at 320px"
    verification:
      - kind: e2e
        ref: "bin/verify_e2e#Foundations has no page overflow at 320 by 800"
        status: pass
    human_judgment: false
  - id: D6
    description: "The scale section and contrast strip read well as a brand book page in both Appearances and at 320, 768 and 1280px"
    verification: []
    human_judgment: true
    rationale: "Visual judgment. The executor looked at screenshots, which are not an accepted baseline. Open to the owner: the console chip reads Console, 4px, console, and the motion stage is full width around a small block."

duration: 18min
completed: 2026-12-29
status: complete
---

# Phase 35 Plan 04: Scale, Motion and Contrast Summary

**The Design system page now draws spacing as bars at their real width, corners as chips and the canon's entrance as a CSS-only movement that rests under reduced motion, and shows contrast as one compact row per pair with a ratio and a text mark for each scheme.**

## Performance

- **Duration:** about 18 min
- **Started:** 2026-12-29T13:09:29Z
- **Completed:** 2026-12-29T13:28:08Z
- **Tasks:** 3
- **Files modified:** 7

`actuals.tokens` is chars/4 over the diff, the required reading, the touched source files at the plan base (without the built CSS copy) and about 12,000 characters of verification output.

## Accomplishments

- Added `Foundations.Scale` with `view/1` and `scale/1`, replacing the role list, its helpers and its CSS.
- Added the motion demo. Its movement is declared only under `prefers-reduced-motion: no-preference`, so rest is the default. No JavaScript changed.
- Compacted contrast into a strip that reads Pass, Below minimum or Not stated, and draws only pairs the canon reports.

## Task Commits

1. **Task 1: Spacing bars and corner chips** - `b841c3a` (feat)
2. **Task 2: The motion demo and its reduced-motion state** - `fd9a82c` (feat)
3. **Task 3: Compact the contrast strip with explicit marks** - `94c367c` (feat)
4. **Fix: spacing bars wrapped** - `ff5340b` (fix)

## Known Limit: motion values for other Books

The page has no inline style, so the stylesheet carries the operator canon's `200ms` (10% of a 2000ms loop) and `cubic-bezier(0.2, 0.7, 0.3, 1)`. A Book that declares other values sees its own values in the caption while the demo still moves with these. A root test pins the stylesheet to the operator canon (T-35-11).

## Lane Evidence

All runs are local, on macOS, on 2026-12-29. None is hosted CI. The machine was running other projects' jobs, with a load average between 18 and 42.

| Check | Content | Result |
|-------|---------|--------|
| `bin/verify_e2e` | `ff5340b` | pass: vanilla 11, operator 22 (second run) |
| `bin/verify_operator_host` (temporary worktree, removed afterwards) | `ff5340b` | pass: 69 and 150 tests, then production verification (second attempt) |
| `bin/pre_push` (format, warnings as errors, credo strict, xref, canon, changed tests) | `ff5340b` | pass |
| Scale root test with the asset and style contract tests | `ff5340b` | pass: 16 |

Runs that did not pass, and why:

- `bin/verify_e2e` on the Task 3 content: vanilla 10 of 11. The CSP positive control timed out waiting 10s, after the browser had logged that it blocked the script. The vanilla host has no Design system page. The operator proofs did not run. The rerun passed with no change.
- `bin/verify_e2e` on the fix content: operator 17 of 22. All five failures were 10s page-load timeouts at load average 42, on the board, Journey and Design system routes. The rerun passed with no change.
- `bin/verify_operator_host`: the first attempt stopped before any test because the new worktree had no fetched dependencies. It passed after `mix deps.get --check-locked` in the worktree.

**Not run:** hosted CI (nothing was pushed), the floor lane (Elixir 1.18 / OTP 27), Dialyzer, the whole root suite, the docs build and release checks.

## Decisions Made

See `key-decisions` above.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The four spacing bars wrapped at every width**
- **Found during:** Task 3, in screenshots of the finished sections
- **Issue:** Each bar's `width="100%"` SVG stretched its column to 300px, giving three bars per row at 1280px and one per row at 768px and 320px. The Task 1 checks measured the bars' widths, not their layout.
- **Fix:** Each bar column is a fixed 72px. A browser check at 320px requires one row; it failed with four rows before the change.
- **Files modified:** `assets/css/fablebook.css`, `priv/static/fablebook.css`, `hosts/operator/test/operator_browser_test.exs`
- **Committed in:** `ff5340b`

---

**Total deviations:** 1 auto-fixed (Rule 1).
**Impact on plan:** The plan's scope is unchanged. One host test for per-group rendering was added beyond the plan's list, to hold its must-have.

## Issues Encountered

- The owner preview on port 4055 still serves the page from before 35-02, because it does not reload the library's code. It was not restarted.
- The two existing `hosts/operator` test files touched here were already unformatted at the plan base in places. They were not reformatted.

## Known Stubs

None.

## User Setup Required

None.

## Next Phase Readiness

35-05 can run the visual review on all five sections. The preview on 4055 has to serve this checkout's current code first.

---
*Phase: 35-design-system-as-a-brand-book*
*Completed: 2026-12-29*

## Self-Check: PASSED

The four commits are ancestors of HEAD, both created files exist, every test name cited in the coverage block exists, and `uat.classify-coverage` reports no errors (five deliverables covered by checks, D6 left to human judgment).
