---
phase: 26-host-consumption-and-browser-proof
plan: 04
subsystem: testing
tags: [phoenix-liveview, playwright, e2e, ui-contract, cardinality, error-states, backstop]

requires:
  - phase: 26-host-consumption-and-browser-proof
    provides: The shipped stylesheet, the browser e2e lane and the test-only Journey fixture from plan 26-01
provides:
  - Browser proof of 320px no-overflow, the reachable sidebar and independent sidebar scroll at 1280x400
  - Browser proof of long Book, Journey, Scenario, component and Step name wrapping
  - Integration proof of zero/one/many cardinalities and exactly one current-selection cue
  - Integration proof of the expired-token, render-failure, render-timeout and memory-limit headings and copy
  - Test-only long-name Book fixture and `/dev/fablebook-long` mount; ManyBook fixture
affects: [26-verification, 26-ship]

actuals:
  tokens: 5094
  tasks: 3
  commits: 3
  plan_head_before: db789a97e36687935691c26ddfa49bd1129ab55b
  plan_head_after: edf98356e85c0faeb132ebe0f347277df215584a

tech-stack:
  added: []
  patterns:
    - A test-gated second router module mounts a second Book without redefining the macro's live_session names
    - Browser backstops read computed styles and geometry, never screenshots or fixed sleeps
    - Cardinality proofs render BookLive directly and count structure selectors and aria-current cues

key-files:
  created:
    - hosts/vanilla/test/support/long_names.ex
    - hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs
    - hosts/vanilla/test/vanilla_web/canvas_error_states_test.exs
    - test/fablebook/book_live_cardinality_test.exs
  modified:
    - hosts/vanilla/lib/vanilla_web/router.ex
    - hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex
    - test/support/fablebook/catalog_fixtures.ex

key-decisions:
  - "Mount the long-name fixture through a test-gated VanillaWeb.LongNamesRouter forwarded at /, because the fablebook macro hardcodes live_session names and cannot be mounted twice in one router."
  - "Keep the long-name component's subject distinct from the Story subject so it renders as a span.component-name rather than a dead screen link."
  - "Prove cardinality and error states through the real BookLive and Canvas paths with no browser, sleep or screenshot."
  - "Use ExplicitBook's real Story id (first) and Scenario id (default); the plan anticipated the literal id could differ."

patterns-established:
  - "A backstop browser test reads documentElement.scrollWidth against window.innerWidth and sidebar scrollHeight against clientHeight instead of asserting CSS source presence."
  - "Each error state is typed by data-error-type and asserted by its documented heading and copy."

requirements-completed: [ASSET-08]

coverage:
  - id: D1
    description: "The catalog and the long-name catalog have no horizontal overflow at 320px and no sidebar content is clipped"
    requirement: ASSET-08
    verification:
      - kind: e2e
        ref: "hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs#the catalog and the long-name catalog have no horizontal overflow at 320px"
        status: pass
    human_judgment: false
  - id: D2
    description: "At 1280x400 the sidebar has overflow-y auto, scrolls independently and the window stays at scrollY 0"
    requirement: ASSET-08
    verification:
      - kind: e2e
        ref: "hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs#the sidebar scrolls independently at a short desktop viewport"
        status: pass
    human_judgment: false
  - id: D3
    description: "Zero, one and many Journeys/Scenarios render the same sidebar and overview structures with exactly one current-selection cue"
    requirement: ASSET-08
    verification:
      - kind: integration
        ref: "test/fablebook/book_live_cardinality_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "Long Book, Journey, Scenario, component and Step names wrap without truncation or widening the page at 320px"
    requirement: ASSET-08
    verification:
      - kind: e2e
        ref: "hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs#long Book, Journey, Scenario and component names wrap without truncation"
        status: pass
    human_judgment: false
  - id: D5
    description: "The expired-token, render-failure, render-timeout and memory-limit panels render their documented headings and copy"
    requirement: ASSET-08
    verification:
      - kind: integration
        ref: "hosts/vanilla/test/vanilla_web/canvas_error_states_test.exs"
        status: pass
    human_judgment: false
  - id: D6
    description: "Hosted exact-head e2e receipt for the new browser backstop test"
    requirement: ASSET-08
    verification: []
    human_judgment: true
    rationale: "The hosted CI run link does not exist until the branch is pushed; the local e2e run supplements but does not replace the exact-head receipt (ADR 0010)."

