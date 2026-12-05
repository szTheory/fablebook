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

- **After every task commit (cheapest first):** `bin/planning_health`, `mix format --check-formatted`, `mix compile --warnings-as-errors`, the cheap contract tests the task can affect (`test/contract/style_attr_test.exs` for any `lib/` change; `test/contract/ci_shape_test.exs` first for any `.github/` change), then the plan's focused selector. Host suites and mutation floors run last.
- **After every plan wave:** the cheap contract set (banned calls, style attribute, dependency budget, tarball, sweep-evidence lock, mutation-floor discovery, CI shape; the discovery test is tagged `:prod_guard` and the tarball test `:release`, so run them with `--include prod_guard --include release` or they are excluded and pass vacuously), `mix credo --strict`, the host `bundle_test.exs` parity run (it depends on the operator host root, so a failure there is first an environment question to diagnose before it is read as a regression), and a diff review for ADR 0021 contract-test separation.
- **Before verify-work:** full local `mix ci` and floor lane, `bin/verify_operator_host_prod`, and exact-head hosted CI green.
- **Max feedback latency:** 30 seconds for focused tests.

## Per-Task Verification Map

Filled by the plans; each task carries an `<automated>` selector with a stated failing direction. The requirement-to-test map lives in `13-RESEARCH.md` § Validation Architecture:

| Requirement | Behavior proven | Test type |
|-------------|-----------------|-----------|
| LLM-04 | Tokenizer equals the `lazy_html` tree on generated balanced markup; fail-closed set; round trip; no `Regex` | oracle property, unit table, source scan |
| LLM-02 | v0.8 golden reproduces byte-for-byte; `bulk_reassignment` golden; byte-identical reruns; permutation-independent key order; Contract parity | golden, property, parity unit |
| LLM-01 | Selector rule: the first segment is the Book id, the last is the Scenario id, and the middle segments rejoined with `/` are the Story id, so at least three segments; fewer is an error beginning "Unsupported Scenario selector". Unknown, two-segment, ambiguous and non-Scenario selectors return typed errors, write nothing and create no atom (ambiguity is proven at `Selector.resolve/2` with an injected module list, since no compiled duplicate-id Book exists; the task maps every selector error to `Mix.raise`); a four-segment selector with a slash Story id resolves | unit with `existing_atom?` |
| SEC-04 | Synthetic secrets of every rule class never reach either file, including an end-to-end 100-run property through `Builder.build/2` plus `Publish.write/3` that scans both written files (13-04 Task 2) and a per-class table through the task `run/1` (13-05 Task 1); idempotence; negative controls; hook fails closed; Layer B blocks; containment table; mutation floors | property (100 runs), unit, mutation |
| Prod exclusion | Task absent in prod, present in dev/test | `bin/verify_operator_host_prod`, `prod_guard_test` |

## Wave 0 Requirements

- [ ] `test/fablebook/html/tokenizer_test.exs` and `test/fablebook/bundle/{redact,publish,builder,contract,task}_test.exs`, plus a StreamData generator helper in `test/support/`.
- [ ] `hosts/operator/test/generic_bundle_test.exs` and `hosts/operator/test/fixtures/bundles/bulk_reassignment.{md,json}`.
- [ ] New `test/mutation_floor.exs` entries, set from the first measured score.
- [ ] `ci.yml`: rewrite the two host test lines (found by their exact text, not line number) from `test/{bundle_test,operator_host_test,controls_security_test}.exs` to the shared-suffix brace glob `test/{bundle,operator_host,controls_security,generic_bundle}_test.exs`: 112 characters, file stays exactly 246 lines with no line over 120 characters. Appending `,generic_bundle_test` (127 characters) or a folded `>-` form (252 lines) fails `test/contract/ci_shape_test.exs`, which must not be edited (ADR 0021).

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
