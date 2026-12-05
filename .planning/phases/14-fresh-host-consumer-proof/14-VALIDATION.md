---
phase: "14"
slug: fresh-host-consumer-proof
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-05"
---

# Phase 14 — Validation Strategy

> Per-phase validation contract. Source: the Validation Architecture section of `14-RESEARCH.md`.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (root) and bash scripts under `bin/` |
| **Config file** | `mix.exs`, `test/test_helper.exs` |
| **Quick run command** | `mix test <touched test> --warnings-as-errors` and `bash -n <touched script>` |
| **Full suite command** | `mix ci`, then `bin/smoke_consumer --path .` (locally with `ASDF_ELIXIR_VERSION` and `ASDF_ERLANG_VERSION` set) |
| **Estimated runtime** | `mix ci` several minutes; smoke about 2 minutes |

## Sampling Rate

- **After every task commit:** `mix format --check-formatted` and the touched test or `bash -n`.
- **After every plan wave:** `bin/verify_vanilla_host`, `mix test test/contract/ci_shape_test.exs`, `bin/smoke_consumer --path .`.
- **Before verify-work:** hosted exact-head `ci` green on every PR, plus a `workflow_dispatch` run on the phase branch for the nightly smoke receipt.

## Per-Task Verification Map

| Requirement | Behavior | Automated Command | Failure Direction | Status |
|-------------|----------|-------------------|-------------------|--------|
| QA-04 | `hosts/vanilla` compiles warning-free in dev and test, lock stays locked, prod has no Fablebook route | `bin/verify_vanilla_host` | warning, lock drift or a prod route | ⬜ pending |
| QA-04, LLM-01 | A fresh host plus overlay renders and bundles; `bundle.json` has `schema`, `capture: "no-browser"`, ids and non-empty markup | `bin/smoke_consumer --path .` | any assertion, a compile warning, a bundle error or a prod route | ⬜ pending |
| LLM-01 | A step that cannot run prints `not-run`, never `pass` | `bin/smoke_consumer --path .` output: each `not-run` line present, and no `pass` for a step marked `not-run` | `pass` printed with a step skipped | ⬜ pending |
| DOCS-01 | README fenced snippets equal `hosts/vanilla` files; the "unreleased" wording and prod-guard heading stay | `mix test test/fablebook/install_docs_test.exs` | a snippet drifts or the section is lost | ⬜ pending |
| DOCS-01 | Tarball, PII and prod-guard checks still pass | `mix test test/contract/tarball_test.exs test/contract/prod_guard_message_test.exs --include release --include prod_guard` | PII or heading loss | ⬜ pending |
| CI-01 | `ci.yml` regains headroom, every job and gate stays, contract test unedited | `mix test test/contract/ci_shape_test.exs && test "$(wc -l < .github/workflows/ci.yml)" -le 235` | a rule or the cap is violated | ⬜ pending |
| CI-01 | No dependency, workflow or `paths:` added | `bin/verify_root_dependency_boundary` and `git diff --stat origin/main -- .github mix.exs mix.lock` | a root dependency change or a fourth workflow | ⬜ pending |

## Wave 0 Requirements

- [ ] `hosts/vanilla/` tree with its own lockfile
- [ ] `bin/verify_vanilla_host` and `bin/verify_operator_host`
- [ ] Drift test outside `test/contract/`
- [ ] Extended assertions and `not-run` lines in `bin/smoke_consumer`

## Manual-Only Verifications

None. Browser rendering of the mounted page is reported `not-run` (no browser lane in this milestone).

## Validation Sign-Off

- [ ] Every task has an automated verify or a Wave 0 dependency
- [ ] Per-task checks are fast (format, touched test, `bash -n`); `bin/verify_vanilla_host` and `bin/smoke_consumer --path .` run per wave
- [ ] `nyquist_compliant: true` set after execution

**Approval:** pending
