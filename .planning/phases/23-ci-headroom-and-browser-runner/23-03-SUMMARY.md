---
phase: 23-ci-headroom-and-browser-runner
plan: 03
subsystem: testing
tags: [phoenix_test_playwright, playwright, browser-runner, spike, csp, canvas]

requires:
  - phase: 23-ci-headroom-and-browser-runner
    provides: the CI headroom refactor from 23-02
provides:
  - a real-browser spike of phoenix_test_playwright 0.19.0 against a hosts/vanilla canvas URL
  - a 15-row criteria ledger with three in-scope passes and twelve honest not-run rows
  - the stock CSP header text, hook-registration status, asset-build result and child-frame observation for Phase 24
affects: [23-04, 24-canvas-browser-fidelity]

actuals:
  tokens: 6248
  tasks: 3
  commits: 2
plan_head_before: 1e14279f6c97360360757787e2652cee92b13da4
plan_head_after: 090aaf8788b5045b557e46d15cb47766c27426e0

tech-stack:
  added:
    - "spike-only, uncommitted and reverted: phoenix_test_playwright 0.19.0, playwright_ex 0.16.0, npm playwright 1.64.1; nothing shipped"
  patterns:
    - "init script installed before the first navigation to observe securitypolicyviolation"
    - "same-origin iframe contentDocument read from the parent page's JS"

key-files:
  created:
    - .planning/phases/23-ci-headroom-and-browser-runner/evidence/23-package-legitimacy.md
    - .planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-criteria.md
    - .planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-run.log
    - .planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-vanilla.patch
    - .planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-runner-test.exs.txt
  modified: []

key-decisions:
  - "Run the spike locally against a hosts/vanilla canvas URL; media emulation, viewport sweeps and screenshots stay not-run out of scope."
  - "Record a check that did not run as not-run, never pass (ADR 0010)."
  - "Select the loopback port via the PORT env var because config/runtime.exs overrides the endpoint port (default 4000, held by Docker)."
  - "Use npm for the pinned Playwright driver because pnpm is an asdf shim with no version set on this machine."

requirements-completed: [FIDEL-02]

coverage:
  - id: D1
    description: "Package legitimacy evidence shown to the owner before any install"
    requirement: FIDEL-02
    verification:
      - kind: manual_procedural
        ref: "evidence/23-package-legitimacy.md (owner approved the exact pins)"
        status: pass
    human_judgment: true
    rationale: "The install was gated on explicit owner approval, recorded before the first deps.get."
  - id: D2
    description: "C1: workbench iframe src drives a real canvas page with #canvas-screen text"
    requirement: FIDEL-02
    verification:
      - kind: integration
        ref: "evidence/23-spike-run.log#SPIKE|C1|pass"
        status: pass
    human_judgment: false
  - id: D3
    description: "Criterion 3: securitypolicyviolation listener installed before navigation, clean load zero, provoked base-uri recorded"
    requirement: FIDEL-02
    verification:
      - kind: integration
        ref: "evidence/23-spike-run.log#SPIKE|3|pass"
        status: pass
    human_judgment: false
  - id: D4
    description: "C2: a throwaway FablebookCanvas hook mounts and sets data-spike-mounted"
    requirement: FIDEL-02
    verification:
      - kind: integration
        ref: "evidence/23-spike-run.log#SPIKE|C2|pass"
        status: pass
    human_judgment: false
  - id: D5
    description: "The 15-row ledger records twelve out-of-scope criteria as not-run with reasons"
    requirement: FIDEL-02
    verification:
      - kind: other
        ref: "ledger structural check (15 rows, verdict vocabulary, pass rows have SPIKE lines): ledger-ok"
        status: pass
    human_judgment: false
  - id: D6
    description: "Every spike edit is reverted; the host and root dependency files equal origin/main"
    verification:
      - kind: other
        ref: "final gate: git status clean outside .planning, deps.get --check-locked green: reverted-ok"
        status: pass
    human_judgment: false

duration: "~12 min (Tasks 2-3; Task 1 in a prior session)"
completed: 2026-12-19
status: complete
---

# Phase 23 Plan 03: Browser runner spike Summary

**phoenix_test_playwright 0.19.0 drove a real browser from the workbench to a hosts/vanilla canvas; navigation, the CSP listener and the hook mount passed, and every spike edit was reverted.**

## Performance

