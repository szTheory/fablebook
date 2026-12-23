# Requirements: Fablebook v0.19 Logistify Showcase and Design Canon

**Defined:** 2026-12-20
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

Milestone selection: [INT-20261219-05](intent/sources/2026-12-19-05-return-to-the-core-showcase-after-v018.md). Evidence: the four milestone-start lenses (product, implementation, verification, adversarial) plus the five upstream sanity-check lenses (canon format, domain model, UI/brand, verification/CI, red team) recorded in this session; source custody in [logistify-brand-intake.md](references/logistify-brand-intake.md) and `brand_sources.lock.json` (logistify-brand v1.0, commit `6189eb2`).

## v1 Requirements

### Canon core

- [x] **CANONCORE-01**: A canon entry of each required kind (term, persona, job, twin, rule, section, journey) loads from one Markdown file with the documented strict frontmatter subset — line-oriented, one-level maps and lists, no implicit dates, no anchors/aliases/block scalars, size and depth caps — and a malformed file fails with its file, line, key, value and a fix. The parser is property-tested, uses no YAML dependency, and passes a bounded hostile-input pass (path traversal, symlink escape, size, depth, invalid UTF-8, duplicate keys). (CANON-01, CANON-02, ADR 0012, ADR 0018, INT-20261028-05)
- [x] **CANONCORE-02**: DTCG tokens load from `design/tokens/*.tokens.json` with a documented compatibility profile plus a scheme/role manifest (or a DTCG resolver when the source provides one); color `$value` objects are accepted; `$extensions` survive a round trip (proved with synthetic fixtures); the pinned source is never written; the declared contrast pairs are recomputed from `brand.json` and must meet their stated minimums. (CANON-03, ADR 0012)
- [x] **CANONCORE-03**: A Book declares one product canon that layers over a brand canon through a `canon:` option; the Logistify canon is host-owned under `hosts/operator/design/`; the resolved canon is exposed as a `canon` key on the Catalog; an override of a brand rule or token without a Waiver fails; provenance (commit and relative pointers) is checked without reading `.cache/` at runtime. (CANON-09, ADR 0012, ADR 0024)
- [x] **CANONCORE-04**: For a Book that declares a canon, a Scenario citing a persona or job absent from the canon fails the catalog build with `:broken_citation`; an Area or Screen Scenario with no persona/job citation warns until that Book's canon has its first persona and errors after that, waivable per scenario only; Books without a canon report the check `not-run`. (CORE-03, CANON-08, ADR 0024)
- [x] **CANONCORE-05**: The catalog reports orphan personas, uncovered jobs, broken citations and per-section state-class coverage; `bin/verify_canon` validates every canon entry and token file, the provenance commit and the name-not-cleared notice in the `lint` job and `bin/pre_push`. (CANON-08, CORE-08, ADR 0012, ADR 0017)
- [x] **CANONCORE-06**: ADR 0020 records the bounded v0.19 topology — one Logistify Book with Operator console and Driver app Sections, one product canon — and the later three-Book split, including the cross-Book Journey limitation; ADR 0012 records separate journey files and the token compatibility profile. (ADR 0020, ADR 0012, INT-20261219-05)

### Logistify canon and Foundations

- [x] **LOGCANON-01**: The Logistify brand canon is checked in from the pinned v1.0 source with provenance: terms, voice, tone, microcopy rules, binding rules, the Logistify Twin and tokens; imported recommendations are `assumed` and agent-authored mappings `proposal`, never blanket `confirmed`; the two OFL font subsets and their license texts are copied into the host with provenance; no logo, photo, sound or other asset is copied; the name-not-cleared notice is preserved. (CANON-02, ADR 0012, INT-20261120-08, INT-20261110-08)
- [x] **LOGCANON-02**: The Logistify product canon declares the Operator console and Driver app Sections and their jobs and personas, inherits the brand canon, keeps the shipper persona/job and portal out of scope, and `Fablebook.Story` accepts a `section:` option that groups Stories inside each tier. (CANON-09, ADR 0012, ADR 0023, INT-20261219-05)
- [x] **LOGCANON-03**: Foundations renders the canon in the UI catalog: token swatches (SVG or generated classes, never inline styles), type scale, glossary table, persona and job cards linking to the Scenarios that cite them, the eight declared contrast pairs, the source commit and a "known source differences" list; prose is a safe subset or escaped paragraphs. (CANON-04, ADR 0013)
- [x] **LOGCANON-04**: The rendered Logistify UI uses role-backed CSS custom properties copied from the canon; a conformance check fails when a used color, type or spacing value is not declared in the canon, and a source lint rejects raw hex/rgb/hsl/px/rem in the Logistify screen modules. (CANON-03, ADR 0012)
- [x] **LOGCANON-05**: Cheap canon checks run in the existing lanes: glossary and retired-wording checks over rendered text and accessible names, the source's declared contrast pairs, and a `thisNotThat` copy check; `bin/verify_canon` runs in `lint` and `bin/pre_push`. (CANON-07 partial, ADR 0012, ADR 0030)

