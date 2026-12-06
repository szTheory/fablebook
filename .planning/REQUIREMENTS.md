# Requirements: Fablebook

**Milestone:** v0.14 CI Critical Path — global Phases 15 to 17 (`ci-critical-path:15`, `:16`, `:17`)
**Defined:** 2026-12-05
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

The Owner selected this bounded scope in [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md), following the [milestone-start recommendation](research/2026-12-05-ci-critical-path-recommendation.md) and the [CI efficiency fan-out](research/2026-12-05-ci-efficiency-fanout.md). The hosted critical path is `max(core, floor)` at 10 to 14.5 minutes, one 20,202-line test module takes about 54% of a serial run, and the floor job took 14m55s against its 15-minute timeout on PR #136. This milestone shortens the path without lowering a gate. Its only typed prerequisite, `fresh-host:14` (v0.13 Phase 14), is delivered. Keep the open guard aggregate, blocked Walking Skeleton and existing safety stops unchanged.

The `CIPATH` prefix is new: `CI-01` and `CI-02` already name the v0.13 headroom requirement and the nightly lane.

## v0.14 Requirements

### Measurement

- [x] **CIPATH-01**: Before any pipeline change, `.planning/CI-PERFORMANCE.md` records a baseline of at least five exact-head hosted `core` and `floor` durations on `main`-equivalent code, including the 14m55s floor sample from PR #136, with run links and the spread. The record states whether the 15-minute floor timeout has enough headroom and why. A step that was not measured is reported `not-run`, never estimated as measured. ([ADR 0017](../docs/adr/0017-ci-cd-layout.md), [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md))

### Suite speed

- [x] **CIPATH-02**: The repeated pure derivations in the tier-sweep tests (the ownership and remainder inventory built from the same graph at about 20 `assert_function_dispositions!/4` call sites) are computed once per equivalent input in `test/support`. The cache key covers the real inputs (lane, graph identity, records, receipt lines); negative controls (omitted roots, wrong lane, altered graph) bypass it and still fail as before. No test is deleted, skipped, excluded or weakened, the full suite passes on both lanes, and the measured reduction is recorded. The change is test-only (ADR 0021). ([ADR 0021](../docs/adr/0021-delivery-rules.md), [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md))
- [x] **CIPATH-03**: `TierSweepTest` is split into three or four modules that each keep `async: false` semantics for their shared `.planning` writes, with the same set of 76 tests (109 in the whole file; see `phases/16-split-tiersweeptest/16-PARITY.md`) and assertions, verified by a before and after test-name and count comparison. The `core_mix_ci` pin in `test/contract/ci_shape_test.exs` accepts the partition-ready form of the core command and still rejects wrong forms, with in-memory negative controls. The change touches `test/**` only and ships separately from any `.github/**` change (ADR 0021). ([ADR 0021](../docs/adr/0021-delivery-rules.md), [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md))

### Pipeline

- [x] **CIPATH-04**: Both lanes run their test step as a `mix test --partitions N` matrix whose legs are pinned to `1..N`, so a dropped leg cannot skip tests, and the `ci-gate` aggregate still fails when any leg fails or is skipped. `core` keeps `run: mix ci` semantics, the floor keeps `--warnings-as-errors --include prod_guard` and the release include, setup-heavy host steps run once per lane, and the leg names keep `core` and `floor` resolvable for the agent-merge rule. `ci.yml` stays at or below 250 lines with exactly three workflows, SHA-pinned actions and a literal `timeout-minutes` on every job. The union of tests run across legs equals the unpartitioned set. The floor timeout literal is set from the CIPATH-01 measurement. The change touches `.github/**` only and `ci_shape_test.exs` passes without an edit in that PR. ([ADR 0017](../docs/adr/0017-ci-cd-layout.md), [ADR 0021](../docs/adr/0021-delivery-rules.md), [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md))
- [x] **CIPATH-05**: `.planning/CI-PERFORMANCE.md` records the critical path before and after the matrix from at least three exact-head hosted runs each (run-to-run variance is about 2 to 3 minutes), with the final head green, no `[ci skip]`, and the saving stated honestly. The 6 to 8 minute estimate is a hypothesis; if the measured median saving is under two minutes the record says so and names the next bottleneck. No gate, lane, job, test or coverage was removed to achieve it. ([ADR 0017](../docs/adr/0017-ci-cd-layout.md), [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md))

## Future Requirements

- Caching `_build` from PR runs, an operator-host dependency cache and a parallel `host` job need an ADR 0017 amendment from the Owner and save well under a minute each.
- Reducing the hosted Muex run time or re-budgeting its 30-minute timeout waits for the first observed weekly run on Monday 2026-12-07.

## Out of Scope

| Feature | Reason |
|---------|--------|
| `paths:` filters, skipping lanes on docs-only changes | ADR 0017 forbids them and the gate treats `skipped` as failure. |
| Moving `mix ci` content to nightly, lowering StreamData `max_runs`, dropping `--include prod_guard` or `--include release`, adding test excludes | Each lowers a gate and needs an owner-signed DECISION citing an INT id. |
| Larger or paid runners, third-party cache volumes, `--failed` reruns, `module_definition: :interpreted`, timing-based splitters | Rejected in the fan-out; no measured need and added cost or risk. |
| `async: true` for `TierSweepTest` | Its `setup_all` writes legacy evidence aliases into the live `.planning` tree. |
| Reducing the 60 MB inventory stdout | The receipts are extracted from the log. |
| Any new Hex dependency, Canvas containment, the installer, any browser lane | Separate milestones with their own prerequisites; ADR 0018 forbids new dependencies without an ADR. |
| Release PR #21, issue #89, tag publication, Hex publish, version bump or deployment | Owner gates; nothing here grants release authority. |
| Closing the guard aggregate or unblocking Walking Skeleton | This milestone owns the five scoped requirements only. |

## Traceability

Each selected requirement maps to exactly one roadmap phase.

| Requirement | Phase | Status |
|-------------|-------|--------|
| CIPATH-01 | Phase 15 | Complete |
| CIPATH-02 | Phase 15 | Complete |
| CIPATH-03 | Phase 16 | Complete |
| CIPATH-04 | Phase 17 | Complete |
| CIPATH-05 | Phase 17 | Complete |

**Coverage:** 5 requirements; 5 mapped; 0 unmapped.

---
*Requirements defined: 2026-12-05*
*Last updated: 2026-12-05 after v0.14 requirements definition.*
