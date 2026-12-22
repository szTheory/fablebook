---
phase: 30-driver-app-screens
plan: 03
subsystem: ui
tags: [phoenix-liveview, recorded-outputs, manifest, catalog-coverage, foundations, copy-scope, driver-app]

# Dependency graph
requires:
  - phase: 30-driver-app-screens
    provides: The driver Story, its ten Scenarios and the driver proof block from 30-01 and 30-02
provides:
  - Regenerated manifest fixtures with the driver Story and component contract
  - The reload duplicate-subject position pin (line 41) and the exact compiled-ID pin
  - The flipped canon coverage expectations and their renamed test
  - The Driver app copy scope test and the narrow Foundations citation assertion
affects: [31 journey and browser proof]

actuals:
  tokens: 11497
  tasks: 3
  commits: 3
plan_head_before: 71b2cffd4e6594a4aaa207473f0b3ffca8faaa66
plan_head_after: d79c1cd

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Regenerate recorded outputs from the compiled catalog, then pin the tools' own reported values"
    - "Scope a copy scan and a Foundations citation assertion to one Section without widening the operator tests"

key-files:
  created: []
  modified:
    - hosts/operator/test/fixtures/manifest/index.json
    - hosts/operator/test/fixtures/manifest/components.json
    - hosts/operator/test/catalog_reload_test.exs
    - bin/verify_operator_host_prod
    - hosts/operator/test/canon_test.exs
    - hosts/operator/test/canon_copy_test.exs
    - hosts/operator/test/catalog_ui_test.exs
    - hosts/operator/test/fixtures/bundles/bulk_reassignment.json

key-decisions:
  - "Regenerate both manifest fixtures with `MIX_ENV=test mix fablebook.manifest`; never hand-edit either file."
  - "Take the reload position pin and the compiled-ID pin from the tools' own output (41 and the probe string), not from the plan."
  - "Regenerate the bulk_reassignment bundle golden's scenario_source line with the same Builder the test uses, after confirming the only diff is 84 -> 90."
  - "Keep the Foundations change narrow: assert forty-four citation links, ten per driver card, with every pinned count unchanged and no new difference row."

patterns-established:
  - "Driver Section copy scope is its own test, so the Operator console scope test keeps its meaning."
  - "A recorded output missed by a plan is regenerated from its producer, not hand-edited, and carried by a Recorded-Output-Change trailer."

requirements-completed: [SHOWCASE-04, SHOWCASE-05, SHOWCASE-06]

coverage:
  - id: R1
    description: "The manifest fixtures record the driver Story, its ten Scenario source lines and the StopScreen component contract; `--check` is green."
    requirement: SHOWCASE-04
    verification:
      - kind: unit
        ref: "cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check"
        status: pass
    human_judgment: false
  - id: R2
    description: "The compiled catalog's exact Story/Scenario ID string and the reload diagnostic position match the tools' own output; dev and test agree."
    requirement: SHOWCASE-05
    verification:
      - kind: unit
        ref: "bin/verify_operator_host_prod"
        status: pass
      - kind: unit
        ref: "cd hosts/operator && MIX_ENV=test mix test test/catalog_reload_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: R3
    description: "The driver persona and job are cited, so orphan_personas and uncovered_jobs are [], and the canon test states that truth."
    requirement: SHOWCASE-06
    verification:
      - kind: unit
        ref: "cd hosts/operator && MIX_ENV=test mix test test/canon_test.exs test/dispatch_board_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: R4
    description: "All ten Driver app Scenarios scan clean and Delivered is the only status word; the two driver cards cite ten Scenarios each with every pinned Foundations count unchanged."
    requirement: SHOWCASE-06
    verification:
      - kind: unit
        ref: "cd hosts/operator && MIX_ENV=test mix test test/canon_copy_test.exs test/catalog_ui_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: R5
    description: "The phase gate is green locally: host suite, production boundary, canon checks and the root lane."
    requirement: SHOWCASE-06
    verification:
      - kind: unit
        ref: "bin/verify_operator_host"
        status: pass
      - kind: unit
        ref: "bin/verify_canon --check-canon && bin/verify_canon --self-test"
        status: pass
      - kind: unit
        ref: "mix ci"
        status: pass
    human_judgment: false

duration: 12min
completed: 2026-12-22
status: complete
---

# Phase 30 Plan 03: Recorded outputs and the phase gate Summary

