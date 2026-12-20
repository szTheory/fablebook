---
phase: 27-canon-foundation-and-operator-board
plan: 04
subsystem: operator-board
tags: [showcase, dispatch-board, operator-host, ui-spec, recorded-outputs, fonts]

requires:
  - phase: 27-03
    provides: "Fablebook.Canon.load/1, the host brand and product canon, and the four-file font allowlist"
provides:
  - "OperatorHost.Components.DispatchBoard.board/1 and OperatorHost.Book.DispatchBoard.dispatch_board/0"
  - "The dispatch_board component declaration and the opening Canvas"
  - "The .lx-board CSS block, --lx-* role declarations and two same-origin font faces"
  - "The structural board contract: source fidelity, geometry, typography, contrast, escaping and no-binding scans"
  - "Regenerated manifest fixtures, the shifted bulk_reassignment.json source line and the compiled position pin"
affects: [28, 29]

actuals:
  tokens: 14726
  tasks: 3
  commits: 3
  plan_head_before: a6b1a0168df141e2ca67a4e11affe612f89f20ad
  plan_head_after: 20a71fe8fda5c0c801121e8970bd93fd3e5700f3

tech-stack:
  added: []
  patterns:
    - "One host-owned presentational Screen: a Phoenix function component plus a Fablebook.Story, rendered through the existing attrs/slots Canvas"
    - "Role-backed board CSS: raw color literals only in the --lx-* declaration blocks, every rule below them uses var(--lx-*)"
    - "Container-query responsiveness on the board root, never viewport media queries"
    - "Recorded outputs regenerated after the final Book edit and committed with a Recorded-Output-Change trailer"

key-files:
  created:
    - hosts/operator/storybook/dispatch_board.ex
    - hosts/operator/test/dispatch_board_test.exs
  modified:
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/priv/static/assets/app.css
    - hosts/operator/test/operator_host_test.exs
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/catalog_reload_test.exs
    - hosts/operator/test/fixtures/manifest/index.json
    - hosts/operator/test/fixtures/manifest/components.json
    - hosts/operator/test/fixtures/bundles/bulk_reassignment.json
    - bin/verify_operator_host
    - bin/verify_operator_host_prod

key-decisions:
  - "The board is the opening Canvas because OperatorHost.Book.DispatchBoard sorts before DispatcherRecovery; the opening pins moved with it."
  - "The Scenario returns %{attrs: %{...}} and the /cases/0 citation lives at attrs.citations, matching Fablebook.Render.Slots.build/1."
  - "Duplicate color roles alias an earlier role (var(--lx-steel), var(--lx-ink), var(--lx-paper), var(--lx-secondary)) so each raw literal appears once per scheme block."
  - "The UI-SPEC anatomy's search 6px 10px and filter 10px horizontal remain component geometry; every padding and gap the spacing table maps uses --lx-space-1..4."
  - "The board uses container queries at 900px and 560px; the narrow four-track table is the real default at Canvas width."
  - "The opening-view scenario link is the board's own journey link; the explicit ?scenario=failed_shipment route stays pinned in the default/leaf and journey tests."

patterns-established:
  - "A host Screen owns its CSS block after .operator-preview and its own structural test; test/contract/style_attr_test.exs does not scan hosts/"
  - "Status is a word plus a chip pair; all four chip pairs are recomputed at or above 4.5:1 in both schemes"
  - "Recorded-output changes name the new Story/Scenario, the manifest files, the shifted scenario_source.line and the compiled position pin"

requirements-completed: [SHOWCASE-01]

coverage:
  - id: D1
    description: "The dispatch board renders the source happy state as the opening Canvas with the source copy, caseId, /cases/0 citation, canon spacing and radius roles, notice footer, no inline style or binding, and structural no-overflow guards"
    requirement: SHOWCASE-01
    verification:
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs --warnings-as-errors"
        status: pass
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix test test/operator_host_test.exs test/catalog_ui_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D2
    description: "The recorded manifest and bundle outputs, the compiled position pin and the two verification scripts are current for the final Book"
    requirement: SHOWCASE-01
    verification:
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=dev mix fablebook.manifest --check"
        status: pass
      - kind: integration
        ref: "bin/verify_operator_host"
        status: pass
    human_judgment: false

duration: 55min
completed: 2026-12-20
status: complete
---

# Phase 27 Plan 04: Operator dispatch board Summary