### Operator console

- [x] **SHOWCASE-01**: The operator dispatch board renders in the UI catalog as a real host-owned presentational Screen with the source's happy state and copy, mapped to its source `caseId`: 32 px rows, 13 px dense text, a 12-column grid with a compact rail, status words in text and mono ids; it renders without page overflow at the Canvas width. (CORE-03, CORE-07, ADR 0002, ADR 0003)
- [x] **SHOWCASE-02**: The operator board covers one, empty, loading, error, long, many, boundary, failed shipment, bulk selected and bulk done as distinct Scenarios with the source's declared copy and visibly distinct data; each Scenario authors its source-declared scheme (ten console cases: one light, nine dark) through host CSS classes. (CORE-08, ADR 0024, INT-20261219-05)
- [x] **SHOWCASE-03**: Every operator Screen Scenario cites the dispatcher persona and job from the canon; coverage is a Scenario or a reasoned Waiver for each applicable state class; and no two operator Scenarios render identically (a pairwise render-hash check). (CORE-03, CORE-08, CANON-08, ADR 0024)

### Driver app

- [x] **SHOWCASE-04**: The driver surface renders as real host-owned presentational components — the stop screen, the hand-over screen and the failed-reason screen — with the source's next-stop happy state and copy, 56 px targets, 17 px text, 24 px address and 20 px instruction, constrained to the driver app's 440 px phone width by container queries and host CSS. (CORE-03, CORE-07, ADR 0002, ADR 0003)
- [x] **SHOWCASE-05**: The driver components cover next stop, completed, empty, loading, offline, long, many, boundary, hand-over and failed stop as distinct Scenarios with the source's declared copy and visibly distinct data; the source's no-bulk rule is a reasoned Waiver, not a duplicate screen. (CORE-08, ADR 0024)
- [x] **SHOWCASE-06**: Every driver Scenario cites the driver persona and job from the canon; coverage is a Scenario or a reasoned Waiver for each applicable state class; and no two driver Scenarios render identically (a pairwise render-hash check). (CORE-03, CORE-08, CANON-08, ADR 0024)

### Recovery Journey

- [x] **RECOVERY-01**: The recovery Journey is a canon `journey` entry linked to `job-dispatcher`, records its initiating driver persona as provenance, and resolves five story-qualified steps: driver next stop → failed stop → operator failed shipment → operator bulk selected → operator bulk reassigned; the catalog build fails when a referenced Scenario is missing. (JOURNEY-01, ADR 0012, INT-20261202-04)
- [x] **RECOVERY-02**: The Journey renders all five steps with real Scenarios, zero gaps, and each step with a declared action has an interactive element with that accessible name; the terminal read step has no action and is honestly terminal. (JOURNEY-01, JOURNEY-02 partial, ADR 0024)
- [x] **RECOVERY-03**: The UI catalog shows the Journey as a first-class entry with its own id and route, each step linked to its Scenario; the sidebar separates Screens from Journeys; the host-session `journey_previews` map is removed; a contract-test rename lands in its own PR under ADR 0021. (JOURNEY-01, ADR 0013, ADR 0021)

### Evidence and review

