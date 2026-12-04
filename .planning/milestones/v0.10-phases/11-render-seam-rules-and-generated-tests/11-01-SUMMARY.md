---
phase: 11-render-seam-rules-and-generated-tests
plan: "01"
subsystem: ui
tags: [elixir, phoenix-liveview, heex, rendering, content-digest]

# Dependency graph
requires:
  - phase: 10-versioned-source-resolution
    provides: "Compiled Catalog and version-resolved Scenario entries used by the render path"
provides:
  - "Shared compiled Scenario rendering for Canvas and detached consumers"
  - "Typed unsupported-subject and renderer-failure outcomes with render-mode metadata"
  - "Deterministic content digest with explicit request-only metadata exclusions"
  - "Direct Screen and Journey host regression coverage for both authored Scenarios"
affects: [phase-11-render-seam-rules-and-generated-tests, catalog-rendering, canvas]

# Actuals (#2632)
actuals:
  tokens: 8516
  tasks: 3
  commits: 7

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Prepare compiled render inputs before rendering; defer arity-one HEEx until the render stage."
    - "Compare detached authored markup separately from an explicit request metadata map."

key-files:
  created:
    - test/fablebook/render_test.exs
  modified:
    - lib/fablebook/render.ex
    - lib/fablebook/book_live.ex
    - hosts/operator/test/catalog_ui_test.exs

key-decisions:
  - "Preserve the existing operator-data rendering call and direct BookLive raw scenario_result contract while routing resolved Catalog entries through the shared render seam."
  - "Keep request-only comparison fields in a separate metadata map; do not rewrite IDs or other values in authored markup."

patterns-established:
  - "Compiled Scenario presentation: normalize through Render.prepare/2, then render through Render.render_prepared/1 or Render.fragment/2."
  - "Comparison digest: hash detached markup and canonical metadata, excluding only allowlisted request-owned nonce, CSRF, generated-ID, and timestamp values."

requirements-completed: [RENDER-01, REG-01]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "The Canvas, detached renderer, and compatibility caller share the compiled Scenario render path while retaining the existing host shell."
    requirement: RENDER-01
    verification:
      - kind: unit
        ref: "bin/lane core test test/fablebook/render_test.exs test/fablebook/story_test.exs --warnings-as-errors (19 passed)"
        status: pass
      - kind: integration
        ref: "hosts/operator test/operator_host_test.exs and test/bundle_test.exs (35 passed)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Both compiled component forms produce safe fragments and distinct typed evidence outcomes; request metadata changes do not mask authored content changes."
    requirement: RENDER-01
    verification:
      - kind: unit
        ref: "test/fablebook/render_test.exs (covered arity-zero and arity-one forms, typed errors, request and authored digest mutations, repeat and parallel controls)"
        status: pass
      - kind: unit
        ref: "bin/lane floor test test/fablebook/render_test.exs test/fablebook/story_test.exs --warnings-as-errors (19 passed)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Both authored Screens render in the host Canvas, and the Journey retains its ordered rendered choices and named gaps."
    requirement: REG-01
    verification:
      - kind: automated_ui
        ref: "hosts/operator test/catalog_ui_test.exs (10 passed)"
        status: pass
      - kind: integration
        ref: "hosts/operator test/catalog_ui_test.exs, test/catalog_reload_test.exs, and test/operator_host_test.exs (38 passed)"
        status: pass
    human_judgment: false

# Metrics
duration: 31min
completed: 2026-12-03
status: complete
---

# Phase 11 Plan 01: Shared Compiled Scenario Rendering Summary

**Compiled Scenarios now render through one Canvas and detached path, with typed evidence boundaries and stable content comparison.**

## Performance

- **Duration:** 31 min
- **Started:** 2026-12-03T20:53:00Z
- **Completed:** 2026-12-03T21:24:07Z
- **Tasks:** 3
- **Files modified:** 4

## Accomplishments

- Added a compiled Catalog entry path alongside the existing operator-data compatibility call, sharing component rendering while preserving the Canvas LiveView shell and Bundle fragment behavior.
- Supported arity-zero attrs and slots plus deferred arity-one HEEx; exposed `:attrs_slots`, `:heex`, and `:unsupported` modes, with typed unsupported-subject and render-failure outcomes.
- Added a deterministic SHA-256 comparison digest. Its request-only allowlist is `nonce`, `csrf_token`, `generated_id`, and `timestamp` values in the separate request metadata map; authored markup and authored metadata remain digest-visible.
- Extended host coverage for the direct Screen URL and bulk reassignment state, one iframe per selection, and the five-step Journey with two rendered previews and three named gaps.

## Task Commits

Each task was committed atomically; TDD tasks have multiple commits:

1. **Task 1: Render the resolved failed shipment through Canvas and detached use** - `557bb28`, `e2c5db6`, `f60f4ac` (test, feature, test)
2. **Task 2: Extend rendering to both authored forms and comparable evidence** - `bbeaae9`, `7277383`, `f1efd83` (test, test, feature)
3. **Task 3: Check the direct Screen and separate Journey through the host** - `9d2038c` (test)

## Files Created/Modified

- `lib/fablebook/render.ex` - Compiled rendering stages, safe fragments, mode classification, and deterministic content digest.
- `lib/fablebook/book_live.ex` - Staged Canvas rendering and `data-render-mode` while retaining the host root and iframe pipeline.
- `test/fablebook/render_test.exs` - Both declaration forms, typed failures, markup and metadata sensitivity, and repeat/parallel digest controls.
- `hosts/operator/test/catalog_ui_test.exs` - Direct Screen and Journey behavior through the real host.

## Decisions Made

- Retained the existing operator-data call and direct `BookLive` `scenario_result` behavior for compatibility; resolved compiled entries use the new shared path.
- Kept detached authored markup separate from request metadata. A two-request host response inventory observed a CSRF meta value, CSP nonce header, and LiveView root/session/static values varying between requests; the authored `canvas-screen` ID stayed stable. No timestamp field appeared in those responses, so timestamp stability is covered through the explicit request metadata contract rather than claimed as an observed host field.

## Deviations from Plan

None. The compatibility behavior above preserves existing callers while completing the planned compiled-entry path.

## Issues Encountered

- An initial host-focused probe exposed existing direct `BookLive` tests that inspect raw Scenario data and raw `%Fablebook.Error{}` values. The staged Canvas path retains those values in `scenario_result`; the focused core, floor, and host suites then passed.

## Verification

- `bin/lane core test test/fablebook/render_test.exs test/fablebook/story_test.exs --warnings-as-errors` - 19 passed.
- `bin/lane floor test test/fablebook/render_test.exs test/fablebook/story_test.exs --warnings-as-errors` - 19 passed.
- `cd hosts/operator && env MIX_ENV=test mix test test/operator_host_test.exs test/bundle_test.exs --warnings-as-errors` - 35 passed.
- `cd hosts/operator && env MIX_ENV=test mix test test/catalog_ui_test.exs --warnings-as-errors` - 10 passed.
- `cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=test mix test test/catalog_ui_test.exs test/catalog_reload_test.exs test/operator_host_test.exs --warnings-as-errors` - 38 passed.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan 11-01 is ready for dependent Plan 11-02. The Canvas uses the shared renderer for both authored Scenarios, and focused root and host regressions pass.

---
*Phase: 11-render-seam-rules-and-generated-tests*
*Completed: 2026-12-03*
