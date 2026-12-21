---
phase: 28-citation-enforcement-and-operator-state-set
plan: "02"
subsystem: catalog
tags: [citation-enforcement, coverage, canon, operator-migration]
requires:
  - phase: 28-citation-enforcement-and-operator-state-set
    provides: Story section, state_classes and Scenario waiver from Plan 01
provides:
  - ":broken_citation enforcement for persona and job citations"
  - "Catalog.coverage/2 with citation status, orphans, uncovered jobs and section coverage"
  - "Story waiver states: for state-class coverage"
  - "Migrated operator citations and regenerated recorded outputs"
affects: [28-03, 28-04, 28-05]

actuals:
  tokens: 12285
  tasks: 3
  commits: 8
  plan_head_before: 1bc8944abceda8264da52f914ef51ee4b2e11adf
  plan_head_after: 62b2f12

tech-stack:
  added: []
  patterns:
    - "Catalog-boundary citation resolution through Rules.resolve_citations/2 with both persona and job maps"
    - "Report-only coverage map with MapSet-backed orphan/uncovered lists and state_classes-ordered section lists"
    - "TDD per task: failing test commit then implementation commit"

key-files:
  created:
    - test/support/fablebook/catalog_citation_fixtures.ex
    - test/fablebook/catalog_citations_test.exs
    - test/fablebook/catalog_coverage_test.exs
  modified:
    - lib/fablebook/catalog.ex
    - lib/fablebook/story.ex
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/storybook/phase12_controls_demo.ex
    - hosts/operator/test/catalog_reload_test.exs
    - hosts/operator/test/fixtures/manifest/index.json
    - hosts/operator/test/fixtures/bundles/bulk_reassignment.md
    - hosts/operator/test/fixtures/bundles/bulk_reassignment.json

key-decisions:
  - "Citation enforcement runs in build_raw/2 after ensure_unique_ids/1 and before build_components/3, reusing Rules.resolve_citations/2 with both maps even when empty."
  - "A canon-less Book never resolves citations: coverage reports :not_run, so legacy fixture Books without a canon keep building."
  - "Missing citations warn while the canon has no persona, and fail once it has one; a Scenario waiver suppresses only this finding and is counted."
  - "Coverage findings are sorted by story, scenario, kind and id so the coverage map is equal for the same Stories in any order; build enforcement still scans traversal order for the first error."
  - "The no-persona fixture cites only job-dispatcher so uncovered_jobs stays empty; status is :warning because the canon has no persona."
  - "The two control-demo Screen Scenarios are waived as control fixtures, not product content; the reload-test probe citations migrate with the operator citations."

requirements-completed: [CANONCORE-04, CANONCORE-05]

