# Roadmap: Fablebook

## Milestones

- 🚧 **v0.15 Test-Suite Efficiency** — Phases 18 to 21 active. [Requirements](REQUIREMENTS.md) · [selection intent](intent/sources/2026-12-06-01-select-v015-test-suite-efficiency.md) · [v0.14 audit debt list](milestones/v0.14-MILESTONE-AUDIT.md)
- ✅ **v0.14 CI Critical Path** — Phases 15 to 17 delivered and archived. [Closeout](milestones/v0.14-CLOSEOUT.md) · [audit](milestones/v0.14-MILESTONE-AUDIT.md) · [requirements](milestones/v0.14-REQUIREMENTS.md) · [roadmap](milestones/v0.14-ROADMAP.md) · [selection intent](intent/sources/2026-12-05-05-approve-ci-critical-path.md)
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

## v0.15 — Test-Suite Efficiency

**Milestone key:** suite-efficiency

The Owner selected v0.15 Test-Suite Efficiency on 2026-12-06 in [INT-20261206-01](intent/sources/2026-12-06-01-select-v015-test-suite-efficiency.md), with the judgment latitude of INT-20261205-07. v0.14 cut the median hosted critical path from 11:21 to 4:33 with a 4-leg partition matrix; its audit left a short debt list that now sets the fixed cost: two hosted wall-clock assertions that flaked against ADR 0015, `verify_receipt_lines!` at 6.6 to 8.7 s per `assert_receipt!` call, no fast lint signal, and a suite that has never been trimmed on evidence. The milestone keeps every gate and the same coverage while making the suite cheaper to run and to trust.

Four phases follow ADR 0021 ordering. Phases 18 to 20 change `test/**` and planning files only (no `lib/**`, no `.github/**`), and Phase 20 lands the `ci_shape_test` rule that accepts a `lint` job. Phase 21 changes `.github/workflows/ci.yml` and planning files only, so no PR pairs a `test/contract/**` edit with `.github/**`. No requirement changes `lib/**` behavior.

The only typed prerequisite, `ci-critical-path:17` (v0.14 Phase 17), is delivered. Wider product work stays directional in the [rolling product roadmap](references/PRODUCT-ROADMAP.md).

Inherited stops are unchanged: the guard aggregate stays open, Walking Skeleton stays blocked, R9 stays denied and unconsumed, SEC-04 stays limited to the one-Scenario bundle, the local `act` no-retry stop stays in force, and no release, tag push, Hex publish, version bump or deployment is authorized. Release PR #21 and issue #89 stay untouched.

## Phases

- [x] **Phase 18: Deterministic redaction and catalog tests** - The two wall-clock assertions that flaked on hosted runners are replaced by deterministic proxies that still fail when the property they guard is broken. (completed 2026-12-06)
- [x] **Phase 19: Receipt memoization and cost profile** - Receipt verification runs once per distinct receipt, and a ranked cost and blind-spot profile of the suite replaces opinion as the basis for trimming. (completed 2026-12-09)
- [x] **Phase 20: Evidence-based test trimming and lint-ready CI shape pin** - Low-value tests are removed, merged or replaced with a parity record, and the CI shape pin is ready to accept a `lint` job. (completed 2026-12-09)
- [x] **Phase 21: Fast lint job and measured result** - A fast `lint` job gives an early failure signal inside the `ci.yml` budget, and the before and after hosted result is recorded honestly. (completed 2026-12-09)

## Phase Details

### Phase 18: Deterministic redaction and catalog tests

Activated as `suite-efficiency:18` by INT-20261206-01.

**Goal**: Redaction cost and catalog build scaling are asserted by deterministic proxies, so no test in the suite can fail a green head because a hosted runner was slow.
**Depends on**: Phase 17
**Requirements**: SUITE-01, SUITE-02, SUITE-08 (SUITE-08 is the scope extension recorded as OPEN-QUESTIONS Q43, INT-20261206-01)
**Success Criteria** (what must be TRUE):
  1. `Fablebook.Bundle.RedactTest` contains no assertion on elapsed wall-clock time; the 128 KB redaction-cost property is asserted through a counted-work, scaling-ratio or reductions proxy (ADR 0015).
  2. `Fablebook.CatalogPerformanceTest` contains no assertion on elapsed wall-clock time; the 500 versus 5,000 Scenario scaling and no-`Code`-call properties are asserted through a deterministic proxy (ADR 0015, PERF-01).
  3. Each proxy has a control that fails when the guarded property is broken (for example a deliberately super-linear stand-in), and the controls run in the suite.
  4. Both tests pass 20 consecutive local runs, the merged PR changes `test/**` (including `hosts/*/test/**` for the SUITE-08 deadline audit) and planning files only, and its exact-head required checks are green.
  5. `Fablebook.Bundle.MarkupTest` and `Fablebook.Bundle.EntitiesTest` also contain no assertion on elapsed wall-clock time (SUITE-08), each with a failing control, and every explicit wall-clock deadline tighter than the ExUnit default in `test/**` and `hosts/*/test/**` has a recorded disposition (measured unable to fire on a correct run, or converted to a completion-based wait); a contract-test site is deferred to an owner item.

