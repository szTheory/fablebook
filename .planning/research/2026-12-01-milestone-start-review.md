# 2026-12-01 Milestone Start Review

**Status:** Upstream scope recommendation only. No new milestone has been activated; executable requirements and phase plans await owner selection.

## Reconciled state

- The canonical checkout is clean on `main` at `4c4222648c8eb3e74ce35111cefcd205d00445d5`, aligned with `origin/main`. Preserved historical worktrees were left untouched.
- v0.8, Fixed Logistify Scenario Bundle, is complete. Phase 9 PR #110 and closeout PR #112 are merged; exact-head and post-merge hosted CI receipts are recorded in [STATE](../STATE.md) and the [phase delivery registry](../references/PHASE-DELIVERIES.json). The local `v0.8` tag remains unpushed.
- Current Fablebook product evidence is one runnable development-host Logistify operator Book, two addressable cited Scenarios and one deterministic local no-browser bundle sharing the Canvas renderer. This is not applied brand canon, the full three-Book Logistify showcase, or real-adopter dogfood. Browser interaction and visual acceptance were not run for v0.8.
- `bin/planning_health --stage milestone-start` passes. The typed `story-model:1` prerequisite `first-inspectable-book:8` is delivered. The guard aggregate remains open and blocks `walking-skeleton`; that does not by itself block unrelated typed product milestones.

## Evidence deltas

- **Still valid:** Keep visible product work moving through the approved typed roadmap; treat brand sourcebooks as inputs rather than applied canon; keep the Fablebook workbench chrome distinct from branded Book content; preserve the guard aggregate and all recorded safety stops.
- **Changed:** v0.8 Phase 9 and archive closeout are now delivered on main. The rolling roadmap still labels Phase 9 active and dates verified product state to 2026-11-26; those statements are refreshed in [PRODUCT-ROADMAP.md](../references/PRODUCT-ROADMAP.md).
- **New:** v0.8 proves the fixed Logistify Scenario bundle path, but not a general adopter-component workflow. The next typed slot is Story model and catalog (`story-model:1`).
- **Superseded:** The previous roadmap phrase “the next proof after [the bundle] is a high-reuse mailglass component in its own host” is not an immediate milestone route. The typed dependency chain requires Story Model, Controls and Canvas-fidelity work first, and the exact component must be chosen after inspecting the adopter catalog.

## Recommendation

Select a bounded **Story Model and Catalog** milestone scope for `story-model:1`. It is the next typed product foundation, directly follows the delivered first-inspectable-book prerequisite, and avoids claiming adopter fidelity before general Story/render support exists. If the owner selects it, activate the next global integer phase, Phase 10; assign the milestone version at activation (v0.9 is the expected next version).

Keep this scope to the user-visible need and model/catalog behavior identified during requirements definition. Do not pull forward the render seam, Controls, browser capture, applied brand canon, broader Logistify Books, mailglass integration, guard work, release or deployment without a separate typed scope and owner decision.

## Rolling outlook

- **Near:** `story-model:1`, Story model and catalog, after owner selection.
- **Mid:** `story-model:2` render seam, rules engine and generated tests; then Controls/URL state and the thin bundle; then Canvas isolation, diagnostics and installer work in typed dependency order.
- **Later:** inspect the actual mailglass catalog, choose one high-reuse component, verify host LiveView compatibility, and only then scope a bounded real-host fidelity proof. Continue the separate Logistify canon and shipper/driver Book work with exact source/asset/name-right review. Broader dogfood, accrue_admin and C1–C10 remain later outcomes.

## Boundaries and required future evidence

- Preserve the open guard aggregate, blocked `walking-skeleton`, null guard candidate, unauthorized guard implementation, denied and unconsumed R9, Pending SEC-01/SEC-04, and the known local `act` stop. Browser and visual review remain unrun unless a selected phase explicitly authorizes and supports them.
- Preserve privacy and source custody. Do not inspect or copy mailglass source bodies as part of this upstream review, or imply brand asset reuse or name clearance from sourcebook availability.
- A future mailglass proof needs a named component and job selected from the real catalog, an exact adopter revision, evidence that the subject is supported by the Fablebook renderer, and host-fidelity evidence for any CSS/font/CSP/layout claim. One component does not establish full dogfood clearance.
- Keep checks cheap first, add no dependency without a documented need, and avoid recurring automation without lasting value. No external ecosystem version claim was needed for this scope recommendation; recheck primary sources only if the selected scope introduces a current external dependency or host compatibility decision.

## Sources

- [STATE](../STATE.md), [v0.8 closeout](../milestones/v0.8-CLOSEOUT.md), [milestone audit](../milestones/v0.8-MILESTONE-AUDIT.md), and [phase delivery registry](../references/PHASE-DELIVERIES.json).
- [Typed phase map](../migrations/2026-11-11-milestone-reset/PHASE-MAP.json), [planning gates](../references/PLANNING-GATES.json), and [rolling product roadmap](../references/PRODUCT-ROADMAP.md).
- [ADR 0020: Host apps and dogfood](../../docs/adr/0020-host-apps-dogfood.md), [ADR 0022: Static export v1.x](../../docs/adr/0022-static-export-v1x.md), [clearance](../intent/CLEARANCE.md), and [open questions](../intent/OPEN-QUESTIONS.md).
- Owner direction in [INT-20261120-09](../intent/sources/2026-11-20-09-prioritize-visible-ui-work.md), [INT-20261120-11](../intent/sources/2026-11-20-11-delta-curated-rolling-roadmap.md), [INT-20261120-12](../intent/sources/2026-11-20-12-upstream-milestone-scope.md), [INT-20261120-14](../intent/sources/2026-11-20-14-approve-first-book-gate-exception.md), [INT-20261121-01](../intent/sources/2026-11-21-01-public-pinned-brand-sources.md), [INT-20261125-06](../intent/sources/2026-11-25-06-clarify-phase8-source-custody-boundary.md), and the delivered v0.8 roadmap approval [INT-20261126-03](../intent/sources/2026-11-26-03-approve-fixed-logistify-bundle-roadmap.md).

