---
phase: 27-canon-foundation-and-operator-board
plan: 05
subsystem: canon
tags: [adr, canon-verification, provenance, contract-guard, evidence]

requires:
  - phase: 27-01
    provides: "Fablebook.Canon.Frontmatter and Fablebook.Canon.Entry"
  - phase: 27-02
    provides: "Fablebook.Canon.Tokens, Scheme and Contrast"
  - phase: 27-03
    provides: "Fablebook.Canon.load/1, provenance, the host canon and the four-file font allowlist"
  - phase: 27-04
    provides: "The dispatch board, the opening Canvas and the host pins"
provides:
  - "ADR 0012 Phase 27 canon-format amendment"
  - "ADR 0020 Phase 27 host-topology amendment"
  - "bin/verify_canon with --check-canon, --check-source and --self-test"
  - "test/fablebook/canon/adr_amendments_test.exs"
  - "test/contract/canon_source_test.exs (own commit)"
affects: [28, 29, 31]

actuals:
  tokens: 8833
  tasks: 3
  commits: 3
  plan_head_before: a98694ba9820a6c4dd1ef804bcdd5cba4f72502e
  plan_head_after: ef2bccdd2f6800a10b89d6b5c4c0d2da7b7bfad9

tech-stack:
  added: []
  patterns:
    - "A standalone Elixir verifier that prepends the compiled ebin and refuses to run before mix compile"
    - "Fixed-mode verification: no user-supplied canon or cache path; an unrun check is not-run, never pass"
    - "A docs scan that normalizes whitespace and asserts both new headings plus the preserved prior text"
    - "A durable canon-source guard that scans provenance, copied bytes, asset types, loader writes, parser length and board surfaces"

key-files:
  created:
    - bin/verify_canon
    - test/fablebook/canon/adr_amendments_test.exs
    - test/contract/canon_source_test.exs
  modified:
    - docs/adr/0012-canon-format.md
    - docs/adr/0020-host-apps-dogfood.md

key-decisions:
  - "bin/verify_canon resolves the fixed host canon roots and never accepts a caller path; --check-source reads only the pinned cache and labels an absent or mismatched checkout not-run."
  - "The ADR amendments are append-only; the strict-subset and 500-line reversal-trigger text and the Phase 26 amendment are preserved verbatim."
  - "The canon-source guard landed in its own commit whose diff contains only test/contract/canon_source_test.exs."
  - "The guard scans the board module source, its extracted HEEx template and the .lx-board CSS block, because test/contract/style_attr_test.exs covers only lib/ and assets/js/."

patterns-established:
  - "Verification evidence names the exact command and the exact result; a check that did not run is not-run with a reason."
  - "A durable guard lands as its own commit so the implementation change set never edits test/contract/** or test/planning/**."

requirements-completed: [CANONCORE-03, CANONCORE-06]

coverage:
  - id: D1
    description: "bin/verify_canon validates the real host canon end to end, labels an absent or mismatched pinned cache not-run, and proves its structured error renderer on inline fixtures"
    requirement: CANONCORE-03
    verification:
      - kind: integration
        ref: "mix compile --warnings-as-errors && bin/verify_canon --check-canon"
        status: pass
      - kind: unit
        ref: "bin/verify_canon --self-test"
        status: pass
      - kind: integration
        ref: "bin/verify_canon --check-source"
        status: pass
    human_judgment: false
  - id: D2
    description: "ADR 0012 records separate journey files and the token profile; ADR 0020 records the one-Book/two-Sections topology, the later split and the cross-Book Journey limit"
    requirement: CANONCORE-06
    verification:
      - kind: unit
        ref: "mix test test/fablebook/canon/adr_amendments_test.exs --warnings-as-errors"
        status: pass
      - kind: integration
        ref: "mix test test/contract/docs_drift_test.exs --warnings-as-errors"
        status: pass
    human_judgment: false
  - id: D3
    description: "The durable canon-source guard asserts provenance, copied token bytes, fonts and licenses, asset types, the notice, loader purity, the parser cap and the board's no-leak surfaces"
    requirement: CANONCORE-03
    verification:
      - kind: integration
        ref: "mix test test/contract/canon_source_test.exs --warnings-as-errors"
        status: pass
      - kind: integration
        ref: "git show --name-only --format= HEAD"
        status: pass
    human_judgment: false

duration: 35min
completed: 2026-12-20
status: complete
---

# Phase 27 Plan 05: Canon ADRs, verification script and durable guard Summary

