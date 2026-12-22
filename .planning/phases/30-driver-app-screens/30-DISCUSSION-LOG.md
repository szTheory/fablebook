# Phase 30: Driver app screens - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-22
**Phase:** 30-driver-app-screens
**Areas discussed:** Components and Story, Phone width and framing, Copy/schemes/citations, Coverage and distinctness

---

## Phone width and framing

| Option | Description | Selected |
|--------|-------------|----------|
| Bare phone-width column | The 440 px screen sits on the Canvas background with no device chrome | |
| Generic device outline | A generic, unbranded phone outline frames the screen | |
| You decide | Delegated to Claude's discretion | ✓ |

**User's choice:** You decide.
**Notes:** Recorded under Claude's Discretion as a bare phone-width column; the product is the screen and device art is out of scope.

---

## Components and Story

| Option | Description | Selected |
|--------|-------------|----------|
| Three components, one Story | `StopScreen`, `HandOver`, `FailedReason`; one `driver_app` Story with ten Scenarios | ✓ |
| One component, three Stories | A single component with a screen attr, split by Story | |
| Three Stories and three components | Maximum separation, more navigation surface | |

**User's choice:** None — decided autonomously; splitting later is additive.

---

## Copy, schemes and citations

| Option | Description | Selected |
|--------|-------------|----------|
| Source verbatim, `data-scheme`, driver citations | Copy and schemes from the pinned cases; every Scenario cites the driver persona and job | ✓ |
| Reuse the board's copy | Fewer strings, but not the driver's declared situations | |
| Invent missing copy | Complete coverage, but adds undeclared strings | |

**User's choice:** None — decided autonomously from the pinned source.

---

## Coverage and distinctness

| Option | Description | Selected |
|--------|-------------|----------|
| Scenario-or-Waiver plus pairwise hash | Every class covered or reasoned; no two Scenarios identical | ✓ |
| Scenario only | Stricter, but invents screens the source does not declare | |
| Report-only | No build or test enforcement | |

**User's choice:** None — decided autonomously; the source's no-bulk rule is the reasoned Waiver.

---

## Decided autonomously

[auto] [Components] — Q: "One component or three?" → Selected: "Three public components, the stop screen carrying a state attr" (reversible technical — decided autonomously: three modules)
[auto] [Components] — Q: "Where do they live?" → Selected: "`hosts/operator/lib/operator_host/components/`" (reversible technical — decided autonomously: host code)
[auto] [Story] — Q: "One Story or three?" → Selected: "One `driver_app` Story with ten Scenarios" (reversible technical — decided autonomously: splitting is additive)
[auto] [Width] — Q: "How is 440 px enforced?" → Selected: "Container queries plus a max-width root in host CSS" (reversible technical — decided autonomously: one rule)
[auto] [Schemes] — Q: "How are schemes expressed?" → Selected: "`data-scheme` plus host CSS attribute selectors" (reversible technical — decided autonomously: same as the board)
[auto] [Copy] — Q: "Where does the copy come from?" → Selected: "The pinned source's driver cases verbatim" (reversible technical — decided autonomously: data-driven)
[auto] [Coverage] — Q: "The no-bulk rule?" → Selected: "A Story-scoped reasoned Waiver" (reversible technical — decided autonomously: no invented screen)
[auto] [Citations] — Q: "Persona and job?" → Selected: "`persona-driver` and `job-driver`, first pointer at the source case" (reversible technical — decided autonomously: same as the board)
[auto] [Hashes] — Q: "Distinctness?" → Selected: "A pairwise render-hash check over the ten Scenarios" (reversible technical — decided autonomously: test-only)
[auto] [Navigation] — Q: "Section navigation?" → Selected: "The existing grouping" (reversible technical — decided autonomously: already shipped)

## Claude's Discretion

- Bare phone-width column, no device outline.

## Deferred Ideas

- Journey as a first-class entry, Journey browser proof and owner review (Phase 31); Placement, static render, Themes, Directions, `mix fablebook.tokens`, shipper portal.
