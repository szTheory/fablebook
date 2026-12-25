---
phase: 31-recovery-journey-and-evidence
plan: 01
subsystem: canon
tags: [journey, canon, resolver, fail-closed, catalog, lazy_html, accessible-name]

requires:
  - phase: 27-canon-foundation
    provides: canon loader, frontmatter parser, typed canon errors
  - phase: 30-driver-app-screens
    provides: driver_app and dispatch_board Scenarios with real action labels

provides:
  - catalog.journeys resolving canon journeys against built Scenarios
  - Fablebook.Canon.Entry.key_lines for real error lines
  - fail-closed journey shape checks with typed errors
  - five-step operator recovery Journey with action-to-screen proof

affects: [31-02, 31-03, 31-04, 31-05]

actuals:
  tokens: 8905
  tasks: 3
  commits: 4

tech-stack:
  added: []
  patterns:
    - fail-closed canon resolver beside build_coverage/2
    - accessible-name action check via LazyHTML on a rendered Scenario

key-files:
  created:
    - hosts/operator/test/journey_action_test.exs
  modified:
    - lib/fablebook/catalog.ex
    - lib/fablebook/canon/entry.ex
    - hosts/operator/design/product/journeys/dispatcher-recovery.md
    - test/support/fablebook/canon_fixtures.ex
    - test/fablebook/catalog_test.exs
    - test/fablebook/canon/catalog_integration_test.exs
    - test/fablebook/canon/entry_test.exs
    - hosts/operator/test/canon_test.exs
    - bin/verify_operator_host

key-decisions:
  - "Resolve journeys in Catalog.build_raw/2 beside build_coverage/2, reusing :canon_invalid and :broken_citation."
  - "Carry key_lines on Canon.Entry so journey errors cite a real line instead of line 1."
  - "Move the fixture journey to a tmp canon root owned by CanonFixtures.Book because the shared canon is consumed by Books with different Story sets."
  - "Match step actions by exact accessible name after whitespace collapse, with a negative control."

patterns-established:
  - "Fail-closed canon resolver: index built Scenarios by {story_id, scenario_id} strings, reduce entries in declaration order, halt on the first typed error."
  - "Action-to-screen proof: Render.render(scenario, %{}, :canvas) -> LazyHTML query of interactive elements -> exact accessible-name comparison."

requirements-completed: [RECOVERY-01, RECOVERY-02]

coverage:
  - id: D1
    description: "catalog.journeys resolves canon journeys against the built Scenarios and a missing Scenario fails closed with :broken_citation."
    requirement: RECOVERY-01
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#a journey step whose Scenario does not resolve fails with a broken citation"
        status: pass
      - kind: integration
        ref: "test/fablebook/canon/catalog_integration_test.exs#the canon journey resolves its step against the built Story"
        status: pass
    human_judgment: false
  - id: D2
    description: "Fablebook.Canon.Entry carries key_lines populated from the parsed frontmatter."
    requirement: RECOVERY-01
    verification:
      - kind: unit
        ref: "test/fablebook/canon/entry_test.exs#a term document becomes one validated entry end to end"
        status: pass
    human_judgment: false
  - id: D3
    description: "Every malformed journey shape fails closed with a typed error naming file, line, key or step, value and fix."
    requirement: RECOVERY-01
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#a journey with zero steps fails with canon_invalid naming steps"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#two steps referencing the same Scenario fail with canon_invalid"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#a journey entry with an unknown kind is rejected naming kind and value"
        status: pass
    human_judgment: false
  - id: D4
    description: "The operator Journey declares five story-qualified steps and every action matches an interactive element on its Scenario."
    requirement: RECOVERY-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/canon_test.exs#the journey has five story-qualified steps and the driver persona as provenance"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/journey_action_test.exs#every declared action is an interactive element on the step's Scenario"
        status: pass
      - kind: other
        ref: "bin/verify_operator_host (131 passed)"
        status: pass
    human_judgment: false

duration: 26min
completed: 2026-12-22
status: complete
---

# Phase 31 Plan 01: Recovery Journey and evidence Summary

**Canon journeys now resolve to built Scenarios through a fail-closed resolver, with the five-step operator recovery path proven against each screen's accessible action name**

## Performance

- **Duration:** 26 min
- **Started:** 2026-12-22T23:34:51Z
- **Completed:** 2026-12-22T23:59:24Z
- **Tasks:** 3
- **Files modified:** 12

## Accomplishments

- Added `catalog.journeys` with `@type journey()` and a deterministic, fail-closed `resolve_journeys/2` that indexes built Scenarios by string `{story_id, scenario_id}` pairs.
- Added `Fablebook.Canon.Entry.key_lines` so every journey-shape error cites the real frontmatter line.
- Wrote the five-step operator recovery Journey (`driver_app/driver_next_stop` → `driver_app/driver_failed_stop` → `dispatch_board/board_failed_shipment` → `dispatch_board/board_bulk_selected` → `dispatch_board/board_bulk_done`) with `job-dispatcher` and `persona-driver` provenance.
- Added `journey_action_test.exs`, which renders each step's Scenario and proves its declared action is the exact accessible name of an interactive element, with a negative control.
- Covered every malformed journey shape with typed `:canon_invalid` / `:broken_citation` errors and inline fixture Books.

