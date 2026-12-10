---
phase: 22-canvas-containment-core
plan: 05
tested_revision: c0151c24698f6d8bed31bd2e9d09f7f17b00eed9
requirements: [CTAIN-01, CTAIN-02, CTAIN-03, CTAIN-04, CTAIN-06, CTAIN-07]
status: gaps_found
accepted: INT-20261209-07
audit_acknowledged:
  milestone: v0.16
  at: 2026-12-09
  status: gaps_found
---

# Phase 22 Verification

Tested revision `c0151c24698f6d8bed31bd2e9d09f7f17b00eed9` is the head of branch `gsd/22-05-event-log` holding all plan 22-05 code (this ledger is the commit after it). Phase base for diffs: `a131c54`. Results use `pass` (command, tested revision and hosted exact-head run link, `source: automated`), `local-pass` (ran locally; the hosted receipt is the required checks on the final head of the 22-05 PR, whose link goes in the PR description because a file inside that head cannot name its own run), `partial`, `not-met`, `deferred` and `not-run` (did not run; never a pass). Owner direction: INT-20261209-04, INT-20261209-06, INT-20261109-01.

## Requirements

| Item | Result | Source | Evidence |
|---|---|---|---|
| CTAIN-01 | pass | automated | The macro emits the `live_session :fablebook_canvas` (`layout: false`) and `hosts/vanilla` serves a Scenario through its own pipeline with no hand-written canvas route (`hosts/vanilla/test/vanilla_web/canvas_route_test.exs`). `hosts/operator` keeps its hand-written route and `hosts/operator/test/bundle_test.exs` and `catalog_ui_test.exs` fetch it unchanged: hosted partition 3 is the operator receipt, not a local run. Plan 22-02, PR #160, head `292502fdb207ac03bb311ed318cf27ce4e5e7ff3`, https://github.com/szTheory/fablebook/actions/runs/48461084987 (success). |
| CTAIN-02 | pass | automated | Adversarial fixtures (raise, throw, exit, 2000 ms timeout, 8_000_000-word heap cap, markup failure) each show the typed panel inside their own canvas with workbench and sibling alive, each with a failing control and negative control (`hosts/vanilla/test/vanilla_web/canvas_containment_test.exs`, `test/fablebook/canvas_test.exs`). A component-embedding Scenario whose function component raises at render time shows the typed panel through the child probe. A LiveComponent `handle_event` crash is proven isolated only (crashed canvas pid DOWN, workbench and sibling alive, fresh mount renders), per INT-20261209-06: typed panel for render-time failures only, no panel after a LiveComponent crash. The residual is the `not-met` row below. Plan 22-03, PR #161, head `b9cadcdccd4b367c49813b73e9868e4e1d6f23ab`, https://github.com/szTheory/fablebook/actions/runs/48465188509 (success). |
| CTAIN-03 token | pass | automated | Forged, expired, tampered and absent tokens (`hosts/vanilla/test/vanilla_web/canvas_token_test.exs`, `test/contract/canvas_token_pin_test.exs`); rejected tokens never run the Scenario. Plan 22-04, PR #162, head `99a128b4620829f0cab24b934f5abaac0342e3fd`, https://github.com/szTheory/fablebook/actions/runs/48467905712 (success). Q46 (late reconnect shows the typed panel) is pending owner confirmation. |
| CTAIN-03 event log | pass | automated | String-only entries, payload at most 4096 bytes, at most 50 entries, scoped to the canvas topic (broadcast only with a verified topic, `broadcast_from`, workbench validates before storing, sibling canvas does not record it). StreamData property (150 runs) over arbitrary names, params and messages leaves the atom count unchanged, with a negative control (`String.to_atom/1`) that the helper detects. `mix test test/fablebook/canvas_log_test.exs` and `hosts/vanilla/test/vanilla_web/canvas_events_test.exs`. Hosted receipt: required checks on the final head of the 22-05 PR, link in the PR description. Hosted exact-head CI: [run 48470772543](https://github.com/szTheory/fablebook/actions/runs/48470772543) (PR #163, head 03fc389). |
| CTAIN-04 | pass | automated | An unknown event (including one named like a workbench event, 10 KB params, markup names) records "Event recorded: name" and leaves the Scenario intact; a patch to another valid or malformed canvas path records "Would navigate to /path" and never switches Scenario or shows the unavailable panel; an unhandled message records "Message ignored"; 60 events leave 50. The canvas session is `layout: false` (plan 22-02 `router_canvas_test`). `hosts/vanilla/test/vanilla_web/canvas_events_test.exs`. Hosted receipt: PR description. Hosted exact-head CI: [run 48470772543](https://github.com/szTheory/fablebook/actions/runs/48470772543) (PR #163, head 03fc389). |
| CTAIN-05 | deferred | n/a | Deferred to the next milestone, not weakened and not delivered in v0.16 (`.planning/REQUIREMENTS.md`, CTAIN-05). |
| CTAIN-06 | partial | automated | SEC-03 and the QUALITY-PERF-SRE checklist no longer list the iframe `sandbox` attribute as a control and ADR 0003 records the per-tile lazy iframe default with its reversal trigger; claims guarded by added contract files. Plan 22-01, PR #159, head `286eb85e7611565b8dd6b6ee65d2bcc23bdad810`, https://github.com/szTheory/fablebook/actions/runs/48458987130 (success). Never `pass` as a whole: see the next row. |
| CTAIN-06 security guide clause | not-met | n/a | No security guide exists; the clause is deferred by the owner in INT-20261209-06 and recorded not met. |
| CTAIN-07 | pass | automated | `ci.yml` is 247 lines, `.github/workflows/` holds 3 files, `git diff --name-only a131c54 HEAD -- .github` is empty, no new job. Every `test/contract` change since the phase base is an added file (`canvas_caps_pin_test.exs`, `canvas_containment_pins_test.exs`, `canvas_token_pin_test.exs`), allowed beside `lib/**` by INT-20261209-06; no existing contract or operator test was edited. Server-side containment rows above carry their hosted links; rows that depend on 22-05 code await its hosted run. Hosted exact-head CI: [run 48470772543](https://github.com/szTheory/fablebook/actions/runs/48470772543) (PR #163, head 03fc389). |

## Not run and not met

| Item | Result | Source | Evidence |
|---|---|---|---|
| Rendered-iframe fidelity (real app.css, fonts, hooks) | not-run | n/a | No browser ran; only server-rendered markup was asserted. |
| DOM-level isolation of the iframe | not-run | n/a | No browser ran; isolation is proven by separate LiveView processes only. |
| navigate and href interception in a browser | not-run | n/a | Only the server-side `handle_params` absorption ran; a real link click or `phx-click` navigation was not exercised. |
| FablebookCanvas hook on hosts/vanilla | not-run | n/a | The hook exists only in the operator host assets; vanilla loads none. |
| Panel styling without operator CSS | not-run | n/a | No canvas UI-SPEC exists; panel and log copy are small fixed text, no visual baseline created or accepted. |
| Visible workbench event log presentation | not-run | n/a | Both logs are `hidden`; no visible presentation was built or reviewed by the owner. |
| Local operator host run | not-run | n/a | `bin/verify_operator_host` was not run; only the operator test directory was run locally as `cd hosts/operator && MIX_ENV=test mix test` (85 passed) but that is not the hosted partition-3 receipt. |
| One-reload observation of the connected iframe src | not-run | n/a | Needs a browser; the src stability was asserted server-side only. |
| LiveComponent callback failure (mount, update, render, handle_event) typed panel | not-met | n/a | These callbacks run in the canvas process during LiveView's diff; with public APIs only the crash ends that canvas (per-tile iframe) with no panel, and ADR 0005 forbids remembering it; handle_event lowered by INT-20261209-06, mount, update and render pending owner confirmation as Q47. |

No canvas UI-SPEC exists for this phase (small fixed panel copy from plans 22-03 and 22-04 plus hidden logs); no visual baseline was created or accepted. The hosted partition-3 run, not a local run, is the operator receipt.

## Commands run at the tested revision

| Command | Exit | Result |
|---|---|---|
| `mix test test/contract test/planning` | 0 | 592 passed, 16 excluded (tagged floor, prod_guard, release) |
| `mix test test/fablebook` plus canvas pin files, `style_attr_test`, `banned_calls_test` | 0 | 784 passed (32 properties) |
| `bin/verify_vanilla_host` | 0 | 43 passed, dev compile with warnings as errors, hex.audit |
| `cd hosts/vanilla && MIX_ENV=test mix test --warnings-as-errors` | 0 | 43 passed |
| `cd hosts/operator && MIX_ENV=test mix test` | 0 | 85 passed (local; not the hosted receipt) |
| `mix format --check-formatted`, `mix compile --warnings-as-errors`, `mix credo --strict`, `mix xref graph --format cycles --label compile-connected --fail-above 0`, `mix dialyzer` | 0 | no issues, no cycles, 0 dialyzer errors |
| `wc -l .github/workflows/ci.yml` and `ls .github/workflows` | 0 | 247 lines, 3 files |
| `git diff --name-only a131c54 HEAD -- .github` | 0 | empty |
| `git diff --name-status a131c54 HEAD -- test/contract` | 0 | three `A` entries only |

## CI performance review (CI-PERFORMANCE.md item 8)

Elapsed hosted run time (run created to updated, from `gh run list`): PR #159 283 s, PR #160 309 s, PR #161 393 s, PR #162 290 s. These are whole-run elapsed times, not a per-job critical-path breakdown; the plan changes added test files and tests inside the existing partitions. No `ci.yml` change was made: no safe measured reduction is shown by these whole-run times (the PR #161 run is the one slower outlier and is not repeated), so changing job structure is not justified; every gate and all coverage are preserved. Per-job critical-path timing was not collected in this phase.

## Next

Next command: `/gsd-verify-work 22`, to review this ledger and the not-run rows with the owner. The 22-05 PR is not merged by this plan; its exact-head hosted run link goes in the PR description. Plans 22-01 to 22-04 are merged and independent of this one.
