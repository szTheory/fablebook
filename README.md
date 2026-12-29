# Fablebook

Fablebook is a Storybook-style UI catalog for Phoenix LiveView. This release reserves the name on Hex; the UI catalog itself is unreleased. The Hex release gives you one dev-only route that confirms the mount works. The hand-wired path below, from a checkout of this repository, authors Books and Stories and bundles a Scenario. The Book contract is pre-release and may change.

## Mounting

Mount Fablebook inside the `dev_routes` block that `phx.new` generates in your router:

`hosts/vanilla/lib/vanilla_web/router.ex` shows this mount in a generated host app. The host is not format-checked, so its `fablebook` line is unparenthesised; do not reformat it with parentheses, or the drift test stops matching. A `# ...` line in a fence stands for host lines left out; the drift test checks everything between those lines as one unbroken run, and an omission cannot span a function definition. The `canvas_pipeline` option is optional: the vanilla fixture passes `:browser_csp` to attach its test-only nonce CSP. Omit it unless you define that pipeline in your own router; a host without a `:browser_csp` pipeline should write `fablebook "/fablebook", MyAppWeb.Storybook`.

```elixir
if Application.compile_env(:my_app, :dev_routes) do
  # ...
  import Fablebook.Router

  scope "/dev" do
    pipe_through :browser

    fablebook "/fablebook", MyAppWeb.Storybook, canvas_pipeline: :browser_csp
    # ...
  end
end
```

## Install and authoring

1. Add the dependency to your host app. Point `path:` at your checkout of this repository until a release carries the UI catalog.

`hosts/vanilla/mix.exs` lists it in `deps`.

```elixir
defp deps do
  [
    {:fablebook, path: "../.."},
    # ...
  ]
end
```

2. Compile Stories only in dev and test. The `:fablebook` compiler validates Story subjects at compile time, and production builds exclude both `storybook/` and the compiler. Keep the `:phoenix_live_view` compiler that `phx.new` generates in the list.

`hosts/vanilla/mix.exs` wires the compiler into `project`.

```elixir
def project do
  [
    # ...
    compilers: compilers(Mix.env()),
    # ...
  ]
end
```

`hosts/vanilla/mix.exs` selects paths and compilers per environment.

```elixir
defp elixirc_paths(:test), do: ["lib", "storybook", "test/support"]
defp elixirc_paths(:dev), do: ["lib", "storybook"]
defp elixirc_paths(_), do: ["lib"]
defp compilers(env) when env in [:dev, :test],
  do: [:phoenix_live_view] ++ Mix.compilers() ++ [:fablebook]
defp compilers(_), do: [:phoenix_live_view] ++ Mix.compilers()
```

3. Declare a Book. A module whose `__fablebook_book__/0` returns this map is the only Book contract today. There is no Book macro, and the contract is pre-release and may change.

The map may also carry `look_book:`, an optional list of `{title, story_id, scenario_id, component_module}` entries. The Design system page shows each entry's Scenario in the Canvas, captioned with the title and the component module, and leaves out an entry that names a Scenario the Book lacks. The option is pre-release like the rest of the Book map.

Two more optional keys give the Design system page the words that only your canon can supply: `signal_note:`, one sentence printed under the `color.signal` fields, and `type_samples:`, a map from a typography token path such as `typography.body` to the text its specimen sets. Without them the page prints no sentence and each specimen sets its own name.

`hosts/vanilla/storybook/book.ex` is the whole Book.

```elixir
defmodule MyAppWeb.Storybook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "my_app",
      title: "Generated components",
      description: "The components that phx.new generates, as Scenarios.",
      path: "/dev/fablebook",
      otp_app: :my_app,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end
```

4. Author a Story with Scenarios. `use Fablebook.Story` takes the Subject (`subject:`) and a tier. Each `@scenario` attribute plus a zero-arity function is one Scenario, and the function returns its attrs and slots.

`hosts/vanilla/storybook/header.ex` is a complete Story.

```elixir
defmodule MyAppWeb.Storybook.Header do
  @moduledoc false

  use Fablebook.Story, subject: &MyAppWeb.CoreComponents.header/1, tier: :primitive

  @scenario title: "Title only", desc: "A header with a title."
  def title_only, do: %{slots: %{inner_block: "Listing posts"}}

  @scenario title: "With subtitle", desc: "A header with a title and a subtitle."
  def with_subtitle do
    %{slots: %{inner_block: "Listing posts", subtitle: [%{content: "Everything you wrote"}]}}
  end
end
```

5. Bundle a Scenario:

```sh
mix fablebook.bundle my_app/header/with_subtitle
```

The selector is `<book>/<story>/<scenario>`. The default destination is `_build/fablebook/bundles/<book>/<story>/<scenario>`, holding `BUNDLE.md` and `bundle.json`. The bundle is labelled `no-browser`: it is rendered without a browser, and checks that need a browser are reported `not-run`.

### Limits

- Only plain function components bundle. A component that calls `assign` or `assign_new` (the generated `button` is one) fails with `:render_failed`, while the generated `header` and `icon` bundle.
- The `e2e` lane renders a mounted page on `hosts/vanilla` in the digest-pinned Playwright container. The operator host makes no browser claim.
- The committed example is `hosts/vanilla` in the repository. It is not part of the Hex package.

## Shipped assets and hooks

Fablebook renders its own nonce'd stylesheet link and classic script from `<mount>/assets/css-:digest` and `<mount>/assets/js-:digest`. Do not add your own Fablebook `<link>` or `<script>` to a host layout.

Merge the shipped global into your `LiveSocket` hooks instead of copying the three hooks:

```javascript
hooks: {...colocatedHooks, ...(window.FablebookHooks || {})},
```

A host with no colocated hooks spreads the global alone: `hooks: {...window.FablebookHooks}`. The classic script is not deferred, so `window.FablebookHooks` exists before your deferred `app.js` builds the socket.

The `fablebook` macro accepts three options: `canvas_pipeline`, `canvas_root_layout` and `csp_nonce_assign_key`. See `Fablebook.Router` for each one's type and default.

The mobile `Browse` and `Attrs` disclosures and the parent Canvas status watcher are host JavaScript, not part of the shipped hooks. A Host app must provide them if it serves the UI catalog on phone-sized screens.

## Troubleshooting

### Fablebook cannot be mounted in a prod build

Your router mounts Fablebook somewhere a `MIX_ENV=prod` build can reach, so the build fails. Move the `fablebook` call inside the `if Application.compile_env(:my_app, :dev_routes)` block, as shown in [Mounting](#mounting). The error message names your app and shows the exact block to use.

The guard runs when the router compiles. A deploy built with `MIX_ENV=dev` cannot be caught at compile time, the same as with LiveDashboard. Build releases with `MIX_ENV=prod`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the pinned Elixir lanes and local test commands.
