---
phase: 24-canvas-browser-proofs-and-e2e-lane
plan: 05
subsystem: documentation
tags: [verification-ledger, ci-performance, adr, host-fixture, e2e-receipt]

# Dependency graph
requires:
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 01
    provides: host-only Playwright harness and one digest-pinned e2e job
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 02
    provides: nonce CSP and the FIDEL-03 browser fidelity proof
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 03
    provides: navigation interception and the FIDEL-05/FIDEL-06 proofs
  - phase: 24-canvas-browser-proofs-and-e2e-lane
    plan: 04
    provides: FIDEL-04 containment and the row 8 reload observation
provides:
  - an eight-row 24-VERIFICATION ledger with honest verdicts and hosted evidence
  - the exact-head e2e receipt and a dated CI performance entry
  - the host README and ADR 0020 test-only wiring record and install/DX follow-up
affects: []

actuals:
  tokens: 7049
  tasks: 3
  commits: 3
  plan_head_before: b10d780a7510fdc040efa302929de9190640fded
  plan_head_after: 2ff3d552be7c2f9212554a75a886e9dbc2fc069d

tech-stack:
  added: []
  patterns:
    - "Ledger verdicts are limited to pass/fail/not-run; every pass cites a hosted run URL"
    - "The code-head run is cited in a PR file; the final-head link lives in the PR description"
    - "A CI performance entry records the lane's critical-path position, not a claimed speedup"

key-files:
  created:
    - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-VERIFICATION.md
    - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/evidence/24-e2e-receipt.md
  modified:
    - .planning/CI-PERFORMANCE.md
    - hosts/vanilla/README.md
    - docs/adr/0020-host-apps-dogfood.md
    - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-RESEARCH.md
    - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-PATTERNS.md
    - .planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-VALIDATION.md

key-decisions:
  - "The ledger cites code-head run 50552380412 (head 77521a4) and leaves the final-head link to the PR description."
  - "Rows 1, 2, 3, 4 and 8 are pass from the hosted e2e job; rows 5 and 6 stay not-run as out of scope per roadmap criterion 5."
  - "Row 7 is pass annotated hosted core partition 3; local superseded, because FIDEL-08 accepts a hosted link."
  - "The vanilla font proof is the host's configured sans stack; a font-file proof is not-run because vanilla ships no @font-face or font file."
  - "The e2e lane is 133 s and parallel under floor (1) at 363 s, so it adds no wall time; no safe CI change is identified."

requirements-completed: [FIDEL-08]

coverage:
  - id: D1
    description: "The host README and ADR 0020 record the test-only wiring and the install/DX follow-up; the phase-doc advisories are closed."
    requirement: null
    verification:
      - kind: unit
        ref: "MIX_ENV=test mix test test/fablebook/install_docs_test.exs (7 passed)"
        status: pass
      - kind: other
        ref: "grep checks for the README wiring, ADR amendment, resolved questions, pattern inventory and validation row 8"
        status: pass
    human_judgment: false
  - id: D2
    description: "24-VERIFICATION.md has exactly the v0.16 eight rows with pass/fail/not-run only, hosted links on every pass, and rows 5 and 6 not-run."
    requirement: "FIDEL-08"
    verification:
      - kind: other
        ref: "ledger structural check: eight rows, valid status vocabulary, hosted run URL, rows 5 and 6 not-run"
        status: pass
    human_judgment: false
  - id: D3
    description: "The exact-head e2e run's duration, longest job, critical path and queue are recorded, and CI-PERFORMANCE.md carries the dated entry."
    requirement: "FIDEL-07"
    verification:
      - kind: other
        ref: "gh run view 50552380412 --json event,conclusion,headSha,createdAt,jobs; receipt and CI-PERFORMANCE greps"
        status: pass
    human_judgment: false

# Metrics
duration: 9min
completed: 2026-12-19
status: complete
---

# Phase 24 Plan 05: Verification ledger, host wiring record and e2e receipt Summary

**The eight v0.16 browser-proof rows settled with hosted evidence, the host README and ADR 0020 test-only wiring record, and the exact-head e2e lane measured as parallel and off the critical path.**

## Performance

- **Duration:** 9 min
- **Started:** 2026-12-19T23:18:00Z
- **Completed:** 2026-12-19T23:27:00Z
- **Tasks:** 3
- **Files modified:** 8 (2 created, 6 modified)

## Accomplishments

