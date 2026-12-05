# Phase 14: Fresh-Host Consumer Proof - Pattern Map

**Mapped:** 2026-12-05
**Files analyzed:** 14 new or modified files (one of them, `hosts/vanilla/**`, is a generated tree counted as its hand-wired members)
**Analogs found:** 13 / 14 (the drift test has only partial analogs; mechanics validated in a scratch run, see its section)

All analog paths below were checked with `git ls-files` and are tracked source. No path under `hosts/*/_build`, `deps/` or `_build/` is named.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `hosts/vanilla/mix.exs` (generated + hand wiring) | config | batch (build config) | `hosts/operator/mix.exs` | exact for wiring lines 17, 40-44; role-match otherwise |
| `hosts/vanilla/lib/vanilla_web/router.ex` (generated + 2 lines) | route | request-response | `test/fixtures/prod_guard_host/lib/guard_host_web/router.ex` and the awk in `bin/smoke_consumer` lines 71-82 | role-match |
| `hosts/vanilla/storybook/book.ex` (`VanillaWeb.Storybook`) | model (Book declaration) | transform | `test/support/fablebook/bundle_fixtures.ex` `RootBook` lines 28-42; `hosts/operator/storybook/operator_book.ex` lines 1-25 | exact |
| `hosts/vanilla/storybook/header.ex`, `icon.ex` (Stories) | model (Story + Scenarios) | transform | `test/support/fablebook/bundle_fixtures.ex` lines 44-60; `hosts/operator/storybook/phase12_controls_demo.ex` lines 25-75 | exact |
| `hosts/vanilla/README.md` | docs | n/a | `hosts/operator/README.md` | role-match |
| `hosts/vanilla/mix.lock`, `config/*`, `.formatter.exs`, rest of generator tree | config | n/a | `phx.new 1.8.16` output itself (kept literal); `hosts/operator/mix.lock` for lock policy | n/a (generated) |
| `bin/verify_vanilla_host` (new) | utility (CI check script) | batch | `bin/verify_operator_host_prod` | exact |
| `bin/verify_operator_host` (new, folds repeated CI steps) | utility (CI check script) | batch | `.github/workflows/ci.yml` lines 44-54 and 86-96, plus `bin/verify_operator_host_prod` header | exact |
| `bin/smoke_consumer` (modify) | utility (consumer proof) | batch / request-response | itself (lines 54-109) | exact |
| `test/fablebook/install_docs_test.exs` (new) | test | transform (file compare) | `test/contract/prod_guard_message_test.exs` (reads README); `test/fablebook/canary_toolchain_test.exs` (non-contract, repo-file test shape) | partial |
| `README.md` (modify) | docs | n/a | itself lines 5-27 | exact |
| `usage-rules.md` (modify) | docs | n/a | itself lines 1-6 | exact |
| `.github/workflows/ci.yml` (modify) | config (CI) | batch | itself lines 41-55, 80-97, 187-192 | exact |
| `.planning/intent/OPEN-QUESTIONS.md` | planning doc | n/a | Q41 already recorded (line 61); no new entry needed | n/a |

## Delivery order implied by the rules

1. PR A: `hosts/vanilla/**`, `bin/verify_vanilla_host`, `bin/verify_operator_host`, `bin/smoke_consumer`, `README.md`, `usage-rules.md`, `test/fablebook/install_docs_test.exs`. No `.github/` change and no `test/contract/` change.
2. PR B (own PR, ADR 0021): `.github/workflows/ci.yml` only. It calls scripts and a host that PR A already merged. `test/contract/ci_shape_test.exs` is not edited (see the ci.yml section for the two tests that read the real file).

---

## Pattern Assignments

### `hosts/vanilla/mix.exs` (config, batch)

**Analog:** `hosts/operator/mix.exs`

**Project block with repo-local build and deps paths** (lines 4-20). Copy the isolation idea, not the lane logic (vanilla has one lockfile and no floor lane):

```elixir
    [
      app: :operator_host,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      build_path: Path.expand("../../_build/operator_host/#{lane}/build", __DIR__),
      deps_path: Path.expand("../../_build/operator_host/#{lane}/deps", __DIR__),
      lockfile: lockfile(),
      listeners: listeners(Mix.env()),
      elixirc_paths: elixirc_paths(Mix.env()),
      compilers: compilers(Mix.env()),
      deps: deps()
    ]
```

Vanilla target (14-RESEARCH section 2): `build_path: Path.expand("../../_build/vanilla/build", __DIR__)` and optionally `deps_path: Path.expand("../../_build/vanilla/deps", __DIR__)`. The resulting env directory is `.../build/dev`, whose basename `dev` is what `lib/mix/tasks/fablebook.bundle.ex` lines 1-3 checks, so `mix fablebook.bundle` stays defined. Do not name the build directory so its basename is not `dev` or `test`. These two lines are repo-only isolation; keep them out of the README snippets.