- [x] **EVID-01**: The existing `e2e` lane runs an operator-host leg (host-only, test-only Playwright, reusing the vanilla assets directory) and proves the catalog, the operator board, the driver components and the Journey in a real browser: computed geometry (row height, target size, text size, widths), `document.fonts.ready`, and zero console or page errors; the receipt is a hosted exact-head CI run. (ADR 0010, ADR 0011)
- [ ] **EVID-02**: The owner reviews the showcase at the exact head through named routes and viewports with screenshots as review artifacts, after the pre-presentation adversarial pass; the review records a "canon caught issues" report and confirms the `assumed`/`proposal` canon entries; no visual baseline is auto-accepted and anything unrun is `not-run`. (ADR 0010, ADR 0011, INT-20261219-05)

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
- Multi-Book topology: the v1 three-Book split, the ADR 0020 migration, and the deferred `live_session_name` router option.
- JOURNEY-02 (full): dead-end, copy-drift and identical-Shell checks across every Journey.
- JOURNEY-03: a `--focus journey` bundle.
- WB-14: the full To review queue.
- CTAIN-05 / CORE-10: Placement and Containers.
- CORE-14: static render and the `phx-*` check.
- Visual baselines, sweep and axe: owner-accepted screenshots, the 320–1440 × light/dark sweep, and `wcag22aa`.
- A strict DTCG 2025.10 resolver and full conformance.

## Out of Scope

| Feature | Reason |
|---|---|
| Chatly, Clinicly, Finanza, Shopadelic, Classwell | Other twins; v0.19 is the Logistify showcase |
| Fablebook's own v2.1 sourcebook (DOCS-04) | Separate milestone; would add a second brand identity |
| Real Gettext switching (de/fr) | The pinned strings are layout samples, not translations |
| Logistify logo, photographs, sound or other non-font assets | Name clearance and reuse rights are open (INT-20261120-08); the two OFL fonts are the exception |
| A repo-root `design/` for Logistify | The canon is host-owned under `hosts/operator/design/`; root `design/` is denied by the tarball test |
| A strict DTCG resolver or full conformance | The pinned source has no resolver and 22 strict violations; the compatibility profile is the honest scope |
| Full workbench UX (inspector, toolbar, palette, Compare, mobile layout) | v0.19 owns canon and showcase content |
| Bundle with canon (`context/`, goldens, `llms.txt`) | Follows the canon; LLM-01/06/07 stay later |
| Installer, doctor, migrator, image export, Docker demo | Sequenced after the showcase and its prerequisites |
| Any new runtime dependency or Node for adopters | ADR 0018; the parser and token reader are own code |
| Release, tag, Hex publish or deployment | Not authorized |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| CANONCORE-01 | Phase 27 | Complete |
| CANONCORE-02 | Phase 27 | Complete |
| CANONCORE-03 | Phase 27 | Complete |
| CANONCORE-06 | Phase 27 | Complete |
| LOGCANON-01 | Phase 27 | Complete |
| SHOWCASE-01 | Phase 27 | Complete |
| CANONCORE-04 | Phase 28 | Complete |
| CANONCORE-05 | Phase 28 | Complete |
| LOGCANON-02 | Phase 28 | Complete |
| SHOWCASE-02 | Phase 28 | Complete |
| SHOWCASE-03 | Phase 28 | Complete |
| LOGCANON-03 | Phase 29 | Complete |
| LOGCANON-04 | Phase 29 | Complete |
| LOGCANON-05 | Phase 29 | Complete |
| SHOWCASE-04 | Phase 30 | Complete |
| SHOWCASE-05 | Phase 30 | Complete |
| SHOWCASE-06 | Phase 30 | Complete |
| RECOVERY-01 | Phase 31 | Complete |
| RECOVERY-02 | Phase 31 | Complete |
| RECOVERY-03 | Phase 31 | Complete |
| EVID-01 | Phase 31 | Complete |
| EVID-02 | Phase 31 | Pending |

**Coverage:**
- v1 requirements: 22 total
- Mapped to phases: 22
- Unmapped: 0

**Phase summary:**
- Phase 27: CANONCORE-01, CANONCORE-02, CANONCORE-03, CANONCORE-06, LOGCANON-01, SHOWCASE-01 (6)
- Phase 28: CANONCORE-04, CANONCORE-05, LOGCANON-02, SHOWCASE-02, SHOWCASE-03 (5)
- Phase 29: LOGCANON-03, LOGCANON-04, LOGCANON-05 (3)
- Phase 30: SHOWCASE-04, SHOWCASE-05, SHOWCASE-06 (3)
- Phase 31: RECOVERY-01, RECOVERY-02, RECOVERY-03, EVID-01, EVID-02 (5)

Phase numbering continues from v0.18 (Phase 26); v0.19 is Phases 27 to 31.

---
*Requirements defined: 2026-12-20*
*Last updated: 2026-12-20 after the upstream sanity-check corrections (Phases 27 to 31)*
