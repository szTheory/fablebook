# Phase 12: Controls and URL State - Context

**Gathered:** 2026-12-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Deliver the bounded v0.11 controls and URL-state slice: an author can edit a selected compiled Scenario through controls derived from trusted declarations, reproduce valid view state through its URL, and copy safe Draft Scenario Elixir. The phase owns CTRL-01, CTRL-03, CTRL-06 and SEC-01 only. Preserve the approved 2 KiB override limit and prove that hostile URL or control input cannot create atoms, evaluate code, or bypass HTML escaping.

Keep the current UI catalog, Story and Scenario model, and shared Canvas render path. This phase does not add persistence, arbitrary code entry, runtime compilation, external writes, general Journey authoring, a Thin Bundle, adopter dogfood, publication, release, deployment, or closure of the wider guard aggregate.
</domain>

<decisions>
## Implementation Decisions

### Scenario controls and editing
- **D-01:** Derive controls from compiled Scenario declarations: boolean, integer, float and string inputs; a select for declared `values:`; compiled presets for complex values. Put the controls in the Inspector's Attrs area for the selected Scenario in the single-Scenario Playground. Do not turn Unstoried component rows or the reflection-failure fallback into a general editor.
- **D-02:** Apply valid edits immediately to the Canvas and URL. Group a rapid text-entry burst into one browser history step; discrete select, toggle and preset changes each get a step. Restoring a Scenario is its own history step, so Back can recover the overrides it clears. Back and Forward restore the exact URL state.
- **D-03:** If a typed value is invalid, keep the entered text visible and show an inline typed error. Keep the Canvas and URL at the last valid value until the input is corrected.

### URL override recovery
- **D-04:** Enforce the `o` limit of 2 KiB. If its payload is oversized or malformed, reject the whole override set atomically; never apply a partial set. Keep the selected Scenario open at its base values and show an inline typed error with a clear or Restore scenario action. Do not redirect or silently discard the bad value.
- **D-05:** Round-trip the selected Scenario and the CTRL-03 URL parameters: `o`, `vw`, `frame`, `scheme`, `theme`, `direction`, `dir`, `locale`, `motion`, `zoom`, `twin` and `check`. Reload, Back and Forward must reproduce the URL's valid view state.

### Draft Scenario copy and safety
- **D-06:** Copy as scenario produces Elixir text for a Draft Scenario with the selected valid overrides and a TODO `desc`. Use the existing `desc` field; where user-facing wording is needed, say “case” and avoid “situation,” following the owner's higher-priority vocabulary direction. Copy typed and compiled values only; do not evaluate code, create atoms from input, or write files. Follow the existing clipboard convention and give copy feedback.
- **D-07:** Keep SEC-01's checks at the real URL and control boundaries, including arbitrary `handle_params` input, XSS escaping, Credo-ban mutation proofs, and the required Muex floors for Cast and URLState. Do not weaken the security or delivery gates.

### the agent's Discretion
- Choose the internal Cast and URLState API, exact control markup, and an accessible error presentation consistent with these decisions and the existing code patterns.
- Prefer the existing Phoenix/LiveView stack and dependencies. Follow the closed error catalogue and the cheapest-boundary testing strategy; do not add a dependency or broaden this phase to the full long-term UI catalog design.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase scope and owner decisions
- `.planning/ROADMAP.md` §Phase 12 — approved goal, requirements, success criteria and scope boundaries.
- `.planning/REQUIREMENTS.md` — CTRL-01, CTRL-03, CTRL-06 and SEC-01 acceptance and out-of-scope work.
- `.planning/intent/sources/2026-12-04-01-approve-controls-and-url-state.md` — owner approval of v0.11 scope.
- `.planning/intent/sources/2026-12-04-02-phase-12-discussion.md` — URL history and Restore scenario decisions.
- `.planning/intent/sources/2026-12-04-03-phase-12-invalid-input.md` — invalid typed-input recovery.
- `.planning/intent/sources/2026-12-04-04-phase-12-url-recovery.md` — malformed and oversized override recovery.

