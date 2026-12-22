---
phase: 29-foundations-cheap-checks-and-operator-browser-harness
plan: 03
subsystem: testing
tags: [logcanon, retired-wording, glossary, voice, copy-check, unicode, verify-canon, operator-host]

# Dependency graph
requires:
  - phase: 27-logistify-design-canon
    provides: Catalog.canon entries, term data and the voice entry
  - phase: 29-foundations-cheap-checks-and-operator-browser-harness
    provides: term avoid lists, avoid_exceptions on shipment and job titles (29-01); the canon conformance checks and operator wiring (29-02)
provides:
  - data-derived retired-wording and thisNotThat copy checks over all 12 Operator console Scenarios
  - the shipment load exception asserted as load-bearing, not silently dropped
  - bin/verify_canon validation of every token file, entry body, term avoid list and job title
affects: [29-04, logcanon-05, operator-browser-harness]

actuals:
  tokens: 2877
  tasks: 3
  commits: 3
  plan_head_before: 64b73bdc5ac234eac031d217ebebb0553b26d7a5
  plan_head_after: ca761e5f2095b0b507607b912821dbe1e149f5a9

tech-stack:
  added: []
  patterns:
    - retired wording derived from canon data, never a hardcoded word list
    - NFC-normalized, case-insensitive Unicode word-boundary matching with \p{L}\p{N} lookarounds
    - accessible-name and text-node extraction through the vendored tokenizer, no browser
    - a recorded exception is proven load-bearing by matching the un-excepted set

key-files:
  created:
    - hosts/operator/test/canon_copy_test.exs
  modified:
    - bin/verify_canon
    - bin/verify_operator_host

key-decisions:
  - "The retired set is term data[avoid] minus data[avoid_exceptions] plus the eight voice Not this: phrases; no second matching rule is invented."
  - "Whole-word matching means the shipment exception is load-bearing for board_error's `Could not load shipments.`; board_loading's `Loading` is a distinct legitimate string that whole-word matching already permits."
  - "The copy checks inspect only Operator console Scenarios over text nodes and aria-label, title, placeholder, alt and value; Foundations, the chrome and canon prose are never scanned."
  - "The accented test uses the board's real German and French note copy (überschritten, reportée) rather than the plan's illustrative Straße/Rue de la Gare strings."
  - "bin/verify_canon enumerates brand and product *.tokens.json and loads the product files against the brand tokens, keeping every mode and root unchanged."

patterns-established:
  - "Data-derived copy check: forbidden wording comes from canon entries, and an exception is asserted, not dropped"
  - "Unicode matching: normalize both sides to NFC and lowercase, then bound with (?<![\\p{L}\\p{N}])…(?![\\p{L}\\p{N}])"
  - "Vendored-tokenizer extraction keeps rendered-text checks browser-free and dependency-free"

requirements-completed: [LOGCANON-05]

coverage:
  - id: D1
    description: "The retired-wording set is derived from each term's avoid list minus its avoid_exceptions plus the voice entry's eight Not this: phrases, and a seeded phrase fails with the phrase and Scenario id."
    requirement: LOGCANON-05
    verification:
      - kind: unit
        ref: "hosts/operator/test/canon_copy_test.exs#the rejected set is derived from term avoid lists and the voice Not this: phrases"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/canon_copy_test.exs#a seeded retired phrase fails with the phrase and Scenario id"
        status: pass
    human_judgment: false
  - id: D2
    description: "The shipment avoid word load is excepted; board_error's `Could not load shipments.` and board_loading's `Loading` pass, and the un-excepted load word matches the error copy, proving the exception is load-bearing."
    requirement: LOGCANON-05
    verification:
      - kind: unit
        ref: "hosts/operator/test/canon_copy_test.exs#the shipment avoid word load is excepted, and the board's error and loading copy pass"
        status: pass
    human_judgment: false
  - id: D3
    description: "All 12 Operator console Scenarios scan clean over text nodes and the five accessible names; the thisNotThat check stays on the same scope; a zero-string surface passes vacuously; accented German and French copy matches under NFC, case-insensitive boundaries."
    requirement: LOGCANON-05
    verification:
      - kind: unit
        ref: "hosts/operator/test/canon_copy_test.exs#all 12 Operator console Scenarios scan clean over text and accessible names"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/canon_copy_test.exs#the thisNotThat phrases are absent and the check stays on the Operator console scope"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/canon_copy_test.exs#a surface that renders zero strings passes vacuously and says so"
        status: pass
      - kind: unit
        ref: "hosts/operator/test/canon_copy_test.exs#accented German and French copy matches under NFC, case-insensitive word boundaries"
        status: pass
    human_judgment: false
  - id: D4
    description: "bin/verify_canon validates every brand and product token file, every entry body, every term avoid list and every job title, keeping its fixed modes, roots, lint wiring and self-test unchanged."
    requirement: LOGCANON-05
    verification:
      - kind: other
        ref: "bin/verify_canon --check-canon (19/19 passed)"
        status: pass
      - kind: other
        ref: "bin/verify_canon --self-test (6/6 passed)"
        status: pass
    human_judgment: false

duration: 16m
completed: 2026-12-22
status: complete
---

# Phase 29 Plan 03: Data-derived copy checks and the verify_canon delta Summary

Retired wording is now a data-derived contract: the Operator console board is checked against every glossary `avoid` term and the voice's eight `Not this:` phrases, the `load` collision is a recorded, load-bearing exception, and `bin/verify_canon` validates every token file, entry body, term avoid list and job title.

## Performance

