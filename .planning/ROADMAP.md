# Roadmap: Fablebook

## Milestones

- 🚧 **v0.10 Render Seam, Rules and Generated Tests** — Phase 11, active. [Selected scope](intent/sources/2026-12-03-04-approve-render-seam-successor.md) · [Requirements](REQUIREMENTS.md)
- ✅ **v0.9 Story Model and Catalog** — Phase 10, completed 2026-12-03 with the accepted Screen and Journey presentation and passing exact-head hosted checks. [Closeout](milestones/v0.9-CLOSEOUT.md) · [archive](milestones/v0.9-ROADMAP.md) · [requirements](milestones/v0.9-REQUIREMENTS.md) · [audit](milestones/v0.9-MILESTONE-AUDIT.md)
- ✅ **v0.8 Fixed Logistify Scenario Bundle** — Phase 9, completed 2026-12-01 as a bounded development milestone. No package release, deployment, or remote publishing. [Closeout](milestones/v0.8-CLOSEOUT.md) · [archive](milestones/v0.8-ROADMAP.md) · [requirements](milestones/v0.8-REQUIREMENTS.md) · [audit](milestones/v0.8-MILESTONE-AUDIT.md)
- ✅ **v0.7 First Inspectable Book** — Phase 8, completed 2026-11-26. [Closeout](milestones/v0.7-CLOSEOUT.md) · [archive](milestones/v0.7-ROADMAP.md)
- ✅ **v0.6 Guard Scope Reconciliation** — Phase 7, completed 2026-11-20. [Closeout](milestones/v0.6-CLOSEOUT.md) · [archive](milestones/v0.6-ROADMAP.md)
- ✅ **v0.5 Bounded EX-177 Provenance Follow-through** — Phase 6, completed 2026-11-19. [Closeout](milestones/v0.5-CLOSEOUT.md) · [archive](milestones/v0.5-ROADMAP.md)
- ✅ **v0.4 Guard Aggregate Reconciliation** — Phases 3–5, completed 2026-11-19. [Closeout](milestones/v0.4-CLOSEOUT.md) · [archive](milestones/v0.4-ROADMAP.md)
- ✅ **v0.3 Bounded ASN.1 RTT Guard Evidence** — Phase 2, completed 2026-11-13. [Closeout](milestones/v0.3-CLOSEOUT.md) · [archive](milestones/v0.3-ROADMAP.md)
- ✅ **v0.2 Guard coverage recovery** — Phase 1, completed 2026-11-11. [Closeout](milestones/v0.2-CLOSEOUT.md) · [archive](milestones/v0.2-ROADMAP.md)
- ⚠️ **v0.1 Legacy planning cycle** — superseded and incomplete; not a whole-product ship claim. [Historical archive](milestones/v0.1-ROADMAP.md)

## v0.10 — Render Seam, Rules and Generated Tests

**Milestone key:** story-model

Phase 11 activates legacy Phase 4 as `story-model:11`. Its prerequisite `story-model@v0.9:10` selects the merged Phase 10 receipt from v0.9. PR #116 fixed the version binding and passed hosted CI. Controls and URL state, the thin Bundle slice, and Canon core depend on Phase 11 under their existing owners. [Deliveries](references/PHASE-DELIVERIES.json) · [Phase map](migrations/2026-11-11-milestone-reset/PHASE-MAP.json) · [Prerequisite fix](https://github.com/szTheory/fablebook/pull/116)

## Phases

- [x] **Phase 11: Render Seam, Rules and Generated Tests** - Developers can render, check, and export evidence for the same compiled Scenario through the Canvas, generated tests, and local Manifest. (completed 2026-12-03)

<details>
<summary>✅ v0.8 Fixed Logistify Scenario Bundle (Phase 9) — COMPLETE 2026-12-01</summary>

- [x] Phase 9: Generate the fixed Scenario bundle (3/3 plans, 7 tasks) — complete 2026-12-01.
- Verification: 8/8 must-haves passed; Nyquist compliant; 5/5 requirements, 1/1 integration, and 3/3 end-to-end flows satisfied.
- Delivery: PR #110 exact-head CI and post-merge main CI passed. The audit records non-blocking traceability, UI, and existing floor dependency debt.
- Scope stayed local to development/test. Browser verification, remote publishing, release, deployment, and follow-on scope were not included.

</details>

<details>
<summary>✅ v0.7 First Inspectable Book (Phase 8) — COMPLETE 2026-11-26</summary>

