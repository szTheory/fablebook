---
phase: 10-story-model-and-catalog
plan: "01"
subsystem: catalog
tags: [elixir, phoenix-liveview, reload, catalog, performance]

# Dependency graph
requires:
  - phase: 8
    provides: delivered operator Book and stable navigation baseline
  - phase: 9
    provides: fixed bundle and renderer compatibility baseline
provides:
  - Connected Book Catalog refresh after accepted Story compilation changes
  - Namespaced deterministic Story identity and encoded direct routes
  - Catalog timing and zero-Elixir.Code trace gates
  - Operator-host core/floor test client dependency boundary
affects: [10-02, 10-03, 10-04, 10-05]

# Actuals (#2632)
actuals:
  tokens: 28230
  tasks: 3
  commits: 0

# Tech tracking
tech-stack:
  added: ["LazyHTML 0.1.16 (operator-host test only)", "cc_precompiler 0.1.11", "elixir_make 0.10.1", "fine 0.2.0"]
  patterns: ["BookLive holds and reuses one Catalog across route patches", "Dev compiler completion validates changed membership before PubSub notification"]

key-files:
  created:
    - hosts/operator/test/catalog_reload_test.exs
    - test/fablebook/catalog_test.exs
    - test/fablebook/catalog_performance_test.exs
    - test/support/fablebook/catalog_fixtures.ex
    - hosts/operator/mix.floor.lock
    - docs/adr/0028-operator-liveview-test-client.md
  modified:
    - lib/fablebook/catalog.ex
    - lib/fablebook/book_live.ex
    - hosts/operator/lib/operator_host.ex
    - hosts/operator/mix.exs
    - hosts/operator/config/config.exs
    - hosts/operator/storybook/operator_book.ex
    - bin/verify_operator_host_prod

key-decisions:
  - "Keep LazyHTML and its build closure in operator-host test-only core/floor locks; root locks and runtime dependencies remain unchanged."
  - "Publish reload only after successful final compiler output, changed membership/digests, and candidate Catalog validation."
  - "Compile-time exclude BookReload when development routes are disabled."

requirements-completed: [CORE-04, PERF-01, REG-01]

coverage:
  - id: D1
    description: "A connected Book discovers accepted Story additions and removals while preserving its LiveView process, direct URL, and surviving navigation."
    requirement: CORE-04
    verification:
      - kind: integration
        ref: "hosts/operator/test/catalog_reload_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Catalog identity, ordering, route encoding, measured build cost, and zero-Code-call behavior meet the Plan 10-01 contracts."
    requirement: PERF-01
    verification:
      - kind: unit
        ref: "test/fablebook/catalog_test.exs"
        status: pass
      - kind: unit
        ref: "test/fablebook/catalog_performance_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "Existing operator and fixed-bundle behavior remains usable, with development reload code excluded from production."
    requirement: REG-01
    verification:
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs; hosts/operator/test/operator_host_test.exs"
        status: pass
      - kind: other
        ref: "bin/verify_operator_host_prod"
        status: pass
    human_judgment: false

# Metrics
duration: "not reconstructed; execution spanned an interrupted and resumed session"
completed: 2026-12-01
status: complete
---

# Phase 10 Plan 01 — Connected Book Catalog reloads validated Story changes

**A connected operator Book now refreshes its deterministic Catalog after a validated Story change while retaining its LiveView and direct route.**

## Performance

- **Duration:** Not reconstructed across the interrupted/resumed sessions.
- **Started:** Not recorded.
- **Completed:** 2026-12-01 (America/New_York).
- **Tasks:** 3.
- **Files modified:** See the files list below; all work remains local and uncommitted.

## Accomplishments

- Connected BookLive instances refresh exactly once for accepted changed Story membership, retain selected URLs through nested route encoding and removal, and avoid rebuilding for route patches, no-op, failed, rejected, duplicate, or withheld events.
- Catalog discovery resolves qualified Story identities deterministically and passes the measured 500/5,000 Scenario scaling and zero `Elixir.Code` trace gates in core and floor.
- Existing host/bundle regressions and the production exclusion contract pass in both locked lanes; development reload code is absent from production.

## Verification

- Root core and floor Catalog tests: 6/6 each. The 5,000-Scenario median was 1,161µs core and 1,200µs floor; the 5,000/500 ratios were 11.73 and 9.16. Both traces recorded zero `Elixir.Code` calls and detected the positive control.
- Operator reload plus bundle/host suites: 34/34 each in core and floor, with warnings treated as errors.
- `bin/verify_operator_host_prod`, touched-file formatting, `bash -n bin/verify_operator_host_prod`, `git diff --check`, and the Phase 10 execute preflight passed.
- Root `mix.lock` and `mix.floor.lock` remain unchanged. Host dependency deltas are the approved test-only LazyHTML package and its three required build dependencies; Phoenix/LiveView pins did not change.

## Task Commits

No commits were made; Plan 10-01 remains an uncommitted local candidate on `phase/10-story-model-and-catalog`.

## Decisions Made

- Use Phoenix's documented `LiveViewTest.live/1` client with owner-approved LazyHTML scoped to the operator-host test environment.
- Run the host floor lane against `hosts/operator/mix.floor.lock`, leaving the root floor evidence lock untouched.
- Keep the existing floor advisories for LiveView 1.2.9 and Plug 1.20.3 recorded; their pins and SEC-01/SEC-04 pending statuses are unchanged.

## Deviations from Plan

### Auto-fixed Issues

**1. Added a durable production-boundary assertion for the reload helper.**

- **Found during:** Plan 10-01 integration closure.
- **Issue:** The planned production check did not explicitly assert that the new compiler reload helper is absent from production.
- **Fix:** Added the assertion to `bin/verify_operator_host_prod` and the file to Plan 10-01's modified-file list.
- **Verification:** `bin/verify_operator_host_prod` passed after the helper became compile-time excluded when development routes are disabled.

**Total deviations:** 1 auto-fixed (production-boundary assertion).
**Impact on plan:** Makes the planned production exclusion directly verifiable; no scope expansion.

## Issues Encountered

The initial documented ChannelTest path terminated the connected process, and the documented LiveView test client initially lacked its optional DOM parser. The historical attempts remain in the initial stop and public-client receipts. After the approved test-only dependency change, the connected client and checked-in reload integration passed in both toolchain lanes.

## User Setup Required

None.

## Next Phase Readiness

Plan 10-02 is eligible and is the next reviewed plan. The `PERF-01 / unclassified` fallback assumption remains open for Phase 10 verification alongside the measured timing/trace results. Plans 10-03 through 10-05 remain unexecuted; Phase 10 is not complete. Preserve the open guard aggregate, blocked Walking Skeleton, unauthorized guard implementation, denied/unconsumed R9, pending SEC-01/SEC-04, and local `act` no-retry stop. No release or deployment is included.

---
*Phase: 10-story-model-and-catalog*
*Completed: 2026-12-01*
