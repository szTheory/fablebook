# Phase 10: Story Model and Catalog - Context

**Gathered:** 2026-12-01
**Status:** Ready for planning

<domain>
## Phase Boundary

Deliver compiled, typed Story declarations and a deterministic development/test component Catalog under the approved `story-model:1` scope. Developers can browse Stories and grouped Scenarios, see components without Stories as Unstoried with only declared attr candidates, and rely on actionable declaration errors, privacy-safe telemetry, the 5,000-Scenario performance bound, and the `ComponentInfo` compatibility contract. The four catalog tiers and product Sections organize the new component inventory, with Foundations separate.

Keep the delivered operator Book and fixed bundle usable, including their Book/Journey/Scenario navigation, stable URLs, Canvas and bundle renderer parity, deterministic output, redaction, containment, selector bounds, and production exclusion. If navigation or presentation changes, require a fresh local browser review; Phase 8 browser observations are historical and Phase 9 browser evidence is `not-run`.

This is one bounded phase under the existing five-plan cap. It excludes full citation existence or canon enforcement, the render seam/rules engine/generated tests, Controls, generalized bundle selection, multi-Book rollout, adopter dogfood, new Fablebook runtime dependencies, guard work, release, and deployment. Preserve the open guard aggregate, blocked Walking Skeleton, unauthorized guard implementation, denied/unconsumed R9, Pending SEC-01/SEC-04, and the known local `act` stop. Retain Phoenix >=1.8.17 and existing root library dependency pins.

**Owner-approved scope clarification (2026-12-01):** Add `lazy_html` only as `:test` in `hosts/operator` so Plan 10-01 can use Phoenix's documented LiveView test client. Keep the operator core and floor locks under `hosts/operator/`, with the floor lock seeded from root pins. Root library locks and the production dependency closure remain unchanged. This supersedes only the earlier exclusion of all new dependencies.

</domain>

<decisions>
## Implementation Decisions

The owner selected all identified discussion areas and directed Codex to follow its recommendations. These recommendations are bounded by earlier owner decisions and the approved Phase 10 requirements.

### Catalog hierarchy and continuity
- **D-01:** Add the component inventory as a `Components` branch inside the Book sidebar, organized Tier → Section, with Foundations kept separate. Keep the delivered Book → Journey → Scenario tree intact alongside it; preserve its labels, direct URLs, breadcrumbs, sibling links, selection/bookmark cues, and Canvas behavior.

### Grouped Scenario navigation
- **D-02:** Show Scenario groups as non-routing headings within the existing Journey/Story view. Each Scenario remains an individual link with stable module-and-function identity and URL; moving a Scenario between groups does not change its identity or route. Ungrouped Scenarios remain in the same list.

### Unstoried component behavior
- **D-03:** Keep components without a Story as inline Unstoried entries in their Tier/Section group. Show only declaration-backed attr candidates using `default`, then `examples`, then `values`; when none are available, show “Needs a story.” Do not add a separate Inspector or detail screen, invent values, render a fabricated Scenario, or add an editable control surface. The earlier Phase 8 decision against a broad Inspector remains in force.

**Planning clarification from approved contracts:** D-03 describes the normal Unstoried catalog surface and keeps it read-only. It does not remove the separate COMPAT-01 / ADR 0008 degraded-mode requirement: if `ComponentInfo` reflection fails, retain the documented manual-controls fallback with a clear banner, scoped only to that failure state. The bounded recommendation is an explicit Book-owned fallback declaration for the affected component; controls use only adopter-declared labels, types, and candidate values. Input updates the in-memory preview only and is never saved, placed in the URL, or emitted to telemetry. If no fallback declaration exists, show that clearly and do not crash. Do not expose controls in normal Unstoried entries or turn the fallback into a general editor. If the fallback cannot be isolated this way, stop for owner input before widening the UI.

### Host reload behavior
- **D-04:** After the existing host reload, refresh an already-open Catalog so added and deleted Story modules are reflected without restarting the host. If the selected Scenario was deleted, retain its stable URL and show the existing safe unavailable-state guidance; do not crash or silently redirect. Research must confirm the smallest supported implementation within the existing host reload path, without adding a watcher, cache process, or product runtime dependency. The explicitly approved test-only host dependency is recorded above.

