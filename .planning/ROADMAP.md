# Roadmap: Fablebook

## Milestones

- 🚧 **v0.17 Canvas Browser Fidelity** — Phases 23 and 24, in progress. [Requirements](REQUIREMENTS.md) · [recommendation](research/2026-12-10-canvas-browser-fidelity-recommendation.md) · [selection intent](intent/sources/2026-12-10-01-select-v017-canvas-browser-fidelity.md)
- ✅ **v0.16 Canvas Containment** — Phase 22 delivered and archived (CTAIN-05 deferred, CTAIN-06 guide clause not met). [Audit](milestones/v0.16-MILESTONE-AUDIT.md) · [requirements](milestones/v0.16-REQUIREMENTS.md) · [roadmap](milestones/v0.16-ROADMAP.md) · [recommendation](research/2026-12-09-canvas-containment-recommendation.md) · [selection intent](intent/sources/2026-12-09-04-select-v016-canvas-containment.md)
- ✅ **v0.15 Test-Suite Efficiency** — Phases 18 to 21 delivered and archived. [Closeout](milestones/v0.15-CLOSEOUT.md) · [audit](milestones/v0.15-MILESTONE-AUDIT.md) · [requirements](milestones/v0.15-REQUIREMENTS.md) · [roadmap](milestones/v0.15-ROADMAP.md) · [selection intent](intent/sources/2026-12-06-01-select-v015-test-suite-efficiency.md)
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

## v0.17 — Canvas Browser Fidelity

**Milestone key:** canvas-browser-fidelity

v0.17 Canvas Browser Fidelity (selected in INT-20261210-01) proves in a real browser, on `hosts/vanilla`, the Canvas claims v0.16 could only test server-side, with one gated `e2e` job and no gate lowered. Two phases: first recover `ci.yml` headroom and record the browser runner, then add the browser proofs, the `e2e` job and an honest ledger for v0.16's eight `not-run` rows. Media emulation, viewport sweeps, visual baselines, Firefox and WebKit, Placement and static render (CTAIN-05), and the All-scenarios grid stay out. Product reality stays at Runnable demo plus a fidelity receipt; it is not dogfood. Wider product work stays directional in the [rolling product roadmap](references/PRODUCT-ROADMAP.md).

Inherited stops are unchanged: the guard aggregate stays open, Walking Skeleton stays blocked, R9 stays denied and unconsumed, SEC-04 stays limited to the one-Scenario bundle, and the local `act` no-retry stop stays in force (local `act` cannot run the pinned amd64 container on this machine, so hosted CI is the only `e2e` receipt). No release, tag push, Hex publish or deployment is authorized; release PR #21 and issue #89 are untouched.

Delivery order follows ADR 0021: any change to `test/contract/ci_shape_test.exs` (or another contract file) lands in its own PR, never with the `.github/**` or `lib/**` change it guards; the `ci.yml` refactor PR is separate from the PR that adds the `e2e` job.

## Phases

- [x] **Phase 23: CI headroom and browser runner** - Recover at least 30 lines under the `ci.yml` cap without losing a gate, and record the browser runner decision (completed 2026-12-19)
- [x] **Phase 24: Canvas browser proofs and e2e lane** - Prove Canvas fidelity, isolation, navigation interception and the hook in a browser on hosted CI, and settle v0.16's eight `not-run` rows (completed 2026-12-19)

## Phase Details

### Phase 23: CI headroom and browser runner
**Goal**: The CI workflow has room for one more job with every existing gate intact, and the project has a recorded, spike-backed choice of browser runner (with its pin, missing-baseline guard and fallback) that Phase 24 can build on.
**Mode:** mvp
**Depends on**: Phase 22
**Requirements**: FIDEL-01, FIDEL-02
**Success Criteria** (what must be TRUE):
  1. `ci.yml` on `main` is at most 220 lines, and every job, gate, SHA pin, `timeout-minutes` and required check that existed before is still present, shown by an unchanged `ci_shape_test` passing on the refactor PR's green exact-head hosted run.
  2. The refactor-only PR changes no `test/contract/**` file; any shape-pin change needed for the moved steps (or to admit the later `e2e` job) merged earlier in its own test-only PR with a failing control.
  3. A recorded decision (an ADR 0011 amendment or a new ADR) answers Q1 and Q9: it names the browser runner and its exact pin, a guard that fails when a baseline is missing, and the generated `@playwright/test` fallback, and lists media emulation, viewport sweeps and visual baselines as out of scope.
  4. The decision cites a local run of the chosen runner opening a `hosts/vanilla` canvas URL, with each spike criterion reported as `pass`, `fail` or `not-run` with a reason; nothing that did not run is reported as `pass`.
