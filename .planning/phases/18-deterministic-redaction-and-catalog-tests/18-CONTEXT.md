# Phase 18: Deterministic redaction and catalog tests - Context

**Gathered:** 2026-12-06
**Status:** Ready for planning

<domain>
## Phase Boundary

Replace wall-clock assertions in `Fablebook.Bundle.RedactTest` (SUITE-01) and `Fablebook.CatalogPerformanceTest` (SUITE-02) with deterministic proxies (counted work, scaling ratio or reductions, per ADR 0015), each with a failing control. The PR changes `test/**` and planning files only.

</domain>

<decisions>
## Implementation Decisions

### Decided autonomously
- [Proxy] Q: "Which deterministic proxy?" → Selected: "Prefer reductions or counted work via existing test helpers; scaling ratio of reductions where the property is a ratio" — test-only, local to two files, reversible
- [Controls] Q: "How are failing controls built?" → Selected: "A deliberately super-linear stand-in run through the same assertion helper, asserting it is rejected" — test-only and reversible
- [Scope] Q: "Touch `lib/`?" → Selected: "No; the success criteria forbid it" — roadmap constraint
- [Scope extension] Q: "Convert the other elapsed-time assertions (`markup_test.exs`, `entities_test.exs`) and audit `telemetry_test.exs` and `tier_sweep_acceptance_test.exs`?" → Selected: "Yes, as SUITE-08; the roadmap goal's verbatim wording wins; a contract test is audited and never edited" — orchestrator decision recorded as OPEN-QUESTIONS Q43 (INT-20261206-01)

### Claude's Discretion
All implementation choices are at Claude's discretion within ADR 0015, ADR 0021 (no contract test edited alongside the implementation it guards) and the roadmap success criteria, including the 20-consecutive-local-runs evidence.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `test/fablebook/bundle/redact_test.exs` (`:timer.tc` around `Redact.string/2` and `Redact.detect/2`, ~line 324)
- `test/fablebook/catalog_performance_test.exs` (`:timer.tc` around `Fablebook.Catalog.build/1`, ~line 41)

### Established Patterns
- ADR 0015: deterministic proxy gates, tail latency only in `bench/`

### Integration Points
- Muex floors (Markup 100, Redact 100, Publish 82) must hold

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>
