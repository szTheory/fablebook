---
phase: 23-ci-headroom-and-browser-runner
verified: 2026-12-19T19:38:29Z
status: passed
score: 22/22 must-haves verified
covered_files: [".github/workflows/ci.yml", ".planning/intent/OPEN-QUESTIONS.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-01-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-01-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-02-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-02-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-03-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-03-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-04-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-04-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-REVIEW-DISPOSITION.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-UAT.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-VALIDATION.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-01-ci-headroom.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-02-hosted-receipt.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-04-digest-inspection.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-package-legitimacy.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-criteria.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-run.log", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-runner-test.exs.txt", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-vanilla.patch", "bin/plt_key", "bin/run_mutation_floors", "bin/verify_ci_hosts", "bin/verify_hex_audit", "docs/adr/0011-browser-runner.md", "test/contract/ci_scripts_test.exs"]
covered_digest: "v4:sha256:e5777b0605ad9b09cbb13c4fbb8e1b90f1f4787d3c0c4f9ca3fc742dd4b4060a"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: 21/22
  gaps_closed:
    - "Owner approval of the package-legitimacy facts is now recorded in .planning/intent/sources/2026-12-19-01-approve-browser-runner-spike-packages.md (INT-20261219-01) and accepted in 23-UAT.md; truth 14 moves from UNCERTAIN to VERIFIED."
    - "The 23-VALIDATION.md flip question is decided and recorded as intentional in 23-UAT.md; the frontmatter stays draft by the plan's own conditional, not as an open question."
    - "WR-01/WR-02 fixed in PR #170 and pinned by test/contract/ci_scripts_test.exs; WR-03 fixed by evidence/23-04-digest-inspection.md; WR-04 fixed by the ADR wrapper-placement bullet; IN-01/IN-02/IN-03 fixed in the ADR."
  gaps_remaining: []
  regressions: []
---

# Phase 23: CI headroom and browser runner Verification Report

**Phase Goal:** The CI workflow has room for one more job with every existing gate intact, and the project has a recorded, spike-backed choice of browser runner (with its pin, missing-baseline guard and fallback) that Phase 24 can build on.
**Verified:** 2026-12-19T19:38:29Z
**Status:** passed
**Re-verification:** Yes — after the PR #170/#171 hardening and the 23-UAT.md decisions

**Mode note:** ROADMAP labels Phase 23 `Mode: mvp`, but its goal is an infrastructure outcome, not a user story ("As a …, I want …, so that …"). Goal-backward verification against the four ROADMAP success criteria was performed; a User Flow Coverage table is not applicable. This is a process observation, not a phase-goal gap.

