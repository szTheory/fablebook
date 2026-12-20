# Phase 24: Canvas browser proofs and e2e lane - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-19
**Phase:** 24-canvas-browser-proofs-and-e2e-lane
**Areas discussed:** E2E lane architecture, CSP and host fidelity, Hook registration, Navigation interception, Isolation and reload proofs, Ledger verdicts

---

## E2E lane architecture

| Option | Description | Selected |
|--------|-------------|----------|
| Pinned Playwright container + exact npm package + `server: true` under `mix test` | Matches ADR 0011's pinned runner and image; browsers preinstalled; one job | ✓ |
| `ubuntu-24.04` + `npx playwright install --with-deps` | No container-job risk, but not the pinned container and not digest-pinned | |
| Pinned container + `mix phx.server` background | Exercises the dev server path but adds a readiness race and orphan-process risk | |

**User's choice:** Decided autonomously from the research fan-out and adversarial pass.
**Notes:** The lane shape is contract-clean: `ci_shape_test` already admits an `e2e` Node job and derives `ci-gate` needs. The image lacks `make`/`gcc`, so a `build-essential` step is required for `lazy_html`'s precompiled fallback.

---

## CSP and host fidelity

| Option | Description | Selected |
|--------|-------------|----------|
| Canvas-only `:browser_csp` pipeline on vanilla, gated on `FABLEBOOK_E2E` | Uses the real `canvas_pipeline` macro option; dev host stays stock | ✓ |
| Nonce CSP on vanilla's whole `:browser` pipeline | Literal but makes the dev fixture non-stock and changes the existing host suite | |
| Keep stock CSP and prove the nonce clause on `hosts/operator` | Honest but fails roadmap criterion 1 as written | |
| Second host `hosts/vanilla-csp` | Violates ADR 0020's "no third app" | |

**User's choice:** Decided autonomously from the research fan-out and adversarial pass.
**Notes:** Vanilla has no `@font-face`, so "fonts applied" is proved as the host's configured sans stack; a font-file proof is `not-run` on vanilla and belongs to the operator host. The operator's nonce precedent never assigns the nonce to the conn, so the plan must add the assign.

---

## Hook registration

| Option | Description | Selected |
|--------|-------------|----------|
| Copy `FablebookCanvas` + `announceCanvasState` into vanilla's `app.js` | ADR 0018 copy-paste; proves the real hook code | ✓ |
| Library-shipped JS asset | Single source, but new public asset surface and installer work | |
| Colocated hook in the canvas template | Does not work: library colocated assets land under the host's `phoenix-colocated/<host>`, not `fablebook` | |
| Installer wiring | The real adopter fix, but out of this phase | |

**User's choice:** Decided autonomously.
**Notes:** The library emits `phx-hook="FablebookCanvas"` but ships no registration; that adopter gap is recorded as an install/DX follow-up.

---

## Navigation interception

| Option | Description | Selected |
|--------|-------------|----------|
| Hook intercepts same-origin anchors/forms + server `fablebook_navigate` clause | Satisfies FIDEL-05 literally; real containment; URL stays | ✓ |
| LiveView `.link patch` only, accept a URL change | Fails "does not leave its URL" | |
| Record row 3 `fail` | Honest but fails the roadmap criterion | |

**User's choice:** Decided autonomously; the roadmap criterion requires it.
**Notes:** New product behavior. The listener must exclude `phx-click`, `phx-submit`, `data-phx-link`, `download`, `target`, modifier keys and non-http(s) schemes, attach to the hook element and clean up in `destroyed/0`. The server clause must sit immediately before the canvas catch-all at `book_live.ex:211`.

---

## Isolation and reload proofs

| Option | Description | Selected |
|--------|-------------|----------|
| Test-only mutating Scenario with a host class + `Counter` DOM mutation; sibling canvas as a second page | CSP-safe; proves document isolation | ✓ |
| Inline `<style>` mutation | Stronger global-leak test but blocked by the nonce CSP's `style-src` | |
| No mutation fixture, mark row 2 `not-run` | Would fail FIDEL-04 | |

**User's choice:** Decided autonomously.
**Notes:** Row 8 ("one-reload observation") is proved with a `MutationObserver` on the workbench iframe `src`: at most one change after initial render.

---

## Ledger verdicts

| Option | Description | Selected |
|--------|-------------|----------|
| `24-VERIFICATION.md` with eight rows | Follows the phase-ledger convention and archives with the phase | ✓ |
| New milestone-level ledger file | Beside the audit, but outside the phase convention | |
| Edit the v0.16 audit | Rewrites history | |

**User's choice:** Decided autonomously.
**Notes:** Rows 1, 2, 3, 4, 8 `pass` only with the hosted e2e run link; 5 and 6 `not-run` out of scope; 7 `pass` annotated "hosted core partition 3; local superseded". The final-head run link goes in the PR description because a file inside the PR cannot cite its own run.

---

## Claude's Discretion

- Exact assertion wording, selector choices and the order of the four browser proof modules.
- Whether the mutating Scenario lives in `storybook/` or `test/support/adversarial/`.
- The exact `connect-src` origins for the LiveView socket in the test CSP.

## Deferred Ideas

- Library-shipped canvas hook asset and installer wiring.
- The operator's full parent status protocol on vanilla.
- A global stylesheet-leak proof for Scenario inline `<style>`.
- Real `@font-face` fidelity on `hosts/operator`.

## Decided autonomously

[auto] [CI] — Q: "Shard the e2e job?" → Selected: "No; one job" (reversible technical — a matrix would duplicate the image pull and host compile)
[auto] [CI] — Q: "Cache node_modules?" → Selected: "No" (reversible technical — removing a cache is local and cheap)
[auto] [CI] — Q: "Which ExUnit tag?" → Selected: ":browser with --only browser" (reversible technical — internal naming)
[auto] [CI] — Q: "Where does the e2e script live?" → Selected: "bin/verify_e2e" (reversible technical — a script move is local)
[auto] [Harness] — Q: "Separate MIX_ENV for e2e?" → Selected: "No; FABLEBOOK_E2E=1 gates the test env" (reversible technical — config gating)
[auto] [Hook] — Q: "Test-only mount attribute or real postMessage?" → Selected: "Real postMessage via init script" (reversible technical — test mechanism)
[auto] [Ledger] — Q: "New milestone ledger or the phase verification file?" → Selected: "24-VERIFICATION.md" (reversible technical — file placement)
