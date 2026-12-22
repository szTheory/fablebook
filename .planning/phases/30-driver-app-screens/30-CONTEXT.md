# Phase 30: Driver app screens - Context

**Gathered:** 2026-12-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Render the driver stop, hand-over and failed-reason screens as real host-owned presentational components at phone width inside the Driver app Section of the one Logistify Book, covering the source's declared situations and cited to the driver persona and job. Phase 30 adds three host components, one driver Story with ten Scenarios, the source's schemes, citations, coverage and a pairwise distinctness check. It does not make the recovery Journey a first-class entry, prove the Journey in the browser, put the showcase to the owner, add Placement or static render, or touch Themes, Directions, `mix fablebook.tokens` or the shipper portal; those stay in Phase 31 or later.

</domain>

<decisions>
## Implementation Decisions

### Components and Story
- Three public presentational components in `hosts/operator/lib/operator_host/components/`: `StopScreen.stop/1` with an explicit `state` attr, `HandOver.hand_over/1` and `FailedReason.failed_reason/1`. They are host-owned and presentational only (ADR 0002, ADR 0007).
- One `OperatorHost.Book.DriverApp` Story with `section: "Driver app"`, ten Scenarios ordered by state class: next stop, completed, empty, loading, offline, long, many, boundary, hand-over and failed stop.
- Scenario ids are `driver_`-prefixed to avoid cross-Story collisions.
- The components use only the app's real CSS classes plus host placement classes; no inline styles, no `phx-*`, no hooks.
- Section navigation uses the existing Story-section grouping shipped in Phase 28; no new navigation code.

### Phone width and framing
- The 440 px phone width is enforced by `container-type: inline-size` on the component root plus a `max-width: 440px` column in host CSS, with container queries for the internal layout.
- The screens render as a bare phone-width column on the Canvas background with no device outline. (Delegated: Claude's discretion — the product is the screen, and device art is out of scope.)
- The source's type and target values are content: 17 px body text, 24 px address, 20 px instruction, 56 px targets, expressed in host CSS classes.

### Copy, schemes and citations
- Every string comes verbatim from the pinned Logistify source's driver cases; no invented copy.
- Each Scenario authors its source-declared scheme through `data-scheme` plus host CSS attribute selectors, matching the Phase 28 board.
- Every driver Scenario cites `persona-driver` and `job-driver`, and its first citation pointer is the source case; copy and data pointers are added to `attrs.citations`.
- The source's no-bulk rule is a Story-scoped reasoned Waiver, not a duplicate screen.

### Coverage and distinctness
- The catalog coverage report covers the Driver app Section: every applicable state class is a Scenario or a reasoned Waiver, with no gaps.
- A pairwise render-hash test proves no two driver Scenarios render identically.
- The existing operator Scenarios and the Foundations view render unchanged.

### Decided autonomously
- [Components] Q: "One component or three?" → Selected: "Three public components, the stop screen carrying a state attr" — three modules; splitting or merging is mechanical.
- [Components] Q: "Where do they live?" → Selected: "`hosts/operator/lib/operator_host/components/`" — host code, not library API.
- [Story] Q: "One Story or three?" → Selected: "One `driver_app` Story with ten Scenarios" — splitting later is additive.
- [Width] Q: "How is 440 px enforced?" → Selected: "Container queries plus a max-width root in host CSS" — one rule.
- [Schemes] Q: "How are schemes expressed?" → Selected: "`data-scheme` plus host CSS attribute selectors" — same as the board.
- [Copy] Q: "Where does the copy come from?" → Selected: "The pinned source's driver cases verbatim" — data-driven.
- [Coverage] Q: "The no-bulk rule?" → Selected: "A Story-scoped reasoned Waiver" — no invented screen.
- [Citations] Q: "Persona and job?" → Selected: "`persona-driver` and `job-driver`, first pointer at the source case" — same as the board.
- [Hashes] Q: "Distinctness?" → Selected: "A pairwise render-hash check over the ten Scenarios" — test-only.
- [Navigation] Q: "Section navigation?" → Selected: "The existing grouping" — already shipped.

### Claude's Discretion
- The driver screens are framed as a bare phone-width column, with no device outline.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `OperatorHost.Components.DispatchBoard.board/1` is the pattern: one public template branching on a `state` attr, `%{attrs: ...}` Scenarios, `data-scheme`, inert controls.
- `OperatorHost.Book.OperatorBook` declares the Book and its Sections; the Driver app Section and `persona-driver`/`job-driver` already exist from Phase 28.
- `Fablebook.Catalog` coverage reports state-class coverage, waivers and gaps per Section.
- `hosts/operator/test/dispatch_board_test.exs` carries the pairwise render-hash pattern and the source-scan assertions.

### Established Patterns
- Stories are compiled modules sorted by name; Scenario metadata is literal keyword metadata; waivers are `%{reason: "..."}`.
- The Canvas renders through the host's real pipeline and root layout; the board uses container queries at 900/560 px.
- Host CSS lives in `hosts/operator/priv/static/assets/app.css`; no inline styles.
- Recorded outputs change with a `Recorded-Output-Change:` trailer.

### Integration Points
- `hosts/operator/lib/operator_host/components/*`, `hosts/operator/storybook/*`, `hosts/operator/priv/static/assets/app.css`.
- `hosts/operator/test/*` (new driver component, Story, coverage and hash tests).
- The catalog coverage report and the manifest fixtures.

</code_context>

<specifics>
## Specific Ideas

- The ten driver Scenarios mirror the source's declared driver cases, including its own copy for offline, long and many.
- The stop screen's next-stop state is the source's happy path and is the Story's first Scenario.
- The failed-reason screen is the recovery entry point that Phase 31's Journey will reference.
- The UI catalog is the product name; never "workbench". Never call a Scenario a "variant".

</specifics>

<deferred>
## Deferred Ideas

- The recovery Journey as a first-class entry, the Journey browser proof and the owner review: Phase 31.
- Placement, static render, Themes, Directions, `mix fablebook.tokens`, the shipper portal and the three-Book split stay directional.

</deferred>
