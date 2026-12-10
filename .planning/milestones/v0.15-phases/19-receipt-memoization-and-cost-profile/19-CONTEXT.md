# Phase 19: Receipt memoization and cost profile - Context

**Gathered:** 2026-12-06
**Status:** Ready for planning

<domain>
## Phase Boundary

Memoize `verify_receipt_lines!` through `Fablebook.Test.Memo` keyed by a content digest so repeated `assert_receipt!` calls in one VM verify each distinct receipt once (SUITE-03), and record a ranked suite cost profile plus a blind-spot review in `.planning/CI-PERFORMANCE.md` (SUITE-04). The PR changes `test/**` and planning files only.

</domain>

<decisions>
## Implementation Decisions

### Decided autonomously
- [Memo key] Q: "What keys the cache?" → Selected: "A content digest of the receipt lines plus the lock digests the verifier depends on, so any changed input is a miss" — test-support only, reversible
- [Adverse controls] Q: "How do rejections stay real?" → Selected: "Only successful verifications are cached; failures are never stored, so every adverse control exercises the real verifier, and a focused test proves a corrected input still passes after a rejected one" — test-only, reversible
- [Profile] Q: "Where does measurement come from?" → Selected: "A local `--slowest` run per lane plus the hosted exact-head per-leg timings, and a Muex or property run for blind spots; recorded in CI-PERFORMANCE.md before any trim cites it" — documentation, reversible
- [Scope] Q: "Touch `lib/`, `.github/` or contract tests?" → Selected: "No; test/** and planning files only, and no contract test edited alongside the implementation it guards (ADR 0021)" — roadmap constraint

### Claude's Discretion
All implementation choices are at Claude's discretion within ADR 0015/0021, the roadmap success criteria and the Phase 18 helpers (`Fablebook.Test.Work`, `bin/lane core test`, 20-run evidence pattern).

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `test/support/memo.ex` (`Fablebook.Test.Memo`)
- `test/support/installed_otp.ex` (`verify_receipt_lines!`, ~line 592) and `test/support/debugger_settings.ex` (`assert_receipt!`, ~line 1275)
- `test/support/work.ex` (reductions helper from Phase 18)

### Established Patterns
- Phase 15 baseline and tier-sweep memoization; `.planning/CI-PERFORMANCE.md` per-run records

### Integration Points
- Muex floors (Markup 100, Redact 100, Publish 82) hold; adverse-control tests still hit the real verifier

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>
