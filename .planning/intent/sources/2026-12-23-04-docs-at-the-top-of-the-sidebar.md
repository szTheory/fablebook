---
id: INT-20261223-04
date: 2026-12-23
source: Owner message during the phase 31 owner review, refining the Docs request (INT-20261223-01)
captured_by: Claude
context: The owner specified the sidebar information architecture and where Docs sits relative to the tier groups.
---

# Owner direction: Docs at the top of the sidebar, above user flows

> "can we show Docs as a top level nav in the sidebar at top above user flows (which is above screens which is then above areas which is then above patterns which i sthen above primtives) and it shows the user-facing domain language as first item and user flows jobs to be done as second item..."

Sidebar order, top to bottom:

1. **Docs** (top-level nav)
   - User-facing domain language — first item
   - User flows / jobs-to-be-done — second item
2. User flows (the Journeys group)
3. Screens
4. Areas
5. Patterns
6. Primitives

The tier order Screens → Areas → Patterns → Primitives already matches the current `@tiers` order in `lib/fablebook/catalog_components.ex`; the change is the new Docs group above the Journeys group and its two pages. The Docs content renders from the machine-readable canon source (INT-20261223-01), not duplicated prose.
