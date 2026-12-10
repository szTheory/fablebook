# Roadmap: Fablebook

## Milestones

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

## v0.16 — Canvas Containment

**Milestone key:** canvas-containment

v0.16 Canvas Containment shipped 2026-12-09 (selected in INT-20261209-04): one phase, a no-browser core slice that makes the Canvas a macro-owned, contained route served by `hosts/vanilla`. Wider product work stays directional in the [rolling product roadmap](references/PRODUCT-ROADMAP.md).

Inherited stops are unchanged: the guard aggregate stays open, Walking Skeleton stays blocked, R9 stays denied and unconsumed, SEC-04 stays limited to the one-Scenario bundle, and the local `act` no-retry stop stays in force. No release, tag push, Hex publish or deployment is authorized.

## Phases

- [x] **Phase 22: Canvas containment core** (5/5 plans), completed 2026-12-09

### Phase 22: Canvas containment core

**Goal**: A fresh Phoenix host serves Scenarios in a macro-owned canvas route, and whatever one Scenario does wrong stays inside its own canvas, proven server-side with no browser lane.
**Mode:** mvp
**Depends on**: v0.11 Phase 12; Q8 and Q23 resolved by INT-20261209-04
**Requirements**: CTAIN-01, CTAIN-02, CTAIN-03, CTAIN-04, CTAIN-05, CTAIN-06, CTAIN-07
**Success Criteria** (what must be TRUE):
  1. `hosts/vanilla` serves a Scenario at a canvas URL through `fablebook/2` and its own pipeline, with no hand-written canvas route, and `hosts/operator` still passes unchanged.
  2. A Scenario that raises, throws, exits, exceeds 2 s or a heap cap, or crashes a LiveComponent in `handle_event` shows a typed error panel while the workbench and other canvases keep running; each adversarial fixture has a failing control.
  3. A forged or expired topic token is rejected, the event log keeps string names and 4 KB-truncated payloads, no atom is created from input (property), and unhandled events and navigation log "Event recorded" or "Would navigate to /x".
  4. `sandbox` is gone as a claimed control in SEC-03 and the docs, ADR 0003 records the per-tile default, and the verification report marks rendered-iframe fidelity and DOM isolation `not-run`.
  5. `ci.yml` stays at or under 250 lines with no new job; every `test/contract/**` change lands in a PR separate from `lib/**` and `.github/**` changes (ADR 0021); amended by INT-20261209-06: new (added) contract files may share a PR with `lib/**` (ADR 0021), and no existing contract file is edited in a lib or workflow PR.
**Plans**: 5/5 plans executed
- [x] 22-01-PLAN.md Docs, claims, CTAIN-05 deferral and contract floor
- [x] 22-02-PLAN.md Macro-owned canvas route served by hosts/vanilla (tracer)
- [x] 22-03-PLAN.md Scenario containment and typed error panel
- [x] 22-04-PLAN.md Signed canvas topic token
- [x] 22-05-PLAN.md Event log, catch-alls and verification closeout

CTAIN-05 is deferred to the next milestone (Placement and static render); it is not weakened.
CTAIN-06's security-guide clause is deferred and recorded not met (INT-20261209-06); the other CTAIN-06 claims are fixed in this phase.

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
