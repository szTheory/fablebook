---
phase: 12-controls-and-url-state
plan: 01
subsystem: ui
tags: [elixir, phoenix-liveview, controls, url-state, accessibility]

# Dependency graph
requires:
  - phase: 11
    provides: Compiled Story and Scenario declarations with a shared Canvas render path
provides:
  - Typed Cast validation for boolean, integer, float, string, declared select, and compiled preset controls
  - Selected Scenario Inspector markup with invalid-draft separation and restore state
  - Typed override encoding and atomic malformed/oversized URL decoding foundation
  - Connected operator controls fixtures and responsive Inspector styles
affects: [12-02, 12-03, 12-04]

# Actuals (#2632) — estimated from 67,454 changed diff characters at chars/4.
actuals:
  tokens: 16864
  tasks: 2
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Resolve submitted control names by binary comparison against compiled declarations.
    - Keep invalid draft strings separate from accepted typed overrides.

key-files:
  created:
    - lib/fablebook/controls/cast.ex
    - lib/fablebook/url_state.ex
    - hosts/operator/storybook/phase12_controls_demo.ex
    - hosts/operator/test/controls_control_test.exs
  modified:
    - lib/fablebook/book_live.ex
    - hosts/operator/priv/static/assets/app.css
    - hosts/operator/priv/static/assets/app.js
    - test/fablebook/controls/cast_test.exs
    - hosts/operator/test/controls_tracer_test.exs
    - hosts/operator/test/catalog_ui_test.exs

key-decisions:
  - "Keep the existing Dispatcher Scenario first in the real operator Book; add the complete controls demonstration after it."
  - "Compare the invalid-state Canvas URL to the last accepted Canvas URL instead of relying on encoded HTML query text."

patterns-established:
  - "Only compiled declarations produce Inspector fields or accepted control values."
  - "Strings, numbers, booleans, selects, and presets share one closed typed Cast boundary."

requirements-completed: [CTRL-01, CTRL-03]

# Coverage metadata — the responsive browser review remains a human backstop.
coverage:
  - id: D1
    description: "Validate all six declared Scenario control types and input boundaries."
    requirement: CTRL-01
    verification:
      - kind: unit
        ref: "MIX_ENV=test mix test test/fablebook/controls/cast_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Apply accepted edits to the selected Canvas and preserve invalid drafts separately."
    requirement: CTRL-03
    verification:
      - kind: integration
        ref: "hosts/operator/test/controls_tracer_test.exs"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/controls_control_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "Keep Inspector controls reachable at the approved responsive widths and 200% text zoom."
    verification:
      - kind: other
        ref: "Responsive browser review at 320, 375, 768, 1279, and 1280 px plus 200% text zoom"
        status: unknown
    human_judgment: true
    rationale: "The local app returned HTTP 200 and the CSS contains the approved breakpoints, but the Playwright and desktop browser automation hosts were unavailable for rendered viewport inspection."

# Metrics
duration: 57min
completed: 2026-12-04
status: complete
---

# Phase 12 Plan 01: Typed Scenario Controls Summary

**Compiled Scenario declarations now drive safe typed controls that update the selected Canvas while preserving invalid drafts.**

## Performance

- **Duration:** 57 min
- **Started:** 2026-12-04T17:23:53Z
- **Completed:** 2026-12-04T18:20:52Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments

- Added the real string-control tracer, followed by typed validation for boolean, integer, float, string, declared select, and compiled preset values.
- Added Inspector form behavior for accepted edits, inline invalid drafts, the empty state, Edited status, and Restore.
- Added real Storybook Scenarios for all control types and for the zero-attrs state, placed after the existing Dispatcher Story to retain the current default route.
- Connected accepted typed values to the URL and selected Canvas, with focused coverage for malformed and oversized override recovery.

## Task Commits

1. **Task 12-01-T1: Trace one declared string edit** — `3acd779` (`feat(12-01): trace declared string controls`)
2. **Task 12-01-T2: Expand the Inspector to every declared control and draft state** — `1b2db82` (`feat(12-01): expand Scenario control types`)

**Plan metadata:** `c12a3b1` (`docs(12): finalize reviewed execution plans`)

## Files Created/Modified

- `lib/fablebook/controls/cast.ex` — compiled declaration normalization and closed typed casting.
- `lib/fablebook/url_state.ex` — typed override encoding, bounded raw URL decode, and restore support.
- `lib/fablebook/book_live.ex` — connected Inspector events, typed Canvas state, invalid drafts, and restoration.
- `hosts/operator/priv/static/assets/app.css` and `app.js` — responsive Inspector layout and mobile Attrs disclosure behavior.
- `hosts/operator/storybook/phase12_controls_demo.ex` — real all-types and empty-state examples.
- Focused Cast, LiveView, and catalog tests — controls, last-valid state, fallback boundaries, and preserved default route.

## Decisions Made

- The user chose to include media in the selected Scenario Canvas classification; the Inspector keeps the Canvas available when no media is present.
- Controls are resolved against compiled declarations. Request input cannot create atoms or select undeclared values.
- Malformed and oversized URL overrides reject the complete set and keep the selected base Scenario visible for recovery.

## Deviations from Plan

- Added a real controls demo Story and an empty-controls Story because the host LiveView tests need compiled declarations for each approved input type. They sort after Dispatcher recovery so existing default behavior remains unchanged.
- Updated catalog assertions to scope the no-group check to the selected Journey row after the demo Stories added independent groups to navigation.

**Impact on plan:** These changes enable coverage through the real operator LiveView and preserve current navigation behavior.

## Issues Encountered

- Two focused tests initially failed because a test depended on HTML percent-encoding and another relied on fixture modules compiled by a different test file. The URL assertion now compares the actual Canvas URLs, and the fallback assertion runs beside its fixture.
- The local Phoenix page responds successfully, but no browser automation host was available to inspect rendered breakpoints. The final responsive UAT backstop remains open.

## User Setup Required

None.

## Next Phase Readiness

- Plan 12-02 is ready to complete the full fixed-key URL codec, canonical view state, and browser history policy.
- Responsive viewport inspection remains a human backstop for final Phase 12 UAT; no additional user decision is needed.

---
*Phase: 12-controls-and-url-state*
*Completed: 2026-12-04*
