# Requirements: Fablebook

**Milestone:** v0.11 Controls and URL State — global Phase 12 (`controls-bundle:12`)
**Defined:** 2026-12-04
**Core Value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.

The owner selected this bounded scope in [INT-20261204-01](intent/sources/2026-12-04-01-approve-controls-and-url-state.md), following the [milestone-start recommendation](research/2026-12-03-next-milestone-recommendation.md). The delivered v0.10 Phase 11 satisfies the typed `story-model:11` prerequisite. Keep the open guard aggregate, blocked Walking Skeleton and existing safety stops unchanged; this milestone does not claim aggregate closure.

## v0.11 Requirements

### Controls and URL state

- [ ] **CTRL-01**: An author can edit Scenario attributes using controls derived from declared metadata: boolean, integer, float and string inputs, a select for declared `values:`, and compiled presets for complex attributes. Invalid values return typed errors instead of crashing. ([ADR 0004](../docs/adr/0004-no-eval-no-new-atoms.md))
- [ ] **CTRL-03**: The selected view state round-trips through the URL and reload, including the Scenario, `o` overrides capped at 2 KiB, `vw`, `frame`, `scheme`, `theme`, `direction`, `dir`, `locale`, `motion`, `zoom`, `twin` filter and `check`; browser Back restores the prior view. ([ADR 0013](../docs/adr/0013-workbench-ux.md), [INT-20261028-04](intent/sources/2026-10-28-04-north-star-llm-design-system.md))
- [ ] **CTRL-06**: From an edited control, an author can copy Elixir text for a Draft Scenario containing the overridden attributes and a TODO situation. The text uses values from typed controls, creates no atoms, and is not written to disk. ([ADR 0004](../docs/adr/0004-no-eval-no-new-atoms.md), [ADR 0013](../docs/adr/0013-workbench-ux.md), [INT-20261028-16](intent/sources/2026-10-28-16-roadmap-shape-and-new-reqs.md))

### Security proof

- [ ] **SEC-01**: The application does not call `Code.eval*`, compile EEx/HEEx at runtime, or call `String.to_atom` on input. Credo bans enforce these boundaries, and property and mutation-proven tests demonstrate that hostile URL and control input cannot bypass them. ([ADR 0004](../docs/adr/0004-no-eval-no-new-atoms.md), [INT-20261028-01](intent/sources/2026-10-28-01-founding-brief.md))

## Future Requirements

- The Thin Bundle slice and its independent redaction, output containment and browser-evidence acceptance remain in the later `controls-bundle` local slot 2 with SEC-04.
- Broader Workbench editing, general Journey authoring, adopter dogfood, applied brand canon and wider export work retain their existing owners and prerequisites.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Thin Bundle and SEC-04 | It is a separate dependent phase with its own redaction and output-containment acceptance. |
| General Journey authoring, interaction coverage, adopter dogfood, and applied canon | These remain with their existing roadmap owners and prerequisites. |
| Arbitrary code entry, runtime code evaluation or compilation, and input-derived atoms | They conflict with ADR 0004 and the selected security boundary. |
| Persistence, external writes, publication, package release, tag publication, or deployment | This is a bounded local workbench feature milestone and grants no release authority. |
| Closing the complete guard aggregate or unblocking Walking Skeleton | Phase 12 owns SEC-01 only; its scoped result cannot substitute for aggregate evidence. |

## Traceability

Each selected requirement maps to exactly one roadmap phase.

| Requirement | Phase | Status |
|-------------|-------|--------|
| CTRL-01 | Phase 12 | Pending |
| CTRL-03 | Phase 12 | Pending |
| CTRL-06 | Phase 12 | Pending |
| SEC-01 | Phase 12 | Pending |

**Coverage:** 4 requirements; 4 mapped; 0 unmapped.

---
*Requirements defined: 2026-12-04*
*Last updated: 2026-12-04 after owner selection of v0.11 Controls and URL State*