### Source freshness and regression control
- **D-05:** Build from the latest source on `main`. The remote `main` tip was checked at `4c42226`; the approved planning commit `c2d2852` and intervening commits change planning documents only. Recheck and reconcile the latest remote before phase planning and implementation; preserve existing local work and delivery receipts. Do not reopen or recreate delivered Phase 8/9 work unless new evidence identifies a scoped regression.
- **D-06:** Keep the Phoenix >=1.8.17 minimum and root library dependency pins. The approved LazyHTML test dependency is isolated to the operator host. Do not treat Phase 8 browser observations as current or Phase 9 browser evidence as passed. Any navigation or presentation changes need fresh local browser evidence.
- **D-07:** Keep all inherited safety stops listed in the phase boundary. Phase 10 does not close or weaken them.

### the agent's Discretion
- Choose internal modules, data structures, compile-time validation structure, and the smallest adapter boundaries that satisfy the approved contracts.
- Research the `ComponentInfo` behavior on the supported floor/latest and LiveView canary lanes, actual host-reload behavior, exact catalog performance measurement, and telemetry/error contracts. Recommend the smallest implementation that meets the already approved criteria; surface any conflict with an ADR or a prior owner decision instead of weakening it.
- Keep verification ordered from inexpensive, source-grounded checks to slower suites, and add no dependency. Use the current Phoenix and LiveView support envelope.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Approved phase boundary and planning state
- `.planning/ROADMAP.md` — approved Phase 10 goal, success criteria, exclusions, and five-plan cap.
- `.planning/REQUIREMENTS.md` — the 13 scoped requirements and their original IDs; CORE-03 is partial.
- `.planning/PROJECT.md` — product intent, precedence, compatibility floor, and project-wide scope limits.
- `.planning/STATE.md` — current handoff, delivered work, and safety stops.
- `.planning/references/PRODUCT-REQUIREMENTS.md` — full product requirement register and later-scope ownership.
- `.planning/references/PRODUCT-ROADMAP.md` — wider sequencing; later slots remain directional.
- `.planning/migrations/2026-11-11-milestone-reset/PHASE-MAP.json` — typed prerequisite and selected `story-model:1` slot.
- `.planning/references/PHASE-DELIVERIES.json` — immutable Phase 8/9 delivery receipts.
- `.planning/references/PLANNING-GATES.json` — guard aggregate and Walking Skeleton gate state.

### Owner direction and interaction language
- `.planning/intent/sources/2026-12-01-02-select-story-model-catalog-and-continuity.md` — owner selection and continuity request.
- `.planning/intent/sources/2026-12-01-03-approve-story-model-catalog-roadmap.md` — owner approval of this roadmap.
- `.planning/intent/sources/2026-11-21-02-ui-catalog-hierarchy-and-feedback-loop.md` — owner-settled Book/catalog language and sidebar hierarchy.
- `.planning/intent/sources/2026-11-22-01-navigation-language-and-multiscale-coverage.md` — navigation wording and coverage decisions.
- `.planning/references/OWNER-UX-FEEDBACK.md` — accepted UI feedback and refinements.
- `.planning/intent/sources/2026-11-21-03-authorize-phoenix-security-pin-update.md` — authorized Phoenix >=1.8.17 security minimum.
- `GLOSSARY.md` — required meanings for Book, Story, Scenario, Journey, Catalog, and Canvas.
- `docs/domain/DOMAIN-MODEL.md` — module boundaries, errors, and domain vocabulary.

### Story, catalog, safety, and delivery contracts
- `docs/adr/0001-stories-are-compiled-modules.md` — compiled Story boundary.
- `docs/adr/0002-scenarios-are-plain-functions.md` — Scenario declaration, function, metadata, and slot rules.
- `docs/adr/0003-iframe-canvas-through-host-pipeline.md` — Canvas host-pipeline contract.
- `docs/adr/0004-no-eval-no-new-atoms.md` — no runtime evaluation or request-derived atoms.
- `docs/adr/0006-dependency-available-in-all-envs.md` — environment and production boundary.
- `docs/adr/0007-version-floors.md` — supported versions and compatibility floor policy.
- `docs/adr/0008-catalog-discovery-and-ids.md` — compiled discovery and stable IDs.
- `docs/adr/0010-llm-context-bundle.md` — delivered bundle contract and reading order.
- `docs/adr/0014-testing-strategy.md` — existing test layers and evidence policy.
- `docs/adr/0015-performance-gates.md` — performance constraints.
- `docs/adr/0016-telemetry-and-errors.md` — closed error and telemetry contracts.
- `docs/adr/0021-delivery-rules.md` — delivery and contract-test rules.
- `docs/adr/0022-static-export-v1x.md` — shared Canvas/bundle renderer contract.
- `docs/adr/0023-vocabulary-scenario-and-tiers.md` — tier, Scenario, and Section vocabulary.
- `docs/adr/0027-operator-host-development-adapter.md` — operator host development-only serving boundary.

