---
phase: 28-citation-enforcement-and-operator-state-set
plan: "05"
subsystem: verification
tags: [canon, verify-canon, lint, pre-push, provenance, contract-guard, hosted-ci]

requires:
  - phase: 28-citation-enforcement-and-operator-state-set
    provides: Product Sections, driver entries and duplicate-title rejection (Plan 03), and the operator state set (Plan 04)
provides:
  - Notice, Section-reference and provenance-entry checks in bin/verify_canon with a sixth self-test case
  - bin/verify_canon --check-canon in the existing lint job and bin/pre_push, no new job or workflow
  - The "ten console cases: one light, nine dark" wording correction in SHOWCASE-02 and the Phase 28 criterion
  - A test-only wiring guard PR and the hosted exact-head CI receipt
affects: [29, 30, 31]

actuals:
  tokens: 3216
  tasks: 3
  commits: 3
  plan_head_before: 5362333c8edd3785f4b59ee015e2452a164e66ba
  plan_head_after: 15e8476b77f782cb2cfd1f6fdf57cc7cdb064dd4

tech-stack:
  added: []
  patterns:
    - "Fixed-mode script checks: each check returns {label, :pass | {:fail, reason}} and summarize/2 owns the exit code"
    - "Self-test as the script's RED/GREEN harness: each new check is proven fail-first before it is trusted"
    - "ADR 0021 guard separation: a new contract file lands on its own test-only branch/PR stacked on the implementation"

key-files:
  created:
    - test/contract/canon_verify_wiring_test.exs
  modified:
    - bin/verify_canon
    - bin/pre_push
    - .github/workflows/ci.yml
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md

key-decisions:
  - "The provenance-entry check requires every loaded canon file to be listed and every listed file to exist on disk, not strict set equality: Layers.merge/2 dedupes the product orange-not-status rule over the brand one, so 28 loaded entries never equal 29 provenance listings."
  - "The sixth self-test case proves duplicate Section titles fail through Entry.validate_set/1 and names both files."
  - "The wiring guard is committed on test/28-05-canon-verify-wiring-guard (PR #187) stacked on the implementation PR; ci_shape_test.exs and ci_scripts_test.exs are untouched."
  - "The hosted exact-head CI receipt is the Phase 28 delivery evidence; browser geometry stays not-run until the Phase 29 harness."

patterns-established:
  - "A script check that reads authored canon is proven with temporary seeds reverted via git checkout on the exact files"
  - "The lint wiring is one added step; ci.yml moves 239 -> 240 lines under the 250 cap with exactly three workflows"

requirements-completed: [CANONCORE-05]

coverage:
  - id: D1
    description: "bin/verify_canon validates entries, tokens, provenance, the notice, Section references and provenance entries; the fixed modes and paths are preserved"
    requirement: CANONCORE-05
    verification:
      - kind: integration
        ref: "bin/verify_canon --check-canon"
        status: pass
      - kind: integration
        ref: "bin/verify_canon --self-test (6/6)"
        status: pass
      - kind: integration
        ref: "seeded notice, Section-reference and provenance-entry violations each print fail and exit 1, then revert"
        status: pass
      - kind: integration
        ref: "bin/verify_canon --check-source prints not-run and exits 0 with the cache absent"
        status: pass
    human_judgment: false
  - id: D2
    description: "The canon check runs in the existing lint job and bin/pre_push with no new job or workflow and ci.yml at 240 lines"
    requirement: CANONCORE-05
    verification:
      - kind: integration
        ref: "bin/pre_push (canon check after xref)"
        status: pass
      - kind: integration
        ref: "wc -l .github/workflows/ci.yml == 240; ls .github/workflows/*.yml == 3"
        status: pass
    human_judgment: false
  - id: D3
    description: "The wiring guard is a separate test-only PR and the existing contract tests are unedited"
    requirement: CANONCORE-05
    verification:
      - kind: integration
        ref: "mix test test/contract/ci_shape_test.exs test/contract/canon_verify_wiring_test.exs --warnings-as-errors (179 passed)"
        status: pass
      - kind: integration
        ref: "PR #187 (test-only branch) green hosted run 50820274456"
        status: pass
    human_judgment: false
  - id: D4
    description: "Both wording occurrences read 'ten console cases: one light, nine dark'"
    requirement: CANONCORE-05
    verification:
      - kind: integration
        ref: "grep in .planning/REQUIREMENTS.md and .planning/ROADMAP.md"
        status: pass
    human_judgment: false
  - id: D5
    description: "The phase receipt is a green hosted exact-head CI run with its link recorded"
    requirement: CANONCORE-05
    verification:
      - kind: integration
        ref: "https://github.com/szTheory/fablebook/actions/runs/50820067015 (head 15e8476)"
        status: pass
    human_judgment: false

