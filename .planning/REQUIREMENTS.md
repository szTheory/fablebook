# Requirements: Fablebook v0.18 Chrome Asset Delivery

**Defined:** 2026-12-19
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

Milestone selection: [INT-20261219-04](intent/sources/2026-12-19-04-select-v018-chrome-asset-delivery.md). Course correction that fixes v0.19 as the Logistify Showcase and Design Canon: [INT-20261219-05](intent/sources/2026-12-19-05-return-to-the-core-showcase-after-v018.md). Evidence: [recommendation](research/2026-12-19-chrome-asset-delivery-recommendation.md).

## v1 Requirements

### Shipped assets

- [x] **ASSET-01**: `mix hex.build` includes exactly `priv/static/fablebook.css` and `priv/static/fablebook.js`, and every other `priv/` path is still rejected. (ADR 0005, ADR 0021)
- [x] **ASSET-02**: The shipped stylesheet defines the UI catalog's chrome classes (sidebar, navigation, scenario list, canvas frame) and contains no host-specific font, theme or body rules. (ADR 0013)
- [x] **ASSET-03**: The shipped hook bundle defines `FablebookCanvas`, `FablebookCopyScenario` and `FablebookJourneySteps`, including the Phase 24 navigation interception, as the single source of truth. (ADR 0020 Phase 24 amendment, ADR 0018)

### Delivery

- [x] **ASSET-04**: The workbench serves the shipped stylesheet and hook bundle from digest-addressed URLs with immutable caching, and every inline tag carries the configured CSP nonce. (ADR 0005, ADR 0003)
- [x] **ASSET-05**: `csp_nonce_assign_key` is a validated router option (default `:csp_nonce`) adopted by the workbench render; an unknown option fails with a typed error. (ADR 0005)
- [x] **ASSET-06**: A CI drift check fails when a committed asset differs from its source and passes on an unchanged tree. (ADR 0005, ADR 0013)

### Consumption and proof

- [x] **ASSET-07**: `hosts/vanilla` and `hosts/operator` consume the shipped assets with no hand-written copy, and a drift test fails if a divergent copy reappears. (ADR 0018, ADR 0020)
- [x] **ASSET-08**: In the existing `e2e` lane, a fresh host renders a styled UI catalog from the shipped stylesheet, all three hooks mount, and no console or page errors occur; the receipt is a hosted exact-head CI run. (ADR 0010, ADR 0011)

### Decisions and docs

- [x] **ASSET-09**: ADR 0005, ADR 0003 and ADR 0019 record the delivery decision (asset shape, placement-CSS channel, hook registration path), and `README.md` and `usage-rules.md` match the shipped path and the real router options. (ADR 0005, ADR 0003, ADR 0019)

## Out of Scope

| Feature | Reason |
|---|---|
| Placement and Containers (CORE-10) | Follows v0.19 per INT-20261219-05; the delivery channel is its prerequisite |
| Static render and the `phx-*` check (CORE-14) | Same; `render_mode` naming collision must be resolved first |
| The Igniter installer (INST-01) | Provisional on Q17 and sequenced after the Doctor and operator-host slots |
| Workbench UX features (inspector, toolbar, palette, grid) | v0.19 owns the showcase; UX follows its content |
| Visual baselines and screenshot diffs | Owner-accepted only, not needed for this milestone's claims |
| Firefox and WebKit | Chromium only in the current `e2e` lane |
| Release, tag, Hex publish or deployment | Not authorized |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| ASSET-01 | Phase 25 | Complete |
| ASSET-02 | Phase 25 | Complete |
| ASSET-03 | Phase 25 | Complete |
| ASSET-04 | Phase 25 | Complete |
| ASSET-05 | Phase 25 | Complete |
| ASSET-06 | Phase 25 | Complete |
| ASSET-07 | Phase 26 | Complete |
| ASSET-08 | Phase 26 | Complete |
| ASSET-09 | Phase 26 | Complete |

**Coverage:**
- v1 requirements: 9 total
- Mapped to phases: 9
- Unmapped: 0

Phase numbering continues from v0.17 (Phase 24); v0.18 is Phases 25 and 26.

---
*Requirements defined: 2026-12-19*
*Last updated: 2026-12-19 after roadmap creation*