coverage:
  - id: D1
    description: "A canon-backed Book whose Screen Scenario cites the canon builds with an ok citation status"
    requirement: CANONCORE-04
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_citations_test.exs#a canon-backed Book whose Screen Scenario cites the canon builds with an ok citation status"
        status: pass
    human_judgment: false
  - id: D2
    description: "A citation absent from the canon fails with named kind, id, story, scenario, file, line and fix details"
    requirement: CANONCORE-04
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_citations_test.exs#a citation absent from the canon fails with named broken-citation details"
        status: pass
    human_judgment: false
  - id: D3
    description: "A missing citation fails; a Scenario waiver suppresses it and is counted; a Story waiver does not"
    requirement: CANONCORE-04
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_citations_test.exs#a missing citation fails, a Scenario waiver suppresses it, and a Story waiver does not"
        status: pass
    human_judgment: false
  - id: D4
    description: "Canon-less Books are not-run; Pattern Scenarios are exempt; twin citations are ignored"
    requirement: CANONCORE-04
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_citations_test.exs#a canon-less Book is not-run, a Pattern Scenario is exempt and a twin is ignored"
        status: pass
    human_judgment: false
  - id: D5
    description: "A canon with no persona reports warning with empty orphan/uncovered lists and computed section coverage"
    requirement: CANONCORE-05
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_citations_test.exs#a canon with no persona reports warning and computed section coverage"
        status: pass
    human_judgment: false
  - id: D6
    description: "An empty canon fails a cited persona instead of passing the check"
    requirement: CANONCORE-04
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_citations_test.exs#an empty canon fails a cited persona instead of passing the check"
        status: pass
    human_judgment: false
  - id: D7
    description: "Coverage reports per-section applicable, covered, waived and gaps"
    requirement: CANONCORE-05
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#coverage reports per-section applicable, covered, waived and gaps"
        status: pass
    human_judgment: false
  - id: D8
    description: "Orphan personas and uncovered jobs are reported from the real canon"
    requirement: CANONCORE-05
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#orphan personas and uncovered jobs are reported from the real canon"
        status: pass
    human_judgment: false
  - id: D9
    description: "An empty canon warns with empty orphan and uncovered lists and computed sections"
    requirement: CANONCORE-05
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#an empty canon warns with empty orphan and uncovered lists and computed sections"
        status: pass
    human_judgment: false
  - id: D10
    description: "Coverage is UTF-8 safe, adjacency safe, order-independent and concurrency safe"
    requirement: CANONCORE-05
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#non-ASCII ids and section titles are valid UTF-8 and sort by binary"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#adjacent canon ids cannot double-count an orphan"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#coverage is equal when the same Stories are passed in reverse order"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_coverage_test.exs#concurrent builds return one distinct coverage map"
        status: pass
    human_judgment: false
  - id: D11
    description: "The operator Book compiles under enforcement with migrated citations and two Scenario waivers"
    requirement: CANONCORE-04
    verification:
      - kind: integration
        ref: "bin/verify_operator_host (47 tests; production verification passed)"
        status: pass
    human_judgment: false

duration: 16min
completed: 2026-12-21
status: complete
---

# Phase 28 Plan 02: Citation enforcement and coverage Summary

**Persona and job citations now resolve at the catalog boundary, missing citations fail with `:broken_citation`, coverage reports orphans, uncovered jobs and per-section gaps, and the operator host compiles under enforcement with migrated citations and regenerated recorded outputs.**

## Performance

- **Duration:** 16 min
- **Started:** 2026-12-21T06:39:35Z
- **Completed:** 2026-12-21T06:55:04Z
- **Tasks:** 3
- **Commits:** 8
- **Files changed:** 12

## Accomplishments

- `Fablebook.Catalog.build_raw/2` loads the persona and job id maps from the canon and resolves every persona/job citation through `Fablebook.Rules.resolve_citations/2`, failing the build with a rich `%Fablebook.Error{type: :broken_citation}` that names `kind`, `id`, `story_id`, `scenario_id`, `file`, `line` and a nonempty `fix`.
- An Area or Screen Scenario with no persona or job citation warns while the canon has no persona and fails with `details.issue: :missing_citation` once it does; a Scenario-level `waiver: %{reason: ...}` suppresses only that finding and is counted in `coverage.citations.waived`. Story waivers do not suppress it. Primitive and Pattern Scenarios are exempt and twin citations are ignored.
- A Book with no canon reports `coverage.citations.status == :not_run` and builds, so legacy fixture Books stay valid.
- `Catalog.coverage/2` returns `citations` (status, findings, waived), sorted `orphan_personas` and `uncovered_jobs`, and per-section `applicable`, `covered`, `waived` and `gaps` derived from Story `state_classes:`, Scenario `state:` and Story-waiver `states:`. Lists are UTF-8 safe, adjacency safe, order-independent and concurrency safe.
- `Fablebook.Story` accepts a Story waiver `%{reason: reason, states: states}` with a nonempty duplicate-free class list, and the plain waiver clause now rejects extra keys.
- The operator host migrates `ops-lead` to `persona-dispatcher` and `JOB-01`/`JOB-02` to `job-dispatcher`, groups `DispatcherRecovery` under `Operator console` with `[:happy, :error]`, and waives the two control-demo Screen Scenarios. `manifest/index.json` and the `bulk_reassignment` goldens are regenerated; `failed_shipment.md` is unchanged.

