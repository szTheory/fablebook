# Phase 20: Evidence-based test trimming and lint-ready CI shape pin - Context

**Gathered:** 2026-12-09
**Status:** Ready for planning

<domain>
## Phase Boundary

Remove, merge or speed up tests that the Phase 19 profile (`.planning/CI-PERFORMANCE.md`, `evidence/candidate-trims.tsv`) shows to be low-value, with a parity record and no gate lowered (SUITE-05), and make `test/contract/ci_shape_test.exs` ready to accept the `lint` job Phase 21 adds. The PR changes `test/**` and planning files only (no `lib/**`, no `.github/**`). INT-20261206-01, INT-20261209-02.

</domain>

<decisions>
## Implementation Decisions

### Decided autonomously (fan-out recommendations adopted)
- [Trim policy] Q: "What counts as low-value?" → Selected: "Only duplicate coverage, an assertion subsumed by a stricter test, or cost far above what it guards, shown by evidence that names the test or property that still covers the behavior. `no-mutation-signal` alone is NOT evidence: those files guard test-support, evidence ledgers and the release workflow, not lib/." — a guard test is removed only with a named replacement
- [Preferred lever] Q: "Remove or speed up?" → Selected: "Prefer making the same assertions cheaper (shared parse, cheaper construction, bounded concurrency of independent fixtures) over deleting rejection kinds or negative controls; every removal needs the parity record, every speed-up needs a measured before and after" — keeps coverage, reversible
- [Candidates] Q: "Which candidates?" → Selected: "From candidate-trims.tsv: hex_publish_test independent fixtures (bounded concurrency), planning/intent_test corpus parse shared once per module, receipt_memo_test cheaper altered-receipt construction, the residual graph digest per warm assert_receipt!, tier_sweep exclusions floor-only witness cost (explain before touching). Tier-sweep debugger remainder, Bundle task property and builder SEC-04 property stay unless a non-Muex uniqueness analysis names a replacement" — Redact and Publish floors are hosted-only receipts
- [Parity record] Q: "How is parity proven?" → Selected: "A parity table in the phase verification: test, evidence, still-covering test or property, and before/after test counts that reconcile; negative controls and goldens are listed unchanged" — roadmap success criterion 1
- [ci_shape pin] Q: "What does ci_shape_test accept?" → Selected: "A lint job in ci.yml and in the ci-gate needs list, today's ci.yml unchanged, and still rejects a missing lint, an unpinned action, a missing timeout-minutes and more than 250 lines, shown by in-memory negative controls; the rule lands in this test-only PR so the Phase 21 .github PR needs no contract-test edit (ADR 0021)" — roadmap criterion 3
- [Scope] Q: "Touch lib/, .github/, gates, Muex floors, goldens, StreamData max_runs?" → Selected: "No. Nothing is skipped, excluded or lowered. test/** and planning files only" — roadmap out-of-scope list

### Claude's Discretion
All implementation choices are at Claude's discretion within ADR 0015/0021, the roadmap success criteria, the Phase 18 helpers and the Phase 19 evidence.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `.planning/phases/19-*/evidence/candidate-trims.tsv`, `slowest-*-after.tsv`, `muex-test-files.tsv`
- `test/contract/ci_shape_test.exs` (CI shape rules), `test/support/work.ex`, `test/support/memo.ex`

### Integration Points
- Muex floors (Markup 100, Redact 100, Publish 82) and every golden hold
- Phase 21 adds `lint` to `.github/workflows/ci.yml` (250-line cap) and must pass `ci_shape_test` unedited

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>
