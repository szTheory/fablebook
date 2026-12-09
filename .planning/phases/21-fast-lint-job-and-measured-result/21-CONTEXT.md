# Phase 21: Fast lint job and measured result - Context

**Gathered:** 2026-12-09
**Status:** Ready for planning

<domain>
## Phase Boundary

Add a fast `lint` job to `.github/workflows/ci.yml` (format check, `compile --warnings-as-errors`, `credo --strict`, xref cycle check) that is part of the `ci-gate` aggregate, keep `ci.yml` at or under 250 lines (SUITE-06), and record the measured result in `.planning/CI-PERFORMANCE.md` with at least three exact-head hosted runs against the v0.14 median of 4:33 and the time to first failure for a deliberate lint error (SUITE-07). The merged PR changes `.github/**` and planning files only; `ci_shape_test.exs` (lint-ready since Phase 20) passes unedited. INT-20261206-01, INT-20261209-02.

</domain>

<decisions>
## Implementation Decisions

### Decided autonomously (fan-out recommendations adopted)
- [Job shape] Q: "How is the lint job written?" → Selected: "A job named `lint` with no `needs`, no job-level `if`, a literal `timeout-minutes`, SHA-pinned actions, `MIX_ENV=test` as a command prefix instead of a job `env:` block, and the four commands as separate `run` lines so each is recognized by the Phase 20 `ci_shape_test` rules; it reuses `.github/actions/setup` so toolchain and dependency caching match core" — satisfies the pin unedited
- [Size] Q: "How does ci.yml stay at or under 250 lines?" → Selected: "Remove the 7 blank separator lines between jobs (243 to 236) and add the 12-line job (about 248); no gate, lane, job, step or comment that carries meaning is removed" — recorded Phase 20 residual
- [Gate] Q: "How does ci-gate treat lint?" → Selected: "Add `lint` to the ci-gate `needs`; the pinned gate script already fails a failed, skipped or cancelled non-`nightly` result" — ADR 0017
- [Placement] Q: "Does lint wait on or block other jobs?" → Selected: "No. It runs in parallel with core, floor, dialyzer and security so it adds a fast verdict without lengthening the critical path; core and floor are not made to depend on it" — keep hosted critical path
- [Measurement] Q: "How is the result measured honestly?" → Selected: "(a) a throwaway PR head (never merged, closed after measuring) with one deliberate Credo or format error records time from push to the lint job's failure; (b) at least three exact-head hosted runs of the final head (re-run or equivalent without a head change) compare critical path against 4:33 and state any saving or regression plainly; the final head is green with no `[ci skip]`" — roadmap criteria 3 and 4
- [Scope] Q: "Touch lib/, test/, gates, lanes, deps?" → Selected: "No. `.github/**` and planning files only; REQUIREMENTS.md may flip in this PR because no test/planning or test/contract file changes. Nothing released, tagged, published or deployed" — ADR 0021

### Claude's Discretion
All implementation choices within ADR 0017, the Phase 20 ci_shape rules and the roadmap success criteria.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `.github/workflows/ci.yml` (243 lines, 7 blank separators), `.github/actions/setup`, `test/contract/ci_shape_test.exs` (lint rules from Phase 20), `.planning/CI-PERFORMANCE.md`

### Integration Points
- `ci-gate` job `needs` list and the pinned gate script; `ci_health` file-regression behavior

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches

</specifics>

<deferred>
## Deferred Ideas

- Other CI speed-ups noticed along the way (INT-20261209-02) go to separate CI-only PRs with measured timings.

</deferred>
