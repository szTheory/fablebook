# Phase 23: CI headroom and browser runner - Research

**Researched:** 2026-12-10
**Domain:** GitHub Actions workflow refactor under contract-test pins; Elixir browser-runner spike (phoenix_test_playwright / Playwright) on a Phoenix host app
**Confidence:** HIGH for the CI refactor (read the pinning test and simulated the result); MEDIUM for the runner (versions and sources verified, spike itself not yet run)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- [CI refactor] "Where do moved steps go?" -> "The setup composite or `bin/` scripts, one refactor-only PR" — a revert restores the old steps
- [CI refactor] "How are contract tests handled?" -> "Any `ci_shape_test` pin change ships first in its own test-only PR with a failing control; the refactor PR touches no `test/contract/**` file" — ADR 0021 and roadmap criterion 2
- [Runner spike] "Where does the spike run?" -> "Locally, against a `hosts/vanilla` canvas URL; each criterion is recorded `pass`, `fail` or `not-run` with a reason" — a spike writes no shipped code
- [Runner spike] "Which criteria?" -> "ADR 0011 criteria relevant to containment (securitypolicyviolation listener, canvas navigation, hook mount); media emulation, viewport, screenshots and sharding recorded `not-run` out of scope" — scope fixed by REQUIREMENTS
- [Decision record] "ADR amendment or new ADR?" -> "Amend ADR 0011 with a dated section; add a new ADR only if the spike reverses the runner" — an amendment is a plain doc edit

### Claude's Discretion
- Exact pin for `phoenix_test_playwright` and Playwright, set by what the spike resolves; STACK.md lists 0.19.0 and Playwright 1.64.1 as the candidates.
- Choice of what to move out of `ci.yml`, subject to the 220-line target and every gate staying.
- The adding of the `phoenix_test_playwright` dev/test dependency is deferred to Phase 24 unless the spike needs it locally; ADR 0018 and the dependency budget test govern it.

### Deferred Ideas (OUT OF SCOPE)
None - discussion stayed within phase scope. (Phase boundary: media emulation, viewport sweeps and visual baselines are out of scope. Local `act` cannot run the pinned amd64 container on this machine; hosted CI is the receipt.)
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| FIDEL-01 | Refactor-only PR moves existing `ci.yml` steps to the setup composite or `bin/` so >=30 lines of headroom exist; nothing removed; no contract test edited in the same PR | Section "CI Headroom": a no-pin-change set of five moves simulated to 219 lines (31 headroom); the composite is unusable (60/60 line cap) |
| FIDEL-02 | Recorded decision (ADR 0011 amendment) names runner, exact pin, missing-baseline guard, fallback; media/viewport/baselines out | Sections "Runner Spike", "Decision Record": versions, install path, verified missing-baseline behavior, criteria map |
</phase_requirements>

## Summary

**CI headroom.** `ci.yml` is 247 lines; the target is <=220. The setup composite `.github/actions/setup/action.yml` is already exactly 60 lines, and `ci_shape_test` caps it at 60, so nothing can move into the composite without first changing that pin in a test-only PR. `bin/` scripts have no such cap. Five moves into new `bin/` scripts need **no** `ci_shape_test` or other contract-test change, and I simulated them on a scratch copy: 247 -> 219 lines (31 headroom). The tempting sixth candidate, the `release-please--` guard in the `nightly` job, is pinned by `test/contract/ci_health_test.exs` (it parses the inline `run: |` body out of `ci.yml`), so moving it needs a test-only PR first. The `ci-gate` script and the `lint` commands are pinned exactly by `ci_shape_test`; leave them.