- Added the test-only wiring to `hosts/vanilla/README.md`: the `browser_csp` plug, the `:browser_csp` pipeline and `canvas_pipeline: :browser_csp` mount option, the layout nonce, the copied `FablebookCanvas` hook and the `FABLEBOOK_E2E` test configuration. The old "no browser lane" limit now points at `bin/verify_e2e` and the `:browser` exclusion.
- Appended a dated Phase 24 amendment to ADR 0020 that calls each fixture deviation test-only, not a lowered gate, and records the absent library hook registration and the install/DX follow-up. ADR 0018 is cited for the copy-paste hook and host-only placement.
- Closed the phase-doc advisories: `24-RESEARCH.md` now has `## Open Questions (RESOLVED)` with inline resolutions, `24-PATTERNS.md` lists the smoke and reload tests, and `24-VALIDATION.md` attributes row 8 to `canvas_browser_reload_test.exs`.
- Wrote `24-VERIFICATION.md` with exactly the v0.16 eight rows. Rows 1, 2, 3, 4 and 8 are `pass` from code-head run 50552380412 and name the proving test; row 7 is `pass` annotated "hosted core partition 3; local superseded"; rows 5 and 6 are `not-run` as out of scope per roadmap criterion 5.
- Wrote `evidence/24-e2e-receipt.md` with the exact-head run, head SHA, event, queue (~24 s), e2e duration (133 s), longest job (floor (1), 363 s), critical path (363 s) and gate time (394 s), and recorded the two earlier container failures as the resolution path rather than proof.
- Added a dated `## Hosted Phase 24 e2e lane — 2026-12-19` entry to `CI-PERFORMANCE.md`: the e2e job is parallel and 230 s under the critical path, so no safe CI change is identified and every gate is preserved.

## Task Commits

Each task was committed atomically:

1. **Task 1: Record the test-only wiring in the host README and ADR 0020** — `0637058` (docs)
2. **Task 2: The eight-row verification ledger with honest verdicts** — `6220e5e` (docs)
3. **Task 3: Measure the exact-head e2e critical path and record it** — `2ff3d55` (docs)

**Plan metadata:** committed with the planning update after this SUMMARY.

## Files Created/Modified

- `.planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-VERIFICATION.md` — the eight-row ledger
- `.planning/phases/24-canvas-browser-proofs-and-e2e-lane/evidence/24-e2e-receipt.md` — the exact-head e2e receipt
- `.planning/CI-PERFORMANCE.md` — dated Phase 24 e2e entry
- `hosts/vanilla/README.md` — test-only wiring and the browser-lane limit
- `docs/adr/0020-host-apps-dogfood.md` — dated Phase 24 amendment and install/DX follow-up
- `.planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-RESEARCH.md` — resolved open questions
- `.planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-PATTERNS.md` — smoke and reload test inventory
- `.planning/phases/24-canvas-browser-proofs-and-e2e-lane/24-VALIDATION.md` — row 8 attributed to the reload test

## Decisions Made

- **Code-head vs final-head:** the ledger and receipt cite run 50552380412 on head `77521a4`; a file inside the PR cannot cite its own final-head run, so the final-head link goes in the PR description.
- **Rows 5 and 6 stay `not-run`:** panel styling and a visible event log need a UI-SPEC and owner review, which are out of scope per roadmap criterion 5. They are not converted into human items or passes.
- **Row 7:** the operator-host check now runs hosted on core partition 3; the historical local invocation is superseded, and FIDEL-08 accepts the hosted link.
- **Font proof:** vanilla ships no `@font-face` or font file, so the FIDEL-03 font proof is the host's configured sans stack; a font-file proof is `not-run` on vanilla.
- **CI conclusion:** the e2e lane is parallel and off the critical path; the run-to-run difference from the Phase 23 receipt is partition-leg variance, and no speedup or CI change is claimed.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

- The first ADR amendment label read `**Install/DX follow-up.**`, which failed the plan's case-sensitive `install/DX follow-up` grep. Reworded to `**The install/DX follow-up.**`; no content changed.
- Two earlier heads of the e2e lane failed in the container (`ImageOS` unset, then missing `unzip`). Both fixes landed before the green code-head run and are recorded in the receipt as the resolution path, not as evidence.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- FIDEL-08 is satisfied by `24-VERIFICATION.md`. FIDEL-07's measurement is recorded in the receipt and `CI-PERFORMANCE.md`.
- The final-head hosted run and the PR description remain the delivery receipt; this plan cites the code-head run only.

---

*Phase: 24-canvas-browser-proofs-and-e2e-lane*
*Completed: 2026-12-19*

## Self-Check: PASSED
