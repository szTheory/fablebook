---
phase: 28-citation-enforcement-and-operator-state-set
plan: "04"
subsystem: operator-host
tags: [operator-board, state-set, css, coverage, pairwise-hash, manifest]

requires:
  - phase: 28-citation-enforcement-and-operator-state-set
    provides: Story state_classes and Scenario waiver (Plan 01), catalog coverage (Plan 02), product canon Sections and operator grouping (Plan 03)
provides:
  - One public board/1 template with a state branch and nine new board_* Scenarios
  - The UI-SPEC state, skeleton, note, long-note and pager CSS using only --lx-* roles
  - A pairwise identity-stripped render hash proving no two operator Scenarios render alike
  - The operator coverage test (gaps == [], :one waived, dispatcher citations, order-independent)
  - Regenerated manifest fixtures and the fourteen-ID production pin
affects: [28-05, 29, 30, 31]

actuals:
  tokens: 14369
  tasks: 3
  commits: 6
  plan_head_before: 953ab1c4f34d55e20f985cae5f8bbe72a177e656
  plan_head_after: 02c27e58384537aa92f4bfb6373a828f4af94a1b

tech-stack:
  added: []
  patterns:
    - "One function-component template that branches on a state attr; the happy markup stays byte-for-byte unchanged"
    - "Per-state optional attrs (message, skeleton_rows, pager, bulk, note) drive message, skeleton, pager and bar rows"
    - "Private row helpers shared by the happy and state Scenarios"
    - "Identity-stripped SHA-256 render hash for pairwise distinctness"
    - "TDD per task: test commit then implementation commit"

key-files:
  created: []
  modified:
    - hosts/operator/storybook/dispatch_board.ex
    - hosts/operator/priv/static/assets/app.css
    - hosts/operator/test/dispatch_board_test.exs
    - hosts/operator/test/fixtures/manifest/index.json
    - hosts/operator/test/fixtures/manifest/components.json
    - bin/verify_operator_host_prod

key-decisions:
  - "The happy state keeps its literal bulk bar; every other state renders the bulk or result bar from the bulk attr."
  - "Message and note rows are single-track lx-row variants so one gridcell with aria-colspan=7 spans the row without a nested grid."
  - "Pager and state actions are inert type=button controls with tabindex=-1 and aria-disabled=true; only the bulk buttons stay focusable."
  - "The :one state class is a Story-scoped reasoned waiver; no one-row screen is invented."
  - "The dashed disabled border uses the border shorthand, not border-style, to clear the contract's inline-style keyword scan."
  - "The :failed note lead is bold Ink and its two actions are Steel; no new color role is introduced."

patterns-established:
  - "State CSS uses only var(--lx-*) roles; the contract source scan passes over every new state fragment"
  - "Recorded outputs land in their own commit with a Recorded-Output-Change: trailer"

requirements-completed: [SHOWCASE-02, SHOWCASE-03]

coverage:
  - id: D1
    description: "Ten board Scenarios render from one template with the exact source copy, data, order and scheme (one light, nine dark)"
    requirement: SHOWCASE-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the empty board renders the dark empty state from its Scenario"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the loading board renders five hidden skeleton rows and an aria-busy grid"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the error board renders an alert block with the exact copy"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the long board renders one row and four language-tagged notes in source order"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the many board renders four rows and the pager with Previous disabled"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the boundary board renders the last-page pager and the selection cap"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the failed board renders the selected row and the in-place recovery note"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the bulk-selected board renders two selected rows and the bulk bar"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the bulk-done board renders the assigned row, the result bar and no buttons"
        status: pass
    human_judgment: false
  - id: D2
    description: "The accessibility contract holds per state: aria-busy, role=alert, lang tags, inert actions and no live role on empty"
    requirement: SHOWCASE-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the empty board carries no live role, no bulk bar and an inert action"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the single-row states render only unselected rows"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#every state carries the notice footer once and no inline style, binding or signal"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#the state CSS matches the approved geometry and uses only existing roles"
        status: pass
    human_judgment: false
  - id: D3
    description: "No two operator Scenarios render identically under an identity-stripped hash; the adjacent bulk states differ"
    requirement: SHOWCASE-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#no two operator Scenarios render identically under an identity-stripped hash"
        status: pass
    human_judgment: false
  - id: D4
    description: "The operator section reports gaps == [], :one waived, dispatcher citations on every Scenario, and order-independent coverage"
    requirement: SHOWCASE-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#operator coverage reports no gaps, the one waiver and the dispatcher citations"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/dispatch_board_test.exs#operator coverage is equal under reversed Story and Scenario order"
        status: pass
    human_judgment: false
  - id: D5
    description: "The manifest fixtures and the exact compiled ID pin match the compiled catalog"
    requirement: SHOWCASE-03
    verification:
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check"
        status: pass
      - kind: integration
        ref: "bin/verify_operator_host"
        status: pass
    human_judgment: false

