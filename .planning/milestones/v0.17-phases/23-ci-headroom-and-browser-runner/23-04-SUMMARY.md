---
phase: 23-ci-headroom-and-browser-runner
plan: 04
subsystem: testing
tags: [phoenix_test_playwright, playwright, browser-runner, adr, delivery]

requires:
  - phase: 23-ci-headroom-and-browser-runner
    provides: the 15-row spike ledger and the CI headroom refactor from plans 23-02 and 23-03
provides:
  - a dated ADR 0011 amendment naming the runner, its exact pin, the missing-baseline guard, the fallback and the out-of-scope list
  - Q1 and Q9 pointers to the amendment without striking either row
  - a merged phase delivery PR with a green hosted exact-head receipt
affects: [24-canvas-browser-fidelity]

actuals:
  tokens: 4577
  tasks: 3
  commits: 1
plan_head_before: 99f336bac6de23f433dabfd4b93af4002dd85a98
plan_head_after: 4cb14d8e50e9cab19f34f0abc123ad998c30cde1

tech-stack:
  added: []
  patterns:
    - "the runner decision is a dated ADR amendment that copies spike verdicts verbatim from the committed ledger"
    - "the phase delivery PR carries evidence and the decision only; the validation flip lands post-merge on a docs branch"

key-files:
  created:
    - .planning/phases/23-ci-headroom-and-browser-runner/23-04-SUMMARY.md
  modified:
    - docs/adr/0011-browser-runner.md
    - .planning/intent/OPEN-QUESTIONS.md

key-decisions:
  - "Path A (a dated amendment) over Path B (a reversing ADR): all three in-scope rows passed and the workaround count was 5, inside the 50-line budget."
  - "Leave 23-VALIDATION.md at status draft: 23-03 Task 1 is a blocking-human checkpoint with no automated verify, so the flip condition does not literally hold."
  - "Record the prerequisite dependency fix (PR #168) as a Rule 3 deviation rather than folding it into this PR."

requirements-completed: [FIDEL-02]

coverage:
  - id: D1
    description: "ADR 0011 carries one dated amendment naming phoenix_test_playwright == 0.19.0, the baseline guard, the @playwright/test fallback and the out-of-scope list"
    requirement: FIDEL-02
    verification:
      - kind: other
        ref: "21/21 ADR token gate; ledger-consistent gate; privacy gate (Task 1 verify)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Q1 and Q9 point at the amendment without being struck"
    requirement: FIDEL-02
    verification:
      - kind: other
        ref: "grep of origin/main:.planning/intent/OPEN-QUESTIONS.md rows Q1 and Q9"
        status: pass
    human_judgment: false
  - id: D3
    description: "The phase delivery PR passed required CI on its exact head"
    requirement: FIDEL-02
    verification:
      - kind: e2e
        ref: "https://github.com/szTheory/fablebook/actions/runs/50515181866 (pull_request, success, headSha 7e54587c)"
        status: pass
    human_judgment: false
  - id: D4
    description: "The PR squash-merged pinned to the reviewed head; origin/main carries the amendment and ci.yml at 219 lines"
    requirement: FIDEL-02
    verification:
      - kind: other
        ref: "merge commit 4ffc0dc; git show origin/main:docs/adr/0011-browser-runner.md; wc -l .github/workflows/ci.yml"
        status: pass
    human_judgment: false
  - id: D5
    description: "23-VALIDATION.md frontmatter flipped to validated"
    requirement: FIDEL-02
    verification: []
    human_judgment: true
    rationale: "Not applied. 23-03 Task 1 is a checkpoint:human-verify gate with no <automated> block, so the plan's flip condition (every task carries an automated verify) does not literally hold; the orchestrator must decide whether a blocking-human approval counts."

duration: "~25 min (continuation; Task 1 in a prior session)"
completed: 2026-12-19
status: complete
---

# Phase 23 Plan 04: Browser runner decision Summary

**ADR 0011 amended with the pinned `phoenix_test_playwright == 0.19.0` runner, a missing-baseline guard and the `@playwright/test` fallback, then merged to main as `4ffc0dc` after a green exact-head run.**

## Performance

- **Duration:** ~25 min in this continuation (Tasks 2-3); Task 1 ran in a prior session
- **Tasks:** 3
- **Files modified:** 2 (Task 1) plus this SUMMARY; `23-VALIDATION.md` intentionally unchanged

## Accomplishments

- Recorded the runner decision as a single dated amendment in `docs/adr/0011-browser-runner.md`: `phoenix_test_playwright == 0.19.0`, `playwright_ex` 0.16.0 through the lock, npm Playwright 1.64.1, and `mcr.microsoft.com/playwright:v1.64.1-noble` with the observed digest `sha256:2f05f8a7…8768f`.
- Stated the missing-baseline guard as one condition (fail before the runner when the baseline file is absent unless an explicit accept flag is set, in every environment) and named the superseded `CI=true` bullet.
- Copied the three in-scope verdicts (`C1`, `3`, `C2`) verbatim from the ledger; the other twelve rows stay `not-run` and open under Q9.
- Added one pointer sentence each to Q1 and Q9 without striking either row.
- Merged the phase delivery PR #167 as `4ffc0dc` pinned to reviewed head `7e54587c` after a green hosted exact-head run.

## Task Commits

1. **Task 1: ADR amendment and Q1/Q9 pointers** - `4cb14d8` (docs, prior session)
2. **Task 2: Push, PR #167 and hosted receipt** - no repository commit (git and GitHub state only)
3. **Task 3: Pinned squash merge and main confirmation** - no repository commit; the validation flip was not applied (see Deviations)

**Mechanical merge:** `7e54587` merges `origin/main` (`19ba0a9`) into the phase branch so the PR ran against the security-fixed main.
**Plan metadata:** the SUMMARY commit (`docs(23-04): complete the runner decision plan`).

