---
phase: 23-ci-headroom-and-browser-runner
verified: 2026-12-19T17:40:27Z
status: human_needed
score: 21/22 must-haves verified
covered_files: [".github/workflows/ci.yml", ".planning/intent/OPEN-QUESTIONS.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-01-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-01-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-02-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-02-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-03-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-03-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-04-PLAN.md", ".planning/phases/23-ci-headroom-and-browser-runner/23-04-SUMMARY.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-01-ci-headroom.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-02-hosted-receipt.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-package-legitimacy.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-criteria.md", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-run.log", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-runner-test.exs.txt", ".planning/phases/23-ci-headroom-and-browser-runner/evidence/23-spike-vanilla.patch", "bin/plt_key", "bin/run_mutation_floors", "bin/verify_ci_hosts", "bin/verify_hex_audit", "docs/adr/0011-browser-runner.md"]
covered_digest: "v4:sha256:1ba24eaa697c6ed34b61b832bd30bb3d2ef3eca2dc6c6ff070298f39052009a3"
behavior_unverified: 0
overrides_applied: 0
human_verification:
  - test: "Confirm the owner approved the package-legitimacy facts in evidence/23-package-legitimacy.md before the first `mix deps.get` in hosts/vanilla (phoenix_test_playwright == 0.19.0, playwright_ex 0.16.0, npm playwright@1.64.1)."
    expected: "The owner confirms the blocking-human checkpoint was answered 'approved' before any install; if it was not, the spike's package install is a process breach and the runner decision must be re-confirmed."
    why_human: "The repository records the registry facts and the exact pins, but not the owner's reply or its timing. The approval happened in a prior session and cannot be proven from committed files."
  - test: "Decide whether a `checkpoint:human-verify` gate (23-03 Task 1) satisfies 23-04 Task 3's flip condition ('every task carried an automated verify'). If it does, set 23-VALIDATION.md to status validated / nyquist_compliant true / wave_0_complete true and commit it on the closeout branch; if it does not, record the gap as intentional."
    expected: "A recorded decision and, if positive, the 23-VALIDATION.md frontmatter flip with the four Wave 0 scripts present on origin/main and both phase PR exact-head runs green (both already true)."
    why_human: "The plan explicitly withholds the flip when the condition is not literally met and leaves the interpretation to the orchestrator/owner; the code and evidence support either reading."
---

# Phase 23: CI headroom and browser runner Verification Report

**Phase Goal:** The CI workflow has room for one more job with every existing gate intact, and the project has a recorded, spike-backed choice of browser runner (with its pin, missing-baseline guard and fallback) that Phase 24 can build on.
**Verified:** 2026-12-19T17:40:27Z
**Status:** human_needed
**Re-verification:** No — initial verification