- **Duration:** 16m (wall clock)
- **Started:** 2026-12-22T02:34:49Z
- **Completed:** 2026-12-22T02:50:21Z
- **Tasks:** 3
- **Files changed:** 3

## Accomplishments

- Added `hosts/operator/test/canon_copy_test.exs` with 8 tests: the retired set derives from term `data["avoid"]` minus `data["avoid_exceptions"]` plus the voice entry's eight `Not this:` phrases, with no hardcoded word list.
- The copy checks render each Operator console Scenario with `Render.render/3`, extract text nodes and the accessible names `aria-label`, `title`, `placeholder`, `alt` and `value` through `Fablebook.HTML.Tokenizer`, and match NFC-normalized, lowercased strings with Unicode word-boundary lookarounds.
- Pinned the `load` collision honestly: `shipment` records `avoid: [order, package, load]` and `avoid_exceptions: [load]`; `board_error`'s `Could not load shipments.` passes with the exception and is proven to fail against the un-excepted word, so the exception is load-bearing rather than vacuous.
- Covered all 12 Operator console Scenarios, the same-scope `thisNotThat` check, the zero-string vacuous pass, and accented German/French copy (`überschritten`, `reportée`, including an NFD input) under case-insensitive matching.
- Extended `bin/verify_canon` with `token_files_check/0`, `bodies_check/1`, `term_avoid_check/1` and `job_title_check/1`; `--check-canon` now runs 19 checks and `--self-test` stays 6/6, with modes, roots, lint and `bin/pre_push` wiring untouched.
- Wired the copy test into `bin/verify_operator_host`'s explicit operator suite.

## Task Commits

Each task was committed atomically:

1. **Task 1: End-to-end data-derived retired-wording check** - `2e5229a` (test)
2. **Task 2: Full copy check, accessible names and Unicode edges** - `4d9fa1c` (test)
3. **Task 3: bin/verify_canon entry, token-file, avoid and title checks** - `ca761e5` (chore)

**Plan metadata:** final docs commit (this SUMMARY, STATE.md, ROADMAP.md)

## Files Created/Modified

- `hosts/operator/test/canon_copy_test.exs` - retired-wording, `thisNotThat`, accessible-name, empty-surface and Unicode copy checks.
- `bin/verify_canon` - four new checks in `check_canon/0` and their helpers.
- `bin/verify_operator_host` - `canon_copy_test.exs` added to the explicit second `mix test` invocation.

## Decisions Made

- The retired set is data, not a literal: term `avoid` minus `avoid_exceptions`, plus the voice `Not this:` phrases.
- The `load` exception is proven load-bearing against `board_error`; `Loading` in `board_loading` is a separate legitimate string that whole-word matching already permits (it is not the whole word `load`).
- The copy scope is `story.section == "Operator console"` only; the scope test also asserts the scanned strings contain no Foundations marker, no `package` avoid word and no canon definition prose.
- The accented test uses the board's real German and French note copy rather than the plan's illustrative `Straße`/`Rue de la Gare` examples.
- `bin/verify_canon` loads product token files against the brand tokens, matching `Canon.load/1`.

## Deviations from Plan

### Planned adjustments (data-driven)

1. **Accent fixtures** - The plan's examples (`Straße`, `Rue de la Gare`, `é`) are not the board's copy. The test uses the actual German and French note strings (`Zustellfenster überschritten`, `Livraison reportée d’une heure`) and an NFD form, which exercises the same normalization and boundary rules.
2. **`Loading` and the exception** - Whole-word matching does not match `load` inside `Loading`; the test therefore proves the exception through `board_error`'s `Could not load shipments.` and asserts both scenarios pass. The term was not dropped.

### Auto-fixed Issues

None.

---

**Total deviations:** 0 auto-fixed; 2 data-driven adjustments recorded above.
**Impact on plan:** No scope change. The checks remain data-derived and start green on the current board.

## Issues Encountered

- **Pre-existing `catalog_reload_test` default-timeout failures.** The combined explicit suite reported 92/94 with two failures in `OperatorHost.CatalogReloadTest`, both disposable-Mix-project compiles hitting the default 60s per-test timeout. The other 87 tests pass, and `mix test test/catalog_reload_test.exs --timeout 300000` passes 7/7. This matches the pre-existing timeout documented in the 29-02 summary and is unrelated to this plan (no changed file is read by that test).

## Verification Evidence

- `cd hosts/operator && MIX_ENV=test mix test test/canon_copy_test.exs --warnings-as-errors` → 8 passed.
- `cd hosts/operator && MIX_ENV=test mix test test/{catalog_ui_test,canon_conformance_test,canon_copy_test,controls_copy_test,scenario_fixture_test,dispatch_board_test}.exs --warnings-as-errors` → 87 passed.
- `cd hosts/operator && MIX_ENV=test mix test test/catalog_reload_test.exs --timeout 300000` → 7 passed (default-timeout failures only).
- `bin/verify_canon --check-canon` → 19/19 passed; `bin/verify_canon --self-test` → 6/6 passed.
- Root `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict` (no issues) and `mix xref graph --format cycles --label compile-connected --fail-above 0` (no cycles) are clean.
- `test/contract/canon_verify_wiring_test.exs` and all `test/contract/**` / `test/planning/**` files are unmodified.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- LOGCANON-05's copy checks and `bin/verify_canon` delta are green in the existing operator suite and root lane.
- Plan 29-04 can add the operator browser harness without touching these files.

---
*Phase: 29-foundations-cheap-checks-and-operator-browser-harness*
*Completed: 2026-12-22*

## Self-Check: PASSED
