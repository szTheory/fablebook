# Roadmap: Fablebook

## Milestones

- 🚧 **v0.18 Chrome Asset Delivery** — Phases 25 and 26 (in progress). [Requirements](REQUIREMENTS.md) · [recommendation](research/2026-12-19-chrome-asset-delivery-recommendation.md) · [selection intent](intent/sources/2026-12-19-04-select-v018-chrome-asset-delivery.md) · [course correction](intent/sources/2026-12-19-05-return-to-the-core-showcase-after-v018.md)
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

## Current Direction

## v0.18 — Chrome Asset Delivery

**Milestone key:** chrome-asset-delivery

Ship the UI catalog's chrome CSS and the three canvas hooks from the package as committed, digest-addressed, drift-checked assets, and prove on a fresh host that the catalog renders styled with every hook mounted. Requirements: [REQUIREMENTS.md](REQUIREMENTS.md). Evidence: [recommendation](research/2026-12-19-chrome-asset-delivery-recommendation.md).

Delivery order follows ADR 0021: the `tarball_test` contract change lands in its own test-only PR, and the asset and package implementation follows in separate PRs.

## Phases

- [x] **Phase 25: Shipped asset contract and delivery channel** - The package ships the chrome stylesheet and hook bundle, serves them digest-addressed with immutable caching, validates `csp_nonce_assign_key`, and fails CI on drift. (completed 2026-12-20)
- [x] **Phase 26: Host consumption and browser proof** - Both hosts consume the shipped assets with no hand copies, and the e2e lane proves a styled fresh-host catalog with all hooks mounted and no console errors. (completed 2026-12-20)

<details>
<summary>✅ v0.17 Canvas Browser Fidelity (Phases 23 and 24) — SHIPPED 2026-12-19</summary>

- [x] Phase 23: CI headroom and browser runner (4/4 plans) — completed 2026-12-19
- [x] Phase 24: Canvas browser proofs and e2e lane (5/5 plans) — completed 2026-12-19

**Milestone summary:** Recovered `ci.yml` headroom and recorded the browser-runner decision, then proved Canvas fidelity, isolation, navigation interception and the hook in a real browser on hosted CI. The `e2e` lane runs 101–133 s in parallel, off the critical path; v0.16's eight `not-run` rows are settled in the phase ledger.

**Key decisions:** `phoenix_test_playwright == 0.19.0` with a digest-pinned Playwright container; host-only test placement; a runtime-gated nonce CSP through the macro's existing `canvas_pipeline` option; navigation interception as new canvas product behavior.

**Tech debt:** the canvas hook and its navigation interception live only in the vanilla fixture (install/DX follow-up); `FablebookCopyScenario` and `FablebookJourneySteps` remain unregistered on vanilla; the nonce assign key is hardcoded; the `e2e` job re-downloads its tooling each run. See the [audit](milestones/v0.17-MILESTONE-AUDIT.md).

</details>

<details>
<summary>✅ v0.16 Canvas Containment (Phase 22) — SHIPPED 2026-12-09</summary>

- [x] Phase 22: Canvas containment core (5/5 plans) — completed 2026-12-09

CTAIN-05 is deferred to the next milestone (Placement and static render); it is not weakened.
CTAIN-06's security-guide clause is deferred and recorded not met (INT-20261209-06). Eight browser-level rows stayed `not-run`; v0.17 owns their verdicts.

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

## Phase Details