**Hand-wiring lines to copy** (lines 40-44; vanilla needs the generator's `:phoenix_live_view` compiler kept):

```elixir
  defp elixirc_paths(env) when env in [:dev, :test], do: ["lib", "storybook"]
  defp elixirc_paths(_env), do: ["lib"]

  defp compilers(env) when env in [:dev, :test], do: Mix.compilers() ++ [:fablebook]
  defp compilers(_env), do: Mix.compilers()
```

Vanilla differences, verified in research (scratch host compiled clean with `--warnings-as-errors` in dev, test and prod):
- compilers: `defp compilers(env) when env in [:dev, :test], do: [:phoenix_live_view] ++ Mix.compilers() ++ [:fablebook]` and `defp compilers(_), do: [:phoenix_live_view] ++ Mix.compilers()`. CONTEXT's `Mix.compilers() ++ [:fablebook]` shorthand drops `:phoenix_live_view`; the README must show the real list.
- elixirc_paths keeps the generated `test/support` for test: `(:test) -> ["lib", "storybook", "test/support"]`, `(:dev) -> ["lib", "storybook"]`, `(_) -> ["lib"]`.
- dep line: `{:fablebook, path: "../.."}` (operator line 51 form).
- keep generated `listeners: [Phoenix.CodeReloader]` (operator lines 46-47 show the dev/test-only form, vanilla keeps the generator's).

**Do not copy:** operator's `FABLEBOOK_FLOOR` lockfile switch (lines 5, 26-30, 58-60) and `FABLEBOOK_OPERATOR_UNGUARDED` (lines 32-38). Decision is core lane only.

---

### `hosts/vanilla/lib/vanilla_web/router.ex` (route, request-response)

**Analog 1 (smallest committed mount):** `test/fixtures/prod_guard_host/lib/guard_host_web/router.ex` lines 1-12

```elixir
  if Application.compile_env(:guard_host, :dev_routes) do
    scope "/dev" do
      import Fablebook.Router

      fablebook "/fablebook", GuardHostWeb.Storybook
    end
  end
```

**Analog 2 (the patch to reproduce):** `bin/smoke_consumer` lines 71-82 inserts the import and mount after the first `pipe_through :browser` inside the generated `dev_routes` block:

```bash
router=lib/smoke_host_web/router.ex
awk '
  /if Application.compile_env\(:smoke_host, :dev_routes\) do/ { in_dev = 1 }
  { print }
  in_dev && /pipe_through :browser/ && !done {
    print "      import Fablebook.Router"
    print "      fablebook \"/fablebook\", SmokeHostWeb.Storybook"
    done = 1
  }
  END { exit !done }
' "$router" > "$router.new"
```

Resulting committed router (research section 1): `import Fablebook.Router` and `fablebook "/fablebook", VanillaWeb.Storybook` sit inside the generated `if Application.compile_env(:vanilla, :dev_routes) do ... scope "/dev" do pipe_through :browser ... end` block, next to the generated `live_dashboard`. `mix phx.routes` in dev then lists `GET /dev/fablebook Fablebook.BookLive :catalog`. Note the awk places the mount line directly after `pipe_through :browser`, before `live_dashboard`; the committed router can use either order, but the drift test (below) must not assume adjacency.

**dev_routes gating** is already generator output: `config :vanilla, dev_routes: true` in `config/dev.exs` only, absent in test. Contrast `hosts/operator/config/config.exs` lines 3-4 (`dev_routes: config_env() in [:dev, :test]`), which vanilla deliberately does not copy: the smoke reports mounted-page rendering `not-run` because test has no route.

---

### `hosts/vanilla/storybook/book.ex` (Book declaration, transform)

**Analog:** `test/support/fablebook/bundle_fixtures.ex` `RootBook`, lines 28-42 (the smallest Book, same keys as the research-verified vanilla Book):

```elixir
defmodule Fablebook.BundleFixtures.RootBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "bundle_fixture",
      title: "Bundle fixture",
      description: "A Book with one Story for bundle tests.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end
```

Second analog, `hosts/operator/storybook/operator_book.ex` lines 1-25, has the same map plus `components:` and `bundle:` keys that vanilla does not need. Vanilla target (verified, 14-RESEARCH Code Examples): module `VanillaWeb.Storybook` (matches the `MyAppWeb.Storybook` wording already in README and the prod-guard message), `id: "vanilla"`, `path: "/dev/fablebook"`, `otp_app: :vanilla`, `namespace: __MODULE__`, `story_modules: :discover`. Keep `@moduledoc false`: `.formatter.exs`/credo do not reach `hosts/`, and the library convention for host-side fixtures is `@moduledoc false`.

There is no `use Fablebook.Book` macro. `__fablebook_book__/0` returning that map is the only Book contract; the README documents it as pre-release.

---

### `hosts/vanilla/storybook/header.ex` and `icon.ex` (Story, transform)

**Analog:** `test/support/fablebook/bundle_fixtures.ex` lines 44-60 (the smallest Story, subject + tier + two `@scenario` functions):

```elixir
defmodule Fablebook.BundleFixtures.RootBook.Journeys.Badge do
  @moduledoc false
  alias Fablebook.BundleFixtures.Badge

  use Fablebook.Story,
    subject: &Badge.badge/1,
    tier: :primitive

  @scenario title: "Ready badge",
            desc: "A badge in its ready state.",
            persona: "reviewer-v1",
            job: "JOB-01"
  def ready, do: %{attrs: %{label: "Ready"}}

  @scenario title: "Quiet badge", desc: "A badge without citations."
  def quiet, do: %{attrs: %{label: "Quiet"}}
end
```

and `hosts/operator/storybook/phase12_controls_demo.ex` lines 68-75 for a Scenario whose data is an empty attrs map. The `slots:` data shape comes from `lib/fablebook/render/slots.ex` lines 40-55 (`:inner_block` takes a plain string; named slots take a list of maps with `:content`) and `test/fablebook/render_test.exs` lines 65-80.

Vanilla targets (compiled and bundled in the scratch host, 14-RESEARCH Code Examples), with Stories nested in the Book namespace so discovery finds them:

```elixir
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

and an `Icon` Story with subject `&VanillaWeb.CoreComponents.icon/1` and one Scenario `%{attrs: %{name: "hero-check"}}` (title and desc are Claude's discretion). Story id derives from the module's name relative to the Book namespace, so `VanillaWeb.Storybook.Header` has id `header`; Scenario id is the function name. Selector is `vanilla/header/with_subtitle`.

**Hard constraint (Q41):** do not add a `CoreComponents.button` Story. It calls `assign_new`, which the render seam cannot bundle (`:render_failed`). `.planning/intent/OPEN-QUESTIONS.md` line 61 already records this; the README must document the limit.

**Vocabulary:** Scenario, never "variant"/"variation". The generated `CoreComponents` has `attr :variant` (Phoenix generator output); that is not Fablebook vocabulary and needs no change.

---

### `hosts/vanilla/README.md` (docs)

**Analog:** `hosts/operator/README.md` (structure only). It opens with a one-paragraph purpose (lines 1-9), then `## Prepare` with fenced `sh` blocks that `cd hosts/operator` and run `MIX_ENV=dev mix deps.get --check-locked`, `compile --warnings-as-errors`, `hex.audit` (lines 11-26), then `## Generate a Scenario bundle` (lines 107-150) with the exact `mix fablebook.bundle` command and what it writes.

Vanilla README must contain, per CONTEXT: the exact generation command and flags (`mix phx.new vanilla --no-ecto --no-mailer`, run from `hosts/`, installed with `mix archive.install hex phx_new 1.8.16 --force`; include `--no-install` only if it was actually used), the instruction to remove the nested `.git` that `phx.new` creates, and the hand-wired diff (mix.exs dep, compilers, elixirc_paths, router lines, `storybook/` files). Also note that the random `secret_key_base` and signing salts in `config/*.exs` are generator output, not secrets (research section 2). Bundle default destination is `_build/fablebook/bundles/<book>/<story>/<scenario>` under `hosts/vanilla` (no `--out` needed, unlike operator, which names an explicit approved root; compare operator README lines 128-132).

PII rule: `~/` only, no absolute home paths, no email-shaped strings. The tarball PII regexes (`test/contract/tarball_test.exs` line 19) only scan the packaged files, but the repo rule applies to every committed file.

---

### `hosts/vanilla/mix.lock`, `config/*`, `.formatter.exs`, remaining generator tree

Generator output kept literal (CONTEXT). Observations that matter to the planner:
- `phx.new` runs `git init`; delete `hosts/vanilla/.git` before `git add` or the tree is committed as a gitlink.
- The generated `.gitignore` (`/_build/`, `/deps/`, ...) is anchored to the host directory and covers the 73 MB `daisyui` and 8 MB `heroicons` git checkouts if deps stay in the host directory. The root `.gitignore` entries `/_build/` and `/deps/` are root-anchored and do not cover `hosts/vanilla/_build`; the host's own `.gitignore` does. With `deps_path`/`build_path` pointing at root `_build/vanilla/`, root `/_build/` covers them.
- `.formatter.exs`: `mix format --check-formatted` in the host wants `fablebook("/fablebook", ...)` with parentheses. Root `.formatter.exs` already exports `locals_without_parens: [fablebook: 2, fablebook: 3]`, but research observed `import_deps: [:fablebook]` did not take effect in the host (cause not isolated); an explicit `locals_without_parens: [fablebook: 2]` did. No format check runs on `hosts/` today (root formatter inputs are root-relative), so this is optional; if the README shows a `.formatter.exs` snippet, it is covered by the drift test.
- Root checks that could have reached `hosts/` do not (verified): `mix ci` aliases (`mix.exs` lines 61-69), formatter inputs (`.formatter.exs` line 3), credo `included` (`.credo.exs`), ExUnit default `test_paths`, `bin/verify_root_dependency_boundary` (diffs only root `mix.exs`, `mix.lock`, `mix.floor.lock`), tarball `files` allowlist (`mix.exs` line 77). `hosts/vanilla/test/**` is never collected by the root run.

---

### `bin/verify_vanilla_host` (CI check script, batch)

**Analog:** `bin/verify_operator_host_prod`

**Header, fail helper, repo-root resolution** (lines 1-11):

```bash
#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf 'operator host verification: %s\n' "$*" >&2
  exit 1
}

script_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"
repo_root="$(cd -- "$script_dir/.." && pwd -P)"
host_dir="$repo_root/hosts/operator"
```

**Per-env Mix runner that strips lane variables** (lines 17-34; vanilla needs only the `dev`/`test` cases, with `env -u FABLEBOOK_FLOOR` as on line 23):

```bash
run_mix() {
  local mix_env="$1"
  shift
  (
    cd -- "$host_dir"
    if [[ "$mix_env" == "dev" ]]; then
      env -u FABLEBOOK_FLOOR -u FABLEBOOK_OPERATOR_SERVER -u FABLEBOOK_OPERATOR_UNGUARDED \
        MIX_ENV="$mix_env" mix "$@"
```

**Existence guard and compile loop** (lines 42, 49-54):

```bash
[[ -d "$host_dir" ]] || fail "missing host project at $host_dir"
...
for mix_env in dev test; do
  run_mix "$mix_env" clean >/dev/null
  run_mix "$mix_env" compile --warnings-as-errors >/dev/null
```

Planned contents (research section 6): `mix deps.get --check-locked`, `mix hex.audit`, then `compile --warnings-as-errors` for dev and test. Mirror the CI commands for the operator host at `.github/workflows/ci.yml` lines 41-43 (`env MIX_ENV=dev mix deps.get --check-locked && env MIX_ENV=dev mix hex.audit`).

Differences to apply:
- Also `-u MIX_DEPS_PATH -u MIX_BUILD_PATH` (and `MIX_EXS`, `MIX_LOCKFILE`): those env vars override the host's configured `deps_path`/`build_path`. `bin/smoke_consumer` line 54 already scrubs them (`unset MIX_ENV MIX_EXS MIX_LOCKFILE MIX_DEPS_PATH MIX_BUILD_PATH FABLEBOOK_FLOOR`); `bin/lane` exports `MIX_DEPS_PATH`/`MIX_BUILD_ROOT` (lines 91-98), so a developer running under a lane would otherwise redirect the host.
- Do not redirect compile output to `/dev/null`. A failing compile must show its diagnostics in the CI log.
- Decision for the planner: research section 6 recommends only lock check, audit, dev compile and test compile here, with the bundle assertion and prod no-route in the nightly smoke (against `hosts/vanilla`). The research validation table (QA-04 row) also lists a prod `phx.routes` check under this script; that contradicts section 6 (prod deps compile costs core-job time). Recommended resolution: keep this script to the four cheap steps and let the smoke's `check_host` carry the prod assertions.
- Drop the `cleanup` trap and probe machinery unless needed; the operator script needs it for the unguarded negative build, which vanilla does not have.

---

### `bin/verify_operator_host` (new; folds the repeated CI steps, batch)

**Analog:** the two `mix test` steps and the production-boundary step repeated in `core` and `floor` (`.github/workflows/ci.yml` lines 44-54 and 86-96), run from `hosts/operator`:

```yaml
      - name: Check the operator host routes and Canvas
        working-directory: hosts/operator
        run: mix test test/{bundle,operator_host,controls_security,generic_bundle}_test.exs --warnings-as-errors
      - name: Check the operator catalog UI and live reload
        working-directory: hosts/operator
        run: >-
          env MIX_ENV=test mix test
          test/{catalog_ui_test,catalog_reload_test,scenario_fixture_test}.exs
          --warnings-as-errors
      - name: Check the operator host production boundary
        run: bin/verify_operator_host_prod
```

Script shape (head from `bin/verify_operator_host_prod` lines 1-11; the commands are the YAML above, unchanged):

```bash
#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"
cd -- "$script_dir/../hosts/operator"

env MIX_ENV=test mix test test/{bundle,operator_host,controls_security,generic_bundle}_test.exs --warnings-as-errors
env MIX_ENV=test mix test test/{catalog_ui_test,catalog_reload_test,scenario_fixture_test}.exs --warnings-as-errors

exec "$script_dir/verify_operator_host_prod"
```

Constraints:
- Keep every test file, flag and order; the point is moving lines, not changing coverage. Both jobs set `MIX_ENV: test` at job level, and `FABLEBOOK_FLOOR: '1'` on `floor`; the script inherits that environment, so the lane selection stays implicit exactly as in the YAML. Do not export or unset `FABLEBOOK_FLOOR` here: `verify_operator_host_prod` reads it (line 13) to choose `build_lane`.
- The brace expansion `test/{a,b}_test.exs` needs bash, which the shebang provides (`bin/lane`, `bin/floor_lock` use the same `#!/usr/bin/env bash`).
- No `|| true`, `set +e` (only meaningful inside ci.yml for the shape test, but VERIFICATION honesty rules apply to scripts too), and no swallowed failures. The operator prod script's own `set +e` window around the negative build (lines 75-77) stays as is.
- Dependency install steps (core: `deps.get --check-locked` + `hex.audit`; floor: two `deps.get` calls with `env -u FABLEBOOK_FLOOR`) stay in YAML because they differ per lane.
- Name must not contain `phase<digits>`, `node`, `npm` and similar words, because ci.yml is scanned for them (see the ci.yml section).

---

### `bin/smoke_consumer` (modify; batch, consumer proof)

**Analog:** itself. Current structure (109 lines): argument parsing (13-21), `poll` (23-34), workdir and dependency string (36-52), toolchain scrub and archive install (54-58), `phx.new smoke_host` generation (60-62), awk patch of `mix.exs` (64-69), awk patch of the router (71-82), assertion counts (84-86), `deps.get` (88), dev compile + routes check (90-96), prod compile + routes check (98-106), final `not-run` and `pass` lines (108-109).

**Existing patterns to extend in place:**

Env and toolchain handling (lines 54-58), keep as is:
```bash
unset MIX_ENV MIX_EXS MIX_LOCKFILE MIX_DEPS_PATH MIX_BUILD_PATH FABLEBOOK_FLOOR
export MIX_HOME="$work/mix" HEX_HOME="$work/hex"
mix local.hex --force
mix local.rebar --force
mix archive.install hex phx_new 1.8.16 --force
```

`mix.exs` awk patch (lines 64-69). It only inserts the dep line today; it must also gain the `compilers` and `elixirc_paths` edits. Extend with the same awk-and-assert style:
```bash
awk -v dep="$dep" '
  /^      \{:phoenix, / && !done { print "      " dep ","; done = 1 }
  { print }
  END { exit !done }
' mix.exs > mix.exs.new
mv mix.exs.new mix.exs
```

Assertions that each patch applied (lines 84-86), the template for new asserts after patching `compilers` and `elixirc_paths`:
```bash
test "$(grep -c '{:fablebook, ' mix.exs)" -eq 1
test "$(grep -c 'import Fablebook.Router' "$router")" -eq 1
test "$(grep -c 'fablebook "/fablebook", SmokeHostWeb.Storybook' "$router")" -eq 1
```

Post-generation checks and honest closing lines (lines 88-109): `mix deps.get`, `MIX_ENV=dev mix compile --warnings-as-errors`, `phx.routes` grep for `/dev/fablebook`, prod compile, prod routes grep, `echo "igniter install: not-run (installer phase)"`, final `pass` line.

**Changes required (from CONTEXT and 14-RESEARCH sections 3 and 5):**
1. Generate with app name `vanilla` (`mix phx.new vanilla ...`), not `smoke_host`, so module names are `Vanilla`/`VanillaWeb` and the overlay files from `hosts/vanilla/storybook/*.ex` are byte-identical. Update the awk pattern (`:smoke_host, :dev_routes` to `:vanilla, :dev_routes`), `router=lib/vanilla_web/router.ex`, the mounted module (`VanillaWeb.Storybook`), the `phx.routes VanillaWeb.Router` calls and the grep assertions.
2. Read the overlay from the script's own checkout: `repo_root="$(cd -- "$(dirname -- "$0")/.." && pwd -P)"` and `cp "$repo_root"/hosts/vanilla/storybook/*.ex storybook/`. Never read it from `--path DIR`: `hex-publish.yml` line 79 runs `bin/smoke_consumer --path unpacked`, and an unpacked tarball has no `hosts/`.
3. Factor the post-generation checks into `check_host DIR` and run it twice: for the generated host, and for `hosts/vanilla` in place (it needs `mix deps.get --check-locked`, run under the already exported `SECRET_KEY_BASE` and `PHX_HOST` for prod routes). Because `hosts/vanilla/mix.exs` hard-wires `{:fablebook, path: "../.."}`, the committed-host run always tests the repo's library, never `--path DIR`. Run it only when `--path` resolves to the repo root (nightly's `--path .`); otherwise print `committed host: not-run (--path is not this checkout)`.
4. Order inside `check_host`, cheap first: `deps.get`; dev compile with `--warnings-as-errors` (the `:fablebook` compiler validates the Stories here); `phx.routes` contains `/dev/fablebook`; `MIX_ENV=dev mix fablebook.bundle vanilla/header/with_subtitle`; bundle assertions; prod compile; prod routes lack `fablebook`; prod `mix fablebook.bundle` reports the task is absent (a free extra assertion, research section 3).
5. Bundle assertions (research section 3): default destination `_build/fablebook/bundles/vanilla/header/with_subtitle/` under the current directory (`--out` outside the approved root is refused, so assert on the default). Parse with stdlib JSON through `elixir -e`, no `jq`. Pattern for a single-quoted probe plus a substring assertion is `bin/verify_operator_host_prod` lines 46-47 and 52-53:
   ```bash
   bundle_output="$(run_mix "$mix_env" run -e "$bundle_probe")"
   [[ "$bundle_output" == *"bundle modules loaded"* ]] || fail "$mix_env build cannot load the fixed bundle task and helper"
   ```
   Assert: `schema == "fablebook.bundle/1"`, `capture == "no-browser"`, `ids.book == "vanilla"`, `ids.story == "header"`, `ids.scenario == "with_subtitle"`, `markup` non-empty and containing `Listing posts`, `checks.browser == "not-run"`; `BUNDLE.md` contains `**With subtitle**` and the line `- Capture: no-browser`. There is no top-level title key in the JSON. Success stdout is exactly `Bundle written`.
6. Remove the destination before running (`rm -rf _build/fablebook/bundles` inside the host) so an existing, different bundle from a previous local run cannot make the task refuse (an identical existing destination is a no-op; a different one is refused). This matters for the in-place `hosts/vanilla` run on a developer machine.
7. Honesty lines: print `mounted page render: not-run (no browser lane; dev_routes is off in test)` before the final `pass`; keep `igniter install: not-run (installer phase)`; keep `pass` only after every assertion. Update the final line's wording so it no longer claims only a route.
8. `--hex` mode: v0.1.0 (tag `v0.1.0`) contains only `lib/fablebook.ex`, `lib/fablebook/placeholder.ex`, `lib/fablebook/router.ex`. It has no `Fablebook.Story`, no `compile.fablebook` compiler and no bundle task, so the Book/Story overlay and the `compilers` patch would fail to compile there, before any assertion could run. Research section 5 suggests guarding with `mix help fablebook.bundle`; that is too late for the compile. Recommended rule: apply the overlay, the `compilers`/`elixirc_paths` patches and the bundle assertions only when `mode = path`; in `--hex` mode keep the router-only proof and print `bundle: not-run (release predates the bundle task)`. Do not change flags or exit contract: `.github/workflows/hex-publish.yml` lines 79 and 180 and `test/contract/hex_publish_test.exs` lines 98-99 pin `bin/smoke_consumer --path unpacked` and `bin/smoke_consumer --hex "$V" --checksum "$SHA256"`.
9. Local-run caveat (CONTEXT baseline): under asdf shims the script's temporary directory loses `.tool-versions`; export `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2` (the pins in `.tool-versions`) when running it by hand.

---

### `test/fablebook/install_docs_test.exs` (test, transform / file compare)

**Closest analogs (partial; no existing test compares fenced snippets):**
- `test/contract/prod_guard_message_test.exs` lines 4-6 and 30-31 show the README reading convention to copy:

  ```elixir
    @readme Path.expand("../../README.md", __DIR__)
  ...
      readme_lines = @readme |> File.read!() |> String.split("\n")
      assert ("### " <> first) in readme_lines
  ```
  That test also requires the README to keep the heading `### Fablebook cannot be mounted in a prod build` (its snapshot is `test/snapshots/prod_guard_message.txt`) and its message text names `MyAppWeb.Storybook`.
- `test/fablebook/canary_toolchain_test.exs` lines 1-5 show the non-contract shape (module `Fablebook.<Name>Test`, `use ExUnit.Case, async: true`, repo-relative reads). Place the new file under `test/fablebook/`, not `test/contract/`, so ADR 0021 pairing (`test/planning/contract_rule_test.exs` `@pairs`) does not apply. No tag is needed: it is pure file reading, so it should run on both core and floor lanes (do not add `@tag :core`, which `test/test_helper.exs` lines 1-6 excludes on floor).
- `test/contract/tarball_test.exs` lines 19 and 72-78 already scan README and usage-rules for PII (`/Users/`, `/home/`, email regex). The new test need not repeat it.

**Mechanics validated in a scratch run (not in the repo), for the planner to adopt or change (drift-test mechanics are Claude's discretion):**
- Citation: a line holding the backticked repo path of the file the next fenced block comes from, then the fence, for example a line `` `hosts/vanilla/lib/vanilla_web/router.ex` `` directly before the fence. Extract (path, block) pairs with a regex of this form (validated in the scratch run):

  ````elixir
  ~r/^`(hosts\/vanilla\/[^`]+)`[^\n]*\n\n```elixir\n(.*?)\n```/ms
  ````

  Avoid info strings such as `elixir title=...` and Markdown links to repo files: both are unverified against ExDoc here, and `mix docs --warnings-as-errors` is part of `mix ci`, so a plain prose citation line is the safe choice.
- Compare as an ordered line subsequence, not a contiguous substring: trim each line, drop blank lines, and require every snippet line to appear in the cited file in order. The router snippet then passes although the real router interleaves `live_dashboard` and the `Phoenix.LiveDashboard.Router` import, and excerpts of `mix.exs` pass without copying the whole file.
- Placeholders: the README keeps `my_app`/`MyAppWeb.Storybook` (lines 10 and 16 of the current README, and the prod-guard text), the host uses `vanilla`/`VanillaWeb`. Normalise the README block with `String.replace("my_app", "vanilla") |> String.replace("MyApp", "Vanilla")` before comparing. With that normalisation the existing Mounting block matched a synthetic vanilla router in the scratch run; without it, it did not.
- Subsequence helper that worked:

  ```elixir
  defp subsequence?([], _), do: true
  defp subsequence?(_, []), do: false
  defp subsequence?([line | rest], [line | tail]), do: subsequence?(rest, tail)
  defp subsequence?(snippet, [_ | tail]), do: subsequence?(snippet, tail)
  ```
- Also assert, per CONTEXT and 14-RESEARCH: both docs still contain the install section; README keeps the "reserves the name" and "unreleased" wording and the `### Fablebook cannot be mounted in a prod build` heading and `#mounting` anchor; the cited files exist; at least one cited block per required file (mix.exs wiring, router, book, one Story) so deleting a snippet cannot make the test vacuous.
- Credo `--strict` and `mix format --check-formatted` both cover `test/` (`.credo.exs` `included`, `.formatter.exs` inputs), so the file must be formatter-clean. Existing tests carry no `@moduledoc`.