duration: 16min
completed: 2026-12-21
status: complete
---

# Phase 28 Plan 04: Operator board state set, pairwise hash and coverage Summary

**The dispatch board now renders all ten source console cases from one `board/1` template: nine new dark Scenarios with the pinned copy, data, order and scheme, the UI-SPEC state CSS, a pairwise identity-stripped hash proving distinctness, an operator coverage report with `gaps == []`, and regenerated manifest fixtures plus the fourteen-ID pin.**

## Performance

- **Duration:** 16 min
- **Started:** 2026-12-21T13:16:45Z
- **Completed:** 2026-12-21T13:33:09Z
- **Tasks:** 3
- **Commits:** 6
- **Files changed:** 6

## Accomplishments

- Added the explicit `state` attr (default `:happy`) plus `message`, `skeleton_rows`, `pager`, `bulk` and `note` to `OperatorHost.Components.DispatchBoard.board/1`; the happy markup stays byte-for-byte the same apart from `data-state="happy"`.
- Added the nine `board_*` Scenarios in declaration order (happy, empty, loading, error, long, many, boundary, failed, bulk_selected, bulk_done), each citing `persona-dispatcher`/`job-dispatcher`, the source `/cases/N` first pointer and the UI-SPEC copy pointers.
- Rendered the empty and error message blocks (title, body, inert action; `role="alert"` on error only), the five `aria-hidden` skeleton rows with `aria-busy="true"`, the failed and long note rows, the pager, and the bulk or result bar from the state attrs.
- Added the state CSS with `--lx-*` roles only: state block 16px/8px, state action 4px 12px with a 1px Control Edge border, skeleton row 32px with a 10px bar, note row 36px minimum with `minmax(0,1fr) auto` and an 8px gap, long-note list 4px gap at 88%, pager 8px gap with a 4px top margin, and pager buttons 4px 12px with a 1px border.
- Declared the board Story `state_classes` (including `:intl` and `:one`) and the reasoned Story-scoped waiver for `:one`.
- Added the pairwise identity-stripped SHA-256 render hash over the twelve operator Scenarios and the operator coverage test (`citations.status == :ok`, `waived == 2`, `orphan_personas == ["persona-driver"]`, `uncovered_jobs == ["job-driver"]`, `gaps == []`, `:one` waived, order-independent).
- Regenerated `manifest/index.json` (14 scenarios) and `components.json` (six new board attrs) and pinned the fourteen compiled Story/Scenario IDs in `bin/verify_operator_host_prod`.

## Task Commits

Each task was committed atomically (TDD test then implementation):

1. **Task 1 RED** - `469252d` (test): add failing tests for the empty board state
2. **Task 1 GREEN** - `219f1e7` (feat): render the empty board state from the one template
3. **Task 2 RED** - `99b5e5a` (test): add failing tests for the eight remaining board states
4. **Task 2 GREEN** - `684a7ca` (feat): render the eight remaining board states from the one template
5. **Task 3 code/tests** - `fbe9551` (feat): prove operator state coverage and the pairwise render hash
6. **Task 3 recorded output** - `02c27e5` (chore): regenerate the recorded outputs and the exact ID pin

