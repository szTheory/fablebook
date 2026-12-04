---
phase: 11-render-seam-rules-and-generated-tests
plan: "02"
subsystem: testing
tags: [elixir, phoenix, exunit, rules, provenance]

# Dependency graph
requires:
  - phase: 11-render-seam-rules-and-generated-tests
    provides: "Shared compiled Scenario rendering from Plan 11-01"
provides:
  - "Compiled Story and Scenario declaration metadata and source provenance in resolved Catalog rows"
  - "Checked project-relative source locations with typed evidence gaps"
  - "Bounded Scenario rule evaluation for situations, declared inputs, citations, and visible placeholder copy"
  - "Strict, Draft, and exact-target Waiver policy with evidence status separate from severity"
affects: [11-03-generated-tests, 11-04-local-manifest, 11-05-delivery-integration]

# Actuals (#2632)
actuals:
  tokens: 11121
  tasks: 3
  commits: 4

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Preserve compiled declaration metadata in Catalog rows and project source paths only through an explicit root-aware helper."
    - "Keep rule evidence status independent from strict, Draft, or Waiver severity."
    - "Use only caller-supplied local citation maps; missing authority remains an evidence gap."

key-files:
  created:
    - lib/fablebook/rules.ex
    - test/fablebook/rules_test.exs
  modified:
    - lib/fablebook/catalog.ex
    - test/fablebook/catalog_test.exs

key-decisions:
  - "Resolve citation references only against explicit local records keyed by citation kind and ID; the evaluator performs no network lookups."
  - "Use a bounded, purpose-specific rendered-text scan that excludes markup attributes, comments, and script/style content; oversized markup is an evidence gap."
  - "An early rule error can be waived or downgraded, but unrun rendering and copy checks remain gaps and cannot produce an overall pass."

patterns-established:
  - "Catalog provenance: compiled rows retain original source metadata; Catalog.relative_source/2 returns a safe relative file and positive line or a path-free evidence error."
  - "Rule findings carry stable string IDs, evidence status, severity, typed errors, and applied Waiver details."
  - "A Waiver requires one recognized rule ID, one exact Story or Scenario target, and a nonblank reason; malformed or repeated options are ignored and reported."

requirements-completed: [RULE-01, TEST-01, MANIFEST-01]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "Resolved Catalog rows retain Story controls and Waiver declarations, Scenario state/tags/citation IDs, and compiled source locations."
    requirement: MANIFEST-01
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#compiled Story and Scenario declarations retain metadata and source locations"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_test.exs#source provenance stays the same under distinct compile roots and rejects unsafe paths"
        status: pass
    human_judgment: false
  - id: D2
    description: "The rule evaluator checks the required situation first, validates declared inputs and citations before the subject renders, and returns visible markup or an explicit nonpassing evidence gap."
    requirement: RULE-01
    verification:
      - kind: unit
        ref: "test/fablebook/rules_test.exs (11 focused evaluator and policy tests)"
        status: pass
      - kind: unit
        ref: "bin/lane core test test/fablebook/catalog_test.exs test/fablebook/rules_test.exs test/fablebook/story_test.exs --warnings-as-errors (30 passed)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Strict, Draft, and reasoned exact-target Waivers preserve rule identity and cannot convert unsupported rendering, missing sources, crashes, or unreached checks into a pass."
    requirement: RULE-01
    verification:
      - kind: unit
        ref: "bin/lane floor test test/fablebook/catalog_test.exs test/fablebook/rules_test.exs test/fablebook/story_test.exs --warnings-as-errors (30 passed)"
        status: pass
      - kind: unit
        ref: "gsd_run check tdd-red-evidence .gsd/tdd-evidence/11-02/incomplete-waiver-red.json (RED_EVIDENCE_OK before the gap fix; focused test passed after the fix)"
        status: pass
    human_judgment: false

# Metrics
duration: 23min
completed: 2026-12-03
status: complete
---

# Phase 11 Plan 02: Catalog Evidence and Strict Rules Summary