**Runner.** Fresh registry facts differ from STACK.md in the CLAUDE.md: Playwright is now 1.65.2, `playwright_ex` jumped to a 1.x line on 2026-12-09, and `phoenix_test_playwright` has a `0.20.0-rc.3` that needs the 1.x line. The only stable, internally consistent pair today is `phoenix_test_playwright 0.19.0` + `playwright_ex 0.16.0` + npm `playwright >= 1.64`. This machine can run the spike without downloads: Node v26.10.0 and npm work, Chromium revisions for both Playwright 1.64.1 (rev 1248) and 1.65.2 (rev 1255) are already in `~/Library/Caches/ms-playwright`, and I installed `playwright@1.64.1` in a scratch dir and `install --dry-run` resolved to the cached `chromium-1248`. `pnpm` (the README's tool) is an asdf shim with no version set; `npm` suffices because the runner only needs `assets_dir/node_modules/playwright/cli.js`.

**Primary recommendation:** Ship the CI refactor as one `bin/`-only PR (five moves, no pin change, 219 lines). Run the spike as uncommitted local edits to `hosts/vanilla` (dep in `only: :test`, `server: true`, npm-installed Playwright 1.64.1) against `/dev/fablebook/canvas/vanilla/<story>/<scenario>`, record pass/fail/not-run, then amend ADR 0011 pinning `phoenix_test_playwright == 0.19.0`, `playwright_ex 0.16.x` (via lock), Playwright `1.64.1` (or 1.65.2 if the spike prefers it), and discard the local code.

## Project Constraints (from CLAUDE.md)

- Vocabulary: Scenario, never "variant"/"variation"; canvas is never a "sandbox"; CI apps are "host apps". [CITED: CLAUDE.md]
- Never lower a quality gate; never edit a contract test in the same PR as the implementation it guards (ADR 0021). [CITED: CLAUDE.md]
- No PII, no absolute home paths in git: write `~/`. [CITED: CLAUDE.md]
- Copy-paste beats a new dependency; a new dependency needs an ADR; adopters never need Node (ADR 0018). [CITED: CLAUDE.md]
- Exactly 3 workflows, `ci.yml` <=250 lines, SHA-pinned actions, `timeout-minutes` on every job, no `paths:` filters, no phase-numbered workflows. [CITED: CLAUDE.md, ADR 0017]
- Report only verified results; a check that did not run is `not-run`. [CITED: CLAUDE.md, ADR 0010]
- Before hosted CI, run cheap local checks (format, compile, credo --strict, xref via `bin/pre_push`); hosted run is the receipt; a note commit after CI starts makes earlier checks stale. [CITED: CLAUDE.md]
- Name task-owned Docker resources `fablebook-<task>-<purpose>`; never broad-prune. [CITED: CLAUDE.md]
- End every GSD flow with the next command and its purpose. [CITED: CLAUDE.md]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Workflow step logic (host checks, hex audit, PLT key) | CI scripts (`bin/`) | `ci.yml` (orchestration only) | `bin/` has no line cap and no contract pin; the workflow keeps `uses:`, `if:`, `env:`, `needs`, timeouts |
| Action pins, cache steps, `timeout-minutes`, matrix | `ci.yml` | — | Pinned by `ci_shape_test`; a `uses:` cannot live in a script |
| Browser driving (spike) | Test runner on the dev machine (ExUnit + Playwright) | Host app (`hosts/vanilla`) serving the canvas | The canvas is served by the host's own endpoint and pipeline (ADR 0003) |
| Missing-baseline guard | Test wrapper (future `Fablebook.Test.Visual`) | `git status` check in CI | The runner writes a missing baseline and passes; only a pre-check or CI check can fail it |
| Decision record | `docs/adr/0011-*.md` | ADR README row, OPEN-QUESTIONS Q1/Q9 | Plain doc edit; ADRs rank above REQUIREMENTS |

## Standard Stack

### Core (spike and, if accepted, Phase 24)
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| phoenix_test_playwright | 0.19.0 (2026-10-17) | ExUnit browser driver, locked by ADR 0011 | Latest stable. Requires `playwright_ex ~> 0.15`, `phoenix_test >= 0.12.0 and < 1.0.0`, `nimble_options ~> 1.1` [VERIFIED: hex.pm API releases/0.19.0] |
| playwright_ex | 0.16.0 (2026-11-04), resolved transitively | Playwright protocol client | `~> 0.15` allows 0.16.0 and not 1.65.0; 0.16.0 is the newest release the 0.19.0 range can select [VERIFIED: hex.pm API, tarball CHANGELOG] |
| phoenix_test | 0.14.0 (2026-10-30) | PhoenixTest API ptp builds on | Requires `jason ~> 1.4`, `lazy_html ~> 0.1.7`, `phoenix_html ~> 4.1` — all already in `hosts/vanilla` deps [VERIFIED: hex.pm API; `ls hosts/vanilla/deps`] |
| playwright (npm) | 1.64.1 (candidate) or 1.65.2 (current) | The driver `cli.js` | 0.19.0 CHANGELOG: "Require PlaywrightEx 0.15 and Playwright 1.64 or newer" [VERIFIED: ptp 0.19.0 tarball CHANGELOG.md] |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| ptp 0.19.0 + playwright_ex 0.16 | ptp `0.20.0-rc.3` + `playwright_ex ~> 1.65.0-rc.3` | rc and a day-old 1.x client (clean port, Apache-2.0, bundles its own Node driver per its README). Do not pin a pre-release; note as the upgrade path. [VERIFIED: hex.pm API; playwright_ex 1.65.0 CHANGELOG] |
| ptp | generated `@playwright/test` spec | The ADR 0011 fallback; Node already allowed in an `e2e` job by `ci_shape_test` (`@node_jobs ~w(e2e nightly)`) |
| npm/pnpm install | `ws_endpoint` remote server (Docker `run-server`) | No Node on the Elixir machine; needs optional `websockex`; recorded `not-run` for this phase |

**Installation for the local spike only (uncommitted):**
```bash
# in hosts/vanilla/assets (node_modules is already gitignored: hosts/vanilla/.gitignore line 36 "/assets/node_modules/")
npm install --no-audit --no-fund playwright@1.64.1
node node_modules/playwright/cli.js install --dry-run chromium   # shows the cached chromium-1248
```

**Version verification (this session):** `npm view playwright version` -> 1.65.2; `mix hex.info phoenix_test_playwright` -> 0.20.0-rc.3 newest, 0.19.0 newest stable; hex API playwright_ex stable releases: 1.65.0 (2026-12-09), 0.16.0 (2026-11-04), 0.15.0 (2026-10-17).

## Package Legitimacy Audit

> `gsd_run query package-legitimacy check` was not run: the `gsd-tools` shim lookup was not attempted in this session. Per the provenance rule all three Hex packages below are therefore not tagged `[VERIFIED: npm registry]`; the planner must keep a `checkpoint:human-verify` before the first install.

| Package | Registry | Age | Downloads | Source Repo | Verdict | Disposition |
|---------|----------|-----|-----------|-------------|---------|-------------|
| phoenix_test_playwright | Hex | ~9 months of releases (0.15.0 on 2026-06-19) | 14,636 last 7 days, 443,396 all time (hex.info) | github.com/ftes/phoenix_test_playwright (README link) | not run | Already named in ADR 0018 `@optional_allowed` (owner-approved name); pin and confirm at install |
| playwright_ex | Hex | releases since 2026-09 | not checked | github.com/ftes/playwright_ex (README) | not run | Transitive of ptp; owner-vetted via ADR 0011 |
| playwright | npm | Microsoft, long-lived | not checked | github.com/microsoft/playwright | not run | Named in ADR 0011; STACK.md lists it |

**Packages removed due to SLOP:** none. **Flagged SUS:** none (check not run).

## Architecture Patterns

### Data flow of the spike (local)
```
mix test (hosts/vanilla, MIX_ENV=test, server: true, port 4002)
  -> PhoenixTest.Playwright.Supervisor (started in test_helper.exs)
  -> node hosts/vanilla/assets/node_modules/playwright/cli.js run-driver   (playwright_ex port transport)
  -> Chromium rev 1248 from ~/Library/Caches/ms-playwright
  -> GET http://127.0.0.1:4002/dev/fablebook                (workbench; iframe#book-canvas src is the canvas path)
  -> GET /dev/fablebook/canvas/vanilla/<story_id>/<scenario_id>   (canvas LiveView through the host pipeline)
  -> add_init_script(securitypolicyviolation listener) BEFORE navigation; evaluate() reads results
```

### Recommended structure (CI refactor)
```
bin/
├── verify_ci_hosts     # NEW: `core`|`floor`; switches on $MIX_TEST_PARTITION (brand sources + operator host, vanilla host)
├── verify_hex_audit    # NEW: mix local.hex 2.6.0 --force; hex >= 2.5.1 check; mix hex.audit
├── plt_key             # NEW: writes key=... to $GITHUB_OUTPUT
└── run_mutation_floors # NEW: MIX_ENV=test; deps.get --check-locked && deps.compile muex && elixir test/mutation_floor.exs
```

### Anti-Patterns to Avoid
- **Growing `action.yml`:** it is exactly 60 lines and `ci_shape_test` asserts `newlines(files["action.yml"]) <= 60` (`{:action_lines, ...}`). Moving a step into the composite fails the shape test.
- **Using the word `node`, `npm`, `npx`, `pnpm`, `bun`, `deno`, `yarn`, `corepack`, `setup-node` anywhere in `ci.yml` outside `e2e`/`nightly`, or in `action.yml`:** `node_violations` regex scans job bodies and fails. Script and step names must avoid those words. (Phase 24 will add the `e2e` job.)
- **Editing `test/contract/**` in the refactor PR:** ADR 0021's diff guard forbids `M`/`D` of a guard path alongside `.github/**` changes (adding `A` files is allowed).
- **Moving the `actions/cache` brand-source step into a script:** it is a pinned `uses:`; keep it in YAML.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Browser protocol client | A CDP/WebSocket client | `playwright_ex` via `phoenix_test_playwright` | ADR 0011 "Rejected for now: an Elixir CDP client" |
| Missing-baseline detection | Patch the dep | A `File.exists?` pre-check in the Fablebook wrapper + `git status --porcelain test/__screenshots__` check | ptp 0.19.0 writes and passes on a missing baseline (see Pitfall 2) |
| Hex client version comparison | New logic | Keep the existing `sort -V` check verbatim in `bin/verify_hex_audit` | Pure move, zero behavior change |

## CI Headroom (FIDEL-01)

### What the shape test pins about `ci.yml` and the composite
All of these are read from `test/contract/ci_shape_test.exs` this session. [VERIFIED: file read]
| Pin | Where | Consequence for moves |
|-----|-------|-----------------------|
| `newlines(ci.yml) <= 250`; `newlines(action.yml) <= 60` | `workflow_violations/1` | Composite is full (60 lines). `ci.yml` has no other size pin. |
| `core` has a step matching `run: mix ci` / `mix ci --partitions N` (N 2..99), job-level matrix `partition: [1, ..., N]`, `MIX_TEST_PARTITION: ${{ matrix.partition }}` env, no job `if`, no step `if` on the test step, name starts with job id, checkout `fetch-depth: 0` | `core_ci_step?`, `matrix_problems`, `full_checkout?` | Keep the core test step, matrix, env, name and checkout block as is. Other steps (including their `if:`) are free. |
| `floor` test step regex `mix test --warnings-as-errors --include prod_guard [--partitions N]`, same matrix pins | `@floor_step` | Keep that step and matrix. |
| `ci-gate`: `if: always()`, `needs` equals every job except `ci-health`, exact `env` keys and the 3-line jq script (comments/blank lines tolerated, key order tolerated) | `gate_body_violations`, `@ci_gate_script`, `@ci_gate_env` | Do **not** move the gate script without a test-only PR. |
| `lint` job: no `if`, no `needs`, `mix format --check-formatted`, `mix compile ... --warnings-as-errors`, `mix credo ... --strict`, `mix xref graph ... --format cycles ... --fail-above 0` as literal commands in the job | `lint_violations` | Do not wrap in a script. |
| `ci-health` has `run: mix test test/contract/ci_shape_test.exs` and an `if: failure()` step with `run: bin/ci_health --file-regression `; `nightly` has the same failure step | `regression_step?` | Keep. |
| Every `uses:` pinned to 40-hex SHA (or `docker://...@sha256:` 64-hex, or `./.github/actions/setup`); every non-`uses` job has literal numeric `timeout-minutes` | `uses_violations`, `timeout_violations` | Moves must not drop any `uses:`/timeouts. |
| Lines <=120 chars, no tabs/anchors/merge keys, no `paths:` filters, no `continue-on-error`, `\|\| true`, `\|\| :`, `set +e`, `if: false` in `ci.yml` | `line_violations`, `bypass?` | Applies to `ci.yml` text only; scripts in `bin/` are not scanned. |
| Exactly these `.github` files: `workflows/{ci,release-please,hex-publish}.yml`, `actions/setup/action.yml`, `zizmor.yml` | `@github_files` | New helper scripts must live outside `.github/` (use `bin/`). |
| Word `phase` followed by digits, or `verify.phase`, anywhere in workflow text | `text_violations` | Do not name scripts/steps with "phase N". |

Other tests reading `ci.yml`: `test/contract/ci_health_test.exs` `release_guard_body/0` (lines 422-441) extracts the `if: startsWith(github.head_ref, 'release-please--')` step's inline `run: |` body from `ci.yml` and executes it as the legacy guard script; it requires exactly one such step with a `run: |` header and a non-empty body. `test/contract/hex_publish_test.exs` references `bin/ci_health` and `mix local.hex 2.6.0 --force` in **other** workflows only. [VERIFIED: file reads; grep]

### Candidate moves (line counts verified by simulation)
Simulated bottom-up on a scratch copy of `ci.yml` (original 247 lines); result 219. Re-run `wc -l` after the real edit.

| # | Move | Before -> after (lines) | Saved | Pin touched? |
|---|------|-------------------------|-------|--------------|
| 1 | `core` partition-2/3 host checks (lines 54-65: brand sources + operator host on partition 3, vanilla host on partition 2) -> `- name: Check the brand sources and the host apps` + `run: bin/verify_ci_hosts core`. The script reads `MIX_TEST_PARTITION` (already exported at job `env`), runs the partition-3 block verbatim for 3 and `bin/verify_vanilla_host` for 2, does nothing otherwise. The `actions/cache` step (lines 49-53, `if: matrix.partition == 3`) stays in YAML. | 12 -> 2 | 10 | No |
| 2 | `floor` partition-3 operator-host block (lines 95-102) -> `run: bin/verify_ci_hosts floor` (keeps the `env -u FABLEBOOK_FLOOR` lines verbatim) | 8 -> 2 | 6 | No |
| 3 | `security` job hex version check + audit (lines 147-151: `mix local.hex 2.6.0 --force`, the `sort -V` check, `mix hex.audit`) -> `- run: bin/verify_hex_audit` | 5 -> 1 | 4 | No |
| 4 | `dialyzer` `plt-key` step body (lines 118-121) -> `- id: plt-key` + `run: bin/plt_key` (script appends `key=plt-$RUNNER_OS-$RUNNER_ARCH-<tools hash>-<lock hash>` to `$GITHUB_OUTPUT`, byte-identical key) | 4 -> 2 | 2 | No |
| 5 | `nightly` mutation-floor step (lines 190-194; `env: MIX_ENV: test` moves into the script) -> name + `if` + `run: bin/run_mutation_floors` | 5 -> 3 | 2 | No |
| 6 | `ci-health` job: drop the redundant `with: mix-env: test` (lines 238-239; the composite default is `test`) | 2 -> 0 | 2 | No (job `env: MIX_ENV: test` stays) |
| 7 | `core` and `floor` "Check root dependency policy and changes" step: drop the `name:` line (2 -> 1 each, run unchanged) | 4 -> 2 | 2 | No |
| | **Total** | 247 -> **219** | **28** | headroom 31 |

Margin is thin (1 line under 220). If any script wrapper needs an extra YAML line, add these **pin-touching** options, each requiring a test-only PR first with a failing control:
- Move the `release-please--` guard (lines 172-182, 11 lines) into `bin/` (saves about 7): requires changing `release_guard_body/0` in `ci_health_test.exs` to read the script. [VERIFIED: ci_health_test.exs:422-441]
- Move the `ci-gate` script (about 5 lines): requires changing `@ci_gate_script`/`@ci_gate_env` and `gate_step?`, plus the `lint control (gate)` test that executes the pinned lines with `bash -c`.

Behavior-preservation checklist for each script (reviewer must diff against the removed YAML): same commands, same order, same `env -u`/`MIX_ENV` overrides, `set -euo pipefail`, executable bit (`git ls-files -s` mode 100755), `cd` to repo root via `$(dirname "$0")/..`. `bin/verify_vanilla_host` and `bin/verify_operator_host` already show the house style (`script_dir=...; repo_root=...`).

Caveat on move 1/2 (script no-ops on non-matching partitions): the step now appears (green, instant) on every leg instead of being skipped. Core partition 2 and 3 and floor partition 3 must still run the same checks; verify by reading the hosted run's step log, not just the green status.

**Dependency boundary on helper scripts:** `bin/verify_root_dependency_boundary` only diffs `mix.exs`, `mix.lock`, `mix.floor.lock`; new `bin/` scripts do not trigger it. [VERIFIED: file read lines 128-145]

## Runner Spike (FIDEL-02, Q1, Q9)

### How `hosts/vanilla` starts and what the canvas URL is
- Mix project `Vanilla.MixProject`; deps include `{:fablebook, path: "../.."}`, `lazy_html` (`only: :test`), `jason`, `bandit`; `build_path` is `../../_build/vanilla/build`. [VERIFIED: hosts/vanilla/mix.exs]
- Router: `fablebook "/fablebook", VanillaWeb.Storybook` inside `scope "/dev"` guarded by `if Application.compile_env(:vanilla, :dev_routes)`. `config/test.exs` sets `config :vanilla, dev_routes: true`, endpoint `http: [ip: {127, 0, 0, 1}, port: 4002]`, `server: false`. [VERIFIED: hosts/vanilla/lib/vanilla_web/router.ex; config/test.exs] (The README line "dev_routes is off in test" is stale.)
- Canvas path: `<path>/canvas/:book_id/:story_id/:scenario_id`, i.e. `/dev/fablebook/canvas/vanilla/<story.id>/<scenario.id>`; unknown paths show the unavailable panel. [VERIFIED: lib/fablebook/router.ex:23-25,110; hosts/vanilla/test/vanilla_web/canvas_route_test.exs:14,28] Story/scenario ids come from `Fablebook.Catalog.load(VanillaWeb.Storybook, "compile")`; the robust way for the spike is to `visit("/dev/fablebook")` and read `iframe#book-canvas`'s `src` (matches `^/dev/fablebook/canvas/vanilla/[^/]+/[^/]+$` per the route test), then visit that URL top-level. Scenarios available: `header` (Title only, With subtitle) and `icon`; `Header` bundles/renders without `assign` calls. [VERIFIED: hosts/vanilla/README.md; storybook/header.ex]
- The vanilla host's pipeline uses Phoenix's stock `put_secure_browser_headers`; I found no nonce CSP in `hosts/vanilla/lib`, `lib/` or `config` (grep for `nonce|content-security|csp` matched only `lib/fablebook/render.ex:16` metadata fields). So a real nonce-CSP violation is not available to observe from the host as-is; the spike can only prove the listener installs before navigation and reports a deliberately provoked violation (for example a `base-uri` violation if the stock header carries it). [ASSUMED] that Phoenix 1.8's default header includes `base-uri 'self'`; the spike should print the response headers first.

### Required local setup (uncommitted, discarded after)
1. `hosts/vanilla/mix.exs`: add `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}`; `mix deps.get` updates `hosts/vanilla/mix.lock`. (`verify_vanilla_host` runs `deps.get --check-locked`, so the lock change must not be committed.)
2. `config/test.exs`: `config :phoenix_test, otp_app: :vanilla` and `config :vanilla, VanillaWeb.Endpoint, server: true`. [CITED: ptp 0.19.0 README "Getting started" step 3]
3. `test/test_helper.exs`: `{:ok, _} = PhoenixTest.Playwright.Supervisor.start_link()` and `Application.put_env(:phoenix_test, :base_url, VanillaWeb.Endpoint.url())`. [CITED: README step 4]
4. `assets/`: `npm install playwright@1.64.1` (default `assets_dir` is `./assets` and the runner uses `./assets/node_modules/playwright/cli.js`). [VERIFIED: ptp lib/phoenix_test/playwright/config.ex:59-67, 234]
5. Run the throwaway test with `cd hosts/vanilla && MIX_ENV=test mix test <spike_test>`. Record command, output and `git rev-parse HEAD` under the phase `evidence/` dir; then `git checkout -- hosts/vanilla` and remove untracked spike files.

### Machine facts (this session)
| Fact | Value |
|------|-------|
| Platform | Darwin arm64 (Apple Silicon) [VERIFIED: `uname -m`] |
| Node / npm | Node v26.10.0 (asdf shim), npm works [VERIFIED] |
| pnpm | asdf shim, "No version is set for command pnpm" in this repo and in scratch [VERIFIED]; not needed |
| Global `playwright` CLI | none (`which` not found) [VERIFIED] |
| Browser caches | `~/Library/Caches/ms-playwright`: chromium-1248 and 1255 (+ headless_shell, ffmpeg-1013, webkit) present [VERIFIED: ls] |
| Playwright -> Chromium rev | 1.64.1 -> chromium 1248 (156.0.8078.4); 1.65.2 -> 1255 (159.0.8154.6) [VERIFIED: `browsers.json` from `npm pack playwright-core@...`] |
| npm install of `playwright@1.64.1` in scratch | succeeded; `install --dry-run chromium` points at cached `chromium-1248`, `chromium_headless_shell-1248`, `ffmpeg-1013` [VERIFIED] |
| Docker | Docker 29.5.2, `act` and `gh` present; local images `mcr.microsoft.com/playwright:v1.59.1/1.60.0/1.65.1-noble` (arm64) [VERIFIED] |
| Pinned image candidates | `mcr.microsoft.com/playwright:v1.64.1-noble` index digest `sha256:2f05f8a734509a7b3f26a912639488ee08f58a7b292d14d62271bcff9038768f`; `v1.65.2-noble` `sha256:d25b33f3d4d72b7cdc149823ebe8ced8df5d9cd2ceb543cfc92e1bfac071d2e5`; both list linux/amd64 and linux/arm64 [VERIFIED: `docker buildx imagetools inspect`]. These are manifest-list digests; Phase 24 should re-confirm the digest it pins. |
| ARM64 constraint | Local native run uses arm64 Chromium; the hosted `e2e` container is amd64, so cross-platform byte equality is untestable here. Irrelevant for containment (no screenshots in scope); it is why visual baselines stay out. `act` cannot run the pinned amd64 container here (CONTEXT). |

### Spike criteria map (ADR 0011 six + Q9 additions) — recommended recording
| # | Criterion | Phase 23 disposition |
|---|-----------|----------------------|
| 3 | `securitypolicyviolation` listener | **Run.** `add_init_script` (page/context exist in PlaywrightEx 0.16: `channels/page.ex:470`, `channels/browser_context.ex:399`) installed before visiting the canvas URL, then `evaluate` the collected list. `bypass_csp` stays false (Q9-13). Result tied to the observability caveat above. |
| (containment) canvas navigation | **Run.** Visit `/dev/fablebook`, read `iframe#book-canvas` src, visit the canvas URL top-level, assert `#canvas-screen` text ("Listing posts" for Header Title only per canvas_route_test). Iframe-in-workbench traversal (frame access): I found no `iframe`/`frame_locator` helper in ptp 0.19.0's `playwright.ex` or PlaywrightEx 0.16 `lib` by grep; absence of a grep match is not proof, so treat child-frame access via `unwrap/2` as `not-run` unless the spike exercises it (FIDEL-04/05 territory, Phase 24). |
| (containment) hook mount | **Run.** `evaluate` in the canvas page, e.g. LiveSocket connected / the hook's DOM effect; exact observable to be chosen from `lib/fablebook/book_live.ex` (the `FablebookCanvas` hook lives there). |
| 10 | Optional dep available in dev | Record what was learned: the spike uses `only: :test`; dev availability `not-run`. |
| 1 ARIA snapshot | `not-run`: not needed for containment (PlaywrightEx has `Frame.aria_snapshot_json` per STACK.md; not re-verified) |
| 2 byte-identical screenshots, 12 Apple Silicon determinism | `not-run`: visual baselines out of scope |
| 5 axe under nonce CSP | `not-run`: axe is not part of FIDEL-03..06 |
| 6 sharding | `not-run`: out of scope |
| 4 WebSocket frame bytes | `dropped` by Q9 (PERF-03 measured server-side) — record "dropped, not run" |
| 7 media emulation, 8 per-rendition viewport | `not-run`: explicitly out of scope. Note for later: playwright_ex 1.65.0 lists `reduced_motion` among context options and a full client API; not evaluated. [CITED: playwright_ex 1.65.0 CHANGELOG/lib grep] |
| 9 Mix-task use with non-test endpoint | `not-run` |
| 11 remote server (`ws_endpoint`, `websockex`) | `not-run` (fallback documentation only) |

Reversal trigger (ADR 0011): any spike criterion blocked, or >about 50 lines of workaround, or 2+ upstream bugs for over 2 weeks. If an **in-scope** criterion (3, canvas navigation, hook mount) fails, the amendment records the reversal and a **new ADR** is warranted (CONTEXT). Out-of-scope `not-run` rows do not trigger reversal.

### Missing-baseline guard (verified behavior, design only this phase)
- `assert_screenshot/3` builds `snapshot_path = Path.join(snapshot_dir, name)`; `maybe_add_expected` adds `:expected` only `if File.exists?(snapshot_path)`; when `Page.expect_screenshot` returns `{:ok, actual_b64}` (no expected image) it calls `write_file!(snapshot_path, actual_b64)` and returns `conn`, i.e. **passes**. [VERIFIED: ptp 0.19.0 `lib/phoenix_test/playwright.ex:412-450,467-470`]
- Therefore the decision must name a guard that fails when the baseline file is absent: a wrapper pre-check (`File.exists?` before calling `assert_screenshot`, with an explicit accept flag) plus `git status --porcelain test/__screenshots__` empty after the run (both already in ADR 0011/STACK F1). Defaults to pass explicitly: `threshold: 0.1, max_diff_pixels: 0` (ptp's default `:threshold` is 0.2 per STACK F1; not re-read). Phase 23 records the guard; no guard code ships (visual baselines out of scope).

### Decision outcome candidates for the amendment
- **If criteria 3, navigation, hook mount pass:** amendment keeps ptp; pins `phoenix_test_playwright == 0.19.0` (exact), `playwright_ex` via lock at 0.16.0, npm Playwright 1.64.1 or 1.65.2 (whichever the spike ran), container `mcr.microsoft.com/playwright:v<same>-noble@sha256:<digest>`; adds the missing-baseline guard sentence; restates the generated `@playwright/test` fallback and trigger; flips status from "Accepted (provisional pending the phase-1 spike)" to "Accepted" with the spike date; notes 0.20.0-rc/1.x as a later upgrade requiring its own PR (every ptp minor has raised the Playwright floor per CHANGELOG 0.17-0.19).
- **If an in-scope criterion fails:** new ADR reversing to the generated `@playwright/test` spec; Node in `e2e` is already allowed by `ci_shape_test`.

## Decision Record (how and constraints)

- **Format:** ADR 0011 already uses `**Status:**`/Cites header and `## Reversal trigger`; other ADRs add `## Amendments (<topic>, <date>)` bullet sections citing INT ids (ADR 0003, 0017, 0018). Add `## Amendments (Phase 23 spike, 2026-12-DD)` with INT-20261210-01 and INT-20261210-02 cited; update the ADR README row for 0011 only if its one-line decision changes. The only enforced amendment-section shape test I found (`test/planning/canvas_claims_test.exs:57-72`) is specific to ADR 0003's needles; check `test/planning/intent_test.exs` (references `docs/adr`) for INT-id citation rules before finalizing. [VERIFIED: grep; intent_test.exs not read]
- **Close Q1 and Q9** in `.planning/intent/OPEN-QUESTIONS.md` only per its own process (Q1: "this row closes once the spike runs"); keep rows for deferred criteria 1, 2, 5-9, 11, 12.
- **Dependency constraints on adding the dep (Phase 24, not now):**
  - `test/contract/dependency_budget_test.exs`: root `mix.exs` must declare exactly the five required deps, `classify(deps)[:optional] == nil` (no optional-flag dep at root), and violations are empty; `phoenix_test_playwright` is in `@optional_allowed` but the first test asserts no optional deps are declared at all. A root dep `only: :test, runtime: false` classifies as `:tool` and passes. [VERIFIED: dependency_budget_test.exs:3-18,80-100]
  - `bin/verify_root_dependency_boundary` fails any `+`/`-` line in `mix.exs`, `mix.lock`, `mix.floor.lock` not in its hard-coded allowlist (`allowed_test_only_change`), so a root dep needs a new allowlist entry and self-test lines in that script (a `bin/` file, not `test/contract`), plus ADR 0018 text. [VERIFIED: file read]
  - **Cheaper route:** put the dep in `hosts/vanilla/mix.exs` (`only: :test`). The vanilla README states the host's own dependencies "are outside Fablebook's dependency budget; the budget governs only the library's own production closure (ADR 0018)". The root boundary script and budget test do not read `hosts/vanilla/mix.exs`. It still needs `hosts/vanilla/mix.lock` regenerated and `bin/verify_vanilla_host`'s `deps.get --check-locked` green, and ADR 0018 requires "a written justification in a new ADR" for any new dependency (the ADR 0011 amendment can serve if the owner accepts it; flag as open question). [CITED: hosts/vanilla/README.md; ADR 0018]
  - Banned list (jason, mdex, floki, YAML libs, telemetry_metrics) is about the prod closure; ptp brings `jason` via `phoenix_test` into a test-only lock, which ADR 0018 permits for dev/test.

## Common Pitfalls

### Pitfall 1: Moving a step the shape test or another test parses
**What goes wrong:** `ci_health_test.release_guard_body/0` reads the `release-please--` guard's inline body from `ci.yml`; moving it fails that test even though `ci_shape_test` stays green.
**How to avoid:** Keep it in YAML in this PR, or ship a test-only PR first. Always run `mix test test/contract/ci_shape_test.exs test/contract/ci_health_test.exs test/contract/hex_publish_test.exs` after the refactor.

### Pitfall 2: The runner passes on a missing baseline
**What goes wrong:** First run writes the screenshot and passes. **How to avoid:** the guard above; record it in the ADR now so Phase 24+ cannot skip it.

### Pitfall 3: Silent skip of host checks after the move
**What goes wrong:** The script keys off `MIX_TEST_PARTITION`; a typo makes every leg a green no-op. **How to avoid:** add a self-check mode (`bin/verify_ci_hosts --self-test` is optional) or confirm in the hosted step logs that partition 2 ran the vanilla host, 3 ran brand + operator (core) and 3 ran operator (floor). Do not edit `ci_shape_test` to cover it in the same PR.

### Pitfall 4: STACK.md versions are stale
Playwright 1.65.2 and playwright_ex 1.65.0 exist; CLAUDE.md's STACK section lists 1.64.1 and 0.15.0. The 0.19.0 range still resolves to playwright_ex 0.16.0. Re-state versions from the registry in the ADR.

### Pitfall 5: pnpm vs npm
The README says pnpm; under asdf here `pnpm` is unusable. The runner only needs `node_modules/playwright/cli.js`; use npm for the spike and say so. `mix test.websocket` (not used) shells `pnpm`/`corepack pnpm@11.19.0` (ptp `lib/mix/tasks/.../test.websocket.ex:38-71`).

### Pitfall 6: Committing spike edits
`hosts/vanilla/mix.lock` change would fail `verify_vanilla_host`, and `hosts/vanilla/test/test_helper.exs` edits are shipped code. Do the spike on uncommitted changes and revert.

## Code Examples

### `bin/verify_hex_audit` (verbatim move of ci.yml 147-151)
```bash
#!/usr/bin/env bash
set -euo pipefail
mix local.hex 2.6.0 --force
hex="$(mix hex.info | sed -n 's/^Hex: *//p')"
test "$(printf '%s\n' 2.5.1 "$hex" | sort -V | head -n 1)" = 2.5.1
mix hex.audit
```

### `bin/plt_key` (verbatim move of ci.yml 119-121)
```bash
#!/usr/bin/env bash
set -euo pipefail
tools="$(sha256sum .tool-versions | cut -c1-16)"
echo "key=plt-$RUNNER_OS-$RUNNER_ARCH-$tools-$(sha256sum mix.lock | cut -c1-16)" >> "$GITHUB_OUTPUT"
```

### `bin/verify_ci_hosts` (shape; commands copied from ci.yml 57-62 and 98-102)
```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
lane="${1:?usage: bin/verify_ci_hosts core|floor}"
case "$lane/${MIX_TEST_PARTITION:-}" in
  core/2) bin/verify_vanilla_host ;;
  core/3)
    bin/fetch_brand_sources --self-test
    bin/verify_logistify_source --self-test
    bin/fetch_brand_sources
    bin/verify_logistify_source --check-pinned
    (cd hosts/operator && env MIX_ENV=dev mix deps.get --check-locked && env MIX_ENV=dev mix hex.audit)
    bin/verify_operator_host ;;
  floor/3)
    bin/fetch_brand_sources
    bin/verify_logistify_source --check-pinned
    (cd hosts/operator && env -u FABLEBOOK_FLOOR MIX_ENV=dev mix deps.get --check-locked)
    (cd hosts/operator && env MIX_ENV=test mix deps.get --check-locked)
    bin/verify_operator_host ;;
esac
```

### Spike listener (design; API names from PlaywrightEx 0.16 source greps, argument shapes to be confirmed in the spike)
```elixir
# via PhoenixTest.Playwright.unwrap/2 -> PlaywrightEx.Page.add_init_script(page_id, source: "...")
# source: window.__csp = []; document.addEventListener("securitypolicyviolation", e => window.__csp.push(e.violatedDirective))
# after visit: evaluate(conn, "window.__csp", &assert(&1 == []))
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| ptp needs Playwright 1.62/1.63 | ptp 0.19.0 needs Playwright >= 1.64 | 2026-10-17 | Each ptp minor raised the floor (0.17.0: 1.63; 0.19.0: 1.64) [VERIFIED: CHANGELOG] |
| playwright_ex 0.x (MIT) | playwright_ex 1.65.0 (Apache-2.0), versions follow Playwright; ptp `0.20.0-rc.3` depends on `~> 1.65.0-rc.3` | 2026-12-09 / rc 2026-11-21 | Later upgrade path; not stable for pinning today [VERIFIED] |
| Playwright 1.64.1 in STACK.md | Playwright 1.65.2 current, 1.66 alpha/beta in flight | 2026-12 | Pin deliberately; 1.64.1 and 1.65.2 both satisfy ptp 0.19.0 |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Phoenix 1.8's stock `put_secure_browser_headers` includes a `base-uri` directive usable to provoke a `securitypolicyviolation` | Runner Spike | The listener criterion may be unobservable on the vanilla host; record `not-run` with reason rather than `pass` |
| A2 | Child-frame (iframe) traversal needs `unwrap/2` + PlaywrightEx frame calls since no helper matched in grep | Criteria map | Phase 24 effort estimate for FIDEL-04/05 |
| A3 | The three packages are legitimate (legitimacy seam not run) | Package Legitimacy Audit | Install gate; planner keeps a human-verify checkpoint |
| A4 | `ci_health_test.exs` is the only other test pinned to inline `ci.yml` step bodies | CI Headroom | A missed pin shows up in the hosted `core` run; run the three contract tests locally first |
| A5 | `intent_test.exs` imposes no format rules that an ADR 0011 amendment violates | Decision Record | Doc edit fails a planning test; run `mix test test/planning` after editing |

## Open Questions (RESOLVED)

1. **Is a new ADR needed to justify the `phoenix_test_playwright` dependency, or does the ADR 0011 amendment suffice?**
   - Known: ADR 0018 says every new dependency needs a written justification in a new ADR; ADR 0018 already names ptp as optional; CONTEXT says "amend ADR 0011, add a new ADR only if the spike reverses".
   - RESOLVED: the ADR 0011 amendment suffices. It cites ADR 0018's existing optional/dev-test listing of `phoenix_test_playwright` as the dependency justification and records the host-only placement. The dependency is added only in Phase 24, to `hosts/vanilla` (`only: :test, runtime: false`); the spike installs it uncommitted. A separate new ADR is written only if the spike reverses the runner (plan 23-04, Path B). Implemented in plan 23-04 task 1.
2. **Playwright pin: 1.64.1 or 1.65.2?** Both satisfy ptp 0.19.0 and both browsers are cached.
   - RESOLVED: 1.64.1 is pinned (the CONTEXT/STACK candidate, image digest verified). Implemented in plan 23-03 (human approves `playwright@1.64.1`; the ledger records the version the spike ran).
3. **Does the 31-line margin survive the real edit?** Simulation gives 219.
   - RESOLVED: plan 23-01 task 3 re-measures with `wc -l`/`awk 'END{print NR}'` after the real edit and STOPS AND REPORTS if `ci.yml` is above 220 lines; the fallback is a separate test-only PR merged first (ADR 0021). No contract test is edited in the refactor PR.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / OTP | spike, hosts/vanilla | Yes | 1.20.4 / OTP 29.1.2 (`.tool-versions`, `elixir --version`) | — |
| Node | Playwright driver | Yes | v26.10.0 (asdf) | `ws_endpoint` Docker server (not-run) |
| npm | install Playwright | Yes | bundled | — |
| pnpm | README path only | No (asdf: no version set) | — | npm (verified sufficient) |
| Chromium for Playwright | spike | Yes | rev 1248 (1.64.1) and 1255 (1.65.2) cached | `playwright install chromium` |
| Docker / act | local container runs | Yes | Docker 29.5.2 / act present | hosted CI receipt (amd64 pinned container not runnable locally) |
| gh | PR/CI receipts | Yes | present | — |
| Network (hex.pm, npm) | `mix deps.get`, `npm install` | Yes (queries succeeded) | — | — |

**Missing with no fallback:** none. **Missing with fallback:** pnpm -> npm.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit (root) and ExUnit in `hosts/vanilla`; `bash -n`/shellcheck-style checks for scripts |
| Config file | `mix.exs` (root); `hosts/vanilla/mix.exs` |
| Quick run command | `mix test test/contract/ci_shape_test.exs test/contract/ci_health_test.exs test/contract/hex_publish_test.exs test/contract/dependency_budget_test.exs` |
| Full suite command | `mix ci` (hosted CI is the receipt) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|--------------|
| FIDEL-01 | `ci.yml` <=220 lines, all pins intact | contract (existing) | `wc -l .github/workflows/ci.yml` (<=220) and `mix test test/contract/ci_shape_test.exs` | Yes |
| FIDEL-01 | No `test/contract/**` file modified in the refactor PR | contract (existing guard) | `mix test test/planning/contract_rule_test.exs` plus `git diff --name-status origin/main -- test/contract` empty | Yes |
| FIDEL-01 | Moved scripts behave identically | script smoke | `bash -n bin/<new>`; run `bin/plt_key` with `GITHUB_OUTPUT=$(mktemp) RUNNER_OS=Linux RUNNER_ARCH=X64` and diff against the old inline output; `MIX_TEST_PARTITION=1 bin/verify_ci_hosts core` exits 0 with no work | Wave 0 (scripts new) |
| FIDEL-01 | Other `ci.yml` readers still pass | contract (existing) | `mix test test/contract/ci_health_test.exs test/contract/hex_publish_test.exs` | Yes |
| FIDEL-01 | Steps still run on the right legs | hosted | exact-head CI run link; read partition 2/3 step logs | hosted only |
| FIDEL-02 | Spike results recorded per criterion | manual-recorded evidence | spike command and output in `.planning/phases/23-.../evidence/` with commit SHA | Wave 0 |
| FIDEL-02 | ADR amendment names runner, exact pin, guard, fallback; no banned vocabulary | planning | `mix test test/planning` and `grep -n "variant\|variation\|sandbox" docs/adr/0011-browser-runner.md` empty | Yes |
| FIDEL-02 | No dependency leak into root | contract (existing) | `bin/verify_root_dependency_boundary` and `mix test test/contract/dependency_budget_test.exs` | Yes |

### Sampling Rate
- **Per task commit:** `bin/pre_push` (format, compile, credo --strict, xref) plus the quick run command above.
- **Per wave merge:** `mix test test/contract test/planning`.
- **Phase gate:** green hosted `ci-gate` on the exact PR head (a later note commit makes earlier checks stale).

### Wave 0 Gaps
- [ ] New `bin/verify_ci_hosts`, `bin/verify_hex_audit`, `bin/plt_key`, `bin/run_mutation_floors` (executable, `set -euo pipefail`).
- [ ] Phase `evidence/` directory for spike logs and the line-count before/after.
- [ ] If any pin-touching move is chosen: a separate test-only PR with a failing control before the refactor PR.

## Security Domain

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|------------------|
| V2 Authentication | no | — |
| V3 Session Management | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | partial | Scripts must quote variables and use `set -euo pipefail`; no untrusted `${{ }}` interpolation into `run:` (zizmor/actionlint already in the `security` job). Pass partition via the existing job `env`, not `${{ matrix.* }}` in `run:` |
| V6 Cryptography | no | — |

### Known Threat Patterns
| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Gate weakening by moving a check into a script that exits 0 | Tampering | Keep `ci_shape_test` pins; reviewer diffs script against removed YAML; read step logs on the hosted run |
| Slopsquatted/unvetted package | Tampering | Exact pin (`==`), human-verify checkpoint, lock file reviewed |
| `bypass_csp: true` defeating the CSP fidelity receipt | Information disclosure | Leave `bypass_csp` false (Q9-13, STACK "What NOT to use") |
| Script injection via event data | Tampering | Do not interpolate `github.head_ref` into shell; use env (existing pattern in `ci.yml`) |

## Sources

### Primary (HIGH confidence, read this session)
- `.github/workflows/ci.yml`, `.github/actions/setup/action.yml`, `test/contract/ci_shape_test.exs`, `test/contract/ci_health_test.exs` (lines 418-441), `test/contract/dependency_budget_test.exs`, `bin/verify_root_dependency_boundary`, `bin/verify_vanilla_host`, `bin/verify_operator_host`, `bin/ci_health`
- `hosts/vanilla/mix.exs`, `README.md`, `config/test.exs`, `lib/vanilla_web/router.ex`, `test/vanilla_web/canvas_route_test.exs`, `storybook/header.ex`; `lib/fablebook/router.ex`
- `docs/adr/0003`, `0011`, `0017`, `0018`, `0021`; `.planning/intent/OPEN-QUESTIONS.md` Q1/Q9; REQUIREMENTS FIDEL-01/02
- hex.pm API (`releases/0.19.0`, `0.20.0-rc.3`, playwright_ex package, phoenix_test 0.14.0), `mix hex.info phoenix_test_playwright`
- phoenix_test_playwright 0.19.0 tarball (README, CHANGELOG, `lib/phoenix_test/playwright.ex`, `config.ex`); playwright_ex 0.16.0 and 1.65.0 tarballs (CHANGELOG, lib greps)
- `npm view playwright version`; `npm pack playwright-core@1.64.1|1.65.2` (`browsers.json`); `docker buildx imagetools inspect mcr.microsoft.com/playwright:v1.64.1-noble|v1.65.2-noble`; local `npm install playwright@1.64.1` + `install --dry-run chromium`

### Secondary / not run
- Package-legitimacy seam, `act`, hosted CI: not run. The spike itself, ARIA/axe/screenshot determinism: not run.

## Metadata

**Confidence breakdown:**
- Standard stack: MEDIUM — registry facts verified; the actual spike pass/fail unknown.
- CI headroom: HIGH — pins read line by line; arithmetic simulated; hosted step-log check still pending.
- Pitfalls: HIGH for the pin/line findings, MEDIUM for CSP observability.

**Research date:** 2026-12-10
**Valid until:** 2026-12-17 (Playwright 1.66 beta and playwright_ex 1.x/ptp 0.20 are moving; re-check versions before pinning)
