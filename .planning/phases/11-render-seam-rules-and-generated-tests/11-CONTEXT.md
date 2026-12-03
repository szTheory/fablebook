# Phase 11: Render Seam, Rules and Generated Tests — Context

**Gathered:** 2026-12-03
**Status:** Ready for planning
**Source:** PRD Express Path (`.planning/REQUIREMENTS.md`)

<domain>
## Phase Boundary

Make one compiled Scenario usable by the real host Canvas, generated ExUnit coverage, a bounded strict rule registry, and deterministic local Manifest files. Keep the delivered Dispatcher and fixed Bundle behavior as regression evidence, with unsupported behavior and absent evidence visible. This phase does not close wider product or security gates.

</domain>

<decisions>
## Implementation Decisions

### Shared detached rendering
- **D-01 (locked):** Preserve the renderer's public result contract and Scenario identity while supporting detached rendering for both arity-0 attrs/slots data and arity-1 HEEx Scenarios. Keep the host Canvas layout and render-mode metadata. Socket-dependent or unsupported subjects return the existing typed error and remain an explicit evidence gap. Nuisance request metadata may not change comparable content digests; meaningful authored values must.

### Generated tests and mounted fixture
- **D-02 (locked):** Generate one discoverable ExUnit test for every authored Scenario in the resolved compiled Book without per-Scenario test code. A test-only citation source must exercise real resolution, and absent situation, invalid declared input/slot, and broken fixture citation must fail at their earliest checked boundary.
- **D-03 (locked):** Expose `mount_scenario/2` as a separate isolated LiveView mount helper. Exercise both Scenario forms against a small independent Phoenix function component and endpoint fixture.

### Strict rules and Waivers
- **D-04 (locked):** Use stable rule IDs for required situation, declared component inputs, authoritative-fixture citation resolution, and visible placeholder copy. Rule errors are strict by default; Draft produces warnings for eligible rule errors; a Waiver is visible, counted, reasoned, and scoped to one named rule and Story or Scenario. There is no global bypass. Crashes, missing evidence, and unsupported rendering never pass. The valid fixture has zero Waivers.

### Deterministic local Manifest and continuity
- **D-05 (locked):** Project the compiled Catalog to the ADR 0009 `index.json` and `components.json` shapes with stable identities, render mode or evidence type, and relative source provenance. Output is byte-stable under repeated and permuted inputs, and drift checking rejects stale committed output. Keep the Manifest local to development/test with no general route or API.
- **D-06 (locked):** Preserve the Dispatcher Screen's own URL and its two selectable Scenarios. Keep the five-step recovery Journey's two rendered states and three unauthored gaps explicit. Match the fixed failed-shipment Bundle to the Manifest/generated test by Scenario ID and source provenance, comparing content after existing sanitization; browser-only Bundle evidence remains `not-run`. A focused browser pass checks the inner Canvas; production exclusion and required CI remain gates.

### the agent's Discretion
- Select code modules, internal structs, serializer boundaries, test generation mechanics, and exact local fixture file layout that satisfy D-01–D-06 and the referenced ADRs.
- Choose a Waiver representation only if it explicitly stores the stable rule ID, Story/Scenario target, and written reason; demonstrate that an unrelated rule or target cannot suppress the result.
- Use the smallest useful normalization allowlist for request-only nonce, CSRF, generated-ID, and timestamp differences. Preserve authored IDs, references, dates, and meaningful values.
- Keep plan tasks within existing file-count and time limits; no new dependency or dependency-pin change.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Scope and product evidence
- `.planning/REQUIREMENTS.md` — locked Phase 11 acceptance requirements.
- `.planning/ROADMAP.md` — Phase 11 goal, prerequisites and success criteria.
- `.planning/research/2026-12-03-render-seam-successor.md` — approved scope details, current implementation gaps, regression evidence and boundaries.
- `.planning/intent/sources/2026-12-03-04-approve-render-seam-successor.md` — owner approval and request to proceed through execution.
- `.planning/milestones/v0.9-phases/10-story-model-and-catalog/10-VERIFICATION.md` — delivered Phase 10 route, Canvas, Bundle, production and CI evidence.
- `.planning/references/PHASE-DELIVERIES.json` — immutable merged Phase 10 receipt.
- `.planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json` — active phase address and retargeted downstream dependencies.

### Contracts and safety boundaries
- `docs/adr/0003-iframe-canvas-through-host-pipeline.md` — Canvas rendering boundary.
- `docs/adr/0004-no-eval-no-new-atoms.md` — deterministic and safe local output expectations.
- `docs/adr/0009-manifest-no-mcp-no-plugin-api.md` — Manifest file shapes and exclusions.
- `docs/adr/0010-llm-context-bundle.md` — fixed Bundle serialization, redaction and locality.
- `docs/adr/0014-testing-strategy.md` — generated tests and isolated mounting contract.
- `docs/adr/0028-operator-liveview-test-client.md` — host-only LiveView test client and dependency boundary.
- `docs/adr/0021-delivery-rules.md` — task/plan limits, CI and PR delivery rules.
- `docs/adr/0022-static-export-v1x.md` — renderer API and render/digest contract.
- `docs/adr/0024-strict-by-default-with-waivers.md` — rule strictness, Draft and scoped Waiver contract.
- `docs/adr/0027-operator-host-development-adapter.md` — production route and Story exclusion.
- `.planning/references/PLANNING-LIFECYCLE.md` — explicit source-version prerequisite syntax and planning gates.
- `.planning/references/PLANNING-GATES.json` — preserved gate owners and safety stops.

</canonical_refs>

<specifics>
## Specific Ideas

- Use Dispatcher recovery as the continuity reference, and an independent Phoenix fixture to catch an operator-only implementation.
- The fixture's test-only citation source should make a broken citation observable without turning missing evidence into success.
- Assert deterministic output from permuted inputs and stale-output detection, then check the existing fixed Bundle after its established sanitization.
- Keep the inner Canvas browser check separate from interaction, Bundle browser evidence, adopter use, and visual-baseline acceptance.

</specifics>

<deferred>
## Deferred Ideas

- General ADR 0024 rule inventory, canon-wide citation enforcement, Waiver budgets/expiry, and broad coverage reporting.
- General Journey authoring, interaction checks, visual baselines, adopter dogfood/migration, additional Books, and full Manifest routes or agent entry points.
- Full static-controller behavior, detached LiveComponent/LiveView rendering, broad Canvas fidelity, production Canon, production endpoints, release, tag publication and deployment.
- Guard aggregate closure, candidate selection, Walking Skeleton work, R9 consumption, SEC-01/SEC-04 changes, or retrying local `act`.

</deferred>

---

*Phase: 11-render-seam-rules-and-generated-tests*
*Context gathered: 2026-12-03 via PRD Express Path*