### Security and verification
- `docs/adr/0004-no-eval-no-new-atoms.md` — no runtime evaluation or atoms from input.
- `docs/adr/0014-testing-strategy.md` — property, LiveView, mutation and boundary-test expectations.
- `docs/adr/0016-telemetry-and-errors.md` — closed error set and safe error/telemetry behavior.
- `docs/domain/DOMAIN-MODEL.md` — closed error catalogue and Controls/Cast/URLState module boundaries.
- `docs/adr/0021-delivery-rules.md` — phase size, delivery gates and contract-test separation.
- `.planning/VERIFICATION.md` — automation-first evidence and delivery requirements.
- `.planning/intent/sources/2026-10-28-01-founding-brief.md` — original SEC-01 security boundary.
- `.planning/intent/sources/2026-10-28-04-north-star-llm-design-system.md` — original URL-state direction.
- `.planning/intent/sources/2026-10-28-16-roadmap-shape-and-new-reqs.md` — original CTRL-06 requirement direction.

### UI catalog vocabulary and design
- `GLOSSARY.md` — canonical product terms, including Book, Story, Scenario, Override, Control, Preset, Playground, Canvas and Appearance.
- `.planning/references/OWNER-UX-FEEDBACK.md` — owner-reviewed navigation, Canvas, keyboard, language and visual guidance.
- `.planning/references/fablebook-brand-intake.md` — pinned Fablebook source summary and unresolved brand limits.
- `.planning/intent/sources/2026-11-11-06-fablebook-brand-intake.md` — owner's settled UI catalog and case vocabulary; this intent outranks older requirements wording.
- `docs/adr/0013-workbench-ux.md` — accepted three-pane design, Inspector placement, URL-state principle and scope limits.
- `docs/research/UX-DESIGN.md` §URL parameters (canonical) and §UX writing — canonical URL keys and clipboard feedback convention.
- `.planning/milestones/v0.9-phases/10-story-model-and-catalog/10-UI-SPEC.md` — latest implemented catalog-shell, navigation, focus and responsive contract.

### Existing implementation seams
- `lib/fablebook/book_live.ex` — `handle_params/3`, route assignment and current Scenario/Canvas integration.
- `lib/fablebook/story.ex` — compiled literal Story control metadata and validation.
- `lib/fablebook/catalog.ex` — resolution of compiled Story and Scenario metadata.
- `lib/fablebook/component_info.ex` — existing normalization pattern for explicit fallback selects and values.
- `lib/fablebook/catalog_components.ex` — current failure-only fallback control rendering; do not generalize it to Scenario editing.
</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.BookLive` already routes the selected Story/Scenario and prepares the shared Canvas render through `Render.prepare/2`.
- `Fablebook.Story` records literal compiled `controls:` metadata; `Catalog` exposes the resolved metadata to the UI.
- `Fablebook.ComponentInfo` validates explicit fallback select controls and their declared values without evaluating request input.
- The operator host's existing LiveView and host Canvas are the real integration path for this phase's URL, security and render checks.

### Established Patterns
- `BookLive.handle_params/3` stores current params and URI, then assigns the route from the compiled catalog. Integrate URL decoding there so the actual callback is covered by properties and LiveView tests.
- The existing `catalog_component_preview` event is deliberately limited to in-memory fallback previews. Scenario overrides need their own typed casting and URL-state path; do not put request values into atoms or broaden the fallback event.
- Controls and catalog navigation are server-rendered LiveView/HEEx. Preserve the host application's isolated Canvas and escaping behavior.
- ADR 0013 defines the long-term Inspector; the latest Phase 10 UI-SPEC limits the current shell. Implement only the small Scenario controls required here, with neutral catalog chrome and visible keyboard focus.

### Integration Points
- Add typed casting and URL-state modules at the boundary between compiled Scenario metadata, `BookLive.handle_params/3`, control events and `Render.prepare/2`.
- Keep the accepted override map consistent across Canvas rendering, URL reload, Back/Forward and copied Draft Scenario text.
- Add property and mutation-proven coverage through real URL/control boundaries while preserving the existing contract-test separation rule in ADR 0021.
</code_context>

<specifics>
## Specific Ideas

The primary job remains: “When I open a local UI example, I want to browse its structure in a familiar sidebar and see the selected screen in the main Canvas, so I can understand and inspect what the catalog contains.” In this phase, the author can adjust a selected Scenario, reproduce the valid result from its URL, and copy a safe Draft Scenario. Keep existing Story, Scenario and Canvas identity clear; do not expose “workbench” as UI copy.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within the approved Phase 12 scope.
</deferred>

---

*Phase: 12-Controls-and-URL-State*
*Context gathered: 2026-12-04*