**Recorded the Phase 27 canon and host-topology decisions in the ADRs, scaffolded `bin/verify_canon` against the real host canon with honest `not-run` labels, and landed the durable canon-source guard in its own commit**

## Performance

- **Duration:** ~35 min
- **Completed:** 2026-12-20
- **Tasks:** 3
- **Files changed:** 5 (3 created, 2 modified)
- **Commits:** 3 task commits

## Accomplishments

- `bin/verify_canon` is an executable Elixir script that prepends the compiled `fablebook` ebin and refuses to run before `mix compile`.
- `--check-canon` loads `hosts/operator/design/brand` and `hosts/operator/design/product` through `Fablebook.Canon.load/1` and prints 12 `pass` lines: entry count and kinds, every entry's required fields, the pinned token hash, both schemes' roles, the eight contrast pairs and every provenance hash including both woff2 files and both OFL texts.
- `--check-source` compares the copied token and the four font/license files to the pinned cache only when the cache is present at commit `6189eb2f013496644ece948f287d69a6695c1156`; an absent or mismatched cache prints `not-run: <reason>` and exits 0.
- `--self-test` proves the structured renderer on a malformed entry, a missing required field, an invalid token value, a bad contrast pair and a bad provenance hash, and prints a 5/5 summary.
- ADR 0012 records separate `product/journeys/<id>.md` files, the DTCG 2025.10 profile, the `fablebook-scheme/v1` manifest and fail-closed resolver, the waived `typography.heading` override, the `--lx-*` namespace and deterministic cache-free resolution.
- ADR 0020 records one Logistify Book with the Operator console and Driver app Sections, one product canon over the brand canon, the directional three-Book split and the cross-Book Journey limit.
- `test/contract/canon_source_test.exs` guards the provenance identity and hashes, the host token bytes, the four font/license files and sizes, the asset-type allowlists, the name-not-cleared notice, the loader's cache-free read-only behavior, the parser's 500-line cap and the board's no-style/no-binding/no-chrome/no-Signal surfaces.

## Task Commits

Each task was committed atomically:

1. **Task 1: Scaffold the canon verification script** - `1113684` (feat)
2. **Task 2: Record the canon format and host topology amendments** - `6dd3a97` (docs)
3. **Task 3: Add the durable canon-source guard** - `ef2bccd` (test)

The guard commit's diff is exactly `test/contract/canon_source_test.exs`.

## Files Created/Modified

- `bin/verify_canon` - `--check-canon`, `--check-source`, `--self-test`, the fixed canon/cache paths and the structured error renderer
- `docs/adr/0012-canon-format.md` - the Phase 27 canon-format amendment
- `docs/adr/0020-host-apps-dogfood.md` - the Phase 27 host-topology amendment
- `test/fablebook/canon/adr_amendments_test.exs` - both headings, the key clauses, the preserved Phase 26 heading and the strict-subset/reversal text
- `test/contract/canon_source_test.exs` - the durable canon-source and board-hygiene guard

## Decisions Made

- The verifier accepts no caller path: the canon roots and cache path are fixed, and only the three documented modes are dispatched.
- `--check-source` never prints `pass` for a check it did not run; an absent or wrong-commit cache is `not-run` with a reason and exit 0.
- The ADR amendments are append-only; no prior amendment or rule was removed or lowered.
- The guard scans the board source, its extracted HEEx template and the `.lx-board` CSS block because the library `style_attr_test` covers only `lib/` and `assets/js/`.
- The guard landed as its own commit on the phase branch; the commit diff contains only the guard file.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] The guard landed as its own commit on the phase branch**
- **Found during:** Task 3
- **Issue:** The plan says "on a branch created from the implementation head"; the sequential executor must stay on the phase branch and must not create a parallel checkout.
- **Fix:** Committed only `test/contract/canon_source_test.exs` as its own commit on the phase branch. The durable separation and the task's `git show --name-only --format= HEAD` check are preserved; the orchestrator can still open the guard as its own PR.
- **Files modified:** `test/contract/canon_source_test.exs`
- **Commit:** `ef2bccd`

**2. [Rule 1 - Bug] The guard commit was amended once to apply `mix format`**
- **Found during:** `mix ci` (the `format --check-formatted` step)
- **Issue:** The first guard commit was not formatted.
- **Fix:** Formatted the file and amended the guard commit; the amended diff still names only `test/contract/canon_source_test.exs`.
- **Files modified:** `test/contract/canon_source_test.exs`
- **Commit:** `ef2bccd`

