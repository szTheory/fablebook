# Next milestone recommendation after v0.10

**Date:** 2026-12-03  
**Status:** Selected by the owner for v0.11; Phase 12 roadmap approval is pending.  
**Checkout:** `~/projects/fablebook` on `main`, synchronized with `origin/main` at `d87fd5b1769fa1b4fb672cab9fd3e3a73f8b4208`.

## Recommendation

Recommend **Controls and URL State** as the next bounded milestone: activate `controls-bundle:1` as global Phase 12, proposed version v0.11. This is the earliest typed slot after delivered Phase 11. It gives an author typed controls for Scenario attributes and lets someone reload or share the same view through its URL. It also owns pending SEC-01. The owner selected this scope on 2026-12-04; its four requirements and Phase 12 roadmap are now the active v0.11 setup. See [selection intent](../intent/sources/2026-12-04-01-approve-controls-and-url-state.md).

## Evidence reconciliation

| Finding | Status | Evidence |
|---|---|---|
| v0.10 Phase 11 is complete and delivered | Changed from “active” in the rolling roadmap and phase map | PR #117 merged with exact-head hosted CI and merged-main CI; archive PR #118 and final receipt PR #119 are also merged. See [closeout](../milestones/v0.10-CLOSEOUT.md) and [delivery registry](../references/PHASE-DELIVERIES.json). |
| `controls-bundle:1` prerequisite is met | New confirmation | Its `story-model:11` dependency matches the merged v0.10 Phase 11 delivery. The map currently stores `controls-bundle:1` as a local slot; activation assigns global Phase 12. |
| The guard aggregate remains open and Walking Skeleton remains blocked | Still valid | [Gate registry](../references/PLANNING-GATES.json) and [carry-forward register](../migrations/2026-11-11-milestone-reset/CARRY-FORWARD.md). This Controls scope does not close either gate. |
| SEC-01 remains pending and is owned by Controls | Still valid | Requirement owner in [planning gates](../references/PLANNING-GATES.json) and [carry-forward](../migrations/2026-11-11-milestone-reset/CARRY-FORWARD.md). |
| Dispatcher recovery remains the UI continuity reference | Still valid | The Book keeps the focused Dispatcher Screen distinct from its five-step Journey, with two rendered states and three explicit gaps; see [roadmap feedback map](../references/PRODUCT-ROADMAP.md#phase-10-feedback-follow-through) and [owner direction](../intent/sources/2026-12-03-01-distinguish-screen-states-from-journeys.md). |
| Accrue payment/refund is a future adopter benchmark | Still valid, not independently retested here | The handoff records prior local source and browser/mounted receipts with their limits; it recommends a pinned first-pass comparison, not an immediate Fablebook feature. See [Accrue handoff](2026-12-03-accrue-ui-review-handoff.md). |
| v0.10's fixed Bundle is a single-Scenario local proof | Still valid | Its browser-only Bundle evidence remains `not-run`; Playwright independently checked both real Canvas states. See [v0.10 closeout](../milestones/v0.10-CLOSEOUT.md). |

## Bounded candidate

Use the existing roadmap contract for the Controls and URL State slot:

- **In scope:** typed controls for boolean, integer, float and string attributes plus selects for declared `values:`; compiled presets for complex attributes; URL round-tripping, browser history and size limits; safe “Copy as scenario” Draft text; security proofs for no-eval/no-input-atoms, escaping and hostile URL/control input.
- **Requirements:** CTRL-01, CTRL-03, CTRL-06 and SEC-01, retaining their source citations from the active product requirements.
- **Exit evidence:** controls reflect declared attribute metadata; a reload reproduces the selected view; Back restores the earlier URL state; oversized overrides are rejected; copied Draft text is not written to disk; arbitrary input creates no atoms and remains escaped; property and mutation checks demonstrate the guards; a real host check verifies browser history/render behavior where the LiveView boundary matters; required core and floor CI pass on the reviewed PR head.
- **Keep out:** Thin Bundle (slot 2 depends on this slot), general Journey authoring/coverage/export, adopter dogfood, applied brand canon, arbitrary code or user-provided atoms, persistence, release and deployment. Do not consume R9 or weaken any existing gate.

## Rolling direction

- **Active:** Controls and URL State (`controls-bundle:12`, v0.11 Phase 12), selected by the owner; roadmap approval is the remaining milestone-start gate.
- **Then:** Thin Bundle (`controls-bundle:2`) after Phase 12; preserve its separate redaction and output-containment acceptance.
- **Later:** Canvas fidelity and installer, the operator workbench, design canon and adopter Books, Checks/visual regression, motion, broader LLM/Journey bundles, hardening and dogfood remain in their existing dependency order. Journey authoring and complete evidence exports stay with their current owners. For Accrue, trial the short review brief and cited receipt before using the result to justify new Fablebook tooling.

## Preserved constraints and review sequence

Keep no eval and no atoms from input (ADR 0004), local development/test hosting and production exclusion (ADRs 0006 and 0027), no new dependency without a recorded need and ADR (ADR 0018), strict rule/Waiver semantics (ADR 0024), and contract-test separation (ADR 0021). Preserve the open guard aggregate, blocked Walking Skeleton, R9 denied and unconsumed, SEC-01/SEC-04 pending until proven, human ownership of visual baselines, and the local `act` no-retry stop.

Start checks with cheap URL/schema/vocabulary consistency, then focused cast/URL properties and LiveView checks, then a real browser only for behavior it alone proves, followed by the required hosted CI. Reuse v0.10 evidence only for unchanged guarded inputs. Do not claim that Controls proves Journey completion, applied canon, or adopter dogfood.

## Sources

- [Owner start request](../intent/sources/2026-12-03-05-start-next-milestone.md)
- [v0.10 closeout](../milestones/v0.10-CLOSEOUT.md), [phase delivery receipts](../references/PHASE-DELIVERIES.json), [typed phase map](../migrations/2026-11-11-milestone-reset/PHASE-MAP.json)
- [Rolling roadmap](../references/PRODUCT-ROADMAP.md), [planning gates](../references/PLANNING-GATES.json), [verification policy](../VERIFICATION.md)
- [Accrue workflow handoff](2026-12-03-accrue-ui-review-handoff.md) and [owner’s brand-brief-to-tested-interface direction](../intent/sources/2026-12-02-07-brand-brief-to-verified-ui.md)