**A host-owned presentational dispatch board that renders the source happy state as the opening Canvas, backed by the approved visual contract, the canon spacing and radius roles, and regenerated recorded outputs**

## Performance

- **Duration:** ~55 min
- **Completed:** 2026-12-20
- **Tasks:** 3
- **Files changed:** 12 (1,072 insertions, 30 deletions)

## Accomplishments

- `OperatorHost.Components.DispatchBoard.board/1` renders the top bar, four-group rail, filters, six-column grid, five literal source rows, four status chips, raised bulk bar and the name-not-cleared notice footer, with no LiveView binding, no inline style and no motion.
- `OperatorHost.Book.DispatchBoard.dispatch_board/0` returns the pinned `%{attrs: %{rows, selected_ids, scheme, case_id, citations}}` shape; the `/cases/0` citation is asserted at `attrs.citations` and rendered as `data-source-ref="/cases/0"`.
- The `dispatch_board` component declaration associates with the Story subject, so the board is the first Screen and the opening Canvas.
- The `.lx-board` CSS block declares `--lx-space-1..4`, `--lx-radius-console` and every light/dark color role once, uses `var(--lx-*)` below the declaration blocks, and adapts with container queries at 900px and 560px.
- `hosts/operator/test/dispatch_board_test.exs` pins source order and copy, two selected rows, the notice footer, the citation, grid semantics, spacing and typography, container behavior, contrast, fonts, escaping and the absence of style, bindings, chrome tokens and Signal orange.
- The manifest fixtures, the `bulk_reassignment.json` bundle golden and the `catalog_reload_test.exs` compiled position pin are current for the final `operator_book.ex`; `bin/verify_operator_host` is green.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end the catalog opens the dispatch board as its first Canvas** - `b7f05bf` (feat)
2. **Task 2: Complete source fidelity, the visual contract and the structural guards** - `394fb94` (test)
3. **Task 3: Update the host suite pins, regenerate every recorded output and verify the host** - `20a71fe` (chore)

## Files Created/Modified

- `hosts/operator/storybook/dispatch_board.ex` - the presentational board component, the five literal rows and the `dispatch_board` Story
- `hosts/operator/storybook/operator_book.ex` - the `dispatch_board` component declaration
- `hosts/operator/priv/static/assets/app.css` - the two `@font-face` rules and the `.lx-board` block
- `hosts/operator/test/dispatch_board_test.exs` - source fidelity, structure, CSS, contrast, escaping and no-leak assertions
- `hosts/operator/test/operator_host_test.exs` - the opening board pins and the non-greedy mobile CSS extraction
- `hosts/operator/test/catalog_ui_test.exs` - the opening group, link and Canvas pins
- `hosts/operator/test/catalog_reload_test.exs` - the compiled position pin (35)
- `hosts/operator/test/fixtures/manifest/{index,components}.json` - the regenerated recorded manifest
- `hosts/operator/test/fixtures/bundles/bulk_reassignment.json` - the shifted `scenario_source.line` (75 to 82)
- `bin/verify_operator_host` - the canon and dispatch board suites
- `bin/verify_operator_host_prod` - the exact compiled ID pin

## Decisions Made

- The board is the opening Canvas because the Story module sorts first; every opening pin moved deliberately while the legacy fixed-Scenario pins stayed on `@scenario`.
- The `/cases/0` citation is Scenario data inside `attrs`, not a Story option, so `Fablebook.Render.Slots.build/1` accepts it unchanged.
- Duplicate color roles alias an earlier role, keeping each raw literal once per scheme block; the board test resolves the aliases for the contrast check.
- The search field's `6px 10px` and the filter's `10px` horizontal padding follow the approved Board Anatomy as component geometry; every spacing-token padding and gap uses `--lx-space-1..4`.
- The board test owns its source scan because `test/contract/style_attr_test.exs` covers only `lib/` and `assets/js/`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The mobile CSS extraction was greedy and would have scanned the board block**
- **Found during:** Task 1 (appending the board CSS after the media queries)
- **Issue:** `operator_host_test.exs` extracted `@media (max-width: 767px)` with `(.*)\n\}`, which runs to the last closing brace in the file. The appended board CSS would be included in the catalog spacing scan and fail on its component-geometry values.
- **Fix:** Made the extraction non-greedy so it captures exactly the mobile catalog block.
- **Files modified:** `hosts/operator/test/operator_host_test.exs`
- **Commit:** `b7f05bf`