duration: 12min
completed: 2026-12-20
status: complete
---

# Phase 26 Plan 04: UI-contract backstops Summary

**Four inherited UI-contract backstops now have automated evidence: 320px overflow, short-viewport sidebar scroll, long-name wrapping, and the expired-token plus three render-error panels, with zero/one/many cardinality and a single selection cue proved directly.**

## Performance

- **Duration:** ~12 min
- **Started:** 2026-12-20T15:37:16Z
- **Completed:** 2026-12-20T15:48:00Z
- **Tasks:** 3
- **Files modified:** 7

## Accomplishments

- `ui_contract_backstops_browser_test.exs` proves, in the existing `e2e` lane, that the catalog and the long-name catalog have `documentElement.scrollWidth <= innerWidth` at 320px, that the sidebar is not clipped (`scrollHeight <= clientHeight + 1`) and that the page scrolls; that at 1280x400 the sidebar is `sticky` with `overflow-y: auto`, `scrollHeight > clientHeight`, and `scrollTop` moves without moving the window; and that long Book, Journey, Scenario, component and Step names wrap (`scrollWidth <= clientWidth + 1`, no `nowrap`, no `ellipsis`) without widening the page.
- `book_live_cardinality_test.exs` renders the no-Book, zero, one and many cardinalities through `BookLive`, asserting the same `.catalog-sidebar`, `.journey-list` and `.book-overview-collection` structures, the documented empty-state copy, and exactly one sidebar `aria-current="page"` for the Book overview, a Journey and a Scenario.
- `canvas_error_states_test.exs` proves the expired-token panel (`This Canvas link has expired`, `Reload the UI catalog to refresh this Canvas`, no `#canvas-screen`) and the typed `render_failed`, `render_timeout` and `render_memory_exceeded` panels through the real `Canvas` containment, including `Check the Scenario function and its component for errors.`
- The test-only long-name fixture and `/dev/fablebook-long` mount exist only under `Mix.env() == :test`; the guarded `/fablebook` mount, the README router fence and the docs drift stay green.

## Task Commits

1. **Task 1: Prove 320px overflow, sidebar scroll and long-name wrapping** - `f8732a0` (test)
2. **Task 2: Prove zero, one and many cardinalities and the single selection cue** - `61846ff` (test)
3. **Task 3: Prove the expired-token and render-error headings and copy** - `edf9835` (test)

**Plan metadata:** docs commit follows the SUMMARY.

## Files Created/Modified

- `hosts/vanilla/test/support/long_names.ex` - test-only long-name Book, Journey, Scenario and component fixture
- `hosts/vanilla/test/vanilla_web/ui_contract_backstops_browser_test.exs` - 320px overflow, sidebar scroll and long-name wrapping browser proof
- `hosts/vanilla/test/vanilla_web/canvas_error_states_test.exs` - expired-token and three render-error heading/copy proof
- `test/fablebook/book_live_cardinality_test.exs` - zero/one/many structure and single-cue proof
- `test/support/fablebook/catalog_fixtures.ex` - `ManyBook` with three Journeys and three Scenarios each
- `hosts/vanilla/lib/vanilla_web/router.ex` - test-gated `VanillaWeb.LongNamesRouter` and the `/fablebook-long` mount
- `hosts/vanilla/lib/vanilla_web/plugs/e2e_journey_preview.ex` - longer E2E Journey Step titles

## Decisions Made

