# Phase 31: Recovery Journey and evidence - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md.

**Date:** 2026-12-22
**Phase:** 31-recovery-journey-and-evidence
**Areas discussed:** Journey canon entry, Catalog surface, Browser proof, Owner review

---

All areas were decided autonomously: every question was a reversible technical choice or already fixed by the milestone requirement (INT-20261219-05) and the roadmap. No preference question had two genuinely competitive options, so none was asked.

## Decided autonomously

[auto] [Journey] — Q: "How are steps declared?" → Selected: "Story-qualified Scenario references in the entry frontmatter" (reversible technical — decided autonomously: additive data)
[auto] [Journey] — Q: "What happens on a missing Scenario?" → Selected: "A typed build error naming the journey, step and reference" (reversible technical — decided autonomously: fail closed)
[auto] [Catalog] — Q: "Where does the Journey live?" → Selected: "The existing `?view=journeys` listing plus a detail route" (reversible technical — decided autonomously: reuses shipped helpers)
[auto] [Catalog] — Q: "How is the sidebar split?" → Selected: "Screens and Journeys as two groups" (reversible technical — decided autonomously: one grouping change)
[auto] [Catalog] — Q: "What replaces `journey_previews`?" → Selected: "Canon journey data read by the catalog" (reversible technical — decided autonomously: removes the map)
[auto] [Process] — Q: "Where does the contract-test rename land?" → Selected: "Its own test-only PR under ADR 0021" (reversible technical — decided autonomously: delivery rule)
[auto] [Proof] — Q: "Where does the browser proof run?" → Selected: "The existing operator `e2e` leg" (reversible technical — decided autonomously: no new job)
[auto] [Review] — Q: "Who reviews?" → Selected: "The owner, at the exact head, with screenshots" (reversible technical — decided autonomously: irreducible judgment)

## Claude's Discretion

- The Journey detail route shape and step card composition, within the shipped catalog patterns.

## Deferred Ideas

- Placement, static render, Themes, Directions, `mix fablebook.tokens`, shipper portal, three-Book split.
