# Requirements: Fablebook

**Milestone:** v0.17 Canvas Browser Fidelity, continuing the global phase sequence after Phase 22 (`canvas-browser-fidelity`)
**Defined:** 2026-12-10
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

The Owner selected this bounded scope in [INT-20261210-01](intent/sources/2026-12-10-01-select-v017-canvas-browser-fidelity.md) after the [milestone-start recommendation](research/2026-12-10-canvas-browser-fidelity-recommendation.md). It turns the eight `not-run` rows of the [v0.16 audit](milestones/v0.16-MILESTONE-AUDIT.md) into `pass`, `fail` or an explicit `not-run`. Wording derives from ADR 0003, ADR 0010, ADR 0011, ADR 0017, ADR 0018 and ADR 0021.

## v0.17 Requirements

### CI headroom and runner

- [x] **FIDEL-01**: A refactor-only PR moves existing `ci.yml` steps into the setup composite or `bin/` scripts so at least 30 lines of headroom exist under the 250-line cap, with no job, gate, pin, `timeout-minutes` or required check removed, and no contract test edited in the same PR (ADR 0017, ADR 0021).
- [x] **FIDEL-02**: A recorded decision (ADR 0011 amendment or new ADR, answering Q1 and Q9) names the browser runner, its exact pin, a guard that fails when a baseline is missing, and the fallback (a generated `@playwright/test` spec) if the spike's criteria fail. Media emulation, viewport sweeps and visual baselines are explicitly out. (ADR 0011, ADR 0018)

### Browser proofs on `hosts/vanilla`

- [x] **FIDEL-03**: A browser opens a Scenario's canvas iframe on `hosts/vanilla` and asserts the host's real `app.css` and fonts apply and the page raises no `securitypolicyviolation` under the nonce CSP. (CTAIN-07 follow-up, ADR 0003)
- [x] **FIDEL-04**: A browser asserts a failing Scenario's typed panel and a mutating Scenario's styles and DOM stay inside their own canvas document while the workbench and a sibling canvas keep responding. (CTAIN-02, ADR 0003)
- [x] **FIDEL-05**: A browser clicks a link and submits a form inside the canvas and asserts the iframe does not leave its URL and the event log records "Would navigate to /x". (CTAIN-04, ADR 0003)
- [x] **FIDEL-06**: A browser asserts the `FablebookCanvas` hook mounts on `hosts/vanilla` and a canvas event reaches the signed-topic event log. (CTAIN-03, ADR 0003)

### CI lane and evidence

- [x] **FIDEL-07**: One `e2e` job runs FIDEL-03 to FIDEL-06 on hosted CI in a pinned container and is in `ci-gate`'s `needs`; `ci.yml` stays at or under 250 lines with exactly 3 workflows, SHA-pinned actions and a `timeout-minutes`; the exact-head run's critical path is measured and recorded. (ADR 0017, ADR 0021)
- [x] **FIDEL-08**: A verification ledger lists each of v0.16's eight `not-run` rows as `pass` with a hosted CI run link, `fail`, or `not-run` with the reason; nothing is reported as `pass` that did not run. (ADR 0010)

## Future Requirements (deferred)

- Placement, Containers and `render: :static` (CTAIN-05), the next directional milestone.
- The All-scenarios grid and Workbench UX (CANVAS-02, WB-*); the security guide clause of CTAIN-06.
- Media emulation (reduced motion, forced colors, contrast), viewport sweeps, visual baselines, Firefox and WebKit.
- Real-host Doctor core, canvas diagnostics, hot reload, installer, adopter dogfood.

## Out of Scope

| Feature | Reason |
|---|---|
| Visual baselines and screenshot comparison | Never auto-accepted; owner review needed; byte-identical pixels across Apple Silicon and Linux unproven |
| Media emulation, viewport sweeps, Firefox/WebKit | Not needed for containment; PlaywrightEx lacks the APIs (STACK F6) |
| Panel styling and visible event log UI | Need a UI-SPEC and owner review, not a lane |
| Raising the 250-line `ci.yml` cap | Only an owner-signed DECISION citing an INT may lower a gate |
| Release PR #21, issue #89, tags, Hex publish, deployment | Owner gates; #89 needs re-measuring |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| FIDEL-01 | Phase 23 | Complete |
| FIDEL-02 | Phase 23 | Complete |
| FIDEL-03 | Phase 24 | Complete |
| FIDEL-04 | Phase 24 | Complete |
| FIDEL-05 | Phase 24 | Complete |
| FIDEL-06 | Phase 24 | Complete |
| FIDEL-07 | Phase 24 | Complete |
| FIDEL-08 | Phase 24 | Complete |

**Coverage:**
- v0.17 requirements: 8 total
- Mapped to phases: 8
- Unmapped: 0

---
*Requirements defined: 2026-12-10*
*Last updated: 2026-12-10 after roadmap creation*
