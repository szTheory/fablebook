# 0013. UI catalog UX

**Status:** Accepted · **Cites:** INT-20261028-01, INT-20261028-04 · **Detail:** `docs/research/UX-DESIGN.md`

## Decision
- **Layout:** three panes (sidebar, canvas, inspector). The inspector sits on the right at 1280 px and wider, becomes a bottom drawer from 768 to 1279 px, and a bottom sheet below 768 px. The toolbar belongs to the canvas, and **every tool shows its current value as text**. A tool appears only when it can change the render.
- **Story view:** a story opens on **All scenarios** (a grid). Each tile shows the situation line, a check status, and a scenario-scoped Copy for LLM action. **The story header is the docs**: description, Reference (attrs and slots), then the grid. There is no separate Docs mode.
- **Commands:**
  - ⌘K palette covering stories, scenarios, pages, canon entries and commands.
  - `/` filters the sidebar.
  - The keyboard map is in UX-DESIGN.md. Single-key shortcuts can be turned off and are suspended while focus is in the preview.
- **URLs:** all state lives in the URL, so a "Copy finding link" reproduces exactly.
- **Narrow screens:** below 768 px the workbench becomes Mobile layout. A QR "Show on phone" action has an honest unavailable state.
- **Appearance:** workbench Appearance (System, Light, Dark) is a separate setting from the preview Theme.
- **Visual system:** ink-on-neutral chrome with no brand hue, system fonts, and `fb-` tokens in OKLCH. Light and dark are designed separately, with `prefers-contrast` and `forced-colors` support. Two density modes. 120 ms and 180 ms motion, and the workbench never animates the canvas (the subject's own motion always plays).
- **CSS:** Tailwind v4 with `source(none)` and the default namespaces reset. **No daisyUI in the chrome.** Heroicons are vendored.
- **Accessibility:** WCAG 2.2 AA for the chrome itself, and the chrome passes its own sweep at 320 px.

## Won't build (1.0)
An addon marketplace, white-labelling, an MDX format, saving playground edits to disk, auto-permutation grids, inline mode, comments, a hosted VRT service, Figma sync, an interaction recorder, localized chrome, or MCP.

## Amendments (grilling, 2026-10-28)
- **Compare** mode: renditions side by side that differ in exactly one respect (a global, a theme or direction, or a revision against main), at any tier. (INT-20261028-10)
- **To review** page (the review queue): a sidebar count badge, no pop-ups. (INT-20261028-09)
- **Device frames:** none, phone, tablet, laptop or desktop. Generic outlines. Phone and tablet show safe areas and standalone (PWA) display. **Export image** writes framed PNGs. (INT-20261028-14)
- **Motion panel** (ADR 0025); **Isolate** mode (`F`); **Mobile layout** below 768 px.
- Sidebar order: To review · Foundations · Primitives · Patterns · Areas · Screens · Journeys · Pages · Unstoried.

## Product-language amendment (2026-11-21)

[INT-20261111-06](../../.planning/intent/sources/2026-11-11-06-fablebook-brand-intake.md) settled “UI catalog” as the product and interface name and says never to call it “workbench.” [INT-20261121-02](../../.planning/intent/sources/2026-11-21-02-ui-catalog-hierarchy-and-feedback-loop.md) reaffirms that choice and clarifies that a Book is one adopter-defined catalog while “Books” labels the collection in the UI. Use those terms in user-facing copy. This amendment changes labels and hierarchy language only; the broader layout and interaction decisions above remain the long-term product direction. Phase 8 still implements only its approved minimal subset.

## December 24, 2026 amendment

[Owner direction](../../.planning/intent/sources/2026-12-24-04-white-label-books.md) supersedes the exclusion of white-labelling. Neutral styling remains the default. A trusted Book may declare a root-relative `catalog_stylesheet` for the catalog, with rules scoped to its Book ID. The Canvas does not load it. The Book can also map persona IDs to illustration components and term IDs to SVG paths. Logistify uses these options for its catalog palette, typography and artwork.
