# Phase 9: Generate the fixed Scenario bundle - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in `09-CONTEXT.md` — this log preserves the alternatives considered.

**Date:** 2026-11-26
**Phase:** 9-generate-the-fixed-scenario-bundle
**Areas discussed:** BUNDLE.md reading order, citation presentation, local output boundary

---

The owner selected all areas and directed a read-only GSD adviser fan-out, broad role-lens review, use of primary sources where useful, one-shot recommendations, and automatic adoption of those recommendations. No new product scope or dependencies were authorized. The owner also asked to put cheap consistency checks before longer verification.

## BUNDLE.md reading order

| Option | Description | Selected |
|--------|-------------|----------|
| Task framing first | Retain ADR 0010's accepted order, then show this fixed Scenario's applicable content and evidence. | ✓ |
| Scenario facts first | Put the Scenario's facts ahead of the task framing, which would reopen the accepted order. | |

**User's choice:** Discuss all areas and automatically follow the synthesized recommendation. The adviser confirmed ADR 0010 already locks task framing first, so that order was carried forward without reopening it.
**Notes:** Omit only sections that have no evidence in this no-browser slice. Keep browser checks `not-run`.

---

## Citation presentation

| Option | Description | Selected |
|--------|-------------|----------|
| Adjacent citations | Repeat source details beside each fact in `BUNDLE.md`. | |
| Claim-to-source table | State repository and revision once, then map each claim to the source file and section or JSON Pointer. | ✓ |

**User's choice:** Automatically follow the synthesized recommendation.
**Notes:** Keep complete structured provenance in `bundle.json`. Represent missing source material distinctly and do not imply unsupported values are evidence.

---

## Local output boundary

| Option | Description | Selected |
|--------|-------------|----------|
| Required `--out` | Require the documented flag and accept destinations only under an ignored project-local root. | ✓ |
| Default plus override | Choose an implicit destination for the common run and allow a contained override. | |

**User's choice:** Automatically follow the synthesized recommendation.
**Notes:** Preserve ADR 0010's required `--out`; use the repository-root `_build/operator_host/bundles/` boundary and canonical containment checks. Relative paths follow current-working-directory semantics.

---

## the agent's Discretion

- The exact internal serializer/formatter boundary and deterministic field ordering.
- The existing Contract representation must be traced before implementation; do not infer it from rendered markup.
- Safe replacement behavior for an existing output directory, provided it preserves deterministic output and never exposes partial sensitive artifacts.

## Deferred Ideas

No new ideas were added. Broader selectors and bundle distribution, browser capture, Controls, applied canon, adopter dogfood, and the developer-agent CLI/API remain outside Phase 9 per the approved requirements.
