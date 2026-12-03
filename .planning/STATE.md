---
gsd_state_version: "1.0"
milestone: v0.9
milestone_name: Story Model and Catalog
current_phase: 10
current_phase_name: Story Model and Catalog
status: executing
Phase 10 current Book sidebar and Journeys listing are implemented on branch phase/10-story-model-and-catalog at source head 0c964ec with the local review candidate based on that commit. Owner visual acceptance and hosted verification are pending.
last_updated: "2026-12-03T01:54:00Z"
last_activity: 2026-12-02
The current working tree includes the current Book sidebar, Book and Journeys overviews, and Story links for authored components. Current core and floor host tests and focused headless Chrome checks passed.
state_head: 0c964ecf5db2aead65a31c15eff096024f987488
progress:
  total_phases: 1
  completed_phases: 0
  total_plans: 5
  completed_plans: 5
---

# Project State

## Project Reference

See [PROJECT.md](PROJECT.md) (updated 2026-12-01), [ROADMAP.md](ROADMAP.md), the
[v0.8 closeout](milestones/v0.8-CLOSEOUT.md),
[v0.8 archive roadmap](milestones/v0.8-ROADMAP.md),
[v0.8 requirements](milestones/v0.8-REQUIREMENTS.md),
[v0.8 audit](milestones/v0.8-MILESTONE-AUDIT.md),
[v0.8 phase evidence](milestones/v0.8-phases/),
[v0.7 closeout](milestones/v0.7-CLOSEOUT.md),
[v0.7 archive roadmap](milestones/v0.7-ROADMAP.md),
[v0.7 audit](milestones/v0.7-MILESTONE-AUDIT.md),
[v0.6 closeout](milestones/v0.6-CLOSEOUT.md),
[v0.6 archive roadmap](milestones/v0.6-ROADMAP.md),
[v0.6 audit](milestones/v0.6-MILESTONE-AUDIT.md),
[v0.5 closeout](milestones/v0.5-CLOSEOUT.md),
[v0.5 audit](milestones/v0.5-MILESTONE-AUDIT.md),
[v0.4 closeout](milestones/v0.4-CLOSEOUT.md),
[v0.4 audit](milestones/v0.4-MILESTONE-AUDIT.md),
[v0.3 closeout](milestones/v0.3-CLOSEOUT.md), the
[worktree reconciliation](references/WORKTREE-RECONCILIATION-2026-11-13.md), and the
[v0.2 closeout](milestones/v0.2-CLOSEOUT.md).

**Core value:** Every real state of a Phoenix LiveView UI, from primitive to full screen, visible, verified and explainable to humans and LLMs, built to a quality bar that is never lowered.
**Current focus:** Phase 10 — Story Model and Catalog

## Current Position

Phase: 10 (Story Model and Catalog) — executing final owner-directed catalog follow-up and verification
Plan: 5 of 5 (all 15 plan tasks have implementation; current local and human gates are tracked separately)
Status: The operator-host suite passed on both pinned lanes on the current working tree. Current headless Chrome review verified the desktop sidebar with JavaScript blocked, responsive visibility and mobile keyboard activation and focus return. Earlier hosted checks cover the previous commit. The browser follow-up also passed doubled text at four widths, narrow fixture reflow, Tab/Shift+Tab, and fallback keyboard selection. Owner visual acceptance and hosted checks for this source remain pending.
Last activity: 2026-12-03 — reconciled current checkout and ran Phase 10 follow-up checks


## Active Handoff

