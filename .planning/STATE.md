---
gsd_state_version: "1.0"
milestone: v0.17
milestone_name: Canvas Browser Fidelity
current_phase: 24
current_phase_name: Canvas browser proofs and e2e lane
current_plan: 5 of 5
status: verifying
stopped_at: Completed 24-05-PLAN.md
last_updated: "2026-12-19T23:28:05.233Z"
last_activity: 2026-12-19
last_activity_desc: Phase 23 complete, transitioned to Phase 24
state_head: 2ff3d552be7c2f9212554a75a886e9dbc2fc069d
progress:
  total_phases: 2
  completed_phases: 1
  total_plans: 9
  completed_plans: 9
  percent: 50
---

# Project State

## Project Reference

See [PROJECT.md](PROJECT.md) (updated 2026-12-09), [ROADMAP.md](ROADMAP.md), the [v0.15 closeout](milestones/v0.15-CLOSEOUT.md), [v0.15 audit](milestones/v0.15-MILESTONE-AUDIT.md), [v0.15 archive roadmap](milestones/v0.15-ROADMAP.md), [v0.15 requirements](milestones/v0.15-REQUIREMENTS.md), the [v0.14 closeout](milestones/v0.14-CLOSEOUT.md), [v0.14 audit](milestones/v0.14-MILESTONE-AUDIT.md), [v0.14 archive roadmap](milestones/v0.14-ROADMAP.md), [v0.14 requirements](milestones/v0.14-REQUIREMENTS.md), the [v0.13 closeout](milestones/v0.13-CLOSEOUT.md),
[v0.13 audit](milestones/v0.13-MILESTONE-AUDIT.md), [v0.13 archive roadmap](milestones/v0.13-ROADMAP.md), [v0.13 requirements](milestones/v0.13-REQUIREMENTS.md),
[v0.12 closeout](milestones/v0.12-CLOSEOUT.md), [v0.12 audit](milestones/v0.12-MILESTONE-AUDIT.md),
[v0.12 archive roadmap](milestones/v0.12-ROADMAP.md), [v0.12 requirements](milestones/v0.12-REQUIREMENTS.md),
[v0.11 closeout](milestones/v0.11-CLOSEOUT.md), [v0.11 audit](milestones/v0.11-MILESTONE-AUDIT.md),
[v0.11 archive roadmap](milestones/v0.11-ROADMAP.md), [v0.11 requirements](milestones/v0.11-REQUIREMENTS.md),
[v0.10 closeout](milestones/v0.10-CLOSEOUT.md), [v0.10 audit](milestones/v0.10-MILESTONE-AUDIT.md),
[v0.9 closeout](milestones/v0.9-CLOSEOUT.md),
[v0.9 audit](milestones/v0.9-MILESTONE-AUDIT.md),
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
**Current focus:** Phase 24 — Canvas browser proofs and e2e lane

## Current Position

Current Plan: 5 of 5
Phase: 24 (Canvas browser proofs and e2e lane) — IN PROGRESS
Plan: 24-01 complete
Status: Phase complete — ready for verification
Last activity: 2026-12-19 — Completed 24-01
Progress: [█████░░░░░] 50%


## Active Handoff

- **v0.17 started 2026-12-10** on branch `gsd/v0.17-canvas-browser-fidelity` from `main` at `07e8b77`, after v0.16 closed. The Owner selected Canvas Browser Fidelity in [INT-20261210-01](intent/sources/2026-12-10-01-select-v017-canvas-browser-fidelity.md) after the [milestone-start recommendation](research/2026-12-10-canvas-browser-fidelity-recommendation.md). Next: requirements, roadmap, then `/gsd-discuss-phase 23`. Unchanged stops: release PR #21, issue #89 (re-measure before acting), Q2/Q17/Q22, the guard aggregate, Walking Skeleton, R9, the local `act` no-retry stop; no tag push, release or deployment is authorized.