- **Duration:** ~12 min for this continuation (Tasks 2-3); Task 1 ran in a prior session
- **Tasks:** 3
- **Files modified:** 5 evidence files created; no shipped code

## Accomplishments

- Installed the exact pins uncommitted in `hosts/vanilla` (`phoenix_test_playwright == 0.19.0`, resolving `playwright_ex` 0.16.0 and `phoenix_test` 0.14.0) and npm `playwright@1.64.1` (Chromium revision 1248 already cached).
- Tracer: a real browser loaded `/dev/fablebook`, read `iframe#book-canvas` src, and the canvas page rendered `#canvas-screen` text "probe ok". The iframe's same-origin `contentDocument` was reachable and contained `#canvas-screen`.
- Listener: an init script installed before the first navigation recorded zero violations on the clean canvas load and a provoked `base-uri` violation under the stock header `base-uri 'self'; frame-ancestors 'self';`.
- Hook: a throwaway `FablebookCanvas` registration set `data-spike-mounted="true"` on `#canvas-screen` after the LiveSocket connected.
- Recorded a 15-row ledger: three in-scope passes (C1, 3, C2) and twelve out-of-scope `not-run` rows with reasons; 5 workaround lines against the 50-line budget.
- Reverted every spike edit; the host and root dependency files equal `origin/main`, and `deps.get --check-locked` is green.

## Task Commits

1. **Task 1: Package legitimacy (blocking-human)** - `571d02f` (docs, prior session)
2. **Task 2: Tracer C1** - no commit by design (the spike test and host edits stay uncommitted and are reverted in Task 3)
3. **Task 3: Listener and hook probes, ledger, revert** - `090aaf8` (docs: record the browser runner spike evidence)

**Plan metadata:** the SUMMARY commit (`docs(23-03): complete browser runner spike plan`).

## Files Created/Modified

- `.planning/.../evidence/23-package-legitimacy.md` - registry facts shown before install (Task 1)
- `.planning/.../evidence/23-spike-criteria.md` - the 15-row ledger and Phase 24 findings
- `.planning/.../evidence/23-spike-run.log` - scrubbed full run with the tested commit, versions and `SPIKE|` lines
- `.planning/.../evidence/23-spike-vanilla.patch` - the discarded `hosts/vanilla` edits
- `.planning/.../evidence/23-spike-runner-test.exs.txt` - the discarded spike test
- No shipped code: `hosts/vanilla`, root `mix.exs`, `mix.lock` and `mix.floor.lock` are unchanged from `origin/main`.

## Decisions Made

- The spike runs locally against a `hosts/vanilla` canvas URL; media emulation, viewport sweeps, screenshots and sharding are `not-run` out of scope.
- Honesty: every criterion that did not run is `not-run`, never `pass` (ADR 0010).
- The effective endpoint port is chosen with the `PORT` env var because `config/runtime.exs` overrides `config/test.exs`.
- npm installs the pinned driver; pnpm is an asdf shim with no version set.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Endpoint port overridden by runtime.exs**
- **Found during:** Task 2 (tracer run)
- **Issue:** `config/test.exs` set port 4017, but `config/runtime.exs` unconditionally sets `http: [port: PORT or 4000]`, and port 4000 is held by Docker; the first run failed with `:eaddrinuse` on 4000.
- **Fix:** Ran the spike with `PORT=4017` (verified free) instead of editing `runtime.exs`; recorded the finding in the ledger.
- **Files modified:** none (environment only)
- **Verification:** the tracer and the combined run both passed on 4017.

## Issues Encountered

- The workbench page logs `unknown hook found for "FablebookCopyScenario"`; like `FablebookCanvas`, that hook is defined only in the operator host. Recorded as a Phase 24 note; not in scope here.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- The ledger gives 23-04 what it needs to amend ADR 0011: the pinned runner and resolved versions, the stock CSP text, the hook-registration gap, the asset-build result, and the child-frame observation.
- The runner decision is not yet made; 23-04 writes the ADR amendment (or a reversal ADR if an in-scope criterion had failed — all three passed).

---

## Self-Check: PASSED

All five evidence files and this SUMMARY exist; commits `571d02f`, `090aaf8` and `f2cb7a4` are ancestors of HEAD; the ledger and revert gates printed `ledger-ok` and `reverted-ok`.

---

Next command: `/gsd-execute-phase 23` continues with plan 23-04: amend ADR 0011 from the ledger and ship the second PR.
