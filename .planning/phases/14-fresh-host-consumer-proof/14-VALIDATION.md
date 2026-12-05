---
phase: "14"
slug: fresh-host-consumer-proof
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-05"
updated: "2026-12-05"
audited_head: bd5c577
---

# Phase 14 — Validation Strategy

> Per-phase validation contract. Source: the Validation Architecture section of `14-RESEARCH.md`. Audited 2026-12-05 at `bd5c577`: compliant with four WARNING gaps (see the Validation Audit section). No requirement is unchecked and no check failed.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit (root) and bash scripts under `bin/` |
| **Config file** | `mix.exs`, `test/test_helper.exs` |
| **Quick run command** | `mix test <touched test> --warnings-as-errors` and `bash -n <touched script>` |
| **Full suite command** | `mix ci`, then `bin/smoke_consumer --path .` (locally with `ASDF_ELIXIR_VERSION` and `ASDF_ERLANG_VERSION` set) |
| **Estimated runtime** | `mix ci` several minutes; smoke about 2 minutes (hosted: 77 s warm) |

## Sampling Rate

- **After every task commit:** `mix format --check-formatted` and the touched test or `bash -n`.
- **After every plan wave:** `bin/verify_vanilla_host`, `mix test test/contract/ci_shape_test.exs`, `bin/smoke_consumer --path .`.
- **Before verify-work:** hosted exact-head `ci` green on every PR, plus a `workflow_dispatch` run on the phase branch for the nightly smoke receipt.

## Evidence Key

