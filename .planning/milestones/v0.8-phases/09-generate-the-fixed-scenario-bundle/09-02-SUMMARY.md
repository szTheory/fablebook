---
phase: 09-generate-the-fixed-scenario-bundle
plan: "02"
subsystem: host-bundling
tags: [elixir, phoenix, component-contract, render-digest, deterministic-golden]

# Dependency graph
requires:
  - phase: 09-generate-the-fixed-scenario-bundle
    provides: Fixed local bundle command and shared Canvas renderer from Plan 09-01.
provides:
  - Owner-approved required `:scenario` map declaration and compiled Contract projection.
  - Sanitized render evidence with a SHA-256 digest shared by the local command and the pure render seam.
  - Two-clean-destination byte checks and a reviewed Markdown golden.
affects: [09-03-local-bundle-boundary, phase-9-bundle-consumers]

# Actuals (#2632): current contents of the four changed implementation/test files, chars / 4.
actuals:
  tokens: 13777
  tasks: 3
  commits: 6
plan_head_before: d612511c2a8c1b4389b1ad821adba27646dacd38
plan_head_after: 1eaf1b3b1f2a70155bdcca06fe7397afca9f8da9

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Phoenix attr metadata is declared once and projected from the compiled component declaration.
    - Render evidence is normalized and hashed at the shared presentational seam before bundle validation.
    - Exact Markdown golden comparison is resolved relative to the host test module.

key-files:
  created:
    - hosts/operator/test/fixtures/bundles/failed_shipment.md
  modified:
    - lib/fablebook/render.ex
    - hosts/operator/storybook/operator_bundle.ex
    - hosts/operator/test/bundle_test.exs

key-decisions:
  - "Applied the Owner-approved documented required `:scenario` attr of type `:map` on `Fablebook.Render.operator_content/1`; declared slots remain empty."
  - "Keep BND-01–05 pending in REQUIREMENTS.md until Phase 09 criteria resolve; this plan records verified BND-02 and BND-04 coverage only."

patterns-established:
  - "Bundle Contract fields come from the compiled Phoenix component declaration, never Scenario data or rendered markup."
  - "The render digest is SHA-256 over the sanitized markup bytes emitted in both bundle formats."

requirements-completed: []
coverage:
  - id: D1
    description: The fixed bundle reports the exact declared operator component Contract in Markdown and JSON.
    requirement: BND-02
    verification:
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs#the bundle Contract matches the required Phoenix component declaration"
        status: pass
      - kind: other
        ref: "bin/verify_logistify_source --check-pinned"
        status: pass
    human_judgment: false
  - id: D2
    description: Separate clean runs reproduce both files, the reviewed Markdown golden matches byte-for-byte, and changed rendered values change the digest.
    requirement: BND-04
    verification:
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs#two clean destinations reproduce the reviewed Markdown and JSON bytes"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs#a changed Scenario value changes sanitized markup and render digest"
        status: pass
      - kind: integration
        ref: "MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false

# Metrics
duration: 24min
completed: 2026-12-01
status: complete
---

# Phase 09 Plan 02: Declared Contract and deterministic bundle evidence Summary

**The approved required `:scenario` map declaration now drives the bundle Contract, and the sanitized render digest and clean-run bytes are protected by focused tests and a reviewed Markdown golden.**

## Performance

- **Duration:** 24 minutes
- **Started:** 2026-12-01T02:38:04Z
- **Completed:** 2026-12-01T03:02:30Z
- **Tasks:** 3
- **Files modified:** 4

## Accomplishments

- Added the Owner-approved required Phoenix `:scenario` attr to `Fablebook.Render.operator_content/1`; the type, required flag, and documentation feed the component and Contract projection from one declaration. The declared slot list is empty.
- Updated both BUNDLE.md and bundle.json to describe the compiled component declaration, including explicit missing-evidence behavior when a component has no declared attrs or slots. No Contract fields are inferred from Scenario data or HTML.
- Added a pure render-evidence seam used by the production command. It returns sanitized markup and a SHA-256 digest of those exact bytes; the artifact builder validates that digest before serialization.
- Verified two clean output destinations produce identical Markdown and JSON, and checked in the exact Markdown golden at [failed_shipment.md](../../../../hosts/operator/test/fixtures/bundles/failed_shipment.md). The entry-point estimate is derived from the emitted Markdown byte length and remains below ADR 0010's approximate 3,000-token target.

## Verification

- `bin/verify_logistify_source --check-pinned` — passed.
- `MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_contract` — 1 passed.
- `MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_reproducibility` — 2 passed.
- `MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors` — 13 passed.
- The focused reproducibility test checks byte equality across two clean destinations, digest equality with sanitized markup, changed-value digest behavior, JSON file/check metadata, the deterministic size estimate, and exact Markdown golden bytes including the final newline.

## TDD Gate Compliance

