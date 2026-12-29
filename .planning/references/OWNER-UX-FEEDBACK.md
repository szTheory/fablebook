# Owner UX feedback ledger

This is a short, reusable checklist distilled from direct owner feedback. The dated sources remain authoritative: [INT-20261121-02](../intent/sources/2026-11-21-02-ui-catalog-hierarchy-and-feedback-loop.md), [INT-20261122-01](../intent/sources/2026-11-22-01-navigation-language-and-multiscale-coverage.md), [INT-20261122-04](../intent/sources/2026-11-22-04-sidebar-scenarios-and-quiet-canvas.md), [the 2026-11-25 Journey review correction](../intent/sources/2026-11-25-01-restore-book-journey-navigation.md), [the 2026-11-25 regression-prevention direction](../intent/sources/2026-11-25-02-prevent-reviewed-ui-regressions.md), and [the 2026-11-25 Canvas/status correction](../intent/sources/2026-11-25-03-quiet-canvas-status.md). Update this ledger when feedback reveals a durable pattern; do not turn one-off preferences into product rules.

## Resuming reviewed UI

- On resumed or post-OpenGSD UI work, reconcile the latest owner-reviewed live behavior with the active checkout, UI-SPEC and plan before implementation. New owner corrections supersede stale plan language; previously working navigation and visual cues become explicit regression checks.
- A local preview is ready only after confirming the listener belongs to the intended checkout and the requested route renders in a browser from that running server. Keep the server in a persistent session; a one-time HTTP response from a process that is about to exit is not a ready preview.
- Keep browser captures local and out of public PRs unless the owner explicitly asks to publish them.

## Product language

- Call the product surface the **UI catalog**. Fablebook is a UI catalog for Phoenix LiveView. Do not use “workbench” as user-facing copy.
- A **Book** is one adopter-defined catalog. **Books** is the navigation label for the collection of available Books. Do not label that collection “Catalog.”
- The runtime `Fablebook.Catalog` is the resolved contents of one Book. In product copy, call that one catalog the Book or its contents; do not imply a second nested Catalog.
- Keep Book, Story, Scenario and Canvas distinct, and check every user-facing label against [GLOSSARY.md](../../GLOSSARY.md) and the pinned Fablebook source. Do not invent a second meaning for an existing product term.
- A Storybook “story” is a rendered component state, not an agile “user story.” Use Fablebook’s **Journey** for a real ordered job across screens; reserve **Story** for the component catalog entry defined in the Fablebook glossary. In a Journey tree, show the group title and label its child list **Scenarios**, without a bare “Story” label. Do not expose an implementation module name as user-facing taxonomy when it misdescribes the content.
- Reuse community structure terms when they fit: sidebar tree, breadcrumb, Canvas, and linked Scenario navigation. Keep product-specific terms where the underlying object differs; “component explorer” is a useful category comparison, not a replacement name for Fablebook's broader UI catalog.

## Information hierarchy and flow

- Prefer familiar, proven navigation when there is no concrete user benefit to a new pattern: a persistent left sidebar for the catalog tree, with the selected UI in the main Canvas. Keep desktop navigation visible before JavaScript runs and reserve the Browse control for narrow layouts.
- Show the useful content immediately. With one available Book, the local UI should open on its first inspectable screen instead of making the user pass through a one-card index first.
- Make the hierarchy legible at a glance: Book → Journey → Scenarios → Scenario, with the selected item and its Canvas easy to identify. Selecting a Journey opens its Scenario overview in the main panel; preserve stable direct links.
- Put the Book → Journey → Scenario location in the main-panel breadcrumb. Link the Book and Journey parents to their overviews, mark the current Scenario as the final item, and offer sibling Scenario links near the breadcrumb.
- Before implementation, state the primary user flow and job to be done. The current developer job is: “When I open a local UI example, I want to browse its structure in a familiar sidebar and see the selected screen in the main Canvas, so I can understand and inspect what the catalog contains.” This is a derived summary, not a new owner quote.

## Fablebook UI design

