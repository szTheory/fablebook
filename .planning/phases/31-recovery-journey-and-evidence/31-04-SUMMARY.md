---
phase: 31-recovery-journey-and-evidence
plan: 04
subsystem: catalog-surface
tags: [journey, journey-previews-removal, session-provider, vanilla-host, browser-proofs, red-window, dead-code]

requires:
  - phase: 31-recovery-journey-and-evidence
    plan: 01
    provides: the five-step operator canon Journey and the fail-closed resolver
  - phase: 31-recovery-journey-and-evidence
    plan: 02
    provides: the /journeys/:journey_id detail route and the childless sidebar Journeys group
  - phase: 31-recovery-journey-and-evidence
    plan: 03
    provides: the vanilla long-names canon Journey and the LongNames session

provides:
  - the library, operator and vanilla hosts rendering the Journey from canon only
  - VanillaWeb.Book.Session and OperatorHost.Book.Session supplying only book, asset_base, csp_nonce_assign_key and csp_nonce
  - the vanilla browser proofs repointed at the canon Journey detail, closing the red e2e window

affects: [31-05]

actuals:
  tokens: 6239
  tasks: 2
  commits: 2
  plan_head_before: 9ef1de520591959983d45228002573f200c0a9d2
  plan_head_after: 7728fd27084e611cf9f8c72d02ce2fab58b8c95d

tech-stack:
  added: []
  patterns:
    - "Host session provider that carries only the Book, asset base and nonce"
    - "Fragment-id-plus-tabindex heading as the native focus target for a step link"

key-files:
  created: []
  modified:
    - lib/fablebook/book_live.ex
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/lib/operator_host.ex
    - hosts/operator/test/journey_catalog_test.exs
    - hosts/operator/test/operator_host_test.exs
    - hosts/vanilla/lib/vanilla_web/router.ex
    - hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs
    - hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs
    - assets/css/fablebook.css
    - priv/static/fablebook.css
  deleted:
    - hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex

key-decisions:
  - "Delete journey_steps/1 with its .journey-step-gap markup and rule; keep the shipped FablebookJourneySteps asset and its content contract."
  - "Render the Story-route Journey's Available states unconditionally and drop the preview description fallback rather than invent Story copy."
  - "Rename the operator session module to OperatorHost.Book.Session because JourneyPreview would otherwise name a preview that no longer exists."
  - "Move the long Scenario-name wrap check to the detail's .journey-step-scenario-link and keep the page-widening check, since the childless sidebar renders no .scenario-link."
  - "Prove the independent sidebar scroll on the long-name catalog, because the childless catalog sidebar is now shorter than a 400px viewport."

patterns-established:
  - "Retired host-session data is removed with grep gates in the same commit that repoints its consumers."

requirements-completed: [RECOVERY-03]

coverage:
  - id: D1
    description: "No journey_previews assign, session key or preview branch remains in lib/ or hosts/, and the Story route renders its Available states with no step ids."
    requirement: RECOVERY-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/journey_catalog_test.exs#the Story route renders its Available states and no steps"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/operator_host_test.exs#the Story-route Journey lists its authored Screen states and renders no steps"
        status: pass
      - kind: other
        ref: "! git grep -n journey_previews -- lib hosts (zero matches)"
        status: pass
    human_judgment: false
  - id: D2
    description: "journey_steps/1, the .journey-step-gap rule and the preview branches are deleted; book_live.ex keeps exactly the FablebookCopyScenario and FablebookCanvas hooks and the shipped Journey hook asset still registers."
    requirement: RECOVERY-03
    verification:
      - kind: other
        ref: "git grep -c phx-hook -- lib/fablebook/book_live.ex (2)"
        status: pass
      - kind: other
        ref: "! git grep -n journey-step-gap -- lib (zero matches)"
        status: pass
      - kind: unit
        ref: "test/contract/asset_js_content_test.exs (all three hook names, inside mix ci)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The vanilla preview plug and its session module are deleted; VanillaWeb.Book.Session supplies exactly the four documented keys and both routers keep the detail route before *rest."
    requirement: RECOVERY-03
    verification:
      - kind: other
        ref: "! git grep -n journey_previews -- hosts/vanilla and ! git grep -n VanillaWeb.Book.JourneyPreview -- hosts/vanilla (zero matches)"
        status: pass
      - kind: integration
        ref: "hosts/vanilla/test/vanilla_web/long_names_canon_test.exs (route ordering and session key set)"
        status: pass
      - kind: other
        ref: "bin/verify_vanilla_host (55 passed, 11 excluded)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Both vanilla browser proofs visit the long-names canon Journey detail, keep the long-title wrap and no-page-widening checks, and prove the step-link focus through the native fragment anchor; the e2e window is green."
    requirement: RECOVERY-03
    verification:
      - kind: e2e
        ref: "bin/verify_e2e (vanilla 11 passed, operator 7 passed)"
        status: pass
      - kind: e2e
        ref: "hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs#the shipped stylesheet and hooks are applied on a fresh full page load (h3#journey-step-1 active with tabindex -1)"
        status: pass
      - kind: e2e
        ref: "hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs#long Book, Journey, Scenario and component names wrap without truncation"
        status: pass
    human_judgment: false