- The checkout is `~/projects/fablebook` on `phase/10-story-model-and-catalog` at `0c964ecf5db2aead65a31c15eff096024f987488` with the local review candidate based on that commit. PR #114 is open at `0c964ec`, based on main `4c4222648c8eb3e74ce35111cefcd205d00445d5`. The restarted preview at `http://127.0.0.1:43991/admin/dev/fablebook/book/operator?view=overview` serves the corrected navigation. Current browser results are in [10-BROWSER-REVIEW.md](phases/10-story-model-and-catalog/10-BROWSER-REVIEW.md). The earlier clean-copy core suite passed 506 of 507 tests and the failed intent suite passed in isolation after fixing its cloned remote ref. A fresh clean-copy core CI run passed all 507 applicable tests on the current implementation.
- v0.8 Phase 9 and v0.7 Phase 8 are delivered and archived with their receipts untouched. v0.9 Story Model and Catalog (`story-model:1`) is selected for global Phase 10; typed prerequisite `first-inspectable-book:8` is satisfied. The owner-approved scope is five reviewed plans and 15 tasks. Plans 10-01 through 10-04 remain implemented as recorded; Plan 10-05 now also carries the owner-directed hierarchy and Book overview follow-up. Previous browser observations are retained in [10-BROWSER-REVIEW.md](phases/10-story-model-and-catalog/10-BROWSER-REVIEW.md), but predate the current navigation and disclosure changes. The current overview still needs a human browser review. The updated goal-backward evidence is in [10-VERIFICATION.md](phases/10-story-model-and-catalog/10-VERIFICATION.md); do not reuse the earlier 59/61 score for the changed worktree. Historical stop/public-client and reload probes remain preserved. The phase and milestone stay open until current browser evidence, final exact-head hosted receipts, and remaining gates are resolved.
- Preserve delivered Book/Journey/Scenario navigation and stable direct URLs, Canvas/fixed-bundle renderer parity, deterministic output and fixed bundle security boundaries, production exclusion, and the owner-reviewed UI improvements. Phase 9 browser evidence remains `not-run`; Phase 8 browser observations are historical only. Plan 10-04 has a fresh local browser receipt. Existing floor advisories remain recorded; Phoenix >=1.8.17 and current dependency pins are retained.
- The guard aggregate remains open and Walking Skeleton stays blocked. The guard candidate is null, guard implementation remains unauthorized, R9 is denied and unconsumed, SEC-01/SEC-04 remain Pending, and the known local `act` no-retry stop remains in force. Phoenix >=1.8.17, root library locks and the runtime dependency closure remain unchanged; no release, deployment, or guard work is authorized.
- **Next action:** Owner reviews the distinct Dispatcher Screen and the Dispatcher recovery Journey and confirms whether the navigation, labels, and sidebar hierarchy read clearly. After that, Codex records the result, finishes any required keyboard/reflow observations, runs `bin/planning_health --stage verify --phase 10` and refreshes the projection. Keep Phase 10 open until current browser evidence and exact-head hosted receipts pass; preserve the guard aggregate, blocked Walking Skeleton, unauthorized guard implementation, denied/unconsumed R9, Pending SEC-01/SEC-04, existing floor advisories, local `act` no-retry stop, and release/deployment boundary. **Next actor:** owner for the current browser review, then Codex.

## Performance Metrics

- v0.3 plans drafted: 5; independent plan review passed; all five plans executed.
- Ten tasks were grouped across five plans and four waves. Phase 2 verification passed 5/5 must-haves with no unresolved human checks. PR #88 reviewed head `ded4af612df3346b8516f4a027772ed3d2bbd53f` merged as `3817912c861286608183c057d2e38ff7a260bd6e`; final-head CI [43449606316](https://github.com/szTheory/fablebook/actions/runs/43449606316) and main CI [43451903473](https://github.com/szTheory/fablebook/actions/runs/43451903473) passed. PR #87’s prerequisite delivery and main CI also passed; see [02-UAT.md](milestones/v0.3-phases/02-bounded-asn-1-rtt-guard-evidence/02-UAT.md), [02-SECURITY.md](milestones/v0.3-phases/02-bounded-asn-1-rtt-guard-evidence/02-SECURITY.md), and [delivery registry](references/PHASE-DELIVERIES.json).
- The v0.3 milestone audit reports all three requirements and the evidence integration flow pass; six tracked items remain nonblocking debt. See [v0.3-MILESTONE-AUDIT.md](milestones/v0.3-MILESTONE-AUDIT.md).

**Per-Plan Metrics:**

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 02 P01 | 22min | 2 tasks | 2 files |
| Phase 02 P02 | 23min | 2 tasks | 2 files |
| Phase 02 P03 | 16min | 2 tasks | 1 file |
| Phase 02 P04 | 9min | 2 tasks | 1 files |
| Phase 02 P05 | 90min | 2 tasks | 5 files |
| Phase 03 P02 | not reconstructed across resumed sessions | 2 tasks | 6 files |
| Phase 03 P03 | not captured | 2 tasks | 8 files |
| Phase 06 P01 | 17 min | 1 tasks | 2 files |
| Phase 8 P01 | 12 | 1 tasks | 1 files |
| Phase 8 P06 | 17 min | 2 tasks | 3 files |
| Phase 09 P01 | 43min | 2 tasks | 6 files |
| Phase 09 P02 | 24min | 3 tasks | 4 files |
| Phase 09 P03 | 12min | 2 tasks | 4 files |

