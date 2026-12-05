---
phase: 12-controls-and-url-state
plan: 02
subsystem: url-state
tags: [elixir, phoenix-liveview, url, browser-history, validation]

# Dependency graph
requires:
  - phase: 12
    plan: 01
    provides: Typed Scenario controls and the Inspector's accepted override state
provides:
  - Canonical fixed-key URL codec for Scenario overrides and view state
  - Exact raw and decoded 2 KiB override limits with atomic rejection
  - LiveView history policy, reload restoration, and URL recovery behavior
affects: [12-03, 12-04]

# Actuals
actuals:
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Decode URL key/value pairs before collapsing them so duplicates remain detectable.
    - Validate every URL override into temporary state and apply only a complete accepted map.
    - Push the first accepted typed edit in a burst and replace later edits until blur.

key-files:
  created:
    - test/fablebook/url_state_test.exs
    - hosts/operator/test/controls_url_test.exs
  modified:
    - lib/fablebook/controls/cast.ex
    - lib/fablebook/url_state.ex
    - lib/fablebook/book_live.ex

key-decisions:
  - "Keep scenario/view route identity while sorting encoded state keys deterministically."
  - "When a view-state URL value is invalid, Restore clears all URL state; when only `o` is invalid, Restore preserves valid view settings."

requirements-completed: [CTRL-03]

# Coverage metadata
coverage:
  - id: U1
    description: "Round-trip the selected Scenario identity, all fixed URL keys, and exact typed overrides."
    requirement: CTRL-03
    verification:
      - kind: unit
        ref: "MIX_ENV=test mix test test/fablebook/controls/cast_test.exs test/fablebook/url_state_test.exs"
        status: pass
    human_judgment: false
  - id: U2
    description: "Accept 2048-byte raw and decoded override payloads; reject 2049 bytes, duplicates, malformed values, and partial maps."
    requirement: CTRL-03
    verification:
      - kind: unit
        ref: "test/fablebook/url_state_test.exs"
        status: pass
    human_judgment: false
  - id: U3
    description: "Restore URL state through connected LiveView reload, patch navigation, Back/Forward patches, edit history, and invalid-state recovery."
    requirement: CTRL-03
    verification:
      - kind: integration
        ref: "env MIX_ENV=test mix test test/controls_url_test.exs test/controls_control_test.exs test/controls_tracer_test.exs test/catalog_ui_test.exs test/catalog_reload_test.exs"
        status: pass
    human_judgment: false
  - id: U4
    description: "Render hostile URL-derived text as escaped Canvas content."
    requirement: SEC-01
    verification:
      - kind: integration
        ref: "hosts/operator/test/controls_url_test.exs"
        status: pass
    human_judgment: false

# Metrics
duration: not reconstructed across resumed sessions
completed: 2026-12-04
status: complete
---

# Phase 12 Plan 02: URL State and History Summary

**Canonical URL state now restores the selected Scenario, typed overrides, and validated view settings through reload and LiveView navigation.**

## Performance

- **Duration:** Not reconstructed across resumed sessions.
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- Added fixed-key validation and deterministic URL encoding for `o`, `vw`, `frame`, `scheme`, `theme`, `direction`, `dir`, `locale`, `motion`, `zoom`, `twin`, and `check`.
- Enforced 2048-byte limits on both raw encoded `o` and decoded override payloads, with tests for exact acceptance and rejection boundaries.
- Kept malformed or oversized overrides in the visible URL while rendering the selected Scenario at its base values with the approved Restore action.
- Preserved valid view settings when restoring an invalid `o`; invalid view state uses Restore to clear all URL state.
- Added connected coverage for URL reload, Back/Forward patch restoration, text burst push/replace behavior, discrete history steps, Restore, and escaped Canvas output.

## Task Commits

1. **Task 12-02-T1: Complete the canonical URL codec and its bounded properties** — `7c2c182` (`feat(12-02): complete canonical URL codec`)
2. **Task 12-02-T2: Integrate exact URL history and atomic override recovery** — `8813b3f` (`feat(12-02): integrate URL history and restore`)

## Verification

- `mix test test/fablebook/controls/cast_test.exs test/fablebook/url_state_test.exs` — 14 passed.
- In `hosts/operator`, `env MIX_ENV=test mix test test/controls_url_test.exs test/controls_control_test.exs test/controls_tracer_test.exs test/catalog_ui_test.exs test/catalog_reload_test.exs` — 29 passed.
- `git diff --check` and `mix format --check-formatted` on all changed Elixir files passed.

## Decisions Made

- Canonical state retains only the approved route keys and fixed URL vocabulary; keys serialize in sorted order.
- A malformed `o` does not discard otherwise valid view state. Restore removes `o` and keeps the current view settings. Invalid view state is cleared together with `o`.
- LiveView tests verify push versus replace instructions and simulate Back/Forward by patching back to previously accepted URLs. A browser viewport review remains a Phase 12 UAT backstop.

## Deviations from Plan

- Added `Cast.decode_value/3` so URL numbers and other typed values must cast and re-encode to the same canonical representation.
- Used connected LiveView tests to exercise browser-history patch policy. The current browser automation hosts remain unavailable for a rendered viewport review, already recorded as a separate Phase 12 backstop.

## Next Plan Readiness

- Plan 12-03 is ready to add the fixed safe Draft Scenario serializer and clipboard interaction.
- SEC-01 remains pending until Plan 12-04 adds arbitrary-input, atom-invariance, Credo contract, and mutation-floor evidence. Existing security and delivery stops remain unchanged.

---
*Phase: 12-controls-and-url-state*
*Completed: 2026-12-04*
