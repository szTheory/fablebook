# Roadmap: Fablebook

## Milestones

- ✅ **v0.18 Chrome Asset Delivery** — Phases 25 and 26 (shipped 2026-12-20). [Audit](milestones/v0.18-MILESTONE-AUDIT.md) · [requirements](milestones/v0.18-REQUIREMENTS.md) · [roadmap](milestones/v0.18-ROADMAP.md)
- ✅ **v0.17 Canvas Browser Fidelity** — Phases 23 and 24 delivered and archived (shipped 2026-12-19). [Audit](milestones/v0.17-MILESTONE-AUDIT.md) · [requirements](milestones/v0.17-REQUIREMENTS.md) · [roadmap](milestones/v0.17-ROADMAP.md) · [recommendation](research/2026-12-10-canvas-browser-fidelity-recommendation.md) · [selection intent](intent/sources/2026-12-10-01-select-v017-canvas-browser-fidelity.md)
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

## Next Direction

v0.19 is fixed by owner direction (INT-20261219-05): the Logistify Showcase and Design Canon. A `design/` canon (user-facing glossary, personas, jobs, DTCG tokens) plus the Logistify operator and driver screen set with real happy, empty, error and boundary states and the recovery Journey, cited to that canon and reviewed in the UI catalog. New reviewable UI is its exit test; Placement and static render follow the showcase.

## Phases

<details>
<summary>✅ v0.18 Chrome Asset Delivery (Phases 25 and 26) — SHIPPED 2026-12-20</summary>

- [x] Phase 25: Shipped asset contract and delivery channel (5/5 plans) — completed 2026-12-20
- [x] Phase 26: Host consumption and browser proof (4/4 plans) — completed 2026-12-20

**Milestone summary:** The package ships the UI catalog's chrome stylesheet and the three canvas hooks as committed, digest-addressed, drift-checked assets. Both hosts consume them with no hand copies, and the existing `e2e` lane proves on a fresh vanilla host that the catalog renders with computed chrome styles, all three hooks mount, and the browser reports zero console/page errors. The four inherited UI-contract backstops are automated.

**Key decisions:** authored assets copied byte-for-byte to `priv/static` with a drift test (no build tool); a compile-time-embedded `Fablebook.Assets` plug with MD5 path routes and immutable caching; `window.FablebookHooks` as the single client contract; `csp_nonce_assign_key` threaded through the session MFA.

**Tech debt:** the macro's workbench route/session design (vanilla hand-wires routes, so a sidebar patch remounts), the operator reloader callback accumulation, the vanilla fixture's missing host-owned mobile disclosure JS, and the tarball test's derived expected set. See the [audit](milestones/v0.18-MILESTONE-AUDIT.md).

</details>

<details>
<summary>✅ v0.17 Canvas Browser Fidelity (Phases 23 and 24) — SHIPPED 2026-12-19</summary>

- [x] Phase 23: CI headroom and browser runner (4/4 plans) — completed 2026-12-19
- [x] Phase 24: Canvas browser proofs and e2e lane (5/5 plans) — completed 2026-12-19

</details>

<details>
<summary>✅ v0.16 Canvas Containment (Phase 22) — SHIPPED 2026-12-09</summary>

- [x] Phase 22: Canvas containment core (5/5 plans) — completed 2026-12-09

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
