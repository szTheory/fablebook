---
phase: 12-controls-and-url-state
plan: 03
subsystem: controls
tags: [elixir, phoenix-liveview, clipboard, serialization, accessibility]

# Dependency graph
requires:
  - phase: 12
    plan: 01
    provides: Typed Scenario controls and accepted override state
  - phase: 12
    plan: 02
    provides: Canonical URL state and atomic override restoration
provides:
  - Fixed safe Draft Scenario source generation from accepted values
  - Copy as scenario clipboard feedback and selectable failure fallback
  - Responsive, keyboard-accessible copy source styling
affects: [12-04]

# Actuals
actuals:
  tasks: 3
  commits: 2

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Validate every copied attr through Cast before emitting a fixed Elixir literal.
    - Call the browser clipboard API directly from the user click and return only copy status to LiveView.
    - Keep the full failure source in a labelled, focusable, selectable code region.

key-files:
  created:
    - lib/fablebook/controls/draft_scenario.ex
    - test/fablebook/controls/draft_scenario_test.exs
    - hosts/operator/test/controls_copy_test.exs
  modified:
    - lib/fablebook/book_live.ex
    - hosts/operator/priv/static/assets/app.js
    - hosts/operator/priv/static/assets/app.css

key-decisions:
  - "Copy only accepted typed overrides and compiled presets; keep invalid draft text out of generated source."
  - "On clipboard failure, show the complete generated source in a labelled selectable region."

requirements-completed: [CTRL-06]

# Coverage metadata
coverage:
  - id: C1
    description: "Generate deterministic Draft Scenario source from Cast-accepted overrides and compiled presets using the existing desc field."
    requirement: CTRL-06
    verification:
      - kind: unit
        ref: "MIX_ENV=test mix test test/fablebook/controls/draft_scenario_test.exs"
        status: pass
    human_judgment: false
  - id: C2
    description: "Show copy success only after clipboard status, disable copying during invalid drafts, and expose safe source on failure."
    requirement: CTRL-06
    verification:
      - kind: integration
        ref: "cd hosts/operator && env MIX_ENV=test mix test test/controls_copy_test.exs"
        status: pass
    human_judgment: false
  - id: C3
    description: "Keep long source selectable, labelled, focusable, and contained by its own code region."
    requirement: CTRL-06
    verification:
      - kind: integration
        ref: "hosts/operator/test/controls_copy_test.exs; CSS containment and focus selectors"
        status: pass
    human_judgment: true
    rationale: "A rendered viewport check remains a Phase 12 backstop. The local host returned HTTP 200, but the browser automation navigation did not return; the task-owned server was stopped."

# Metrics
duration: not reconstructed across resumed sessions
completed: 2026-12-04
status: complete
---

# Phase 12 Plan 03: Safe Draft Scenario Copy Summary

**The Inspector now copies safe Draft Scenario source from accepted values and gives clear clipboard success or failure feedback.**

## Performance

- **Duration:** Not reconstructed across resumed sessions.
- **Tasks:** 3
- **Files modified:** 6

## Accomplishments

- Added a deterministic serializer that validates every attr through `Cast`, emits only allowlisted literal forms, escapes strings, sorts map output, and returns a closed typed error for unsupported values.
- Added the `Copy as scenario` action, disabled it during invalid drafts, and wired direct browser clipboard writes to the approved `Copied` feedback.
- Added an accessible failure state with the complete generated source in a labelled, focusable code region. Styling keeps the 44 px action target, visible focus treatment, and long source inside its own selectable block.

## Task Commits

1. **Task 12-03-T1: Add the fixed safe Draft Scenario serializer** — `a56f927` (`feat(12-03): add safe Draft Scenario serializer`)
2. **Tasks 12-03-T2/T3: Wire and style Copy as scenario feedback** — `5daaef1` (`feat(12-03): wire safe Scenario copy feedback`)

## Verification

- `MIX_ENV=test mix test test/fablebook/controls/draft_scenario_test.exs` — 4 passed.
- `MIX_ENV=test mix test test/fablebook/controls/cast_test.exs test/fablebook/url_state_test.exs test/fablebook/controls/draft_scenario_test.exs` — 18 passed.
- In `hosts/operator`, the combined copy, URL, control, tracer, catalog UI and reload selectors — 34 passed.
- `env MIX_ENV=test mix test test/controls_copy_test.exs` — 5 passed after the final focus and semantic-region changes.
- Root and host formatter checks, `node --check priv/static/assets/app.js`, and `git diff --check` passed.
- The local host served the target route with HTTP 200. The browser automation service did not return from navigation; its preview process was stopped and port 4312 was confirmed free. Responsive viewport inspection remains a Phase 12 backstop.

## Decisions Made

- The serializer accepts values only after `Cast.encode_value/3` confirms they match the compiled declarations or presets. It does not evaluate source, create atoms, or write files.
- The clipboard hook sends the generated text directly from the click gesture and reports only success or failure to LiveView.

## Deviations from Plan

- Added a fail-closed disabled state when no generated source is available and explicit string values for `aria-busy`; LiveView renders ARIA booleans as empty boolean attributes otherwise.
- The long-source fixture stays within the existing 512-byte string and 2 KiB URL limits so the accepted value reaches the copy block.

## Issues Encountered

- The first host test run exposed the ARIA boolean rendering and an over-limit long-text fixture. Both were corrected and the focused selectors passed.
- Browser navigation remained unavailable even though the local route returned HTTP 200, so visual viewport evidence is still pending.

## User Setup Required

None.

## Next Plan Readiness

- Plan 12-04 can now add hostile URL/control boundary properties, Credo guard regression evidence, and the reviewed test-only Muex floors.
- SEC-01 remains Pending until Plan 12-04 evidence passes. Preserve the wider guard aggregate, Walking Skeleton stop, null candidate, unauthorized guard implementation, denied and unconsumed R9, and the local `act` no-retry stop.
- The owner authorized the full Phase 12 scope; Codex continues with Plan 12-04 in this checkout. No release, tag, deployment, or next-milestone work is authorized.

---
*Phase: 12-controls-and-url-state*
*Completed: 2026-12-04*

## Later Phase Follow-Up — 2026-12-04

- Added a scoped negative contract to the existing copy selector. It parses `DraftScenario` and `BookLive` to reject direct or aliased calls to its listed File/Erlang file, Repo/Ecto/database driver, System/Port, HTTP client, socket, ETS/persistent-term, Agent/GenServer/Task modules, and every direct or aliased `Phoenix.PubSub` call except the existing `subscribe`. The browser check inspects only `FablebookCopyScenario` for named storage, network, cookie, Cache Storage, service worker, popup, and download APIs while retaining the approved clipboard write. This guards the listed APIs; it is not a general sandbox.
- `cd hosts/operator && env MIX_ENV=test mix test test/controls_copy_test.exs` passed 6 tests after the new assertion.
- This provides automated no-file/no-persistence regression evidence. Responsive rendering of the approved Canvas media remains a separate manual viewport check.
