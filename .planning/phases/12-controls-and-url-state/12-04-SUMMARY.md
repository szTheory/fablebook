---
phase: 12-controls-and-url-state
plan: 04
subsystem: security
tags: [elixir, phoenix-liveview, streamdata, muex, credo, url-state]

# Dependency graph
requires:
  - phase: 12
    plan: 03
    provides: Safe Draft Scenario copy and accepted typed values
provides:
  - Hostile-input properties through the real URL and Scenario control boundaries
  - Credo-ban registration and removal negative-control contract
  - Independent Cast and URLState mutation floors with a weekly/release gate
affects: [12-controls-and-url-state, security, ci]

# Actuals
actuals:
  tokens: 21250
  tasks: 2
  commits: 1

# Tech tracking
tech-stack:
  added: [StreamData, Muex 0.13.1 (test only)]
  patterns:
    - Exercise hostile inputs through the real LiveView callback and control event after warm-up.
    - Prove security bans with known-bad examples and a failing removal control.
    - Keep mutation thresholds independent per protected module and run them only on approved CI triggers.

key-files:
  created:
    - test/fablebook/controls/security_boundary_test.exs
    - test/contract/controls_security_test.exs
    - test/contract/mutation_floor_discovery_test.exs
    - hosts/operator/test/controls_security_test.exs
    - test/mutation_floor.exs
    - docs/adr/0029-security-property-and-mutation-test-dependencies.md
    - .planning/phases/12-controls-and-url-state/12-REVIEW.md
  modified:
    - lib/fablebook/controls/cast.ex
    - lib/fablebook/controls/draft_scenario.ex
    - lib/fablebook/url_state.ex
    - .github/workflows/ci.yml
    - mix.exs
    - test/support/sweep_evidence.ex
    - hosts/operator/priv/static/assets/app.css
    - hosts/operator/test/operator_host_test.exs

key-decisions:
  - "Use exact-pinned test-only Muex and StreamData; preserve runtime dependency and archived-lock evidence boundaries."
  - "Run the nested Mix mutation commands through the pinned Elixir executable because a parent mix run holds the build lock."
  - "Keep the daily nightly schedule out of mutation runs; run mutation floors weekly, manually, and for release-please heads."

patterns-established:
  - "Warm trusted code paths before measuring atom-count invariance at hostile URL and event boundaries."
  - "Keep each security mutation floor complete, source-scoped, independent, and monotonic."

requirements-completed: [SEC-01]

# Coverage metadata
coverage:
  - id: D1
    description: "Reject hostile URL and control inputs at the real callback and render boundaries without atom growth, crashes, or unescaped XSS."
    requirement: SEC-01
    verification:
      - kind: unit
        ref: "bin/lane floor test --warnings-as-errors --include prod_guard"
        status: pass
      - kind: integration
        ref: "hosts/operator/test/controls_security_test.exs; core and floor selectors each passed 38 tests"
        status: pass
    human_judgment: false
  - id: D2
    description: "Detect removal of configured Credo bans and protected runtime guards with a failing negative control."
    requirement: SEC-01
    verification:
      - kind: unit
        ref: "bin/lane core test test/contract/controls_security_test.exs test/contract/sweep_evidence_lock_test.exs test/contract/ci_shape_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "Enforce independent Cast and URLState mutation floors at or above 80 percent."
    requirement: SEC-01
    verification:
      - kind: unit
        ref: "elixir test/mutation_floor.exs — Cast 83.61%; URLState 82.54%"
        status: pass
    human_judgment: false
  - id: D4
    description: "Run mutation floors weekly, on dispatch, and on release-please heads without adding them to ordinary pull-request jobs."
    requirement: SEC-01
    verification:
      - kind: other
        ref: "actionlint with the repository's existing concurrency.queue compatibility ignore; test/contract/ci_shape_test.exs"
        status: pass
    human_judgment: false
  - id: D5
    description: "Inspect the selected Scenario Canvas, including media, at 320px, 375px, and 200% text zoom for horizontal overflow."
    verification:
      - kind: automated_ui
        ref: "Local route returned HTTP 200 and server-rendered the selected Canvas iframe; no viewport measurement or screenshot was obtained."
        status: unknown
    human_judgment: true
    rationale: "The Playwright bridge hung on navigation and tab inspection, the CUA browser host was unavailable, and local headless Chrome exited before capture. Computed overflow and media rendering at the specified viewports remain unverified."

# Metrics
duration: not reconstructed across resumed sessions
completed: 2026-12-04
status: complete
---

# Phase 12 Plan 04: SEC-01 Boundary and Mutation Evidence Summary

**Hostile URL and control input now has real-boundary property coverage, fail-first Credo-ban checks, and independent Cast and URLState mutation floors.**

## Performance

- **Duration:** Not reconstructed across resumed sessions.
- **Tasks:** 2
- **Files modified:** 20

## Accomplishments

- Added property, contract, and connected-host security coverage for arbitrary, absent, empty, oversized, malformed UTF-8, duplicate-key, and XSS inputs. The checks exercise the actual LiveView callback and control boundary after warm-up.
- Added a new-only Credo contract test with active-registration checks, known-bad examples, and a negative control that fails when protected registration or matching is removed. No existing `test/contract/**` file was changed.
- Added exact-pinned test-only Muex and independent 80% floors for `Cast` and `URLState`; wired them to weekly, manual, and release-please runs, with no ordinary PR invocation.
- Recorded the test-only dependency policy in ADR 0029 and updated archived-lock evidence normalization to recognize only the exact new test dependencies.
- Corrected strict Credo findings in Cast, DraftScenario, and URLState, and tightened URL canonicalization to reject encoded aliases.

