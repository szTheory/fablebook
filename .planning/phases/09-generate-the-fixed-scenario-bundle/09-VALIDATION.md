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

Run the pinned-source check before bundle rendering. Keep the tests that define public artifact or rendering contracts in a separate PR from the implementation they guard, per ADR 0021. Preserve the existing host integration suite and production reachable-mount negative control.

## Sampling Rate

- **After every task commit:** Run the changed requirement's focused ExUnit test and `bin/verify_logistify_source --check-pinned` when source citations are involved.
- **After each plan wave:** Run the operator host suite and the production-boundary controls affected by that wave.
- **Before `$gsd-verify-work`:** Run the exact required local lane supported by the environment, the pinned-source verifier, the clean production/reachable-mount controls, and the required hosted CI on the final reviewed head.
- **Max feedback latency:** Target under 2 minutes for focused checks; record actual first-run duration before relying on it.

## Requirement Validation Map

| Requirement | Behavior to prove | Test type | Automated command | Planned evidence |
|-------------|-------------------|-----------|-------------------|-----------------|
| BND-01 | Fixed exact compiled identity succeeds; unsupported IDs fail before dynamic dispatch or atom creation | Unit/security | `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors)` | New focused tests; task IDs and threat references are bound after PLAN.md task decomposition |
| BND-02 | Situation, declared Contract evidence, sanitized rendered markup, pinned citations and browser `not-run` are represented honestly | Golden/source | `bin/verify_logistify_source --check-pinned`; focused bundle test | New artifact golden and explicit source/Contract assertions; investigate the Contract source before choosing representation |
| BND-03 | Canvas and bundle consume the same presentational renderer while Canvas wrapper/navigation remain intact | Host integration | `(cd hosts/operator && MIX_ENV=test mix test test/operator_host_test.exs --warnings-as-errors)` | Existing host tests plus renderer parity assertion |
| BND-04 | Identical inputs produce identical bytes; a changed Scenario value changes the render digest | Determinism/golden | `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors)` | New repeated-run, changed-value and text-golden assertions |
| BND-05 | Synthetic secrets/host paths/session data are excluded; path traversal and symlink escapes are refused; production cannot reach the Book or task | Security/production | `bin/verify_operator_host_prod`; `(cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs --warnings-as-errors)` | New canary and containment cases plus existing clean production and reachable-mount controls |

The planner must replace the phase-level mapping above with the final plan/task IDs and unique `T-09-NN` threat references before plan review. Every runnable command in PLAN.md must also name its observable failure signal with a sibling `<fails_when>` element.

## Wave 0 Requirements

- [ ] Add the fixed-identity, rejection, artifact-shape and renderer-parity contract tests and text golden in a test-only delivery boundary, before implementation changes that they guard.
- [ ] Trace the declared component Contract's source of truth; do not derive it from rendered HTML. Keep any absent evidence explicit and preserve the owner decision boundary in the plan.
- [ ] Reuse existing ExUnit, pinned-source verifier, production checker and dependency set; add no package or Node requirement.
- [ ] Cover symlink/traversal, synthetic redaction canaries, deterministic repeat runs and changed-value digest behavior.

## Manual-Only Verifications

Browser checks are intentionally `not-run` for this no-browser bundle. No browser capture, screenshots, ARIA scan, visual baseline or adopter dogfood is part of Phase 9.

## Validation Sign-Off

- [ ] Every plan task has an automated `<verify>` with a concrete `<fails_when>` signal or a justified Wave 0 dependency.
- [ ] Sampling continuity: no three consecutive tasks without automated verification.
- [ ] The final task/threat mapping covers BND-01 through BND-05 and the locked prohibitions.
- [ ] No watch-mode commands.
- [ ] `nyquist_compliant: true` set during validation closeout only after objective evidence passes.

**Approval:** pending execution and verification.