## Task Commits

Each task was committed atomically:

1. **Task 1: Resolve one canon journey end to end into `catalog.journeys`** - `72facc4` (feat)
2. **Task 2: Write the five-step operator journey and prove its actions against the screens** - `1a9656d` (feat)
3. **Task 3: Type every malformed journey shape and prove the resolver cases** - `afb7e83` (feat)
4. **Fixture fix: keep the shared canon fixture journey-free** - `fdd2df2` (fix)

**Plan metadata:** pending final docs commit

## Files Created/Modified

- `lib/fablebook/catalog.ex` - `journeys` field, `@type journey()`, `resolve_journeys/2`, shape checks and typed errors
- `lib/fablebook/canon/entry.ex` - `key_lines` struct field, type and assignment
- `hosts/operator/design/product/journeys/dispatcher-recovery.md` - five story-qualified steps with descriptions and actions
- `hosts/operator/test/canon_test.exs` - five-step, provenance and resolved-Scenario assertions
- `hosts/operator/test/journey_action_test.exs` - accessible-name action check with a negative control
- `test/fablebook/catalog_test.exs` - eight resolver cases with inline fixture Books and tmp canon roots
- `test/fablebook/canon/catalog_integration_test.exs` - tmp canon journey root and resolved-step assertion
- `test/fablebook/canon/entry_test.exs` - `key_lines` population assertion
- `test/support/fablebook/canon_fixtures.ex` - `JourneyFixture` Story and `JourneySubject`
- `bin/verify_operator_host` - dispatch `journey_action_test`
- `test/fixtures/canon/provenance.json` - dropped the retired shared journey entry
- `test/fixtures/canon/product/journeys/dispatcher-recovery.md` - deleted from the shared canon (moved to the tmp overlay)

## Decisions Made

- Reused the existing closed error types (`:canon_invalid`, `:broken_citation`); no new `Fablebook.Error` type.
- Kept all journey ids and references as strings; no atom creation from canon input.
- Resolved steps in declared order and sorted journeys by id for determinism.
- At Task 1 the resolver returned `scenario: nil` for a step without a `scenario` key so the pre-existing operator journey still built; Task 3 tightened that to a strict `:canon_invalid`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Shared canon journey broke Books with different Story sets**
- **Found during:** Full `mix ci` after Task 3
- **Issue:** `test/fixtures/canon` is shared by `CanonFixtures.Book` and the `CatalogCitationFixtures` Books. The shrunk journey referenced `journey_fixture/fixture_step`, which only resolves for `CanonFixtures.Book`; the citation Books (and the no-persona copy) failed with `:broken_citation`.
- **Fix:** Deleted the journey from the shared canon and gave `CanonFixtures.Book` a tmp canon root built in `setup_all`, with the journey written there and its Story attached. Removed the stale journey path from the fixture `provenance.json` entries list.
- **Files modified:** `test/support/fablebook/canon_fixtures.ex`, `test/fablebook/canon/catalog_integration_test.exs`, `test/fablebook/catalog_test.exs`, `test/fixtures/canon/provenance.json`, `test/fixtures/canon/product/journeys/dispatcher-recovery.md`
- **Verification:** `mix ci` green (1499 passed); the `entry?` assertion and journey resolution test remain.
- **Committed in:** `fdd2df2`

**2. [Rule 1 - Bug] Credo strict rejected nested `journey_provenance`**
- **Found during:** `mix ci` after Task 3
- **Issue:** The provenance branch was nested three deep, tripping Credo's max-depth-2 check.
- **Fix:** Extracted `provenance_ids/3` and `provenance_against_canon/3`.
- **Files modified:** `lib/fablebook/catalog.ex`
- **Verification:** `mix ci` green.
- **Committed in:** `fdd2df2`

---

**Total deviations:** 2 auto-fixed (2 bugs)
**Impact on plan:** Both preserve the plan's intent; the fixture relocation keeps the shared canon valid for every consumer, and the refactor is behavior-preserving.

## Issues Encountered

- The first `mix ci` invocation was piped through `tail`, which masked the non-zero exit; the full log revealed the 7 fixture-consumer failures. Re-ran with an explicit exit-code capture.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- `catalog.journeys` is ready for the catalog surface work in plan 31-02.
- The operator Journey is canon-only and resolves all five steps; `journey_previews` is untouched in this plan.
- No new dependency, no lockfile change, and no `test/contract/**` or `test/planning/**` edit.

## Self-Check: PASSED

- Verified `hosts/operator/test/journey_action_test.exs` and `test/support/fablebook/canon_fixtures.ex` exist.
- Verified commits `72facc4`, `1a9656d`, `afb7e83` and `fdd2df2` are ancestors of HEAD.