## Files Created/Modified

- `docs/adr/0011-browser-runner.md` - the dated amendment (runner, pin, guard, fallback, results, out-of-scope, status)
- `.planning/intent/OPEN-QUESTIONS.md` - Q1 and Q9 pointer sentences
- `.planning/phases/23-ci-headroom-and-browser-runner/23-04-SUMMARY.md` - this file

## Hosted receipts

| Item | Receipt |
|------|---------|
| PR #167 exact-head run | https://github.com/szTheory/fablebook/actions/runs/50515181866 (pull_request, success, `headSha` `7e54587cab43289f39798d08427f1de1a2606ee7`) |
| Previous red run (pre-existing advisories) | https://github.com/szTheory/fablebook/actions/runs/50511654103 |
| Prerequisite security fix (PR #168) | https://github.com/szTheory/fablebook/actions/runs/50514020485 (merge `19ba0a9`) |
| Merge on main | `4ffc0dc7925238e32f3caef4014e8b39bfabc9d3` (2026-12-19T17:16:04Z) |

### Timings (job start to finish, seconds)

| Job | PR #167 run | 23-02 receipt (PR run 48599650727) |
|-----|-----|-----|
| dialyzer | 26 | 35 |
| lint | 33 | 48 |
| security | 27 | 41 |
| core 1 / 2 / 3 / 4 | 157 / 206 / 346 / 211 | 143 / 266 / 282 / 187 |
| floor 1 / 2 / 3 / 4 | 173 / 248 / 277 / 285 | 176 / 233 / 293 / 299 |
| longest job | core 3, 346 | floor 4, 299 |
| wall time (first start to `ci-gate` finish) | 353 | 348 |

CI-improvement conclusion: no job or serial step was added; the wall time moved by about 5 s and the longest job by about 47 s, inside the roughly 150 s run-to-run runner variance already recorded in `.planning/CI-PERFORMANCE.md`. No safe CI improvement identified; no gate or coverage changed. Posted as a PR comment that did not change the head.

## Decisions Made

- Path A (amendment) rather than Path B (reversing ADR): all three in-scope rows passed and the workaround count was 5 of 50.
- ADR 0011's status line moved to `Accepted (Phase 23 spike, 2026-12-19)` because every in-scope row passed.
- The validation flip is withheld pending an orchestrator decision (see Deviations).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Pre-existing security advisories blocked the first hosted run**
- **Found during:** Task 2 (hosted run on head `4cb14d8`)
- **Issue:** Run 50511654103 failed `security`, `core (2)` and `core (3)` on security advisories that predate this PR, so no exact-head green receipt was possible.
- **Fix:** PR #168 bumped `phoenix_live_view` to 1.2.18 and `hpax` to 1.1.1 and merged to main as `19ba0a9` (green run 50514020485). This branch then merged `origin/main`, so the phase PR kept its docs-only diff and ran green on the fixed tree.
- **Files modified:** none in this PR (the fix landed in PR #168 on main)
- **Verification:** run 50515181866, `success` on `7e54587c`
- **Committed in:** `7e54587` (mechanical merge; the dependency fix itself is `19ba0a9`)

### Not Applied

**2. 23-VALIDATION.md validation flip**
- **Found during:** Task 3
- **Issue:** The plan permits the flip only when every task in plans 23-01 to 23-04 carried an automated verify. 23-03 Task 1 is a `checkpoint:human-verify` (`gate="blocking-human"`) with no `<automated>` block; its acceptance is a recorded owner approval in `evidence/23-package-legitimacy.md` and coverage row D1 of 23-03-SUMMARY.
- **Action:** Left the frontmatter at `status: draft`, `nyquist_compliant: false`, `wave_0_complete: false` and the checkboxes unticked, per the plan's instruction to leave it unchanged and report the gap.
- **Everything else holds:** the four Wave 0 scripts (`bin/verify_ci_hosts`, `bin/verify_hex_audit`, `bin/plt_key`, `bin/run_mutation_floors`) exist on `origin/main`; the other 11 tasks have automated verifies; both phase PRs' exact-head runs were `success`; `ci.yml` is 219 lines; `mix hex.audit` is clean.
- **Files modified:** none

---

**Total deviations:** 1 auto-fixed (Rule 3), 1 not applied (validation flip withheld)
**Impact on plan:** The security fix was a genuine prerequisite outside this PR's scope and is recorded separately. Withholding the flip is conservative and reversible.

## Issues Encountered

- `mix hex.audit` printed an expired Hex authentication warning before reporting "No retired or security advisory packages found"; the public advisory check succeeded.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- FIDEL-01 and FIDEL-02 are both on main: the CI headroom refactor (`6af9a31`) and the runner decision (`4ffc0dc`).
- Phase 24 can build on the amendment's pin, guard and fallback. The twelve `not-run` criteria remain open under Q9, and the ledger's Phase 24 findings (stock CSP text, unregistered hooks, asset build, port override) are the first design inputs.
- Open decision for the orchestrator: whether a blocking-human checkpoint satisfies the validation flip condition.

---

## Self-Check: PASSED

`docs/adr/0011-browser-runner.md` on `origin/main` has exactly one `## Amendments (Phase 23 browser spike` heading; `ci.yml` is 219 lines; `mix hex.audit` is clean; PR #167 state is `MERGED` and its content is on main as squash commit `4ffc0dc` (Task 1's `4cb14d8` is not an ancestor, which is expected after a squash merge); this SUMMARY exists on the closeout branch.

---

Next command: `/gsd-verify-work 23` verifies FIDEL-01 and FIDEL-02 against the merged PRs; then `/gsd-discuss-phase 24` starts the canvas browser proofs.
