# Phase 35: Design system as a brand book - Context

**Gathered:** 2026-12-29
**Status:** Ready for planning

<domain>
## Phase Boundary

Redesign the Design system view (`?view=foundations`) as a brand book a person reads, per INT-20261228-05 and the approved `35-UI-SPEC.md`. No other surface changes.

</domain>

<decisions>
## Implementation Decisions

### Design contract
- `35-UI-SPEC.md` is approved and authoritative for composition, copy, geometry, states and verification hooks.

### Look book declaration (asked after research, 2026-12-29)
- A new public `look_book:` Book option, same shape family as `persona_tasks`, validated in `catalog.ex`; component names are declared by the Book. — **Reversibility:** costly — public Book option that adopters can depend on after a release.

### Baseline
- The branch is red before any Phase 35 code (see 35-RESEARCH.md, Baseline State). The first plan restores green without weakening any gate.

### Decided autonomously
- **D-01:** [Theme] Q: "Do plates marked dark in the UI-SPEC force dark?" → Selected: "No, plates follow Appearance (INT-20261223-11 supersedes the table)" — a caption and test change.
- [Canvas] Q: "Token URL or plain Canvas path for plates?" → Selected: "Plain canvas_path/2, so lazy-loaded plates cannot expire" — one helper call, if the plain path is valid per ADR 0004 and existing tests.
- [Gamut] Q: "How to keep band text undistorted?" → Selected: "Nested SVG" — markup only.
- [Planning] Q: "Any open grey area beyond the UI contract?" → Selected: "No" — the contract resolved all 72 considerations.

### Claude's Discretion
- Internal function-component layout and test file placement.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `lib/fablebook/catalog_components/foundations.ex`, `canvas_path/2` and `canvas_src/2` in `lib/fablebook/book_live.ex`, the canon token reader `lib/fablebook/canon/tokens.ex`.

### Established Patterns
- Server-rendered HEEx, SVG presentation attributes for canon colors, no inline styles, chrome CSS in `assets/css/fablebook.css` shipped to `priv/static` with a drift check.

### Integration Points
- `foundation_sections("foundations")` in `book_live.ex`; `hosts/operator` catalog and browser tests; `bin/verify_operator_host`, `bin/verify_e2e`.

</code_context>

<specifics>
## Specific Ideas

Gamut with proportions, not equal swatches; a look book of real Scenarios; token values as quiet captions.

</specifics>

<deferred>
## Deferred Ideas

None.

</deferred>