**Plan metadata:** committed after this SUMMARY (docs: complete plan)

## Files Created/Modified

- `hosts/operator/storybook/dispatch_board.ex` - The state attr and branch, nine Scenarios, row helpers, `state_classes` and the `:one` waiver
- `hosts/operator/priv/static/assets/app.css` - State, skeleton, note, long-note and pager rules, plus the narrow note-row collapse
- `hosts/operator/test/dispatch_board_test.exs` - Per-state copy/structure, accessibility, CSS geometry, pairwise hash and coverage tests
- `hosts/operator/test/fixtures/manifest/index.json` - Regenerated: nine board Scenarios and shifted source lines
- `hosts/operator/test/fixtures/manifest/components.json` - Regenerated: six new board attrs
- `bin/verify_operator_host_prod` - Exact compiled Story/Scenario ID pin updated to fourteen ids

## Decisions Made

- **Happy bulk bar stays literal.** The happy state keeps its original `N selected` bar and three buttons; every other state renders the bar from the `bulk` attr, so the happy markup is unchanged.
- **Single-track spanning rows.** Message and note rows are `.lx-row` variants with one `minmax(0, 1fr)` track, so a single gridcell with `aria-colspan="7"` spans the row without a nested grid or a second template.
- **Inert new controls.** State actions, pager buttons and in-row note actions are `type="button"` with `tabindex="-1"` and `aria-disabled="true"`; only the bulk buttons remain focusable, matching the Phase 27 rule.
- **`one` is a waiver, not a screen.** The `:one` class is waived with a reasoned Story-scoped waiver; the boundary case is the nearest single-row evidence and is already distinct.
- **Border shorthand for the disabled state.** The dashed disabled border uses `border: 1px dashed var(--lx-control-edge)` rather than `border-style`, so the contract's inline-style keyword scan passes.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Contract scan rejected the `border-style` keyword**
- **Found during:** Task 3, root `mix ci`
- **Issue:** The new `.lx-state-action[aria-disabled="true"]` and `.lx-pager-button-disabled` rules used `border-style: dashed`. The contract test `test/contract/canon_source_test.exs` forbids the `style:` keyword in any board surface, and `border-style:` matches it, so `mix ci` reported 1483/1484.
- **Fix:** Replaced both with the `border: 1px dashed var(--lx-control-edge)` shorthand and updated the host CSS assertion from `border-style` to `border`. The contract test was not edited.
- **Files modified:** `hosts/operator/priv/static/assets/app.css`, `hosts/operator/test/dispatch_board_test.exs`
- **Commit:** `fbe9551`

## Verification

- `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs --warnings-as-errors` — 37 passed.
- `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check` — "Manifest is current".
- `bin/verify_operator_host` — 67 host tests passed; root dependency boundary, test-only boundary and production verification passed; compiled IDs match the fourteen-ID pin.
- `mix ci` at the root — 1484 passed (34 properties, 1450 tests), 10 excluded, exit 0.
- Pairwise render hashes: all twelve operator Scenarios unique under the identity-stripped hash; `board_bulk_selected` and `board_bulk_done` differ.
- Operator coverage: `gaps == []`, `:one` waived, `orphan_personas == ["persona-driver"]`, `uncovered_jobs == ["job-driver"]`.
- Browser geometry (`scrollWidth <= clientWidth`, row height, font readiness) was **not-run**; hosted operator geometry stays `not-run` until the Phase 29 harness. No visual baseline was recorded or accepted.

## Known Stubs

None.

## Threat Flags

None. The new states reuse the existing escaped cell rendering (no `raw/1`), add only inert `type="button"` controls (no `phx-*`/`JS.*`), render only the pinned source copy and ids, and use only existing `--lx-*` roles with no inline style or Signal hex.

## Self-Check: PASSED