## Task Commits

Each task was committed atomically (TDD test then implementation):

1. **Task 1 RED** - `172742a` (test): pin citation resolution and coverage on a canon-backed Book
2. **Task 1 GREEN** - `42adb2d` (feat): resolve citations and compute coverage at the catalog boundary
3. **Task 2 RED** - `f627762` (test): pin the citation rule matrix and coverage edges
4. **Task 2 GREEN** - `4fd2df3` (feat): enforce missing citations, Scenario waivers and warning status
5. **Task 3 migration** - `87ac022` (feat): migrate operator citations and waive control fixtures
6. **Task 3 recorded outputs** - `1f20041` (test): regenerate operator recorded outputs after citation migration
7. **Formatting fix** - `9b544ca` (style): format a pre-existing long line in the Story test
8. **Credo fix** - `62b2f12` (style): order the test aliases for credo

**Plan metadata:** committed after this SUMMARY (docs: complete plan)

## Files Created/Modified

- `lib/fablebook/catalog.ex` - Citation enforcement in `build_raw/2`, `@doc false coverage/2`, coverage types, deterministic sorting, section/orphan computation
- `lib/fablebook/story.ex` - Story waiver `states:` validation and strict extra-key rejection
- `test/support/fablebook/catalog_citation_fixtures.ex` - Cited, broken, missing, waived, Story-waived, canon-less, pattern/twin and no-persona fixture Books
- `test/fablebook/catalog_citations_test.exs` - Rule matrix: ok, broken details, missing/waiver/Story-waiver, not-run, warning, no-gap-as-pass
- `test/fablebook/catalog_coverage_test.exs` - Sections, orphans/uncovered, empty canon, UTF-8, adjacency, order and concurrency
- `hosts/operator/storybook/operator_book.ex` - Migrated citations, `section` and `state_classes`
- `hosts/operator/storybook/phase12_controls_demo.ex` - Reasoned Scenario waivers
- `hosts/operator/test/catalog_reload_test.exs` - Migrated generated probe citations
- `hosts/operator/test/fixtures/manifest/index.json` - Regenerated with new citations and source lines
- `hosts/operator/test/fixtures/bundles/bulk_reassignment.{md,json}` - Regenerated citations and `scenario_source.line`
- `test/fablebook/story_test.exs` - Pre-existing formatter drift fixed (no behavior change)

## Decisions Made

- **Nil canon skips resolution entirely.** A Book without a canon reports `:not_run` and never resolves citations against empty maps, so `Fablebook.StoryTest.Book` and other canon-less fixtures keep building.
- **Warning is canon-level.** A canon with no persona reports `:warning` even when a Screen Scenario cites only a job; this matches CANONCORE-05's empty-canon truth and keeps `uncovered_jobs` honest.
- **Findings sorted for order independence.** `coverage.citations.findings` is sorted by story, scenario, kind and id so reversing the Stories yields an equal map; `build_coverage/2` still scans traversal order for the first error.
- **No gap-as-pass.** `Rules.resolve_citations/2` is always called with both persona and job maps, so an empty canon yields `:fail` (broken), never `:gap`; any `:gap` would still map to an error finding.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Migrated generated reload-test probe citations**
- **Found during:** Task 3
- **Issue:** `hosts/operator/test/catalog_reload_test.exs` writes probe Stories under `OperatorHost.Book` citing `operator`/`JOB-RELOAD` and `operator`/`JOB-SUBJECT-PROBE`, which are absent from the operator canon; enforcement would fail the compile-time catalog build during the reload test.
- **Fix:** Migrated the generated citations to `persona-dispatcher`/`job-dispatcher`.
- **Files modified:** `hosts/operator/test/catalog_reload_test.exs`
- **Commit:** `87ac022`

