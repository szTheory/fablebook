---
phase: 25-shipped-asset-contract-and-delivery-channel
plan: 01
subsystem: docs
tags: [adr, assets, csp, hooks, drift-check]

# Dependency graph
requires:
  - phase: 24
    provides: Canvas containment amendments and Phase 24 navigation interception
provides:
  - ADR 0005 authored-asset + byte-for-byte drift-check decision
  - ADR 0003 digest-addressed placement-CSS channel amendment
  - ADR 0019 hook-registration notice path
affects: [25-03, 25-04, 25-05, 26-03]

actuals:
  tokens: 1008
  tasks: 2
  commits: 2
  plan_head_before: 155d5c0f5c38b089b292df5ab331c96c055579ae
  plan_head_after: b40e6729ea206141d8e6f623f4006810a80f69d4

tech-stack:
  added: []
  patterns:
    - "Authored assets/ sources copied byte-for-byte to priv/static with a drift contract test, no build tool"
    - "Placement CSS delivered as a digest-addressed stylesheet link, not an inline style element"

key-files:
  created: []
  modified:
    - docs/adr/0005-livedashboard-style-packaging.md
    - docs/adr/0003-iframe-canvas-through-host-pipeline.md
    - docs/adr/0019-dx-install-upgrade.md

key-decisions:
  - "ADR 0005 replaces the standalone tailwind/esbuild build clause with authored sources copied byte-for-byte to priv/static and a drift test as the guard"
  - "ADR 0003 supersedes its inline <style> Consequences sentence with a nonce'd, digest-addressed stylesheet link served by Fablebook.Assets"
  - "ADR 0019 keeps the installer never touching app.js and adds the window.FablebookHooks merge line as a printed notice"

patterns-established: []

requirements-completed: []

coverage:
  - id: D1
    description: "ADR 0005 records authored assets/ sources copied byte-for-byte to priv/static with a drift contract test; no tailwind/esbuild build clause"
    verification:
      - kind: other
        ref: "grep chain over docs/adr/0005-livedashboard-style-packaging.md for authored/byte-for-byte/drift/digest-addressed"
        status: pass
    human_judgment: false
  - id: D2
    description: "ADR 0019 records the window.FablebookHooks registration notice while keeping the never-touches installer rule"
    verification:
      - kind: other
        ref: "grep over docs/adr/0019-dx-install-upgrade.md for window.FablebookHooks and 'Never touches'"
        status: pass
    human_judgment: false
  - id: D3
    description: "ADR 0003 records the digest-addressed placement-CSS channel inside its single Amendments block; planning guards stay green"
    verification:
      - kind: unit
        ref: "mix test test/planning/canvas_claims_test.exs test/planning/contract_rule_test.exs"
        status: pass
    human_judgment: false

duration: 3min
completed: 2026-12-20
status: complete
---

# Phase 25 Plan 01: Shipped Asset Contract ADR Amendments Summary

**ADR 0005, ADR 0003 and ADR 0019 now record the authored-asset drift check, the digest-addressed placement-CSS channel and the hook-registration notice before implementation lands**

## Performance

- **Duration:** 3 min
- **Started:** 2026-12-20T06:06:17Z
- **Completed:** 2026-12-20T06:09:00Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- ADR 0005's "Chrome assets" decision now describes authored `assets/css/fablebook.css` and `assets/js/fablebook.js` copied byte-for-byte to `priv/static/` by `bin/build_chrome_assets`, embedded at compile time, served from MD5 digest-addressed path URLs with immutable caching, and guarded by a drift contract test; the standalone tailwind/esbuild build clause is gone.
- ADR 0003's existing Amendments block gains one bullet recording the nonce'd, digest-addressed stylesheet link and explicitly superseding the Consequences inline `<style>` sentence, keeping `test/contract/style_attr_test.exs` unchanged.
- ADR 0019's Installer section records the `window.FablebookHooks` merge line as a printed notice while keeping the rule that the installer never touches `app.js`, `package.json` or the Tailwind config.

## Task Commits

Each task was committed atomically:

1. **Task 1: Amend ADR 0005 and ADR 0019** - `74cbdf7` (docs)
2. **Task 2: Amend ADR 0003's existing amendments block** - `b40e672` (docs)

**Plan metadata:** committed with this SUMMARY (docs: complete plan)

## Files Created/Modified
- `docs/adr/0005-livedashboard-style-packaging.md` - authored-asset plus drift-check decision; MD5 is cache-busting, not integrity
- `docs/adr/0019-dx-install-upgrade.md` - hook-registration notice path in the Installer section
- `docs/adr/0003-iframe-canvas-through-host-pipeline.md` - digest-addressed placement-CSS amendment bullet

## Decisions Made
- Kept ADR 0005's single `## Reversal trigger` heading and ADR 0003's single `## Amendments` and single `## Reversal trigger` headings to satisfy the existing planning guards.
- Used the exact searchable terms authored/committed/byte-for-byte/drift/digest-addressed so the amended text lines up with the implementation tests plans 03 and 04 add.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- The ADR decisions are recorded; plan 25-02 (test-only tarball/mount contract update) and plans 25-03/25-04/25-05 (CSS, JS delivery, nonce option) can now cite these ADRs.
- No code, contract-test, CI or dependency change was made by this plan.

---
*Phase: 25-shipped-asset-contract-and-delivery-channel*
*Completed: 2026-12-20*

## Self-Check: PASSED

- FOUND: docs/adr/0005-livedashboard-style-packaging.md
- FOUND: docs/adr/0003-iframe-canvas-through-host-pipeline.md
- FOUND: docs/adr/0019-dx-install-upgrade.md
- FOUND: 74cbdf7 (Task 1 commit)
- FOUND: b40e672 (Task 2 commit)
