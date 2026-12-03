# Phase 10: Story Model and Catalog - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in `10-CONTEXT.md` — this log preserves the alternatives considered.

**Date:** 2026-12-01
**Phase:** 10-Story Model and Catalog
**Areas discussed:** Tier/Section placement, Grouped Scenario navigation, Unstoried component inspection, Host reload behavior

---

## Tier/Section placement

| Option | Description | Selected |
|--------|-------------|----------|
| Recommended | Add a Components branch inside the Book sidebar organized Tier → Section, with Foundations separate; keep the delivered Book → Journey → Scenario tree and URLs intact. | ✓ |
| Alternative | Reorganize the existing sidebar tree around Tier → Section and place Journeys and Scenarios under those groups. | |

**Question:** How should the new component organization fit the delivered Book navigation?
**Owner direction:** “clarify scope all fan out gameplan then follow ur recs” — cover all identified areas and follow Codex recommendations.
**Selected recommendation:** Add the component branch beside the existing Journey/Scenario tree, preserving its labels, direct URLs, breadcrumbs, selection cues, and Canvas behavior.

---

## Grouped Scenario navigation

| Option | Description | Selected |
|--------|-------------|----------|
| Recommended | Show group headings inside the existing Journey/Story view; each Scenario remains an individual direct link whose ID and URL come from its Story module and function. | ✓ |
| Alternative | Flatten the Scenario list and show group context only in secondary metadata. | |

**Question:** How should grouped Scenarios appear and identify themselves?
**Selected recommendation:** Show non-routing group headings within the Journey/Story view. Group membership must not alter module/function Scenario identity or stable direct URLs; ungrouped Scenarios remain in the same list.

---

## Unstoried component inspection

| Option | Description | Selected |
|--------|-------------|----------|
| Recommended | Keep an inline Unstoried inventory entry showing declared attr candidates in the required precedence, or “Needs a story”; add no Inspector, invented values, or fabricated Scenario render. | ✓ |
| Alternative | Keep Unstoried components as non-interactive inventory rows. | |

**Question:** What should happen when a developer opens an Unstoried component?
**Selected recommendation:** Keep Unstoried entries inline and read-only, showing only declaration-backed values. No detail screen, Inspector, fabricated render, or editable control surface; the Phase 8 rejection of an Inspector remains in force.

---

## Host reload behavior

| Option | Description | Selected |
|--------|-------------|----------|
| Recommended | Refresh the open Catalog after the existing host reload; if its selected Scenario was removed, show the existing safe unavailable state and preserve its stable URL. | ✓ |
| Alternative | Keep the open view unchanged and show additions/deletions only after the developer navigates again. | |

**Question:** When should Story additions and deletions appear in an already-open Catalog?
**Selected recommendation:** After a host reload, the open Catalog reflects additions and deletions without restarting the host. If the selected Scenario was deleted, use the existing unavailable-state guidance and keep the stable URL; do not redirect or crash. Research must verify the smallest compatible mechanism without adding a watcher, cache process, or dependency.

---

## the agent's Discretion

- Internal modules, data structures, compile-time validation structure, and small adapter boundaries within the approved contracts.
- Evidence-based implementation choices for `ComponentInfo`, supported-lane canary coverage, reload behavior, performance measurement, and telemetry/error tests. Raise any conflict with an ADR or approved requirement instead of weakening it.
- Fresh browser review is required if presentation or navigation changes; historical Phase 8 evidence and Phase 9 `not-run` status are not current evidence.

## Planning clarification: ComponentInfo failure fallback

The Phase 10 research pass found an apparent conflict between D-03's read-only Unstoried entries and COMPAT-01's manual-controls fallback. Preserve both approved contracts by applying D-03 to the normal catalog surface and limiting the ADR 0008 fallback (with banner) to the explicit `ComponentInfo` reflection-failure state. The recommended source is a Book-owned explicit fallback declaration for the affected component; labels, types, and candidate values must be adopter-declared. Input changes only the transient preview assign, never persistence, URL state, or telemetry. If no fallback declaration exists, show that state without crashing. This adds no general editor or Inspector. If implementation cannot keep the fallback isolated, pause for owner input rather than broadening the UI.

**Basis:** `.planning/phases/10-story-model-and-catalog/10-CONTEXT.md` D-03; `.planning/REQUIREMENTS.md` COMPAT-01; `docs/adr/0008-catalog-discovery-and-ids.md` decision on `__components__/0`.

## Deferred Ideas

None. Full citation existence/canon enforcement, the render seam/rules engine, Controls, generalized bundle selection, multi-Book rollout, and adopter dogfood remain in their separate later scopes.