| Id | Evidence | Tested revision |
|----|----------|-----------------|
| E1 | Hosted PR A required checks, run 47557316300 (`pull_request`): core 10m25s, floor 11m23s, dialyzer, security and ci-gate success. `core` runs `mix ci`, whose test step is `test --warnings-as-errors --include prod_guard --include release` | PR A head `53f6185`; squash merge `7549ae9` has the same tree outside `.planning/` |
| E2 | Hosted pre-merge nightly dispatch, run 47557318178 (`workflow_dispatch`): nightly job success in 20m58s; step `bin/smoke_consumer --path .` success in 77 s. Log lines: `generated-host: pass`, `committed-host: pass`, `prod bundle task could not be found, as expected` for both hosts, `mounted page render: not-run (no browser lane; dev_routes is off in test)`, `igniter install: not-run (installer phase)`, then the single final `smoke_consumer: pass (path .)` line | `53f6185` |
| E3 | Hosted PR B required checks, run 47559711502 (`pull_request`, PR #134): core 10m19s, floor 12m57s, dialyzer, security and ci-gate success. Core steps: `Check root dependency policy and changes` success, `Check the operator host` 56 s, `Check the vanilla host` 32 s, `mix ci` 8m27s. Floor steps: `Check root dependency policy and changes` success, `Check the operator host against floor pins` 67 s | PR B head `26b10e7`; squash merge `bd5c577` has the same tree outside `.planning/` |
| E4 | Local results recorded in `14-01-SUMMARY.md` to `14-04-SUMMARY.md` (Elixir 1.20.4 / OTP 29.1.2) | each plan's head |
| E5 | Read-only re-checks run by the 2026-12-05 audit (listed in the Validation Audit section) | `bd5c577` |

## Per-Task Verification Map

| Requirement | Behavior | Automated Command | Failure Direction | Status | Evidence |
|-------------|----------|-------------------|-------------------|--------|----------|
| QA-04 | `hosts/vanilla` keeps its own lock locked, `hex.audit` clean, and compiles warning-free in dev and test | `bin/verify_vanilla_host` (`deps.get --check-locked`, `hex.audit`, `compile --warnings-as-errors` in dev and test; it does not build prod) | lock drift, an advisory, or any warning | green | E3 core step `Check the vanilla host` success on `26b10e7`; E4 14-01 and 14-04 exit 0 ("vanilla host verification passed"); E5 `bash -n` ok, executable |
| QA-04 | The prod build of the committed host and a fresh host has no Fablebook route and no bundle task | `bin/smoke_consumer --path .` (`check_host`: `MIX_ENV=prod mix phx.routes`, then `prod mix fablebook.bundle` must fail with `could not be found`) | a prod route, or the bundle task running in prod | green, nightly cadence (B1) | E2 `generated-host: pass`, `committed-host: pass`; E4 14-01 `phx.routes \| grep -ci fablebook` printed 0. The earlier map text credited this to `bin/verify_vanilla_host`, which does not build prod; corrected here |
| QA-04, LLM-01 | A fresh host plus overlay renders and bundles; `bundle.json` has `schema`, `capture: "no-browser"`, `ids`, `checks.browser: "not-run"` and non-empty markup containing the Scenario text; `BUNDLE.md` has the title and `- Capture: no-browser` | `bin/smoke_consumer --path .` | any assertion, a compile warning, a bundle error or a prod route | green, nightly cadence (B1); icon assertion weak (G4) | E2 nightly step success on `53f6185`; E4 14-02 exit 0 and a scratch negative control (overlay Scenario raising) exit 1 with no final pass line |
| LLM-01 | A step that cannot run prints `not-run`, never `pass` | `bin/smoke_consumer --path .` output: each `not-run` line present, and no `pass` for a step marked `not-run` | `pass` printed with a step skipped | green by log inspection; no durable assertion (G2) | E2 shows both `not-run` lines and no per-step pass for them; E4 14-02 `--hex 0.1.0` prints `committed host: not-run` and `bundle: not-run`. Hosted `--hex` and `--path unpacked` runs happen only in `hex-publish.yml` at release (B2) |
| DOCS-01 | README fenced snippets are ordered excerpts of `hosts/vanilla` files; the "unreleased" and "reserves the name" wording, the `## Install and authoring` and `## Mounting` headings and the prod-guard heading stay | `mix test test/fablebook/install_docs_test.exs` | a snippet drifts or the section is lost | green; drift check weaker than "cannot drift" (G1) | E1 and E3 `mix ci` success (the test has no tags, so it also runs on floor); E4 14-03 5 passed. Not re-run at audit time (B3) |
| DOCS-01 | Tarball allowlist, PII and prod-guard checks still pass | `mix test test/contract/tarball_test.exs test/contract/prod_guard_message_test.exs --include release --include prod_guard` | PII or heading loss | green on hosted; local run environment-sensitive (N4) | E1 and E3 `mix ci` carries both `--include` flags; E5 PII and home-path scan of every phase-added file found nothing |
| CI-01 | `ci.yml` regains headroom, every job and gate stays, contract test unedited | `mix test test/contract/ci_shape_test.exs && test "$(wc -l < .github/workflows/ci.yml)" -le 235` | a rule or the cap is violated | green | E5 `wc -l` is 230 (246 at `0a40930`); jobs unchanged; `git diff 0a40930 bd5c577 -- test/contract test/fixtures/ci_shape` empty; the `ci-gate` job is unchanged in the `ci.yml` diff; E3 `mix ci` success; E4 14-04 71 passed |
| CI-01 | The shared operator-host script runs on both lanes with the same test groups and flags (row restored from `14-RESEARCH.md`; the draft map dropped it) | hosted `core` and `floor` call `bin/verify_operator_host` | failure on either lane | green | E3 core `Check the operator host` 56 s and floor `Check the operator host against floor pins` 67 s, both success; E4 14-04 local runs on both lanes exit 0 |
| CI-01 | The `hosts/vanilla` compile joins `core` without a new job; the stale mutation label is corrected | `grep -c 'bin/verify_vanilla_host' .github/workflows/ci.yml` and `grep -c 'Cast and URLState' .github/workflows/ci.yml` | a missing step or the old label | green | E5 counts 1 and 0; `Run the mutation floors` count 1; E3 core step success |
| CI-01 | No root dependency, workflow or `paths:` added | `bin/verify_root_dependency_boundary` and `git diff --stat origin/main -- .github mix.exs mix.lock` | a root dependency change or a fourth workflow | green | E3 `Check root dependency policy and changes` success on core and floor; E5 `git diff 0a40930 bd5c577 -- mix.exs mix.lock mix.floor.lock lib` empty, `.github` diff is `ci.yml` only, 3 workflow files, 0 `paths:` |

## Wave 0 Requirements

- [x] `hosts/vanilla/` tree with its own lockfile (`hosts/vanilla/mix.lock` tracked; `deps.get --check-locked` green in E3)
- [x] `bin/verify_vanilla_host` and `bin/verify_operator_host` (both executable, `bash -n` ok, both run in E3)
- [x] Drift test outside `test/contract/` (`test/fablebook/install_docs_test.exs`)
- [x] Extended assertions and `not-run` lines in `bin/smoke_consumer` (E2)

## Manual-Only Verifications

None that need a human. Recorded not-run, none of them a pass:

- Browser rendering of the mounted page (no browser lane in this milestone), Igniter install (Installer phase), `bin/smoke_consumer --hex` and `--path unpacked` (hosted only at release, which this phase did not do).
- "Literal `phx.new` output" for the rest of `hosts/vanilla` is attested by the README Regenerate steps, the `14-RESEARCH.md` scratch regeneration and `14-01-SUMMARY.md`, not by an automated diff (G3).

## Validation Sign-Off

- [x] Every task has an automated verify or a Wave 0 dependency
- [x] Per-task checks are fast (format, touched test, `bash -n`); `bin/verify_vanilla_host` (32 s hosted) and `bin/smoke_consumer --path .` (77 s hosted) run per wave
- [x] `nyquist_compliant: true` set after execution and audit

**Approval:** recorded by the 2026-12-05 audit at `bd5c577` (all checks automated; no owner sign-off needed). Four WARNING follow-ups remain open; none blocks the phase.

## Validation Audit 2026-12-05

Mode: audit and record only. No test, source, workflow or script file was created or edited, nothing was pushed, and no workflow was dispatched. Audited head `bd5c577` (main, equal to branch `gsd/v0.13-phase-14-closeout`).

| Metric | Count |
|---|---|
| Gaps found | 4 (all WARNING) |
| BLOCKER | 0 |
| Resolved | 0 (audit only) |
| Escalated | 0 (no failing check, no implementation bug) |

**Verdict:** QA-04, LLM-01, DOCS-01 and CI-01 each have at least one passing automated check on an exact hosted head, or an explicitly recorded not-run reason. The gaps are test-strength and coverage-boundary gaps, not missing requirements.

**What the audit ran (E5, read-only):** `bash -n` and the executable bit on `bin/verify_vanilla_host`, `bin/verify_operator_host`, `bin/smoke_consumer`, `bin/verify_operator_host_prod` and `bin/verify_root_dependency_boundary`; `wc -l`, job list, workflow count, `paths:` count and label greps on `ci.yml`; `git diff` across `0a40930..bd5c577` for contract tests, fixtures, `mix.exs`, `mix.lock`, `mix.floor.lock`, `lib/` and `.github/`; tree identity of both PR heads against their squash commits outside `.planning/`; a swallow-construct grep (`|| true`, `set +e`) and a home-path and email scan of the phase-added files; `gh run view` of runs 47557316300, 47557318178 and 47559711502 including the hosted smoke log; and one scratch probe that replayed the drift test's matching algorithm in memory (script kept outside the repository and deleted).

**What it did not run:** `mix test` and every other `mix` task. Other `mix` and `beam` processes (from other repositories, none in this checkout) were running, and the local `lib/.DS_Store` makes the tarball test fail here (N4). The `mix` rows therefore rest on hosted exact-head runs E1 and E3 and on the SUMMARY-recorded local runs E4. The post-merge push run on `bd5c577` (run 47561062261) was `in_progress` when checked, so it counts as not-run until it concludes.

### Gaps

| # | Requirement | Severity | Gap | Recommended follow-up |
|---|-------------|----------|-----|-----------------------|
| G1 | DOCS-01 | WARNING | The drift check proves "these lines appear in this order" in the cited file (ordered subsequence over the whole file), not "this block is quoted faithfully". Structural lines such as `]` and `end` match anywhere later. The probe reproduced it: with `compilers:` deleted from `project/0` and moved into `deps/0`, the README `project` fence still matched (`:ok`) while `project/0` no longer held `compilers:`. Same as `14-REVIEW.md` WR-01. The in-test negative control covers only a changed line and a swap on the last citation, a Story. | Require contiguous runs (or block-anchored matches) and add a negative control on a `mix.exs` structural citation. The file is a non-contract test under `test/fablebook/`, so no ADR 0021 pairing applies. |
| G2 | LLM-01 | WARNING | "`not-run`, never `pass`" has no durable assertion. Evidence is log inspection (E2) plus a one-off scratch negative control (14-02). The final line is `smoke_consumer: pass (...)` even when two steps are `not-run` (`14-REVIEW.md` WR-02). Hosted proof of the hex-mode `not-run` lines does not exist until a release. | Collect skipped steps in `bin/smoke_consumer` and print them on the verdict line (for example `pass (not-run: ...)`); add a repeatable self-test of the failure direction, following the `--self-test` pattern already used by `bin/fetch_brand_sources`. |
| G3 | QA-04 | WARNING | "Literal `phx.new --no-ecto --no-mailer` output" is attested, not automated. The smoke checks wiring-line parity between a fresh host and the committed `mix.exs` and router, and `cmp`s the `storybook/` overlay; `config/`, `lib/`, `assets/` and the generated tests are never diffed against a fresh generation. | Diff the fresh host the smoke already generates against `hosts/vanilla` in the nightly job, normalising the random `secret_key_base` and salts and the hand-wired lines. Sequence it with the Installer phase, which also owns the deferred floor lockfile (Q42). |
| G4 | LLM-01 | WARNING | `assert_bundle ... icon check "<"` passes for any markup containing `<`, so the icon Scenario is barely asserted (`14-REVIEW.md` IN-01). The header Scenario assertions are strong. | Assert a stable fragment such as `hero-check` for the icon Scenario. |

G1, G2 and G4 are small edits that can share one quick task; G3 is a small nightly addition. None changes `lib/`, `.github/` or `test/contract/`, so none triggers the ADR 0021 pairing rule.

### Recorded boundaries (not gaps)

- **B1, per-PR coverage (Q42):** the bundle and prod-route proof runs only in `nightly` and release pull requests. `test/contract/ci_shape_test.exs` pins the exact smoke step and its bypass forms, so the step cannot be neutered quietly. The hosted receipt E2 is on `53f6185`; since that head only `bin/verify_operator_host` and `ci.yml` changed outside `.planning/`, so the guarded inputs (`bin/smoke_consumer`, `hosts/vanilla`, README, `usage-rules.md`) are unchanged and the receipt is reusable (VERIFICATION.md item 4). The next observation point is the scheduled nightly (`17 3 * * *`), which runs the smoke on both cron schedules.
- **B2, not-run by design:** mounted page render, Igniter install, `--hex` smoke and `--path unpacked` at release. No release, tag or publish happened.
- **B3, not re-run at audit time:** the DOCS-01 and CI-01 ExUnit rows, see "What it did not run".
- **B4, third-party warnings:** the hosted smoke log shows warnings printed while dependencies compile (for example a deprecated `xref: [exclude: ...]` key and an undefined `Postgrex.Interval.to_string/1` reference). The host projects' own compiles are gated with `--warnings-as-errors` and passed.

### Notes for the closeout commit (outside this audit's edit scope)

- **N1:** `14-04-SUMMARY.md` still says the PR B receipts are "to be recorded". They are: PR #134, head `26b10e7`, merge `bd5c577`, run 47559711502 (E3). `14-SECURITY.md` open item 1 asks for the same. `14-03-SUMMARY.md` and `14-04-SUMMARY.md` frontmatter still say `status: partial`.
- **N2:** `.planning/ROADMAP.md` traceability rows for QA-04, LLM-01, DOCS-01 and CI-01 say Pending; `.planning/REQUIREMENTS.md` says Complete.
- **N3:** PR B `floor` took 12m57s against a 15-minute timeout (PR A floor 11m23s, dispatch 651 s); `core` took 10m19s against 20. Timing only, so a performance note for `.planning/CI-PERFORMANCE.md` under VERIFICATION.md items 8 and 9, not a gate.
- **N4:** the ignored, untracked `lib/.DS_Store` on this macOS checkout fails `test/contract/tarball_test.exs`, so a local `mix ci` exits non-zero (14-03). Hosted CI passes. Delete the file, or fix the test in a contract-test-only PR (ADR 0021).
