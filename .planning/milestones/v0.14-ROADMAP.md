# Roadmap: Fablebook

## Milestones

- 🚧 **v0.14 CI Critical Path** — Phases 15 to 17 active. [Requirements](REQUIREMENTS.md) · [milestone-start recommendation](research/2026-12-05-ci-critical-path-recommendation.md) · [CI efficiency fan-out](research/2026-12-05-ci-efficiency-fanout.md) · [selection intent](intent/sources/2026-12-05-05-approve-ci-critical-path.md)
- ✅ **v0.13 Fresh-Host Consumer Proof** — Phase 14 delivered and archived. [Closeout](milestones/v0.13-CLOSEOUT.md) · [audit](milestones/v0.13-MILESTONE-AUDIT.md) · [requirements](milestones/v0.13-REQUIREMENTS.md) · [roadmap](milestones/v0.13-ROADMAP.md) · [selection intent](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md)
- ✅ **v0.12 Library Scenario Bundle** — Phase 13 delivered and archived. [Closeout](milestones/v0.12-CLOSEOUT.md) · [audit](milestones/v0.12-MILESTONE-AUDIT.md) · [requirements](milestones/v0.12-REQUIREMENTS.md) · [roadmap archive](milestones/v0.12-ROADMAP.md)
- ✅ **v0.11 Controls and URL State** — Phase 12 delivered and archived. [Closeout](milestones/v0.11-CLOSEOUT.md) · [audit](milestones/v0.11-MILESTONE-AUDIT.md) · [requirements](milestones/v0.11-REQUIREMENTS.md) · [roadmap archive](milestones/v0.11-ROADMAP.md)
- ✅ **v0.10 Render Seam, Rules and Generated Tests** — Phase 11 delivered and archived. [Closeout](milestones/v0.10-CLOSEOUT.md) · [audit](milestones/v0.10-MILESTONE-AUDIT.md)
- ✅ **v0.9 Story Model and Catalog** — Phase 10 delivered and archived. [Closeout](milestones/v0.9-CLOSEOUT.md) · [audit](milestones/v0.9-MILESTONE-AUDIT.md)
- ✅ **v0.8 Fixed Logistify Scenario Bundle** — Phase 9 delivered and archived. [Closeout](milestones/v0.8-CLOSEOUT.md) · [audit](milestones/v0.8-MILESTONE-AUDIT.md)
- ✅ **v0.7 First Inspectable Book** — Phase 8 delivered and archived. [Archive](milestones/v0.7-ROADMAP.md) · [closeout](milestones/v0.7-CLOSEOUT.md)
- ✅ **v0.6 Guard Scope Reconciliation** — Phase 7 delivered and archived. [Archive](milestones/v0.6-ROADMAP.md) · [closeout](milestones/v0.6-CLOSEOUT.md)
- ✅ **v0.5 Bounded EX-177 Provenance Follow-through** — Phase 6 delivered and archived. [Archive](milestones/v0.5-ROADMAP.md) · [closeout](milestones/v0.5-CLOSEOUT.md)
- ✅ **v0.4 Guard Aggregate Reconciliation** — Phases 3–5 delivered and archived. [Archive](milestones/v0.4-ROADMAP.md) · [closeout](milestones/v0.4-CLOSEOUT.md)
- ✅ **v0.3 Bounded ASN.1 RTT Guard Evidence** — Phase 2 delivered and archived. [Archive](milestones/v0.3-ROADMAP.md) · [closeout](milestones/v0.3-CLOSEOUT.md)
- ✅ **v0.2 Guard coverage recovery** — Phase 1 delivered and archived. [Archive](milestones/v0.2-ROADMAP.md) · [closeout](milestones/v0.2-CLOSEOUT.md)
- ⚠️ **v0.1 Legacy planning cycle** — superseded and incomplete; not a whole-product ship claim. [Historical archive](milestones/v0.1-ROADMAP.md)

## Current Direction

## v0.14 — CI Critical Path

**Milestone key:** ci-critical-path

The Owner selected v0.14 CI Critical Path on 2026-12-05 in [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md), after the [milestone-start recommendation](research/2026-12-05-ci-critical-path-recommendation.md). The hosted critical path is `max(core, floor)` at 10 to 14.5 minutes; `TierSweepTest` alone is about 54% of a serial run, and the floor job took 14m55s against its 15-minute timeout on PR #136. The milestone shortens the path in three ADR 0021-ordered phases without lowering a gate: measure and memoize, split the module, then partition both lanes. Phases 15 and 16 change `test/**` only; Phase 17 changes `.github/**` only.

The only typed prerequisite, `fresh-host:14` (v0.13 Phase 14), is delivered. Wider product work stays directional in the [rolling product roadmap](references/PRODUCT-ROADMAP.md).

Inherited stops are unchanged: the guard aggregate stays open, Walking Skeleton stays blocked, R9 stays denied and unconsumed, the local `act` no-retry stop stays in force, and no release, tag push, Hex publish, version bump or deployment is authorized.

## Phases

- [x] **Phase 15: Baseline and tier-sweep memoization** - The slowest lane's headroom is measured, and the tier-sweep tests stop recomputing the same derivations, with every negative control still failing. (completed 2026-12-05)
- [x] **Phase 16: Split TierSweepTest** - The 20,202-line module becomes three or four modules with the same 76 tests (109 in the whole file; see 16-PARITY.md), and the CI shape pin accepts the partition-ready core command. (completed 2026-12-05)
- [x] **Phase 17: Partition matrix and measured result** - Both lanes run as a pinned `--partitions` matrix with every gate intact, and the before and after critical path is recorded honestly. (completed 2026-12-06)

## Phase Details

### Phase 15: Baseline and tier-sweep memoization