- [x] Phase 8: Deliver the fixed cited operator Book through the local catalog and host Canvas — 6/6 plans, 15 tasks.
- See the [v0.7 archive](milestones/v0.7-ROADMAP.md), [requirements](milestones/v0.7-REQUIREMENTS.md), and [audit](milestones/v0.7-MILESTONE-AUDIT.md).

</details>

<details>
<summary>✅ v0.6–v0.2 (Phases 1–7) — COMPLETE 2026-11-20</summary>

- [x] Phase 7: Guard scope reconciliation — v0.6.
- [x] Phase 6: EX-177 provenance follow-through — v0.5.
- [x] Phases 3–5: Guard aggregate reconciliation — v0.4.
- [x] Phase 2: Bounded ASN.1 RTT guard evidence — v0.3.
- [x] Phase 1: Guard coverage recovery — v0.2.
- See the [milestone history](MILESTONES.md) and archived phase evidence under milestones.

</details>

## Phase Details

### Phase 11: Render Seam, Rules and Generated Tests

**Goal**: Developers can use compiled Scenarios as a shared input for the host Canvas, generated tests, strict rules, and deterministic Manifest output. Each consumer identifies the Scenario and exposes the limits of its evidence.

**Depends on**: Phase 10

**Requirements**: RENDER-01, TEST-01, TEST-02, RULE-01, MANIFEST-01, REG-01

**Success Criteria** (what must be TRUE):
  1. A developer can render the same compiled arity-0 data or arity-1 HEEx Scenario through the host Canvas and outside LiveView, using the same Scenario identity and render mode. Comparable digests stay stable across known request-only changes and change with authored attrs or content. Authored IDs, references, dates, and meaningful values retain their meaning. Socket-dependent subjects return a typed error and show an evidence gap. (RENDER-01)
  2. A developer can generate one discoverable ExUnit test per authored Scenario in a resolved Book and mount a selected Scenario separately with `mount_scenario/2` via `live_isolated`. An independent Phoenix component and endpoint exercise both authored forms. An absent situation, invalid declared attr or slot, and unresolved fixture citation fail at their earliest checked boundaries. (TEST-01, TEST-02)
  3. A developer sees stable rule IDs for situation, declared component input, citation resolution against authoritative fixture records, and visible placeholder copy. The same copy violation reports an error by default, a warning in Draft, and a visible and counted Waiver when its rule and Story or Scenario match. The valid independent fixture has zero Waivers. Crashes, missing evidence, and unsupported rendering produce non-passing outcomes. (RULE-01)
  4. A developer can produce the local `index.json` and `components.json` with stable Scenario identities, render mode or evidence type, and relative source provenance. Repeated and permuted inputs produce byte-identical files, and the drift check rejects stale committed output. The fixed Bundle retains its deterministic redacted output and matches the failed shipment's Manifest and test identity, provenance, and equivalent content after existing sanitization. Browser-only Bundle evidence remains `not-run`. (MANIFEST-01, REG-01)
  5. A developer can open the Dispatcher Screen directly, switch between both Scenarios in the real host Canvas, and inspect a separate five-step recovery Journey with two rendered states and three explicit gaps. A focused browser check verifies the inner Canvas. Development and test retain their local paths, production route and Story exclusion pass, and the required hosted CI lanes pass on the reviewed PR head before merge. (REG-01)

**Plans**: 5 reviewed plans / 14 tasks across 4 waves.
**Wave 1**
- [x] 11-01-PLAN.md

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 11-02-PLAN.md

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 11-03-PLAN.md
- [x] 11-04-PLAN.md

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 11-05-PLAN.md

**UI hint**: yes

**Scope boundary:** Use the existing dependencies, host layout, fixed Bundle, and production exclusion. The wider rule inventory, production Canon, general Journey authoring, full Manifest routes, Controls, general Bundle selection, adopter migrations, visual baselines, tag publication, release, and deployment stay outside this phase. The guard aggregate stays open, Walking Skeleton stays blocked, candidate stays null, guard implementation remains unauthorized, R9 is denied and unconsumed, SEC-01 and SEC-04 remain Pending, and the local `act` no-retry stop stays in force. [Selected scope and boundaries](research/2026-12-03-render-seam-successor.md#evidence-and-boundaries)

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 11. Render Seam, Rules and Generated Tests | 5/5 | Complete    | 2026-12-03 |
