---
phase: "10"
slug: "story-model-and-catalog"
status: approved
reviewed_at: "2026-12-01T22:33:32Z"
shadcn_initialized: false
preset: none
created: "2026-12-01"
---

# Phase 10 — UI Design Contract

> Contract for extending the existing Fablebook UI catalog with a read-only Components branch and grouped Scenario navigation. The approved Book/Journey/Scenario tree and Canvas remain the visual and interaction baseline.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | none (manual Phoenix LiveView / HEEx styling) |
| Preset | not applicable |
| Component library | none; use the existing server-rendered markup and CSS patterns |
| Icon library | none; retain the official Fablebook mark and CSS bookmark marker, otherwise use text labels |
| Font | Schibsted Grotesk; system monospace for IDs and code |

Use the unchanged Fablebook lockup already served by the host. Keep the catalog chrome calm and neutral; Logistify styling remains inside the same-origin Canvas. The sidebar stays beside the main panel at desktop widths and stacks above it below 768 px. Preserve the existing white main panel and Canvas, the Paper selected/hover tint, and the selected Journey/Scenario's full Ink outline and bookmark-shaped marker. For populated Books, the selected Scenario Canvas is the primary visual anchor; on a Journey overview, its Scenario list is the overview anchor. Do not add a new brand hue, decorative texture, shadow, broad toolbar, general Inspector, command palette, grid, or Journey editor.

This is a manual Phoenix/HEEx system, not a shadcn project. There is no installed component package to enumerate, so this spec intentionally has no Component Inventory section.

### Sources and scope

Pre-populated from Phase 10 decisions D-01–D-07, CORE-04–06, COMPAT-01 and REG-01; the approved Phase 8 UI contract; the Fablebook brand intake and owner UX feedback; the current `hosts/operator/priv/static/assets/app.css` and `lib/fablebook/book_live.ex`; and the Fablebook vocabulary in `GLOSSARY.md`. Phase 8 browser observations are historical, and Phase 9 browser evidence is `not-run`; neither is current visual evidence.

---

## Spacing Scale

Declared values (must be multiples of 4):

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Icon-to-label gaps and compact list gaps |
| sm | 8px | Label gaps and compact row padding |
| md | 16px | Default content padding and narrow-screen page gutters |
| lg | 24px | Sidebar and content section padding |
| xl | 32px | Major content grouping and desktop page padding |
| 2xl | 48px | Large section breaks |
| 3xl | 64px | Page-level breathing room on wide screens |

Exceptions: Navigation links and any interactive fallback controls have a 44px minimum height. Static Unstoried rows may use a 32px dense row only while they remain non-interactive. At 320px and 375px, use 16px outer gutters and let long content wrap. Keep the existing 256px desktop sidebar width and 768px layout breakpoint unless the new inventory requires more vertical scrolling.

---

## Typography

Retain the Phase 8 type scale: the same four catalog sizes and two weights. Do not apply adopter typography to the Fablebook chrome.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Dense metadata, IDs, and tier labels | 13px | 400 | 1.4 |
| Body and navigation | 14px | 400 | 1.5 |
| Section labels and emphasized row titles | 16px | 600 | 1.4 |
| Main-panel title | 22px | 600 | 1.2 |

Use sentence case and tabular numerals where values appear. IDs and code use the system monospace stack. Wrap long tier, Section, component, group, and Scenario labels; never truncate content needed to identify an entry.

---

## Color

Keep the Phase 8 neutral palette. The 60/30/10 allocation uses only existing neutral roles; it does not introduce a chromatic accent.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `#FFFFFF` | Sidebar, main panel, Canvas frame and Canvas document |
| Secondary (30%) | `#F6F4EF` | Catalog ground and hovered or selected row tint |
| Accent (10%) | `#17181C` | Selected-row outline, bookmark marker and visible keyboard focus ring |
| Destructive | `#B42318` | Reserved for destructive actions; none are in this phase |

Keep Hairline `#D9D6CE` for quiet dividers. Ink `#17181C` remains the text color. Accent reserved for: the active Journey/Scenario outline and bookmark marker, plus the visible keyboard-focus outline. Do not use accent on every link or component row. Logistify Signal stays inside the Canvas and is never used as Fablebook status or action color. Pair any status color with visible text.

---

## Copywriting Contract

Use concise, calm, sentence-case English. Keep Fablebook's product terms: Books, Journey, Scenarios, Components, Foundations, Tier, Section, and Unstoried. Do not call a Story an agile user story, call a Scenario a variant, or label the Books collection Catalog.