**Prior-report note:** The previous report's frontmatter read `status: passed` while its body read `human_needed`. Both human items have since been answered with committed evidence (INT-20261219-01 and 23-UAT.md), and the code review's warning findings were fixed; the status is now consistently `passed`.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | `.github/workflows/ci.yml` is at most 220 lines with every job, `needs` entry, SHA-pinned `uses:`, `timeout-minutes` and matrix unchanged (23-01) | ✓ VERIFIED | Current tree: `wc -l` = 219; job ids unchanged; `uses:` 21/21, `timeout-minutes:` 8/8, `needs:` 1/1, `runs-on:` 8/8 against `07e8b77` |
| 2 | Seven existing step groups moved or trimmed, none removed (23-01) | ✓ VERIFIED | `bin/verify_hex_audit` (hex pin, `sort -V` check, audit), `bin/plt_key` (two `sha256sum` lines), `bin/run_mutation_floors` (`MIX_ENV=test`, `deps.get --check-locked`, `deps.compile muex`, `elixir test/mutation_floor.exs`), `bin/verify_ci_hosts`; `id: plt-key` (ci.yml:100), nightly `if:` (ci.yml:167), security step (ci.yml:127), core/floor steps (ci.yml:53,83) all present |
| 3 | Moved host checks run the same commands, partitions and order; the dispatcher fails loudly on unset partition or unknown lane and prints a "no host checks" line (23-01) | ✓ VERIFIED | Current-tree dry run: core 1/2/3/4 = 0/1/7/0, floor 1/2/3/4 = 0/0/5/0; command lists match the removed YAML including `env -u FABLEBOOK_FLOOR`; unset `MIX_TEST_PARTITION` exits 1, unknown lane exits 2, `core 1` prints `no host checks for core partition 1` |
| 4 | No `test/contract/**` file changed by the refactor plan, and no `ci_shape_test`/`ci_health_test` pin changed (23-01) | ✓ VERIFIED | `git diff --name-status 6af9a31^ 6af9a31 -- test/contract` is empty; the only `.github` file changed is `.github/workflows/ci.yml` |
| 5 | The four pinned contract files still pass unchanged (23-01) | ✓ VERIFIED | Re-run this session: `mix test test/contract/ci_shape_test.exs test/contract/ci_health_test.exs test/contract/hex_publish_test.exs test/contract/dependency_budget_test.exs` → `265 passed, 1 excluded` (366.9 s) |
| 6 | A refactor-only PR was opened, then squash-merged pinned to the exact reviewed head after a green exact-head run; no `[ci skip]`, empty-commit recovery or note commit after CI started (23-02) | ✓ VERIFIED | `gh pr view 166` → `MERGED e4471d070686ff7d7b536d587ba5f6cc596238bb 6af9a318e30f207a02cfc56515b9703622349ad7`; `gh run view 48599650727` → `e4471d0… success`; PR #167 → `MERGED 7e54587c… 4ffc0dc…`; run 50515181866 → `7e54587c… success` |
| 7 | The hosted run shows the moved checks actually ran: vanilla on core 2, operator on core 3 and floor 3, "no host checks" on five legs (23-02) | ✓ VERIFIED | Committed `evidence/23-02-hosted-receipt.md` records the full-log counts: vanilla 1, operator 2, no-host 5, hex-audit lines and PLT key lines present (unchanged since the prior verification) |
| 8 | `ci.yml` on main is at most 220 lines after the merge, and the PR diff touches no `test/contract/**` (23-02) | ✓ VERIFIED | Current tree 219 lines; `git diff --name-status 6af9a31^ 6af9a31 -- test/contract` empty |
| 9 | The exact-head run's queue and critical-path time are recorded against a comparable main run with a no-added-job/serial-step conclusion (23-02) | ✓ VERIFIED | `evidence/23-02-hosted-receipt.md` records wall 348 s vs main 298 s and PR 165 442 s, longest job 299 s vs 291 s, conclusion "No safe CI improvement identified" |
| 10 | The next branch `gsd/v0.17-23-runner-decision` was cut from the updated `origin/main` (23-02) | ✓ VERIFIED | Branch exists locally and on origin; `git merge-base --is-ancestor 6af9a31 gsd/v0.17-23-runner-decision` succeeds |
| 11 | The three in-scope criteria were run against a real `hosts/vanilla` canvas with `phoenix_test_playwright 0.19.0` and recorded with a reason and a log line (23-03) | ✓ VERIFIED | `evidence/23-spike-criteria.md` rows C1, 3, C2 = `pass`; `evidence/23-spike-run.log` contains `SPIKE\|C1\|pass`, `SPIKE\|3\|pass`, `SPIKE\|C2\|pass`, resolved versions and the stock CSP text; the discarded test is preserved at `23-spike-runner-test.exs.txt` |
| 12 | Every other criterion is `not-run` with a reason; nothing that did not run is `pass` (23-03) | ✓ VERIFIED | Ledger has exactly 15 rows; verdict vocabulary is only `pass`/`fail`/`not-run`; the 12 out-of-scope rows are `not-run`; zero out-of-scope rows are `pass` |
| 13 | The spike wrote no shipped code: all host edits reverted, the dependency never reached the root `mix.exs`, `git status` outside `.planning/` is clean (23-03) | ✓ VERIFIED | `git diff --name-only origin/main -- hosts mix.exs mix.lock mix.floor.lock` is empty; no `phoenix_test_playwright` in root/host manifests; no `data-spike-mounted` remains |
| 14 | No package was installed before a human saw the registry facts (blocking-human checkpoint, never auto-approved); the install was exact pin `== 0.19.0` + Playwright 1.64.1 and `bypass_csp` was never set (23-03) | ✓ VERIFIED | The owner's approval is now committed: `.planning/intent/sources/2026-12-19-01-approve-browser-runner-spike-packages.md` (INT-20261219-01) records "yes" to the exact pins after the registry facts in `evidence/23-package-legitimacy.md`, and `23-UAT.md` test 1 is `pass`. The lock patch shows `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}` and `playwright_ex 0.16.0`; `bypass_csp` appears 0 times in the spike artifacts |
| 15 | The ledger records Phase 24 facts: stock CSP text, hook registration status, asset build, resolved versions and workaround count (23-03) | ✓ VERIFIED | Ledger header records resolved versions and 5 workaround lines; "Findings for Phase 24" records `base-uri 'self'; frame-ancestors 'self';`, `FablebookCanvas` absent from `hosts/vanilla`, successful `assets.setup`/`assets.build`, the npm-vs-pnpm choice, the port override and the reachable child `contentDocument` |
| 16 | A dated ADR 0011 amendment names the runner and exact pin: `phoenix_test_playwright == 0.19.0`, `playwright_ex` 0.16.x, npm Playwright 1.64.1, container tag and observed digest (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:31` names the pin, `playwright_ex 0.16.0`, Playwright 1.64.1, `mcr.microsoft.com/playwright:v1.64.1-noble` and digest `sha256:2f05f8a7…8768f`; the dated tool output is now committed at `evidence/23-04-digest-inspection.md`, matching the ADR |
| 17 | The decision states a missing-baseline guard grounded in the verified behavior and supersedes the weaker `CI=true` bullet (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:34`: `File.exists?` pre-check before the runner unless an accept flag is set, in every environment; names the superseded `CI=true` line; `git status --porcelain test/__screenshots__` empty; baseline set equals the manifest; `threshold: 0.1`, `max_diff_pixels: 0` |
| 18 | The decision names the generated `@playwright/test` fallback and lists media emulation, viewport sweeps and visual baselines as out of scope (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:35,45`; reversal trigger restated unchanged; out-of-scope list includes criteria 1, 2, 5, 6, 7, 8, 9, 10, 11, 12, 13 |
| 19 | The decision records dependency placement: `hosts/vanilla/mix.exs` only, `only: :test, runtime: false`, root dependency files and budget untouched, ADR 0018 cited (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:32`; cites ADR 0018's optional listing and Node-behind-opt-in allowance; `git diff --name-only origin/main -- mix.exs mix.lock mix.floor.lock hosts` is empty |
| 20 | Spike results are cited without upgrading any verdict; a `not-run` in-scope row would stay `not-run`; status flips only when all three in-scope rows pass (23-04) | ✓ VERIFIED | ADR results table copies C1/3/C2 as `pass` from the ledger; all three passed, so the status line is `Accepted (Phase 23 spike, 2026-12-19)`; the twelve out-of-scope rows remain `not-run` and are named open |
| 21 | Q1 and Q9 are not struck and each carries one pointer to the amendment (23-04) | ✓ VERIFIED | `.planning/intent/OPEN-QUESTIONS.md` rows Q1 and Q9 both contain the 2026-12-19 amendment pointer and remain in place |
| 22 | The second PR changes no `test/` or root dependency file, is merged pinned to its reviewed head after a green exact-head run, and adds no note commit after CI started (23-04) | ✓ VERIFIED | `git diff --name-status 4ffc0dc^ 4ffc0dc` contains no `test/`, `lib/`, `.github/`, `hosts/` or root dependency path; run 50515181866 `success` on `7e54587c…`; merge `4ffc0dc…`; SUMMARY/closeout docs landed after the merge on the closeout branch |

**Score:** 22/22 truths verified (0 uncertain, 0 present-behavior-unverified)

### Deferred / Out of Scope

The twelve spike criteria outside the containment slice (1 ARIA, 2 byte-identical screenshots, 4 WebSocket bytes, 5 axe under a nonce CSP, 6 sharding, 7 media emulation, 8 per-rendition viewport, 9 Mix-task use, 10 dev availability, 11 remote server, 12 Apple Silicon determinism, 13 probe injection) are `not-run` with reasons and remain open under Q9. They are Phase 24 design inputs, not Phase 23 gaps; media emulation, viewport sweeps and visual baselines are explicitly out of the v0.17 scope in REQUIREMENTS.md.

`23-VALIDATION.md` remains `status: draft` because the plan's own flip condition ("every task carried an automated verify") is not literally met by the 23-03 blocking-human checkpoint. `23-UAT.md` test 2 records the orchestrator's reading as intentional, so this is a recorded decision, not an open question or a lowered gate.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `.github/workflows/ci.yml` | Same jobs/gates at most 220 lines | ✓ VERIFIED | 219 lines; invariants equal to `07e8b77` |
| `bin/verify_ci_hosts` | Lane/partition dispatcher, fail-closed | ✓ VERIFIED | Mode 100755; `bash -n` and shellcheck clean; explicit no-op set core 1/4, floor 1/2/4; unknown input exits 2; dry run accepts only `1` and refuses under `CI`/`GITHUB_ACTIONS`; pinned by `test/contract/ci_scripts_test.exs` |
| `bin/verify_hex_audit` | Hex pin, version check and audit | ✓ VERIFIED | Mode 100755; commands byte-identical to the removed YAML |
| `bin/plt_key` | Byte-identical PLT key to `GITHUB_OUTPUT` | ✓ VERIFIED | Mode 100755; key format matches the removed inline lines; hosted `plt-Linux-X64-…` lines present |
| `bin/run_mutation_floors` | Nightly mutation-floor command | ✓ VERIFIED | Mode 100755; `MIX_ENV=test`, `deps.get --check-locked`, `deps.compile muex`, `elixir test/mutation_floor.exs` |
| `test/contract/ci_scripts_test.exs` | Fail-first guard for the dispatcher and moved scripts | ✓ VERIFIED | Added by PR #170; re-run this session → 10 passed |
| `evidence/23-01-ci-headroom.md` | Per-move counts, dispatch smoke, unchanged gates, local runs | ✓ VERIFIED | Present; 247→219; `ran:`/`not-run:` lines; no `/Users/` |
| `evidence/23-02-hosted-receipt.md` | PR, head, run link, counts, timings, `ci_shape_test:` line | ✓ VERIFIED | Present; run 48599650727; counts and timings recorded |
| `evidence/23-package-legitimacy.md` | Registry facts before install | ✓ VERIFIED | Three package sections, no email addresses, no home paths; approval recorded in INT-20261219-01 |
| `evidence/23-spike-criteria.md` | 15-row ledger with verdicts and reasons | ✓ VERIFIED | 15 rows; C1/3/C2 `pass`; 12 `not-run`; findings present |
| `evidence/23-spike-run.log` | Scrubbed run with `SPIKE\|` lines | ✓ VERIFIED | 3 `SPIKE\|` lines, tested commit, versions, stock CSP, Chromium revision 1248 |
| `evidence/23-spike-vanilla.patch`, `23-spike-runner-test.exs.txt` | Discarded spike code kept as evidence | ✓ VERIFIED | 78-line patch and 183-line test text; exact pin visible |
| `evidence/23-04-digest-inspection.md` | Committed digest tool output | ✓ VERIFIED | Records `docker buildx imagetools inspect` output and the manifest-list digest the ADR cites |
| `docs/adr/0011-browser-runner.md` | Dated amendment with runner, pin, guard, fallback, scope, results | ✓ VERIFIED | Exactly one `## Amendments (Phase 23 browser spike` heading; 21/21 required tokens present; no banned vocabulary; WR-04 wrapper-placement bullet added |
| `.planning/intent/OPEN-QUESTIONS.md` | Q1/Q9 pointers, rows not struck | ✓ VERIFIED | Both rows present with pointer sentences |
| `23-VALIDATION.md` | Frontmatter flipped only when the condition holds | ✓ RECORDED AS INTENTIONAL | Still `status: draft`; the plan withholds the flip because 23-03 Task 1 has no automated verify. Decided in `23-UAT.md` test 2 |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `.github/workflows/ci.yml` | `bin/verify_ci_hosts` | core/floor steps run `bin/verify_ci_hosts core\|floor` | ✓ WIRED | ci.yml:54, 84; script reads the job's `MIX_TEST_PARTITION` |
| `bin/verify_ci_hosts` | `bin/verify_vanilla_host` | core partition 2 | ✓ WIRED | Dry run prints `+ bin/verify_vanilla_host`; hosted core 2 log shows the pass line |
| `bin/verify_ci_hosts` | `bin/verify_operator_host` | core partition 3 and floor partition 3 | ✓ WIRED | Dry run prints it last in both lanes; hosted logs show two pass lines |
| `.github/workflows/ci.yml` | `bin/plt_key` | `id: plt-key` output consumed by cache steps | ✓ WIRED | ci.yml:100-106; hosted log shows `plt-Linux-X64-…` key |
| `test/contract/ci_scripts_test.exs` | `bin/verify_ci_hosts` | `System.cmd(@script, …)` dispatch assertions | ✓ WIRED | Re-run: 10 tests pass, covering command counts, no-op lines, unknown input and dry-run guards |
| `test/contract/ci_scripts_test.exs` | `.github/workflows/ci.yml` | `File.read!(@ci_yml)` invocation counts and matrix assertions | ✓ WIRED | Asserts exactly one invocation of each moved script and the four-partition matrices |
| `evidence/23-02-hosted-receipt.md` | `.github/workflows/ci.yml` exact-head run | records run 48599650727 whose `core` and `floor` step logs show the moved checks | ✓ WIRED | Log counts recorded; `ci_shape_test:` inference recorded |
| `evidence/23-spike-criteria.md` | `evidence/23-spike-run.log` | every `pass` row cites a `SPIKE\|<row>\|pass` line | ✓ WIRED | C1, 3, C2 all have matching log lines |
| `docs/adr/0011-browser-runner.md` | `evidence/23-spike-criteria.md` | results table and ledger link | ✓ WIRED | Amendment links the ledger and copies the three verdicts |
| `docs/adr/0011-browser-runner.md` | `evidence/23-04-digest-inspection.md` | digest receipt link | ✓ WIRED | Amendment links the committed inspection output |
| `docs/adr/0011-browser-runner.md` | `docs/adr/0018-dependency-budget.md` | dependency-placement paragraph | ✓ WIRED | Amendment cites ADR 0018 as the justification |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `bin/verify_ci_hosts` | `MIX_TEST_PARTITION` | CI job env from `matrix.partition` | Yes — dispatches the real commands | ✓ FLOWING |
| `.github/workflows/ci.yml` dialyzer | `steps.plt-key.outputs.key` | `bin/plt_key` → `$GITHUB_OUTPUT` | Yes — hosted cache hit under the same key format | ✓ FLOWING |
| `.github/workflows/ci.yml` security | audit output | `bin/verify_hex_audit` → `mix hex.audit` | Yes — hosted log records "No retired or security advisory packages found" | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Dispatcher command counts per lane/partition | `FABLEBOOK_CI_HOSTS_DRY_RUN=1 MIX_TEST_PARTITION=<n> bin/verify_ci_hosts <lane>` | 0/1/7/0 and 0/0/5/0 | ✓ PASS |
| Failsafe: unset partition | `env -u MIX_TEST_PARTITION … bin/verify_ci_hosts core` | exit 1 | ✓ PASS |
| Failsafe: unknown lane | `… bin/verify_ci_hosts bogus` | exit 2 | ✓ PASS |
| Failsafe: unknown partition | `… MIX_TEST_PARTITION=99 bin/verify_ci_hosts core` (contract test) | exit 2 | ✓ PASS |
| Failsafe: dry-run bad value | `FABLEBOOK_CI_HOSTS_DRY_RUN=yes …` | exit 2 | ✓ PASS |
| Failsafe: dry-run under CI | `CI=true FABLEBOOK_CI_HOSTS_DRY_RUN=1 …` | exit 2 | ✓ PASS |
| Script syntax and lint | `bash -n` + `shellcheck` on all four scripts | clean | ✓ PASS |
| Dispatcher guard test | `mix test test/contract/ci_scripts_test.exs` | 10 passed | ✓ PASS |
| Pinned contract tests | `mix test` on the four files | 265 passed, 1 excluded | ✓ PASS |
| Hosted exact heads | `gh pr view` / `gh run view` on PRs 166/167 | MERGED; runs `success` on `e4471d0` and `7e54587c` | ✓ PASS |
| ADR required tokens | grep of 21 required tokens | 0 missing | ✓ PASS |
| ADR structure | heading count and banned-vocabulary grep | 1 heading; 0 banned words | ✓ PASS |
| Ledger structure | grep/awk over the ledger | 15 rows, 3 pass, 12 not-run, no out-of-scope pass | ✓ PASS |
| Privacy scan | `/Users/` and email pattern over evidence and ADR | 0 hits | ✓ PASS |
| Debt markers | `TBD\|FIXME\|XXX\|TODO\|HACK\|PLACEHOLDER` over changed files | 0 hits | ✓ PASS |

### Probe Execution

| Probe | Command | Result | Status |
|-------|---------|--------|--------|
| `23-spike-runner-test.exs.txt` (C1, 3, C2) | Not rerun — the spike was reverted by design and the test is preserved as evidence text | Committed log has three `SPIKE\|…\|pass` lines; the shipped tree has no runnable spike test | RECORDED, NOT RE-EXECUTED |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| FIDEL-01 | 23-01, 23-02 | Refactor-only PR frees ≥30 lines under the 250-line cap with every gate intact and no contract test edited in the same PR | ✓ SATISFIED | `ci.yml` 247→219 (31 lines of headroom); PR #166 touched no `test/contract` file; green exact-head run 48599650727; contract tests 265 passed |
| FIDEL-02 | 23-03, 23-04 | Recorded decision answering Q1/Q9 naming the runner, exact pin, missing-baseline guard and fallback; media/viewport/baselines out | ✓ SATISFIED | ADR 0011 amendment on main with `== 0.19.0`, guard, `@playwright/test` fallback, out-of-scope list; Q1/Q9 pointers; ledger-backed; INT-20261219-01 records the approval |

No orphaned requirements: REQUIREMENTS.md maps only FIDEL-01 and FIDEL-02 to Phase 23, and both appear in plan frontmatter. REQUIREMENTS.md now shows both as complete (`[x]` and traceability row `Complete`), closing the prior bookkeeping note.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `bin/verify_hex_audit` | 6-8 | Version check is tautological after `mix local.hex 2.6.0 --force` | ℹ️ Info (IN-04, open) | Moved verbatim from the old CI step; recorded open in `23-REVIEW-DISPOSITION.md`; not a phase gap |

Prior warning findings WR-01 to WR-04 and info findings IN-01 to IN-03 are fixed and recorded in `23-REVIEW-DISPOSITION.md`:

- **WR-01** (silent no-op on unexpected partitions): fixed by the explicit no-op set and exit 2 on unknown input; pinned by `test/contract/ci_scripts_test.exs`.
- **WR-02** (dry run enabled by any non-empty value, no CI guard): fixed; dry run accepts only `1` and refuses under `CI`/`GITHUB_ACTIONS`; pinned by the same test.
- **WR-03** (dated digest with no committed receipt): fixed by `evidence/23-04-digest-inspection.md`, linked from the ADR.
- **WR-04** (Decision vs amendment placement wording): fixed by the ADR's "Wrapper placement, superseding…" bullet.
- **IN-01/IN-02/IN-03** (twelve-rows count, stale 0.16.x context, "every minor" overstatement): fixed in the ADR.

No `TBD`, `FIXME` or `XXX` debt markers were found in any file modified by this phase.

### Human Verification Required

None. Both items from the prior report are now satisfied by committed evidence and are not re-listed:

1. **Package-legitimacy approval** — recorded in `.planning/intent/sources/2026-12-19-01-approve-browser-runner-spike-packages.md` (INT-20261219-01), accepted in `23-UAT.md` test 1 (`pass`).
2. **23-VALIDATION.md flip decision** — recorded in `23-UAT.md` test 2 (`pass`): the frontmatter stays `draft` because the plan's literal flip condition is not met; the gap is intentional.

### Gaps Summary

No blocking gap prevents the phase goal. Both goal clauses are true in the current tree: `ci.yml` on `main` is 219 lines with every job, SHA pin, timeout, `needs` entry and required check intact (PR #166, green run 48599650727, 265 contract tests passing), and ADR 0011 carries a dated, spike-backed runner decision with the exact pin, the missing-baseline guard, the committed digest receipt and the `@playwright/test` fallback (PR #167, green run 50515181866, merge `4ffc0dc`).

The prior report's single uncertain truth (owner package approval) is now VERIFIED by INT-20261219-01. The prior warning findings are fixed and guarded by a new contract test. The remaining open item is the informational IN-04 note about the moved Hex version check, which is recorded open by design and is not a must-have gap for FIDEL-01 or FIDEL-02.

---

_Verified: 2026-12-19T19:38:29Z_
_Verifier: Claude (gsd-verifier)_