## Task Commit

1. **Tasks 12-04-T1/T2: SEC-01 boundaries and mutation floors** — `631054e` (`feat(12-04): add SEC-01 boundary and mutation evidence`)

## Verification

- Focused contract, sweep-evidence, and CI-shape selector — 82 passed.
- Operator host security selectors — 38 passed on both core and floor lanes.
- Full floor lane — 585 tests, 0 failures, 7 excluded; compile, forced production-guard compile, and tests passed.
- Mutation floors — Cast 83.61%; URLState 82.54%; complete reports were produced.
- Core format check, strict Credo, and local `actionlint` passed.
- Full core `mix ci` — 576/577 passed; the only failure is the known local `.DS_Store` package expectation mismatch. The owner file was preserved. Hosted Linux CI remains required.
- Local operator route returned HTTP 200, and its server-rendered document included the selected Canvas iframe. Playwright calls hung, the CUA browser host was unavailable, and local headless Chrome exited before producing screenshots. Responsive overflow at 320px, 375px, and 200% text zoom, plus rendered Canvas media, remains an open verification item.
- No local `act` run was attempted, preserving the recorded no-retry stop.

## Decisions Made

- Kept Muex and StreamData test-only, and made the mutation runner call the pinned Elixir executable because invoking its nested Mix commands under `mix run` deadlocked on the build lock.
- Separated the daily nightly schedule from mutation runs; mutation checks run weekly, by manual dispatch, and on release-please heads.

## Deviations and Issues

- The weekly schedule condition was corrected after code review found that the daily schedule would otherwise skip the mutation run. The review follow-up is clean.
- Strict Credo required small source refactors and canonical query comparison; all focused and floor checks pass after those changes.
- The local `.DS_Store` expectation mismatch and unavailable viewport browser are recorded limitations, not changes to the selected scope or safety gates.

## Hosted CI Boundary Follow-Up

- Initial PR runs [47454465521](https://github.com/szTheory/fablebook/actions/runs/47454465521) and [47454876761](https://github.com/szTheory/fablebook/actions/runs/47454876761) stopped in both core and floor at the operator-host production-boundary check, before either full suite. The security job passed; Dialyzer was canceled while still building its PLT after the failure was confirmed.
- The guard compared all root dependency and lock files byte-for-byte with `origin/main`, which contradicted this plan's approved test-only StreamData and Muex additions. It now permits only those two exact declarations and lock entries, plus the exact test-only ignore filter described below; other additions, removals, or edits remain rejected.
- Exact-head run [47457873300](https://github.com/szTheory/fablebook/actions/runs/47457873300) confirmed both early guards pass in about 1–2 seconds. Floor passed its full suite, security and Dialyzer passed, and core completed 577 tests before `mix ci` treated the unclassified executable `test/mutation_floor.exs` as a warning under `--warnings-as-errors`. The test script is intentionally run separately on weekly/dispatch/release-please triggers, so it is now explicitly ignored by ordinary ExUnit discovery and covered by a focused regression contract. The root boundary accepts only that exact test filter addition in addition to the two test-only dependencies and their exact lock entries.
- A fast git-only policy check and its policy self-test now run immediately after checkout in core and floor, before toolchain setup. The existing operator-host production-boundary verification remains later in both jobs, with all full test lanes and security checks intact.
- Local shell syntax, ShellCheck, policy self-test, actual dependency delta, `actionlint` (with the repository's existing `concurrency.queue` compatibility ignore), the 72-test CI-shape/filter selector, and the complete operator-host production-boundary command passed after the correction. Hosted exact-head CI is still required for delivery.

## Phase-Level UI Review Follow-Up

- The UI audit found that typed validation was not announced, quiet controls/statuses diverged from the neutral palette, spacing used an undeclared 12px value, generated source used 12px text, and validation copy did not match its 13px error role. The implementation now uses persistent polite live regions, Hairline quiet borders and Ink status text, declared spacing, 14px generated source, and 13px/400/1.4 validation/recovery copy.
- The UI-SPEC now names the primary `Copy as scenario` action as an allowed Ink accent use. Disabled and empty-state helper copy use Ink.
- The updated focused control and copy selectors passed 10 tests; the copy selector with its scoped side-effect API denylist then passed 6 tests. `mix format --check-formatted` and `git diff --check` are recorded after cleanup.
- The selected Canvas/media responsive check remains unverified at 320px, 375px, 768px, 1279px, 1280px, and 200% text zoom because no verified browser surface was available.

## User Setup Required

None.

## Next Phase Readiness

- Plan 12-04 implementation, local tests, mutation checks, and code review are complete. Phase-level verification and delivery are still open.
- Complete the responsive Canvas/media viewport backstop when a browser surface is available. Keep SEC-04, the wider guard aggregate, and Walking Skeleton status unchanged.
- Continue with phase verification, reviewed pull request, and hosted CI. Do not publish a tag, release, deployment, or start another milestone.

---
*Phase: 12-controls-and-url-state*
*Completed: 2026-12-04*
