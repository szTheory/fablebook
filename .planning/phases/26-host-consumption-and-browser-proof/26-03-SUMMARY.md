---
phase: 26-host-consumption-and-browser-proof
plan: 03
subsystem: docs
tags: [documentation, adr, contract-test, shipped-assets, hooks]

requires:
  - phase: 26-host-consumption-and-browser-proof
    provides: Both hosts consume the shipped assets; the operator routes and session keys (plan 26-02)
provides:
  - README and usage rules match the shipped asset path, merge rule and three real options
  - ADR 0005 records the implemented and deferred option sets
  - ADR 0020 carries a dated Phase 26 amendment superseding the copied-hook wording
  - ASSET-09 docs-to-host drift guard with a seeded negative control
affects: []

actuals:
  tokens: 2999
  tasks: 3
  commits: 3
  plan_head_before: 84ba2e370b929bf80ebc780896d416bc70208dc7
  plan_head_after: b00a91e

tech-stack:
  added: []
  patterns:
    - A docs drift test compares the documented merge line to the vanilla app.js line
    - ADR option lists split into implemented and deferred sets with a dated amendment

key-files:
  created:
    - test/contract/docs_drift_test.exs
  modified:
    - README.md
    - usage-rules.md
    - docs/adr/0005-livedashboard-style-packaging.md
    - docs/adr/0020-host-apps-dogfood.md

key-decisions:
  - "README documents the shipped path with prose plus one javascript fence; no new elixir fence, so install_docs_test's fence/citation contract stays valid."
  - "The docs drift test compares the README javascript-fence merge line to the vanilla app.js line and leaves the router-fence comparison to install_docs_test."
  - "ADR 0005 keeps the NimbleOptions validation sentence as its own bullet, then splits the option list into implemented and deferred sets."
  - "ADR 0020 records a dated Phase 26 amendment; no new ADR and no gate change."

metrics:
  duration: 9min
  completed: 2026-12-20
  tasks: 3
  files: 5
status: complete
---

# Phase 26 Plan 03: Documentation and decision record Summary

**The README and usage rules now describe the shipped digest asset path, the one-line `window.FablebookHooks` merge and the three real router options, the stale ADR 0005 option list and ADR 0020 copied-hook wording are corrected, and a new docs drift contract test fails on any divergence.**

## Performance

- **Duration:** ~9 min
- **Started:** 2026-12-20T10:28:55Z
- **Completed:** 2026-12-20T10:38:17Z
- **Tasks:** 3
- **Files modified:** 5

## Accomplishments

- `README.md` gains `## Shipped assets and hooks`: it names `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest`, forbids a host-local Fablebook `<link>`/`<script>`, shows the vanilla merge line in one `javascript` fence, notes the operator-style `{...window.FablebookHooks}` merge, lists `canvas_pipeline`, `canvas_root_layout` and `csp_nonce_assign_key`, and marks the mobile `Browse`/`Attrs` disclosures and parent Canvas status watcher as host JavaScript.
- The stale `not-run` browser-lane bullet now states that the `e2e` lane renders a mounted page on `hosts/vanilla` in the digest-pinned Playwright container and that the operator host makes no browser claim. The release wording, headings and router fence are unchanged.
- `usage-rules.md` replaces the "no options" line with the three real options and adds the shipped asset paths and the merge rule.
- ADR 0005 lists the three implemented options and marks `on_mount`, `live_session_name` and `as` deferred; ADR 0020 gains `## Amendment (Phase 26 host consumption, 2026-12-20)` superseding the Phase 24 copied-hook bullet and install/DX follow-up paragraph.
- `test/contract/docs_drift_test.exs` compares the docs to both hosts, the router schema and the ADRs, and its `divergences/2` helper returns a non-empty list for a seeded divergence and `[]` for the real pairs.

## Task Commits

1. **Task 1: Document the shipped asset path, hook merge and three router options** - `98a8db9` (docs)
2. **Task 2: Add the docs drift contract test with a negative control** - `aaac20a` (test)
3. **Task 3: Correct the stale ADR option list and copied-hook amendment** - `b00a91e` (docs)

## Files Created/Modified

- `README.md` - shipped-assets section and corrected e2e statement
- `usage-rules.md` - three options, asset paths and merge rule
- `docs/adr/0005-livedashboard-style-packaging.md` - implemented/deferred option bullets
- `docs/adr/0020-host-apps-dogfood.md` - dated Phase 26 amendment
- `test/contract/docs_drift_test.exs` - ASSET-09 drift guard with a seeded negative control

## Decisions Made

- The README section uses prose plus one `javascript` fence so `test/fablebook/install_docs_test.exs` keeps a one-to-one elixir-fence-to-citation count.
- The drift test extracts the documented merge line from the README javascript fence and compares it to the vanilla `app.js` line; it does not duplicate the router-fence comparison that `install_docs_test` owns.
- ADR 0005 keeps "Options are validated by NimbleOptions." as its own bullet so the validation mechanism stays recorded while the option list splits into implemented and deferred.
- ADR 0003 and ADR 0019 are unchanged; both already record the delivery decision.

## Deviations from Plan

None - plan executed exactly as written. The only wording choice beyond the literal instruction is keeping the NimbleOptions validation sentence as a separate ADR 0005 bullet (noted under Decisions Made).

## Issues Encountered

- `mix format --check-formatted` required wrapping two long `|| flunk(...)` lines in the new test; the formatted file passes all checks.

## Verification

- `mix test test/contract/docs_drift_test.exs test/planning/canvas_claims_test.exs test/fablebook/install_docs_test.exs` exits 0 (20 tests).
- `mix ci` exits 0 (1310 passed, 10 excluded).
- ADR 0003 keeps exactly one `## Reversal trigger` and its amendment needles; ADR 0003 and ADR 0019 are untouched.

## Next Phase Readiness

- ASSET-09 is satisfied by the docs drift test and the corrected ADRs; the plan's docs-to-host contract now fails on divergence instead of aging silently.
- Phase 26 plans 26-01 through 26-03 are complete; the hosted exact-head `e2e` receipt remains the recorded `not-run` item for ASSET-08 until the branch is pushed.

---

*Phase: 26-host-consumption-and-browser-proof*
*Completed: 2026-12-20*

## Self-Check: PASSED
