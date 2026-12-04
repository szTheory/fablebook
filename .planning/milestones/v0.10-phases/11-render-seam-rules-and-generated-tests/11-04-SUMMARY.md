---
phase: 11-render-seam-rules-and-generated-tests
plan: "04"
subsystem: testing
tags: [elixir, json, manifest, mix-task, determinism]

# Dependency graph
requires:
  - phase: 11-render-seam-rules-and-generated-tests
    provides: "Compiled Catalog, rule evaluation, and generated Scenario test fixtures from Plans 11-01 through 11-03"
provides:
  - "Deterministic index.json and components.json projections from a compiled Catalog"
  - "A development/test Mix task that writes or verifies the committed operator Manifest pair"
  - "Typed drift detection for missing, stale, or mixed Manifest files"
affects: [11-05-delivery-integration]

# Actuals (#2632)
actuals:
  tokens: 10199
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Serialize recursively ordered JSON objects while preserving authored declaration order where it is meaningful."
    - "Generate local evidence through a fixed development/test Mix task and compare committed output byte-for-byte without rewriting during checks."

key-files:
  created:
    - lib/fablebook/manifest.ex
    - test/fablebook/manifest_test.exs
    - hosts/operator/storybook/mix/tasks/fablebook.manifest.ex
    - hosts/operator/test/fixtures/manifest/index.json
    - hosts/operator/test/fixtures/manifest/components.json
  modified: []

key-decisions:
  - "Keep the Manifest local to the operator host and expose only a fixed dev/test Mix task, with no web route or public API."
  - "Represent unavailable source and documentation evidence explicitly, and never serialize absolute paths or request/session values."
  - "Treat concurrent writes to one shared destination as outside the command guarantee; drift checking detects a partial pair whose bytes differ."

patterns-established:
  - "Independent Manifest projections sort unordered identities and JSON keys, retain authored attr order, and produce newline-terminated stable bytes."
  - "Local output checks return typed drift evidence for each canonical filename and do not repair stale files."

requirements-completed: [MANIFEST-01, REG-01]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "Compiled Catalog entries project to deterministic index and component JSON with identity, render evidence, relative provenance, and explicit reflection gaps."
    requirement: MANIFEST-01
    verification:
      - kind: unit
        ref: "bin/lane core test test/fablebook/manifest_test.exs --warnings-as-errors (9 passed)"
        status: pass
      - kind: unit
        ref: "bin/lane floor test test/fablebook/manifest_test.exs --warnings-as-errors (9 passed)"
        status: pass
      - kind: other
        ref: "gsd_run check tdd-red-evidence .gsd/tdd-evidence/11-04/manifest-files-red.json and manifest-drift-red.json (both RED_EVIDENCE_OK)"
        status: pass
    human_judgment: false
  - id: D2
    description: "The operator Mix task regenerates the committed pair, verifies both files on both lanes, and rejects drift or unknown arguments without rewriting fixtures."
    requirement: MANIFEST-01
    verification:
      - kind: integration
        ref: "cd hosts/operator && MIX_ENV=test mix fablebook.manifest; repeated SHA-256 pair remained identical; mix fablebook.manifest --check reported current"
        status: pass
      - kind: integration
        ref: "cd hosts/operator && ASDF_ELIXIR_VERSION=1.18.5-otp-27 ASDF_ERLANG_VERSION=27.3.4.9 FABLEBOOK_FLOOR=1 MIX_ENV=test MIX_HOME=/private/tmp/fablebook-phase11-20261203/plan-11-03/task-2/floor-mix-home asdf exec mix fablebook.manifest --check reported current"
        status: pass
      - kind: integration
        ref: "mix fablebook.manifest --bogus exited nonzero and SHA-256 confirmed neither fixture changed"
        status: pass
    human_judgment: false

# Metrics
duration: 28min
completed: 2026-12-03
status: complete
---

# Phase 11 Plan 04: Local Manifest Summary

**A compiled Catalog now produces stable local Manifest files, and the operator Mix task detects stale output without rewriting it.**

## Performance

- **Duration:** 28 min
- **Started:** 2026-12-03T17:32:00-05:00
- **Completed:** 2026-12-03T18:00:25-05:00
- **Tasks:** 2
- **Files modified:** 5 implementation artifacts

## Accomplishments

- Added deterministic projections for `index.json` and `components.json`, preserving Scenario identity, render mode or evidence, relative source provenance, authored attr order, and explicit reflection gaps.
- Added `mix fablebook.manifest` to generate the operator's committed local fixtures and `mix fablebook.manifest --check` to compare both files exactly without changing stale output.
- Covered repeat, permutation, independent concurrent projection, unavailable provenance, missing/stale/mixed files, cleanup after write failure, and unknown CLI arguments.

## Task Commits

1. **Task 1: Project ordered Manifest bytes from a compiled Catalog** - `5c23a31` (feature)
2. **Task 2: Generate the local operator Manifest and reject stale files** - `5366549` (feature)

**Plan metadata:** recorded in the subsequent progress-state commit.

## Files Created/Modified

- `lib/fablebook/manifest.ex` - Pure deterministic projection, safe local writes, and exact-byte drift checks.
- `test/fablebook/manifest_test.exs` - Projection, determinism, error evidence, and writer coverage.
- `hosts/operator/storybook/mix/tasks/fablebook.manifest.ex` - Fixed-path development/test generation and check command.
- `hosts/operator/test/fixtures/manifest/index.json` - Generated Book, Story, Scenario, mode, citation, tag, and source evidence.
- `hosts/operator/test/fixtures/manifest/components.json` - Generated component contract and documentation evidence.

## Decisions Made

- Kept generation under the operator host's existing storybook task path and test fixture directory; no route or dependency was added.
- Returned drift status in a regular filename-to-status map so callers receive public evidence rather than internal ordered JSON structs.
- Reused the task-owned private Mix home for the floor host check, leaving shared caches untouched.

## Deviations from Plan

None - the planned output shapes, fixed task path, and drift behavior were implemented.

## Issues Encountered

- The first floor host invocation lacked Hex in the default Mix home. Reusing the existing task-owned private Mix home with Hex/rebar3 resolved setup, and the floor check passed.
- The negative drift test initially exposed internal ordered-object values in the error details. The public status map was corrected and the focused tests pass in both lanes.
- Plan 11-05 still owns the cross-consumer Bundle parity, focused browser check, production exclusion check, and final delivery receipts.

## User Setup Required

None - no external service configuration is required.

## Next Phase Readiness

Plan 11-04 is complete. Plan 11-05 can now compare the real failed-shipment Scenario across generated tests, Manifest, Bundle, Dispatcher Screen, and Journey, then verify the inner Canvas and production exclusion. Phase-level requirements remain open until the integration and delivery work passes.

## Self-Check: PASSED

- Both task commits are present on the Phase 11 branch, and all five implementation artifacts are included.
- The focused Manifest suite passes in core and floor (9 tests each); both host checks pass and repeat generation is byte-stable.
- The unknown-argument path exits nonzero without changing either committed fixture; formatting and `git diff --check` passed.
- The summary frontmatter includes both Plan 11-04 requirement IDs and each automated deliverable has passing evidence.

---
*Phase: 11-render-seam-rules-and-generated-tests*
*Completed: 2026-12-03*