---

### `README.md` (docs, modify)

**Analog:** itself. Current shape (31 lines): intro paragraph with the "reserves the name on Hex; the workbench itself is unreleased" wording (line 3), `## Mounting` with the router snippet (lines 5-19), `## Troubleshooting` with `### Fablebook cannot be mounted in a prod build` (lines 21-27), `## Contributing` (29-31).

````markdown
## Mounting

Mount Fablebook inside the `dev_routes` block that `phx.new` generates in your router:

```elixir
if Application.compile_env(:my_app, :dev_routes) do
  import Fablebook.Router
  ...
    fablebook "/fablebook", MyAppWeb.Storybook
```
````

Pin the following (each is asserted by an existing test or the planned drift test):
- Keep `### Fablebook cannot be mounted in a prod build` verbatim (`test/contract/prod_guard_message_test.exs`), and keep `[Mounting](#mounting)` resolvable, so keep a `## Mounting` heading (or an equivalent anchor and update the link text in the same edit; the contract test is not edited).
- Keep the "reserves the name" and "unreleased" wording; change the sentence "gives you one dev-only route" only if it stays true. The Install and Authoring section documents the pre-release Book contract and says it may change.
- New content: the `compilers` entry (show the generated `[:phoenix_live_view] ++ Mix.compilers()` plus `:fablebook`, dev and test only), `storybook/` in dev and test `elixirc_paths`, the Book module (`__fablebook_book__/0` map), a Story with a Scenario, and `mix fablebook.bundle <book>/<story>/<scenario>` with its `_build/fablebook/bundles/<book>/<story>/<scenario>` default. Document the limit: components that call `assign`/`assign_new` (the generated `button`) fail with `:render_failed`; the generated `header` and `icon` bundle.
- Every `elixir` fence that quotes a host file gets the citation line directly above it (see the drift test section) and must match `hosts/vanilla` after the `my_app` to `vanilla` normalisation. Do not put `deps_path`/`build_path` isolation lines in snippets.
- `mix docs --warnings-as-errors` is part of `mix ci` and README is an ExDoc extra (`mix.exs` lines 25-28). In prose, backtick only modules that are documented: `Fablebook.Router`, `Fablebook.Story` and `Fablebook.Bundle` have `@moduledoc`; modules such as `Fablebook.Render`, `Fablebook.BookLive` and the bundle internals are `@moduledoc false` and a backticked reference to a hidden module can fail the docs gate. Verify with `mix docs --warnings-as-errors` after editing. Avoid Markdown links to repo files outside the extras.
- No `/Users/`, `/home/` or email-shaped text (`test/contract/tarball_test.exs` line 19); write `~/`.
- Vocabulary: Scenario, Story, Book, Subject, Canvas, Host app per `GLOSSARY.md`; never "variant" or "variation".