### Upstream research and delivered continuity
- `.planning/research/2026-12-01-story-model-catalog/SUMMARY.md` — synthesized implementation gaps, research flags, and bounded recommendations.
- `.planning/research/2026-12-01-story-model-catalog/ARCHITECTURE.md` — current source architecture and proposed integration points.
- `.planning/research/2026-12-01-story-model-catalog/FEATURES.md` — delivered behavior, remaining selected gaps, and acceptance mapping.
- `.planning/research/2026-12-01-story-model-catalog/PITFALLS.md` — regression, scope, and verification pitfalls.
- `.planning/research/2026-12-01-story-model-catalog/STACK.md` — supported stack, version envelope, and no-dependency recommendation.
- `.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-CONTEXT.md` — owner-approved persistent Book/Journey/Scenario tree and earlier UI constraints.
- `.planning/milestones/v0.7-phases/08-first-inspectable-book-and-local-host-path/08-UI-SPEC.md` — accepted design contract; do not add the previously rejected Inspector or broad controls.
- `.planning/milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-CONTEXT.md` — fixed identity, renderer, determinism, privacy, containment, and production rules.
- `.planning/milestones/v0.8-phases/09-generate-the-fixed-scenario-bundle/09-VERIFICATION.md` — Phase 9 acceptance evidence and browser status.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `lib/fablebook/story.ex` — compile-time metadata collector; stores function name, arity, and declaration metadata, then emits `__fablebook_story__/0`.
- `lib/fablebook/catalog.ex` — on-demand Catalog builder for a fixed compiled Book module list; exact string route resolution and duplicate-ID checks are already established.
- `lib/fablebook/book_live.ex` — delivered Book/Journey/Scenario navigation, direct URL handling, breadcrumbs, sibling links, selected cues, safe unavailable state, and Canvas entry point.
- `lib/fablebook/render.ex` — the existing shared presentational renderer used by Canvas and the fixed bundle.
- `hosts/operator/storybook/operator_book.ex` — fixed operator Book and compiled Story declarations that must remain usable.
- `bin/verify_operator_host_prod` — production route/Story exclusion checks and reachable-mount control.

### Established Patterns
- Story and Book declarations are compiled modules; Catalog lookups use exact strings and predeclared module/function references.
- Catalog construction is on demand. Keep it pure; no ETS, `:persistent_term`, global registry process, source evaluation, or input-derived atoms.
- The host mount and operator Book remain development/test-only; renderer output and fixed bundle paths share the current boundary.
- The owner-approved UI uses a persistent sidebar beside the Canvas. Phase 8 explicitly rejected a broad Inspector, command palette, grid, and general Journey editor.

### Integration Points
- `lib/fablebook/router.ex` — public mount macro and host route integration.
- `lib/fablebook/book_live.ex` — route selection, sidebar hierarchy, and Catalog refresh behavior.
- `lib/fablebook/catalog.ex` and `lib/fablebook/story.ex` — compile-time declaration metadata and Catalog construction.
- `hosts/operator/test/operator_host_test.exs` and `hosts/operator/test/bundle_test.exs` — delivered navigation, Canvas, bundle, containment, and production-boundary coverage.
- `hosts/operator/README.md` and `hosts/operator/mix.exs` — host reload workflow and supported environment setup.

</code_context>

<specifics>
## Specific Ideas

- The owner said: “clarify scope all fan out gameplan then follow ur recs”. Treat all four identified discussion areas as addressed using the recommendations above, and fan out upstream research and planning while keeping scope fixed.
- The owner specifically warned against losing delivered changes. The fetched remote `main` tip was `4c42226`; the approved planning commit is `c2d2852`. The source baseline is unchanged by those planning-only commits. Reconcile the newest main before plan/implementation work and compare against the Phase 8/9 delivery receipts.
- Never treat old browser observations as current candidate evidence. Fresh local browser review is required if navigation or presentation changes.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within the approved Phase 10 scope. Full citation existence/canon enforcement, the general render seam and rules engine, Controls, generalized bundle selection, additional Books, adopter dogfood, and the remaining product roadmap stay in their recorded later scopes.

</deferred>

---

*Phase: 10-Story Model and Catalog*
*Context gathered: 2026-12-01*