- **22-05 executed 2026-12-09** on `gsd/22-05-event-log`: `Fablebook.CanvasLog`, canvas catch-alls with hidden logs, canvas-scoped broadcast, and `phase 22` [verification ledger](phases/22-canvas-containment-core/22-VERIFICATION.md). CTAIN-03, CTAIN-04 and CTAIN-07 are `local-pass` until the PR's hosted exact-head run; CTAIN-02 residual (LiveComponent callbacks, Q47) is not-met, CTAIN-05 deferred, CTAIN-06 partial. Next: `/gsd-verify-work 22`.

- **v0.16 started 2026-12-09** on branch `gsd/v0.16-canvas-containment` from `main` at `77e8e9c`, after v0.15 closed. The Owner selected Canvas Containment and adopted the recommended Q8 and Q23 answers in [INT-20261209-04](intent/sources/2026-12-09-04-select-v016-canvas-containment.md) after the [milestone-start recommendation](research/2026-12-09-canvas-containment-recommendation.md): Phase 22, no-browser core slice, CTAIN-01 to CTAIN-07. Next: `/gsd-discuss-phase 22`. Unchanged stops: release PR #21, issue #89, Q2/Q17/Q22, the guard aggregate, Walking Skeleton, R9, the local `act` no-retry stop; no tag push, release or deployment is authorized.

- **v0.15 closed 2026-12-09.** Phases 18 to 21 Test-Suite Efficiency are delivered through PRs #146, #147, #149 to #152 and #157 with green exact-head CI; the audit is `tech_debt` with no blockers (8/8 requirements). Open owner decisions are in the [v0.15 closeout](milestones/v0.15-CLOSEOUT.md): Q44 (ADR 0015 amendment), Q43 (`tier_sweep_test.exs:851`), a durable `lint` pin, and duplicated lint on the `mix ci --partitions 4` legs. The critical path did not shrink (median 319 s against 273 s). The local annotated `v0.15` tag is unpushed.

