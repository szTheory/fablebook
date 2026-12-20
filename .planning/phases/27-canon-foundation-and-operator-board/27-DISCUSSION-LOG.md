# Phase 27: Canon foundation and operator board - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-20
**Phase:** 27-canon-foundation-and-operator-board
**Areas discussed:** Canon format and entry kinds, Tokens and scheme/role manifest, Canon layering and provenance, Operator dispatch board, Verification and lanes

---

## Canon format and entry kinds

| Option | Description | Selected |
|--------|-------------|----------|
| Line-oriented strict subset parser | Own parser, 2-space indentation, one-level maps/lists, quoted dates, explicit caps, five-field error | ✓ |
| Generic YAML parser | Use a YAML library for flexibility | |
| Compiled Elixir canon modules | Canon as `.ex` data, no parsing | |
| Strict DTCG/YAML resolver only | Require a full resolver and reject the pinned source | |

**User's choice:** None — decided autonomously as a reversible technical choice.
**Notes:** ADR 0012 already requires the own parser and bans a YAML dependency (ADR 0018); the pinned source needs a documented subset, not a resolver. A compiled canon was rejected in ADR 0012 because it is less portable to external brand tools and LLMs.

---

## Tokens and scheme/role manifest

| Option | Description | Selected |
|--------|-------------|----------|
| Compatibility profile plus scheme/role manifest | Accept the source's DTCG subset, normalize object colors, preserve `$extensions`, map roles explicitly | ✓ |
| Strict DTCG conformance | Reject the pinned source's 22 violations | |
| Mechanical role derivation | Derive role names from the token tree | |
| One flat token list | Ignore schemes and map values directly | |

**User's choice:** None — decided autonomously as a reversible technical choice.
**Notes:** The source nests schemes inconsistently, so role names cannot be derived mechanically. The milestone already fixed the compatibility profile as the honest scope and kept strict conformance later.

---

## Canon layering and provenance

| Option | Description | Selected |
|--------|-------------|----------|
| Brand then product, overrides need a waiver | Product wins on the same id or token path; a waiver with a reason is required | ✓ |
| Product replaces brand wholesale | No inheritance, simpler merge | |
| Brand wins, product adds only | Product can never change a brand value | |
| No provenance file | Trust the checked-in content | |

**User's choice:** None — decided autonomously as a reversible technical choice.
**Notes:** CANONCORE-03 and ADR 0024 require the waiver. Provenance must be checked without reading `.cache/` at runtime, so a checked-in provenance file with commit, hashes, pointers and notices is the only honest option.

---

## Operator dispatch board

| Option | Description | Selected |
|--------|-------------|----------|
| Source-faithful board at the Canvas width | Five literal rows, compact rail, narrow table below 900 px, bulk bar raised, `--lx-*` roles | ✓ |
| Simplified board subset | Fewer columns or rows for Phase 27 | |
| Widen the Canvas for Screens | Collapse the inspector so the full seven-column board fits | |
| Defer the board to Phase 28 | Ship canon only in Phase 27 | |

**User's choice:** None — decided autonomously; the milestone requirement settles it.
**Notes:** SHOWCASE-01 requires the source's copy, `caseId`, 32 px rows, 13 px dense text, status words, mono ids, a compact rail and no overflow at the Canvas width. A canon-only phase is explicitly disallowed ("no phase is canon-only"), and widening the catalog chrome is a later UX change, not this phase's scope. The wordmark is text because no logo asset may be copied.

---

## Verification and lanes

| Option | Description | Selected |
|--------|-------------|----------|
| Root `mix ci` plus the operator host suite | Pure canon tests in the root lane, board and host canon in `bin/verify_operator_host` | ✓ |
| New dedicated canon CI job | A separate workflow job for canon checks | |
| Browser geometry in Phase 27 | Add the operator e2e leg now | |
| Canon tests only in the host | Put parser tests in the operator host | |

**User's choice:** None — decided autonomously; lane placement is reversible and constrained by ADR 0017.
**Notes:** Exactly three workflows and no new job are hard constraints. The operator browser harness is Phase 29 by the roadmap, so Phase 27 records hosted geometry `not-run` and proves structural invariants plus a local browser measurement.

---