## Issues Encountered

- The first self-test used a frontmatter fixture without the `---` delimiters, so the parser failed at the opening delimiter instead of the unquoted date; the fixture now uses the real document shape.
- `--check-source` ran against the present pinned cache (5/5 pass). A separate absent-cache probe moved the cache aside, confirmed `not-run: pinned source cache is absent...` with exit 0, and restored the cache.

## Verification

- `mix compile --warnings-as-errors && bin/verify_canon --check-canon`: exit 0, `canon check: 12/12 passed`.
- `bin/verify_canon --self-test`: exit 0, `self-test: 5/5 passed`.
- `bin/verify_canon --check-source`: exit 0, `source check: 5/5 passed` (cache present at the pinned commit); the absent-cache probe printed `not-run` and exited 0.
- `bin/verify_canon --unknown`: exit 2 with usage.
- `mix test test/fablebook/canon/adr_amendments_test.exs --warnings-as-errors`: 5 passed.
- `grep -c "## Amendment (Phase 27 canon foundation, 2026-12-20)" docs/adr/0012-canon-format.md`: 1.
- `grep -c "## Amendment (Phase 27 topology, 2026-12-20)" docs/adr/0020-host-apps-dogfood.md`: 1.
- `mix test test/contract/docs_drift_test.exs --warnings-as-errors`: 9 passed.
- `mix test test/contract/canon_source_test.exs --warnings-as-errors`: 9 passed.
- `git show --name-only --format= HEAD`: exactly `test/contract/canon_source_test.exs`.
- `mix test test/planning/contract_rule_test.exs --warnings-as-errors`: 13 passed.
- `mix test test/fablebook/canon test/contract/canon_source_test.exs test/contract/docs_drift_test.exs --warnings-as-errors`: 143 passed (1 property, 142 tests).
- `mix ci`: 1451 passed (34 properties, 1417 tests), 10 excluded, exit 0.
- `(cd hosts/operator && MIX_ENV=dev mix fablebook.manifest --check)`: `Manifest is current`.
- `bin/verify_operator_host`: 46 passed, root dependency boundary self-test passed, root test-only boundary passed, `operator host production verification passed`, compiled IDs `dispatch_board/dispatch_board,dispatcher_recovery/failed_shipment,dispatcher_recovery/bulk_reassignment,scenario_controls/primary,scenario_empty_controls/primary`.
- `mix.exs`, `mix.lock` and `mix.floor.lock` are unchanged; no dependency was added.
- No gate was lowered; `test/contract/**` and `test/planning/**` were not edited in the implementation change set.

## Evidence Labels

- **Exact-head hosted CI run:** `not-run` — this executor did not push the phase branch or open the PR; the orchestrator owns the push/PR and the hosted run. No hosted run link exists to record yet.
- **Local browser overflow measurement:** `not-run` — the operator host has no browser harness until Phase 29; `bin/verify_e2e` targets `hosts/vanilla` only, so it cannot measure the operator board at the Canvas width. The structural CSS/markup invariants from Plan 04 remain the automated evidence, and no browser pass is claimed.

## Threat Model Coverage

- T-27-26: `--check-source` prints `not-run` with a reason for an absent or mismatched cache and exits 0; it never prints `pass` for an unrun check.
- T-27-27: The guard landed in its own commit; `git show --name-only --format= HEAD` names only the guard file, and the contract-rule test is green.
- T-27-28: The docs scan asserts both new headings and the preserved prior text; no amendment was deleted.
- T-27-29: `bin/verify_canon` accepts only the three fixed modes and fixed paths; it performs reads only.

## Known Stubs

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- Phase 28 can extend `bin/verify_canon` into `lint`/`pre_push` and add citation enforcement without changing the fixed-mode contract.
- Phase 29 owns the operator browser harness and the hosted geometry measurement; the local measurement remains `not-run` until then.
- The canon-source guard is in place as a separate commit and can be opened as its own PR by the orchestrator.

---

*Phase: 27-canon-foundation-and-operator-board*
*Completed: 2026-12-20*

## Self-Check: PASSED

- All 3 created files exist: `bin/verify_canon`, `test/fablebook/canon/adr_amendments_test.exs`, `test/contract/canon_source_test.exs`.
- Task commits `1113684`, `6dd3a97` and `ef2bccd` are ancestors of HEAD.
- `bin/verify_canon --check-canon`, `--self-test` and the two contract tests are green; `mix ci`, the manifest check and `bin/verify_operator_host` are green.