## Accumulated Context

### Decisions and gates

- Owner’s systematic UI quality and AI-assisted dogfood direction, including recommendation-first continuity, is recorded in INT-20261113-01 and PRODUCT-ROADMAP.md. The real mailglass dogfood and authored Logistify showcase are separate proofs; v0.4 now owns the guard aggregate reconciliation prerequisite.
- Use one global sequence of ordinary integer phases across active-era milestones: v0.2 Phase 1, v0.3 Phase 2, then continue from the highest delivered integer when a later milestone activates. Historical dotted IDs are evidence identities, never executable routes (INT-20261112-04).
- v0.3 owns only `asn1ct_rtt:assert_defined/1`, `code/0` and `dependencies/1` on both pinned lanes under GRC-04–06. Independently revalidate the complete EX-107 sets, exact selection/complement and lane source identities in reviewed context before planning; a mismatch stops for rescoping (INT-20261111-13).
- Preserve the standard 100,000-token bound for other work, at most five exact source files per task, 2–3 tasks per plan, at most five plans per phase, and roughly three working days per plan. Recovery budgets ENV-03 and ENV-04 are one-time, scoped envelopes; ENV-04 is recorded in the active renewal receipt with a protected 31,000-token reserve. Count re-read source; do not truncate source/caller evidence to fit. The large `code/0` literal table uses its bounded byte-only check outside the prompt (INT-20261110-01, INT-20261111-13).
- GRC-04–06 are complete for the bounded Phase 2 slice; the complete EX-107 row, guard aggregate, installed-wide remainder and unfinished source/caller coverage remain open. Walking Skeleton remains blocked.
- SEC-01 remains Pending with Controls and first bundle / its first local slot; allocate the global integer when that milestone activates. Callback implementations, dynamic callers and native internals remain outside static proof.
- Preserve original source/context/effort limits, actual-library-collision stops, Macro caller-AST and explanation checkpoints. Do not resume the halted old five-slot decomposition.
- Five older artifacts are acknowledged and unresolved. Three legacy deferrals retain immutable original bytes and statuses; the new closeout receipt owns their acknowledgement. No quality threshold, requirement or safety stop is waived.
- Scheduled UAT/observations, clearance C1–C10 and visual acceptance retain their existing owners. Missing scheduled history remains not-run. See [CARRY-FORWARD.md](migrations/2026-11-11-milestone-reset/CARRY-FORWARD.md).
- The previous primary checkout changes are preserved on a local archive branch before `~/projects/fablebook` returns to `main`; old recovery worktrees and the separate brand-intake branch/assets remain preserved. No release, deployment, brand application or new scope is included.

### Pending Todos

Phase 9 is delivered and BND-01–05 are complete. The [milestone audit](milestones/v0.8-MILESTONE-AUDIT.md) records non-blocking traceability, UI, and floor dependency follow-ups. Future product work remains in the [rolling roadmap](references/PRODUCT-ROADMAP.md) and requires its own scope review and delivery prerequisites. Preserve the guard aggregate, Walking Skeleton, denied/unconsumed R9, Pending SEC-01/SEC-04, and the local `act` stop.

### Blockers and concerns

The pre-plan membership/source-identity, connected-source, context-sizing, and effort gates passed for the exact pinned-lane scope. Core, floor, and integration outputs are complete; independent review, focused/full lane receipts, exact PR-head CI, merged PR/main CI, and 5/5 goal verification support GRC-04–06. High-severity delivery threat T-02-08 is closed. Four medium collision-verification findings remain explicitly open below the configured high blocking threshold; no actual collision is claimed, no production guard was added, and the manual owner stop remains binding. The static-only boundary, full EX-107 remainder, Walking Skeleton block, and SEC-01 Pending status are unchanged.

### Roadmap Evolution

- Phase 4: Evidence-only source and gap provenance closure remains separate from Phase 3 delivery. INT-20261117-01 rebases only their bounded recovery budget; Phase 4 still adds evidence only and does not close Phase 3.
- Phase 5: INT-20261118-05 authorized four keyed EX-177 rows across core/floor and the unchanged 9,712-row complement. The later saved discovery supplied source identity/span facts for the Phase 6 supplement; package-wide caller closure remains open, R9 remains unconsumed, and the aggregate stays open.