- Task 09-02-02 RED evidence was accepted by `gsd_run check tdd-red-evidence`; the named Contract test failed on the planned assertion because the bundle still emitted the explicit `missing` state. GREEN followed in `907b590` and the focused test passed.
- Task 09-02-03 RED evidence was accepted by the classifier; the changed-value test failed because the pure render-evidence seam was absent, and the golden comparison exposed the citation-row formatting defect. GREEN followed in `057091d`; the reproducibility focus passed 2/2. The later formatting and size/check assertions also passed.
- Both RED records and their TAP reports are retained under the ignored `.gsd/tdd-evidence/09-02/` directory. The task-local ExUnit formatter produced the supported TAP reports without adding a project dependency.
- RED and GREEN commits are ordered correctly for both tasks. No TDD gate violation remains.

## Task Commits

1. **Task 1: Owner decision checkpoint** — `d612511` (already committed when execution resumed; decision recorded in [09-02-01-DECISION-CHECKPOINT.md](./09-02-01-DECISION-CHECKPOINT.md)).
2. **Task 2: Emit the approved component declaration** — RED `5d5da46`; GREEN `907b590`.
3. **Task 3: Prove deterministic bytes and changed-value render identity** — RED `e25e8a1`; GREEN `057091d`; formatting cleanup `32c6e9c`; size/check assertions `1eaf1b3`.

Six plan commits after the persisted baseline were measured from `plan_head_before`; the checkpoint commit predates that baseline.

## Files Created/Modified

- `lib/fablebook/render.ex` — shared Phoenix attr declaration and narrow Contract projection from compiled component metadata.
- `hosts/operator/storybook/operator_bundle.ex` — Contract Markdown/JSON, pure sanitized render evidence, digest validation, and separate citation rows in Markdown.
- `hosts/operator/test/bundle_test.exs` — Contract declaration, clean-run reproducibility, digest, estimate, metadata, and golden assertions.
- `hosts/operator/test/fixtures/bundles/failed_shipment.md` — reviewed exact Markdown for the approved fixed Scenario and source pin.

## Decisions Made

- Implemented the Owner's explicit approval of a documented required `:scenario` map on the existing shared presenter; no slots were declared.
- Kept all Phase 09 requirement checkboxes pending until the phase-level criteria resolve, while recording passing Plan 09-02 coverage for BND-02 and BND-04.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Added line breaks between citation rows in the Markdown table**
- **Found during:** Task 09-02-03 golden review.
- **Issue:** The generated Markdown concatenated adjacent citation rows as `||`, so the source evidence was not a usable table.
- **Fix:** Added a newline to each rendered row and updated the reviewed golden.
- **Files modified:** `hosts/operator/storybook/operator_bundle.ex`, `hosts/operator/test/fixtures/bundles/failed_shipment.md`.
- **Verification:** Exact golden comparison and all 13 bundle tests passed.
- **Committed in:** `057091d`.

**2. [Rule 1 - Test bug] Load the bundle module before checking the render-evidence seam**
- **Found during:** Task 09-02-03 GREEN run.
- **Issue:** `function_exported?/3` returned false because the module had not yet been loaded in that test order.
- **Fix:** Use `Code.ensure_loaded/1` before checking the function, preserving a meaningful RED assertion before the implementation exists.
- **Files modified:** `hosts/operator/test/bundle_test.exs`.
- **Verification:** The reproducibility focus passed 2/2 and the full bundle file passed 13/13.
- **Committed in:** `057091d`.

**Total deviations:** 2 auto-fixed (Rule 1).
**Impact on plan:** Both fixes were required for correct source evidence formatting and a reliable focused test seam; no product scope or dependency was added.

## Issues Encountered

- `mix format --check-formatted` reports existing unformatted regions elsewhere in the two legacy files. The task-specific hunks were formatted; unrelated existing formatting was left unchanged.
- No authentication gates, package installs, skipped tests, or unrun plan verifications.

## User Setup Required

None.

## Next Phase Readiness

- Plan 09-02 is complete. Plan 09-03 remains unstarted; the next action is for the execute-phase orchestrator to run the wave-level gate and then dispatch Plan 09-03.
- BND-01–05 remain pending until the Phase 09 criteria resolve. The guard aggregate remains open, Walking Skeleton remains blocked, R9 remains denied and unconsumed, SEC-01 remains Pending with Controls, and the local `act` stop remains unchanged.
- Current checkout at handoff: `/Users/jon/projects/fablebook` on branch `gsd/phase-09-generate-the-fixed-scenario-bundle`; Plan 09-02 commits are local and unpushed. The ignored user file `lib/.DS_Store` remains preserved.

---
*Phase: 09-generate-the-fixed-scenario-bundle*
*Completed: 2026-12-01*

## Self-Check: PASSED

- Summary and golden files exist.
- All six measured plan commits are ancestors of the current checkout HEAD.
