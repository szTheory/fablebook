# Requirements: Fablebook

**Milestone:** v0.12 Library Scenario Bundle — global Phase 13 (`controls-bundle:13`, legacy `controls-bundle:2`)
**Defined:** 2026-12-04
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

The Owner selected this bounded scope in [INT-20261204-09](intent/sources/2026-12-04-09-approve-library-scenario-bundle.md), following the [milestone-start recommendation](research/2026-12-04-next-milestone-recommendation.md). The delivered v0.10 Phase 11 and v0.11 Phase 12 satisfy the typed `story-model:11` and `controls-bundle:12` prerequisites. v0.8 Phase 9 already delivered a host-private bundle for one Logistify Scenario; this milestone promotes that behavior into the library without weakening its guarantees. Keep the open guard aggregate, blocked Walking Skeleton and existing safety stops unchanged; this milestone does not claim aggregate closure.

## v0.12 Requirements

### Bundle output

- [x] **LLM-01**: `mix fablebook.bundle <book>/<story>/<scenario>` runs in any host app that mounts Fablebook and resolves one compiled Scenario by its Book, Story and Scenario ids (selector shape amended at planning, OPEN-QUESTIONS Q38). Unknown, ambiguous or non-Scenario selectors return a typed error and write nothing. Other selectors (story, section, tier, tag, all), **Copy for LLM** and **Download context** are not part of this milestone. ([ADR 0010](../docs/adr/0010-llm-context-bundle.md), [INT-20261028-04](intent/sources/2026-10-28-04-north-star-llm-design-system.md))
- [x] **LLM-02**: The command writes `BUNDLE.md` and `bundle.json` (schema `fablebook.bundle/1`) holding the situation, a generic Contract for the Scenario, sanitized markup and citations as data. Only fields already emitted by the v0.8 bundle are frozen; the `context/` and `scenarios/<id>/` layouts are not. Two runs on unchanged input are byte-identical, and two committed goldens (the existing operator Scenario and a second Scenario) reproduce. ([ADR 0009](../docs/adr/0009-manifest-no-mcp-no-plugin-api.md), [ADR 0010](../docs/adr/0010-llm-context-bundle.md))
- [x] **LLM-04**: The no-browser capture level parses rendered markup in pure Elixir through a vendored `Fablebook.HTML.Tokenizer` (answering Q20 yes and amending the ADR 0018 vendored list), with `lazy_html` used only as a test oracle. The bundle labels itself "no-browser" and reports browser-only evidence as `not-run`. `--browser` capture is not part of this milestone. ([ADR 0010](../docs/adr/0010-llm-context-bundle.md), [ADR 0018](../docs/adr/0018-dependency-budget.md))

### Redaction and containment

- [x] **SEC-04**: Bundle redaction strips paths, env values, hosts, secret-shaped strings and session/CSRF tokens from the whole bundle (text nodes, attributes, citations, Contract text and error details), and a `redact:` hook adds custom redaction. `--out` outside the project root, symlink escapes and non-identical existing destinations are refused with `:path_rejected` and no partial output (an identical existing destination is a successful no-op, which byte-identical reruns require). Property tests embed synthetic secrets at random positions, and mutation-proven tests fail when a redaction rule or containment check is removed. ([ADR 0010](../docs/adr/0010-llm-context-bundle.md), [ADR 0004](../docs/adr/0004-no-eval-no-new-atoms.md))

## Future Requirements

- Story, section, tier, tag and all selectors, the token-budget allocator (LLM-03), focus modes, `context/` folders, zip download, JSON Schema validation and the workbench "Copy for LLM" button stay with their later owners.
- `--browser` capture and evidence keyed by render hash (LLM-05) stay with LLM context bundles and Checks and visual regression.
- Canvas containment, the grid, Doctor core, installer core and adopter dogfood retain their existing owners and prerequisites.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Selectors other than one Scenario id | The generic builder is proven on one Scenario first; wider selectors multiply redaction and containment surface. |
| Controls overrides or Draft text in a bundle | SEC-01 is satisfied only for bounded controls and URL input; bundling user-supplied strings has not been tested. |
| `--browser` capture, screenshots, the allocator and focus modes | They need the browser route and visual capture pipeline, which are separate roadmap owners. |
| A new Hex dependency | ADR 0018 forbids it without an ADR; the tokenizer is vendored original code and `lazy_html` stays test-only. |
| Applied canon, adopter dogfood, Logistify asset rights and name clearance | Separate outcomes with their own prerequisites. |
| Closing the guard aggregate or unblocking Walking Skeleton | This milestone owns SEC-04 and the scoped LLM levels only. |
| Persistence outside the validated `--out` root, publication, package release, tag publication or deployment | This is a bounded local development feature and grants no release authority. |

## Traceability

Each selected requirement maps to exactly one roadmap phase.

| Requirement | Phase | Status |
|-------------|-------|--------|
| LLM-01 | Phase 13 | Complete |
| LLM-02 | Phase 13 | Complete |
| LLM-04 | Phase 13 | Complete |
| SEC-04 | Phase 13 | Complete |

**Coverage:** 4 requirements; 4 mapped; 0 unmapped.

---
*Requirements defined: 2026-12-04*
*Last updated: 2026-12-04 after v0.12 roadmap creation (Phase 13).*
