---
phase: generate-the-fixed-scenario-bundle
plan: "03"
subsystem: operator-host
tags: [elixir, phoenix, fixed-bundle, production-boundary, ci]

# Dependency graph
requires:
  - phase: 09-generate-the-fixed-scenario-bundle
    provides: Fixed Scenario bundle and shared Canvas renderer from Plan 09-01; approved component Contract and reproducibility evidence from Plan 09-02.
provides:
  - Operator Book and bundle modules compile only in development and test.
  - Production boundary control proves the Book and bundle task/helper are absent from the production host.
  - Fixed local bundle invocation is documented and both existing CI host lanes include bundle tests.
affects: [phase-09-delivery, operator-host-ci, ci-performance]

# Actuals (#2632): changed implementation/config/docs diff chars / 4, measured before this summary and canonical handoff.
actuals:
  tokens: 1026
  tasks: 2
  commits: 2
plan_head_before: e4cabb21ba3a8c0533359852446a7ed94f4e6cb8
plan_head_after: 44739c04852e03117f5ba9fc9ad12dc27d389b89

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Host Storybook compilation is explicitly limited to dev/test, with production defaulting to the existing lib-only path.
    - The production boundary checks compiled BEAM inventory, Code.ensure_loaded?/1 and Mix task lookup.

key-files:
  created:
    - .planning/phases/09-generate-the-fixed-scenario-bundle/deferred-items.md
  modified:
    - hosts/operator/mix.exs
    - bin/verify_operator_host_prod
    - hosts/operator/README.md
    - .github/workflows/ci.yml

key-decisions:
  - "Keep the operator Book and bundle task available only in dev/test; preserve the existing production lib and negative unguarded compile paths."
  - "Keep BND-01–05 pending until Phase 09 criteria resolve; this plan records local command, host-suite and production-boundary evidence only."

patterns-established:
  - "Core and floor host CI commands run the focused bundle suite alongside the original operator host suite."

requirements-completed: []
coverage:
  - id: D1
    description: "The fixed bundle task and helper load in dev/test and are absent from production BEAMs, Code lookup, and Mix task lookup."
    requirement: BND-05
    verification:
      - kind: other
        ref: "bin/verify_operator_host_prod (core)"
        status: pass
      - kind: other
        ref: "FABLEBOOK_FLOOR=1 bin/verify_operator_host_prod"
        status: pass
    human_judgment: false
  - id: D2
    description: "The documented command writes the two fixed bundle artifacts, and core/floor host suites retain bundle and Canvas coverage."
    requirement: BND-01
    verification:
      - kind: integration
        ref: "MIX_ENV=dev mix fablebook.bundle operator/dispatcher_recovery/failed_shipment --out ../../_build/operator_host/bundles/failed-shipment"
        status: pass
      - kind: integration
        ref: "Core and floor operator host lanes include the bundle suite and existing host suite"
        status: pass
    human_judgment: false

# Metrics
duration: 12min
completed: 2026-12-01
status: complete
---

# Phase 09 Plan 03: Operator bundle production boundary and CI Summary

**The local operator command is documented, both host lanes include bundle tests, and clean production builds prove the Book and bundle entry point stay out of production.**

## Performance

- **Duration:** about 12 minutes
- **Started:** 2026-12-01T03:23:00Z (approximate; start timestamp was not captured by the executor)
- **Completed:** 2026-12-01T03:35:19Z
- **Tasks:** 2
- **Files modified:** 4 planned files plus this summary, the deferred-items note, and canonical planning handoff files

The comparable [Phase 8 final-head measurements](../../../CI-PERFORMANCE.md) show the core and floor lanes overlapped and the long test lanes set the critical path. Those observations do not establish a repeatable safe pipeline reduction, so this plan preserves the existing lane structure and coverage. The exact-reviewed-head run and post-merge main run are recorded in [CI-PERFORMANCE.md](../../../CI-PERFORMANCE.md); both passed without a coverage or workflow change.

**Hosted delivery:** PR #110 reviewed head `d7968d5ebd74d2ab8e82c4bfca9b977c32636ac2` passed [run 46686867353](https://github.com/szTheory/fablebook/actions/runs/46686867353): core 9m52s (`mix ci` 8m47s), floor 10m13s (prod-guard test 8m59s), Dialyzer 34s, security 35s, and `ci-gate` 4s; the gate took 10m22s. After merge as `941e670c60bfcffbd084e2ecc228b37e159365b1`, [main run 46689183116](https://github.com/szTheory/fablebook/actions/runs/46689183116) passed: core 9m28s (`mix ci` 8m10s), floor 10m05s (prod-guard test 9m05s), Dialyzer 24s, security 37s, and `ci-gate` 4s; the gate took 10m15s. Both test lanes overlapped. Test execution dominates, and these runs provide no evidence for reducing checks or restructuring the workflow.

## Accomplishments

- Limited the operator host `storybook/` compile path to `:dev` and `:test`; production keeps its existing `lib` and controlled `lib` plus `unguarded` paths.
- Extended the clean production proof to check the bundle task and helper are absent from the compiled host BEAM inventory, cannot be loaded, and cannot be resolved by `Mix.Task.get/1`. The existing production reachable-mount diagnostic and occurrence assertions remain intact.
- Documented the exact fixed command and ignored output path, the two artifacts and their content, `not-run` browser status, cwd-relative `--out` semantics, and the rule for changed existing output.
- Added the operator host bundle test module to both existing core and floor host test steps, ahead of the original host suite in each command.

