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

### Decided autonomously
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
