---
phase: "13"
slug: "library-scenario-bundle"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-04"
---

# Phase 13 — Validation Strategy

> Per-phase validation contract. The Validation Architecture in [13-RESEARCH.md](13-RESEARCH.md) is the source; plans assign exact task selectors.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit, StreamData properties, a `lazy_html` oracle property (test-only), and Muex mutation floors (weekly lane) |
| **Config file** | `mix.exs`, `test/test_helper.exs`, `test/mutation_floor.exs`, `.credo.exs` |
| **Quick run command** | `mix test test/fablebook/html test/fablebook/bundle --warnings-as-errors` |
| **Host run command** | `cd hosts/operator && mix test test/bundle_test.exs test/generic_bundle_test.exs --warnings-as-errors` |
| **Full suite command** | `mix ci` plus the floor lane (`bin/lane floor test`), then required hosted core and floor CI on the exact PR head |
| **Estimated runtime** | Focused selectors under 30 s; cheap contract set about 5 s; full hosted CI about 8–13 min (see `.planning/CI-PERFORMANCE.md`) |

## Sampling Rate

- **After every task commit:** `bin/planning_health`, `mix format --check-formatted`, `mix compile --warnings-as-errors`, then the plan's focused selector.
- **After every plan wave:** the cheap contract set (banned calls, dependency budget, tarball, sweep-evidence lock, mutation-floor discovery), `mix credo --strict`, the host `bundle_test.exs` parity run, and a diff review for ADR 0021 contract-test separation.
- **Before verify-work:** full local `mix ci` and floor lane, `bin/verify_operator_host_prod`, and exact-head hosted CI green.
- **Max feedback latency:** 30 seconds for focused tests.

## Per-Task Verification Map

Filled by the plans; each task carries an `<automated>` selector with a stated failing direction. The requirement-to-test map lives in `13-RESEARCH.md` § Validation Architecture:

| Requirement | Behavior proven | Test type |
|-------------|-----------------|-----------|
| LLM-04 | Tokenizer equals the `lazy_html` tree on generated balanced markup; fail-closed set; round trip; no `Regex` | oracle property, unit table, source scan |
| LLM-02 | v0.8 golden reproduces byte-for-byte; `bulk_reassignment` golden; byte-identical reruns; permutation-independent key order; Contract parity | golden, property, parity unit |
| LLM-01 | Unknown, two- or four-segment, ambiguous and non-Scenario selectors return typed errors, write nothing and create no atom | unit with `existing_atom?` |
| SEC-04 | Synthetic secrets of every rule class never reach either file; idempotence; negative controls; hook fails closed; Layer B blocks; containment table; mutation floors | property (100 runs), unit, mutation |
| Prod exclusion | Task absent in prod, present in dev/test | `bin/verify_operator_host_prod`, `prod_guard_test` |

## Wave 0 Requirements

- [ ] `test/fablebook/html/tokenizer_test.exs` and `test/fablebook/bundle/{redact,publish,builder,contract,task}_test.exs`, plus a StreamData generator helper in `test/support/`.
- [ ] `hosts/operator/test/generic_bundle_test.exs` and `hosts/operator/test/fixtures/bundles/bulk_reassignment.{md,json}`.
- [ ] New `test/mutation_floor.exs` entries, set from the first measured score.
- [ ] `ci.yml` host test-list addition for the new golden test file (line count stays 246).

## Manual-Only Verifications

All phase behaviors have automated verification. Owner-only boundaries (no new decision expected): any later change to the published hook signature, marker format or `fablebook.bundle/1` fields; merge authority when the owner has not stated that green required CI is enough to merge.

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
