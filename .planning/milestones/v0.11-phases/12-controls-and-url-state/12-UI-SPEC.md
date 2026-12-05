---
phase: "12"
slug: "controls-and-url-state"
status: approved
shadcn_initialized: false
preset: none
created: "2026-12-04"
---

# Phase 12 — UI Design Contract

> Visual and interaction contract for compiled Scenario controls and URL state. The existing catalog shell and Canvas remain the primary surface.

## Design System

| Property | Value |
|----------|-------|
| Tool | none (manual Phoenix LiveView / HEEx styling) |
| Preset | not applicable |
| Component library | none; use existing server-rendered markup and CSS patterns |
| Icon library | none; use text labels and native controls |
| Font | Schibsted Grotesk; system monospace for IDs and generated Elixir text |

Keep the existing neutral catalog shell, sidebar, selected Scenario cues and Canvas. Add only the selected Scenario's `Inspector` with one `Attrs` section in the single-Scenario Playground. Do not add Inspector tabs, a general control framework, a broad toolbar, or controls to Unstoried component rows or reflection-failure fallbacks. The adopter's application styles and colors stay inside the Canvas.

The inspector follows the existing layout contract: at 1280 px and wider it sits beside the Canvas; from 768 px through 1279 px it becomes a drawer beneath the Canvas; below 768 px it is a bottom sheet opened by a visible `Attrs` button. Keep the selected Scenario and Canvas usable if the sheet is closed. For Screen-tier subjects, the inspector starts collapsed. Do not introduce icon-only actions.

This is a manual Phoenix/HEEx system, not a shadcn project. No installed component package exists to enumerate, so omit the Component Inventory section.

### Sources and scope

Pre-populated from Phase 12 decisions D-01–D-07, Phase 10's approved UI contract and the current operator-host CSS. Reuse the existing 256 px desktop sidebar, 768 px breakpoint, 120 ms ease-out hover/selection transition, 44 px control targets, 2 px Ink focus outline with 4 px offset, neutral palette and Schibsted Grotesk. The brand source remains staged and unapplied; this phase does not apply brand assets or colors.

## Spacing Scale

Declared values (must be multiples of 4):

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Label-to-control and inline status gaps |
| sm | 8px | Control row gaps and compact row padding |
| md | 16px | Attrs panel padding and narrow-screen gutters |
| lg | 24px | Inspector sections and Canvas-to-panel gap |
| xl | 32px | Main content grouping |
| 2xl | 48px | Major section breaks |
| 3xl | 64px | Page-level breathing room on wide screens |

Exceptions: Every interactive control, disclosure and action has a 44 px minimum target. No additional spacing values are introduced.

## Typography

Use the existing Schibsted Grotesk face and weights 400 and 600. New controls use these four sizes; existing shell headings retain the Phase 10 contract.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Error text and metadata | 13px | 400 | 1.4 |
| Body, input values and button labels | 14px | 400 | 1.5 |
| Attrs heading and field labels | 16px | 600 | 1.4 |
| Scenario page heading | 24px | 600 | 1.2 |

Use sentence case, tabular numerals for numeric values, and the system monospace stack for IDs and generated code. Wrap long labels and values; do not truncate text needed to identify an attr or preset.

## Color

Keep the approved neutral 60/30/10 allocation; the Canvas owns the rendered product colors.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | `#FFFFFF` | Main panel, Canvas and Inspector surface |
| Secondary (30%) | `#F6F4EF` | Catalog ground, hover and selected-row tint |
| Accent (10%) | `#17181C` | Active outline, bookmark marker, visible keyboard focus and the primary `Copy as scenario` action; keep quiet control borders Hairline and do not apply Ink to every control |
| Destructive | `#B42318` | Destructive actions only; none are added in this phase |

Keep Hairline `#D9D6CE` for quiet dividers and Ink `#17181C` for text. Accent is reserved for active selection, visible focus and the primary action; do not apply it to every control. Invalid fields show explicit inline error text and `aria-invalid`; do not rely on color alone. Do not introduce gilt or adopter palette colors into catalog chrome.

## Copywriting Contract

Use concise, calm, sentence-case English. Preserve Book, Story, Scenario, Attrs, Override, Control, Preset, Playground and Canvas meanings. Buttons start with a verb. Do not use “workbench” in user-facing copy; do not use “situation,” “variant,” or “variation.”

