---
phase: "34"
slug: "coverage-ratchets-screen-states-and-avoided-words"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-29"
---

# Phase 34 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit; PhoenixTest.Playwright 0.19.0 for the browser test |
| **Config file** | `test/test_helper.exs`, `hosts/operator/test/test_helper.exs`; browser tests need `FABLEBOOK_E2E=1`, set by `bin/verify_e2e` |
| **Quick run command** | `mix test test/fablebook/testing_ratchets_test.exs test/fablebook/rules_test.exs test/fablebook/testing_test.exs test/fablebook/story_test.exs test/fablebook/catalog_coverage_test.exs` |
| **Host quick run** | `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs` |
| **Full suite command** | `bin/pre_push`, `mix ci`, `bin/verify_operator_host` from the temporary worktree `fablebook-34-reload`, `bin/verify_vanilla_host`, `bin/verify_e2e`, `mix dialyzer` |
| **Estimated runtime** | Quick runs under a minute (not re-measured); `bin/verify_e2e` about 30 s locally at Phase 29; root `mix test` about 6 minutes |

---

## Sampling Rate

- **After every task commit:** the quick run, plus the host quick run when a Story, the macro or an operator test changed.
- **After every plan wave:** `mix test` in the background.
- **Before `/gsd-verify-work`:** full suite green, plus the hosted run on the exact PR head.
- **Max feedback latency:** 60 seconds for the quick run.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 34-01-01 | 01 | 1 | INT-20261222-02 | T-34-02, T-34-03 | Canon word fails a generated test; no copy echoed | tracer, integration | `mix test test/fablebook/testing_ratchets_test.exs test/fablebook/testing_test.exs test/fablebook/rules_test.exs` | created by this task | pending |
| 34-01-02 | 01 | 1 | INT-20261222-02 | T-34-01, T-34-04 | Escaped words; oversize or invalid is a gap | unit, contract | `mix test test/fablebook/rules_test.exs test/contract/style_attr_test.exs test/contract/banned_calls_test.exs` | yes | pending |
| 34-01-03 | 01 | 1 | INT-20261222-02 | T-34-02 | Known findings only shrink; literal, exact-key entries | unit, integration | `mix test test/fablebook/testing_ratchets_test.exs test/fablebook/rules_test.exs` | yes | pending |
| 34-02-01 | 02 | 2 | INT-20261222-02 | T-34-06 | A Screen gap fails; an unread Book is not a pass | tracer, integration | `mix test test/fablebook/testing_ratchets_test.exs`; `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs` | yes | pending |
| 34-02-02 | 02 | 2 | INT-20261222-02 | T-34-05, T-34-07 | Ill-formed or stale waivers rejected | unit | `mix test test/fablebook/story_test.exs test/fablebook/catalog_coverage_test.exs` | yes | pending |
| 34-03-01 | 03 | 3 | INT-20261222-02 | T-34-09 | Recorded outputs change in line numbers only | host integration | `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs test/generic_bundle_test.exs` | yes | pending |
| 34-03-02 | 03 | 3 | INT-20261222-02 | T-34-08 | Generated cases run and scanned something | host integration | `cd hosts/operator && MIX_ENV=test mix test test/bundle_test.exs` | yes | pending |
| 34-03-03 | 03 | 3 | Phase 32 residual | T-34-10, T-34-11 | Keys step; green exact head; no home paths | e2e, hosted CI | `bin/verify_e2e`; bounded `gh pr checks` poll | yes | pending |

*Status: pending, green, red, flaky. Anything unrun is `not-run`, never `pass`.*

---

## Wave 0 Requirements

No framework install. `test/fablebook/testing_ratchets_test.exs` and its canon fixture (a copy of `test/fixtures/canon` under `_build/` with `avoid` frontmatter added) are written test-first inside 34-01 Task 1, and the Screen fixture inside 34-02 Task 1. No `<automated>` command is marked MISSING.

---

## Manual-Only Verifications

All phase behaviors have automated verification. The owner-review flags in 34-CONTEXT are notes, not UAT items.

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags; long commands run in the background or as bounded polls
- [ ] Feedback latency within the sampling rate above
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