### Phase 25: Shipped asset contract and delivery channel
**Goal**: The package ships the UI catalog's chrome stylesheet and hook bundle as committed assets, serves them from digest-addressed URLs with immutable caching and nonce-bearing inline tags, validates `csp_nonce_assign_key`, and fails CI when a committed asset drifts from its source. The `tarball_test` contract change lands in its own test-only PR and the asset/package implementation in separate PRs (ADR 0021); no new CI job is added and `ci.yml` stays under its cap.
**Depends on**: Phase 24
**Requirements**: ASSET-01, ASSET-02, ASSET-03, ASSET-04, ASSET-05, ASSET-06
**Success Criteria** (what must be TRUE):
  1. `mix hex.build` contains exactly `priv/static/fablebook.css` and `priv/static/fablebook.js` from `priv/`, and the contract still rejects every other `priv/` path, including `priv/static/app.js`.
  2. The shipped stylesheet styles the UI catalog's sidebar, navigation, scenario list and canvas frame, and contains no host-specific `:root`, font-face or body rules.
  3. The shipped hook bundle defines `FablebookCanvas` (with Phase 24's navigation interception), `FablebookCopyScenario` and `FablebookJourneySteps` as the single source of truth.
  4. The workbench links the stylesheet and loads the hook bundle from URLs containing a content digest; the responses carry `cache-control: public, max-age=31536000, immutable`; every Fablebook inline tag carries the configured CSP nonce; and `csp_nonce_assign_key` is a validated router option (default `:csp_nonce`) that the render adopts, with an unknown option failing as a typed error.
  5. The CI drift check fails when either committed asset differs from its source and passes on an unchanged tree.
**Plans**: 5/5 plans complete

Plans:
**Wave 1**
- [x] 25-01: Amend ADR 0005 (asset shape and authored-asset drift clause), ADR 0003 (placement-CSS channel as a digest-addressed link, not inline `<style>`) and ADR 0019 (hook registration path).
- [x] 25-02: In its own test-only PR, update `test/contract/tarball_test.exs` to allow exactly the two shipped asset paths while every other `priv/` path stays denied, and update `test/contract/mount_literal_ast_test.exs` to find the Book through the future session MFA; keep the rejection controls and sequence the allowlist so every PR stays green.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 25-03: Extract the chrome from `hosts/operator/priv/static/assets/app.css` into `assets/css/fablebook.css` and commit `priv/static/fablebook.css`; keep host theme, font and body rules in the host; add the CSS content test and the authored/committed drift test that runs in the existing `mix ci` lane.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 25-04: Author `assets/js/fablebook.js` with the three hooks, commit `priv/static/fablebook.js`, and add both paths to the `mix.exs` package files; embed and serve both assets from digest-addressed URLs with immutable caching and the configured nonce, keeping the authored JS free of inline-style writes so `style_attr_test` passes unchanged.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 25-05: Add `csp_nonce_assign_key` as a validated router option (default `:csp_nonce`, unknown option typed error) and adopt it in the workbench dead render.
**UI hint**: yes

### Phase 26: Host consumption and browser proof
**Goal**: Both host apps consume the shipped stylesheet and hooks with no hand-written copies, and the existing `e2e` lane proves on a fresh host that the UI catalog renders styled with all three hooks mounted and zero console or page errors. ADR 0005, ADR 0003 and ADR 0019 record the delivery decision, and the docs match the shipped path and router options.
**Depends on**: Phase 25
**Requirements**: ASSET-07, ASSET-08, ASSET-09
**Success Criteria** (what must be TRUE):
  1. `hosts/vanilla` and `hosts/operator` load the shipped stylesheet and register all three hooks from the shipped bundle; neither host defines a local hook copy, and a drift test fails if a divergent copy reappears.
  2. In the existing `e2e` lane, the fresh `hosts/vanilla` UI catalog renders with computed chrome styles from the shipped stylesheet.
  3. In that same browser run, all three hooks mount and the browser reports zero console errors and zero page errors.
  4. The proof's receipt is a hosted exact-head CI run in the `e2e` lane; any observation that did not run is recorded `not-run`, never `pass`.
  5. ADR 0005, ADR 0003 and ADR 0019 record the delivery decision, and `README.md` and `usage-rules.md` match the shipped path and the real router options, drift-tested against the host files.
**Plans**: 4/4 plans complete (3 executed, 1 gap closure)

Plans:
**Wave 1**
- [x] 26-01: Vanilla consumes the shipped stylesheet and hooks and a `browser: :chromium` proof in the existing `e2e` lane proves computed chrome styles, all three hooks mounted, and zero console/page errors; capture the hosted exact-head receipt.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 26-02: Operator consumes the shipped assets, drops its chrome and hook copies, adds the two asset routes and session keys, and adds the ASSET-07 divergence drift test.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 26-03: Bring `README.md`, `usage-rules.md`, ADR 0005 and ADR 0020 in line with the shipped asset path and the real router options, with a docs drift test.

**Gap closure** *(after verification)*
- [x] 26-04: Convert the four inherited UI-contract backstops (320px overflow and sidebar scroll, zero/one/many structures and single cue, long-name wrapping, error-state headings and copy) into automated browser and integration evidence.
**UI hint**: yes

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 25. Shipped asset contract and delivery channel | 5/5 | Complete    | 2026-12-20 |
| 26. Host consumption and browser proof | 4/4 | Complete    | 2026-12-20 |

<details>
<summary>✅ v0.17 Canvas Browser Fidelity (Phases 23 and 24) — SHIPPED 2026-12-19</summary>

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 23. CI headroom and browser runner | 4/4 | Complete | 2026-12-19 |
| 24. Canvas browser proofs and e2e lane | 5/5 | Complete | 2026-12-19 |

</details>

<details>
<summary>✅ v0.16 Canvas Containment (Phase 22) — SHIPPED 2026-12-09</summary>

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 22. Canvas containment core | 5/5 | Complete | 2026-12-09 |

</details>

<details>
<summary>✅ v0.15 Test-Suite Efficiency (Phases 18 to 21) — SHIPPED 2026-12-09</summary>

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 18. Deterministic redaction and catalog tests | 5/5 | Complete | 2026-12-06 |
| 19. Receipt memoization and cost profile | 4/4 | Complete | 2026-12-09 |
| 20. Evidence-based test trimming and lint-ready CI shape pin | 4/4 | Complete | 2026-12-09 |
| 21. Fast lint job and measured result | 3/3 | Complete | 2026-12-09 |

</details>

<details>
<summary>✅ v0.14 CI Critical Path (Phases 15 to 17) — SHIPPED 2026-12-06</summary>

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 15. Baseline and tier-sweep memoization | 3/3 | Complete | 2026-12-05 |
| 16. Split TierSweepTest | 5/5 | Complete | 2026-12-05 |
| 17. Partition matrix and measured result | 2/2 | Complete | 2026-12-06 |

</details>

<details>
<summary>✅ v0.13 Fresh-Host Consumer Proof (Phase 14) — SHIPPED 2026-12-05</summary>

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 14. Fresh-Host Consumer Proof | 4/4 | Complete | 2026-12-05 |

</details>
