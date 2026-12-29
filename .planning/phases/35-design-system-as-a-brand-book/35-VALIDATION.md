---
phase: "35"
slug: "design-system-as-a-brand-book"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-29"
---

# Phase 35 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit; PhoenixTest.Playwright 0.19.0 for browser proofs |
| **Config file** | `test/test_helper.exs`, `hosts/operator/test/test_helper.exs`, `hosts/operator/config/config.exs`; browser tests need `FABLEBOOK_E2E=1`, set by `bin/verify_e2e` |
| **Quick run command** | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs test/operator_host_test.exs`, plus the root test file and contract tests the task names |
| **Full suite command** | `mix ci`, `bin/verify_operator_host` from the temporary worktree `fablebook-35-reload`, `bin/verify_vanilla_host`, `bin/verify_e2e` |
| **Estimated runtime** | Quick run under a minute (not re-measured); `bin/verify_e2e` about 30 s locally at Phase 29; root `mix test` about 6 minutes; full suite not measured |

---

## Sampling Rate

- **After every task commit:** Run the quick run command and the task's own `<automated>` commands.
- **After every plan wave:** Run `mix test` and `bin/verify_e2e`, in the background.
- **`bin/verify_operator_host`:** at 35-01 and 35-05 only, always from the temporary worktree `fablebook-35-reload` (it writes probe files into `storybook/` and cleans the operator dev build), removed afterwards. The 4055 preview is never stopped or restarted.
- **Before `/gsd-verify-work`:** Full suite must be green, plus the hosted run on the exact PR head.
- **Max feedback latency:** 60 seconds for the quick run; browser lanes run at task end.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 35-01-01 | 01 | 1 | INT-20261228-05 | T-35-01 | Planning owner check accepts Phase 35; tests not edited | planning | `mix test test/planning` | yes | pending |
| 35-01-02 | 01 | 1 | INT-20261228-05 | T-35-01 | Stale assertions follow cited intent, none weakened | host unit | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs test/journey_catalog_test.exs test/driver_app_test.exs` | yes | pending |
| 35-01-03 | 01 | 1 | INT-20261228-05 | T-35-01 | Spacing gate unchanged and green | host + browser | `bin/verify_operator_host` (worktree); `bin/verify_vanilla_host && bin/verify_e2e` | yes | pending |
| 35-02-01 | 02 | 2 | INT-20261228-05 | T-35-02, T-35-04 | Only catalog-resolved Scenarios are framed | tracer, host + browser | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs`; `bin/verify_e2e` | yes | pending |
| 35-02-02 | 02 | 2 | INT-20261228-05 | T-35-03 | Escaped titles; partial and empty states | host + browser | same as 35-02-01 | yes | pending |
| 35-02-03 | 02 | 2 | INT-20261228-05 | T-35-02 | Ill-formed `look_book` is rejected | root unit | `mix test test/fablebook/catalog_look_book_test.exs test/contract/docs_drift_test.exs` | created by this task | pending |
| 35-03-01 | 03 | 3 | INT-20261228-05 | T-35-09 | No invented share | root unit | `mix test test/fablebook/foundations_palette_test.exs` | created by this task | pending |
| 35-03-02 | 03 | 3 | INT-20261228-05 | T-35-07, T-35-08 | Escaped canon values, no inline style | host + contract | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs`; `mix test test/contract/style_attr_test.exs test/contract/asset_drift_test.exs test/contract/asset_css_content_test.exs` | yes | pending |
| 35-03-03 | 03 | 3 | INT-20261228-05 | T-35-07 | Section order | host + browser | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs`; `bin/verify_e2e` | yes | pending |
| 35-04-01 | 04 | 4 | INT-20261228-05 | T-35-10 | Values from the token reader | host unit | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs test/operator_host_test.exs` | yes | pending |
| 35-04-02 | 04 | 4 | INT-20261228-05 | T-35-11 | CSS motion equals canon; rests under reduced motion | root unit + browser | `mix test test/fablebook/foundations_scale_test.exs`; `bin/verify_e2e` | root test created by this task | pending |
| 35-04-03 | 04 | 4 | INT-20261228-05 | T-35-12 | `Pass` only when the ratio meets the minimum | host + browser | `cd hosts/operator && MIX_ENV=test mix test test/catalog_ui_test.exs test/operator_host_test.exs`; `bin/verify_e2e` | yes | pending |
| 35-05-01 | 05 | 5 | INT-20261228-05 | T-35-13 | No overflow, errors, bindings or inline style | browser | `bin/verify_e2e` | yes | pending |
| 35-05-02 | 05 | 5 | INT-20261228-05 | T-35-13, T-35-14 | No home paths; unrun is `not-run` | record check | `grep` gate and recorded preview `curl` in the task | created by this task | pending |
| 35-05-03 | 05 | 5 | INT-20261228-05 | T-35-15 | No contract or planning test in the diff; green exact head | hosted CI | bounded `gh pr checks` poll until `ci-gate` concludes | yes | pending |

*Status: pending, green, red, flaky. Anything unrun is `not-run`, never `pass`.*

---

## Wave 0 Requirements

No framework or fixture install is needed. The prerequisite is Plan 01: a green baseline on this branch. The three new root test files are written inside the tasks that need them, and no `<automated>` command is marked MISSING.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| The page reads as a brand book: hierarchy, proportions, restraint | INT-20261228-05 | Visual and product judgment (class: judgment) | Open the separate review preview the executor starts from this checkout (for example port 4060; checkout, port and route are recorded in 35-UAT.md), read `?view=foundations` in light and dark and at a phone width (35-05 Task 2). The 4055 preview is left as it is |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags; long commands run in the background or as bounded polls
- [ ] Feedback latency within the sampling rate above
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
