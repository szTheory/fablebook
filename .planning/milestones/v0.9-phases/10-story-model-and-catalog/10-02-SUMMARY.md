---
phase: 10-story-model-and-catalog
plan: "02"
subsystem: story-model
tags: [elixir, mix-compiler, phoenix-liveview, heex, catalog]

# Dependency graph
requires:
  - phase: 10-01
    provides: connected Book Catalog reload and stable Story identity
provides:
  - Typed Story declarations with source-located validation
  - Book-scoped Story ownership and Page-only Book support
  - Safe Canvas rendering for data and captured HEEx slot content
affects: [10-03, 10-04, 10-05]

# Actuals (#2632)
actuals:
  tokens: "not reconstructed from overlapping uncommitted plan diffs"
  tasks: 3
  commits: 0

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Compile-time Story metadata is validated before it enters Catalog discovery."
    - "Plain text uses LiveView escaping; rich content crosses one typed slot adapter."
    - "Phoenix CodeReloader is exercised through ConnTest with the endpoint server disabled."

key-files:
  created:
    - lib/mix/tasks/compile.fablebook.ex
    - lib/fablebook/render/slots.ex
    - test/fablebook/story_test.exs
  modified:
    - lib/fablebook/story.ex
    - lib/fablebook/error.ex
    - lib/fablebook/catalog.ex
    - lib/fablebook/book_live.ex
    - hosts/operator/mix.exs
    - hosts/operator/config/config.exs
    - hosts/operator/storybook/operator_book.ex
    - hosts/operator/test/catalog_reload_test.exs
    - hosts/operator/test/operator_host_test.exs

key-decisions:
  - "Story state classes are closed to the existing Glossary vocabulary; fixture values were migrated to :error and :happy."
  - "Reflection and rendering inputs remain explicit and declaration-backed; Fablebook does not infer author values."
  - "The test endpoint enables Phoenix CodeReloader while server:false remains in force, so requests exercise reload without an HTTP listener."
  - "The existing standard Phoenix CodeReloader Mix listener runs only in dev/test."

requirements-completed: [CORE-01, CORE-02, CORE-03, CORE-07, TEL-03, REG-01]

coverage:
  - id: D1
    description: "Typed Story and Scenario declarations validate subject, tier, citation shape, ownership and duplicate claims with source-located corrections; Page-only Books remain valid."
    requirement: CORE-01
    verification:
      - kind: unit
        ref: "test/fablebook/story_test.exs"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/catalog_reload_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Data and template Scenarios render safely through Canvas, with escaped plain text and ordered rich slots."
    requirement: CORE-02
    verification:
      - kind: unit
        ref: "test/fablebook/story_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "The delivered host and fixed bundle remain compatible and the production boundary still excludes development Story/reload behavior."
    requirement: REG-01
    verification:
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs; hosts/operator/test/operator_host_test.exs"
        status: pass
      - kind: other
        ref: "bin/verify_operator_host_prod (core and floor)"
        status: pass
    human_judgment: false

# Metrics
duration: "not reconstructed across interrupted and resumed sessions"
completed: 2026-12-02
status: complete
---

# Phase 10 Plan 02 — Typed Stories compile and render safely

**Typed Stories now compile with deterministic ownership checks, preserve Page-only Books, and render through Canvas with safe text and rich slots.**

## Performance

- **Duration:** Not reconstructed across the interrupted/resumed sessions.
- **Started:** Not recorded.
- **Completed:** 2026-12-02.
- **Tasks:** 3.
- **Files modified:** The source, fixture, host and test files listed above; planning evidence is maintained separately.

## Accomplishments

- Story declarations validate their subject, tier, Scenario functions, citation shape, state vocabulary and ownership at compile time, with deterministic diagnostics tied to source locations.
- Catalog accepts Page-only Books and keeps Pages separate from Stories; conflicting component or canonical ID ownership is rejected before publishing a reload.
- Canvas safely escapes plain text and renders explicitly captured HEEx content through the slot adapter; invalid Scenario results remain typed errors.
- The reload integration test now drives Phoenix's public CodeReloader plug through ConnTest while `server: false` remains configured.

## Verification

- Root Story, Catalog and performance contracts passed in both core and floor: 16 tests per lane. The measured 5,000/500 Catalog timing ratios were 11.23 (core) and 11.67 (floor); both traces detected the positive control and recorded no `Elixir.Code` calls.
- Operator reload, bundle and host suites passed with warnings treated as errors: 39 tests in core and 39 on floor.
- `bin/verify_operator_host_prod` passed in core and floor. The fixed operator IDs match across dev/test, and the production host excludes development routes and reload code.
- `mix deps.get --check-locked` passed for the operator host in both lanes. Root locks remain unchanged; the only dependency addition is the previously approved test-only LazyHTML host dependency and its host-scoped lock entries.
- Root and host formatting checks, `git diff --check`, and `bin/planning_health --stage execute --phase 10` passed.

## Task Commits

No task-level commits were created. Plan 10-01 and Plan 10-02 changes are still a shared local candidate on `phase/10-story-model-and-catalog`; no task commit hashes are claimed.

## Decisions Made

- State classes use the closed Glossary vocabulary so invalid tags fail at declaration time; existing fixture tags were corrected to `:error` and `:happy`.
- Test requests use Phoenix's CodeReloader path with `server: false`, preserving the no-listener boundary. The standard Mix listener is included in dev/test only.
- The already-approved LazyHTML test dependency remains isolated to the operator host; both root dependency locks and Phoenix/LiveView pins remain unchanged.

## Deviations from Plan

### Correctness and test-boundary refinements

- Review found malformed non-list state declarations and state atoms outside the closed vocabulary were accepted; both now produce source-located corrections.
- Review found rich-slot capture failures could escape the typed error path and the macro injection budget counted AST forms rather than rendered lines; both boundaries were corrected and covered by tests.
- A disposable Mix fixture now runs the actual `mix compile` command twice with duplicate Story sources swapped between filenames. The in-host contract separately asserts the exact deterministic owner diagnostics.
- The public request-triggered reloader path is exercised over ConnTest. This closes the earlier test gap without enabling an HTTP server.

**Impact:** These changes strengthen the planned validation boundaries; they do not expand product scope.

## Issues Encountered

The prior request-triggered reloader test had only invoked Mix compilation directly. Enabling Phoenix CodeReloader in test and registering its standard Mix listener provided the planned public request path while keeping the endpoint server disabled. Core, floor and production-boundary checks passed afterward.

## User Setup Required

None.

## Next Phase Readiness

Plan 10-02 is complete. Proceed to Plan 10-03, which centralizes Phoenix component metadata reads, preserves the fixed bundle contract, and runs one isolated LiveView-main compatibility canary. Keep the guard, security, local `act` no-retry, no-release and no-deployment stops unchanged.

---
*Phase: 10-story-model-and-catalog*
*Completed: 2026-12-02*