duration: 17min
completed: 2026-12-23
status: complete
---

# Phase 31 Plan 04: Retire the host-session Journey previews Summary

**The library, the operator host and the vanilla host now render the Journey from canon alone, and the vanilla browser proofs prove the long titles and the step focus on the real canon Journey**

## Performance

- **Duration:** 17 min
- **Started:** 2026-12-23T00:41:19Z
- **Completed:** 2026-12-23T00:58:33Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments

- Removed the `journey_previews` assign, the preview branches, the `journey_steps/1` component and the dead `.journey-step-gap` rule from the library, then rebuilt the shipped chrome CSS; `book_live.ex` keeps exactly the `FablebookCopyScenario` and `FablebookCanvas` hooks.
- Rendered the Story-route Journey's `Available states` unconditionally, so a Story route with no canon Journey still lists its Scenario groups and renders no step ids.
- Renamed `OperatorHost.Book.JourneyPreview` to `OperatorHost.Book.Session` and deleted the vanilla preview plug, leaving `VanillaWeb.Book.Session` with only the Book, asset base and nonce keys.
- Repointed both vanilla browser proofs at `/dev/fablebook-long/book/long_names/journeys/long-names`: the long Scenario and step names still wrap without truncation or page widening, and `h3#journey-step-1` receives native fragment focus with `tabindex="-1"`.
- Closed the red `e2e` window that opened in 31-02: `bin/verify_e2e` is green locally (vanilla 11 passed, operator 7 passed).

## Task Commits

Each task was committed atomically:

1. **Task 1: Remove `journey_previews` from the library and the operator session** - `4da35f5` (refactor)
2. **Task 2: Delete the vanilla preview plug and repoint the two browser tests** - `7728fd2` (test)

**Plan metadata:** see the final docs commit.

## Files Created/Modified

- `lib/fablebook/book_live.ex` - preview assign, branches and `journey_steps/1` removed; Story-route Journey renders `Available states` unconditionally
- `hosts/operator/storybook/operator_book.ex` - `OperatorHost.Book.Session` with four keys
- `hosts/operator/lib/operator_host.ex` - session reference updated
- `hosts/operator/test/journey_catalog_test.exs` - the moved Story-route test states the `Available states` truth; detail five-step coverage unchanged
- `hosts/operator/test/operator_host_test.exs` - the two Story-route preview tests and one iframe-title assertion updated to the workbench and overview truths
- `hosts/vanilla/lib/vanilla_web/router.ex` - `VanillaWeb.Book.Session`, preview plug removed from both pipelines, detail routes retained
- `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` - deleted
- `hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs` - canon detail route, `.journey-step-scenario-link` and `h3#journey-step-1` checks
- `hosts/vanilla/test/vanilla_web/host_consumption_browser_test.exs` - native fragment focus proof and moduledoc stating that three hooks register and two mount
- `assets/css/fablebook.css`, `priv/static/fablebook.css` - `.journey-step-gap` rule removed and the shipped copy rebuilt

## Decisions Made

