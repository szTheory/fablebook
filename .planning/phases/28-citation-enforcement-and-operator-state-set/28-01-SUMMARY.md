---
phase: 28-citation-enforcement-and-operator-state-set
plan: "01"
subsystem: catalog
tags: [story-metadata, section-grouping, state-classes, waiver, catalog]

requires:
  - phase: 27-canon-foundation-and-operator-board
    provides: Fablebook.Story option validation, Catalog.build_raw/2, CatalogComponents section grouping
provides:
  - Story :section and :state_classes metadata with compile-time validation
  - Scenario-level :waiver metadata carried on the catalog map
  - Fablebook.Story.state_classes/0 closed 15-class set
  - CatalogComponents.entry_section/1 Story-first, declaration-fallback precedence
affects: [28-02, 28-03, 28-04, 28-05]

actuals:
  tokens: 4259
  tasks: 3
  commits: 5
  plan_head_before: 86832bdb8be29d00404c5d0a8f8a80bcb42ac974
  plan_head_after: 7000ba3

tech-stack:
  added: []
  patterns:
    - "Literal option readers with closed key sets and compile_error!/3 corrections"
    - "One entry_section/1 precedence helper shared by sidebar and Book overview"
    - "TDD per task: test commit then implementation commit"

key-files:
  created: []
  modified:
    - lib/fablebook/story.ex
    - lib/fablebook/catalog.ex
    - lib/fablebook/catalog_components.ex
    - test/fablebook/catalog_test.exs
    - test/fablebook/story_test.exs

key-decisions:
  - "Task 1 lands the model, propagation and grouping; Task 2 lands the fail-closed validation, keeping each task's TDD RED honest while the final behavior matches the plan."
  - "Section and state-class validation reuse compile_error!/3 so every rejection names the option, the inspected value and the correction."
  - "entry_section/1 is exposed @doc false so the precedence is unit-testable without rendering."

patterns-established:
  - "Section precedence: Story section when a nonempty binary, otherwise the component declaration section"
  - "Scenario waiver shape is exactly %{reason: nonempty}; extra keys are rejected"

requirements-completed: [LOGCANON-02]

coverage:
  - id: D1
    description: "Story section and state_classes plus Scenario waiver propagate through Catalog.build"
    requirement: LOGCANON-02
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#Story section, applicable state classes and Scenario waiver reach the catalog"
        status: pass
    human_judgment: false
  - id: D2
    description: "Malformed section, state_classes and Scenario waiver fail at compile time naming the option"
    requirement: LOGCANON-02
    verification:
      - kind: unit
        ref: "test/fablebook/story_test.exs#invalid Story sections and state classes report their declaration"
        status: pass
      - kind: unit
        ref: "test/fablebook/story_test.exs#invalid Scenario waivers report their declaration"
        status: pass
    human_judgment: false
  - id: D3
    description: "Fablebook.Story.state_classes/0 returns the 15-class closed set in canonical order"
    requirement: LOGCANON-02
    verification:
      - kind: unit
        ref: "test/fablebook/story_test.exs#the public state-class set appends the new classes in canonical order"
        status: pass
    human_judgment: false
  - id: D4
    description: "Section grouping prefers the Story section, falls back to the declaration section, dedupes shared sections and keeps first-appearance order"
    requirement: LOGCANON-02
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#section groups follow the Story section, declaration fallback and first-appearance order"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#CatalogComponents prefers the Story section and falls back to the declaration section"
        status: pass
    human_judgment: false

duration: 21min
completed: 2026-12-21
status: complete
---

# Phase 28 Plan 01: Story section, state classes and Scenario waiver Summary

**Story `section:` and `state_classes:` plus a Scenario `waiver:` now validate at compile time, reach the catalog, and drive Story-first section grouping with a declaration fallback.**

## Performance

- **Duration:** 21 min
- **Started:** 2026-12-21T06:07Z
- **Completed:** 2026-12-21T06:28Z
- **Tasks:** 3
- **Files modified:** 5

## Accomplishments

- `Fablebook.Story` accepts `section:` (nonempty string or nil) and `state_classes:` (nonempty duplicate-free list from the closed set), and Scenario metadata accepts `waiver: %{reason: nonempty}`.
- `Catalog.build` carries `section`, `state_classes` and the Scenario `waiver` onto the story and scenario maps, with backward-compatible nil defaults for existing Stories.
- `Fablebook.Story.state_classes/0` exposes the 15-class closed set, appending `:failed`, `:bulk_selected` and `:bulk_done` after the unchanged original twelve.
- `CatalogComponents.entry_section/1` gives the Story section precedence over the component declaration section and is shared by `section_groups/1` (sidebar and Book overview), with first-appearance order and deduplication pinned by tests.

## Task Commits

Each task was committed atomically (TDD test then implementation):

1. **Task 1 RED** - `dc57d3f` (test): pin Story section, state classes and Scenario waiver
2. **Task 1 GREEN** - `96c27fc` (feat): carry Story section, state classes and Scenario waiver
3. **Task 2 RED** - `cd23e84` (test): pin compile-time validation for section, state classes and waiver
4. **Task 2 GREEN** - `55d0efb` (feat): fail closed on invalid Story section, state classes and waiver
5. **Task 3** - `7000ba3` (test): pin section grouping precedence and order

**Plan metadata:** committed after this SUMMARY (docs: complete plan)

## Files Created/Modified

- `lib/fablebook/story.ex` - New option keys, 15-class set, `state_classes/0`, fail-closed validation
- `lib/fablebook/catalog.ex` - `section`/`state_classes` on stories, `waiver` on scenarios, extended types
- `lib/fablebook/catalog_components.ex` - `entry_section/1` Story-first precedence used by `section_groups/1`
- `test/fablebook/catalog_test.exs` - End-to-end propagation, entry-section precedence, grouping order fixtures and tests
- `test/fablebook/story_test.exs` - Compile-diagnostic tests for the three new options and the state-class set

## Decisions Made

- **TDD task split:** Task 1 landed the model, propagation and grouping; Task 2 landed the fail-closed validation. The plan's Task 1 action described validation, but keeping it in Task 2 gave each `tdd="true"` task a genuine RED. The delivered behavior matches the plan's final state.
- **Story section precedence:** a nonempty binary wins; nil falls back to the declaration section, so fixture Stories and legacy components keep their existing groups.
- **Scenario waiver shape:** exactly `%{reason: nonempty}` with no extra keys, so a waiver cannot smuggle behavior.

## Deviations from Plan

None - the delivered behavior matches the plan. Task 2 owns the validation that the Task 1 action prose also mentioned; this is a commit-sequencing choice, not a behavior deviation.

## Issues Encountered

- A pre-existing flake in `test/fablebook/catalog_test.exs` ("source provenance stays the same...") can fail when it runs before any test that loads `Fablebook.Catalog`, because `function_exported?/3` does not load the module. It is untouched by this plan and recorded in `deferred-items.md` rather than fixed here.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Plan 28-02 can add citation enforcement on top of the story and scenario maps now carrying `section`, `state_classes` and `waiver`.
- Plans 28-03 and 28-04 can declare `section: "Operator console"` on the host Stories and rely on `entry_section/1` for sidebar grouping.

---
*Phase: 28-citation-enforcement-and-operator-state-set*
*Completed: 2026-12-21*

## Self-Check: PASSED

- SUMMARY.md exists at the phase directory.
- Commits `dc57d3f`, `96c27fc`, `cd23e84`, `55d0efb`, `7000ba3` are ancestors of HEAD.