duration: 40min
completed: 2026-12-21
status: complete
---

# Phase 28 Plan 05: Canon verify wiring, wording correction and hosted receipt Summary

**`bin/verify_canon --check-canon` now validates the name-not-cleared notice, the Section references and the provenance entry list, runs in the existing lint job and `bin/pre_push` without a new job, the console-case wording reads "ten console cases: one light, nine dark", and the phase carries a green hosted exact-head CI run with the wiring guard in its own test-only PR.**

## Performance

- **Duration:** 40 min
- **Started:** 2026-12-21T13:43:00Z
- **Completed:** 2026-12-21T14:23:00Z
- **Tasks:** 3
- **Commits:** 3 on the phase branch (plus 1 guard commit on its own branch)
- **Files changed:** 5 on the phase branch (6 including the guard file)

## Accomplishments

- Added `notice_check/1`: `provenance["notices"]` must contain a case-insensitive "not cleared" string and `hosts/operator/storybook/operator_book.ex` must contain "not cleared for real-world use".
- Added `section_reference_check/1`: every Section declares a nonempty title, every persona and job declares a `section:` naming a declared Section id, every Section is referenced by at least one persona and one job, and titles are unique.
- Added `provenance_entry_check/2`: every loaded canon file appears in `provenance["entries"]` and every listed entry exists on disk. Implemented as containment plus existence because `Layers.merge/2` dedupes the product `orange-not-status` rule over the brand one (28 loaded vs 29 listed).
- Added a sixth self-test case (`self_duplicate_section/0`) proving `Fablebook.Canon.Entry.validate_set/1` rejects two same-title Sections and names both files; `--self-test` prints `self-test: 6/6 passed`.
- Added `bin/verify_canon --check-canon` to `bin/pre_push` after the xref step and one `lint` step to `.github/workflows/ci.yml`; `ci.yml` moved 239 to 240 lines and exactly three workflows remain.
- Created `test/contract/canon_verify_wiring_test.exs` on `test/28-05-canon-verify-wiring-guard` (PR #187) asserting the single lint invocation, the pre-push line, the fixed modes and roots, the three-workflow count and the 250-line cap.
- Corrected `(eight of nine console cases are dark)` to `(ten console cases: one light, nine dark)` in `SHOWCASE-02` and the Phase 28 success criterion.
- Recorded the green hosted exact-head CI run in the SUMMARY and PR #186.

## Task Commits

Each task was committed atomically on the phase branch:

1. **Task 1** - `794d6f0` (feat): add notice, section and provenance-entry canon checks
2. **Task 2** - `1949076` (feat): run the canon check in the lint job
3. **Task 3** - `15e8476` (docs): correct the console-case wording to ten cases

**Guard (separate test-only branch, PR #187):** `fdbae01` (test): guard the canon verify wiring in lint and pre_push

**Plan metadata:** committed after this SUMMARY (docs: complete plan)

## Files Created/Modified

- `bin/verify_canon` - `@book_file`, `notice_check/1`, `section_reference_check/1`, `provenance_entry_check/2`, `self_duplicate_section/0` and the sixth self-test case
- `bin/pre_push` - `bin/verify_canon --check-canon` after xref
- `.github/workflows/ci.yml` - one `lint` step; 240 lines
- `test/contract/canon_verify_wiring_test.exs` - the wiring guard (separate test-only branch/PR)
- `.planning/REQUIREMENTS.md` - SHOWCASE-02 wording
- `.planning/ROADMAP.md` - Phase 28 success criterion 3 wording (content only; the progress table remains the orchestrator's)

## Decisions Made

- **Provenance entries are containment, not equality.** The plan's literal "sorted set equal" cannot hold: `Layers.merge/2` keys entries by `{kind, id}` and the product `orange-not-status` rule overrides the brand one, so the merged canon has 28 entries while `provenance["entries"]` lists 29 files. The check enforces what behavior Test 3 and acceptance criterion 1 state: every loaded canon file is listed and every listed file exists on disk.
- **Self-test is the script's TDD harness.** The RED state was captured before editing (`self-test: 5/5`, `canon check: 12/12`) and the GREEN state after (`self-test: 6/6`, `canon check: 15/15`). A split commit would require a broken intermediate script, so the script and its self-test case land together.
- **Guard separation under ADR 0021.** The guard is a new file on its own branch stacked on the implementation PR; the implementation PR does not include it, and `ci_shape_test.exs` / `ci_scripts_test.exs` are unedited.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The provenance-entry strict-equality wording contradicts the merged canon**
- **Found during:** Task 1, first `--check-canon` run
- **Issue:** The plan said the sorted provenance entry set must equal the sorted loaded canon file set. `Canon.load/1` returns merged entries, and `Layers.merge/2` dedupes the product `orange-not-status` rule over the brand one, so the loaded set has 28 files while `provenance["entries"]` lists 29. Strict equality would fail the real canon, contradicting behavior Test 1 and acceptance criterion 1.
- **Fix:** Implemented the behavior the plan's Test 3 and acceptance criterion define: every loaded canon file must be listed in `provenance["entries"]`, and every listed entry must exist on disk. Proven with two seeds (a missing listed file and a ghost listed file), both failing loudly and reverted.
- **Files modified:** `bin/verify_canon`
- **Commit:** `794d6f0`

### Notes

- The orchestrator owns the ROADMAP progress-table write. This plan corrected only the Phase 28 success-criterion wording because the plan's `files_modified` and Task 3 `<files>` require it; no progress count or status row was touched.
- `bin/verify_canon` prefers `_build/dev` when present; the sixth self-test case needs the Phase 28-03 `Entry.validate_set/1` title check, so `_build/dev` was recompiled before the self-test run. The pre-push hook compiles `MIX_ENV=test`, and CI has no `_build/dev`, so both lanes load a current build.

## Verification

- `bin/verify_canon --check-canon` — `canon check: 15/15 passed`, exit 0.
- `bin/verify_canon --self-test` — `self-test: 6/6 passed`, exit 0.
- `bin/verify_canon --check-source` — with the pinned cache present, 5/5; with the cache temporarily absent, `not-run: pinned source cache is absent`, exit 0 (never `pass`).
- Seeded violations (reverted): undeclared persona `section:` -> fail exit 1; ghost provenance entry -> fail exit 1; removed operator Book notice -> fail exit 1.
- `bin/pre_push` — exit 0; canon check after xref; 78 tests passed.
- `mix test test/contract/ci_shape_test.exs test/contract/canon_verify_wiring_test.exs --warnings-as-errors` — 179 passed.
- `wc -l .github/workflows/ci.yml` — 240; workflow count — 3.
- `mix ci` — 1484 passed (34 properties, 1450 tests), 10 excluded, exit 0.
- `bin/verify_operator_host` — 67 passed; boundaries and production verification passed; fourteen compiled IDs match.
- `cd hosts/operator && MIX_ENV=test mix fablebook.manifest --check` — "Manifest is current".
- `bin/verify_operator_host_prod` — "operator host production verification passed".
- Hosted exact-head CI (PR #186, head `15e8476`): https://github.com/szTheory/fablebook/actions/runs/50820067015 — lint, core 1-4, floor 1-4, dialyzer, security, e2e and ci-gate all pass; nightly and ci-health skipped by schedule.
- Guard PR #187 (head `fdbae01`): https://github.com/szTheory/fablebook/actions/runs/50820274456 — all required jobs pass.
- Browser geometry (`scrollWidth <= clientWidth`, row height, font readiness) — **not-run** until the Phase 29 harness. No visual baseline was recorded or accepted.

## Known Stubs

None.

## Threat Flags

None. The script reads fixed canon and cache paths and never writes; the lint step adds one invocation; the guard is a test-only source scan. No new network surface, auth path, file-write path or schema change.

## Self-Check: PASSED