**Plans**: 4/4 plans complete
- [x] 23-01-PLAN.md
- [x] 23-02-PLAN.md
- [x] 23-03-PLAN.md
- [x] 23-04-PLAN.md

### Phase 24: Canvas browser proofs and e2e lane
**Goal**: A real browser on hosted CI shows that a Scenario's canvas on `hosts/vanilla` renders with the host's own CSS, fonts, CSP and hook, contains its failures and navigation, and every v0.16 `not-run` row now has an honest verdict.
**Mode:** mvp
**Depends on**: Phase 23
**Requirements**: FIDEL-03, FIDEL-04, FIDEL-05, FIDEL-06, FIDEL-07, FIDEL-08
**Success Criteria** (what must be TRUE):
  1. A browser opening a Scenario's canvas iframe on `hosts/vanilla` sees the host's real `app.css` and fonts applied, no `securitypolicyviolation` under the nonce CSP, the `FablebookCanvas` hook mounted, and a canvas event arriving in the signed-topic event log.
  2. In a browser, a failing Scenario's typed panel and a mutating Scenario's styles and DOM stay inside their own canvas document, while the workbench and a sibling canvas keep responding.
  3. Clicking a link and submitting a form inside the canvas leaves the iframe on its own URL, and the event log records "Would navigate to /x".
  4. One `e2e` job runs these browser proofs on hosted CI in a pinned container and is in `ci-gate`'s `needs`; `ci.yml` stays at or under 250 lines with exactly 3 workflows, SHA-pinned actions and `timeout-minutes` on every job, and the exact-head run's critical path is measured and recorded.
  5. A verification ledger lists each of v0.16's eight `not-run` rows as `pass` with a hosted CI run link, `fail`, or `not-run` with its reason (panel styling and the visible event log stay `not-run` as out of scope); nothing is `pass` that did not run.
**Plans**: 5/5 plans complete
**Wave 1**
- [x] 24-01-PLAN.md — Browser harness, the Wave 0 smoke and the digest-pinned `e2e` job with `bin/verify_e2e`

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 24-02-PLAN.md — Nonce CSP wiring, the library nonce adoption, the docs/ADR amendments and FIDEL-03 fidelity

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 24-03-PLAN.md — Navigation interception, the server clause and FIDEL-05/FIDEL-06

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 24-04-PLAN.md — FIDEL-04 isolation, the sibling and failing canvases, and the one-reload observation

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 24-05-PLAN.md — The eight-row ledger, the exact-head critical-path measurement and the CI performance entry

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 23. CI headroom and browser runner | 4/4 | Complete    | 2026-12-19 |
| 24. Canvas browser proofs and e2e lane | 5/5 | Complete    | 2026-12-19 |

<details>
<summary>✅ v0.16 Canvas Containment (Phase 22) — SHIPPED 2026-12-09</summary>

- [x] Phase 22: Canvas containment core (5/5 plans) — completed 2026-12-09

CTAIN-05 is deferred to the next milestone (Placement and static render); it is not weakened.
CTAIN-06's security-guide clause is deferred and recorded not met (INT-20261209-06). Eight browser-level rows stayed `not-run`; v0.17 owns their verdicts.

</details>

<details>
<summary>✅ v0.15 Test-Suite Efficiency (Phases 18 to 21) — SHIPPED 2026-12-09</summary>

- [x] Phase 18: Deterministic redaction and catalog tests (5/5 plans) — completed 2026-12-06
- [x] Phase 19: Receipt memoization and cost profile (4/4 plans) — completed 2026-12-09
- [x] Phase 20: Evidence-based test trimming and lint-ready CI shape pin (4/4 plans) — completed 2026-12-09
- [x] Phase 21: Fast lint job and measured result (3/3 plans) — completed 2026-12-09

</details>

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
