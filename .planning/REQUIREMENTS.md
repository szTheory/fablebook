# Requirements: Fablebook

**Milestone:** v0.15 Test-Suite Efficiency, continuing the global phase sequence after Phase 17 (`suite-efficiency`)
**Defined:** 2026-12-06
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

The Owner selected this bounded scope in [INT-20261206-01](intent/sources/2026-12-06-01-select-v015-test-suite-efficiency.md), following the v0.14 audit debt list and the judgment latitude in [INT-20261205-07](intent/sources/2026-12-05-07-fast-ci-and-judgment-over-gate-ceremony.md). No separate research pass ran: the evidence is the v0.14 audit, `.planning/CI-PERFORMANCE.md` and the hosted run history.

The `SUITE` prefix is new. Every phase keeps ADR 0021 ordering: a PR that changes `test/contract/**` must not also change `lib/**` or `.github/**`. No requirement changes `lib/**` behavior.

## v0.15 Requirements

### Deterministic tests

- [x] **SUITE-01**: `Fablebook.Bundle.RedactTest` no longer asserts on elapsed wall-clock time. A deterministic proxy (work counted, a scaling ratio or reductions, per ADR 0015) covers the same redaction-cost property, with a control that fails when the property is broken. The test passes 20 consecutive local runs and the final hosted head.
- [x] **SUITE-02**: `Fablebook.CatalogPerformanceTest` likewise uses a deterministic proxy instead of elapsed time, with a failing control and the same repetition evidence. (INT-20261206-01)
- [x] **SUITE-08**: `Fablebook.Bundle.MarkupTest` and `Fablebook.Bundle.EntitiesTest` likewise assert their adversarial-input cost through deterministic reductions budgets instead of elapsed time, each with a failing control and the same repetition evidence. A suite-wide audit of every explicit wall-clock deadline tighter than the ExUnit default in `test/**` and `hosts/*/test/**` (per-test timeouts, task and message waits, sleep-then-assert, default 100 ms waits) records a disposition for each: a recorded measurement showing it cannot fire on a correct run on a slow lane, or a completion-based wait relying on the ExUnit default timeout; expected-timeout cases are kept with the reason recorded, and a contract-test site is deferred to an owner item, never edited in this PR (ADR 0021). The Markup and Tokenizer Muex floors are unchanged; their receipt is the hosted Muex run, recorded `not-run` locally. Added by the scope extension recorded as OPEN-QUESTIONS Q43 (INT-20261206-01), so the roadmap goal holds as written.

### Cost and evidence

- [x] **SUITE-03**: `verify_receipt_lines!` is memoized through `Fablebook.Test.Memo` with a content-digest key, so repeated `assert_receipt!` calls in one VM verify each distinct receipt once. Every adverse-control test that expects a rejection still exercises the real verifier, and the measured per-call cost is recorded before and after. (INT-20261206-01)
- [x] **SUITE-04**: `.planning/CI-PERFORMANCE.md` records a ranked cost profile of the suite (slowest files and tests from a hosted or local `--slowest` run, per-leg totals) and a blind-spot review from a Muex or property run, so each trim or replacement below cites evidence instead of opinion. (INT-20261206-01)

### Test trimming

- [x] **SUITE-05**: Tests the profile shows to be low-value (duplicate coverage, assertions subsumed by a stricter test, or cost far above the mutants they kill) are removed, merged or replaced by a faster deterministic test. A parity record lists each removal with its evidence and the test or property that still covers it; Muex floors (Markup 100, Redact 100, Publish 82) and goldens hold, and no gate is lowered. (INT-20261206-01)

### Fast feedback

- [x] **SUITE-06**: `ci.yml` gains a fast `lint` job (format check, `compile --warnings-as-errors`, `credo --strict`, xref cycle check) that is part of the `ci-gate` aggregate, keeps `ci.yml` at or under 250 lines, and fails a Credo or format error within about two minutes of push. The `ci_shape_test` rules that accept the job land in an earlier test-only PR (ADR 0021).
- [x] **SUITE-07**: `.planning/CI-PERFORMANCE.md` records at least three exact-head hosted runs after the change, compares the critical path with the v0.14 median of 4:33, and records time to first failure for a lint error. The final head is green, no `[ci skip]`, and any saving or regression is stated honestly. (INT-20261206-01)

## Future Requirements

- Floor leg 3 headroom (1.57x against its 10-minute literal) and a possible rebalance of partition legs.
- Caching `_build` from PR runs, an operator-host dependency cache and a parallel `host` job need an ADR 0017 amendment from the Owner.
- Reducing the hosted Muex run time waits for the first observed weekly run on Monday 2026-12-07.
- Canvas containment (CANVAS-01/03/04/07, CORE-10, SEC-03) waits on Q8 and Q23.

## Out of Scope

| Feature | Reason |
|---|---|
| Any `lib/**` behavior change | This milestone is test and CI structure only; ADR 0021 forbids pairing contract-test edits with implementation. |
| Lowering a gate, Muex floor or golden | Never allowed without an owner-signed DECISION citing an INT id (ADR 0021). |
| Release, tag push, Hex publish, version bump, deployment | Not authorized; release PR #21 and issue #89 stay untouched. |
| A full local test run per change | INT-20261205-07: local checks cover what changed, hosted exact-head CI is the full-suite receipt. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| SUITE-01 | Phase 18 | Complete |
| SUITE-02 | Phase 18 | Complete |
| SUITE-03 | Phase 19 | Complete |
| SUITE-04 | Phase 19 | Complete |
| SUITE-05 | Phase 20 | Complete |
| SUITE-06 | Phase 21 | Complete |
| SUITE-07 | Phase 21 | Complete |
| SUITE-08 | Phase 18 | Complete |

SUITE-06 is delivered in Phase 21 (the `.github/workflows/ci.yml` change). Its prerequisite, the `ci_shape_test` rule that accepts a `lint` job, lands in an earlier test-only PR inside Phase 20 so no PR pairs a `test/contract/**` edit with `.github/**` (ADR 0021).

**Coverage:**
- v0.15 requirements: 8 total
- Mapped to phases: 8 (Phase 18: 3, Phase 19: 2, Phase 20: 1, Phase 21: 2)
- Unmapped: 0
- Duplicated: 0

---
*Requirements defined: 2026-12-06*
*Last updated: 2026-12-06 after v0.15 roadmap creation*