- Use neutral Fablebook chrome by default. A Book can supply its own palette and typography for the catalog. Keep the application design system inside the Canvas. Gilt remains in the approved logo/ribbon use only.
- Familiarity and precision matter more than novelty on an operating surface. Avoid filler text, extra navigation, and styling that could belong to any generated dashboard. Journey overview Scenario cards are direct navigation for a selected Journey, not a generic Book index. Keep the active sidebar bookmark marker visible.
- Keep source provenance reviewable in authored data and checks, but keep raw file paths and JSON Pointer dumps out of the user-facing Scenario unless they help someone inspect or act.
- The embedded Scenario makes its Canvas context clear. Do not add a redundant visible “Canvas” heading; keep transient loading/readiness announcements available to assistive technology through a visually hidden polite live region, and show actual failure guidance.
- Treat the selected Canvas color scheme as a future Global, not the Fablebook chrome Appearance or the Book's Theme. Record a request for System/Light/Dark selection, but honor active phase limits on Controls and URL overrides.
- Be explicit about coverage: a first screen-level Book is not a component catalog. Future work should expose the Primitive → Pattern → Area → Screen ladder and relevant happy, error, boundary and other state classes without fabricating unsupported examples.
- Use the Impeccable skill for hierarchy, copy, layout, responsive behavior and rendered-result review. Treat its findings as design evidence; do not use detector suppressions to avoid fixing a real issue.

## Pre-presentation adversarial pass

Before showing UI work to the owner, check:

1. Can a new user tell what Fablebook is, what the current Book is, what is selected, and where the actual UI is rendered?
2. Does the first viewport let them inspect useful content without an unnecessary catalog-to-Book detour?
3. Does navigation follow the product terms and hierarchy in the glossary, brand book and active scope? Is each breadcrumb either a useful link or plain text, can the Journey overview reach every Scenario, and is the active sidebar item obvious?
4. Does the catalog follow the selected Book branding and preserve the Canvas design system?
5. Do keyboard order, focus, responsive layout, long labels, empty/error states and citations remain clear?

Capture the actual rendered result at representative widths. Keep a new or changed visual baseline unaccepted until the owner reviews it, and ask for that judgment only after the objective work is complete.

## Demo content fidelity

Owner feedback on the Logistify demo (INT-20261223-10, INT-20261223-11) keeps landing in six classes. Treat each as a check, not a one-off fix:

1. **Scaffolding leaks.** Internal bookkeeping printed on a screen: "Illustrative actions", "Illustrative: Reassign", "Not provided in source", "source-backed", "assumed", "proposal". A rendered screen shows product words or values from the sample records, never Fablebook's own notes about them.
2. **Status without semantics.** A status word with no tone. The twin's `status-words` rule is the only way a status renders: Failed is a Bad chip, Delayed a Warn chip, Delivered an Ok chip, the rest neutral.
3. **One entity, many truths.** The same shipment, driver or stop shown with different labels, time formats, weights or counts on different screens. Derive display strings from the records once and assert they match across the board, the detail and the driver app.
4. **Fake volumes.** Two rows behind "12 selected", one row behind a page that claims 1,284. A screen's visible rows must agree with every count it prints.
5. **Controls that overclaim.** Viewport buttons for sizes a screen does not support; a theme picker that stops at the Canvas edge; a device marker that omits supported widths.
6. **Layout edges that cut content.** Fixed heights and outer borders that end a screen part way down. A screen fills the Canvas; the Canvas never clips it mid-flow.

## Feedback history