- The long-name Book mounts through a second, test-gated router module rather than a second `fablebook` call in the main router. The macro hardcodes `live_session :fablebook_catalog` and `:fablebook_canvas`, and LiveView raises on a redefined `live_session` name; the second module keeps both mounts working and still resolves `asset_base` to `/dev/fablebook-long/assets`.
- The component subject (`long_component/1`) differs from the Story subject (`long_story/1`), so the component renders as `span.component-name` and the test exercises the non-link wrapping path.
- The cardinality test passes an explicit session map (`%{}` or `%{"book" => book}`) so the no-Book case exercises the second `mount/3` clause instead of `%{"book" => nil}`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] A second `fablebook` call in one router cannot compile**
- **Found during:** Task 1 (test-only mount)
- **Issue:** The plan asked for `fablebook "/fablebook-long", VanillaWeb.LongNamesBook` inside `if Mix.env() == :test do` in `hosts/vanilla/lib/vanilla_web/router.ex`. The macro emits fixed `live_session :fablebook_catalog` and `:fablebook_canvas` blocks, and `Phoenix.LiveView.Router.__live_session__/3` raises `attempting to redefine live_session` when the same name is declared twice in one router.
- **Fix:** The same `fablebook "/fablebook-long", VanillaWeb.LongNamesBook` call lives in a `if Mix.env() == :test do` block that defines `VanillaWeb.LongNamesRouter` in the same file, with its own `:browser` pipeline; the main router forwards `/` to it in test. Route paths and the computed `asset_base` remain `/dev/fablebook-long/...`, and the test-only mount exists in no other env.
- **Files modified:** `hosts/vanilla/lib/vanilla_web/router.ex`
- **Verification:** `bin/verify_e2e` 11 passed; `bin/verify_vanilla_host` 50 passed; `test/contract/canvas_containment_pins_test.exs`, `docs_drift_test.exs` and `install_docs_test.exs` 19 passed; dev and test compile with `--warnings-as-errors`.
- **Committed in:** `f8732a0` (Task 1 commit)

**2. [Rule 1 - Bug] `LazyHTML.text/1` returns a binary in this version**
- **Found during:** Task 2 (cardinality test)
- **Issue:** The first draft piped `LazyHTML.text/1` into `Enum.join/2`; this `lazy_html` version returns a `String.t()`, so three tests raised `Protocol.UndefinedError`.
- **Fix:** Read the text directly.
- **Files modified:** `test/fablebook/book_live_cardinality_test.exs`
- **Verification:** `mix test test/fablebook/book_live_cardinality_test.exs` 7 passed.
- **Committed in:** `61846ff` (Task 2 commit)

---

**Total deviations:** 2 auto-fixed (1 blocking, 1 bug)
**Impact on plan:** The router shape changed only for the test-only mount; the fixture, assertions, and all four backstop claims are exactly as planned. No production code, dependency, CI job or `ci.yml` change.

## Issues Encountered

- `ExplicitBook`'s Scenario id is the function name `default`, not the map's `id: "explicit_default"`; the plan anticipated this and the test uses the real ids.
- The e2e lane logs one CSP inline-script violation from the intentional fidelity positive control; it is not an error from the new backstop tests.

## Verification

| Lane | Command | Result |
|------|---------|--------|
| Root suite | `mix ci` | 1317 passed, exit 0 |
| Vanilla host | `bin/verify_vanilla_host` | 50 passed, hex audit clean |
| Browser e2e (local) | `PORT=4017 bin/verify_e2e` | 11 passed |
| Router/docs guards | `mix test test/contract/canvas_containment_pins_test.exs test/contract/docs_drift_test.exs test/fablebook/install_docs_test.exs` | 19 passed |
| Cardinality | `mix test test/fablebook/book_live_cardinality_test.exs` | 7 passed |
| Error states | `cd hosts/vanilla && MIX_ENV=test mix test test/vanilla_web/canvas_error_states_test.exs --warnings-as-errors` | 4 passed |

The hosted exact-head `e2e` run is `not-run` until the branch is pushed; the local run supplements it and does not replace it (ADR 0010).

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The four `26-VERIFICATION.md` backstops now have automated evidence and can be re-verified without human UAT.
- No new dependency, no new CI job, and no `ci.yml` change; `ci.yml` stays under its line cap.
- The hosted exact-head `e2e` receipt is the remaining delivery step for the browser claims.

---

*Phase: 26-host-consumption-and-browser-proof*
*Completed: 2026-12-20*

## Self-Check: PASSED