**Plans**: 5/5 plans complete

Plans:
- [x] 18-01-PLAN.md — Work-measurement helper and RedactTest reductions budget with controls (SUITE-01)
- [x] 18-02-PLAN.md — CatalogPerformanceTest reductions ratio and ceiling with controls, trace deadlines removed (SUITE-02)
- [x] 18-03-PLAN.md — MarkupTest and EntitiesTest reductions budgets with controls (SUITE-08)
- [x] 18-04-PLAN.md — Deadline audit and completion-based waits across test/** and hosts/*/test/** (SUITE-08)
- [x] 18-05-PLAN.md — 20-run evidence, verification record, PR and exact-head green merge (SUITE-01, SUITE-02, SUITE-08)

### Phase 19: Receipt memoization and cost profile

Activated as `suite-efficiency:19` by INT-20261206-01.

**Goal**: `assert_receipt!` stops re-verifying the same receipt, and the suite's remaining cost and blind spots are ranked from measurement so every later trim cites evidence.
**Depends on**: Phase 18
**Requirements**: SUITE-03, SUITE-04
**Success Criteria** (what must be TRUE):
  1. `verify_receipt_lines!` goes through `Fablebook.Test.Memo` with a content-digest key, and a focused test shows repeated `assert_receipt!` calls in one VM verify each distinct receipt once.
  2. Every adverse-control test that expects a rejection (wrong lane, duplicate or missing beam, wrong total, broken link, bad footer) still exercises the real verifier and still fails when its input is corrected; none reads a cached success.
  3. The per-call cost of `assert_receipt!` is recorded before and after in `CI-PERFORMANCE.md` against the 6.6 to 8.7 s baseline.
  4. `CI-PERFORMANCE.md` holds a ranked cost profile (slowest files and tests from a `--slowest` run, per-leg totals) and a blind-spot review from a Muex or property run, naming each candidate trim with its evidence.
  5. The merged PR changes `test/**` and planning files only, and its exact-head required checks are green.

**Plans**: 4/4 plans complete

Plans:
- [x] 19-01-PLAN.md — Before-change receipt cost, ranked per-lane suite profile and hosted per-leg totals as committed evidence (SUITE-03, SUITE-04)
- [x] 19-02-PLAN.md — Memoize verify_receipt_lines! with a content-digest key, focused verify-once test and adverse controls that never read a cached success (SUITE-03)
- [x] 19-03-PLAN.md — After-change cost, Muex blind-spot run, and the CI-PERFORMANCE.md profile with named candidate trims (SUITE-03, SUITE-04)
- [x] 19-04-PLAN.md — 20-run and floor evidence, verification record, new PR and exact-head green merge (SUITE-03, SUITE-04)

### Phase 20: Evidence-based test trimming and lint-ready CI shape pin

Activated as `suite-efficiency:20` by INT-20261206-01.

**Goal**: Tests the Phase 19 profile shows to be low-value are removed, merged or replaced by faster deterministic tests without lowering any gate, and `ci_shape_test` is ready to accept the `lint` job that Phase 21 adds.
**Depends on**: Phase 19
**Requirements**: SUITE-05 (the `ci_shape_test` rule that Phase 21 relies on is a prerequisite plan of this phase; SUITE-06 itself is delivered in Phase 21)
**Success Criteria** (what must be TRUE):
  1. A parity record lists every removed, merged or replaced test with its evidence from the Phase 19 profile and the test or property that still covers the behavior; the before and after test counts reconcile to that list.
  2. Muex floors (Markup 100, Redact 100, Publish 82) and every golden hold, and no gate, coverage or negative control is lowered or skipped.
  3. `ci_shape_test.exs` accepts a `lint` job in `ci.yml` and in the `ci-gate` `needs` list, accepts today's `ci.yml` unchanged, and still rejects wrong forms (a missing `lint`, an unpinned action, a missing `timeout-minutes`, more than 250 lines), shown by in-memory negative controls.
  4. The merged PR changes `test/**` and planning files only (no `lib/**` or `.github/**`), and its exact-head required checks are green.

**Plans**: 4/4 plans complete

Plans:
- [x] 20-01-PLAN.md — Make `ci_shape_test` accept a conditional `lint` job (SHA-pinned, literal timeout, in the ci-gate needs, four required commands) with in-memory controls in two families (both readings of a missing lint), a 250/251 boundary pair and jq gate-behavior proof; today's ci.yml unchanged; draft PR opened for an early hosted signal (SUITE-05 prerequisite for SUITE-06)
- [x] 20-02-PLAN.md — Cheaper HexPublishTest (bounded concurrency of independent fixtures) and IntentTest (one corpus parse per module), each measured before and after and kept or reverted (SUITE-05)
- [x] 20-03-PLAN.md — ReceiptMemoTest footer merge and construction cost, the residual graph digest in `assert_receipt!`, and the TierSweepExclusions lane spread explained before touching, three ranked candidates recorded as kept unchanged (SUITE-05)
- [x] 20-04-PLAN.md — 20-run and floor evidence, paired suite profile, parity reconciliation, verification record, local Muex floor run for Markup, Redact and Publish, CI-PERFORMANCE.md section and the exact-head green PR; completion bookkeeping rides a post-merge docs-only PR (SUITE-05)

### Phase 21: Fast lint job and measured result

Activated as `suite-efficiency:21` by INT-20261206-01.

**Goal**: A pull request that has a format or Credo error fails within about two minutes of push, and the effect on the hosted critical path is on record without overstating it.
**Depends on**: Phase 20
**Requirements**: SUITE-06, SUITE-07
**Success Criteria** (what must be TRUE):
  1. `ci.yml` has a `lint` job running the format check, `compile --warnings-as-errors`, `credo --strict` and the xref cycle check, with a literal `timeout-minutes`, SHA-pinned actions and `ci-gate` failing when `lint` fails or is skipped.
  2. `ci.yml` is at or below 250 lines with three workflows, no `paths:` filter and every gate, lane and job kept, and `ci_shape_test.exs` passes unedited in the same PR (the merged PR changes `.github/**` and planning files only).
  3. `CI-PERFORMANCE.md` records the time to first failure for a deliberate lint error on a hosted run (a throwaway head, never merged) and shows it near two minutes from push.
  4. `CI-PERFORMANCE.md` records at least three exact-head hosted runs after the change, compares the critical path with the v0.14 median of 4:33, and states any saving or regression plainly; the final head is green with no `[ci skip]`.
  5. Nothing was released, tagged, published or deployed, and no dependency, gate, lane, job or coverage was removed or lowered.

**Plans**: 3/3 plans complete

Plans:
- [x] 21-01-PLAN.md — Add the `lint` job (format check, `compile --warnings-as-errors`, `credo --strict`, xref cycles) to `ci.yml` and the `ci-gate` needs inside the 247-line bound the unedited `ci_shape_test` allows, validated locally with actionlint, yamllint, offline zizmor and the four commands; committed, not pushed (SUITE-06)
- [x] 21-02-PLAN.md — Publish the head once, record at least three exact-head hosted attempts against the v0.14 median of 4:33 and three same-era baselines, and measure the time to first failure for a deliberate Credo and format error on a closed, unmerged throwaway PR (SUITE-06, SUITE-07)
- [x] 21-03-PLAN.md — After the merge, a docs-only PR records the measured result in CI-PERFORMANCE.md, the verification record, the SUITE-07 flip, the delivery receipt and the phase completion (SUITE-06, SUITE-07)

**Delivery rule (ADR 0021):** no `test/contract/**` file changes in a PR that also changes `lib/**` or `.github/**`. Phases 18 to 20 are test-only (Phase 20 carries the `ci_shape_test` rule) and Phase 21 is `.github`-only, so the ordering carries the rule.

**Out of scope:** any `lib/**` behavior change; lowering a gate, Muex floor, golden or StreamData `max_runs`; test excludes or skipped tests as a way to save time; `paths:` filters or lane skipping; `_build` caching from PR runs, an operator-host dependency cache or a parallel `host` job (ADR 0017 amendment, Owner decision); rebalancing partition legs or the floor leg 3 timeout literal; reducing the hosted Muex run (waits for its first weekly run on 2026-12-07); Canvas containment (waits on Q8 and Q23); release PR #21, tag publication, Hex publish, version bump and deployment.

| Requirement | Phase | Status |
|-------------|-------|--------|
| SUITE-01 | Phase 18 | Pending |
| SUITE-02 | Phase 18 | Pending |
| SUITE-03 | Phase 19 | Pending |
| SUITE-04 | Phase 19 | Pending |
| SUITE-05 | Phase 20 | Pending |
| SUITE-06 | Phase 21 | Pending |
| SUITE-07 | Phase 21 | Pending |

**Coverage:** 7/7 selected requirements mapped; none unmapped, none duplicated.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 18. Deterministic redaction and catalog tests | 5/5 | Complete    | 2026-12-06 |
| 19. Receipt memoization and cost profile | 4/4 | Complete    | 2026-12-09 |
| 20. Evidence-based test trimming and lint-ready CI shape pin | 4/4 | Complete    | 2026-12-09 |
| 21. Fast lint job and measured result | 3/3 | Complete    | 2026-12-09 |

<details>
<summary>✅ v0.14 CI Critical Path (Phases 15 to 17) — SHIPPED 2026-12-06</summary>

- [x] Phase 15: Baseline and tier-sweep memoization (3/3 plans) — completed 2026-12-05
- [x] Phase 16: Split TierSweepTest (5/5 plans) — completed 2026-12-05
- [x] Phase 17: Partition matrix and measured result (2/2 plans) — completed 2026-12-06

</details>

<details>
<summary>✅ v0.13 Fresh-Host Consumer Proof (Phase 14) — SHIPPED 2026-12-05</summary>

- [x] Phase 14: Fresh-Host Consumer Proof (4/4 plans) — completed 2026-12-05

</details>