**Mode note:** ROADMAP labels Phase 23 `Mode: mvp`, but its goal is an infrastructure outcome, not a user story ("As a …, I want …, so that …"). Under the orchestrator's direction, goal-backward verification against the four ROADMAP success criteria was performed; a User Flow Coverage table is not applicable to this phase. This is a process observation, not a phase-goal gap.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | `.github/workflows/ci.yml` is at most 220 lines with every job, `needs` entry, SHA-pinned `uses:`, `timeout-minutes` and matrix unchanged (23-01) | ✓ VERIFIED | `wc -l` = 219 on `origin/main`; job ids identical to `07e8b77`; `uses:` 21/21, `timeout-minutes:` 8/8, `needs:` 1/1, `runs-on:` 8/8; matrix `[1,2,3,4]` unchanged |
| 2 | Seven existing step groups moved or trimmed, none removed (23-01) | ✓ VERIFIED | `bin/verify_hex_audit`, `bin/plt_key`, `bin/run_mutation_floors`, `bin/verify_ci_hosts` hold the moved bodies; `id: plt-key` (ci.yml:100), nightly `if:` (ci.yml:167), security step (ci.yml:127), core/floor steps (ci.yml:46,54,74,84) all present |
| 3 | Moved host checks run the same commands, partitions and order; the dispatcher fails loudly on unset partition or unknown lane and prints a "no host checks" line (23-01) | ✓ VERIFIED | Dry-run counts core 1/2/3/4 = 0/1/7/0, floor 1/2/3/4 = 0/0/5/0; command lists match the removed YAML at `07e8b77` exactly, including `env -u FABLEBOOK_FLOOR`; unset `MIX_TEST_PARTITION` exits 1, unknown lane exits 2, core 1 prints `no host checks for core partition 1` |
| 4 | No `test/contract/**` file changed by the refactor plan, and no `ci_shape_test`/`ci_health_test` pin changed (23-01) | ✓ VERIFIED | `git diff --name-status 6af9a31^ 6af9a31 -- test/contract` is empty; the only `.github` file changed is `.github/workflows/ci.yml` |
| 5 | The four pinned contract files still pass unchanged (23-01) | ✓ VERIFIED | `mix test test/contract/ci_shape_test.exs test/contract/ci_health_test.exs test/contract/hex_publish_test.exs test/contract/dependency_budget_test.exs` → `265 passed, 1 excluded` |
| 6 | A refactor-only PR was opened, then squash-merged pinned to the exact reviewed head after a green exact-head run; no `[ci skip]`, empty-commit recovery or note commit after CI started (23-02) | ✓ VERIFIED | PR #166 `MERGED`, head `e4471d0`, merge `6af9a31`; run 48599650727 `success` with `headSha e4471d0`; PR #167 `MERGED`, head `7e54587`, merge `4ffc0dc`; run 50515181866 `success` with `headSha 7e54587` |
| 7 | The hosted run shows the moved checks actually ran: vanilla on core 2, operator on core 3 and floor 3, "no host checks" on five legs (23-02) | ✓ VERIFIED | `gh run view 48599650727 --log`: `vanilla host verification passed` ×1, `operator host production verification passed` ×2, `no host checks for` ×5; `mix hex.audit` clean lines ×3 and PLT key lines ×3 present |
| 8 | `ci.yml` on main is at most 220 lines after the merge, and the PR diff touches no `test/contract/**` (23-02) | ✓ VERIFIED | `git show origin/main:.github/workflows/ci.yml` = 219 lines; `git diff --name-status 6af9a31^ 6af9a31 -- test/contract` empty |
| 9 | The exact-head run's queue and critical-path time are recorded against a comparable main run with a no-added-job/serial-step conclusion (23-02) | ✓ VERIFIED | `evidence/23-02-hosted-receipt.md` records wall 348 s vs main 298 s and PR 165 442 s, longest job 299 s vs 291 s, and the conclusion "No safe CI improvement identified" |
| 10 | The next branch `gsd/v0.17-23-runner-decision` was cut from the updated `origin/main` (23-02) | ✓ VERIFIED | Branch exists locally and on origin; `git merge-base --is-ancestor 6af9a31 gsd/v0.17-23-runner-decision` succeeds; its head `7e54587` was the reviewed phase PR head |
| 11 | The three in-scope criteria were run against a real `hosts/vanilla` canvas with `phoenix_test_playwright 0.19.0` and recorded with a reason and a log line (23-03) | ✓ VERIFIED | `evidence/23-spike-criteria.md` rows C1, 3, C2 = `pass`; `evidence/23-spike-run.log` contains `SPIKE\|C1\|pass`, `SPIKE\|3\|pass`, `SPIKE\|C2\|pass`, resolved versions and the stock CSP text; the discarded test is preserved at `23-spike-runner-test.exs.txt`. The spike is intentionally not reproducible in the shipped tree; the committed run log is the evidence of record |
| 12 | Every other criterion is `not-run` with a reason; nothing that did not run is `pass` (23-03) | ✓ VERIFIED | Ledger has exactly 15 rows; verdict vocabulary is only `pass`/`fail`/`not-run`; 12 out-of-scope rows are `not-run`; zero out-of-scope rows are `pass` |
| 13 | The spike wrote no shipped code: all host edits reverted, the dependency never reached the root `mix.exs`, `git status` outside `.planning/` is clean (23-03) | ✓ VERIFIED | `git diff --name-only origin/main -- hosts mix.exs mix.lock mix.floor.lock` is empty; no `phoenix_test_playwright` in root/host manifests; `hosts/vanilla/assets/js/app.js` has only `colocatedHooks`; no `data-spike-mounted` remains |
| 14 | No package was installed before a human saw the registry facts (blocking-human checkpoint, never auto-approved); the install was exact pin `== 0.19.0` + Playwright 1.64.1 and `bypass_csp` was never set (23-03) | ? UNCERTAIN | Registry facts are committed (`evidence/23-package-legitimacy.md`); the lock patch shows `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}` and `playwright_ex 0.16.0`; `bypass_csp` appears 0 times in the spike artifacts. The owner's "approved" reply and its timing are not recorded in the repository — see Human Verification 1 |
| 15 | The ledger records Phase 24 facts: stock CSP text, hook registration status, asset build, resolved versions and workaround count (23-03) | ✓ VERIFIED | Ledger header records resolved versions and 5 workaround lines; "Findings for Phase 24" records `base-uri 'self'; frame-ancestors 'self';`, `FablebookCanvas` absent from `hosts/vanilla`, successful `assets.setup`/`assets.build`, the npm-vs-pnpm choice, the port override and the reachable child `contentDocument` |
| 16 | A dated ADR 0011 amendment names the runner and exact pin: `phoenix_test_playwright == 0.19.0`, `playwright_ex` 0.16.x, npm Playwright 1.64.1, container tag and observed digest (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:31`; `docker buildx imagetools inspect mcr.microsoft.com/playwright:v1.64.1-noble` re-run during verification reports manifest-list digest `sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f`, matching the amendment |
| 17 | The decision states a missing-baseline guard grounded in the verified behavior and supersedes the weaker `CI=true` bullet (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:33`: `File.exists?` pre-check before the runner unless an accept flag is set, in every environment; `git status --porcelain test/__screenshots__` empty; baseline set equals the manifest; `threshold: 0.1`, `max_diff_pixels: 0`; names the superseded `CI=true` line |
| 18 | The decision names the generated `@playwright/test` fallback and lists media emulation, viewport sweeps and visual baselines as out of scope (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:34,44`; reversal trigger restated unchanged; out-of-scope list includes criteria 1, 2, 5, 6, 7, 8, 9, 10, 11, 12, 13 |
| 19 | The decision records dependency placement: `hosts/vanilla/mix.exs` only, `only: :test, runtime: false`, root dependency files and budget untouched, ADR 0018 cited (23-04) | ✓ VERIFIED | `docs/adr/0011-browser-runner.md:32`; cites ADR 0018's optional listing and Node-behind-opt-in allowance; `git diff --name-only origin/main -- mix.exs mix.lock mix.floor.lock hosts` is empty |
| 20 | Spike results are cited without upgrading any verdict; a `not-run` in-scope row would stay `not-run`; status flips only when all three in-scope rows pass (23-04) | ✓ VERIFIED | ADR results table copies C1/3/C2 as `pass` from the ledger; all three passed, so the status line is `Accepted (Phase 23 spike, 2026-12-19)`; the twelve out-of-scope rows remain `not-run` and are named open |
| 21 | Q1 and Q9 are not struck and each carries one pointer to the amendment (23-04) | ✓ VERIFIED | `.planning/intent/OPEN-QUESTIONS.md` rows Q1 and Q9 both contain the 2026-12-19 amendment pointer and remain in place |
| 22 | The second PR changes no `test/` or root dependency file, is merged pinned to its reviewed head after a green exact-head run, and adds no note commit after CI started (23-04) | ✓ VERIFIED | `git diff --name-status 4ffc0dc^ 4ffc0dc` contains no `test/`, `lib/`, `.github/`, `hosts/` or root dependency path; run 50515181866 `success` on `7e54587`; merge `4ffc0dc`; SUMMARY/closeout docs landed after the merge on `gsd/v0.17-23-closeout` |

**Score:** 21/22 truths verified (1 uncertain — Human Verification 1; 0 present-behavior-unverified)

### Deferred / Out of Scope

The twelve spike criteria outside the containment slice (1 ARIA, 2 byte-identical screenshots, 4 WebSocket bytes, 5 axe under a nonce CSP, 6 sharding, 7 media emulation, 8 per-rendition viewport, 9 Mix-task use, 10 dev availability, 11 remote server, 12 Apple Silicon determinism, 13 probe injection) are `not-run` with reasons and remain open under Q9. They are Phase 24 design inputs, not Phase 23 gaps; media emulation, viewport sweeps and visual baselines are explicitly out of the v0.17 scope in REQUIREMENTS.md.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `.github/workflows/ci.yml` | Same jobs/gates at most 220 lines | ✓ VERIFIED | 219 lines on main; invariants equal to `07e8b77` |
| `bin/verify_ci_hosts` | Lane/partition dispatcher | ✓ VERIFIED | Mode 100755, `bash -n` and shellcheck clean; dispatch and failsafe proven |
| `bin/verify_hex_audit` | Hex pin, version check and audit | ✓ VERIFIED | Mode 100755; commands byte-identical to the removed YAML |
| `bin/plt_key` | Byte-identical PLT key to `GITHUB_OUTPUT` | ✓ VERIFIED | Mode 100755; key format matches; hosted `plt-Linux-X64-…` lines present |
| `bin/run_mutation_floors` | Nightly mutation-floor command | ✓ VERIFIED | Mode 100755; `MIX_ENV=test`, `deps.get --check-locked`, `deps.compile muex`, `elixir test/mutation_floor.exs` |
| `evidence/23-01-ci-headroom.md` | Per-move counts, dispatch smoke, unchanged gates, local runs | ✓ VERIFIED | Present; 247→219; `ran:`/`not-run:` lines; no `/Users/` |
| `evidence/23-02-hosted-receipt.md` | PR, head, run link, counts, timings, `ci_shape_test:` line | ✓ VERIFIED | Present; run 48599650727; counts re-read from the hosted log; line 19 carries `ci_shape_test: ran, success on all four core partitions` with the inference from `mix ci --partitions 4` (ci.yml:55, whole suite includes `test/contract/ci_shape_test.exs`) |
| `evidence/23-package-legitimacy.md` | Registry facts before install | ✓ VERIFIED | Three package sections, no email addresses, no home paths; owner reply not recorded (Human Verification 1) |
| `evidence/23-spike-criteria.md` | 15-row ledger with verdicts and reasons | ✓ VERIFIED | 15 rows; C1/3/C2 `pass`; 12 `not-run`; findings present |
| `evidence/23-spike-run.log` | Scrubbed run with `SPIKE\|` lines | ✓ VERIFIED | 3 `SPIKE\|` lines, tested commit, versions, stock CSP, Chromium revision 1248 |
| `evidence/23-spike-vanilla.patch`, `23-spike-runner-test.exs.txt` | Discarded spike code kept as evidence | ✓ VERIFIED | 78-line patch and 183-line test text; exact pin visible |
| `docs/adr/0011-browser-runner.md` | Dated amendment with runner, pin, guard, fallback, scope, results | ✓ VERIFIED | Exactly one `## Amendments (Phase 23 browser spike` heading; 21/21 required tokens present; no banned vocabulary |
| `.planning/intent/OPEN-QUESTIONS.md` | Q1/Q9 pointers, rows not struck | ✓ VERIFIED | Both rows present with pointer sentences |
| `23-VALIDATION.md` | Frontmatter flipped to validated | ⚠️ NOT FLIPPED (condition not met) | Still `status: draft`; the plan's own conditional withholds the flip because 23-03 Task 1 has no automated verify. Recorded gap, not a lowered gate; see Human Verification 2 |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `.github/workflows/ci.yml` | `bin/verify_ci_hosts` | core/floor steps run `bin/verify_ci_hosts core|floor` | ✓ WIRED | ci.yml:54, 84; script reads the job's `MIX_TEST_PARTITION` |
| `bin/verify_ci_hosts` | `bin/verify_vanilla_host` | core partition 2 | ✓ WIRED | Dry run prints `+ bin/verify_vanilla_host`; hosted core 2 log shows the pass line |
| `bin/verify_ci_hosts` | `bin/verify_operator_host` | core partition 3 and floor partition 3 | ✓ WIRED | Dry run prints it last in both lanes; hosted logs show two pass lines |
| `.github/workflows/ci.yml` | `bin/plt_key` | `id: plt-key` output consumed by cache steps | ✓ WIRED | ci.yml:100-106; hosted log shows `plt-Linux-X64-…` key |
| `evidence/23-02-hosted-receipt.md` | `.github/workflows/ci.yml` exact-head run | records run 48599650727 whose `core` and `floor` step logs show the moved checks | ✓ WIRED | Log re-read: vanilla 1, operator 2, no-host 5; `ci_shape_test:` inference recorded |
| `evidence/23-spike-criteria.md` | `evidence/23-spike-run.log` | every `pass` row cites a `SPIKE\|<row>\|pass` line | ✓ WIRED | C1, 3, C2 all have matching log lines |
| `hosts/vanilla/test/spike_runner_test.exs` (discarded) | `lib/fablebook/router.ex` canvas route | visits `/dev/fablebook/canvas/vanilla/...` | ✓ WIRED | Evidence test uses `@canvas_re ~r{^/dev/fablebook/canvas/vanilla/[^/]+/[^/]+$}` |
| `docs/adr/0011-browser-runner.md` | `evidence/23-spike-criteria.md` | results table and ledger link | ✓ WIRED | Amendment links the ledger and copies the three verdicts |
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
| Script syntax and lint | `bash -n` + `shellcheck` on all four scripts | clean | ✓ PASS |
| Pinned contract tests | `mix test` on the four files | 265 passed, 1 excluded | ✓ PASS |
| Hosted PR #166 step logs | `gh run view 48599650727 --log` | vanilla 1, operator 2, no-host 5, hex audit 3, PLT key 3 | ✓ PASS |
| Hosted exact heads | `gh run view` on 48599650727 and 50515181866 | `success`, heads `e4471d0` and `7e54587` | ✓ PASS |
| Container digest | `docker buildx imagetools inspect mcr.microsoft.com/playwright:v1.64.1-noble` | digest matches the ADR | ✓ PASS |
| CI gate invariants | diff `07e8b77` vs `origin/main` | job ids and `uses:`/`timeout-minutes:`/`needs:`/`runs-on:` counts equal | ✓ PASS |
| Ledger structure | grep/awk over the ledger | 15 rows, 3 pass, 12 not-run, no out-of-scope pass | ✓ PASS |

### Probe Execution

| Probe | Command | Result | Status |
|-------|---------|--------|--------|
| `23-spike-runner-test.exs.txt` (C1, 3, C2) | Not rerun — the spike was reverted by design and the test is preserved as evidence text | Committed log has three `SPIKE\|…\|pass` lines; the shipped tree has no runnable spike test | RECORDED, NOT RE-EXECUTED |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| FIDEL-01 | 23-01, 23-02 | Refactor-only PR frees ≥30 lines under the 250-line cap with every gate intact and no contract test edited in the same PR | ✓ SATISFIED | `ci.yml` 247→219 (31 lines of headroom); PR #166 touched no `test/contract` file; green exact-head run 48599650727 |
| FIDEL-02 | 23-03, 23-04 | Recorded decision answering Q1/Q9 naming the runner, exact pin, missing-baseline guard and fallback; media/viewport/baselines out | ✓ SATISFIED | ADR 0011 amendment on main with `== 0.19.0`, guard, `@playwright/test` fallback, out-of-scope list; Q1/Q9 pointers; ledger-backed |

No orphaned requirements: REQUIREMENTS.md maps only FIDEL-01 and FIDEL-02 to Phase 23, and both appear in plan frontmatter. REQUIREMENTS.md's checkbox and traceability row still show FIDEL-02 as Pending; that is bookkeeping to update after verification, not an implementation gap.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `bin/verify_ci_hosts` | 46-48 | `core:* | floor:*` catch-all treats any unexpected partition as "no host checks" | ⚠️ Warning (WR-01) | Current matrix `[1,2,3,4]` dispatches correctly; a future reduction to two legs would silently drop the core/floor host gates while the contract test still accepts that shape |
| `bin/verify_ci_hosts` | 18, 23 | Dry-run enabled by any non-empty value, no `CI` guard | ⚠️ Warning (WR-02) | Hosted CI does not set the variable today; an org/repo-level setting would no-op every host gate |
| `docs/adr/0011-browser-runner.md` | 31 | Dated digest inspection has no committed receipt | ⚠️ Warning (WR-03) | The digest value is correct — independently re-confirmed during this verification — but the date claim lacks a committed tool output; ADR 0010 prefers a receipt |
| `docs/adr/0011-browser-runner.md` | 9, 32 | Decision says "optional dev/test dependency, wrapped by `Fablebook.Test.Visual`"; amendment says host-only | ⚠️ Warning (WR-04) | The amendment's placement paragraph is the operative statement; Phase 24 should state where the wrapper lives and whether it gates on `Code.ensure_loaded?` |
| `docs/adr/0011-browser-runner.md` | 43 | "The other twelve rows are `not-run` and still open" includes criterion 4, which Q9 dropped | ℹ️ Info (IN-01) | Accuracy only; eleven criteria are open, criterion 4 is dropped |
| `docs/adr/0011-browser-runner.md` | 6, 11 | Context says `0.16.x`; Decision says the phase-1 spike runs both runners | ℹ️ Info (IN-02) | Stale text predates the amendment; a reader could think the fallback was validated |
| `docs/adr/0011-browser-runner.md` | 31 | "Every phoenix_test_playwright minor so far" overstates the recorded 0.17–0.19 evidence | ℹ️ Info (IN-03) | Wording only |
| `bin/verify_hex_audit` | 6-8 | Version check is tautological after `mix local.hex 2.6.0 --force` | ℹ️ Info (IN-04) | Moved verbatim from the old CI step; do not change in this refactor |
| `23-VALIDATION.md` | frontmatter | `status: draft`, `nyquist_compliant: false`, `wave_0_complete: false` | ⚠️ Warning (process) | The plan's flip condition is not literally met; recorded gap, not a lowered gate (Human Verification 2) |
| `ROADMAP.md` | Phase 23 | `Mode: mvp` with a non-user-story goal | ℹ️ Info (process) | Goal-backward verification performed under the orchestrator's direction; no user-flow table applies |

No `TBD`, `FIXME` or `XXX` debt markers were found in any file modified by this phase.

### Human Verification Required

### 1. Package-legitimacy approval

**Test:** Confirm the owner replied "approved" to the registry facts in `evidence/23-package-legitimacy.md` before the first `mix deps.get` in `hosts/vanilla`.
**Expected:** The owner confirms the blocking-human checkpoint was answered before any install. The exact pins (`phoenix_test_playwright == 0.19.0`, `playwright_ex 0.16.0`, npm `playwright@1.64.1`) and the absence of `bypass_csp` are already verified.
**Why human:** The repository records the facts and the pins but not the owner's reply or its timing; the approval happened in a prior session.

### 2. 23-VALIDATION.md flip decision

**Test:** Decide whether a `checkpoint:human-verify` gate satisfies 23-04 Task 3's "every task carried an automated verify" condition.
**Expected:** If yes, set `23-VALIDATION.md` to `status: validated`, `nyquist_compliant: true`, `wave_0_complete: true` and commit it on the closeout branch. The four Wave 0 scripts are on `origin/main`, both phase PR exact-head runs are green, and `ci.yml` is 219 lines. If no, record the gap as intentional.
**Why human:** The plan explicitly withholds the flip when the condition is not literally met and leaves the interpretation to the orchestrator/owner.

### Gaps Summary

No blocking gap prevents the phase goal. Both goal clauses are true in the codebase: `ci.yml` on `main` is 219 lines with every job, SHA pin, timeout, `needs` entry and required check intact (PR #166, green run 48599650727), and ADR 0011 carries a dated, spike-backed runner decision with the exact pin, the missing-baseline guard and the `@playwright/test` fallback (PR #167, green run 50515181866, merge `4ffc0dc`).

One must-have truth is uncertain rather than failed: the owner's approval of the package-legitimacy facts is not recorded in the repository. One plan artifact is conditionally withheld: `23-VALIDATION.md` stays `draft` because the plan's own flip condition is not literally met. The eight code-review findings are recorded open; none is a must-have gap for FIDEL-01 or FIDEL-02. Resolving the two human items would make the phase `passed`.

---

_Verified: 2026-12-19T17:40:27Z_
_Verifier: Claude (gsd-verifier)_
