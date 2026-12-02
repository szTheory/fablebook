# Roadmap: v0.9 Story Model and Catalog — Fablebook

**Milestone key:** story-model

## Milestones

- 🚧 **v0.9 Story Model and Catalog** — one approved phase, global Phase 10 (story-model:1); five plans and 14 tasks passed independent review. Plans 10-01 through 10-04 are complete. Final UI heading/typography corrections have a clean focused source review; the prior clean 32-file review is preserved verbatim. Full core/floor, host and production-boundary checks passed on the final implementation source; the TEL-03 diagnostic snapshot tests pass locally. Goal-backward verification found no implementation gaps (55/61 truths verified) and returned `human_needed`. Exact-head PR CI [46965910099](https://github.com/szTheory/fablebook/actions/runs/46965910099) and workflow dispatch [46965952568](https://github.com/szTheory/fablebook/actions/runs/46965952568) passed on `d7651e5`; dispatch canary passed 8 tests against LiveView `efd5bd368d4b15d99c07784b7aeaf72604d95c0f`. The final handoff commit will receive its own exact-head rerun. The fresh browser layout/reflow/keyboard review remains required and unavailable in the current browser tool. The approved test-only LazyHTML dependency remains isolated to the operator host. Typed prerequisite first-inspectable-book:8 is delivered.
- ✅ **v0.8 Fixed Logistify Scenario Bundle** — Phase 9, completed 2026-12-01 as a bounded development milestone. No package release, deployment, or remote publishing. [Closeout](milestones/v0.8-CLOSEOUT.md) · [archive](milestones/v0.8-ROADMAP.md) · [requirements](milestones/v0.8-REQUIREMENTS.md) · [audit](milestones/v0.8-MILESTONE-AUDIT.md)
- ✅ **v0.7 First Inspectable Book** — Phase 8, completed 2026-11-26. [Closeout](milestones/v0.7-CLOSEOUT.md) · [archive](milestones/v0.7-ROADMAP.md)
- ✅ **v0.6 Guard Scope Reconciliation** — Phase 7, completed 2026-11-20. [Closeout](milestones/v0.6-CLOSEOUT.md) · [archive](milestones/v0.6-ROADMAP.md)
- ✅ **v0.5 Bounded EX-177 Provenance Follow-through** — Phase 6, completed 2026-11-19. [Closeout](milestones/v0.5-CLOSEOUT.md) · [archive](milestones/v0.5-ROADMAP.md)
- ✅ **v0.4 Guard Aggregate Reconciliation** — Phases 3–5, completed 2026-11-19. [Closeout](milestones/v0.4-CLOSEOUT.md) · [archive](milestones/v0.4-ROADMAP.md)
- ✅ **v0.3 Bounded ASN.1 RTT Guard Evidence** — Phase 2, completed 2026-11-13. [Closeout](milestones/v0.3-CLOSEOUT.md) · [archive](milestones/v0.3-ROADMAP.md)
- ✅ **v0.2 Guard coverage recovery** — Phase 1, completed 2026-11-11. [Closeout](milestones/v0.2-CLOSEOUT.md) · [archive](milestones/v0.2-ROADMAP.md)
- ⚠️ **v0.1 Legacy planning cycle** — superseded and incomplete; not a whole-product ship claim. [Historical archive](milestones/v0.1-ROADMAP.md)

## Phases

- [ ] **Phase 10: Story Model and Catalog** - Developers can declare typed Stories and inspect a deterministic component Catalog while the delivered operator Book and fixed bundle remain usable.

## Phase Details

### Phase 10: Story Model and Catalog
**Goal**: Developers can declare typed Stories and inspect a deterministic, compatible component Catalog without disrupting the delivered operator Book or fixed bundle.
**Depends on**: Phase 9 (delivered); typed prerequisite `first-inspectable-book:8` (delivered)
**Requirements**: CORE-01, CORE-02, CORE-03 (partial), CORE-04, CORE-05, CORE-06, CORE-07, TEL-01, TEL-02, TEL-03, PERF-01, COMPAT-01, REG-01
**Success Criteria** (what must be TRUE):
  1. A developer can declare a compiled Story with one permitted subject and tier, author its arity-0 data and arity-1 HEEx Scenarios with escaped text and captured rich slots, and receive compile-time citation-shape and subject-kind/ownership errors that identify the invalid value and correction. (CORE-01, CORE-02, CORE-03 partial, CORE-07)
  2. A developer sees the same pure Catalog in development and test, with deterministic tier/Section/Foundations organization, stable module-and-function Scenario identities and direct URLs (including grouped Scenarios), and host reload discovers added and deleted Story modules without restart. (CORE-04, CORE-06)
  3. A developer browsing a Book sees listed components without Stories as Unstoried; required attrs use declared values in `default`, `examples`, then `values` order, or show “Needs a story,” and Fablebook never invents a value. (CORE-05)
  4. Catalog/declaration failures use the closed typed error set with actionable declaration details; emitted events exactly match the published event list and carry only IDs, counts, and enums with no Fablebook-attached handlers; the metrics recipe is available; the 5,000-Scenario build meets its time/scaling limits without `Code` calls; and `ComponentInfo` passes supported floor, latest, and LiveView canary contracts while reflection failure falls back to manual controls. Phoenix remains >=1.8.17 and root library dependency pins remain unchanged; the only added package is the owner-approved LazyHTML test dependency in the isolated operator host. (TEL-01, TEL-02, TEL-03, PERF-01, COMPAT-01)
  5. A developer can still navigate the delivered Book/Journey/Scenario hierarchy, use stable direct Scenario URLs, breadcrumbs, sibling links, selection/bookmark cues and Canvas failure guidance, and obtain Canvas/fixed-bundle renderer parity, deterministic output, redaction, containment, selector bounds and production exclusion with the existing core/floor coverage; retain owner-reviewed UI improvements and run a fresh local browser review if navigation or presentation changes. (REG-01)
- **Plans**: 5 reviewed plans / 14 tasks (maximum 5; no proof-only phase). Implementation is underway; Plan 10-01's reload and performance gate passed.
- [x] 10-01-PLAN.md
- [x] 10-02-PLAN.md
- [x] 10-03-PLAN.md
- [x] 10-04-PLAN.md
- [ ] 10-05-PLAN.md

**UI hint**: yes

**Scope boundary:** This phase is limited to the selected legacy Phase 3 / `story-model:1` slot. It does not include full citation existence or canon enforcement, the render seam/rules engine/generated tests, Controls, generalized bundle selection, broad bundle generalization, multi-Book rollout, adopter dogfood, new Fablebook runtime dependencies, guard work, release, or deployment. The only dependency exception is the owner-approved `lazy_html` `:test` dependency in the operator host with host-scoped core/floor locks; both root locks and their evidence identities remain unchanged (ADR 0028). Preserve the open guard aggregate, blocked Walking Skeleton, unauthorized guard implementation, denied/unconsumed R9, Pending SEC-01 and SEC-04, and the known local `act` stop.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 10. Story Model and Catalog | 4/5 | Final local core/floor, host, and production checks pass; push reviewed candidate and pass exact-head PR CI plus upstream canary | 2026-12-02 |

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

## Current Selection

**v0.9 Story Model and Catalog** is selected for global Phase 10 (story-model:1), with approved requirements and roadmap. Its delivered typed prerequisite, first-inspectable-book:8, is satisfied. Five plans covering 14 tasks passed independent review. Full local core/floor verification, host suites, and production-boundary checks pass on the final implementation source; the new exact diagnostic snapshot tests also pass. The focused test review is clean, and the prior clean 32-file review is preserved separately. Goal-backward verification reports 55/61 truths verified with no implementation gaps and status `human_needed`. Exact-head PR CI and workflow dispatch passed on `d7651e5`; the final handoff commit will receive its own exact-head runs. The required fresh browser review after final heading/typography edits remains open; computer-use browser access is unavailable. The test-only LazyHTML dependency remains isolated to the operator host; root locks and Phase 8/9 receipts remain unchanged. Historical reload probes remain preserved. Later slots remain directional in the rolling product roadmap.
