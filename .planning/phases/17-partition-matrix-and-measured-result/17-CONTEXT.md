# Phase 17: Partition matrix and measured result - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

Both lanes run their test step as a `--partitions N` matrix and the before and after critical path is recorded from exact-head hosted runs. Only `.github/**` and planning/evidence files change (ADR 0021; Phases 15 and 16 are merged: memoization, the four-way split, and the pin in `ci_shape_test.exs` that already accepts `run: mix ci --partitions N`, the floor line plus `--partitions N`, the exact `partition: [1..N]` flow list, one `MIX_TEST_PARTITION: ${{ matrix.partition }}` line and leg names `core (${{ matrix.partition }})` / `floor (${{ matrix.partition }})` or none). No test edit is needed or allowed in this PR. Requirements CIPATH-04, CIPATH-05. ([INT-20261205-05](../../intent/sources/2026-12-05-05-approve-ci-critical-path.md), [INT-20261205-06](../../intent/sources/2026-12-05-06-run-v014-gsd-autonomous.md), [INT-20261205-07](../../intent/sources/2026-12-05-07-fast-ci-and-judgment-over-gate-ceremony.md), ADR 0017, ADR 0021)
</domain>

<decisions>
## Implementation Decisions

- Both lanes are partitioned with the same N, chosen from measured per-file times and setup cost (research decides; the starting hypothesis is N = 4 so the four large tier-sweep files land on four distinct legs, recorded in `.planning/phases/16-split-tiersweeptest/evidence/partitions.tsv`). Legs run in parallel on free public runners; the cost is runner minutes, not money.
- The job ids stay `core`, `floor`, `ci-gate`; `ci-gate` still depends on all of them and fails on any failed, cancelled or skipped leg (a matrix job's `needs.core.result` aggregates its legs). Required-check names and the agent-merge rule (ADR 0017, ADR 0026) are updated to "all N legs present and green plus `ci-gate`" where the text names legs; the only ruleset-required check is `ci-gate`. Branch-protection settings are not changed from here; the real check-run names are read from the first hosted run.
- Setup-heavy host steps (operator host, vanilla host, security-style duplicates) run once per lane via `if: matrix.partition == 1` on non-test steps only (the pin allows that and forbids `if:` on test steps and job `if:`). Cheap lint steps that `mix ci` repeats stay on every leg unless research shows a safe split with no coverage loss; `mix ci --partitions N` runs the whole alias per leg.
- `ci.yml` has about 20 lines of headroom (230 of 250): the matrix costs roughly 10 lines per lane, so steps are consolidated (for example one gated host-check script) rather than raising the limit or adding a workflow. Exactly 3 workflows, SHA-pinned actions, a literal `timeout-minutes` on every job (ADR 0017).
- Timeouts: a leg's timeout literal is set from the measured legs with headroom (research proposes), never raised to hide a slow leg. The Phase 15 record says the old floor literal of 15 minutes had 5 s of headroom at its maximum.
- Add a fast `lint` signal only if it fits in the line budget without new coverage loss; otherwise leave it as a recommendation (owner direction INT-20261205-07 prefers earlier failure).
- Evidence: at least three exact-head hosted runs before (already recorded for Phases 15/16 heads) and at least three after on the final head's equivalent workflow (reruns via workflow dispatch on the same head are allowed), recorded in `CI-PERFORMANCE.md` with the honest median saving; if the saving is under two minutes the record says so and names the next bottleneck and the phase stops at that finding. The one-line test hook `bin/pre_push` is unrelated.
- Unpartitioned union check: the union of tests across legs equals the unpartitioned set (research proposes a cheap in-CI or one-off check using `--dry-run` listing; the Phase 16 partition simulation already proves it for the current file set).

### Decided autonomously
- N and per-leg timeout come from measurement, not guesswork; the first hosted matrix run is the measurement.
- No coverage, gate, lane, job or test is removed; `fail-fast: false` so every leg reports.
- One PR touching `.github/workflows/ci.yml` and planning files only; then a closeout PR (receipt, learnings, CI-PERFORMANCE after-samples), as in Phases 15 and 16.

### Claude's Discretion
Exact N, step consolidation, leg timeouts, artifact upload of per-leg timings, and how the after-samples are collected, within the pin and ADRs.
</decisions>

<code_context>
## Existing Code Insights

- `.github/workflows/ci.yml` (230 lines): jobs `core` (`mix ci`, timeout 20), `floor` (timeout 15), `security`, `dialyzer`, `ci-gate`, `ci-health`, `nightly`. Pin: `test/contract/ci_shape_test.exs` (134 tests). Handoff text: `.planning/phases/16-split-tiersweeptest/16-PARITY.md` "Pin and Phase 17 handoff".
- Phase 16 evidence: `evidence/partitions.tsv` (predicted legs N=2,3,4), `after-core-times.tsv`, `parity-*.tsv`.
- `bin/ci_health` asserts the required check list `["ci-gate"]`; the CI-PERFORMANCE recompute uses `select(.name=="core")` and must become `startswith` with the max over legs.
</code_context>

<deferred>
## Deferred Ideas
- Replacing the wall-clock `RedactTest` and `CatalogPerformanceTest` assertions with deterministic proxies (ADR 0015); memoizing `verify_receipt_lines!`; a separate fast lint job; trimming low-value tests with property/mutation evidence (new milestone).
</deferred>
