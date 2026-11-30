---
phase: "9"
slug: "generate-the-fixed-scenario-bundle"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-30"
---

# Phase 9 — Validation Strategy

> Validation contract for the fixed, local Scenario bundle and shared Canvas renderer.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit in the existing operator host Mix project |
| **Config file** | `hosts/operator/mix.exs` and the existing host test helper |
| **Quick run command** | `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors)` |
| **Full suite command** | `(cd hosts/operator && MIX_ENV=test mix test --warnings-as-errors)` plus `bin/verify_operator_host_prod` |
| **Estimated runtime** | Target under 2 minutes for focused checks; measure the first run before setting a firm budget |

Run the pinned-source check before bundle rendering. Apply ADR 0021's path-scoped separation rule: a changed `test/contract/**` guard must not share its PR with `lib/**` or `.github/**`, and a changed `test/planning/**` guard must not share its PR with `.planning/intent/**` or `.planning/REQUIREMENTS.md`. The proposed bundle tests live under `hosts/operator/test/`; preserve the existing host integration suite and production reachable-mount negative control.

## Sampling Rate

- **After every task commit:** Run the changed requirement's focused ExUnit test and `bin/verify_logistify_source --check-pinned` when source citations are involved.
- **After each plan wave:** Run the operator host suite and the production-boundary controls affected by that wave.
- **Before `$gsd-verify-work`:** Run the exact required local lane supported by the environment, the pinned-source verifier, the clean production/reachable-mount controls, and the required hosted CI on the final reviewed head.
- **Max feedback latency:** Target under 2 minutes for focused checks; record actual first-run duration before relying on it.

## Requirement Validation Map

| Requirement | Tasks | Threats | Automated proof |
|-------------|-------|---------|-----------------|
| BND-01 | 09-01-01, 09-01-02, 09-03-02 | T-09-01, T-09-09 | 09-01-01's real CLI invocation and `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_boundary)` prove fixed selection, output and argument rejection. |
| BND-02 | 09-01-01, 09-01-02, 09-02-01, 09-02-02 | T-09-03, T-09-04, T-09-06 | `bin/verify_logistify_source --check-pinned` plus the focused suite prove situation, sanitized markup, claim pointers and browser `not-run`. Run `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_contract)` after the Contract decision. |
| BND-03 | 09-01-01, 09-01-02, 09-02-02, 09-03-02 | T-09-05, T-09-09 | `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs test/operator_host_test.exs --warnings-as-errors)` checks renderer parity and preserves Canvas wrapper, navigation and existing host assertions. |
| BND-04 | 09-02-03, 09-03-02 | T-09-07, T-09-09 | `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors --only bundle_reproducibility)` proves identical bytes, digest sensitivity and exact Markdown golden. |
| BND-05 | 09-01-01, 09-01-02, 09-03-01, 09-03-02 | T-09-02, T-09-03, T-09-08, T-09-09 | The focused bundle tests exercise synthetic canaries, traversal and symlink refusal. `bin/verify_operator_host_prod` and `FABLEBOOK_FLOOR=1 bin/verify_operator_host_prod` prove clean production exclusion and retain the reachable-mount rejection control. |

Each runnable command in PLAN.md names its observable failure signal with a sibling `<fails_when>` element.

## Wave 0 Requirements

- [ ] Capture the failing CLI baseline in 09-01-01, add focused host coverage in 09-01-02, and build the Contract assertions and text golden in 09-02-02 and 09-02-03. These checks live in `hosts/operator/test/` under the path-scoped rule above.
- [ ] Trace the declared component Contract's source of truth; do not derive it from rendered HTML. Keep any absent evidence explicit and preserve the owner decision boundary in the plan.
- [ ] Reuse existing ExUnit, pinned-source verifier, production checker and dependency set; add no package or Node requirement.
- [ ] Cover symlink/traversal, synthetic redaction canaries, deterministic repeat runs and changed-value digest behavior.

## Manual-Only Verifications

Browser checks are intentionally `not-run` for this no-browser bundle. No browser capture, screenshots, ARIA scan, visual baseline or adopter dogfood is part of Phase 9.

## Planning Review Record

- On 2026-11-30, the independent plan review passed with no blockers or warnings. All five requirements and nine context decisions map to the three plans; command records are attached to the matching verifications.
- This records plan readiness only. No implementation tests or application checks ran. BND-02 remains incomplete until the blocking owner decision in Plan 09-02 resolves the declared component Contract.
- The canonical handoff and unchanged safety stops are recorded in [STATE.md](../../STATE.md). Next command: `$gsd-execute-phase 9`; next actor: Owner.

## Validation Sign-Off

- [ ] Every plan task has an automated `<verify>` with a concrete `<fails_when>` signal or a justified Wave 0 dependency.
- [ ] Sampling continuity: no three consecutive tasks without automated verification.
- [ ] The final task/threat mapping covers BND-01 through BND-05 and the locked prohibitions.
- [ ] No watch-mode commands.
- [ ] `nyquist_compliant: true` set during validation closeout only after objective evidence passes.

**Approval:** pending execution and verification.
