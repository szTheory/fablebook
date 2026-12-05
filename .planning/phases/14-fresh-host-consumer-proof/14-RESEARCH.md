# Phase 14: Fresh-Host Consumer Proof - Research

**Researched:** 2026-12-05
**Domain:** Hand-wired Fablebook install in a `phx.new` host; bundle task from a path dependency; CI shape
**Confidence:** HIGH (every host claim below was reproduced in a scratch `phx.new 1.8.16` host this session)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- `hosts/vanilla` is the committed output of `phx.new 1.8.16 --no-ecto --no-mailer` (ADR 0020), own `mix.lock`, `{:fablebook, path: "../.."}`, build path under `_build/vanilla/`, README recording the generation command and the hand-wired diff. Core lane only; no floor lockfile.
- Hand wiring = the `fablebook` mount inside `dev_routes`, `compilers: Mix.compilers() ++ [:fablebook]` in dev/test, `storybook/` in dev/test `elixirc_paths`, one hand-written Book module exposing `__fablebook_book__/0` (no `use Fablebook.Book` macro exists).
- Book has `story_modules: :discover` and one Story with two Scenarios carrying title and description. Simple function components only (bundle renders without starting the app).
- `bin/smoke_consumer` overlays the same Book/Story files and wiring, runs dev compile `--warnings-as-errors`, `mix fablebook.bundle <book>/<story>/<scenario>`, asserts non-empty `bundle.json` naming the Scenario and labelled "no-browser", keeps the prod-build no-route check. Mounted-page rendering reported `not-run`. The same check runs against `hosts/vanilla`. Smoke stays in `nightly`; receipt via `workflow_dispatch`.
- `README.md` and `usage-rules.md` gain Install and Authoring; Book contract documented as pre-release; "reserves the name"/"unreleased" wording stays. A drift test (outside `test/contract/`) compares fenced README snippets to `hosts/vanilla` files.
- CI headroom: move repeated operator-host steps from `core` and `floor` into one `bin/` script; fix the stale mutation label; vanilla compile joins `core` only; no new job/workflow/`paths:`; `test/contract/ci_shape_test.exs` not edited; the `ci.yml` change ships as its own PR.

### Claude's Discretion
README placement and wording, Scenario titles/descriptions, script name, drift-test mechanics.

### Deferred Ideas (OUT OF SCOPE)
`use Fablebook.Book` macro/generator; floor lockfile for vanilla; browser rendering/CSP checks; `--hex` smoke in release path; Igniter and doctor.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| QA-04 | Fresh host proof | `hosts/vanilla` + smoke; sections 1, 3, 6 |
| LLM-01 | Bundle from a fresh host | Bundle task verified from a path dep host; section 3 |
| DOCS-01 | Install/Authoring docs + drift check | Sections 5, 7 |
| CI-01 | `ci.yml` headroom | Section 4 |
</phase_requirements>

## Summary

The plan is feasible, with **one blocking correction**: the generated `CoreComponents.button` cannot be rendered by Fablebook's attrs/slots renderer, so the decided sample Story (button) would fail with `:render_failed`. Use `CoreComponents.header` and `CoreComponents.icon` instead (both verified end to end, see section 1). Everything else in CONTEXT.md reproduced: `hosts/vanilla`-shaped host compiles warning-free in dev and test, `mix fablebook.bundle` works from a path-dependency host, prod build has no Fablebook route and no bundle task, hex.audit is clean.

The ci.yml refactor is cheap: one script absorbing the three repeated operator steps drops ci.yml from 246 to about 228 lines (with the vanilla step) and touches nothing the contract test pins. The main risk is core-job time (9 to 12 min observed, 15 min cap), not git fetch (cold fetch+compile of vanilla measured about 20 s locally).

**Primary recommendation:** Build `hosts/vanilla` around a `header` Story (two Scenarios) plus an `icon` Story; use host app name `vanilla` in both the committed host and the smoke host so the overlay files are byte-identical.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary | Rationale |
|------------|-------------|-----------|-----------|
| Book/Story authoring, mount wiring | Host app (dev/test only) | - | Hand-wired in adopter's `mix.exs`/router |
| Scenario render + bundle | Library (`mix fablebook.bundle`, render seam) | Host compiled modules | Task enumerates host's compiled modules |
| Drift protection | Root ExUnit test | `bin/smoke_consumer` | README vs `hosts/vanilla` files |
| CI orchestration | `ci.yml` + `bin/` scripts | - | Scripts keep ci.yml under 250 lines |