**2. [Rule 3 - Blocking] Fixed a pre-existing formatter drift**
- **Found during:** Task 3 verification (`mix ci`)
- **Issue:** `test/fablebook/story_test.exs` arrived unformatted from Plan 28-01 and failed `mix format --check-formatted`.
- **Fix:** Applied `mix format` (one wrapped tuple; no behavior change).
- **Files modified:** `test/fablebook/story_test.exs`
- **Commit:** `9b544ca`

**3. [Rule 3 - Blocking] Ordered test aliases for credo**
- **Found during:** Task 3 verification (`mix ci`)
- **Issue:** Credo strict rejected the alias group order in the two new test files.
- **Fix:** Reordered the aliases.
- **Files modified:** `test/fablebook/catalog_citations_test.exs`, `test/fablebook/catalog_coverage_test.exs`
- **Commit:** `62b2f12`

**4. [Rule 1 - Bug] Fixed right-associative list subtraction**
- **Found during:** Task 1 GREEN
- **Issue:** `applicable -- covered -- waived` parsed as `applicable -- (covered -- waived)`, leaving `:one` in `gaps`.
- **Fix:** Grouped as `(applicable -- covered) -- waived`.
- **Files modified:** `lib/fablebook/catalog.ex`
- **Commit:** `42adb2d`

**5. [Rule 1 - Bug] Added the missing `:status` key before map update**
- **Found during:** Task 2 GREEN
- **Issue:** `%{base | status: ...}` raised `KeyError` because `base` had no `:status` key, surfacing as `:invalid_scenario`.
- **Fix:** Seeded `status: nil` in the base finding.
- **Files modified:** `lib/fablebook/catalog.ex`
- **Commit:** `4fd2df3`

## Issues Encountered

- The no-persona fixture deletes only `persona-dispatcher.md` from the copied canon and has its Screen Scenario cite `job-dispatcher`, so `uncovered_jobs` stays empty while the canon-level `:warning` is exercised. Deleting only the persona file matches the plan action; the scenario cites the job to satisfy the empty-uncovered truth.
- The `bulk_reassignment` bundle task rejects the plan's relative `--out _build/operator_host/bundles/28-02` because the approved root is the repository `_build/operator_host/bundles`. Regenerated with an absolute path under that root; the committed fixtures are the copied outputs.

## Verification

| Check | Result |
|-------|--------|
| `mix test test/fablebook/catalog_citations_test.exs test/fablebook/catalog_coverage_test.exs --warnings-as-errors` | pass (13 tests) |
| `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check` | "Manifest is current" |
| `cd hosts/operator && MIX_ENV=test mix test test/generic_bundle_test.exs test/bundle_test.exs --warnings-as-errors` | pass (22 tests) |
| `git diff --exit-code -- hosts/operator/test/fixtures/bundles/failed_shipment.md` | unchanged |
| `cd hosts/operator && MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors` | pass (7 tests) |
| `mix ci` (root) | pass (1481 tests, 10 excluded) |
| `bin/verify_operator_host` | pass (47 tests; production verification passed) |

## Known Stubs

None.

## Threat Flags

None beyond the plan's threat model. Citation resolution uses exact string comparison against canon ids, never `String.to_atom`; no cache or network read; waivers suppress only the missing-citation finding.

## Next Phase Readiness

- Plans 28-03 and 28-04 can consume `catalog.coverage` for the coverage view and declare `section: "Operator console"` on the board Story; the operator section's `DispatcherRecovery` coverage currently has `gaps == []`.
- The board Story still has no `section:`/`state_classes:` and no `one` waiver; those land with the board's nine Scenarios.

---
*Phase: 28-citation-enforcement-and-operator-state-set*
*Completed: 2026-12-21*

## Self-Check: PASSED

- SUMMARY.md exists at the phase directory.
- All 8 plan commits are ancestors of HEAD.
- The three new test/fixture files exist.