- **v0.14 closed 2026-12-06.** Phases 15 to 17 CI Critical Path are delivered through PRs #138 to #143 with green exact-head CI; the audit is `tech_debt` with no blockers. Open owner decisions are in the [v0.14 closeout](milestones/v0.14-CLOSEOUT.md). The local annotated `v0.14` tag is unpushed.
- **v0.14 started 2026-12-05** on branch `gsd/v0.14-ci-critical-path` from `main` at `12f6095`, after v0.13 closed. The Owner selected CI Critical Path in [INT-20261205-05](intent/sources/2026-12-05-05-approve-ci-critical-path.md) after the [milestone-start recommendation](research/2026-12-05-ci-critical-path-recommendation.md): Phases 15 to 17 (baseline and memoization, split `TierSweepTest`, partition matrix), test-only, test-only, then `.github`-only per ADR 0021. Next: discuss Phase 15. Unchanged stops: release PR #21, issue #89, Q2/Q8/Q17/Q22/Q23, the guard aggregate, Walking Skeleton, the local `act` no-retry stop and the Monday 2026-12-07 Muex run; no tag push, release or deployment is authorized, and the local `v0.13` tag stays unpushed.
- **v0.13 started 2026-12-05** on branch `gsd/v0.13-fresh-host-consumer-proof` from `main` at `3ab4148`. The Owner selected Fresh-Host Consumer Proof in [INT-20261205-02](intent/sources/2026-12-05-02-approve-fresh-host-consumer-proof.md) after the [milestone-start recommendation](research/2026-12-05-next-milestone-recommendation.md); this pulls `hosts/vanilla` ahead of the Canvas slots (OPEN-QUESTIONS Q40). Q38 and Q39 and the markup allowlist were resolved earlier the same day (INT-20261205-01, PRs #129 and #130). Next: requirements, roadmap, then `/gsd-discuss-phase 14`. Owner gates unchanged and not acted on: release PR #21 (red while quality-regression issue #89 is open), any tag push, Hex publish or deployment; the first weekly nightly run with the Muex floors is Mon 2026-12-07. All inherited stops are unchanged: guard aggregate open, Walking Skeleton blocked, R9 denied, SEC-04 limited to the one-Scenario bundle, local `act` no-retry stop, local `v0.10` to `v0.12` tags unpushed.
- **v0.12 closed 2026-12-05.** Phase 13 Library Scenario Bundle is delivered through PRs #123 to #127 with green exact-head CI; the audit is `tech_debt` with no blockers. Open owner decisions: OPEN-QUESTIONS Q39 (default destination layout) and whether to widen the generic markup allowlist for form-like tags. SEC-04 is satisfied for the one-Scenario bundle only. The annotated `v0.12` tag is local and unpushed; no package release, tag publication or deployment occurred. See the [v0.12 closeout](milestones/v0.12-CLOSEOUT.md).
- **v0.12 started 2026-12-04** on branch `gsd/v0.12-library-scenario-bundle`, stacked on the unpushed runtime-switch commit `6473a0f` (from `main` at `dd4a6eb`). The Owner selected Library Scenario Bundle in [INT-20261204-09](intent/sources/2026-12-04-09-approve-library-scenario-bundle.md) after the [milestone-start recommendation](research/2026-12-04-next-milestone-recommendation.md). Next: requirements, roadmap, then `/gsd-discuss-phase 13`. All inherited stops are unchanged: guard aggregate open, Walking Skeleton blocked, R9 denied, SEC-04 Pending until proven, local `act` no-retry stop, local `v0.10`/`v0.11` tags unpushed.
- Closeout was prepared from canonical `main` reconciled to archive merge `3261cedeecfe5a332f9997f43cf6a47d50e9561d`; its final receipt commit was prepared on `gsd/v0.11-final-closeout-receipt-20261205`. Archive PR [#121](https://github.com/szTheory/fablebook/pull/121) reviewed head `2d98f64deed39128c0379b48e586105e9231adf2` and exact-head CI [47466034011](https://github.com/szTheory/fablebook/actions/runs/47466034011) passed before merge; the merged tree matched. Main CI [47467439211](https://github.com/szTheory/fablebook/actions/runs/47467439211) passed on the merge. Release-please [47467439241](https://github.com/szTheory/fablebook/actions/runs/47467439241) succeeded with publishing skipped. The annotated `v0.11` tag points to the archive merge locally and is unpushed. UAT has 12 automated passes and one accepted skipped responsive/long-content check; the Owner accepted this residual in [INT-20261204-07](intent/sources/2026-12-04-07-accept-phase12-responsive-uat-risk.md). No viewport evidence exists and no visual pass is claimed. No next milestone is selected and no Owner action is pending. Preserve the local `act` no-retry stop and all wider guard/R9/SEC-04 boundaries; do not push the tag, release, deploy, or start another milestone.
- Delivered prerequisite: `story-model@v0.9:10` selects the merged Phase 10 delivery. PR #116 fixed source-version matching and passed hosted CI before merge.
- Delivered milestone: v0.10 Phase 11, **Render Seam, Rules and Generated Tests**, completed all five reviewed plans and six requirements. Verification passed 29/29 truths, Nyquist is compliant, owner UAT passed 16/16, code and security reviews are clear, and Playwright inspected both authored Scenario states inside the real Canvas iframe. The scoped audit has 6/6 requirements, 1/1 phase, 6/6 wired paths, 4/4 flows, and zero blockers; nine older acknowledgements are carried forward. PR #117 exact-head CI [47251706305](https://github.com/szTheory/fablebook/actions/runs/47251706305) passed and merged as `1b4386219d4639b983770eac4851b27afa6fa31a`; full CI on that exact main commit passed in [47253782693](https://github.com/szTheory/fablebook/actions/runs/47253782693). Archive PR #118 reviewed head `3b5f0093ffa4346bc7b92e9113701442d25e5f41` passed exact-head CI [47258759428](https://github.com/szTheory/fablebook/actions/runs/47258759428) after a targeted floor-job rerun within the existing 15-minute limit, then merged as `d4b5487e6315f81eef614db7989d6605366d75f6`; merged-main CI [47262430599](https://github.com/szTheory/fablebook/actions/runs/47262430599) passed. [Closeout](milestones/v0.10-CLOSEOUT.md) · [audit](milestones/v0.10-MILESTONE-AUDIT.md) · [delivery registry](references/PHASE-DELIVERIES.json)
- Current position: v0.11 Phase 12 and archive PR #121 are delivered; the final closeout state and CI performance review are recorded. The scoped SEC-01 acceptance is complete; the wider guard aggregate remains open and SEC-04 remains Pending. UAT has 12 automated passes and one Owner-accepted unobserved responsive/long-content check; no visual pass is claimed. The closeout receipt records this residual, nine carried acknowledgements, exact-head and main CI, and the measured CI efficiency review. No next milestone is selected. See the [v0.11 archive](milestones/v0.11-ROADMAP.md), [requirements](milestones/v0.11-REQUIREMENTS.md), [audit](milestones/v0.11-MILESTONE-AUDIT.md), and [phase evidence](milestones/v0.11-phases/).
- Preserve the guard aggregate open, Walking Skeleton blocked, candidate null, guard implementation unauthorized, R9 denied and unconsumed, SEC-04 limited to the one-Scenario bundle, and the local `act` no-retry stop. No tag publication, release or deployment is authorized.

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
| Phase 11 P11-01 | 31 | 3 tasks | 4 files |
| Phase 11 P11-02 | 23 | 3 tasks | 4 files |
| Phase 11 P03 | 33min | 3 tasks | 6 files |
| Phase 11 P04 | 28min | 2 tasks | 5 files |
| Phase 13 P01 | 40 min | 3 tasks | 10 files |
| Phase 13 P02 | 55 min | 3 tasks | 7 files |
| Phase 13 P03 | 80min | 3 tasks | 7 files |
| Phase 13 P04 | 3h | 3 tasks | 13 files |
| Phase 13 P05 | ~3h | 3 tasks | 14 files |
| Phase 14 P01 | 30m | 3 tasks | 46 files |
| Phase 14 P02 | 40min | 2 tasks | 1 files |
| Phase 14 P03 | 40min | 2 tasks | 3 files |
| Phase 14 P04 | 30min | 2 tasks | 4 files |
| Phase 15 P02 | 60min | 3 tasks | 1 files |
| Phase 16 P01 | 40min | 3 tasks | 7 files |
| Phase 16 P02 | 90min | 3 tasks | 7 files |
| Phase 16 P03 | ~120min | 3 tasks | 11 files |
| Phase 16 P04 | 25min | 3 tasks | 2 files |
| Phase 18 P01 | 20min | 3 tasks | 2 files |
| Phase 18 P02 | 30min | 3 tasks | 2 files |
| Phase 18 P03 | 10min | 3 tasks | 2 files |
| Phase 18 P04 | 45min | 3 tasks | 13 files |
| Phase 19 P01 | approx 1h | 3 tasks | 6 files |
| Phase 19 P02 | 3h | 3 tasks | 3 files |
| Phase 19 P03 | about 2h | 3 tasks | 9 files |
| Phase 22 P01 | 20min | 3 tasks | 9 files |
| Phase 22 P03 | approx 1h | 3 tasks | 9 files |
| Phase 23 P01 | 40min | 3 tasks | 6 files |
| Phase 23 P02 | 75 min | 3 tasks | 4 files |
| Phase 24 P01 | 9min | 2 tasks | 8 files |
| Phase 24 P02 | 10min | 2 tasks | 9 files |
| Phase 24 P03 | 30min | 2 tasks | 4 files |
| Phase 24 P04 | 4min | 2 tasks | 2 files |
| Phase 24 P05 | 9min | 3 tasks | 8 files |

## Accumulated Context

### Decisions and gates

- Owner’s systematic UI quality and AI-assisted dogfood direction, including recommendation-first continuity, is recorded in INT-20261113-01 and PRODUCT-ROADMAP.md. The real mailglass dogfood and authored Logistify showcase are separate proofs; v0.4 now owns the guard aggregate reconciliation prerequisite.
- Use one global sequence of ordinary integer phases across active-era milestones: v0.2 Phase 1, v0.3 Phase 2, then continue from the highest delivered integer when a later milestone activates. Historical dotted IDs are evidence identities, never executable routes (INT-20261112-04).
- v0.3 owns only `asn1ct_rtt:assert_defined/1`, `code/0` and `dependencies/1` on both pinned lanes under GRC-04–06. Independently revalidate the complete EX-107 sets, exact selection/complement and lane source identities in reviewed context before planning; a mismatch stops for rescoping (INT-20261111-13).
- Preserve the standard 100,000-token bound for other work, at most five exact source files per task, 2–3 tasks per plan, at most five plans per phase, and roughly three working days per plan. Recovery budgets ENV-03 and ENV-04 are one-time, scoped envelopes; ENV-04 is recorded in the active renewal receipt with a protected 31,000-token reserve. Count re-read source; do not truncate source/caller evidence to fit. The large `code/0` literal table uses its bounded byte-only check outside the prompt (INT-20261110-01, INT-20261111-13).
- GRC-04–06 are complete for the bounded Phase 2 slice; the complete EX-107 row, guard aggregate, installed-wide remainder and unfinished source/caller coverage remain open. Walking Skeleton remains blocked.
- v0.11 satisfied SEC-01 for the bounded controls and URL input scope. The wider guard aggregate remains open; callback implementations, dynamic callers and native internals remain outside that scoped proof.
- Preserve original source/context/effort limits, actual-library-collision stops, Macro caller-AST and explanation checkpoints. Do not resume the halted old five-slot decomposition.
- Five older artifacts are acknowledged and unresolved. Three legacy deferrals retain immutable original bytes and statuses; the new closeout receipt owns their acknowledgement. No quality threshold, requirement or safety stop is waived.
- Scheduled UAT/observations, clearance C1–C10 and visual acceptance retain their existing owners. Missing scheduled history remains not-run. See [CARRY-FORWARD.md](migrations/2026-11-11-milestone-reset/CARRY-FORWARD.md).
- The previous primary checkout changes are preserved on a local archive branch before `~/projects/fablebook` returns to `main`; old recovery worktrees and the separate brand-intake branch/assets remain preserved. No release, deployment, brand application or new scope is included.

### Pending Todos

Phase 10 is delivered and the [v0.9 audit](milestones/v0.9-MILESTONE-AUDIT.md) records its remaining traceability and floor dependency notes. Earlier v0.8 follow-ups stay in the [v0.8 audit](milestones/v0.8-MILESTONE-AUDIT.md). Future product work remains in the [rolling roadmap](references/PRODUCT-ROADMAP.md) and requires scope selection and verified delivery prerequisites.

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
| 261205-cph | Bundle destination by Book/Story/Scenario, wider markup allowlist, named rejected tag (INT-20261205-01) | 2026-12-05 | 9f3c097 | [261205-cph](quick/261205-cph-bundle-destination-by-book-story-scenari/) |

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

**Reached:** Phase 12 shipped through PR #120; archive PR #121 merged after exact-head CI [47466034011](https://github.com/szTheory/fablebook/actions/runs/47466034011), with main CI [47467439211](https://github.com/szTheory/fablebook/actions/runs/47467439211) green on the same tree. The scoped audit records 4/4 requirements, 1/1 phase, 6/6 wired paths, and 4/4 flows with no blockers. UAT has 12 automated passes and one Owner-accepted responsive/long-content check remains unobserved; no visual pass is claimed. Nine previously acknowledged artifacts remain carried forward and none were newly acknowledged. The release-please publish job was skipped, and the local annotated `v0.11` tag is unpushed. The generated state projection and between-milestone health check pass. The closeout receipt and CI performance review are recorded; no user action or next-milestone work is pending.
**Last session:** 2026-12-19T23:27:58.237Z
**Stopped at:** Completed 24-05-PLAN.md
**Resume file:** None

Keep this closeout branch based on merged `origin/main`. Preserve the pre-squash local planning history and do not resume the old dirty historical checkout.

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
- [Phase 11]: The visible placeholder rule uses a bounded, purpose-specific scan of rendered text and treats markup over 256 KiB as missing evidence. — This four-rule local registry does not need a parser dependency. The scanner strips attributes, comments, and script/style blocks, and treats oversized markup as unproven rather than passing it.
- [Phase 11]: Keep generated-case metadata tied to sorted compiled Catalog identities and relative source provenance. — Plan 11-03 provides stable ExUnit names and traceable evidence without deriving identifiers from request data.
- [Phase 11]: Mount selected Scenarios only from trusted compiled Books and exact binary IDs through the pinned host LiveView test client. — This preserves the isolated Phoenix test boundary and unchanged raw live_isolated results.
- [Phase 11]: Bootstrap floor test tools inside a task-owned Mix home. — The floor fixture needs Hex/rebar3 without changing shared project caches.
- [Phase 11]: Keep the Manifest local to the operator host behind a fixed development/test task, with no web route or public API.
- [Phase 11]: Represent unavailable source and documentation evidence explicitly, and never serialize absolute paths or request/session values.
- [Phase 11]: Concurrent Manifest projections use independent destinations; shared-destination writers are outside the command guarantee and differing partial pairs fail drift checks.
- [Phase 13]: ADR 0030: root test-only lazy_html oracle supersedes ADR 0028 root-lock clause; no redact/1 callback; selector is at least three segments
- [Phase 13]: 13-02: Tokenizer.tokenize/2 takes an optional max_tokens limit because the 65_536 token cap is unreachable inside the 131_072-byte cap
- [Phase 13]: 13-03: redaction rules run token before secret and settle to a fixed point; value rules skip exact markers
- [Phase 13]: 13-04: enrichment markdown overrides replace section bodies; evidence replaces the whole citations section; an enrichment may not claim a Browser run
- [Phase 13]: 13-05: bundle task module is defined when Mix.env() or the host build directory name is dev/test, because a dependency compiles under Mix.env() == :prod
- [Phase 13]: 13-05: mutation floors Tokenizer 100, Markup 100, Redact 100, Publish 82 from local measurements; no Builder floor (runner invocation cannot score it in the Muex sandbox)
- [Phase 14]: hosts/vanilla keeps generator output literal; Stories avoid assign_new component (Q41)
- [Phase 14]: 14-02: smoke_consumer check_host runs on generated and committed vanilla host; overlay read from the script's own checkout; bundle proof nightly-only (Q42)
- [Phase 14]: Install docs fences are ordered excerpts of hosts/vanilla files, drift-checked by Fablebook.InstallDocsTest (non-contract)
- [Phase 14]: 14-04: vanilla check joins core only; core timeout 15 to 20; nightly literal stays 30; cache-key deferral stays Q42
- [Phase 15]: Memo.digest keeps streaming form; ownership negative controls call uncached ownership!/3
- [Phase 16]: Tier-sweep support keeps attributes and helpers interleaved in original order; ExternalTransformEvidence lane_differences wrapped in Enum.to_list/1 for Elixir 1.20
- [Phase 16]: Four tier-sweep modules (SavedSettings, DebuggerRemainder, Acceptance, Exclusions) keep file names so sorted order puts them on four distinct legs at N=4
- [Phase 16]: Pin both core and floor partition forms in 16-04 so Phase 17 edits .github only
- [Phase 18]: Catalog reductions ceiling 3_000_000 (5.94x measured worst 504,675)
- [Phase 18]: Markup sanitize budget 100_000_000 reductions, Entities decode budget 5_000_000 (>=4x worst on both lanes)
- [Phase 18]: Plan 04: tokenizer 2,000 ms timeout kept (slowest 64.2 ms); tier_sweep_test.exs:851 measured at 239.2 ms, contract test unedited
- [Phase 18]: Plan 04: bounded_test settle compares only new processes and names (fixes pre-existing flake at HEAD)
- [Phase 19]: Receipt cost compared by reductions; wall seconds are observations (core suite run was load-inflated at 668 s)
- [Phase 19]: Receipt memo key is tag, content digest of lines and lock digests; failures never stored
- [Phase 19]: 19-03: per-call receipt cost win recorded; no suite wall win claimed because the focused memo test file costs about what it saves
- [Phase 23]: Host checks dispatch in bin/verify_ci_hosts on MIX_TEST_PARTITION, failing on unset or unknown input
- [Phase 23]: Receipt and SUMMARY for 23-02 stay off the PR branch so the exact-head run is not made stale
- [Phase 24]: Browser tests tag with browser: :chromium because the pinned runner validates the :browser tag as its engine option; click inside the frame uses the text-scoped click/3 because click/2 ignores within.
- [Phase 24]: 24-02: the canvas nonce CSP is a runtime no-op unless FABLEBOOK_E2E=1; the plug assigns :csp_nonce and replaces the stock header, and BookLive adopts it with assign_new(:csp_nonce, fn -> nil end).
- [Phase 24]: 24-02: the browser fidelity proof reads styleSheets, computed styles and violations through iframe.contentDocument because PhoenixTest evaluate always targets the main frame.
- [Phase 24]: Browser tests wait for the signed canvas document's ready (source URL carries fbt), because the iframe loads once unsigned and again token-signed on connect
- [Phase 24]: Navigation interception logs only url.pathname and never navigates the server, so the canvas keeps its URL
- [Phase 24]: 24-04: browser containment opens sibling and failing canvases as real second pages in one browser context, and the reload observation records distinct iframe src values via a context-level MutationObserver
- [Phase 24]: 24-05: the ledger and receipt cite code-head run 50552380412 (head 77521a4); the final-head link belongs in the PR description
- [Phase 24]: 24-05: rows 5 and 6 stay not-run as out of scope per roadmap criterion 5; row 7 is pass annotated hosted core partition 3
- [Phase 24]: 24-05: the vanilla font proof is the host's configured sans stack; a font-file proof is not-run because vanilla ships no @font-face
- [Phase 24]: 24-05: the e2e lane is 133 s and parallel under floor (1) at 363 s, so it adds no wall time and no safe CI change is identified

### Blockers

- The metadata index records membership, not source proof. Keyed target-source/gap provenance, coverage-flag caller derivation and the nested SIZING digest recipe remain unresolved. Candidate remains null; implementation unauthorized; aggregate gate open; SEC-01 Pending; Walking Skeleton blocked.
- Phase 9's phase verification passed 8/8, all five BND requirements are complete, exact-head and main CI passed, and T-09-09 is closed against those receipts. Remaining v0.8 debt and carried safety boundaries are recorded in the [milestone audit](milestones/v0.8-MILESTONE-AUDIT.md).

## Feedback carried into future planning

The [updated North Star](intent/NORTH-STAR.md#from-a-brand-brief-to-a-tested-interface) captures the brand brief to tested-interface workflow. [Accrue Storybook evidence](research/2026-12-02-accrue-storybook-workflow.md) provides local adopter context for testable coverage, honest rendering evidence and reducing repeated steering. Use both in future milestone discovery. The [Accrue session handoff](research/2026-12-03-accrue-ui-review-handoff.md) adds five concrete review cases and recommends payment and partial refund as a later adopter benchmark.

The [Phase 10 feedback map](references/PRODUCT-ROADMAP.md#phase-10-feedback-follow-through) links the original owner feedback to the current navigation changes and the existing owners for Journey authoring, coverage, visual review, and machine-readable exports. Use Dispatcher recovery as the reference case for the planned render and manifest groundwork once Phase 10 is delivered. [Owner instruction](intent/sources/2026-12-02-06-carry-feedback-into-milestones.md).

## Operator Next Steps

- `/gsd-discuss-phase 23` to settle how Phase 23 recovers `ci.yml` headroom and records the browser runner decision.
