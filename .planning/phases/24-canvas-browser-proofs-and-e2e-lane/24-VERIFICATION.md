---
phase: 24-canvas-browser-proofs-and-e2e-lane
verified: 2026-12-19T23:23:28Z
status: passed
score: "6/8 pass, 2 not-run (out of scope)"
covered_files:
  - hosts/vanilla/lib/vanilla_web/plugs/browser_csp.ex
  - hosts/vanilla/test/vanilla_web/canvas_browser_containment_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_fidelity_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_navigation_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_reload_test.exs
  - hosts/vanilla/test/vanilla_web/canvas_browser_smoke_test.exs
  - bin/verify_e2e
  - .github/workflows/ci.yml
covered_digest: "sha256:3476cee99934fe4e49ff4274d314d5ee0627179a27b8a954dfc654baf4e9b23d"
behavior_unverified: 2
overrides_applied: 0
---

# Phase 24: Canvas browser proofs and e2e lane Verification Report

**Phase Goal:** Prove in a real browser, on hosted CI, that a Scenario's canvas on `hosts/vanilla` renders with the host's own CSS and font configuration, raises no `securitypolicyviolation` under a nonce CSP, mounts the `FablebookCanvas` hook, delivers a canvas event to the signed-topic log, contains a failing Scenario's typed panel and a mutating Scenario's styles and DOM, and absorbs link clicks and form submits without leaving the iframe. Close v0.16's eight `not-run` rows in a ledger with honest verdicts.

**Verified:** 2026-12-19T23:23:28Z
**Status:** passed
**Code-head hosted run:** [50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412) (event `pull_request`, head `77521a420fd665a0b73546dd19daa5e7a6891c33`, conclusion `success`). The `e2e` job is [155984247736](https://github.com/szTheory/fablebook/actions/runs/50552380412/job/155984247736), 133 s, green.

This ledger cites the code-head run because a file inside the pull request cannot cite its own final-head run; the final-head link belongs in the pull request description. The v0.16 audit is historical and is not rewritten here; the v0.17 milestone audit cross-references this ledger when it is written. Verdict vocabulary is only `pass`, `fail` and `not-run`. A check that did not run is `not-run`, never `pass`.

## Observable Truths

The eight rows are exactly the v0.16 audit's eight `not-run` rows (`v0.16-MILESTONE-AUDIT.md`, tech-debt item "Eight not-run rows"). Prose uses "UI catalog"; `#workbench-event-log` is kept only as the existing DOM identifier.

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A Scenario's canvas iframe on `hosts/vanilla` renders with the host's own CSS and font configuration (FIDEL-03). | pass | `canvas_browser_fidelity_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): parsed `app.css`, computed `text-lg`/`font-semibold` (18px/600), the host's configured sans stack on the canvas body, and zero `securitypolicyviolation` on a clean load with a `script-src` positive control. |
| 2 | DOM-level isolation: a failing Scenario's typed panel and a mutating Scenario's styles and DOM stay in their own canvas document while the UI catalog and a sibling canvas stay live (FIDEL-04). | pass | `canvas_browser_containment_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): `[data-canvas-error][data-error-type="render_failed"]` and the counter/host-styled mutation stay in their own documents; the UI catalog and a live sibling page show neither. |
| 3 | Browser navigate/href interception: a same-origin link click and a form submit are absorbed and the canvas keeps its URL (FIDEL-05). | pass | `canvas_browser_navigation_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): both targets are intercepted, the canvas pathname is unchanged, and `#workbench-event-log` records the bounded paths. Interception landed in plan 24-03, so this row is not `fail`. |
| 4 | The `FablebookCanvas` hook mounts on `hosts/vanilla` and a canvas event reaches the signed-topic log (FIDEL-06). | pass | `canvas_browser_fidelity_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): the real `fablebook:canvas` ready `postMessage` names `browser_proofs`, and a plain `phx-click` reaches the log as `Event recorded: canvas_probe`; `canvas_browser_smoke_test.exs` also enters the frame and clicks. |
| 5 | Panel styling without operator CSS. | not-run | Out of scope per roadmap criterion 5: it needs a UI-SPEC and owner review, which this phase does not own. Not a browser-proof gap. |
| 6 | Visible workbench event log. | not-run | Out of scope per roadmap criterion 5: it needs a UI-SPEC and owner review. The log is read through `evaluate` on the existing hidden `#workbench-event-log`; no visible-region proof is claimed. |
| 7 | `bin/verify_operator_host` run locally. | pass | Hosted core partition 3 in [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): hosted core partition 3; local superseded. FIDEL-08 accepts a hosted link, so the local run is not re-claimed. |
| 8 | One-reload observation: `iframe#book-canvas[src]` changes at most once after the initial render and then stays stable. | pass | `canvas_browser_reload_test.exs` on [run 50552380412](https://github.com/szTheory/fablebook/actions/runs/50552380412): a context-level `MutationObserver` records distinct `src` values; at most two (initial plus the token-signed reload), and the list does not grow on the second product-signal read. |

## Row notes

- **Font proof on vanilla (row 1).** Vanilla ships no `@font-face` and no font file. The FIDEL-03 font proof is therefore the host's configured sans stack on the canvas body; a font-file proof is `not-run` on vanilla with that reason. Do not read row 1 as a font-file pass.
- **Rows 5 and 6.** Both remain `not-run` and are out of scope for this phase per roadmap criterion 5. They are not converted into human items or passes.
- **Row 7.** The operator-host check now runs hosted on core partition 3, so the historical local invocation is superseded rather than repeated. FIDEL-08 accepts the hosted link.
- **Row 3.** The honest default without the hook change was `fail`; plan 24-03 added the capture-phase interception and the `fablebook_navigate` clause, and the browser proof passes on the code-head run.

## Out-of-scope and not-run

- Panel styling without operator CSS (row 5) and the visible workbench event log (row 6) stay `not-run` for the roadmap criterion-5 reason above.
- A font-file proof on vanilla is `not-run`; vanilla has no `@font-face` or font file.
- The operator host's full parent status protocol on vanilla (`#canvas-status`) is intentionally absent; the vanilla workbench has no consumer. This is a recorded vanilla gap, not a regression, and it is not a pass.
- A global stylesheet-leak proof for Scenario inline `<style>` is out of scope (it needs a nonce mechanism or a CSP exception).

## Policy

No gate, lane, job, test or coverage item was removed or weakened to produce this ledger. The browser proofs run in the one digest-pinned `e2e` job, which is in `ci-gate.needs`; a red `e2e` job fails the gate. No `continue-on-error`, `|| true` or `if: false` was added. The `e2e` lane is measured in `evidence/24-e2e-receipt.md` and `.planning/CI-PERFORMANCE.md`.

---

_Verified: 2026-12-19T23:23:28Z_
_Verifier: gsd-executor (plan 24-05)_