| Element | Copy |
|---------|------|
| Primary CTA | None. This phase adds navigational links only; existing Scenario links keep their authored titles. |
| Empty state heading | No components are listed for this Book. |
| Empty state body | Add components to the Book's components list to browse them here. |
| Empty Book heading | No Scenarios in this Book yet. |
| Empty Book body | Browse its Components in the sidebar, or add a Scenario to a Story. |
| Empty Journey heading | No Scenarios are declared for this Journey. |
| Empty Journey body | Add a Scenario function to the compiled Story to list it here. |
| ComponentInfo failure with fallback | Component metadata could not be read. Manual controls are shown for this component. |
| ComponentInfo failure without fallback | Component metadata could not be read, and this Book has no fallback declaration for manual controls. |
| Manual control without declared values | No declared values are available for this preview. |
| Destructive confirmation | Not applicable. This phase has no destructive actions. |

For a required attr with no declared candidate, show “Needs a story.” Keep the existing safe unavailable-Scenario message and working return/navigation link unchanged. Do not add copy that implies a fake Scenario, generated value, saved edit, or product action.

---

## Interaction Contract

### Existing navigation and visual contract

- Preserve the persistent Books → Book → Journey → Scenarios tree, its current labels, the Book/Journey/Scenario breadcrumbs, sibling Scenario links, exact direct URLs, and the selected/bookmark cues. The root Book route continues to open its first existing Scenario directly.
- If a valid Book has zero Scenarios across its Journeys, render the defined empty Book heading and body in the main panel on the existing root Book and Book routes. Keep the Book and Components navigation available; this is a useful Book state, not an unavailable route. Preserve first-Scenario routing whenever the Book has at least one Scenario. A stale direct Scenario URL continues to show the existing safe unavailable state and working return/navigation link without crashing or silently redirecting.
- Add a Components branch within the selected Book alongside its existing Journey navigation. Within Components, order entries by Primitive → Pattern → Area → Screen, with product-noun Sections nested under each Tier. Keep Foundations separate from the four Tiers; do not turn it into a fifth Tier or add canon pages in this phase.
- List the Book's declared components in their Tier and Section. Story-backed components continue to use the existing Scenario navigation; Unstoried is reserved for components without a Story.
- Tier, Section, and Scenario-group labels are non-routing headings. Keep groups inside the current Journey/Story view. Each Scenario stays an individual link with its stable module/function identity and URL; moving it between groups does not change the URL. Ungrouped Scenarios remain in the same list.
- Hide empty Tier and Section headings. When the Book has no listed components, show the defined empty state under Components rather than an empty scaffold of all four Tiers. Keep the same grouping and ordering at zero, one, or many entries.
- In the normal successful-metadata state, Unstoried components appear inline in their Tier/Section group as read-only labels, not links or controls, and have no detail route. For each required attr, show only the first declared candidate in this order: `default`, then `examples`, then `values`. If a required attr has no candidate, label the component “Needs a story”; never invent a value, render a sample or fabricated Scenario, or add a general editor, Inspector, or editable control surface.
- A successful metadata read with no declared attr candidate is the normal “Needs a story” state. A `ComponentInfo` reflection failure is a separate degraded state required by COMPAT-01 / ADR 0008: show the error banner only on the affected component entry and expose the manual-controls fallback inline there only when the Book has an explicit fallback declaration for that component. The Book declaration supplies each control's accessible label, control type, and candidate values. For example, an illustrative Book-owned fallback for `DemoComponents.StatusBadge` declares `tone` with the accessible label “Status badge tone,” a native `select`, and the candidates “Neutral” and “Warning”; choosing either candidate updates only that component's transient in-memory preview. If a declared control has no candidate values, show “No declared values are available for this preview.” and render no input. Do not persist preview values, put them in the URL, or emit them to telemetry. If the affected component has no fallback declaration, show the defined no-fallback error copy and no controls; do not crash. Announce the error to assistive technology. Never show these controls on normal Unstoried rows or turn the failure-only fallback into a general editor, Inspector, detail screen, or Scenario.
- If a host reload removes the selected Scenario, retain its stable URL and render the existing safe unavailable state; do not crash or silently redirect. Preserve the rest of the Book and its available navigation.
- Canvas and fixed bundle continue to use the shared renderer and retain parity, deterministic output, redaction, containment, selector bounds, visible Canvas failure guidance, and production exclusion. The new Components branch remains in the development/test UI catalog.

### Input, focus, responsiveness, and motion

- Use nested semantic lists and labeled navigation; do not use `role="tree"`. Scenario links retain `aria-current="page"`. Group headings and static Unstoried rows are not focus stops.
- All links and fallback controls work with Tab, Shift+Tab, Enter, and Space where appropriate. Keep the existing visible 2px Ink focus outline with 4px offset, unobscured by sticky UI. Do not add single-key shortcuts or icon-only actions.
- At 320px and 375px, stack the sidebar above the main panel, keep all navigation available, and wrap long labels. At 768px and 1280px, keep the sidebar beside the main panel. No page-level horizontal overflow; all content remains available at 200% text zoom. Keep large inventories vertically reachable without clipping, including failure-only fallback controls.
- Keep the existing 120ms ease-out hover/selection transition and instant Scenario navigation. Respect `prefers-reduced-motion`; do not animate the Canvas itself.
- Preserve the existing visually hidden polite status region for transient Canvas readiness and keep genuine Canvas failure guidance visible. Do not add a redundant visible Canvas heading.
- The new sidebar branch changes navigation and presentation, so execution must plan a fresh local browser review at narrow and desktop widths. Verify the metadata/navigation hierarchy, visual anchors, keyboard/focus behavior, and long-content layout. This spec does not claim that review has run.