## Delivered work and archive

PR #85 is squash-merged from reviewed/tested `a90ef1d` at actual main `fb2e31b`.
Required [candidate CI](https://github.com/szTheory/fablebook/actions/runs/43124394402)
and actual [main CI](https://github.com/szTheory/fablebook/actions/runs/43138409677)
passed. Fresh closeout reads confirm merged identity and current main; guarded
implementation bytes match. [01-MERGE.md](milestones/v0.2-phases/01-bounded-guard-continuation/01-MERGE.md)
and the append-only [delivery registry](references/PHASE-DELIVERIES.json) own
immutable delivery facts. The [milestone audit](milestones/v0.2-MILESTONE-AUDIT.md)
remains passed for its selected scope; older deferrals make the archive an
explicit `override_closeout`, not a failed scoped audit.

[Roadmap](milestones/v0.2-ROADMAP.md), [requirements](milestones/v0.2-REQUIREMENTS.md),
[phase evidence](milestones/v0.2-phases/), [pre-close state](milestones/v0.2-STATE.md)
and [full closeout](milestones/v0.2-CLOSEOUT.md) preserve history. Original phase
files and the audit were moved byte-for-byte. The v0.1 cycle remains superseded
and incomplete; its archive and migration manifests remain immutable.

PR #82 and the three earlier release-contract/CI-gate/floor-reporting quick tasks
are already delivered with their recorded green receipts. PR #83 delivered the
numbering reset; PR #84 delivered lifecycle repairs, not guard implementation.
The [migration receipt](migrations/2026-11-11-milestone-reset/README.md) and
[repair delivery](audits/2026-11-11-planning-health/DELIVERY.json) retain their facts.

### Quick Tasks Completed

| # | Description | Date | Commit | Directory |
|---|-------------|------|--------|-----------|
| 261110-nhq | Harden release-workflow contracts | 2026-11-10 | 22c24b6 | [261110-nhq](quick/261110-nhq-harden-the-release-workflow-contracts-fo/) |
| 261110-she | Harden ci-gate predicate contracts | 2026-11-10 | 5a1a018 | [261110-she](quick/261110-she-harden-the-ci-gate-predicate-contracts-f/) |
| 261110-v8d | Correct floor-version not-run reporting | 2026-11-10 | 95ba228 | [261110-v8d](quick/261110-v8d-correct-the-floor-version-check-s-not-ru/) |

## Archive compatibility delivery

[PR #86](https://github.com/szTheory/fablebook/pull/86) delivered the one-file
requirements-contract fix separately from the intent/requirements archival
(ADR 0021). The owner approved exact candidate `5af1ec1` in INT-20261112-02;
actual squash merge `af83701` has complete candidate tree equality and successful
[main CI](https://github.com/szTheory/fablebook/actions/runs/43145523755).
Native post-removal planning checks pass on core and floor. The local archive
checkout contains that exact merged test file; every non-planning byte matches
actual main. Its history reconciles that actual merge as an ancestor while
retaining the newer archive tree. This is maintenance, not a new phase delivery
or aggregate closure. The annotated v0.2 tag remains local.

## Deferred Items

Items explicitly acknowledged at this milestone close; existing unresolved
statuses and owners remain authoritative. Full sanitized scan text and the
immutable-source acknowledgement exception are in [v0.2-CLOSEOUT.md](milestones/v0.2-CLOSEOUT.md).

| Category | Item | Status | Deferred At | Milestone |
|----------|------|--------|-------------|-----------|
| seeds | SEED-261125-rga | dormant; acknowledged at close | 2026-11-26 | v0.7 |
| verification_gaps | Phase 04 / 04-VERIFICATION-GAPS-FOUND.md | stale historical report; acknowledged, underlying verdict preserved | 2026-11-19 | v0.4 |
| debug_sessions | ci-timing-release-blocker | diagnosed; writer acknowledgement | 2026-11-11 | v0.2 |
| seeds | SEED-261110-iry | dormant; writer acknowledgement | 2026-11-11 | v0.2 |
| deferred_items | archived v0.1 / 01.1 / deferred-items.md: IN-02 smoke route positive control | unresolved; acknowledged in closeout | 2026-11-11 | v0.2 |
| deferred_items | archived v0.1 / 01.1 / deferred-items.md: SEC-02 fixture-only story-beam exclusion | unresolved; acknowledged in closeout | 2026-11-11 | v0.2 |
| deferred_items | archived v0.1 / 01.1 / deferred-items.md: scheduled security registry failure | unresolved; acknowledged in closeout | 2026-11-11 | v0.2 |
| deferred_items | archived v0.1 / 01.1 / deferred-items.md: IN-02 smoke route positive control | unresolved; re-acknowledged at closeout | 2026-11-20 | v0.6 |
| deferred_items | archived v0.1 / 01.1 / deferred-items.md: SEC-02 fixture-only story-beam exclusion | unresolved; re-acknowledged at closeout | 2026-11-20 | v0.6 |
| deferred_items | archived v0.1 / 01.1 / deferred-items.md: 01.1-01 transient security registry fetch failure | unresolved; re-acknowledged at closeout | 2026-11-20 | v0.6 |
| seeds | SEED-261112-sln | dormant; acknowledged at close | 2026-11-13 | v0.3 |
| deferred_items | Phase 02 / deferred-items.md: local act concurrency.queue limitation | deferred; acknowledged at close | 2026-11-13 | v0.3 |
| deferred_items | Phase 09 / deferred-items.md: existing floor lock advisories (`phoenix_live_view` 1.2.9; `plug` 1.20.3) | open; acknowledged at close | 2026-12-01 | v0.8 |

## Session Continuity

**Last session:** 2026-12-03T01:54:00Z
**Stopped at:** Dispatcher now opens a distinct Screen page with an authored Scenario in the Canvas. The Journey route and Book/Journeys navigation remain available. Preview restarted. Current browser and core/floor operator-host checks passed. Verification remains open for owner visual acceptance, additional browser observations, and current hosted receipts.
**Resume file:** .planning/phases/10-story-model-and-catalog/10-VERIFICATION.md

Current checkout: `~/projects/fablebook`, branch `phase/10-story-model-and-catalog`, source head `0c964ecf5db2aead65a31c15eff096024f987488` plus uncommitted UI and planning edits. The task-owned preview remains on `127.0.0.1:43991` for the owner. The previous planning directory ownership errors did not reproduce. `bin/planning_health --stage verify --phase 10` passed, while `--stage ship` requires phase verification to pass.

Preserve the open guard aggregate, blocked Walking Skeleton, unauthorized guard implementation, denied/unconsumed R9, Pending SEC-01/04, and local `act` no-retry stop. No release, deployment, merge, or next-milestone start is authorized by this handoff.

## Decisions

- [Phase 02]: Core evidence reuses the locked lane-specific resolver and pins full file and span digests for the RTT targets and direct callers.
- [Phase 02]: GRC-04–06 passed within the bounded selected slice; full EX-107 and wider safety obligations stay open.
- [Phase 02]: Floor evidence binds exact spans and callers for all three selected RTT functions to the pinned floor archive.
- [Phase 02]: Floor code/0 literal data is validated only by anchored byte grammar; runtime behavior, dynamic callers, native internals, and SEC-01 remain unproven.
- [Phase 02]: Use the immutable audit-budget records as exact membership baselines and compare each live lane against its own set.
- [Phase 02]: Keep the Phase 2 3/174 partition separate from the historical 13/164/161 partition.
- [Phase 02]: Use lane-specific selectors for floor and integration checks so each run resolves its pinned source set.
- [Phase 02]: Static source evidence does not establish runtime behavior, dynamic callers, native internals, or SEC-01 safety.
- [Phase 02]: The owner selected separate deliveries. PR #87 and PR #88 both merged with matching final-head/main CI receipts; final Phase 2 verification binds to the reviewed source slice and preserves wider gates.
- [Phase 02]: T-02-08 is closed against actual merge/main receipts. T-02-11 and T-02-SC close for their recorded events; four medium collision-verification limitations remain open below the high blocking threshold, with the manual D-06 owner stop binding.
- [Phase 03]: Preserve only lane/hash-scoped caller edges when source identity is proven; record all other graph and callback coverage as keyed gaps.
- [Phase 03]: Treat the saved EX-010 graph projection as scoped historical evidence, not a complete current graph or a dynamic-caller absence claim.
- [Phase 03]: Keep candidate null and recommendation disabled while any required source, graph, callback, or delegate gap remains.
- [Phase 03]: Keep candidate null because both evidence lanes remain incomplete and candidate-specific effort is unknown against the three-working-day limit.
- [Phase 03]: Bind all scope counts and pending-complement digests to the immutable lane records and compact keyed projection.
- [Phase 06]: Phoenix source paths remain recorded values and are excluded from the checker read allowlist. — The checker must not inspect the recorded Phoenix source targets; it reads only the approved saved evidence files.
- [Phase 06]: One observed direct run/1 call per lane is not exhaustive caller closure. — The reviewed discovery establishes only one observed direct call per lane; dynamic, delegated, callback, and external callers remain open.
- [Phase 8]: The Canvas source styling and source-check boundary remain unchanged; meet the narrow layout through catalog-shell spacing while keeping compact Scenario targets at 44px. — This closes the approved UI-SPEC gaps without changing authored Canvas content, source custody, or the fixed navigation contract.
- [Phase 09]: Plan 09-01 uses one fixed compiled Scenario and the shared disconnected Canvas renderer.
- [Phase 09]: The Owner approved a documented required `:scenario` attr of type `:map` on `Fablebook.Render.operator_content/1`, with no declared slots. Plan 09-02 implemented and verified the exact Phoenix declaration and bundle projection; phase requirements remain pending until the phase-level criteria resolve.
- [Phase 09]: Use the Owner-approved documented required :scenario attr of type :map on Fablebook.Render.operator_content/1; declare no slots.
- [Phase 09]: Keep BND-01 through BND-05 pending until Phase 09 criteria resolve; Plan 09-02 verifies BND-02 and BND-04 coverage.
- [Phase 09]: Restrict the operator host Storybook compile path to dev/test and prove the bundle task and helper are absent from production.
- [Phase 09]: Keep BND-01 through BND-05 pending until Phase 09 criteria resolve; Plan 09-03 contributes local command, host-suite and production-boundary evidence.

### Blockers

- The metadata index records membership, not source proof. Keyed target-source/gap provenance, coverage-flag caller derivation and the nested SIZING digest recipe remain unresolved. Candidate remains null; implementation unauthorized; aggregate gate open; SEC-01 Pending; Walking Skeleton blocked.
- Phase 9's phase verification passed 8/8, all five BND requirements are complete, exact-head and main CI passed, and T-09-09 is closed against those receipts. Remaining v0.8 debt and carried safety boundaries are recorded in the [milestone audit](milestones/v0.8-MILESTONE-AUDIT.md).

## Feedback carried into future planning

The [updated North Star](intent/NORTH-STAR.md#from-a-brand-brief-to-a-tested-interface) captures the brand brief to tested-interface workflow. [Accrue Storybook evidence](research/2026-12-02-accrue-storybook-workflow.md) provides local adopter context for testable coverage, honest rendering evidence and reducing repeated steering. Use both in future milestone discovery. The [Accrue session handoff](research/2026-12-03-accrue-ui-review-handoff.md) adds five concrete review cases and recommends payment and partial refund as a later adopter benchmark.

The [Phase 10 feedback map](references/PRODUCT-ROADMAP.md#phase-10-feedback-follow-through) links the original owner feedback to the current navigation changes and the existing owners for Journey authoring, coverage, visual review, and machine-readable exports. Use Dispatcher recovery as the reference case for the planned render and manifest groundwork once Phase 10 is delivered. [Owner instruction](intent/sources/2026-12-02-06-carry-feedback-into-milestones.md).

## Operator Next Steps

The canonical planning checkout is `~/projects/fablebook` on `phase/10-story-model-and-catalog` for the selected v0.9 Phase 10. PR #114 is open at the exact-head green candidate noted above. The local operator host is available at `http://127.0.0.1:43991/admin/dev/fablebook/book/operator` for the pending owner review.

**Next action:** Owner reviews the [Dispatcher Screen](http://127.0.0.1:43991/admin/dev/fablebook/book/operator/screen/dispatcher_screen) and [Dispatcher recovery Journey](http://127.0.0.1:43991/admin/dev/fablebook/book/operator/journey/dispatcher_recovery) for navigation and visual hierarchy. Codex then records the result in 10-UAT.md, runs `bin/planning_health --stage ship --phase 10` after phase verification passes, and obtains hosted CI and canary results for the reviewed commit. Do not merge or close v0.9 before those gates pass. **Next actor:** owner, then Codex.
