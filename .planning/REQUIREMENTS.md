# Requirements: Fablebook v0.19 Logistify Showcase and Design Canon

**Defined:** 2026-12-20
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

Milestone selection: [INT-20261219-05](intent/sources/2026-12-19-05-return-to-the-core-showcase-after-v018.md). Evidence: the four milestone-start lenses (product, implementation, verification, adversarial) recorded in this session; source custody in [logistify-brand-intake.md](references/logistify-brand-intake.md) and `brand_sources.lock.json` (logistify-brand v1.0, commit `6189eb2`).

## v1 Requirements

### Canon core

- [ ] **CANONCORE-01**: A `design/` canon entry of each required kind (term, persona, job, twin) loads from one Markdown file with strict-subset frontmatter; a malformed file fails with its file, line and a fix; the parser is property-tested and uses no YAML dependency. (CANON-01, CANON-02, ADR 0012, ADR 0018, INT-20261028-05)
- [ ] **CANONCORE-02**: DTCG 2025.10 tokens load from `design/tokens/*.tokens.json` plus a resolver; color `$value` objects (`colorSpace`, `components`, optional `alpha` and `hex`) are accepted; `$extensions` survive a read round trip; the pinned source is never written. (CANON-03, ADR 0012)
- [ ] **CANONCORE-03**: A Book declares one product canon that layers over a brand canon; the Logistify Book declares both, and an override of a brand rule without a Waiver fails. (CANON-09, ADR 0012, ADR 0024)
- [ ] **CANONCORE-04**: A Scenario citing a persona or job that does not exist in the canon fails the catalog build with a typed error; an Area or Screen Scenario with no persona/job citation warns until the canon has its first persona and errors after that, waivable per scenario only. (CORE-03, CANON-08, ADR 0024)
- [ ] **CANONCORE-05**: The catalog reports orphan personas, uncovered jobs and broken citations, and exposes the resolved canon to the UI catalog for Foundations. (CANON-08, CORE-08, ADR 0012)

### Logistify canon and Foundations

- [ ] **LOGCANON-01**: The Logistify brand canon is checked in from the pinned v1.0 source with provenance (commit and relative source pointers): terms, voice, tone, microcopy rules, personas, jobs, the Logistify Twin and DTCG tokens; the name-not-cleared notice is preserved and no full sourcebook, logo or photo is copied. (CANON-02, ADR 0012, INT-20261120-08, INT-20261110-08)
- [ ] **LOGCANON-02**: The Logistify product canon declares the Operator console and Driver app surfaces and their jobs, inherits the brand canon, and keeps the shipper portal out of scope. (CANON-09, ADR 0012, INT-20261219-05)
- [ ] **LOGCANON-03**: Foundations renders the canon in the UI catalog: token swatches, type scale, glossary table, and persona and job cards linking to the Scenarios that cite them. (CANON-04, ADR 0013)
- [ ] **LOGCANON-04**: The rendered Logistify UI uses the canon's token values; a conformance check fails when a used color, type or spacing value is not declared in the canon. (CANON-03, ADR 0012)
- [ ] **LOGCANON-05**: Cheap canon checks run in the existing lanes: glossary and retired-wording checks over rendered text and accessible names, and the source's declared contrast pairs. (CANON-07 partial, ADR 0012, ADR 0030)

### Operator console

- [ ] **SHOWCASE-01**: The operator dispatch board renders in the UI catalog as a real host-owned presentational component with the source's happy state, not the library's generic facts list. (CORE-03, CORE-07, ADR 0002, ADR 0003)
- [ ] **SHOWCASE-02**: The operator board covers empty, error, loading, long, many, boundary, failed shipment, bulk selected and bulk done as distinct Scenarios with visibly distinct data. (CORE-08, ADR 0024, INT-20261219-05)
- [ ] **SHOWCASE-03**: Every operator Screen Scenario cites the dispatcher persona and job from the canon, and its coverage is a Scenario or a reasoned Waiver for each applicable state class. (CORE-03, CORE-08, CANON-08, ADR 0024, INT-20261219-05)
- [ ] **SHOWCASE-04**: The driver stop screen renders in the UI catalog as a real host-owned presentational component with the source's next-stop happy state, constrained to the driver app's phone width by host CSS. (CORE-03, CORE-07, ADR 0002, ADR 0003)
- [ ] **SHOWCASE-05**: The driver stop screen covers empty, loading, offline, long, many, boundary, no-bulk, hand-over, failed stop and completed as distinct Scenarios with visibly distinct data. (CORE-08, ADR 0024)
- [ ] **SHOWCASE-06**: Every driver Screen Scenario cites the driver persona and job from the canon, and its coverage is a Scenario or a reasoned Waiver for each applicable state class. (CORE-03, CORE-08, CANON-08, ADR 0024, INT-20261219-05)

### Recovery Journey

- [ ] **RECOVERY-01**: The recovery Journey is declared in the canon and resolves five ordered steps across the driver and operator Stories: Report a problem, Nobody was there, Reassign, Reassign (bulk), and the reassignment result. (JOURNEY-01, ADR 0012, INT-20261202-04)
- [ ] **RECOVERY-02**: The Journey renders all five steps with real Scenarios, zero gaps, and each step's action label present on that screen. (JOURNEY-01, JOURNEY-02 partial, ADR 0024)
- [ ] **RECOVERY-03**: The UI catalog shows the Journey with each step linked to its Scenario, replacing the host-session `journey_previews` map. (JOURNEY-01, ADR 0013)

