---
phase: 09-generate-the-fixed-scenario-bundle
plan: "01"
subsystem: host-bundling
tags: [elixir, phoenix, mix-task, source-evidence, artifact-security, otp-json]

requires:
  - phase: 08-first-inspectable-book-and-local-host-path
    provides: Pinned Logistify source manifest and lock plus the compiled operator Book and Scenario.
provides:
  - Fixed development/test Mix command that emits a Markdown and JSON bundle for the compiled failed-shipment Scenario.
  - Shared Phoenix component renderer used by the operator Canvas and bundle projection.
  - Focused tests for selection, source claims, output confinement, privacy projection, and Canvas parity.
affects: [09-02-contract-decision, 09-03-local-bundle-boundary]

actuals:
  tokens: 12357
  tasks: 2
  commits: 4
plan_head_before: 1270a6f8c894c0c84135cb542c7baa07d9800c55
plan_head_after: bf533b2697ff8541a141bd518ed8ce0d86ec38ca

tech-stack:
  added: []
  patterns:
    - Shared disconnected Phoenix function component for Canvas and bundle rendering.
    - Host-local fixed bundle task with stable OTP JSON encoding and staged directory publication.

key-files:
  created:
    - hosts/operator/storybook/mix/tasks/fablebook.bundle.ex
    - hosts/operator/storybook/operator_bundle.ex
    - hosts/operator/test/bundle_test.exs
    - lib/fablebook/error.ex
    - lib/fablebook/render.ex
  modified:
    - lib/fablebook/book_live.ex

key-decisions:
  - Keep bundle selection fixed to the compiled operator failed-shipment Scenario and reuse the Canvas presentation component.
  - Preserve the absent Contract as status `missing` with a JSON null declaration; BND-02 stays pending the owner decision in Plan 09-02.
  - Keep source verification, artifact projection, and publication inside the operator storybook tree, outside production source paths.

patterns-established:
  - The renderer accepts only empty disconnected globals and the literal `:canvas` or `:bundle` purpose.
  - Bundle provenance is projected from the pinned manifest and lock, with claim text tied to the verified excerpt pointer.
  - Output directories are confined to `_build/operator_host/bundles` and published as a complete staged pair.

requirements-completed: []
coverage:
  - id: D1
    description: The fixed local command writes the expected Markdown and JSON bundle for the compiled failed-shipment Scenario.
    verification:
      - kind: integration
        ref: "mix fablebook.bundle operator/dispatcher_recovery/failed_shipment --out <task-owned build directory>"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/bundle_test.exs#the fixed command writes the inspected bundle and accepts an identical repeat"
        status: pass
    human_judgment: false
  - id: D2
    description: The generated Scenario markup matches the actual host Canvas fragment after the approved sanitization.
    verification:
      - kind: integration
        ref: "hosts/operator/test/bundle_test.exs#the actual Canvas fragment matches the generated presentation"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/operator_host_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: The bundle records that current Book and Scenario metadata have no declared component Contract.
    verification:
      - kind: unit
        ref: "hosts/operator/test/bundle_test.exs#the fixed command writes the inspected bundle and accepts an identical repeat"
        status: pass
    human_judgment: false
  - id: D4
    description: Whether to add a component Contract remains an owner decision in Plan 09-02.
    verification: []
    human_judgment: true
    rationale: The existing compiled Story metadata, Catalog projection, and private renderer declare no Contract; rendered markup is not authority to infer one.

duration: 43min
completed: 2026-11-30
status: complete
---

# Phase 09 Plan 01: Generate the fixed Scenario bundle Summary

**A fixed, source-pinned operator Scenario bundle now shares the Canvas renderer and publishes a sanitized Markdown/JSON pair under the local operator build directory.**

## Performance

- **Duration:** 43 minutes
- **Started:** 2026-11-30T17:10:55Z
- **Completed:** 2026-11-30T17:53:18Z
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments

- Added the development/test-only `mix fablebook.bundle` command for the single compiled failed-shipment Scenario. It verifies the pinned source, binds the Scenario's claims to the approved excerpt pointers, sanitizes the shared render fragment, and stages both artifacts before publication.
- Extracted the operator HEEx presentation into `Fablebook.Render`; the Canvas uses that same component while preserving the wrapper, navigation, host pipeline, and arity-one LiveView result path.
- Added host tests for fixed selection, malformed arguments, citation failures, stable output, symlink and traversal rejection, privacy filtering, Contract status, and actual Canvas parity.

