# Phase 29: Foundations, cheap checks and operator browser harness - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-21
**Phase:** 29-foundations-cheap-checks-and-operator-browser-harness
**Areas discussed:** Foundations surface, Role-backed CSS and conformance, Cheap canon checks, Operator browser harness

---

## Foundations surface

| Option | Description | Selected |
|--------|-------------|----------|
| New `?view=foundations` | Library-owned book-level view beside Overview and Journeys, driven by `catalog.canon`; one new URL contract | ✓ |
| A Story in the operator Book | Host-owned Scenarios reusing the screen route; canon knowledge becomes Logistify-specific content | |
| Separate `/foundations` route | Standalone path outside the `?view=` convention; a second routing shape to keep canonical | |

**User's choice:** New `?view=foundations`.
**Notes:** Classified hard to reverse because the query shape is a public URL contract. Reversibility recorded as `costly` in CONTEXT.md.

| Option | Description | Selected |
|--------|-------------|----------|
| Show the link with an empty state | Discoverable everywhere; the page explains how to add a canon | |
| Hide the link entirely | Honest navigation; invisible until a canon exists | |
| You decide | Delegated to Claude's discretion | ✓ |

**User's choice:** You decide.
**Notes:** Recorded under Claude's Discretion: hide the link for canon-less Books, and fall back to the overview for a direct URL.

---

## Role-backed CSS and conformance

| Option | Description | Selected |
|--------|-------------|----------|
| Keep hand-authored `app.css`, validate it | The declaration blocks stay the single layer; tests prove every literal is canon-declared | ✓ |
| Generate `app.css` from the canon | A build step and drift check, like the chrome assets | |
| Runtime injection from the LiveView | Values resolved per request | |

**User's choice:** None — decided autonomously; generation is additive behind the same conformance test.

---

## Cheap canon checks

| Option | Description | Selected |
|--------|-------------|----------|
| Root lane for pure canon, host suite for rendered | Splits by what the check needs | ✓ |
| Everything in the operator host suite | One lane, but root canon checks lose coverage | |
| Everything in root `mix ci` | Rendered text needs the host renderer | |

**User's choice:** None — decided autonomously; matches the Phase 28 lane decision.

---

## Operator browser harness

| Option | Description | Selected |
|--------|-------------|----------|
| Operator test-only dependency, vanilla assets dir | No Node toolchain in the operator host | ✓ |
| Install Playwright in a new operator assets dir | Duplicates the install and the image dependency | |
| Run operator proofs from the vanilla host | The operator app is not mounted there | |

**User's choice:** None — decided autonomously; the requirement names the host-only, test-only dependency and the vanilla assets directory.

---

## Decided autonomously

[auto] [Foundations] — Q: "Where does the content come from?" → Selected: "The merged `catalog.canon` plus its provenance" (reversible technical — decided autonomously: one function)
[auto] [Foundations] — Q: "How is canon prose rendered?" → Selected: "Escaped paragraphs split on blank lines" (reversible technical — decided autonomously: one helper)
[auto] [Foundations] — Q: "Where do the known source differences live?" → Selected: "A host-owned canon `rule` entry" (reversible technical — decided autonomously: one data file)
[auto] [Foundations] — Q: "Where does the sidebar link sit?" → Selected: "Beside Overview and Journeys" (reversible technical — decided autonomously: one link and one clause)
[auto] [CSS] — Q: "Generate or hand-author the role declarations?" → Selected: "Keep hand-authored `app.css`, validate it" (reversible technical — decided autonomously: generation is additive)
[auto] [CSS] — Q: "Where does the value check run?" → Selected: "The operator host suite" (reversible technical — decided autonomously: test-only)
[auto] [CSS] — Q: "What does the source lint scan?" → Selected: "`hosts/operator/storybook/*.ex` only" (reversible technical — decided autonomously: one file list)
[auto] [Checks] — Q: "Where do the cheap checks run?" → Selected: "Root `mix ci` for pure canon; operator host suite for rendered" (reversible technical — decided autonomously: test placement)
[auto] [Checks] — Q: "What defines retired wording?" → Selected: "Glossary rejected terms plus the voice `thisNotThat` rejected side" (reversible technical — decided autonomously: data-driven)
[auto] [Harness] — Q: "Where does Playwright live?" → Selected: "`phoenix_test_playwright` test-only in `hosts/operator`, `assets_dir` at `hosts/vanilla/assets`" (reversible technical — decided autonomously: one dep line and one config key)
[auto] [Harness] — Q: "How does the e2e lane run both hosts?" → Selected: "Extend `bin/verify_e2e` sequentially" (reversible technical — decided autonomously: one script)
[auto] [Harness] — Q: "Visual baselines?" → Selected: "None in Phase 29" (reversible technical — decided autonomously: additive later)

## Claude's Discretion

- Canon-less Books: hide the Foundations link; a direct `?view=foundations` URL falls back to the overview.

## Deferred Ideas

- Driver screens (Phase 30); Journey, browser proof and owner review (Phase 31).
- Generated role CSS, a full Markdown renderer, full CANON-05/06 lints, Themes, Directions, `mix fablebook.tokens`, Placement and static render.
