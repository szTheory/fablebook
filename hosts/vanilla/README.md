# Vanilla host app

A committed fresh-host fixture for the install path. It is the literal output of `phx.new` plus a short hand wiring that mounts the UI catalog. Fablebook is unreleased, so the host app depends on the repository by path. The documentation, the smoke proof and CI all point at this tree.

## Regenerate

From `hosts/`, with the generator pinned:

```sh
mix archive.install hex phx_new 1.8.16 --force
mix phx.new vanilla --no-ecto --no-mailer --no-install
```

`phx.new` runs `git init`; delete the nested `hosts/vanilla/.git` so the tree is not committed as a gitlink. Then run `mix deps.get` inside `hosts/vanilla` to produce `mix.lock`.

## Hand-wired diff

Everything else is generator output, kept literal.

- `mix.exs`: the path dependency `{:fablebook, path: "../.."}`, `compilers` that append `:fablebook` in dev and test only, `elixirc_paths` that add `storybook` in dev and test, a repo-only `build_path` under `_build/vanilla/`, and the test-only `{:phoenix_test_playwright, "== 0.19.0", only: :test, runtime: false}` browser runner.
- `lib/vanilla_web/router.ex`: `import Fablebook.Router`, the `:browser_csp` pipeline, and the `fablebook "/fablebook", VanillaWeb.Storybook, canvas_pipeline: :browser_csp` mount, all inside the generated `dev_routes` block, so a prod build has no route.
- `lib/vanilla_web/plugs/browser_csp.ex`: a nonce CSP plug that is a runtime no-op unless `FABLEBOOK_E2E=1`; it assigns the nonce and replaces Phoenix's stock header.
- `lib/vanilla_web/components/layouts/root.html.heex`: the inline theme script carries `nonce={assigns[:csp_nonce]}`.
- `assets/js/app.js`: the copied `FablebookCanvas` hook (ADR 0018 copy-paste), which announces readiness and intercepts same-origin link clicks and form submits.
- `config/test.exs` and `test/test_helper.exs`: `FABLEBOOK_E2E=1` starts the endpoint server and the Playwright supervisor; without it the normal host suite excludes `:browser` and needs no Node.
- `storybook/`: `book.ex` (the Book), `header.ex` (two Scenarios) and `icon.ex` (one Scenario).

The `secret_key_base` and signing salts in `config/*.exs` are random generator output, not secrets.

This host is not format-checked. Do not reformat the unparenthesised `fablebook "/fablebook", VanillaWeb.Storybook` router line: the documentation quotes it verbatim and a drift test compares it line for line.

## Dependency scope

This host app's own dependencies, for example `jason` and `telemetry_metrics`, which `phx.new` generates, are outside Fablebook's dependency budget. The budget governs only the library's own production closure (ADR 0018).

## Checks

```sh
bin/verify_vanilla_host
bin/smoke_consumer --path .
```

## Bundle a Scenario

```sh
MIX_ENV=dev mix fablebook.bundle vanilla/header/with_subtitle
```

The bundle lands in `_build/fablebook/bundles/<book>/<story>/<scenario>` under `hosts/vanilla`. Selectors: `vanilla/header/title_only`, `vanilla/header/with_subtitle`, `vanilla/icon/check`.

## Limits

- Components that call `assign` or `assign_new` (the generated `button`) cannot be bundled and fail with `:render_failed`. `header` and `icon` bundle. This is Q41: documented now, decided later in a render-seam phase.
- Mounted-page rendering runs in the browser lane: `bin/verify_e2e` runs the `:browser` modules in the pinned Playwright container. The normal host suite excludes `:browser`, so it stays Node-free.
