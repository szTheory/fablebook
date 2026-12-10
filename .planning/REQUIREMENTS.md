# Requirements: Fablebook

**Milestone:** v0.16 Canvas Containment, continuing the global phase sequence after Phase 21 (`canvas-containment`)
**Defined:** 2026-12-09
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

The Owner selected this bounded scope in [INT-20261209-04](intent/sources/2026-12-09-04-select-v016-canvas-containment.md) after the [milestone-start recommendation](research/2026-12-09-canvas-containment-recommendation.md), adopting the recommended answers to Q8 and Q23. Wording derives from the product requirements CANVAS-01, CANVAS-03, CANVAS-04, CANVAS-07, CORE-10, CORE-14 and SEC-03 in [PRODUCT-REQUIREMENTS](references/PRODUCT-REQUIREMENTS.md); the `CTAIN` prefix is new. Every phase keeps ADR 0021 ordering: a PR that changes `test/contract/**` must not also change `lib/**` or `.github/**` (amended by INT-20261209-06: added contract files may share a PR with `lib/**`; no existing contract file is edited). ADR 0004 holds throughout: no eval, no atoms from input.

## v0.16 Requirements

### Canvas route

- [x] **CTAIN-01**: `fablebook/2` defines the canvas route in a `live_session` with no `root_layout` override and accepts `canvas_pipeline` and `canvas_root_layout` options, so `hosts/vanilla` serves a Scenario at a canvas URL through its own pipeline with no hand-written canvas route. `hosts/operator` keeps passing unchanged, and a ConnTest or `live/2` test on each host proves it. (CANVAS-01, ADR 0003, INT-20261209-04)

### Containment

- [x] **CTAIN-02**: A Scenario that raises, throws, exits, exceeds a 2 s render timeout or a heap cap, or crashes a LiveComponent in `handle_event` shows a typed error panel in its own canvas, while the workbench and other canvases keep running. Adversarial fixtures prove it server-side, each with a failing control; browser-level isolation is recorded `not-run`. (CANVAS-03, ADR 0003, INT-20261209-04)
- [x] **CTAIN-03**: The workbench and canvas talk over a `Phoenix.Token`-signed topic; a forged or expired token is rejected. The event log keeps string names only, truncates payloads to 4 KB, and is scoped to the canvas. A StreamData property shows no atom is created from input. (CANVAS-04, ADR 0004)
- [x] **CTAIN-04**: The canvas absorbs events and navigation it has no handler for (catch-all `handle_event/3`, `handle_info/2`, `handle_params/3`, `layout: false`) and logs "Event recorded" or "Would navigate to /x" instead of crashing or leaving. (CANVAS-07, ADR 0003, ADR 0004)

### Placement and static render

- [ ] **CTAIN-05**: Stories and the Book can wrap Scenarios in Containers with `:centered`, `:padded` or `:fullscreen` Placement, and a `render: :static` story is served by a controller with no LiveSocket; a check flags `phx-*` bindings in static stories. Delivered only if it fits within five plans; otherwise it moves to the next milestone and this requirement is deferred, not weakened. (CORE-10, CORE-14, ADR 0002, ADR 0022) Deferred to the next milestone by Phase 22 plan 1 (22-CONTEXT, roadmap permission): the DSL, catalog metadata, Placement CSS delivery path and static controller do not fit five plans; deferred, not weakened and not delivered in v0.16.

### Claims and evidence

- [ ] **CTAIN-06**: `sandbox` is no longer listed as a security control: SEC-03, the security guide and docs say the real controls are no eval, the signed topic, the dev-only mount, CSP nonces and `frame-ancestors 'self'`. ADR 0003 records the per-tile lazy iframe default with its reversal trigger. (SEC-03, Q8, Q23, INT-20261209-04) Partial (INT-20261209-06): SEC-03, the QUALITY-PERF-SRE checklist and ADR 0003 are fixed in Phase 22; the 'security guide' clause is deferred because no security guide exists, and is recorded not met, never pass.
- [x] **CTAIN-07**: Verification reports only what ran: server-side containment is `pass` with hosted exact-head CI evidence; rendered-iframe fidelity with the real `app.css`, fonts and hooks, and DOM-level isolation, are `not-run`. `ci.yml` stays at or under 250 lines with no new job. (ADR 0010, INT-20261209-04)

## Future Requirements (deferred)

- The All-scenarios grid and the grid spike (CANVAS-02), with Workbench UX.
- Canvas diagnostics, hot reload and Globals (CANVAS-05, CANVAS-06).
- A browser route and e2e lane; the real-host fidelity receipt.

## Out of Scope

| Feature | Reason |
|---|---|
| Browser or e2e CI lane, any `ci.yml` change | `ci.yml` has 3 lines of headroom; needs its own ADR 0017 planning |
| Doctor core and installer | Typed prerequisites and owner re-typing at their own start |
| Render-seam change tracking (Q41) | Published contract; needs its own tests |
| CI partition rebalance (SEED-261209-ci1) | Dormant; not a milestone |
| Release PR #21, issue #89, tags, Hex publish, deployment | Owner gates |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| CTAIN-01 | Phase 22 | Complete |
| CTAIN-02 | Phase 22 | Complete (LiveComponent callback residual accepted, INT-20261209-07) |
| CTAIN-03 | Phase 22 | Complete |
| CTAIN-04 | Phase 22 | Complete |
| CTAIN-05 | Phase 22 | Pending |
| CTAIN-06 | Phase 22 | Pending |
| CTAIN-07 | Phase 22 | Complete |

**Coverage:**
- v0.16 requirements: 7 total
- Mapped to phases: 7
- Unmapped: 0 ✓
- Deferred to the next milestone: CTAIN-05
- Partial, guide clause deferred: CTAIN-06

---
*Requirements defined: 2026-12-09*
*Last updated: 2026-12-09 after milestone start*
