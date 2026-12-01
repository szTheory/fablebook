# Plan 09-02-01: Component Contract Decision Checkpoint

**Recorded:** 2026-11-30  
**Checkout:** `/Users/jon/projects/fablebook`  
**Branch / base:** `gsd/phase-09-generate-the-fixed-scenario-bundle` at `a1a4b21`

## Source trace

The requested `read_first` sources and the Contract definition were inspected. No exact compatible, tracked component Contract declaration exists for the fixed Scenario presenter.

| Source | Symbol / lines | What it establishes |
| --- | --- | --- |
| `lib/fablebook/story.ex` | `Fablebook.Story.__on_definition__/6` (19–35), `__before_compile__/1` (38–54) | Records Scenario function identity and adjacent Scenario metadata (`title`, `desc`, `state`); it does not declare component attrs or slots. |
| `lib/fablebook/catalog.ex` | `build_scenario/3` (137–153) | Projects the compiled Scenario identity, title, and description; no component attrs, slots, or documentation. |
| `hosts/operator/storybook/operator_book.ex` | `OperatorHost.Book.DispatcherRecovery.failed_shipment/0` (24–51) | Returns the fixed Scenario display data and citations; the `@scenario` metadata describes the Scenario, not a component Contract. |
| `lib/fablebook/render.ex` | `Fablebook.Render.render/3` (11–28), `operator_content/1` (30–32) | `operator_content/1` is the shared HEEx presenter and accepts a `scenario` assign at the call site, but has no Phoenix `attr` or `slot` declaration and is marked `@doc false`. Rendered HTML is not Contract evidence. |
| `hosts/operator/storybook/operator_bundle.ex` | `build_artifacts/5` (58–86), `build_markdown/6` (429–448) | Emits `{"status":"missing","declaration":null}` and says the bundle does not infer a Contract from rendered HTML; BND-02 remains pending. |
| `GLOSSARY.md` | Contract (342–343) | A Contract is what a component declares about itself: its attrs, slots, and their documentation. |
| `docs/adr/0008-catalog-discovery-and-ids.md`; `docs/adr/0009-manifest-no-mcp-no-plugin-api.md` | component-discovery and future-manifest decisions | Describe discovery/manifest conventions; neither supplies a declaration for `operator_content/1`. |

The source search for `attr :scenario` / declared slots in the relevant library and operator Storybook sources returned no declaration. The only candidate seam is the existing `Fablebook.Render.operator_content/1` function component.

## Owner decision

**Approved (2026-11-30):** “Approve required :scenario attr”

The Owner approved a documented required `:scenario` attr of type `:map` on the existing shared `Fablebook.Render.operator_content/1` presenter. Its declared slot list remains empty. The bundle must project the actual Phoenix declaration and its documentation; it must not infer Contract fields from Scenario data or rendered HTML. This authorizes Plan 09-02 tasks 09-02-02 and 09-02-03. BND-02 remains pending implementation and verification.

## Handoff state

- v0.8 Phase 09: Plan 09-01 complete; the Plan 09-02-01 decision is resolved and implementation may proceed; Plan 09-03 remains unstarted.
- BND-01–05 remain pending. In particular BND-02 is not satisfied by the existing missing-evidence output.
- Guard aggregate remains open; Walking Skeleton remains blocked; R9 remains denied and unconsumed; SEC-01 remains Pending with Controls; the local `act` stop remains in force.
- **Next action:** Implement the approved declaration and complete the deterministic-render evidence tasks in Plan 09-02. **Next actor:** Plan executor. BND-02 remains pending until those checks pass.