| Element | Copy |
|---------|------|
| Primary CTA | Copy as scenario |
| Empty attrs heading | This Scenario has no editable attrs. |
| Empty attrs body | Select a Scenario with declared attrs to edit them here. |
| Invalid typed value | Enter a valid value for this attr. |
| Invalid URL override | Overrides could not be loaded. The base Scenario is shown. Restore the Scenario to clear the invalid overrides. |
| Recovery action | Restore scenario |
| Clipboard success | Copied |
| Clipboard failure | Could not copy the Scenario text. Select and copy it from the displayed code. |
| Destructive confirmation | Not applicable. Restore scenario clears temporary overrides and remains recoverable with Back. |

Show `Edited` in the existing outlined chip style whenever accepted overrides differ from the compiled Scenario. `Copy as scenario` creates Draft Scenario Elixir with the accepted override values and a TODO `desc` describing the case. Show clipboard feedback only for the copy action; do not toast for live edits.

## Interaction Contract

### Scenario Attrs

- Show the Attrs controls only for the selected compiled Scenario in the single-Scenario Playground. Derive fields from its trusted compiled declarations: boolean checkbox, integer/float/string text input, select for declared `values:`, and compiled preset selection for complex attrs. Every input has a persistent visible label; placeholders never replace labels.
- Use text inputs for typed numeric values so invalid text remains visible while validation is shown; use numeric `inputmode` hints where supported. Keep each control at least 44 px high and preserve the existing 2 px Ink focus outline with 4 px offset.
- Apply each valid edit to the Canvas and URL immediately. Keep an `Edited` chip and `Restore scenario` action while valid overrides are present. Restore returns to the compiled base values and creates its own browser history step.
- When a typed value is invalid, retain the exact entered text in its control and show the inline message from the Copywriting Contract, associated by `aria-describedby` and `aria-invalid="true"`. Keep the Canvas and URL at their last valid values. Clear the inline error when corrected; then apply the new accepted value.
- If there are no editable attrs, show the defined empty heading and body in the Attrs section. Never turn Unstoried rows or the reflection-failure fallback into editable Scenario controls.

### URL, history and recovery

- The selected Scenario and valid view state remain represented by the canonical path and query keys: `o`, `vw`, `frame`, `scheme`, `theme`, `direction`, `dir`, `locale`, `motion`, `zoom`, `twin` and `check`. Reload reproduces the selected Scenario, accepted overrides and global settings.
- A rapid text-entry burst creates one browser Back step: the first accepted value pushes a URL entry and later accepted values in that same burst replace it. The existing input debounce cadence bounds updates; blur closes the burst. Select, toggle, preset and Restore actions each push their own step. Back and Forward restore the exact valid URL state and matching controls/Canvas.
- For malformed or over-2-KiB `o`, keep the selected Scenario open at its compiled base values, apply none of the overrides, and keep the bad override visible in the URL until the user selects `Restore scenario`. Show the inline URL error and do not redirect, partially apply values, or silently remove the bad value. Restore clears the invalid override and creates a history entry.
- Preserve normal links, focus order, keyboard operation and the existing visually hidden polite Canvas readiness status. Keep actual Canvas failures visible. Never render request text as markup.

### Copy as scenario

- `Copy as scenario` serializes only accepted typed values or compiled presets into a fixed safe Draft Scenario source form. Do not include invalid draft text. If any field has an invalid draft, disable the copy action and show “Correct the invalid attr before copying the Scenario.”
- On successful clipboard write, show the existing clipboard feedback text `Copied`. On clipboard failure, expose the generated code in a selectable, labelled code block and show the defined failure copy. Do not write generated text to disk or evaluate it.

### Responsive layout and motion

- Preserve the existing 256 px desktop sidebar and 768 px navigation breakpoint. The desktop Inspector uses the main panel's right side at 1280 px and wider; at 768–1279 px it becomes a drawer below the Canvas; below 768 px the visible `Attrs` button opens it as a bottom sheet. Keep all controls reachable without horizontal page overflow at 320 px, 375 px and 200% text zoom.
- Use nested semantic sections and labelled inputs; do not use `role="tree"`. Keep keyboard focus visible and unobscured. The `Attrs` disclosure is text-labelled and works with keyboard activation. Announce validation and URL errors to assistive technology without moving focus from the edited control.
- Reuse the existing 120 ms ease-out hover/selection transition. Respect `prefers-reduced-motion`; never animate the Canvas itself.

## UI Considerations

The state probe classified E1 as `form`; E2 as `nav`, `interactive-control` and `static-content`; E3 as `interactive-control` and `static-content`; and E4 as `list-collection`, `nav`, `static-content` and `media`. The owner confirmed the Canvas `media` classification ([INT-20261204-05](../../../intent/sources/2026-12-04-05-phase-12-canvas-media.md)). All 21 applicable considerations are resolved or dismissed with a reason.