## Claude's Discretion

None — no question was delegated to Claude's discretion; every question was decided autonomously or settled by the milestone requirements and the pinned source.

## Deferred Ideas

- The remaining nine console cases, citation enforcement and coverage: Phase 28.
- Foundations, canon lints and the operator browser harness: Phase 29.
- Driver screens: Phase 30. Journey, browser proof and owner review: Phase 31.

## Decided autonomously

[auto] [Canon format] — Q: "How is frontmatter parsed?" → Selected: "A line-oriented strict-subset parser in lib/fablebook/canon/frontmatter.ex" (reversible technical — decided autonomously: a local parser change touches only canon fixtures)
[auto] [Canon format] — Q: "What is the error contract?" → Selected: "%Fablebook.Error{type: :canon_invalid} with file, line, key, value and fix in details" (reversible technical — decided autonomously: an internal error shape on an existing closed type)
[auto] [Canon format] — Q: "Where do journeys live?" → Selected: "Separate product/journeys/<id>.md files" (reversible technical — decided autonomously: additive files with no consumer yet)
[auto] [Tokens] — Q: "How are object color values normalized?" → Selected: "In memory to color_space, components, alpha, hex and css" (reversible technical — decided autonomously: no persisted schema changes)
[auto] [Tokens] — Q: "How do $extensions round-trip?" → Selected: "Structural equality plus canonical sorted-key bytes, reusing the bundle encoder" (reversible technical — decided autonomously: internal representation)
[auto] [Tokens] — Q: "Where may the contrast numbers live?" → Selected: "Only under color.contrast-pairs.<pair>.<scheme> as annotations" (reversible technical — decided autonomously: a profile-only rule)
[auto] [Tokens] — Q: "How do aliases resolve?" → Selected: "Against the merged set with cycle detection and a 16-link cap" (reversible technical — decided autonomously: internal resolution)
[auto] [Scheme] — Q: "Where is the scheme/role manifest?" → Selected: "design/brand/tokens/scheme.json with fablebook-scheme/v1" (reversible technical — decided autonomously: one new file, no consumer until Phase 29)
[auto] [Scheme] — Q: "Which CSS property namespace?" → Selected: "--lx-* on the board root, never --fb-*" (reversible technical — decided autonomously: CSS names only, no data migration)
[auto] [Layering] — Q: "How is an override detected?" → Selected: "Same id or token path across layers, with a required waiver" (reversible technical — decided autonomously: a loader-internal rule)
[auto] [Layering] — Q: "How is the canon exposed?" → Selected: "A canon key on the Catalog, resolved from the Book's canon: paths" (reversible technical — decided autonomously: an additive catalog key)
[auto] [Layering] — Q: "How does a canon edit reload the catalog?" → Selected: "Membership includes content digests of the canon files" (reversible technical — decided autonomously: an additive membership entry)
[auto] [Provenance] — Q: "How is provenance checked at runtime?" → Selected: "A checked-in provenance.json with commit, file hashes, pointers and notices" (reversible technical — decided autonomously: a data file with no runtime cache read)
[auto] [Board] — Q: "How is the caseId carried?" → Selected: "A scenario tag plus data-case-id and a /cases/0 citation" (reversible technical — decided autonomously: no Story option added)
[auto] [Board] — Q: "Which rail and row sizes?" → Selected: "156 px rail, 44 px top bar, 32 px rows, 13 px text, 12 px labels" (reversible technical — decided autonomously: CSS values)
[auto] [Board] — Q: "How is the wordmark shown without copying a logo?" → Selected: "The text Logistify in Archivo 700" (reversible technical — decided autonomously: markup only)
[auto] [Board] — Q: "Which table renders at the Canvas width?" → Selected: "The source's narrow four-column table below a 900 px container" (reversible technical — decided autonomously: a container query)
[auto] [Verification] — Q: "Where do pure canon tests run?" → Selected: "The root mix ci lane, with no new job or workflow" (reversible technical — decided autonomously: lane placement)
[auto] [Verification] — Q: "How is no overflow evidenced before Phase 29?" → Selected: "Structural invariants plus a local browser measurement, with hosted geometry not-run" (reversible technical — decided autonomously: evidence labelling only)