| Date | Source | Reusable lesson | Applied to |
|---|---|---|---|
| 2026-11-21 | [INT-20261121-02](../intent/sources/2026-11-21-02-ui-catalog-hierarchy-and-feedback-loop.md) | Use a sidebar-to-Canvas hierarchy; distinguish the Fablebook UI catalog from the Books collection and each Book catalog; preserve reusable feedback as a pre-presentation review. | Phase 8 local operator UI and vocabulary; future UI planning checklist. |
| 2026-11-22 | [INT-20261122-01](../intent/sources/2026-11-22-01-navigation-language-and-multiscale-coverage.md) | Make the full breadcrumb and sibling Scenario navigation work; call the authored cross-screen job a Journey, not a user story; keep Canvas color scheme and tier coverage visible as future requirements. | Phase 8 local UI refinement; future Globals and multiscale Book planning. |
| 2026-11-22 | [INT-20261122-04](../intent/sources/2026-11-22-04-sidebar-scenarios-and-quiet-canvas.md) | Label the Scenario child list in the Journey tree; preserve source traceability without rendering raw pointer lists in the Canvas. | Phase 8 local operator UI and future source-backed Book presentation. |
| 2026-11-25 | [Journey review correction](../intent/sources/2026-11-25-01-restore-book-journey-navigation.md) | A selected Journey opens a main-panel Scenario overview; the Book breadcrumb is plain text; keep the selected bookmark cue and white main/Canvas surfaces. | Phase 8 live review correction. |
| 2026-11-25 | [Regression-prevention direction](../intent/sources/2026-11-25-02-prevent-reviewed-ui-regressions.md) | On resumed UI work, compare active source and contracts with the latest live review; keep working behavior as regression checks and bind preview evidence to the intended checkout. | Project-level UI continuity rule and Phase 8 regression coverage. |
| 2026-11-25 | [Canvas/status correction](../intent/sources/2026-11-25-03-quiet-canvas-status.md) | Drop the redundant visible Canvas heading; keep transient loading/readiness status for assistive technology without a competing visible line, and show actual failure guidance. | Phase 8 live Scenario review. |
| 2026-12-02 | [INT-20261202-01](../intent/sources/2026-12-02-01-catalog-navigation-and-parent-overviews.md) | Order collection navigation from Journeys to Screens, Areas, Patterns and Primitives; use plural headings, collapse navigation on mobile, and let parent Book links open an overview that mirrors the sidebar. Keep Scenario/Journey vocabulary open. | Phase 10 catalog navigation refinement. |
| 2026-12-23 | [Realistic demo data](../intent/sources/2026-12-23-10-realistic-demo-data-and-status-semantics.md), [supported viewports and one theme](../intent/sources/2026-12-23-11-supported-viewports-and-one-theme.md) | Demo screens show product words and record values only; status words carry their chip; one entity keeps one truth across screens; counts match rows; controls and markers state what a screen really supports; screens fill the Canvas. | Phase 31 owner review; the operator Book's console, driver screens, toolbar, appearance picker and platform markers. |
| 2026-12-24 | [Device icons and stepping](../intent/sources/2026-12-24-01-device-icons-and-stepping.md) | Show every supported device in the sidebar, keep breadcrumbs focused on navigation, and pair viewport labels with icons. Fill uses four outward arrows. Keep both scenario arrows visible and disable unavailable directions. | Phase 31 Logistify review and Phase 32 toolbar planning. |
| 2026-12-24 | [Domain language](../intent/sources/2026-12-24-02-domain-language.md) | When a page contains one list, let the page title introduce it directly. | Phase 31 Domain language. |
| 2026-12-24 | [Book artwork and navigation](../intent/sources/2026-12-24-03-book-artwork-and-navigation.md) | Pair terms with meaningful icons and reserve space for missing artwork. Use persona portraits, keep Scenario lists on jobs and reflect the current Journey step in the sidebar. Keep the appearance picker compact. | Phase 31 review. |
| 2026-12-24 | [White-label Books](../intent/sources/2026-12-24-04-white-label-books.md) | Let a Book brand its catalog separately from the UI under test. | Logistify catalog palette and typography. |
| 2026-12-24 | [Foundations and dispatch language](../intent/sources/2026-12-24-05-foundations-and-dispatch-language.md) | Use separate pages for Personas, Domain language and Jobs to be done. Group related terms. Show the design choices and examples people need on the page, with source details retained in canon. | Phase 31 review. |
| 2026-12-24 | [Persona tasks and role names](../intent/sources/2026-12-24-07-persona-tasks-and-roles.md) | Show a few linked tasks under each persona. Put names and portraits beside the job, with examples available on demand. Define product roles separately in Domain language. | Phase 31 review. |
| 2026-12-24 | [Journey participants and job flows](../intent/sources/2026-12-24-11-journey-personas-and-job-flows.md) | Show the people involved in each Journey and step. List flows directly under the job, link to the Journey or relevant step, and mark unbuilt work visibly. | Phase 31 review. |
| 2026-12-29 | [Design system noise](../intent/sources/2026-12-29-03-design-system-less-noise.md) | Say each fact once. When a graphic carries the data, annotate the graphic itself; do not add a list underneath that repeats it. | Phase 35 owner review. |