## Contract Source Trace

`OperatorHost.Book.DispatcherRecovery` declares Scenario title, description, state, and a zero-arity function that returns the visible fields and citations. Its compiled Catalog entry projects only identity, title, description, module, function, and arity. The previous private `BookLive` renderer displayed those returned presentation fields and contained no Contract metadata. The generated pair therefore records `contract.status: missing` and `contract.declaration: null`, and the Markdown says it does not infer a Contract from HTML. BND-02 remains pending the blocking owner decision in Plan 09-02.

## Verification

- `bin/verify_logistify_source --check-pinned` passed.
- The exact tracer command compiled with `--warnings-as-errors`, generated both nonempty artifacts, and passed the schema, selector, browser-status, and shipment-content assertions.
- Focused boundary suite: 7 passed, 3 excluded.
- Bundle plus existing operator host suite: 29 passed.
- The JSON-null regression had verified RED evidence (`RED_EVIDENCE_OK`) before the `:null` fix; the final focused and full suites passed.
- At `bf533b2`, `MIX_ENV=test mix ci` passed: 468 tests passed, 10 excluded, and the strict compile, Credo, xref, and docs checks were clean.
- The exact CI source preparation passed, including source-fetcher and verifier self-tests plus pinned-source verification. The operator host suite passed 19 tests, and `bin/verify_operator_host_prod` passed.
- `bin/planning_health --stage execute --phase 9` passed after the gate fixes. The UI safety gate correctly reported no frontend files or UI spec for this phase.

## Task Commits

1. **Task 1: Generate an inspectable bundle through the real compiled Scenario and Canvas renderer** — `668d429` (`feat`).
2. **Task 2: Exercise selection, evidence, Canvas parity and denied output paths** — `2f283af` (`test`, verified RED), `e516ee1` (`fix`, GREEN), and `5d1ec0c` (`test`, corrected Canvas fragment extraction).
3. **Wave-1 gate fixes** — `500e46e` (explicit Phoenix HTML Safe alias for strict Credo) and `bf533b2` (serialize the live planning-state ownership check).

## Files Created/Modified

- `lib/fablebook/error.ex` — narrow renderer error value.
- `lib/fablebook/render.ex` — shared disconnected operator Scenario component and validation.
- `lib/fablebook/book_live.ex` — Canvas adapter to the shared renderer with unavailable-state fallback.
- `hosts/operator/storybook/operator_bundle.ex` — fixed source verification, safe projection, sanitizer, stable serialization, and staged publication.
- `hosts/operator/storybook/mix/tasks/fablebook.bundle.ex` — fixed Mix task argument and environment boundary.
- `hosts/operator/test/bundle_test.exs` — host behavior, output boundary, privacy, and Canvas parity coverage.
- `test/planning/planning_state_test.exs` — serialize the test that reads the live planning directory tree.

## Decisions Made

- Kept the command limited to one exact Catalog identity and the operator host's non-production storybook source path.
- Encoded the missing Contract declaration as JSON null, preserving the difference between missing evidence and the literal string `nil`.
- Left BND-01, BND-02, BND-03, BND-04, and BND-05 pending because this is only Plan 09-01; no Phase 09 requirement is marked complete here.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Read verified citation claims from the normalized excerpt map**
- **Found during:** Task 1 tracer verification.
- **Issue:** Excerpts were normalized with atom keys, but the projection read the claim using a string key, causing the public-content check to reject the valid fixed Scenario.
- **Fix:** Read the normalized `claim` field and retain the same bounded error on invalid content.
- **Files modified:** `hosts/operator/storybook/operator_bundle.ex`.
- **Verification:** Pinned-source check and exact tracer command passed.
- **Committed in:** `668d429`.

**2. [Rule 1 - Bug] Clean staging after failed writes**
- **Found during:** Task 1 implementation review.
- **Issue:** A staging directory could remain when writing either artifact failed before publication.
- **Fix:** Put cleanup in an `after` block covering every staging outcome.
- **Files modified:** `hosts/operator/storybook/operator_bundle.ex`.
- **Verification:** Focused and full bundle tests passed; successful tracer left no scratch directory.
- **Committed in:** `668d429`.

