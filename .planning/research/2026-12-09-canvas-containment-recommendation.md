# Next milestone recommendation after v0.15

**Date:** 2026-12-09
**Status:** Selected by the owner for v0.16 on 2026-12-09 ([INT-20261209-04](../intent/sources/2026-12-09-04-select-v016-canvas-containment.md)).
**Checkout:** `~/projects/fablebook`, `main` synchronized with `origin/main` at `77e8e9c`; milestone start work is on `gsd/v0.16-canvas-containment`.

## Recommendation

Activate **Canvas Containment** as v0.16, global Phase 22, as a no-browser core slice. The `fablebook/2` macro owns the canvas route so `hosts/vanilla` serves a Scenario, a failing Scenario is contained in its own error panel, the workbench and canvas talk over a signed topic with a string-only truncated event log, and the `sandbox` claim is dropped. It follows the rolling roadmap's "Mid" direction and unblocks the real-component dogfood slot.

## Evidence reconciliation

| Finding | Status | Evidence |
|---|---|---|
| v0.15 is archived; no milestone was active; `main` equals `origin/main` | Changed from the prior "awaiting selection" row | `git rev-parse`, [v0.15 closeout](../milestones/v0.15-CLOSEOUT.md) |
| `fablebook/2` emits one `live_session` with one `:catalog` route; canvas routes are hand-written in `hosts/operator` | New | `lib/fablebook/router.ex:33-47`, `hosts/operator/lib/operator_host.ex:144-153` |
| `hosts/vanilla` has no canvas route, test or `FablebookCanvas` hook | New | `hosts/vanilla/lib/vanilla_web/router.ex:41` |
| CANVAS-01 is proven on the operator host only; Journey steps already use per-step lazy iframes | Still valid | v0.7 requirements; `lib/fablebook/book_live.ex:586-602, 840-846` |
| Failure handling is a generic `unavailable_state`; no timeout, heap cap or typed panel | New | `lib/fablebook/book_live.ex:1480-1497` |
| Q8 and Q23 were open; both recommended answers are now adopted | Changed | INT-20261209-04 |
| `ci.yml` is 247 of 250 lines and has no browser lane | Still valid | `.github/workflows/ci.yml`; any rendered-iframe claim stays `not-run` |
| Release PR #21 is red because issue #89, a timing-only thread labelled `quality-regression`, is open | Still valid | `gh pr view 21`, `gh issue view 89`; untouched here |
| Q41 (`assign_new` components cannot bundle) stays deferred | Still valid | OPEN-QUESTIONS Q41 |

## Bounded scope

- Macro-owned canvas route proven on `hosts/vanilla` and still on `hosts/operator`.
- Contained error panel for raise, throw, exit, a 2 s timeout, a heap cap and a LiveComponent `handle_event` crash, proven server-side with adversarial fixtures.
- `Phoenix.Token`-signed topic with forged-token rejection; string-only, truncated, canvas-scoped event log; "Event recorded" and "Would navigate to /x".
- Placement (`:centered`, `:padded`, `:fullscreen`), the `render: :static` controller and the `phx-*` check, folded in if room remains within five plans.
- Docs: drop `sandbox` from SEC-03 and the security guide; ADR 0003 amendment for the per-tile default.
- ADR 0021 ordering: any `test/contract/**` pin lands in a separate, earlier PR.

**Keep out:** a browser or e2e lane and any `ci.yml` change, the All-scenarios grid (Workbench UX), hot reload and diagnostics (slot 2), the Doctor core, the installer, Q41 render-seam change tracking, CI partition rebalance, and every release, tag, Hex publish, version bump or deployment.

## Rolling direction (directional, not authorization)

- **Near:** v0.16 Canvas containment.
- **Mid:** a proven browser route and `ci.yml` room (ADR 0017 e2e job); Canvas diagnostics with the Doctor core split from it (owner approval at its own start); operator host fidelity receipt.
- **Later:** Installer core, Workbench UX, canon, checks and visual regression, adopter dogfood, C1 to C10 clearance. CI partition rebalance (SEED-261209-ci1) stays dormant.

## Product reality

Stays at **Runnable demo**: a Scenario served on a second host, not adopter dogfood. Browser-level isolation (duplicate ids, portals, `fixed`, `min-h-screen`) and real `app.css`, fonts and hooks in a vanilla iframe are `not-run`.

## Owner gates recorded, not acted on

Release PR #21 and issue #89 relabel; any tag push or Hex publish; whether to push local tags `v0.6` to `v0.15`; ADR 0017 amendment items; Q2, Q22, Q17.

## Sources

Four read-only lens reports from this session (Canvas readiness, CI and release state, adopter DX, adversarial security and verification), each citing repository paths above. Not run: any browser, hosted run or code execution.
