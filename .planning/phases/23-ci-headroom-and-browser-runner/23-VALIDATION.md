---
phase: "23"
slug: ci-headroom-and-browser-runner
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-10"
---

# Phase 23 - Validation Strategy

Derived from the Validation Architecture section of 23-RESEARCH.md.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (root); bash script smoke checks |
| **Quick run command** | `mix test test/contract/ci_shape_test.exs test/contract/ci_health_test.exs test/contract/hex_publish_test.exs test/contract/dependency_budget_test.exs` |
| **Full suite command** | `mix ci` (hosted CI is the receipt) |

## Sampling Rate

- **After every task commit:** `bin/pre_push` plus the quick run command
- **After every plan wave:** `mix test test/contract test/planning`
- **Before verify-work:** green hosted `ci-gate` on the exact PR head

## Per-Task Verification Map

| Requirement | Behavior | Automated Command |
|-------------|----------|-------------------|
| FIDEL-01 | `ci.yml` at most 220 lines, pins intact | `wc -l .github/workflows/ci.yml`; `mix test test/contract/ci_shape_test.exs` |
| FIDEL-01 | No `test/contract/**` change in the refactor PR | `git diff --name-status origin/main -- test/contract` empty |
| FIDEL-01 | Moved scripts behave identically | `bash -n bin/<new>`; script smoke runs |
| FIDEL-02 | ADR amendment names runner, pin, guard, fallback | `mix test test/planning`; grep for banned vocabulary empty |
| FIDEL-02 | Spike evidence recorded per criterion | evidence files with commit SHA |

## Wave 0 Requirements

- [ ] New `bin/verify_ci_hosts`, `bin/verify_hex_audit`, `bin/plt_key`, `bin/run_mutation_floors`
- [ ] Phase `evidence/` directory

## Manual-Only Verifications

All phase behaviors have automated verification except the hosted exact-head CI receipt.

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