- Deleted `journey_steps/1` together with the preview map: it had no remaining caller, and leaving it would keep a `FablebookJourneySteps` binding in the Journey chrome that the UI-SPEC forbids. The hook asset and its content contract stay.
- Dropped the Story-route description paragraph instead of writing new copy: a Story carries no description, and the retired fallback sentence ("An ordered walkthrough is not available yet.") would be false once every Journey renders from canon.
- Kept the long-title regression honest rather than deleting it: the Scenario-name wrap check moved to `.journey-step-scenario-link`, and the page-widening and no-ellipsis checks stayed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Three preview-dependent operator host assertions broke outside the plan's file list**
- **Found during:** Task 1
- **Issue:** `hosts/operator/test/operator_host_test.exs` is not in the plan's `files_modified`, but `bin/verify_operator_host` runs it. Two tests asserted the Story-route preview steps, frames, gap copy and `data-selected-step`, and one asserted the preview iframe `title="<Scenario title>"`. All three fail once the preview map is gone.
- **Fix:** Rewrote the two tests to the new truth (the Story-route overview lists two Scenario cards and no steps; a Story-route Scenario selection opens the workbench with its parent breadcrumbs) and updated the iframe-title assertion to the workbench's `Logistify — <title>`. The five-step, five-frame and action coverage stays on the detail route in `journey_catalog_test.exs`.
- **Files modified:** `hosts/operator/test/operator_host_test.exs`
- **Commit:** `4da35f5`

**2. [Rule 3 - Blocking] The independent-sidebar-scroll browser backstop failed after the childless sidebar switch**
- **Found during:** Task 2 (`bin/verify_e2e`)
- **Issue:** `ui_contract_backstops_browser_test.exs` proved sidebar scrolling at a 1280x400 viewport on `/dev/fablebook`. 31-02's childless sidebar removed the Story Scenario children, so the vanilla catalog sidebar is now shorter than 400px and `sidebarScrollHeight > sidebarClientHeight` is unsatisfiable there (both 400).
- **Fix:** Pointed that one test at the long-name catalog, whose sidebar overflows at the same viewport. The assertions are unchanged: `overflow-y: auto`, `position: sticky`, `sidebarScrollHeight > sidebarClientHeight`, no horizontal overflow, `sidebarScrollTop > 0` and `windowScrollY == 0`.
- **Files modified:** `hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs`
- **Commit:** `7728fd2`

## Issues Encountered

- The canvas browser tests log one pre-existing CSP console message ("Executing inline script violates ... 'script-src 'self' 'nonce-...'") during the full browser run. It comes from the untouched `canvas_browser_*` files, fails no test, and does not reproduce when the changed browser files run alone; recorded as observed, not as a regression.
- `bin/verify_e2e` was run locally and is green; the hosted exact-head receipt remains 31-05's job.

## Red Window

- Closed. The `e2e` leg was red from 31-02's childless sidebar switch through 31-03; task 2 repoints both vanilla browser files at the canon Journey and `bin/verify_e2e` passes locally (vanilla 11, operator 7).

## Known Stubs

None.

## Verification

- `cd hosts/operator && MIX_ENV=test mix test test/journey_catalog_test.exs test/catalog_ui_test.exs test/operator_host_test.exs --warnings-as-errors` green (51 passed).
- `bin/verify_operator_host` green (136 passed plus the production and boundary checks).
- `bin/verify_vanilla_host` green (55 passed, 11 excluded).
- `bin/verify_e2e` green (vanilla 11 passed; operator 7 passed).
- `mix ci` green (1500 passed, 34 properties, 10 excluded).
- `! git grep -n 'journey_previews' -- lib hosts`, `! git grep -n 'journey-step-gap' -- lib` and `! git grep -n 'VanillaWeb.Book.JourneyPreview' -- hosts/vanilla` all match nothing.
- `git grep -c 'phx-hook' -- lib/fablebook/book_live.ex` is 2.
- `git diff` from the plan base touches no `test/contract/**` or `test/planning/**` path.

## Self-Check: PASSED

- Verified `lib/fablebook/book_live.ex`, `hosts/vanilla/lib/vanilla_web/router.ex` and both vanilla browser test files exist and the deleted plug does not.
- Verified commits `4da35f5` and `7728fd2` are ancestors of HEAD.