**2. [Rule 3 - Blocking] The opening view's Dispatcher recovery scenario link moved to the board**
- **Found during:** Task 1 (opening-view pins)
- **Issue:** The plan asked to keep `href="...journey/dispatcher_recovery?scenario=failed_shipment"` in the opening test, but that link belongs to the selected Story's scenario navigation. Once the board is the opening Story, the opening view links to the board's scenario instead.
- **Fix:** Pinned the board's journey scenario link in the opening assertions. The explicit `?scenario=failed_shipment` route remains pinned by the default/leaf test (`src=...failed_shipment`) and the journey route test (both journey Canvas srcs).
- **Files modified:** `hosts/operator/test/operator_host_test.exs`, `hosts/operator/test/catalog_ui_test.exs`
- **Commit:** `b7f05bf`

**3. [Rule 3 - Blocking] Task 2's visual contract was delivered in the Task 1 tracer**
- **Found during:** Task 2
- **Issue:** The tracer was written as a production-quality slice, so the approved anatomy, CSS values and exhaustive guards already existed at the end of Task 1.
- **Fix:** Task 2's commit adds the remaining grid-semantics guard (one grid, six headers, thirty cells, five checkboxes, one board root) and keeps the full contract green.
- **Files modified:** `hosts/operator/test/dispatch_board_test.exs`
- **Commit:** `394fb94`

## Issues Encountered

- The catalog sidebar's journey link carries no `?scenario=` query, so the opening view's explicit scenario link is the selected Story's main-navigation link. The explicit route behavior is still covered directly.
- The compiled `use Fablebook.Story` line for `DispatcherRecovery` moved from 28 to 35 after the component declaration; the reload test, manifest and bundle golden were regenerated together.

## Verification

- `cd hosts/operator && MIX_ENV=test mix test test/dispatch_board_test.exs --warnings-as-errors`: 17 passed.
- `cd hosts/operator && MIX_ENV=test mix test test/operator_host_test.exs test/catalog_ui_test.exs --warnings-as-errors`: 31 passed.
- `cd hosts/operator && MIX_ENV=dev mix fablebook.manifest --check`: `Manifest is current`.
- `bin/verify_operator_host`: 46 passed, root dependency boundary self-test passed, root test-only boundary passed, `operator host production verification passed`; compiled IDs are `dispatch_board/dispatch_board,dispatcher_recovery/failed_shipment,dispatcher_recovery/bulk_reassignment,scenario_controls/primary,scenario_empty_controls/primary`.
- `grep -c "lx-board" hosts/operator/priv/static/assets/app.css`: 6.
- `grep -c "dispatch_board/dispatch_board" bin/verify_operator_host_prod`: 1.
- `bulk_reassignment.json` matches the freshly generated bundle byte-for-byte with only `scenario_source.line` changed (75 to 82); `failed_shipment.md` is unchanged.
- The existing catalog CSS type and spacing scan stays green with the board block after `.operator-preview`.
- Local browser geometry (`scrollWidth <= clientWidth`, row/top-bar/rail heights, font readiness) was **not-run** in this plan; Phase 29's `e2e` leg owns hosted geometry. No browser pass is claimed.

## Threat Model Coverage

- T-27-17: HEEx escapes every cell; the hostile-label test renders `&lt;script&gt;` through the public component and finds no live script element.
- T-27-18: The module and fragment scans find no inline style attribute; the board test owns the scan because the library contract does not cover `hosts/`.
- T-27-19: No LiveView binding attributes and exactly three inert `type="button"` controls.
- T-27-20: Both fonts load same-origin from `/assets/fonts/logistify/`; the host CSP already allows `font-src 'self' data:`.
- T-27-21: The Signal hex appears zero times in the board CSS and markup; every status is a word with a chip pair at or above 4.5:1 in both schemes.
- T-27-22: The structural invariants are automated; the unrun browser measurement is recorded as `not-run`.

## Known Stubs

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Phase 28 can add the empty, loading and error Scenarios to the same component without changing the visual system.
- Phase 29 can run the role-backed CSS conformance check against the declared `--lx-*` roles and the container thresholds.

## Self-Check: PASSED

- `hosts/operator/storybook/dispatch_board.ex` and `hosts/operator/test/dispatch_board_test.exs` exist.
- Task commits `b7f05bf`, `394fb94` and `20a71fe` are ancestors of HEAD.
- The manifest check and `bin/verify_operator_host` are green after the recorded outputs.