| Surface | State | Resolution |
|---------|-------|------------|
| E1 — Scenario Attrs form | Empty (resolved, explicit) | With no editable attrs, show “This Scenario has no editable attrs.” and “Select a Scenario with declared attrs to edit them here.” Keep the selected Scenario and Canvas available. |
| E1 — Scenario Attrs form | Loading (dismissed) | Controls use already-compiled metadata and accepted edits apply synchronously; this phase adds no separate form loading state. |
| E1 — Scenario Attrs form | Error (resolved, explicit) | Keep an invalid typed draft visible with its associated inline error and `aria-invalid`; keep Canvas and URL at the last accepted value until correction. |
| E1 — Scenario Attrs form | Partial (resolved, explicit) | Render every declared attr; valid accepted overrides may coexist with base values, while invalid drafts stay separate and never become accepted values. |
| E1 — Scenario Attrs form | Long text (resolved, backstop) | `{ statement: "Long attr labels and values remain readable without truncation at narrow widths and 200% text zoom.", verification: backstop }` |
| E2 — Inspector navigation, controls and URL recovery | Loading (dismissed) | URL settings and same-LiveView patches are local and synchronous; this phase adds no navigation loading state. |
| E2 — Inspector navigation, controls and URL recovery | Error (resolved, explicit) | For malformed or oversized `o`, reject the entire override set, keep the compiled base Scenario open, show the typed recovery message and Restore action, and retain the bad URL until Restore. |
| E2 — Inspector navigation, controls and URL recovery | Overflow (resolved, backstop) | `{ statement: "At 320px and 200% text zoom, Inspector controls and navigation remain reachable without horizontal page overflow.", verification: backstop }` |
| E2 — Inspector navigation, controls and URL recovery | Long text (resolved, backstop) | `{ statement: "Long setting labels and values wrap without truncating attr names or accessible labels.", verification: backstop }` |
| E3 — Copy as scenario action and code block | Loading (dismissed) | Copy has no remote data dependency; only the existing success or failure feedback is shown after the clipboard operation. |
| E3 — Copy as scenario action and code block | Error (resolved, explicit) | On clipboard failure, expose the generated source in a labelled selectable code block and show the defined failure copy; never write the source to disk or evaluate it. |
| E3 — Copy as scenario action and code block | Overflow (resolved, backstop) | `{ statement: "Long generated source remains selectable in its labelled code block and wraps or scrolls within the block without widening the page.", verification: backstop }` |
| E3 — Copy as scenario action and code block | Long text (resolved, backstop) | `{ statement: "Long generated source and string values remain readable and selectable without truncating the copy result.", verification: backstop }` |
| E4 — Catalog list and selected Scenario Canvas, including media | Empty (resolved, explicit) | With no editable attrs, show the approved empty-state copy; absent media does not hide the selected Scenario, Inspector, or Canvas. |
| E4 — Catalog list and selected Scenario Canvas, including media | Loading (resolved, explicit) | Retain the existing visually hidden polite Canvas readiness status; do not add loading UI to catalog navigation, controls, or URL patches. |
| E4 — Catalog list and selected Scenario Canvas, including media | Error (resolved, explicit) | Keep actual Canvas failures visible; malformed or oversized URL overrides keep the base Scenario visible with the inline recovery error. |
| E4 — Catalog list and selected Scenario Canvas, including media | Populated (resolved, explicit) | The selected Scenario Canvas reflects accepted typed overrides and global view settings; reload, Back, and Forward restore the same valid state. |
| E4 — Catalog list and selected Scenario Canvas, including media | Partial (resolved, explicit) | Render only the compiled declarations; mark accepted overrides as Edited and keep invalid draft text separate from the last valid Canvas state. |
| E4 — Catalog list and selected Scenario Canvas, including media | Overflow (resolved, backstop) | `{ statement: "At 320px, 375px, and 200% text zoom, the Inspector scrolls as needed and the page has no horizontal overflow.", verification: backstop }` |
| E4 — Catalog list and selected Scenario Canvas, including media | Zero, one or many (resolved, backstop) | `{ statement: "Zero editable attrs shows the empty state; one or many attrs render one labelled control per declaration and preserve the selected Scenario identity.", verification: backstop }` |
| E4 — Catalog list and selected Scenario Canvas, including media | Long text (resolved, backstop) | `{ statement: "Long attr labels, values, and generated source remain readable and selectable without truncation or page overflow.", verification: backstop }` |

The labelled code block wraps lines or scrolls within its own container. It does not widen the page or truncate generated source.

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| Not applicable | None | No shadcn or third-party component registry is used |

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [ ] Dimension 4 Typography: FLAG — Phase 10's 13px metadata and 14px body sizes are close; confirm legibility during browser review.
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved 2026-12-04 — 6 PASS, 1 non-blocking FLAG.