## Verification

- `bin/verify_logistify_source --check-pinned` — passed.
- Operator bundle boundary suite — 7 passed, 6 excluded.
- Core operator bundle and host suites — 32 passed.
- Floor operator bundle and host suites — 32 passed.
- `bin/verify_operator_host_prod` — passed; verified the fixed Scenario IDs and the dev/test versus production boundary.
- `FABLEBOOK_FLOOR=1 bin/verify_operator_host_prod` — passed sequentially after the core control.
- `bash -n bin/verify_operator_host_prod` and the scoped whitespace check over the operator README and CI workflow — passed.
- Ran the documented `MIX_ENV=dev mix fablebook.bundle ...` invocation. Both `BUNDLE.md` and `bundle.json` were created; the JSON schema and `browser: not-run` value were checked. The task-owned output directory was removed afterward.
- Hosted core/floor CI passed for the final reviewed head in [run 46686867353](https://github.com/szTheory/fablebook/actions/runs/46686867353); post-merge main CI passed in [run 46689183116](https://github.com/szTheory/fablebook/actions/runs/46689183116). No browser check ran, as required by the phase boundary.

## Task Commits

1. **Task 09-03-01: Prove the bundle and operator Book are excluded from production builds** — `717e7b9` (`fix`).
2. **Task 09-03-02: Document the fixed command and run its checks in existing CI** — `44739c0` (`chore`).

**Plan metadata:** `5969508` (summary, deferred item, and canonical planning handoff); `d3a6951` (refreshed generated state projection).

## Files Created/Modified

- `hosts/operator/mix.exs` — Storybook modules compile only in dev/test.
- `bin/verify_operator_host_prod` — dev/test load probes and production BEAM, module-load and task-lookup exclusion assertions.
- `hosts/operator/README.md` — reproducible local bundle command and safe output behavior.
- `.github/workflows/ci.yml` — bundle and original operator suites run in core and floor.
- [deferred-items.md](./deferred-items.md) — existing medium advisories reported for the locked floor dependency set.

## Decisions Made

- Preserve production behavior and existing negative compile control while narrowing only the development/test Storybook paths.
- Leave the dependency pins unchanged; the advisory findings are pre-existing and outside Plan 09-03's dependency-free scope.
- Record the Phase 9 exact-head and post-merge hosted timings in the [standing CI performance log](../../../CI-PERFORMANCE.md); keep both test lanes and all existing checks unchanged.
- Phase-level verification resolved BND-01–05 as complete. Keep the guard aggregate open, Walking Skeleton blocked, R9 denied and unconsumed, SEC-01 pending, and the existing local `act` stop.

## Deviations from Plan

None. Exact-head hosted CI, post-merge CI, and timing review completed through the normal delivery handoff. The existing `act` stop was preserved.

## Issues Encountered

- The initial hosted PR #110 run failed because the planning contract test requires its test-only change to be delivered separately from `.planning/REQUIREMENTS.md`. PR #111 delivered that test serialization fix without weakening the contract; after it merged, PR #110 incorporated main and the final reviewed head passed. The first floor test command also found the separate floor dependency set was not materialized in this checkout. `mix deps.get --check-locked` initially hit a sandbox permission error while Hex tried to write its default cache under the user home. Re-running with a task-owned temporary `HEX_HOME` succeeded without changing dependency declarations or lockfiles; the temporary cache was removed.
- Hex reported medium advisories for the existing floor pins `phoenix_live_view` 1.2.9 and `plug` 1.20.3. These are recorded for a separately scoped follow-up in [deferred-items.md](./deferred-items.md); no pins were changed.

## User Setup Required

None.

## Next Phase Readiness

Phase 09 passed goal-backward verification with 8/8 must-haves and no human verification items. PR #110 delivered reviewed head `d7968d5ebd74d2ab8e82c4bfca9b977c32636ac2` as merge `941e670c60bfcffbd084e2ecc228b37e159365b1`; exact-head CI and post-merge main CI passed. The append-only [delivery registry](../../../references/PHASE-DELIVERIES.json) records the immutable receipt. Do not retry `act` while its recorded architecture/toolchain cause persists. Preserve the guard aggregate, Walking Skeleton, R9, SEC-01 and other existing safety stops.

---
*Phase: 09-generate-the-fixed-scenario-bundle*
*Completed: 2026-12-01*

## Self-Check: PASSED

- Summary and deferred-items files exist.
- Both task commits are ancestors of the current branch head.

## Post-review local verification — 2026-12-01

- After the duplicate-pointer guard and regression test (`d19c8c3`), the focused bundle-boundary suite passed 8 tests with 6 excluded.
- The full bundle and operator host suites passed 33 tests on both core and floor lanes.
- Core and floor production-boundary checks passed. The full root `MIX_ENV=test mix ci` run passed 468 tests with 10 excluded in an isolated checkout at the final local candidate `d8014e7`.
- The reviewed source report is clean after the fix. The Owner-approved wording-only roadmap repair uses the canonical MVP `I want …, so that …` form. Phase verification passed 8/8 must-haves with no human checks; see [09-VERIFICATION.md](./09-VERIFICATION.md). PR #110 and its post-merge main CI passed; see [the delivery receipt](../../../references/PHASE-DELIVERIES.json) and [CI timing review](../../../CI-PERFORMANCE.md). Browser checks remain intentionally `not-run`.