---

### `usage-rules.md` (docs, modify)

**Analog:** itself (6 lines, bulleted imperative rules):

```markdown
# Fablebook usage rules

- Fablebook is unreleased. This version reserves the name and mounts one placeholder route.
- Mount Fablebook only inside the router's `if Application.compile_env(:my_app, :dev_routes)` block. A mount that a prod build can reach fails to compile.
- Call `fablebook/2` only inside a Phoenix router, after `import Fablebook.Router`. It takes a path and a Book module, and no options.
- Never call the router macro from controllers, LiveViews or other modules.
```

Add terse rules in the same imperative style for: the Book module contract (`__fablebook_book__/0`, pre-release), Stories in a `storybook/` directory compiled only in dev and test, the `:fablebook` compiler entry, `mix fablebook.bundle book/story/scenario`, and the plain-function-component limit. Line 3 ("mounts one placeholder route") becomes stale once the install section lands; keep "unreleased" and the name-reservation wording. This file is untested beyond tarball membership and PII (`test/contract/tarball_test.exs`), but the drift test should also scan it for any cited fences.

---

### `.github/workflows/ci.yml` (config, modify; own PR)

**Analog:** itself. Current 246 lines, cap 250.

Repeated block in `core` (lines 44-54) and `floor` (lines 86-96), 11 lines each. Replace each with a two-line step; core keeps its own step name, floor keeps the "against floor pins" wording:

```yaml
      - name: Check the operator host
        run: bin/verify_operator_host
```

Add the vanilla step in `core` after the operator dependency step and before `mix ci` (cheap checks first), joined to `core` only, not `floor` (floor ran 13m52s of its 15 minutes on PR #131):

```yaml
      - name: Check the vanilla host
        run: bin/verify_vanilla_host
```

Line count: 246 - 9 - 9 + 2 = 230 (research section 4; target at most 235, hard cap 250 in `test/contract/ci_shape_test.exs` line 298).

Stale label, `nightly` line 187: `Run the Cast and URLState mutation floors`. `test/mutation_floor.exs` lines 18-24 show the script covers six modules (Cast, URLState, Tokenizer, Markup, Redact, Publish), so rename to `Run the mutation floors` (resolves research assumption A4). Leave `bin/smoke_consumer --path .` (line 192) byte-identical; the run now includes the committed-host check and may add minutes to the `nightly` job (`timeout-minutes: 30`, with the mutation floors measured at about 15 minutes locally, `.planning/CI-PERFORMANCE.md` line 503); measure it on the `workflow_dispatch` run on the phase branch.

**What `test/contract/ci_shape_test.exs` enforces on the real file (do not break; do not edit the test):**
- `workflow_violations(real_files())` (line 109): no tab, YAML anchors or `<<:`; every line at most 120 characters (use `run: >-` folding for long commands as the existing steps do); no `paths:`/`paths-ignore:`; images pinned by digest; `uses:` pinned by 40-hex SHA or `./.github/actions/setup`; no `phase-N`/`phase_N`/`verify.phase` text anywhere (regex `(?i)phase[-_. ]?\d+`, so no step name or script name with that shape); no `node npm npx pnpm yarn bun deno corepack setup-node` words outside jobs named `e2e` or `nightly`; literal `timeout-minutes` on every job; exactly one `ci-gate`; none of `continue-on-error`, `|| true`, `|| :`, `set +e`, `if: false` (`bypass?`, line 457).
- `core` must keep a step with exactly `run: mix ci` and a checkout with `fetch-depth: 0` (lines 394-395); workflow `env` must keep `EVENT_BEFORE: ${{ github.event.before }}`; `ci-health` keeps `run: mix test test/contract/ci_shape_test.exs` and its `if: failure()` regression step; `nightly` keeps its `if: failure()` regression step; `ci-gate` `needs` must equal every job except `ci-health`.
- Two tests mutate the real file by exact text and assert the mutation happened (lines 115-135): the `ci-gate` env block `NEEDS: ${{ toJSON(needs) }}` followed by `HEAD_REF: ${{ github.head_ref }}` and the gate `run: |` / `echo "$NEEDS"` lines. Leave the `ci-gate` job byte-identical.
- `.github` must contain exactly five files (`workflows/ci.yml`, `workflows/release-please.yml`, `workflows/hex-publish.yml`, `actions/setup/action.yml`, `zizmor.yml`; test lines 4-10); no new workflow or action file. `test/fixtures/ci_shape/base.yml` is independent of the real file and stays untouched.
- Contract pairing (`test/planning/contract_rule_test.exs` `@pairs`): a modified `test/contract/*` file may not share a change set with `.github/` or `lib/`. Since no contract test changes, PR B is safe; if a contract test did need a change, it ships in a separate earlier PR.

---

## Shared Patterns

### Scrubbing Mix environment before running a host
**Source:** `bin/smoke_consumer` line 54 and `bin/verify_operator_host_prod` lines 20-33
**Apply to:** `bin/verify_vanilla_host`, `bin/smoke_consumer` `check_host`
```bash
unset MIX_ENV MIX_EXS MIX_LOCKFILE MIX_DEPS_PATH MIX_BUILD_PATH FABLEBOOK_FLOOR
```
```bash
env -u FABLEBOOK_FLOOR -u FABLEBOOK_OPERATOR_SERVER -u FABLEBOOK_OPERATOR_UNGUARDED \
  MIX_ENV="$mix_env" mix "$@"
```

### Bash script skeleton
**Source:** `bin/verify_operator_host_prod` lines 1-11 (also `bin/verify_root_dependency_boundary` lines 1-10, same `fail()` and `script_dir`/`repo_root` idiom)
**Apply to:** `bin/verify_vanilla_host`, `bin/verify_operator_host`, the `repo_root` addition in `bin/smoke_consumer`
`#!/usr/bin/env bash`, `set -euo pipefail`, `fail()` printing `<tool>: <message>` to stderr and exiting 1, `script_dir`/`repo_root` via `cd -- ... && pwd -P`. Scripts under `bin/` are executable (`-rwxr-xr-x`); new files need `chmod +x` (git records the mode).

### Honest reporting
**Source:** `bin/smoke_consumer` lines 108-109
**Apply to:** `bin/smoke_consumer` output, README wording, `usage-rules.md`
```bash
echo "igniter install: not-run (installer phase)"
echo "smoke_consumer: pass ($mode $source): dev mounts /dev/fablebook, prod has no Fablebook route"
```
A step that cannot run prints `not-run (<reason>)`; `pass` appears only after every assertion. Mounted-page rendering is `not-run` because `dev_routes` is off in test and there is no browser lane. Bundle JSON says `capture: no-browser` and `checks.browser: not-run`; the docs must say the same.

### Book and Story shape
**Source:** `test/support/fablebook/bundle_fixtures.ex` lines 28-60; `hosts/operator/storybook/operator_book.ex` lines 1-31
**Apply to:** `hosts/vanilla/storybook/*.ex` and every README fence that quotes them
Book = a plain module with `__fablebook_book__/0` returning `%{id, title, description, path, otp_app, namespace, story_modules: :discover}`. Story = a module inside the Book's namespace with `use Fablebook.Story, subject: &Mod.fun/1, tier: :primitive`, one `@scenario title:, desc:` attribute directly before each zero-arity function returning `%{attrs: ...}` and/or `%{slots: ...}`. Only simple function components (no `assign`/`assign_new`) bundle (Q41).

### Prod boundary
**Source:** `test/contract/prod_guard_test.exs` lines 18-45 (committed analog of the prod assertions) and `bin/smoke_consumer` lines 98-106
**Apply to:** `bin/smoke_consumer` `check_host`
The mount is valid only inside `if Application.compile_env(:<app>, :dev_routes)`; a `MIX_ENV=prod` build must show no route containing `fablebook` and no `Mix.Tasks.Fablebook.Bundle` (the bundle task is not defined in prod, so `mix fablebook.bundle` reports "could not be found").
```bash
prod_routes="$(MIX_ENV=prod mix phx.routes SmokeHostWeb.Router)"
if grep -qi fablebook <<<"$prod_routes"; then
  echo "prod routes include Fablebook:" >&2
```

### PII and vocabulary
**Source:** `CLAUDE.md`; `test/contract/tarball_test.exs` line 19
**Apply to:** all new and edited files
No absolute home paths (write `~/`), no email-shaped strings, synthetic names only. Scenario, never "variant" or "variation"; never call the canvas a "sandbox".

### CI cheap-first ordering
**Source:** `.github/workflows/ci.yml` core lines 30-55 (dependency policy, source checks, host steps, then the long `mix ci`)
**Apply to:** where the vanilla step goes in `core`
Put the vanilla check before `mix ci`; if the first hosted run pushes `core` past about 13 minutes, drop the test-env compile from `bin/verify_vanilla_host` before moving the step (research section 6). Record measured durations in `.planning/CI-PERFORMANCE.md` per project rules.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `test/fablebook/install_docs_test.exs` (comparison logic) | test | transform | No existing test compares fenced snippets to files; the reading convention is covered by `prod_guard_message_test.exs`. The comparison mechanics above were validated only in a scratch script, outside the repo. |
| `hosts/vanilla/**` generator output | n/a | n/a | It is `phx.new 1.8.16` output by design; only the hand-wired members above have analogs. |

## Pitfalls the planner should carry into plans (verified or sourced above)

1. `CoreComponents.button` cannot be bundled (Q41); Stories use `header` and `icon`.
2. `phx.new` leaves a nested `.git` in the host; delete it before `git add`.
3. Keep `:phoenix_live_view` in `compilers`; append `:fablebook` for dev and test only.
4. The smoke overlay must come from the script's own checkout, never from `--path DIR` (`hex-publish.yml` runs it on an unpacked tarball without `hosts/`).
5. `--hex` mode against released 0.1.0 cannot compile the Story overlay; gate the overlay on `mode = path` and report the bundle `not-run`.
6. `hosts/vanilla` hard-wires the library path, so its in-place check in the smoke is valid only when `--path` is this checkout.
7. A previous bundle destination that differs is refused; clear `_build/fablebook/bundles` before bundling in an in-place host.
8. `ci.yml`: gate block byte-identical, no phase-numbered text, no Node words, every line at most 120 characters, headroom target 230 lines.
9. README: keep the prod-guard heading and `Mounting` anchor; no backticked references to `@moduledoc false` modules in prose; no PII.
10. Dependency warnings from `phoenix_live_dashboard` (a `Postgrex.Interval` warning at dependency compile) do not fail `--warnings-as-errors`, which applies to the host project only; do not use `--all-warnings`.

## Metadata

**Analog search scope:** `bin/`, `hosts/operator/`, `test/contract/`, `test/fablebook/`, `test/support/fablebook/`, `test/fixtures/prod_guard_host/`, `test/planning/`, `.github/workflows/`, `.github/actions/setup/`, `lib/mix/tasks/`, `lib/fablebook/render/`, root `README.md`, `usage-rules.md`, `mix.exs`, `.formatter.exs`, `.credo.exs`, `.gitignore`
**Files scanned:** about 45 (read in full or by targeted ranges)
**Tracked-source gate:** 28 analog paths verified with `git ls-files`; none are gitignored mirrors
**Scratch validation:** the snippet-comparison mechanics were run in the session scratchpad with Elixir 1.20.4 / OTP 29.1.2 via `ASDF_ELIXIR_VERSION=1.20.4-otp-29 ASDF_ERLANG_VERSION=29.1.2`; nothing under the repository was modified except this file
**Pattern extraction date:** 2026-12-05
