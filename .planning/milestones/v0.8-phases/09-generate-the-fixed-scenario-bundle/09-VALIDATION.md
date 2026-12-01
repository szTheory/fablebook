---
phase: "9"
slug: "generate-the-fixed-scenario-bundle"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-30"
updated: "2026-11-30"
---

# Phase 9 — Validation Strategy

> Validation contract for the fixed, local Scenario bundle and shared Canvas renderer.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit in the existing operator host Mix project |
| **Config file** | `mix.exs`, `hosts/operator/mix.exs`, and the existing host test helpers |
| **Quick run command** | `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors)` |
| **Full suite command** | `MIX_ENV=test mix ci`, both core/floor operator host suites, and both core/floor production-boundary controls |
| **Estimated runtime** | About 12 minutes for the complete local Plan 09-03 checks; the Wave 2 root `mix ci` took 472.9 seconds |

Run the pinned-source check before bundle rendering. Apply ADR 0021's path-scoped separation rule: a changed `test/contract/**` guard must not share its PR with `lib/**` or `.github/**`, and a changed `test/planning/**` guard must not share its PR with `.planning/intent/**` or `.planning/REQUIREMENTS.md`. The bundle tests live under `hosts/operator/test/`; preserve the existing host integration suite and production reachable-mount negative control.

## Sampling Rate

- **After every implementation task:** Run its focused verification command and `bin/verify_logistify_source --check-pinned` when source citations are involved.
- **After each plan wave:** Run the affected operator bundle/host suites and clean production-boundary controls; run the root `mix ci` lane for the completed candidate.
- **Before phase closeout:** Require the pinned-source verifier, core and floor host suites, core and floor production controls, and hosted CI on the reviewed final head.
- **Max feedback latency:** Focused checks target under 2 minutes; the complete Plan 09-03 local check set took about 12 minutes. Timing is reported as a feedback objective, not a quality gate.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 09-01-01 | 01 | 1 | BND-01, BND-02, BND-03, BND-05 | T-09-01–05 | Verify the source pin before rendering; use the fixed compiled Scenario and bounded artifact projection. | integration | `bin/verify_logistify_source --check-pinned`; compile and run `mix fablebook.bundle` in a task-owned output directory; check both output artifacts and JSON identity/content. | ✅ script, Mix task, and bundle tests | ✅ green |
| 09-01-02 | 01 | 1 | BND-01, BND-02, BND-03, BND-05 | T-09-01–05 | Reject unsupported selectors and unsafe destinations; keep sensitive host data out and preserve Canvas behavior. | integration | `MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_boundary`; run the bundle and operator host suites. | ✅ `hosts/operator/test/bundle_test.exs`, `operator_host_test.exs` | ✅ green |
| 09-02-01 | 02 | 2 | BND-02 | T-09-06 | Gate a new component Contract on the Owner's source-backed decision. | checkpoint/evidence | `test -s .planning/phases/09-generate-the-fixed-scenario-bundle/09-01-SUMMARY.md`; the approved decision is recorded in `09-02-01-DECISION-CHECKPOINT.md`. | ✅ checkpoint and preceding summary | ✅ green |
| 09-02-02 | 02 | 2 | BND-02 | T-09-06 | Project only the actual Phoenix declaration; do not infer a Contract from rendered HTML. | integration | `bin/verify_logistify_source --check-pinned`; `MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_contract`. | ✅ `hosts/operator/test/bundle_test.exs` | ✅ green |
| 09-02-03 | 02 | 2 | BND-04 | T-09-07 | Bind the digest to sanitized rendered bytes and prove deterministic output from clean destinations. | integration | `bin/verify_logistify_source --check-pinned`; `MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_reproducibility`. | ✅ bundle tests and reviewed Markdown golden | ✅ green |
| 09-03-01 | 03 | 3 | BND-05 | T-09-08 | Keep the Book and bundle task out of production while preserving the reachable-mount rejection. | boundary/integration | `bash -n bin/verify_operator_host_prod`; `bin/verify_operator_host_prod`; `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_boundary)`. | ✅ boundary script and bundle tests | ✅ green |
| 09-03-02 | 03 | 3 | BND-01, BND-03, BND-05 | T-09-09 | Exercise the bundle and original host checks in core and floor CI lanes; keep output local and repeatable. | integration | Core and floor `mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors`; core and floor production controls; pinned-source verifier and documented CLI output checks. | ✅ CI workflow, README, host test files | ✅ green |

## Wave 0 Requirements

No separate Wave 0 setup was needed. Existing ExUnit, the pinned-source verifier, the production-boundary checker, and locked dependencies cover the phase requirements; the focused tests and safety controls were added and exercised by the plans.

## Manual-Only Verifications

None. Browser capture is intentionally `not-run` and is outside this no-browser bundle phase; every Phase 9 acceptance behavior has an automated local or hosted check.

## Planning Review Record

- On 2026-11-30, the independent plan review passed with no blockers or warnings. All five requirements and nine context decisions map to the three plans; command records are attached to the matching verifications.
- This records plan readiness only. No implementation tests or application checks had run at that point. The approved Plan 09-02 decision and all plan tests are now recorded in the execution summaries above.
- The canonical handoff and unchanged safety stops are recorded in [STATE.md](../../../STATE.md). Exact-head hosted CI is still required before delivery closeout.

## Validation Sign-Off

- [x] Every plan task has an automated `<verify>` with a concrete `<fails_when>` signal or a justified checkpoint/evidence check.
- [x] Sampling continuity: no three consecutive tasks without automated verification.
- [x] The final task/threat mapping covers BND-01 through BND-05 and the locked prohibitions.
- [x] No watch-mode commands.
- [x] `nyquist_compliant: true` set after objective checks passed.

**Approval:** approved 2026-11-30

## Validation Audit 2026-12-01

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