## Standard Stack

No new dependency (ADR 0018). Host uses what `phx.new 1.8.16` generates [VERIFIED: scratch run]. Toolchain used: Elixir 1.20.4 / OTP 29.1.2 via asdf env `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2`.

## Package Legitimacy Audit

No packages are added to Fablebook. `hosts/vanilla` carries the packages `phx.new` itself generates (hex deps plus git `heroicons` v2.2.0 and `daisyui` v5.5.20). `mix hex.audit` in the scratch host: "No retired or security advisory packages found". Disposition: approved as generator output; nothing to gate.

## 1. What `phx.new 1.8.16 --no-ecto --no-mailer --no-install` generates [VERIFIED: ran it in scratchpad]

Install path used: `MIX_HOME`/`HEX_HOME` in the scratchpad, `mix archive.install hex phx_new 1.8.16 --force` (the local `~/.mix` only had 1.8.13).

- **Nested git repo:** the generator runs `git init`; output contains `.git/` and an `AGENTS.md`. Remove `.git` before committing under `hosts/vanilla` (a nested repo would be committed as a gitlink). Decide whether to keep `AGENTS.md` (generator output; keeping it is "literal").
- **mix.exs (generated):** `app: :vanilla`, `elixir: "~> 1.17"`, `compilers: [:phoenix_live_view] ++ Mix.compilers()`, `listeners: [Phoenix.CodeReloader]`, `elixirc_paths(:test) -> ["lib", "test/support"]`, `elixirc_paths(_) -> ["lib"]`. Deps: `{:phoenix, "~> 1.8.16"}`, `{:phoenix_html, "~> 4.1"}`, `{:phoenix_live_reload, "~> 1.2", only: :dev}`, `{:phoenix_live_view, "~> 1.2.0"}`, `{:lazy_html, ">= 0.1.0", only: :test}`, `{:phoenix_live_dashboard, "~> 0.8.3"}`, esbuild, tailwind, `heroicons` (github tailwindlabs/heroicons, tag "v2.2.0", sparse "optimized", depth 1), `daisyui` (github saadeghi/daisyui, tag "v5.5.20", sparse "packages/bundle", depth 1), `telemetry_metrics`, `telemetry_poller`, `gettext ~> 1.0`, `jason`, `dns_cluster`, `bandit`. (Banned-package rules apply to Fablebook's own prod closure, not to host apps.)
- **Hand-wired edits that worked** (dev and test compile with `--warnings-as-errors`; prod compile; 5 generated tests pass):
  - add `{:fablebook, path: "../.."}` dep;
  - `compilers: compilers(Mix.env())` with `defp compilers(env) when env in [:dev, :test], do: [:phoenix_live_view] ++ Mix.compilers() ++ [:fablebook]` and `defp compilers(_), do: [:phoenix_live_view] ++ Mix.compilers()` (keep the generated `:phoenix_live_view` compiler; CONTEXT's `Mix.compilers() ++ [:fablebook]` shorthand omits it, so the README must show the real generated list);
  - `elixirc_paths(:test) -> ["lib", "storybook", "test/support"]`, `(:dev) -> ["lib", "storybook"]`, `(_) -> ["lib"]`.
- **Router dev block (generated):** `if Application.compile_env(:vanilla, :dev_routes) do import Phoenix.LiveDashboard.Router; scope "/dev" do pipe_through :browser; live_dashboard "/dashboard", metrics: VanillaWeb.Telemetry end end`. Add `import Fablebook.Router` and `fablebook "/fablebook", VanillaWeb.Storybook` inside it. `mix phx.routes` in dev then shows `GET  /dev/fablebook  Fablebook.BookLive :catalog`. The Book's `path:` must say `"/dev/fablebook"`.
- **`dev_routes`:** set `true` only in `config/dev.exs` (line 46 `config :vanilla, dev_routes: true`), absent in test, so no mounted route in test (consistent with CONTEXT's `not-run`).
- **`.formatter.exs` (generated):** `import_deps: [:phoenix]`, `plugins: [Phoenix.LiveView.HTMLFormatter]`, `inputs: ["*.{heex,ex,exs}", "{config,lib,test}/**/*.{heex,ex,exs}"]`. Observed: `mix format --check-formatted` wants `fablebook("/fablebook", ...)` with parens. Adding `:fablebook` to `import_deps` did **not** change that (cause not isolated); an explicit `locals_without_parens: [fablebook: 2]` made the check pass. Neither is required unless a format check is added; if the Book file is in `storybook/`, add `storybook` to `inputs` only if formatting is checked.
- **`.gitignore` (generated):** ignores `/_build/`, `/deps/`, `/cover/`, `/priv/static/assets/`, `vanilla-*.tar`, etc. Covers a 73 MB `deps/daisyui` and 8 MB heroicons checkout if deps stay in the host dir.
- **`CoreComponents.button` (generated):** `attr :rest, :global, include: ~w(href navigate patch method download name value disabled)`, `attr :class, :any`, `attr :variant, :string, values: ~w(primary)`, `slot :inner_block, required: true`; `def button(%{rest: rest} = assigns)` calls `assign_new(assigns, :class, ...)`.
- **BLOCKER:** `button` is unrenderable by the bundle task. Fablebook's `Render.Slots.build/1` passes a plain map, and `assign_new` raises `ArgumentError` ("assign/3 expects ... an assigns map from Phoenix.Component") which `render_data` rescues into `:render_failed`. Reproduced: `mix fablebook.bundle vanilla/button/primary` -> "bundle generation failed: Scenario component rendering failed". [VERIFIED: ran it]. This is a real adopter-facing limit (any component using `assign`/`assign_new`/`attr`-less `:rest` pattern matches); document it as a pitfall in the README, and record it as an Open Question for a later render-seam phase (do not fix in this phase: no lib changes needed, and a lib change would collide with ADR 0021 pairing).
- **Renderable generated components (verified):**
  - `header/1` (`slot :inner_block, required: true`, `slot :subtitle`, `slot :actions`): Scenario `%{slots: %{inner_block: "Listing posts"}}` and `%{slots: %{inner_block: "Listing posts", subtitle: [%{content: "Everything you wrote"}]}}`.
  - `icon/1` (`attr :name, :string, required: true`, `attr :class, :any, default: "size-4"`): `%{attrs: %{name: "hero-check"}}`.
  A plain string is valid for `inner_block`; list-of-maps with `:content` for named slots (`lib/fablebook/render/slots.ex:40-55`, `test/fablebook/render_test.exs:77`).
- **Tested Book/Story shape** (compiled clean; `book.ex` in `storybook/`): Book module returns `%{id: "vanilla", title:, description:, path: "/dev/fablebook", otp_app: :vanilla, namespace: __MODULE__, story_modules: :discover}`; Stories are `VanillaWeb.Book.Header` etc. (namespace children) with `use Fablebook.Story, subject: &VanillaWeb.CoreComponents.header/1, tier: :primitive` and `@scenario title: "...", desc: "..."` before each zero-arity function. `Fablebook.Story` and `@scenario` shapes match `test/support/fablebook/bundle_fixtures.ex`. Recommend naming the Book `VanillaWeb.Storybook` (module namespace `VanillaWeb.Storybook.Header`) so it matches the README and prod-guard text that already say `MyAppWeb.Storybook`.

## 2. Root checks and a new `hosts/vanilla` tree [VERIFIED: read]

- **`mix ci` aliases** (`mix.exs`): `format --check-formatted`, `deps.unlock --check-unused`, `compile --warnings-as-errors --force`, `credo --strict`, xref cycles, `docs --warnings-as-errors`, `test ... --include prod_guard --include release`. None reach `hosts/`.
- **Formatter inputs:** `"{mix,.formatter,.credo}.exs", "{config,lib,test,credo}/**/*.{ex,exs}"`, root-relative. Credo `included: ["lib/", "test/", "credo/", "mix.exs"]`. ExUnit default `test_paths` is `test`; contract test forbids overriding it. `hosts/vanilla/test/**` is therefore never collected by the root run. Safe.
- **`bin/verify_root_dependency_boundary`** diffs only root `mix.exs`, `mix.lock`, `mix.floor.lock` against `origin/main`. Unaffected.
- **Tarball:** `package files` is `lib mix.exs .formatter.exs README.md LICENSE CHANGELOG.md usage-rules.md`; `test/contract/tarball_test.exs` denies `hosts/` prefix and scans README/usage-rules for PII patterns `/Users/`, `/home/`, and email regexes. README snippets must use `~/` and no `x@y.tld`.
- **Other readers of `hosts/`:** `bin/verify_component_info_canary` (line 89 lockfile list, operator only), `bin/verify_operator_host_prod`, and three bundle tests reading `hosts/operator/test/fixtures/bundles/failed_shipment.md`. None scan the tree generically. [VERIFIED: grep]
- **Contract pairing (ADR 0021):** `test/planning/contract_rule_test.exs` pairs `test/contract/` (M or D) with `lib/` or `.github/` changes. Adding a **new** test file is allowed even beside lib changes, but the drift test is not under `test/contract/` anyway.
- **README constraints:** `test/contract/prod_guard_message_test.exs` requires a `### Fablebook cannot be mounted in a prod build` heading in README, and the existing `[Mounting](#mounting)` link/heading must keep working. Keep both. `usage-rules.md` is untested beyond tarball membership/PII.
- **Vanilla host isolation recommendations (mirror operator):** `build_path: Path.expand("../../_build/vanilla/build", __DIR__)` (resulting env dir is `.../build/dev`, whose basename `dev` satisfies the bundle task's env guard, `lib/mix/tasks/fablebook.bundle.ex:1-3`; verified with a custom build path named `.../_build/x/build`) and optionally `deps_path` under `_build/vanilla/deps` so the 73 MB daisyui checkout does not land in the working tree. Both are repo-only CI isolation; do not put them in the adopter README snippets (the drift test should cite only the adopter wiring lines).
- The generated `config/*.exs` carry random dev/test `secret_key_base` and signing salts. They are generator output, not secrets, but note it in `hosts/vanilla/README.md` so a reviewer or scanner does not misread it.

## 3. `mix fablebook.bundle` from a path-dependency host [VERIFIED: ran it]

- Needs: Fablebook compiled as a dep in the host's dev or test env, the `:fablebook` compiler configured, `storybook/` compiled. The task is defined only if `Mix.env() in [:dev, :test]` or the host build-path basename is `dev`/`test` (`lib/mix/tasks/fablebook.bundle.ex:1-3`); with the custom build path above it works. In `MIX_ENV=prod` it reports `The task "fablebook.bundle" could not be found` (a free extra prod assertion).
- Command: `MIX_ENV=dev mix fablebook.bundle vanilla/header/with_subtitle` (selector is `book/story/scenario`; Story id for `VanillaWeb.Storybook.Header` is `header`, Scenario id is the function name).
- Stdout on success is exactly `Bundle written`. Run time under 1 s after compile. Failure is a `Mix.Error` ("bundle generation failed: ...") with non-zero exit.
- Destination default: `_build/fablebook/bundles/<book>/<story>/<scenario>/` **under the current directory** (host dir when run there), writing `BUNDLE.md` and `bundle.json`. `--out` outside the approved root is refused ("Output destination is outside the approved bundle directory"), so assert on the default path.
- **Keys to assert in `bundle.json`** (compact canonical JSON, verified): `"schema":"fablebook.bundle/1"`, `"capture":"no-browser"`, `"ids":{"book":"vanilla","scenario":"with_subtitle","story":"header"}`, non-empty `"markup"` containing the expected visible text (e.g. `Listing posts`), `"checks":{"browser":"not-run",...}`, `"scenario_source":{"file":"storybook/...","line":N}`. There is **no top-level title key**; `situation.text` is the Scenario `desc`. The Scenario **title** appears in `BUNDLE.md` as `**With subtitle**` under `## Situation`, and `BUNDLE.md` contains the line `- Capture: no-browser`. "Names the Scenario" should therefore be asserted as `ids.scenario` in JSON plus the title in `BUNDLE.md`.
- Parse JSON with `elixir -e 'JSON.decode!(File.read!(path))'` (stdlib `JSON`, Elixir >= 1.18); no `jq` needed (smoke uses `jq` only in hex mode today).
- Constraint: components needing a running endpoint or using `assign_new` -> `:render_failed` (section 1 blocker).

## 4. `ci.yml` refactor [VERIFIED: read ci.yml, ci_shape_test.exs]

Current: 246 lines (cap 250 enforced via `newlines(...) <= 250`).

Duplicated between `core` and `floor`, same commands, job-level `FABLEBOOK_FLOOR` env makes the lane implicit:
- test step 1 (3 lines): `mix test test/{bundle,operator_host,controls_security,generic_bundle}_test.exs --warnings-as-errors` in `hosts/operator`;
- test step 2 (6 lines): `env MIX_ENV=test mix test test/{catalog_ui_test,catalog_reload_test,scenario_fixture_test}.exs --warnings-as-errors`;
- `Check the operator host production boundary` -> `bin/verify_operator_host_prod` (2 lines).
Per job 11 lines; only the step names differ ("against floor pins").

**Cleanest boundary:** one new script, e.g. `bin/verify_operator_host`, that does the two `mix test` invocations (`cd hosts/operator`) and then exec's `bin/verify_operator_host_prod`. Keep the dependency install steps in YAML (they differ per lane: core `deps.get --check-locked` + `hex.audit`; floor two `deps.get` calls with `env -u FABLEBOOK_FLOOR`). Each job then has a 2-line step (name + run).

Count: 11 lines -> 2 per job = 9 saved x 2 = **18 saved**; add 2 lines for the vanilla step in `core` -> **246 -> 230** (20 lines of headroom, from 4). A 1-line `- run:` form saves 2 more.

Also rename the nightly step `Run the Cast and URLState mutation floors` (line 187; it runs `elixir test/mutation_floor.exs` over `mix deps.compile muex`) to what it runs: it executes the mutation-floor script for every muex-covered module, so e.g. `Run the mutation floors`. Verify the module list in `test/mutation_floor.exs` before choosing the label.

**What `ci_shape_test.exs` actually asserts about the real file** (the mutation tests run against `test/fixtures/ci_shape/base.yml`, not the real ci.yml, so refactoring the real file cannot break them):
- real ci.yml and the setup action pass `workflow_violations`: no tab, anchors, `<<:`, lines <= 120 chars, no `paths:`/`paths-ignore:`, images/containers pinned by digest, `uses:` pinned by 40-hex SHA or `./.github/actions/setup`, no `phase-N`/`phase_N` text anywhere (so no script name or step label like "phase 14"), no Node words (`node npm npx pnpm yarn bun deno corepack setup-node`, word-boundary) outside jobs named `e2e`/`nightly`, `timeout-minutes` literal on every job, exactly one `ci-gate` with its exact script/env, no `continue-on-error`, `|| true`, `|| :`, `set +e`, `if: false`;
- `core` still has a step `run: mix ci`, and an `actions/checkout@` step with `fetch-depth: 0`; workflow `env` contains `EVENT_BEFORE`; `ci-health` job keeps its `mix test test/contract/ci_shape_test.exs` and `if: failure()` regression steps; `nightly` keeps its `if: failure()` regression step; `ci-gate` `needs` equals every job except `ci-health`; no `workflow_call`; `.github` inventory is exactly the 5 listed files (so no new workflow/action file).
- **Pitfall:** a `bin/` script path in a step is fine, but do not name a script with `node`, `npm` etc., and do not use `|| true`/`set +e` inside ci.yml (inside the script it is not scanned, but VERIFICATION honesty rules still apply: no swallowed failures).
- `bin/smoke_consumer --path .` step text is pinned only in the fixture mutations; keep the real nightly smoke line unchanged anyway.
- `test/fixtures/ci_shape/base.yml` stays untouched; it is independent of the real file.
- `hex-publish.yml` also calls `bin/smoke_consumer` (`--path unpacked` at line 79, `--hex "$V" --checksum "$SHA256"` at line 180). Do not change its flags or the script's exit contract. Because `--path` can point at an unpacked tarball that has **no** `hosts/`, the script must read the overlay files from its own repo (`$(dirname "$0")/../hosts/vanilla`), never from the `--path` source.

## 5. `bin/smoke_consumer` design notes

- Generate with the app name `vanilla` (not `smoke_host`) so Book/Story files are byte-identical to `hosts/vanilla/storybook/*` and the router line is `VanillaWeb.Storybook`; update the script's awk router pattern (`:smoke_host, :dev_routes` -> `:vanilla, :dev_routes`) and grep assertions.
- The mix.exs awk currently only inserts the dep line. It must also patch `compilers` and `elixirc_paths` (edit via small awk/sed or by overlaying the whole adopter-wiring in one scripted step). Assert each patch applied (the script already asserts counts).
- After overlay, in this order (cheap first): `mix deps.get`; `MIX_ENV=dev mix compile --warnings-as-errors`; `phx.routes` contains `/dev/fablebook`; `MIX_ENV=dev mix fablebook.bundle vanilla/header/with_subtitle`; assertions from section 3 (JSON via `elixir -e`); then the existing prod compile, prod routes lacks `fablebook`, and (new, free) `MIX_ENV=prod mix fablebook.bundle ...` reports task not found.
- Extract the post-generation checks into a function `check_host DIR` and call it for the generated host and for `hosts/vanilla` (needs `SECRET_KEY_BASE` and `PHX_HOST` for prod routes, already exported by the script; run `mix deps.get --check-locked` there). Run vanilla in place; its build path is repo-local and ignored.
- Output lines: print `not-run` for mounted-page rendering (e.g. `echo "mounted page render: not-run (no browser lane; dev_routes is off in test)"`) and keep the final `pass` line only after every assertion above. `igniter install: not-run` line stays.
- **Hex mode:** the released 0.1.0 has no `fablebook.bundle` task. In `--hex` mode guard bundle assertions with `mix help fablebook.bundle`; if absent print `bundle: not-run (task not in this release)` rather than failing or passing. `--path` always runs them.
- Toolchain: under asdf shims export `ASDF_ELIXIR_VERSION` and `ASDF_ERLANG_VERSION` (CONTEXT baseline note); the script `cd`s into a temp dir, which breaks `.tool-versions` resolution.

## 6. Core-job time [CITED: .planning/CI-PERFORMANCE.md lines 336-503]

- Observed hosted core: 9m15s to 12m18s (`mix ci` 8m to 11m); floor 9m34s to 14m01s (floor 13m52s on #131 per CONTEXT). Cap 15 min on both.
- Local cold cost of vanilla (deps wiped): `mix deps.get` about 14-20 s (includes the heroicons and daisyui sparse git depth-1 fetches, 8 MB + 73 MB), dev compile of host + path dep about 6 s wall (about 17 s CPU), test compile about 6 s. Hosted 2-vCPU runner estimate: roughly 1 to 1.5 minutes for deps.get + dev compile (+ test compile if included). I did not measure on a hosted runner.
- Recommendation: put one script step `bin/verify_vanilla_host` in `core` that runs `mix deps.get --check-locked`, `hex.audit`, `MIX_ENV=dev compile --warnings-as-errors`, and `MIX_ENV=test compile --warnings-as-errors`. The full bundle assertion already runs in `nightly` via smoke against `hosts/vanilla`. Measure the first hosted run; if core exceeds about 13m, drop the test-env compile before moving the step anywhere else. Git fetch of heroicons/daisyui is not the concern; core's `mix ci` is.
- Vanilla's deps are not in the root `deps`/`_build` cache; setting `deps_path`/`build_path` under root `_build/` would let the existing cache include them only if the key changes, so do not rely on cache for the first run.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead |
|---------|-------------|-------------|
| JSON parse in smoke | `jq`/grep parsing | stdlib `JSON.decode!` via `elixir -e` |
| Host generation | Hand-copied Phoenix tree | `mix phx.new 1.8.16` output, then delete `.git` |
| README drift | Visual review | ExUnit fenced-snippet comparison |

## Common Pitfalls

1. **Button Story fails (`:render_failed`).** Use `header`/`icon`; README says components must be plain function components (no `assign_new`).
2. **Nested `.git` from `phx.new`.** Remove before `git add hosts/vanilla`.
3. **Compilers list omits `:phoenix_live_view`.** Copying CONTEXT's shorthand breaks the LiveView compiler; show the generated list plus `:fablebook`.
4. **Smoke overlay reads from `--path` source.** `--path unpacked` (hex-publish) has no `hosts/`; read from the script's own checkout.
5. **`--hex` smoke vs released 0.1.0.** No bundle task; report `not-run`.
6. **Dependency warnings.** `phoenix_live_dashboard` prints a `Postgrex.Interval` warning at dep compile; `--warnings-as-errors` applies to the host project only, so it does not fail. Do not run `--all-warnings`.
7. **Selector path.** Default output dir is cwd-relative; `--out /tmp/...` is refused.
8. **README PII/heading contract.** Keep `### Fablebook cannot be mounted in a prod build` and the `Mounting` anchor; no `/Users/`, `/home/`, or email-like strings.
9. **ci.yml phase text.** No `phase 14`-style strings in step names or comments.
10. **`mix format` of `fablebook ...` (no parens)** needs `locals_without_parens`; `import_deps: [:fablebook]` did not suffice here.

## Code Examples (all compiled and ran in the scratch host)

Book and Story (`storybook/`):

```elixir
defmodule VanillaWeb.Storybook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "vanilla",
      title: "Vanilla host",
      description: "The generated Phoenix components, as Scenarios.",
      path: "/dev/fablebook",
      otp_app: :vanilla,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end

defmodule VanillaWeb.Storybook.Header do
  use Fablebook.Story,
    subject: &VanillaWeb.CoreComponents.header/1,
    tier: :primitive

  @scenario title: "Title only", desc: "A header with a title."
  def title_only, do: %{slots: %{inner_block: "Listing posts"}}

  @scenario title: "With subtitle", desc: "A header with a title and a subtitle."
  def with_subtitle,
    do: %{slots: %{inner_block: "Listing posts", subtitle: [%{content: "Everything you wrote"}]}}
end
```

Verified `bundle.json` head: `{"capture":"no-browser","checks":{"browser":"not-run",...},"ids":{"book":"vanilla","scenario":"with_subtitle","story":"header"},...,"markup":"<header class=\"pb-4\">...Listing posts...","schema":"fablebook.bundle/1",...}` (the scratch run used module name `VanillaWeb.Book`; renaming to `Storybook` changes only `ids`-independent text).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Hosted vanilla step costs about 1-1.5 min | 6 | Core job nearer 15 min cap; measure on first PR run |
| A2 | Renaming scratch `VanillaWeb.Book` to `VanillaWeb.Storybook` behaves identically | 1 | Low; selector uses `book.id`, namespace is relative to the Book module |
| A3 | Cause of `import_deps: [:fablebook]` not applying is unknown | 1 | Only matters if a format check is added |
| A4 | Exact mutation-floor module list for the new label (read `test/mutation_floor.exs` before naming) | 4 | Label stays stale |

## Open Questions (RESOLVED)

1. **RESOLVED (document the limit; recorded as OPEN-QUESTIONS Q41; no lib change this phase). `assign_new`-style components cannot be bundled** (generated `button`). What we know: reproduced; cause is a plain assigns map without `__changed__`. Unclear: whether the render seam should add change tracking. Recommendation: document the limit in README now; record an OPEN-QUESTIONS entry for a later render-seam phase; no lib change here.
2. **RESOLVED (14-CONTEXT: generator output stays literal, host README replaced by the generation command plus the hand-wired diff).** Keep or delete the generated `AGENTS.md`/`README.md` in `hosts/vanilla`: Recommendation: keep generator output literal, but replace the host `README.md` with the documented generation command plus the hand-wired diff (CONTEXT requires a README).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir/OTP | all | yes | 1.20.4 / OTP 29.1.2 (via asdf env vars) | - |
| `phx_new` 1.8.16 archive | generation | yes (installed into scratch `MIX_HOME`; installs from hex.pm) | 1.8.16 | - |
| git over network | heroicons, daisyui deps | yes | - | - |
| `jq` | smoke hex mode only | not needed for new asserts | - | stdlib `JSON` |

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | ExUnit (root) + bash scripts under `bin/` |
| Config file | `mix.exs`, `test/test_helper.exs` |
| Quick run command | `mix test test/fablebook/<drift_test>.exs --warnings-as-errors` |
| Full suite command | `mix ci` (and `bin/smoke_consumer --path .` locally with asdf env vars) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | Failure Direction | Exists? |
|--------|----------|-----------|-------------------|-------------------|---------|
| QA-04 | `hosts/vanilla` compiles warning-free dev+test; own lock locked; prod has no Fablebook route | script | `bin/verify_vanilla_host` (deps.get --check-locked, dev/test compile `--warnings-as-errors`, prod `phx.routes` has no `fablebook`) | fails if a warning, lock drift, or prod route appears | Wave 0 |
| QA-04 | Generated host + overlay renders and bundles | smoke | `bin/smoke_consumer --path .` | fails on compile warning, missing `/dev/fablebook`, bundle task error, any assertion in sec. 3, or prod route | exists, extend |
| LLM-01 | `bundle.json` non-empty, `capture == "no-browser"`, `ids.scenario`, markup text; `BUNDLE.md` has title and `Capture: no-browser` | smoke | same smoke, assertions via `elixir -e JSON.decode!` | fails if label missing or bundle empty | extend |
| LLM-01 | Un-runnable step is `not-run` | smoke output | grep script output for `not-run` lines and absence of `pass` when a step fails | `pass` printed only after all asserts | extend |
| DOCS-01 | README snippets equal `hosts/vanilla` files; keeps "unreleased"/"reserves the name" and prod-guard heading | ExUnit (outside `test/contract/`) | `mix test test/fablebook/install_docs_test.exs` (name is discretionary) | fails when a fenced `elixir` block no longer appears verbatim in the cited file, or either doc loses the install section | Wave 0 |
| DOCS-01 | Tarball/PII/prod-guard heading still pass | ExUnit | `mix test test/contract/tarball_test.exs test/contract/prod_guard_message_test.exs --include release --include prod_guard` | fails on PII or heading loss | exists |
| CI-01 | ci.yml <= 250 lines with more headroom, all jobs/gates present, contract test unedited and green | ExUnit + wc | `mix test test/contract/ci_shape_test.exs && test "$(wc -l < .github/workflows/ci.yml)" -le 235` | fails if a rule or the cap is violated | exists |
| CI-01 | Shared script runs identically on core and floor | CI | hosted `core` and `floor` jobs call `bin/verify_operator_host` | fails on either lane | Wave 0 |
| CI-01 | No dependency, workflow, or `paths:` added | diff + test | `bin/verify_root_dependency_boundary` and `git diff --stat origin/main -- .github mix.exs mix.lock` | fails on root dep change or a 4th workflow | exists |

### Sampling Rate
- **Per task commit:** `mix format --check-formatted && mix test <the touched test>`; `bash -n` on touched scripts.
- **Per wave merge:** `bin/verify_vanilla_host` locally, `mix test test/contract/ci_shape_test.exs`, `bin/smoke_consumer --path .`.
- **Phase gate:** hosted exact-head `ci` green on every PR; a `workflow_dispatch` run on the phase branch for the `nightly` smoke receipt.

### Wave 0 Gaps
- [ ] `hosts/vanilla/` tree with its own lockfile
- [ ] `bin/verify_vanilla_host` (name discretionary) and `bin/verify_operator_host`
- [ ] Drift test file outside `test/contract/`
- [ ] Extended assertions and `not-run` lines in `bin/smoke_consumer`

## Security Domain

| ASVS Category | Applies | Control |
|---------------|---------|---------|
| V5 Input validation | yes | Selector parsing is the library's; smoke passes literal strings only |
| V14 Config | yes | Vanilla mount stays inside `dev_routes`; prod build must have no route and no task |
| V2/V3/V4/V6 | no | No auth, sessions or crypto added |

Threat patterns: a mount reachable in prod (mitigated by the router macro raising under `MIX_ENV=prod` and the smoke prod assertions); committed generator salts mistaken for secrets (document in host README); PII/home paths in README snippets (tarball test).

## Project Constraints (from CLAUDE.md)
Vocabulary: Scenario, never "variant"; no PII or absolute home paths in git (write `~/`); no new dependency; no runtime eval; ci.yml <= 250 lines, exactly 3 workflows, no `paths:` filters; never edit a contract test in the same PR as `lib/` or `.github/` changes; honesty: unrun checks are `not-run`; report "no-browser" capture honestly; Book contract documented as pre-release; end with next command.

## Sources

Primary (verified this session): `bin/smoke_consumer`, `.github/workflows/ci.yml`, `test/contract/ci_shape_test.exs`, `test/contract/tarball_test.exs`, `test/contract/prod_guard_message_test.exs`, `test/planning/contract_rule_test.exs`, `mix.exs`, `.formatter.exs`, `.credo.exs`, `hosts/operator/mix.exs`, `bin/verify_operator_host_prod`, `bin/verify_root_dependency_boundary`, `lib/mix/tasks/fablebook.bundle.ex`, `lib/mix/tasks/compile.fablebook.ex`, `lib/fablebook/router.ex`, `lib/fablebook/render.ex`, `lib/fablebook/render/slots.ex`, `lib/fablebook/rules.ex`, `test/support/fablebook/bundle_fixtures.ex`, `.planning/CI-PERFORMANCE.md`; scratch `phx.new 1.8.16` host runs under the session scratchpad (generate, wire, deps.get, dev/test/prod compile, `mix test`, `hex.audit`, `phx.routes`, `fablebook.bundle`, `mix format`).

## Metadata
**Research date:** 2026-12-05 **Valid until:** about 30 days (phx_new patch releases may change generated text; re-run generation and diff before committing `hosts/vanilla`).
