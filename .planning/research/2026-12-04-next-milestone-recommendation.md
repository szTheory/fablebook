# Next milestone recommendation after v0.11

**Date:** 2026-12-04
**Status:** Selected by the owner for v0.12 on 2026-12-04 ([INT-20261204-09](../intent/sources/2026-12-04-09-approve-library-scenario-bundle.md)).
**Checkout:** `~/projects/fablebook`, `main` synchronized with `origin/main` at `dd4a6eb0aacbe8bfda1f54fd01a8fdbe3ecc4f00`; milestone work is on `gsd/v0.12-library-scenario-bundle`, stacked on the unpushed runtime-switch commit `6473a0f`.

## Recommendation

Activate **Library Scenario Bundle** as v0.12, global Phase 13: the Thin Bundle slot (`controls-bundle:2`) reshaped to its real delta over v0.8. Both typed prerequisites are delivered (`story-model:11`, `controls-bundle:12`). It needs no browser lane and no new CI job, owns the pending SEC-04, and exercises the Core Value export (an accurate, redacted context bundle). It is a close call against Canvas isolation, which is the next milestone in the typed critical path.

## Evidence reconciliation

| Finding | Status | Evidence |
|---|---|---|
| v0.11 Phase 12 is delivered and archived; no milestone is active | Changed from "Active" in the rolling roadmap text | [v0.11 closeout](../milestones/v0.11-CLOSEOUT.md), [phase map](../migrations/2026-11-11-milestone-reset/PHASE-MAP.json) |
| The guard aggregate is open and Walking Skeleton is blocked | Still valid | [planning gates](../references/PLANNING-GATES.json) |
| The v0.8 bundle is host-private, not a library feature | New | `hosts/operator/storybook/operator_bundle.ex` (866 lines), `hosts/operator/storybook/mix/tasks/fablebook.bundle.ex`; the task hard-codes one selector and `lib/` has no `redact` or HTML parsing |
| The slot text understates the work (3 plans) | Changed | Reshaped estimate is 4 plans; see below |
| Q20 (vendored tokenizer) was open and v0.8's regex splitter mishandles `>` in attribute values | New | `OPEN-QUESTIONS.md` Q20; `operator_bundle.ex` tag validator |
| Roadmap says SEC-04 "already complete" at slot 6 while requirements say Pending | Contradiction, corrected at milestone start | [requirements](../references/PRODUCT-REQUIREMENTS.md) |
| Canvas isolation is blocked by Q8/Q23 answers, an unreliable browser route and the `ci.yml` 250-line cap (at 246) | New | v0.11 UAT 13; ADR 0017 |
| Adopter hosts (`accrue_admin`, mailglass `demo_app`) are on LiveView 1.1.34, below Fablebook's floor | New | Adopter lockfiles; parallel external-repo work, not authorized here |
| Dialyzer rose from about 30 s to about 2m50s in Phase 12 | New, cause unverified | [CI performance](../CI-PERFORMANCE.md) |

## Bounded scope

- **Plan 1:** answer Q20 yes, amend the ADR 0018 vendored list, and add a vendored `Fablebook.HTML.Tokenizer` with `lazy_html` as a test-only oracle property.
- **Plan 2:** lift redaction and path containment into `lib/`; redact the whole bundle (paths, env values, hosts, secret-shaped strings, session and CSRF tokens); add the `redact:` hook and hostile-input properties.
- **Plan 3:** a generic Scenario bundle builder over the v0.10 render seam with a generic Contract and a scenario-id selector.
- **Plan 4:** a host-agnostic `mix fablebook.bundle` task, a second golden (`bulk_reassignment`), operator golden parity, and a production-exclusion proof.

**Requirements:** SEC-04, with the scenario-selector, skeleton and no-browser levels of LLM-01, LLM-02 and LLM-04.

**Keep out:** story, section, tier, tag and all selectors; `--browser` capture; the budget allocator and focus modes; `context/` folders and zip download; "Copy for LLM" UI; JSON Schema validation; Controls-state export; applied canon, adopter dogfood and the guard aggregate. SEC-01 is not claimed for bundles.

## Rolling direction (directional, not authorization)

- **Near:** v0.12 Library Scenario Bundle.
- **Mid:** Canvas containment as a 4-plan core slice (CANVAS-01/03/04/07, SEC-03; the grid moves to Workbench UX), after Q8 and Q23 are answered, a browser route is proven and `ci.yml` has room. Then a real-host fidelity proof with the Doctor core split from `canvas:2`; that re-types a prerequisite and needs owner approval at its own start.
- **Later:** Installer core (needs `hosts/vanilla`), Globals and hot reload, Workbench UX, canon, Checks and visual regression, dogfood and the C1–C10 clearance.

## Sources

Lens reports from this milestone start (Thin Bundle, Canvas isolation, adopter sequencing, adversarial) cited: [Storybook MCP](https://storybook.js.org/docs/ai/mcp/overview), [llms.txt](https://llmstxt.org/), MDN [iframe](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/iframe) and [frame-ancestors](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy/frame-ancestors), the [LiveView](https://phoenix-live-view.hexdocs.pm/Phoenix.LiveView.html) and [LiveComponent](https://phoenix-live-view.hexdocs.pm/Phoenix.LiveComponent.html) docs, the [phoenix_storybook sandboxing guide](https://phoenix-storybook.hexdocs.pm/sandboxing.html), and the phoenix_storybook issue tracker. Storybook JS, Histoire and Ladle isolation behavior was not verified.