Activated as `ci-critical-path:15` by INT-20261205-05.

**Goal**: The floor and core durations are measured on exact heads, and the tier-sweep tests compute each equivalent derivation once while every negative control still fails.
**Depends on**: Phase 14
**Requirements**: CIPATH-01, CIPATH-02
**Success Criteria** (what must be TRUE):
  1. `CI-PERFORMANCE.md` holds at least five exact-head `core` and `floor` durations with run links, including the 14m55s floor sample, and states whether the 15-minute floor timeout has enough headroom.
  2. The repeated ownership and remainder derivations are cached in `test/support`, keyed on lane, graph identity, records and receipt lines; omitted-root, wrong-lane and altered-graph controls bypass the cache and still fail.
  3. The full suite passes on both lanes with no test deleted, skipped or excluded, and the measured local and hosted reduction is recorded.
  4. The merged PR changes `test/**` and planning files only, and its exact-head required checks are green.

**Plans**: 3/3 plans complete

Plans:
- [x] 15-01-PLAN.md — Memo cache primitive over a named ETS table and its focused soundness test (hit, misses, raise-not-cached, fail-open)
- [x] 15-02-PLAN.md — Memoize the remainder inventory, dispositions and ownership derivations; unedited controls and both lanes pass; local before and after ratios
- [x] 15-03-PLAN.md — Record the CIPATH-01 baseline and floor-headroom verdict, deliver the test-and-planning-only PR on an exact green head, then the receipt and first hosted after sample

### Phase 16: Split TierSweepTest

Activated as `ci-critical-path:16` by INT-20261205-05.

**Goal**: The tier-sweep tests live in three or four modules that a partitioned run can spread across legs, with nothing deleted or weakened.
**Depends on**: Phase 15
**Requirements**: CIPATH-03
**Success Criteria** (what must be TRUE):
  1. `TierSweepTest` is replaced by three or four modules whose combined test names and count equal the original 76 (109 in the whole file; see 16-PARITY.md), shown by a before and after comparison.
  2. Each module keeps its shared `.planning` writes safe under `async: false`, and the suite passes on both lanes.
  3. The `core_mix_ci` pin accepts the partition-ready core command and still rejects `mix test`, a missing `run:` and other wrong forms, with in-memory negative controls.
  4. The merged PR changes `test/**` and planning files only (no `lib/**` or `.github/**`), and its exact-head required checks are green.

**Plans**: 5/5 plans complete
- [x] 16-01-PLAN.md
- [x] 16-02-PLAN.md
- [x] 16-03-PLAN.md
- [x] 16-04-PLAN.md
- [x] 16-05-PLAN.md

### Phase 17: Partition matrix and measured result

Activated as `ci-critical-path:17` by INT-20261205-05.

**Goal**: Both lanes run as a pinned `mix test --partitions` matrix with every gate intact, and the measured before and after critical path is on record.
**Depends on**: Phase 16
**Requirements**: CIPATH-04, CIPATH-05
**Success Criteria** (what must be TRUE):
  1. The matrix legs are pinned to `1..N` on both lanes, `ci-gate` fails when any leg fails or is skipped, and the union of tests across legs equals the unpartitioned set.
  2. `core` keeps `mix ci` semantics and the floor keeps `--warnings-as-errors --include prod_guard` with the release include; `core` and `floor` still resolve for the agent-merge rule.
  3. `ci.yml` is at or below 250 lines with three workflows, SHA-pinned actions and a literal `timeout-minutes` on every job, and `ci_shape_test.exs` passes unedited in the same PR.
  4. The floor timeout literal follows the Phase 15 measurement, and `CI-PERFORMANCE.md` records at least three exact-head runs before and after, a green final head, and an honest saving.
  5. No dependency, gate, lane, job, test or coverage was removed or lowered, and nothing was released, tagged, published or deployed.

**Plans**: 2/2 plans complete
- [x] 17-01-PLAN.md: partition `core` and `floor` into a pinned 4-leg `--partitions` matrix with host groups on legs 3 and 2 (PR #142)
- [x] 17-02-PLAN.md: record the measured before and after critical path, the stop-rule verdict and the closeout receipt

**Delivery rule (ADR 0021):** no `test/contract/**` file changes in a PR that also changes `lib/**` or `.github/**`. Phases 15 and 16 are test-only and Phase 17 is `.github` only, so the ordering carries the rule.

**Out of scope:** `paths:` filters or lane skipping; moving `mix ci` content to nightly; lowering StreamData `max_runs`; test excludes; larger or paid runners; `async: true` for `TierSweepTest`; a new dependency; Canvas containment, the installer and any browser lane; release PR #21, tag publication, Hex publish, version bump and deployment; closing the guard aggregate or unblocking Walking Skeleton.

| Requirement | Phase | Status |
|-------------|-------|--------|
| CIPATH-01 | Phase 15 | Pending |
| CIPATH-02 | Phase 15 | Pending |
| CIPATH-03 | Phase 16 | Pending |
| CIPATH-04 | Phase 17 | Pending |
| CIPATH-05 | Phase 17 | Pending |

**Coverage:** 5/5 selected requirements mapped; none unmapped.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 15. Baseline and tier-sweep memoization | 3/3 | Complete    | 2026-12-05 |
| 16. Split TierSweepTest | 5/5 | Complete    | 2026-12-05 |
| 17. Partition matrix and measured result | 2/2 | Complete    | 2026-12-06 |

<details>
<summary>✅ v0.13 Fresh-Host Consumer Proof (Phase 14) — SHIPPED 2026-12-05</summary>

- [x] Phase 14: Fresh-Host Consumer Proof (4/4 plans) — completed 2026-12-05

</details>
