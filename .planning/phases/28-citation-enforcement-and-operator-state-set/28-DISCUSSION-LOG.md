# Phase 28: Citation enforcement and operator state set - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-21
**Phase:** 28-citation-enforcement-and-operator-state-set
**Areas discussed:** Citation enforcement, Sections and product canon, Operator state set, Coverage and verification

---

## Citation enforcement

| Option | Description | Selected |
|--------|-------------|----------|
| Resolve in the catalog build | Enforce persona/job existence when the catalog is built | ✓ |
| Compile-time CompileError | Raise during `mix compile.fablebook` | |
| Report-only warning | Never fail the build | |
| Enforce in a test only | No product behaviour | |

**User's choice:** None — decided autonomously from the milestone requirement.
**Notes:** CANONCORE-04 says the catalog build fails with `:broken_citation`; the compile-time shift is deferred.

---

## Sections and product canon

| Option | Description | Selected |
|--------|-------------|----------|
| Optional `section:` using canon titles | `"Operator console"` / `"Driver app"`, nil = ungrouped | ✓ |
| Required `section:` | Every Story must name a section | |
| Section ids | Use `operator-console` / `driver-app` in the sidebar | |
| Component-only sections | Keep grouping on component declarations | |

**User's choice:** None — decided autonomously; the canon already carries titles.
**Notes:** Fixture control Stories must stay valid, so the option is optional; the component declaration remains the fallback.

---

## Operator state set

| Option | Description | Selected |
|--------|-------------|----------|
| Ten source cases, one waived class | Nine new Scenarios plus the existing happy; `one` waived | ✓ |
| Invent a one-row board | Cover `one` with a synthetic screen | |
| Merge boundary and one | One Scenario covers both classes | |
| Fewer states | Skip long/many/boundary | |

**User's choice:** None — decided autonomously from the pinned source.
**Notes:** The source declares ten console cases and no one-row case; inventing one would add an undeclared screen. The boundary case is the nearest single-row evidence and is already distinct.

---

## Coverage and verification

| Option | Description | Selected |
|--------|-------------|----------|
| Computed catalog coverage, report-only | A `coverage` map; orphans/uncovered reported, not fatal | ✓ |
| Fail on orphan personas now | Strict from day one | |
| A coverage page in the UI catalog | New UI surface | |
| No coverage until Phase 31 | Defer the report | |

**User's choice:** None — decided autonomously; the driver persona/job precede their Phase 30 Scenarios.
**Notes:** ADR 0024's strictness is preserved by the operator section's zero-gap assertion and the pairwise render-hash test; orphan reporting becomes strict when the prerequisites exist.

---

## Claude's Discretion

None — no question was delegated; every question was decided from the source, requirements and prior locked decisions.

## Deferred Ideas

- Compile-time citation errors, a coverage page, retiring the legacy Scenarios, and the full Journey checks remain later phases.

## Decided autonomously

[auto] [Enforcement] — Q: "Where does citation resolution run?" → Selected: "In build_raw/2 after unique ids and before components" (reversible technical — one additive step)
[auto] [Enforcement] — Q: "How is a missing citation distinguished?" → Selected: "One :broken_citation type with details.issue :missing_citation" (reversible technical — no new error type)
[auto] [Enforcement] — Q: "What suppresses a missing citation?" → Selected: "A Scenario-level waiver with a reason only" (reversible technical — existing waiver shape)
[auto] [Enforcement] — Q: "What does a canon-less Book report?" → Selected: ":not_run" (reversible technical — no build failure)
[auto] [Enforcement] — Q: "When do the operator citations migrate?" → Selected: "In the implementation change set" (reversible technical — compile-time catalog generation requires it)
[auto] [Sections] — Q: "Is section: required?" → Selected: "Optional; nil means ungrouped" (reversible technical — fixture Stories stay valid)
[auto] [Sections] — Q: "Which section values?" → Selected: "The canon titles" (reversible technical — readable sidebar copy)
[auto] [Board] — Q: "One template or many?" → Selected: "One public template with a state branch" (reversible technical — keeps the contract scan and single shell)
[auto] [Board] — Q: "How are the new ids formed?" → Selected: "board_-prefixed ids" (reversible technical — avoids the legacy collision)
[auto] [Board] — Q: "How is the one class covered?" → Selected: "A Story-scoped reasoned Waiver" (reversible technical — no invented screen)
[auto] [Board] — Q: "Which status does bulk-done show?" → Selected: "Assigned from the flow outcome" (reversible technical — the flow is cited)
[auto] [Board] — Q: "How are schemes expressed?" → Selected: "data-scheme plus host CSS attribute selectors" (reversible technical — locked by the Phase 27 UI-SPEC)
[auto] [Coverage] — Q: "Is coverage a page or data?" → Selected: "A computed catalog map" (reversible technical — no new UI)
[auto] [Coverage] — Q: "Do orphan personas fail the build?" → Selected: "No; report them until their Scenarios exist" (reversible technical — Phase 30 prerequisite)
[auto] [Verification] — Q: "Where does bin/verify_canon run?" → Selected: "The existing lint job and bin/pre_push" (reversible technical — no new job)
[auto] [Verification] — Q: "How is the wiring guarded?" → Selected: "A new contract file in its own test-only PR" (reversible technical — ADR 0021 separation)
