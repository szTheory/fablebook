# Phase 31: Recovery Journey and evidence - Context

**Gathered:** 2026-12-22
**Status:** Ready for planning

<domain>
## Phase Boundary

Make the recovery Journey a first-class canon entry that renders end to end with zero gaps, prove the whole showcase in the existing operator `e2e` leg at a hosted exact head, and put it to the owner for review. Phase 31 adds the canon `journey` entry and its resolver, the Journey as a catalog entry with its own route and sidebar grouping, the removal of the host-session `journey_previews` map, the extended browser proof, and the owner review artifacts. It does not add Placement, static render, Themes, Directions, `mix fablebook.tokens`, the shipper portal or the three-Book split.

</domain>

<decisions>
## Implementation Decisions

### Journey canon entry
- A `journey` canon entry linked to `job-dispatcher`, with the initiating driver persona recorded as provenance, and five story-qualified steps: driver next stop → failed stop → operator failed shipment → operator bulk selected → operator bulk reassigned.
- Steps are declared as story-qualified Scenario references in the entry frontmatter; the catalog resolves each against the built Stories and Scenarios.
- The catalog build fails when a referenced Scenario is missing, with a typed error naming the journey, step and reference.
- Each step may declare an action with an accessible name; the terminal read step declares none.

### Catalog surface
- The Book title becomes `Logistify` (owner direction, INT-20261222-01), reflecting both Sections; the rename touches the sidebar, Foundations copy and pinned tests.
- The Journey is a first-class catalog entry with its own id and route; each step links to its Scenario.
- The sidebar separates Screens from Journeys.
- The existing `?view=journeys` listing becomes the canon Journeys listing; a Journey detail route renders the five steps.
- The host-session `journey_previews` map is removed; the Journey renders from canon data only.
- The contract-test rename lands in its own test-only PR under ADR 0021, separate from the implementation.

### Browser proof
- The existing operator `e2e` leg proves the catalog, the operator board, the driver components and the Journey with computed geometry, `document.fonts.ready` and zero console or page errors on a hosted exact head.
- No new CI job or workflow; `ci.yml` stays within its 250-line cap and exactly three workflows.
- No visual baseline is auto-accepted.

### Owner review
- The owner reviews named routes and viewports at the exact head, with screenshots as review artifacts, after an adversarial pre-presentation pass.
- The review records a "canon caught issues" report and confirms the `assumed`/`proposal` canon entries.
- Anything unrun is `not-run`, never `pass`.

### Decided autonomously
- [Journey] Q: "How are steps declared?" → Selected: "Story-qualified Scenario references in the entry frontmatter" — additive data, resolved at build.
- [Journey] Q: "What happens on a missing Scenario?" → Selected: "A typed build error naming the journey, step and reference" — fail closed.
- [Catalog] Q: "Where does the Journey live?" → Selected: "The existing `?view=journeys` listing plus a detail route" — reuses the shipped view and route helpers.
- [Catalog] Q: "How is the sidebar split?" → Selected: "Screens and Journeys as two groups" — one grouping change.
- [Catalog] Q: "What replaces `journey_previews`?" → Selected: "Canon journey data read by the catalog" — removes the host-session map.
- [Process] Q: "Where does the contract-test rename land?" → Selected: "Its own test-only PR under ADR 0021" — the delivery rule.
- [Proof] Q: "Where does the browser proof run?" → Selected: "The existing operator `e2e` leg" — no new job.
- [Review] Q: "Who reviews?" → Selected: "The owner, at the exact head, with screenshots" — irreducible judgment.

### Claude's Discretion
- The Journey detail route shape and the step card composition, within the shipped catalog patterns.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Fablebook.Canon.Entry` kinds already include `journey`; the Phase 27 loader reads the canon.
- `Fablebook.BookLive` has `?view=journeys`, `journey_path/2` and `journey_steps/1`; the Story-journey previews come from the host-session `journey_previews` map.
- `hosts/operator/storybook/operator_book.ex` declares the Book and Sections; `Fablebook.Catalog` builds stories, scenarios, coverage and canon.
- The operator browser harness from Phase 29 (`operator_browser_test.exs`, `bin/verify_e2e`) already proves the catalog, Foundations and board.

### Established Patterns
- Canon entries are strict frontmatter files; the build fails closed on bad data.
- Catalog views are canonicalized by a query check.
- Contract tests are never edited in the same PR as the implementation (ADR 0021).
- Anything unrun is `not-run`.

### Integration Points
- `lib/fablebook/{canon,catalog,book_live,catalog_components}.ex`, `hosts/operator/design/product/journeys/`, `hosts/operator/storybook/`, `hosts/operator/test/`, `test/contract/`, `bin/verify_e2e`.

</code_context>

<specifics>
## Specific Ideas

- The Journey's five steps are exactly the recovery path a dispatcher follows when a driver cannot complete a stop.
- The terminal step is a read-only confirmation, honestly terminal.
- The owner review uses named routes and viewports, with screenshots kept as artifacts outside git.

</specifics>

<deferred>
## Deferred Ideas

- Placement, static render, Themes, Directions, `mix fablebook.tokens`, the shipper portal and the three-Book split stay directional.

</deferred>