**3. [Rule 1 - Bug] Encode absent Contract as JSON null**
- **Found during:** Task 2 RED run.
- **Issue:** OTP's encoder serialized Elixir `nil` as the string `"nil"`, which misrepresented the absent declaration.
- **Fix:** Use OTP's `:null` JSON value and assert the decoded null in the fixed-command test.
- **Files modified:** `hosts/operator/storybook/operator_bundle.ex`, `hosts/operator/test/bundle_test.exs`.
- **Verification:** TDD evidence passed the RED classifier; focused suite passed 7/7 afterward.
- **Committed in:** `2f283af` (RED) and `e516ee1` (GREEN).

**4. [Rule 1 - Test bug] Balance Canvas div boundaries by source offsets**
- **Found during:** Full bundle and host suite.
- **Issue:** The parity-test helper summed tag lengths instead of preserving their offsets, truncating the extracted Canvas fragment.
- **Fix:** Track each tag's byte offset through the matching outer `div`.
- **Files modified:** `hosts/operator/test/bundle_test.exs`.
- **Verification:** Focused parity check and full 29-test suite passed.
- **Committed in:** `5d1ec0c`.

**5. [Rule 1 - Build gate] Use an explicit Phoenix HTML Safe alias**
- **Found during:** Full `mix ci` Credo check.
- **Issue:** Credo rejected the nested-module alias used for `Phoenix.HTML.Safe`.
- **Fix:** Add `alias Phoenix.HTML.Safe` and call `Safe.to_iodata/1`.
- **Files modified:** `lib/fablebook/render.ex`.
- **Verification:** Strict Credo and the full root CI suite passed.
- **Committed in:** `500e46e`.

**6. [Rule 1 - Test isolation] Serialize the live planning-state check**
- **Found during:** Clean-checkout full-suite run.
- **Issue:** The async ownership test could inspect `.planning/phases` while another suite temporarily installed read-only evidence symlinks there.
- **Fix:** Run the planning-state test module synchronously so it checks the stable workspace after those aliases are removed.
- **Files modified:** `test/planning/planning_state_test.exs`.
- **Verification:** The planning tests passed, and the full 468-test root suite passed.
- **Committed in:** `bf533b2`.

### Plan Sequencing Note

Task 09-01-02 is marked TDD-applicable but follows the already committed tracer implementation in Task 09-01-01. That order prevented a feature-wide RED before implementation. The discovered JSON-null defect did follow a verified RED → GREEN cycle, and the remaining tests exercise the delivered behavior.

**Total deviations:** 6 auto-fixed issues and 1 plan-sequencing note.
**Impact on plan:** The two additional gate fixes were narrowly scoped to strict Credo and a flaky planning-state test. No dependency, endpoint, Contract declaration, or product scope was added.

## Issues Encountered

- The plan's pre-edit baseline command failed with the expected “task could not be found” result. After implementation the fixed invocation and both artifact assertions passed.
- The initial full-suite run exposed a test-only Canvas fragment extraction error; it was corrected and the complete suite then passed.
- The first workspace package test also picked up an ignored user-owned `lib/.DS_Store`; that file was preserved, and the exact commit was validated in a clean checkout.
- The clean checkout needed the pinned brand-source preparation that CI runs before operator tests. After those source checks passed, the operator suite and production-boundary check passed.

## User Setup Required

None - no external service or configuration is needed.

## Next Phase Readiness

Plan 09-01 is complete. Plans 09-02 and 09-03 remain unfinished. Preserve the existing safety stops and local `act` stop. The next executor may prepare Plan 09-02 but must stop at its blocking Contract decision; the owner must decide before BND-02 can be resolved. Do not infer a Contract from rendered HTML.

---
*Phase: 09-generate-the-fixed-scenario-bundle*
*Completed: 2026-11-30*

## Self-Check: PASSED

- Summary file exists at the plan output path.
- All task commits and wave-1 gate fixes are ancestors of the current checkout head `bf533b2`.

## Post-review updates — 2026-12-01

- The source-only UI review found that the Canvas needed the explicit fictional and uncleared Logistify notice required by D-02. The shared renderer now includes it, and the bundle parity plus operator host view tests assert the wording (`b296a81`, `28ada32`, `cb96d98`).
- The follow-up UI review confirms the disclosure is present; remaining color, font, spacing, and copy-polish observations are advisory. Browser checks remain `not-run` by phase decision.
- The later source review also found and fixed duplicate source-pointer overwrites in the bundle projection (`d19c8c3`); the regression test rejects duplicates before artifact construction.
