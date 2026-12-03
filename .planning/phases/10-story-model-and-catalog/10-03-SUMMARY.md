---
phase: 10-story-model-and-catalog
plan: "03"
subsystem: component-info-compatibility
tags: [elixir, phoenix, liveview, reflection, compatibility]

# Dependency graph
requires:
  - phase: 10-01
    provides: connected Book Catalog reload and stable Story identity
  - phase: 10-02
    provides: typed Story declarations and safe Canvas rendering
provides:
  - Stable, normalized Phoenix component metadata through Fablebook.ComponentInfo
  - Declaration-backed candidate resolution and component-scoped fallback validation
  - Core, floor and isolated upstream LiveView contract coverage
affects: [10-04, 10-05]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "One adapter owns Phoenix component reflection; failures are tagged and sanitized at the reader boundary."
    - "The upstream compatibility host is disposable, locked by its generated mix.lock and bounded by timeouts."

requirements-completed: [CORE-05, COMPAT-01, REG-01]
status: complete
---

# Phase 10 Plan 03 — Stable ComponentInfo and compatibility contract

**ComponentInfo now provides ordered, declaration-backed metadata and safe fallback results, and its shared contract passes on core, floor, and an isolated LiveView-main host.**

## Accomplishments

- Moved production Phoenix component metadata access behind `Fablebook.ComponentInfo`; the renderer keeps its published operator contract and fixed bundle output.
- Normalized component attrs, slots, and nested slot attrs by declaration source order. Distinguish missing metadata, valid empty declarations, incompatible reflection, and reader failure without returning private exception terms.
- Added candidate precedence for present defaults, examples, then values, including explicit `false` and `nil`. Manual fallback data remains bounded, explicit, and keyed to one component identity; successful reflection never exposes fallback controls.
- Added an isolated compatibility runner that resolves LiveView `main` to a full SHA, installs the latest `phx_new`, copies the committed contract bytes, runs with sanitized credentials and private Mix/Hex/dependency/build/temp paths, checks the loaded source checkout, enforces an overall 30-minute cap, and removes its scratch tree.
- Kept the generated canary host narrow with Phoenix's `--no-dashboard` option. Its optional test-only LazyHTML dependency builds from its locked source inside the disposable host, avoiding a stalled precompiled-artifact download.

## Verification

- ComponentInfo contract: 8 tests passed in core, 8 in floor, and 8 in the isolated upstream host.
- Operator host/reload/bundle regression suites: 39 tests passed in core and 39 on floor. Production-boundary checks passed in both lanes.
- CI-shape contract: 71 checks passed. `bash -n`, focused formatting, and `git diff --check` passed.
- The final canary ran candidate `77adf4afa456595d2683004c22e54626ce4466ae` with LiveView checkout `2dd7db68925b48cbb2f15accd2af179d266aa719`, latest `phx_new` 1.8.17, and Elixir 1.20.4 / OTP 29.1.2. The executing test verifies the framework version floor and that the loaded `Phoenix.Component` BEAM comes from the isolated compiled LiveView app.
- All four repository lockfiles matched their pre-canary SHA-256 values; each canary attempt's private scratch tree was removed. Root dependencies and lockfiles remain unchanged.

## Issues Encountered and Resolutions

- The first canary attempt stalled in `elixir_make` while downloading LazyHTML's optional precompiled NIF. A bounded direct transfer showed the artifact was reachable; the Mix `:httpc` request remained open without progress. The runner now has per-command and overall time limits, kills only its own subprocess group on timeout, and makes its read-only candidate copy removable during cleanup. The isolated test host compiles the locked LazyHTML source instead of relying on that download.
- The first source-build run reached Phoenix LiveDashboard, an unused generated-host dependency, and failed because the generated host did not provide the Dashboard's `phoenix.js` asset. The generator now uses its supported `--no-dashboard` option.
- The canary correctly loaded `Phoenix.Component` from the compiled dependency app's `ebin`, rather than the Git source directory. The shared test now checks that compiled app path while independently verifying the checked-out LiveView SHA.

These adjustments are confined to the temporary compatibility runner and its test assertion; product dependencies, runtime code, and public contracts did not change as a result.

## Task Commits

- `8c3f4fc` — ComponentInfo adapter, contract, and canary foundation.
- `3fbe0ac`, `5355cd2`, `40d6d50` — bounded canary execution, cleanup, isolated build root, and generated host scope.
- `77adf4a` — verify the compiled LiveView module path in the shared contract.

## Next Plan Readiness

Plan 10-03 is complete. Proceed to Plan 10-04, which integrates the ordered Catalog into the Book UI and requires fresh local browser evidence. Keep the guard, security, local `act` no-retry, no-release, and no-deployment stops unchanged.

---
*Phase: 10-story-model-and-catalog*
*Completed: 2026-12-02*