**The recorded catalog outputs are current and pinned to the completed driver Story, the remaining cross-Section expectations state the new truth, the Driver app copy scope and the narrow Foundations change are proven, and the phase gate is green.**

## Performance

- **Duration:** 12 min
- **Tasks:** 3
- **Files modified:** 8
- **Commits:** 3 (measured from the plan ledger)

## Accomplishments

- `hosts/operator/test/fixtures/manifest/index.json` and `components.json` were regenerated from the compiled catalog: the `driver_app` Story with its ten Scenario rows and the `StopScreen.stop/1` component contract (attr order and line numbers) are now recorded, and `mix fablebook.manifest --check` is green.
- The duplicate-subject diagnostic position pin in `catalog_reload_test.exs` moved from 35 to 41 in all three places (the assertion, the tuple, and the position embedded in the other diagnostic's message), matching the compiler's own report.
- `bin/verify_operator_host_prod`'s exact `FABLEBOOK_IDS` pin now includes the ten driver IDs between `dispatcher_recovery/bulk_reassignment` and `scenario_controls/primary`, pasted from the probe's output; dev and test agree.
- `canon_test.exs` now asserts `orphan_personas == []` and `uncovered_jobs == []`, and its test name states that the driver persona and job are cited.
- `canon_copy_test.exs` has a separate Driver app scope: all ten Scenarios scan clean over text nodes and accessible names, and `Delivered` is the only status word (no `completed`, no `fulfilled`).
- `catalog_ui_test.exs` asserts the narrow Foundations change: forty-four `foundations-citation-link` entries in total, ten scoped to each driver card, links to `driver_next_stop`, `driver_long` and `driver_failed_stop`, no empty sentence, and every pinned count (12 glossary rows, 2 personas, 2 jobs, 8 contrast rows, 24 difference rows, 7 role rows, `Files checked` 5, `Provenance entries` 30) unchanged.

## Task Commits

Each task was committed atomically:

1. **Task 1: Regenerate the manifest and update the two pins** - `7f082b2` (chore)
2. **Task 2: Flip the canon expectation and rename the test** - `94e491b` (test)
3. **Task 3: Driver copy scope and the narrow Foundations change** - `d79c1cd` (test)

**Plan metadata:** committed with this SUMMARY (docs: complete plan)

## Files Created/Modified

- `hosts/operator/test/fixtures/manifest/index.json` - regenerated with the driver Story and ten Scenario source lines
- `hosts/operator/test/fixtures/manifest/components.json` - regenerated with the `driver_app` component contract
- `hosts/operator/test/catalog_reload_test.exs` - duplicate-subject position pin 35 -> 41
- `bin/verify_operator_host_prod` - exact compiled-ID pin extended with the ten driver IDs
- `hosts/operator/test/canon_test.exs` - `[]` expectations and the renamed test
- `hosts/operator/test/canon_copy_test.exs` - the Driver app scope tests and the `driver_scenarios/1` helper
- `hosts/operator/test/catalog_ui_test.exs` - the narrow Foundations citation test and the `card_slice/2` helper
- `hosts/operator/test/fixtures/bundles/bulk_reassignment.json` - `scenario_source.line` 84 -> 90 (the `operator_book.ex` shift)

## Decisions Made

- Both manifest fixtures are produced only by `MIX_ENV=test mix fablebook.manifest`; `--check` is the guard, so no hand edit is possible.
- The reload position and the compiled-ID pin were read from the compiler and the probe rather than typed from the plan, matching T-30-10.
- The bulk_reassignment bundle golden was regenerated through `Fablebook.Bundle.Builder` with the same redact and project root the test uses; a diff confirmed the only change is the source line, so the regeneration is honest and minimal.
- The Foundations assertion re-states the unchanged pinned counts in the same test, so a future drift in the narrow change is caught next to the counts it must not disturb.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Regenerated a recorded bundle golden the plan did not list**
- **Found during:** Task 3 (`bin/verify_operator_host`)
- **Issue:** `hosts/operator/test/generic_bundle_test.exs` failed because `hosts/operator/test/fixtures/bundles/bulk_reassignment.json` pinned `scenario_source.line` at 84. Adding the `driver_app` component entry to `operator_book.ex` in `30-01` shifted `DispatcherRecovery` down six lines (the same shift that moved the reload pin 35 -> 41), so the compiled line is now 90. The plan's `files_modified` list omitted this golden.
- **Fix:** Regenerated the golden with `Fablebook.Bundle.Builder` (the same call the test makes), confirmed by diff that the only change is `"line": 84 -> 90`, and left the markdown golden untouched (byte-identical).
- **Files modified:** `hosts/operator/test/fixtures/bundles/bulk_reassignment.json`
- **Commit:** `d79c1cd` (carries its own `Recorded-Output-Change:` trailer)

## Issues Encountered

None beyond the recorded-output golden above, which is the expected consequence of the `operator_book.ex` shift and is now carried by a trailer.

## User Setup Required

None - no external service configuration required.

## Deferred Issues

- Browser proof of driver geometry, fonts and console errors, the owner visual review and the operator `e2e` leg remain `not-run` in Phase 30; Phase 31 owns them.
- The pre-existing `.lx-driver` class collision noted in `30-02` was resolved by the `71b2cff` rename (the driver root is now `.lx-driver-screen`; the board's `.lx-driver` cell is unchanged).

## Next Phase Readiness

- Phase 30's phase gate is green locally: `bin/verify_operator_host`, `bin/verify_canon --check-canon`, `bin/verify_canon --self-test` and `mix ci` all pass on the committed head.
- The browser leg and owner review stay `not-run` for Phase 31.

## Hosted Receipt Blocker (external, not this plan)

The phase branch `gsd/phase-30-driver-app-screens` was pushed and PR #191 opened. The hosted run on the final head (`ffdafc0`) is **red**, but only on the dependency-audit jobs — not on any phase-30 work:

- `lint`, `core (1)`, `core (4)`, `floor (1-4)`, `dialyzer` and `e2e` all passed on that head, which proves the phase-30 code, tests, manifest, compiled-ID pin and production boundary are green in CI.
- `security`, `core (2)` and `core (3)` failed on `mix hex.audit` because a **new advisory published on 2026-12-22** — `EEF-CVE-2026-155471` (LOW, "Uploaded files can be read by every local user (Plug.Upload temporary directory)") — affects `plug < 1.21.0`, and the root, operator and vanilla locks pin `plug 1.20.5`. This affects any head, including `main`, and is unrelated to Phase 30.
- Run: https://github.com/szTheory/fablebook/actions/runs/51101380755

**Why it is not fixed here:** the fixed version is `plug 1.21.0` (per OSV). Bumping it is not a routine lock refresh: plug 1.21.0 changes `plug/lib/plug/builder.ex`, whose exact source is pinned in `test/fixtures/guards/exact_sources.tar.gz`, an archive the project treats as immutable and that prior dependency bumps (`7c444bd`, `69e5a46`, `19ba0a9`) never touched. Keeping the source evidence valid would require either mutating that archive or adding a new source-normalization mechanism — an architectural decision outside plan `30-03`. The attempted bump was reverted, leaving the phase head on the verified code.

**Recommended next step:** a standalone `fix(deps)` PR (the `19ba0a9` pattern) that bumps `plug` to `1.21.0` in the root, operator and vanilla locks, updates the boundary allowlist, the sweep-evidence lock overlay and the contract test, and — as a separate owner-signed decision — either regenerates the exact-sources archive for the changed plug source or adds a reviewed source normalization. Once that lands and the audit is green, re-run CI on the phase head to obtain the green receipt.

## Next Phase Readiness (blocked)

- The Phase 30 implementation is complete and locally green, but the hosted phase receipt is blocked by the external `plug` advisory above.
- Browser proof and owner review remain `not-run` for Phase 31.

---

*Phase: 30-driver-app-screens*
*Completed: 2026-12-22*

## Self-Check: PASSED

- FOUND: hosts/operator/test/fixtures/manifest/index.json
- FOUND: hosts/operator/test/fixtures/manifest/components.json
- FOUND: hosts/operator/test/catalog_reload_test.exs
- FOUND: bin/verify_operator_host_prod
- FOUND: hosts/operator/test/canon_test.exs
- FOUND: hosts/operator/test/canon_copy_test.exs
- FOUND: hosts/operator/test/catalog_ui_test.exs
- FOUND: hosts/operator/test/fixtures/bundles/bulk_reassignment.json
- FOUND: 7f082b2
- FOUND: 94e491b
- FOUND: d79c1cd