**Compiled declaration evidence now feeds bounded rules whose strictness and Waivers cannot hide missing render proof.**

## Performance

- **Duration:** 23 min
- **Started:** 2026-12-03T21:27:00Z
- **Completed:** 2026-12-03T21:49:51Z
- **Tasks:** 3
- **Files modified:** 4

## Accomplishments

- Catalog Story rows preserve controls, the existing Story-level Waiver, and compiled source; Scenario rows preserve state, tags, source, and normalized persona/job/twin IDs.
- Added `Catalog.relative_source/2`, which returns project-relative file and line data only when source paths are absolute, contained, and traversal-free. Errors do not include source paths.
- Added four stable Rules IDs for required situation, declared component inputs, citation resolution, and visible placeholder copy. Required situations and bad inputs/citations stop before rendering the subject.
- Added strict errors, Draft warnings, and exact Story/Scenario Waivers. Evidence status remains visible when severity changes; unsupported subjects, crashes, missing authority, and unreached copy checks remain gaps.
- Added a bounded copy check over rendered visible text; it ignores attributes, comments, scripts, and styles, and reports markup above 256 KiB as unavailable evidence.

## Task Commits

1. **Task 1: Carry declaration metadata and relative source identity through the Catalog** - `5bb7df0` (feature)
2. **Task 2: Evaluate the four staged rules against actual declarations and evidence** - `b6774a0` (feature)
3. **Task 3: Report strict, Draft and scoped Waiver outcomes** - `4ace9d2` (feature), `09fcfe8` (fix: keep waived early failures nonpassing until render evidence exists)

**Plan metadata:** recorded in the subsequent progress-state commit.

## Files Created/Modified

- `lib/fablebook/catalog.ex` - Authored metadata, normalized citation IDs, compiled source, and path-safe relative provenance.
- `test/fablebook/catalog_test.exs` - Metadata preservation and path containment checks across distinct roots.
- `lib/fablebook/rules.ex` - Situation/input/citation/copy rules, typed evidence results, local resolution, and scoped policy handling.
- `test/fablebook/rules_test.exs` - Failure ordering, attr/slot validation, citation outcomes, hidden versus visible copy, Draft, Waiver, and evidence-gap controls.

## Decisions Made

- Citation resolution uses explicit local authority maps keyed by fixed citation kinds and authored IDs. The evaluator does not fetch records from a network or convert input into atoms.
- The placeholder check is specific and bounded: a quote-aware tag scan removes attributes, comments, and hidden script/style blocks; markup over 256 KiB is an evidence gap.
- Waiving or downgrading an early failure does not mark the evaluation as passing when rendering and visible-copy checks were not reached.

## Deviations from Plan

None. The extra regression commit enforces the plan's requirement that missing evidence never passes.

## Issues Encountered

- A negative control found that a matching Waiver on an early input failure could otherwise yield a passing verdict while no content had rendered. Added an explicit `visible_placeholder_copy` gap for checks not reached and verified the failure before the fix; the fix keeps the waived finding visible and the overall result nonpassing.

## Verification

- `bin/lane core mix format --check-formatted lib/fablebook/catalog.ex lib/fablebook/rules.ex test/fablebook/catalog_test.exs test/fablebook/rules_test.exs` - passed.
- `bin/lane core test test/fablebook/catalog_test.exs test/fablebook/rules_test.exs test/fablebook/story_test.exs --warnings-as-errors` - 30 passed.
- `bin/lane floor test test/fablebook/catalog_test.exs test/fablebook/rules_test.exs test/fablebook/story_test.exs --warnings-as-errors` - 30 passed.
- TDD RED records for Catalog metadata, Rules evaluation, strict/Draft/Waiver policy, and the early-Waiver gap control were classified `RED_EVIDENCE_OK`; the corresponding final focused checks passed.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 11-02 is ready for dependent Plans 11-03 and 11-04. Catalog metadata, rule findings, local citation resolution, and exact-target Waivers are available to the generated-test and Manifest consumers.

---
*Phase: 11-render-seam-rules-and-generated-tests*
*Completed: 2026-12-03*
