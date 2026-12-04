# Requirements: Fablebook

**Milestone:** v0.10 Render Seam, Rules and Generated Tests — global Phase 11 (`story-model:11`)
**Defined:** 2026-12-03
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

Scope follows the owner's approval in [INT-20261203-04](intent/sources/2026-12-03-04-approve-render-seam-successor.md) and the detailed [render seam successor recommendation](research/2026-12-03-render-seam-successor.md). The delivered v0.9 Phase 10 prerequisite is bound by `story-model@v0.9:10` in the [phase map](migrations/2026-11-11-milestone-reset/PHASE-MAP.json) and validated by [PR #116](https://github.com/szTheory/fablebook/pull/116). Follow [ADR 0022](../docs/adr/0022-static-export-v1x.md) for rendering, [ADR 0014](../docs/adr/0014-testing-strategy.md) for tests, [ADR 0009](../docs/adr/0009-manifest-no-mcp-no-plugin-api.md) for Manifest shapes, [ADR 0024](../docs/adr/0024-strict-by-default-with-waivers.md) for rule behavior, and [ADR 0021](../docs/adr/0021-delivery-rules.md) for phase limits and delivery.

## v0.10 Requirements

### Shared detached rendering

- [x] **RENDER-01**: The same Scenario identity and presentational rendering logic can be used by the host Canvas, generated tests and existing fixed Bundle. Detached rendering supports both arity-0 attrs/slots data and arity-1 HEEx Scenarios outside LiveView, retains the host Canvas layout, and carries render-mode metadata. Socket-dependent or otherwise unsupported detached subjects return the existing typed error and remain an explicit evidence gap. Request-only nonce, CSRF, generated-ID and timestamp changes leave comparable content digests stable; meaningful authored content or attr changes alter the digest without erasing authored IDs, references, dates or values. (ADR 0003, ADR 0010, ADR 0022; INT-20261203-04)

### Generated tests and mounted fixture

- [x] **TEST-01**: The resolved compiled Book produces one discoverable ExUnit test per authored Scenario without per-Scenario test code. Generated tests identify the Scenario they exercise and fail at the earliest checked boundary for an absent situation, an invalid declared input/slot, or a broken citation. A test-only citation source exercises actual citation resolution. (ADR 0014; INT-20261203-04)
- [x] **TEST-02**: A separate `mount_scenario/2` helper mounts the selected Scenario with Phoenix LiveView's isolated mounting path. A small independently authored Phoenix function component and endpoint fixture use both supported Scenario forms, proving the helper and detached renderer outside the Dispatcher implementation. (ADR 0014, ADR 0022; INT-20261203-04)

### Strict rules and scoped Waivers

- [x] **RULE-01**: A stable-ID rule registry evaluates the required situation, declared component inputs, citation resolution when authoritative fixture records exist, and visible placeholder copy. Errors are strict by default; Draft converts eligible rule errors to warnings; a Waiver names the rule, applies only to its declared Story or Scenario scope, carries a written reason, and is visible and counted. No global bypass exists, and crashes, unsupported rendering or missing evidence cannot produce a pass. A valid independent fixture has zero Waivers. (ADR 0024; INT-20261203-04)

### Deterministic local Manifest and continuity

- [x] **MANIFEST-01**: The compiled Catalog projects to the existing ADR 0009 `index.json` and `components.json` Manifest shapes with stable identity, render mode or evidence type, and relative source provenance. Repeated and permuted inputs produce byte-identical files; stale committed output fails drift checking. Output is local to development/test and does not add general Manifest routes or an API. (ADR 0009, ADR 0004; INT-20261203-04)
- [x] **REG-01**: The delivered Dispatcher Screen remains on its own URL with both authored Scenarios selectable in the real host Canvas. Its five-step recovery Journey keeps its two rendered states and three unauthored steps explicit. The fixed “A failed shipment” Bundle matches the Manifest and generated test by Scenario ID and source provenance, comparing content only after the existing Bundle sanitization; browser-only Bundle evidence remains `not-run`. A focused browser check verifies the inner Canvas, while production route and Story exclusion and both required CI lanes stay green. (ADR 0003, ADR 0010, ADR 0027; INT-20261203-04)

## Future Requirements

- General ADR 0024 rule inventory, canon-wide citation enforcement, Waiver budgets and expiry, and wider coverage reporting.
- General Journey authoring, interaction checks, visual baselines, and adopter dogfood or migration.
- Full Manifest routes, agent entry points, general Bundle selection and additional Books.
- Complete static-controller behavior, LiveComponent/LiveView detached rendering, broad Canvas fidelity and fixture matrices.

## Out of Scope

- Changing the locked renderer API result shape, interpreting request data as authored content, suppressing authored IDs/references/dates, or converting unsupported subjects and missing evidence into success.
- A global Waiver switch, broad Waiver budget/expiry policy, general parser policy, or a mounted dispatcher application.
- New dependencies or dependency-pin changes; production Canon, production Manifest/Bundle routes, public publishing, package release, tag publication, deployment, or external writes.
- Changes to the guard aggregate, candidate selection, Walking Skeleton, R9, SEC-01, SEC-04, the local `act` stop, or any other preserved safety gate.

## Traceability

Phase 11 owns all six selected requirements. The [roadmap](ROADMAP.md#phase-11-render-seam-rules-and-generated-tests) maps each requirement to observable delivery criteria.

| Requirement | Phase | Status |
|-------------|-------|--------|
| RENDER-01 | Phase 11 | Complete |
| TEST-01 | Phase 11 | Complete |
| TEST-02 | Phase 11 | Complete |
| RULE-01 | Phase 11 | Complete |
| MANIFEST-01 | Phase 11 | Complete |
| REG-01 | Phase 11 | Complete |
