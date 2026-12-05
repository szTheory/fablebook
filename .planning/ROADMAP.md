# Roadmap: Fablebook

## v0.11 — Controls and URL State

**Milestone key:** controls-bundle

The owner approved the selected v0.11 scope on 2026-12-04. Phase 12's context, research, UI contract, and four reviewed plans are ready for execution.

## Milestones

- ◐ **v0.11 Controls and URL State** — selected and approved on 2026-12-04; Phase 12 plans are reviewed and ready to execute. Scope: typed Scenario controls, URL state round-tripping, safe Draft text and SEC-01 proof. [Selection intent](intent/sources/2026-12-04-01-approve-controls-and-url-state.md) · [requirements](REQUIREMENTS.md)
- ✅ **v0.10 Render Seam, Rules and Generated Tests** — one bounded phase, shipped 2026-12-04. [Closeout](milestones/v0.10-CLOSEOUT.md) · [archive](milestones/v0.10-ROADMAP.md) · [requirements](milestones/v0.10-REQUIREMENTS.md) · [audit](milestones/v0.10-MILESTONE-AUDIT.md)
- ✅ **v0.9 Story Model and Catalog** — Phase 10, completed 2026-12-03. [Closeout](milestones/v0.9-CLOSEOUT.md) · [archive](milestones/v0.9-ROADMAP.md) · [requirements](milestones/v0.9-REQUIREMENTS.md) · [audit](milestones/v0.9-MILESTONE-AUDIT.md)
- ✅ **v0.8 Fixed Logistify Scenario Bundle** — Phase 9, completed 2026-12-01. [Closeout](milestones/v0.8-CLOSEOUT.md) · [archive](milestones/v0.8-ROADMAP.md) · [requirements](milestones/v0.8-REQUIREMENTS.md) · [audit](milestones/v0.8-MILESTONE-AUDIT.md)
- ✅ **v0.7 First Inspectable Book** — Phase 8, completed 2026-11-26. [Archive](milestones/v0.7-ROADMAP.md) · [requirements](milestones/v0.7-REQUIREMENTS.md) · [audit](milestones/v0.7-MILESTONE-AUDIT.md)
- ✅ **v0.6 Guard Scope Reconciliation** — Phase 7, completed 2026-11-20. [Archive](milestones/v0.6-ROADMAP.md) · [requirements](milestones/v0.6-REQUIREMENTS.md) · [audit](milestones/v0.6-MILESTONE-AUDIT.md)
- ✅ **v0.5 Bounded EX-177 Provenance Follow-through** — Phase 6, completed 2026-11-19. [Archive](milestones/v0.5-ROADMAP.md) · [requirements](milestones/v0.5-REQUIREMENTS.md)
- ✅ **v0.4 Guard Aggregate Reconciliation** — Phases 3–5, completed 2026-11-19. [Archive](milestones/v0.4-ROADMAP.md) · [requirements](milestones/v0.4-REQUIREMENTS.md)
- ✅ **v0.3 Bounded ASN.1 RTT Guard Evidence** — Phase 2, completed 2026-11-13. [Archive](milestones/v0.3-ROADMAP.md) · [requirements](milestones/v0.3-REQUIREMENTS.md)
- ✅ **v0.2 Guard coverage recovery** — Phase 1, completed 2026-11-11. [Archive](milestones/v0.2-ROADMAP.md) · [requirements](milestones/v0.2-REQUIREMENTS.md)
- ⚠️ **v0.1 Legacy planning cycle** — superseded and incomplete; not a whole-product ship claim. [Historical archive](milestones/v0.1-ROADMAP.md)

## Current Direction

The owner approved v0.11 Controls and URL State. Phase 12 context, research, UI contract and plans are complete; execute the four reviewed waves below. The wider product sequence remains directional in the [rolling product roadmap](references/PRODUCT-ROADMAP.md).

## Phases

- [x] **Phase 12: Controls and URL State** - An author can safely edit a Scenario's declared attributes, reproduce the selected view through its URL, and copy Draft Scenario text without evaluating code, creating atoms from input, or writing files. (completed 2026-12-04)

## Phase Details

### Phase 12: Controls and URL State

Legacy Phase 5, activated as `controls-bundle:12` for v0.11 after the delivered `story-model:11` prerequisite.

**Goal:** An author can safely edit a Scenario's declared attributes, reproduce the selected view through its URL, and copy Draft Scenario text without evaluating code, creating atoms from input, or writing files.

**Requirements:** CTRL-01, CTRL-03, CTRL-06, SEC-01

**Success criteria:**

1. In the minimal workbench, Scenario attributes show typed controls for boolean, integer, float and string values, plus a select for declared `values:`; complex attributes offer compiled presets; invalid input returns a typed error rather than crashing.
2. Reloading a workbench URL reproduces the selected view exactly, overrides above 2 KiB are refused, and browser Back restores the prior workbench URL.
3. “Copy as scenario” returns Elixir text for a Draft Scenario with overridden attributes and a TODO situation; values come only from typed controls, no atoms are created, and nothing is written to disk.
4. Properties show zero new atoms after warm-up through the real `handle_params` for arbitrary URL and control input; an XSS corpus remains escaped; mutation-proven tests fail if a Credo ban or guard is removed; Muex floors for `Cast` and `URLState` are committed.

**Dependencies:** Delivered v0.10 Phase 11 (`story-model:11`).

**Plan estimate:** 4 plans.

**Plans**: 4 reviewed plans / 9 tasks across 4 waves.
**Wave 1**
- [x] 12-01-PLAN.md — Typed Cast and Inspector controls

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 12-02-PLAN.md — Canonical URL state and history

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 12-03-PLAN.md — Safe Draft Scenario copy

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 12-04-PLAN.md — SEC-01 security proofs and mutation floors

**Out of scope:** Thin Bundle and SEC-04, general Journey authoring, adopter dogfood, applied brand canon, arbitrary code input, persistence, external writes, publication, release, deployment, and closure of the wider guard aggregate.

| Requirement | Phase | Status |
|-------------|-------|--------|
| CTRL-01 | Phase 12 | Pending |
| CTRL-03 | Phase 12 | Pending |
| CTRL-06 | Phase 12 | Pending |
| SEC-01 | Phase 12 | Pending |

**Coverage:** 4/4 selected requirements mapped; none unmapped.