### Evidence and review

- [ ] **EVID-01**: In the existing `e2e` lane, a real browser proves the showcase: the catalog, one operator screen, one driver screen and the Journey render with computed geometry and zero console or page errors; the receipt is a hosted exact-head CI run. (ADR 0010, ADR 0011)
- [ ] **EVID-02**: The owner reviews the showcase at the exact head and records a verdict; any new visual baseline is owner-accepted and never automatic. (ADR 0010, ADR 0011, INT-20261219-05)

## v2 Requirements

Deferred to a later milestone. Tracked but not in the current roadmap.

### Design canon

- CANON-05: abracabrand interop — BRAND.md and direction notes as Voice, Imagery and Applications pages; logos filtered by `rights/assets.json`; bundles pin the brand by `inventory.json` hash.
- CANON-06: `DESIGN.md`, `.impeccable/design.json` and `mix fablebook.tokens` generated from tokens and rendered primitives.
- CANON-07 (full): deterministic voice rules, token conformance and drift, and the full WCAG 2.2 contrast matrix.
- CANON-10: named Themes and white-label Guardrails.
- CANON-11: Directions as candidate looks.
- CANON-12: a brand canon sourced from a dependency, not only a path.

### Showcase and review

- Shipper portal and print cases: the remaining Logistify surfaces.
- Multi-Book topology: the v1 three-Book split and the deferred `live_session_name` router option.
- JOURNEY-02 (full): dead-end, copy-drift and identical-Shell checks across every Journey.
- JOURNEY-03: a `--focus journey` bundle.
- WB-14: the full To review queue.
- CTAIN-05 / CORE-10: Placement and Containers.
- CORE-14: static render and the `phx-*` check.
- Visual baselines, sweep and axe: owner-accepted screenshots, the 320–1440 × light/dark sweep, and `wcag22aa`.

## Out of Scope

| Feature | Reason |
|---|---|
| Chatly, Clinicly, Finanza, Shopadelic, Classwell | Other twins; v0.19 is the Logistify showcase |
| Fablebook's own v2.1 sourcebook (DOCS-04) | Separate milestone; would add a second brand identity |
| Real Gettext switching (de/fr) | The pinned strings are layout samples, not translations |
| Logistify logo, photographs or other assets | Name clearance and reuse rights are open (INT-20261120-08) |
| Full workbench UX (inspector, toolbar, palette, Compare, mobile layout) | v0.19 owns canon and showcase content |
| Bundle with canon (`context/`, goldens, `llms.txt`) | Follows the canon; LLM-01/06/07 stay later |
| Installer, doctor, migrator, image export, Docker demo | Sequenced after the showcase and its prerequisites |
| Any new runtime dependency or Node for adopters | ADR 0018; the parser and token reader are own code |
| Release, tag, Hex publish or deployment | Not authorized |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| CANONCORE-01 | Phase 27 | Pending |
| CANONCORE-02 | Phase 27 | Pending |
| CANONCORE-03 | Phase 27 | Pending |
| CANONCORE-04 | Phase 28 | Pending |
| CANONCORE-05 | Phase 28 | Pending |
| LOGCANON-01 | Phase 27 | Pending |
| LOGCANON-02 | Phase 28 | Pending |
| LOGCANON-03 | Phase 28 | Pending |
| LOGCANON-04 | Phase 28 | Pending |
| LOGCANON-05 | Phase 28 | Pending |
| SHOWCASE-01 | Phase 27 | Pending |
| SHOWCASE-02 | Phase 28 | Pending |
| SHOWCASE-03 | Phase 28 | Pending |
| SHOWCASE-04 | Phase 29 | Pending |
| SHOWCASE-05 | Phase 29 | Pending |
| SHOWCASE-06 | Phase 29 | Pending |
| RECOVERY-01 | Phase 30 | Pending |
| RECOVERY-02 | Phase 30 | Pending |
| RECOVERY-03 | Phase 30 | Pending |
| EVID-01 | Phase 30 | Pending |
| EVID-02 | Phase 30 | Pending |

**Coverage:**
- v1 requirements: 21 total
- Mapped to phases: 21
- Unmapped: 0

**Phase summary:**
- Phase 27: CANONCORE-01, CANONCORE-02, CANONCORE-03, LOGCANON-01, SHOWCASE-01 (5)
- Phase 28: CANONCORE-04, CANONCORE-05, LOGCANON-02, LOGCANON-03, LOGCANON-04, LOGCANON-05, SHOWCASE-02, SHOWCASE-03 (8)
- Phase 29: SHOWCASE-04, SHOWCASE-05, SHOWCASE-06 (3)
- Phase 30: RECOVERY-01, RECOVERY-02, RECOVERY-03, EVID-01, EVID-02 (5)

Phase numbering continues from v0.18 (Phase 26); v0.19 starts at Phase 27.

---
*Requirements defined: 2026-12-20*
*Last updated: 2026-12-20 after roadmap creation (Phases 27 to 30)*