---

## UI Considerations

Applicable state considerations resolved: 19 explicit, 3 backstop, 0 unresolved (22 surfaced across five classified UI elements).

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | catalog-list | ✅ resolved | With no Components, no Scenarios anywhere in a valid Book, or no Scenarios in a Journey, render the matching exact heading and body from the Copywriting Contract. Do not create a placeholder link. |
| loading | catalog-list | ✅ resolved | Build the compiled Catalog synchronously for the first LiveView response. Show no list skeleton or spinner; keep the existing Canvas readiness message in the visually hidden polite status region. |
| error | catalog-list | ✅ resolved | On ComponentInfo reflection failure, show the affected component's defined error banner and only its explicit Book-owned fallback controls. For a stale selected Scenario, preserve its URL and show the existing unavailable state and working return link. |
| populated | catalog-list | ✅ resolved | Show components under Tier → Section with Foundations separate; keep Story-backed Scenarios in the delivered navigation and render group names as headings around stable Scenario links. |
| partial | catalog-list | ✅ resolved | Show only declared candidates in `default` → `examples` → `values` order. If a required attr has none, mark the component “Needs a story”; never infer missing data. |
| overflow | catalog-list | 🧪 backstop | Keep every entry reachable by vertical scrolling and wrap long labels without page-level horizontal overflow. Verify at 320px, 375px, 768px, 1280px, and 200% text zoom in the fresh local browser review. |
| zero-one-many | catalog-list | ✅ resolved | At zero, use the defined empty states; at one, retain Tier/Section context; at many, preserve grouping and allow vertical scrolling. Group membership never changes Scenario identity or routing. |
| loading | scenario-navigation | ✅ resolved | Render navigation from the compiled Catalog in the first server response; do not add a loading state to static navigation. |
| error | scenario-navigation | ✅ resolved | When reload removes the selected Scenario, retain its URL and show the existing safe unavailable state without redirecting or crashing. |
| overflow | scenario-navigation | 🧪 backstop | Keep navigation vertically reachable and free of clipping at desktop and narrow widths. Verify keyboard focus and scroll behavior in the fresh local browser review. |
| long-text | scenario-navigation | ✅ resolved | Wrap full Book, Journey, group, and Scenario labels; do not truncate the names needed to identify a route. |
| empty | reflection-fallback-form | ✅ resolved | If a reflection failure has no Book-owned fallback declaration, show the defined no-fallback message and no controls; do not crash. |
| loading | reflection-fallback-form | ✅ resolved | Render fallback controls from the Book declaration with the first response; options are already declared, so show no async spinner. |
| error | reflection-fallback-form | ✅ resolved | Show the defined banner only for the affected component when `ComponentInfo` reflection fails. Keep the existing Canvas failure guidance separate and visible. |
| partial | reflection-fallback-form | ✅ resolved | Use only Book-declared labels, types, and candidates. A control with no candidates shows “No declared values are available for this preview.” and renders no input. |
| long-text | reflection-fallback-form | ✅ resolved | Keep accessible labels and option names complete. Wrap nearby labels and helper copy; do not clip or truncate content. |
| empty | scenario-canvas | ✅ resolved | When a valid Book has no Scenarios, show the Book-level empty state rather than a blank Canvas. |
| loading | scenario-canvas | ✅ resolved | Use the existing visually hidden polite readiness status; add no visible spinner or delay to Canvas navigation. |
| error | scenario-canvas | ✅ resolved | Keep the existing visible Canvas failure guidance and working recovery path; do not fabricate Canvas output. |
| populated | scenario-canvas | ✅ resolved | Render the selected Scenario through the existing shared renderer in Canvas and fixed bundle with their current parity. |
| overflow | empty-book-copy | 🧪 backstop | Let empty-state copy reflow without horizontal overflow or clipping at 320px/375px and 200% text zoom; verify in the fresh local browser review. |
| long-text | empty-book-copy | ✅ resolved | Wrap Book-level empty-state copy within the main panel and preserve its complete guidance. |

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| Not applicable | None | No shadcn or third-party component registry is used. |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: FLAG — retain Phase 8's accepted 13px metadata / 14px body scale; verify legibility during fresh browser review.
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved — 2026-12-01T22:33:32Z
