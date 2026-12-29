---
phase: 35-design-system-as-a-brand-book
plan: 05
subsystem: ui
tags: [design-system, responsive, keyboard-focus, canvas, browser-proof, owner-review, gates]

requires:
  - phase: 35-design-system-as-a-brand-book
    provides: the palette, type, scale, look book and contrast sections from 35-02 to 35-04
provides:
  - browser proofs at 320, 768 and 1280px with all five plates loaded
  - keyboard focus inside a Canvas scrolls the page to it
  - the owner review record 35-UAT.md and a review preview on port 4060
affects: [phase-35 verification, journey-page, book-view-canvas]

actuals:
  tokens: 52184
  basis: touched
  tasks: 3
  commits: 3

plan_head_before: 62f9433c8e556e6bbcc372e7583d35724cb2a9bb
plan_head_after: 4d51cfd34b2651d3133cbdf37d29e60e7c815773
commits: 3

tech-stack:
  added: []
  patterns:
    - "The Canvas document is fixed, so keyboard focus inside it is revealed by scrolling the frame from the Canvas hook"

key-files:
  created:
    - .planning/phases/35-design-system-as-a-brand-book/35-UAT.md
  modified:
    - hosts/operator/test/operator_browser_test.exs
    - assets/js/fablebook.js
    - priv/static/fablebook.js
    - .planning/phases/35-design-system-as-a-brand-book/deferred-items.md

key-decisions:
  - "The Canvas hook scrolls its frame into view only for :focus-visible focus, so a mouse click never moves the page."
  - "Plate frames with no tabbable control keep their unseen Tab stop: no parent CSS selector matches it, and drawing a ring in the Canvas is a design choice left to the owner."
  - "The loading board's missing skeleton cell class is deferred, because Phase 35 keeps the operator board unchanged."
  - "No assets/css change: the visual pass found no layout defect within the UI-SPEC geometry."

patterns-established: []

requirements-completed: [INT-20261228-05]

coverage:
  - id: D1
    description: "At 320, 768 and 1280px the Design system page has no horizontal scroll with all five plates loaded, no console or page error, and no phx- binding or inline style"
    requirement: "INT-20261228-05"
    verification:
      - kind: e2e
        ref: "bin/verify_e2e#Foundations has no page overflow at 320 by 800, 768 by 1024 and 1280 by 720"
        status: pass
      - kind: unit
        ref: "mix test test/contract/style_attr_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Tabbing to a control inside a look book plate below the fold scrolls the page to it"
    requirement: "INT-20261228-05"
    verification:
      - kind: e2e
        ref: "hosts/operator/test/operator_browser_test.exs#keyboard focus inside a look book plate scrolls it into view"
        status: pass
    human_judgment: false
  - id: D3
    description: "The review record names each verification hook with its command and commit, the pass answers, the preview and the not-run ledger, with no home path"
    requirement: "INT-20261228-05"
    verification:
      - kind: other
        ref: "grep gate and recorded preview curl from 35-05 Task 2"
        status: pass
    human_judgment: false
  - id: D4
    description: "Every local lane the plan names passes on commit 0ffe4ff"
    verification:
      - kind: integration
        ref: "bin/pre_push, mix ci, bin/verify_operator_host, bin/verify_vanilla_host, bin/verify_e2e, mix dialyzer"
        status: pass
    human_judgment: false
  - id: D5
    description: "PR 196 is green on its exact head, with the hosted e2e duration compared with the previous run"
    verification:
      - kind: other
        ref: "gh pr checks, recorded in the PR 196 body after the final push"
        status: unknown
    human_judgment: false
  - id: D6
    description: "The Design system view reads as a brand book in both Appearances and at a phone width"
    requirement: "INT-20261228-05"
    verification: []
    human_judgment: true
    rationale: "Visual and product judgment. The automated lanes cannot decide whether the design is good."

duration: 26min
completed: 2026-12-29
status: complete
---

# Phase 35 Plan 05: Width Proofs, Review Record and Gates Summary

**The browser lane now proves the Design system page at three widths with all five Scenarios loaded, keyboard focus inside a Canvas scrolls into view, every local gate passes, and the owner's visual review is prepared and still pending.**

## Performance

- **Started:** 2026-12-29T13:31:01Z
- **Completed:** 2026-12-29T13:57:00Z (local work; the hosted run follows the final push)
- **Tasks:** 3
- **Files modified:** 5

## Accomplishments

- The 320, 768 and 1280px overflow tests load all five plates before checking overflow and errors, and one assertion rejects any `phx-` or `style` attribute on the page.
- Found and fixed a keyboard defect: tabbing to a control inside a Canvas below the fold left the page where it was.
- Wrote `35-UAT.md` with each verification hook, the adversarial pass, the review preview and the not-run ledger.
- All local gates passed on `0ffe4ff`.

## Task Commits

1. **Task 1: page proofs and visual pass** - `9b735ed` (fix)
2. **Task 2: owner review record** - `0ffe4ff` (docs)
3. **Task 3: full gates and `act` decision** - `4d51cfd` (docs)

## Decisions Made

See `key-decisions`. The `act` decision and the jobs not reproduced locally are in `35-UAT.md`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Keyboard focus inside a Canvas did not scroll the page**
- **Found during:** Task 1, the keyboard check of the visual pass
- **Issue:** `.canvas-document` is `position: fixed` inside its frame, so Chromium does not scroll the parent page to a focused control. Tabbing into the dispatch board plate left the focus thousands of pixels off screen.
- **Fix:** The Canvas hook scrolls its frame into view on `:focus-visible` focus. A browser test was added first and failed without the fix.
- **Files modified:** `assets/js/fablebook.js`, `priv/static/fablebook.js`, `hosts/operator/test/operator_browser_test.exs`
- **Verification:** `bin/verify_e2e`, and a throwaway check that a mouse click does not move the page
- **Commit:** `9b735ed`

The hook is shared, so the Journey page and the Book view Canvas get the same behaviour. Nothing they render changes. In a window shorter than a Journey frame, Shift+Tab can leave a control a few pixels above the top edge (4px in a 420px window).

---

**Total deviations:** 1 auto-fixed (1 bug).
**Impact on plan:** It changed a shipped JavaScript file the plan did not list. `assets/css/fablebook.css`, which the plan did list, needed no change.

## Issues Encountered

- Two keyboard and host findings are recorded in `deferred-items.md` and not fixed: a plate with no tabbable control takes a Tab stop that cannot be seen, and the loading board draws an extra square per row below 900px.
- The machine was running other projects' jobs, with a load average up to 73 during Task 1. No gate timed out or needed a rerun.
- The review preview on port 4060 was restarted once, after the JavaScript fix. The preview on port 4055 was not touched.

## Known Stubs

None.

## User Setup Required

None.

## Next Phase Readiness

- **Not run:** the owner's visual review (`35-UAT.md` test 13), `act`, and the floor lane locally.
- The review preview serves `http://127.0.0.1:4060/admin/dev/fablebook/book/operator?view=foundations`.
- The hosted result for the final head is in the PR 196 body, so that no receipt-only commit restarts CI. The PR is not merged.
- Q50 (token captions under plates) is open.

---
*Phase: 35-design-system-as-a-brand-book*
*Completed: 2026-12-29*

## Self-Check: PASSED

Commits `9b735ed`, `0ffe4ff` and `4d51cfd` are ancestors of `HEAD`, the created files exist, and `uat.classify-coverage` read all six coverage entries with no errors (D1 to D4 automated, D5 not yet verified at writing time, D6 for a human).
