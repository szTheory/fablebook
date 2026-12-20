# Phase 27: Canon foundation and operator board - Pattern Map

**Mapped:** 2026-12-20
**Files analyzed:** 33 (new/modified source, tests, data, scripts)
**Analogs found:** 29 / 33 (4 data-only or docs-only files have no code analog)

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/fablebook/canon/frontmatter.ex` | utility (parser) | transform | `lib/fablebook/html/tokenizer.ex` | role-match |
| `lib/fablebook/canon/entry.ex` | model (validator) | transform | `lib/fablebook/story.ex` | role-match |
| `lib/fablebook/canon/tokens.ex` | service (reader) | transform | `hosts/operator/storybook/operator_bundle.ex` + `lib/fablebook/bundle/json.ex` | partial |
| `lib/fablebook/canon/scheme.ex` | config (validator) | transform | `lib/fablebook/catalog.ex` (`normalize_book/2`, `normalize_component_declarations/1`) | role-match |
| `lib/fablebook/canon/contrast.ex` | utility (math) | transform | `lib/fablebook/canvas_token.ex` + host `contrast_ratio/2` | partial |
| `lib/fablebook/canon/provenance.ex` | service (file I/O) | file-I/O | `bin/verify_logistify_source` + `lib/fablebook/bundle/publish.ex` | role-match |
| `lib/fablebook/canon/layers.ex` | service (merge) | transform | `lib/fablebook/catalog.ex` (`build_components/3`, `ensure_unique_ids/1`) | partial |
| `lib/fablebook/canon.ex` | service (facade) | file-I/O | `lib/fablebook/bundle.ex` + `lib/fablebook/catalog.ex` (`load/2`) | role-match |
| `lib/fablebook/catalog.ex` (modify) | service (pipeline) | request-response | itself | exact |
| `hosts/operator/storybook/dispatch_board.ex` | component + story | request-response | `hosts/operator/storybook/phase12_controls_demo.ex` | exact |
| `hosts/operator/storybook/operator_book.ex` (modify) | config (declaration) | CRUD | itself | exact |
| `hosts/operator/priv/static/assets/app.css` (modify) | config (asset) | static | itself | exact |
| `test/support/fablebook/canon_generators.ex` | test support | transform | `test/support/fablebook/html_generators.ex` | exact |
| `test/support/fablebook/canon_fixtures.ex` | test support | CRUD | `test/support/fablebook/catalog_fixtures.ex` | exact |
| `test/fablebook/canon/frontmatter_test.exs` | test | transform | `test/fablebook/html/tokenizer_test.exs` | exact |
| `test/fablebook/canon/entry_test.exs` | test | transform | `test/fablebook/html/tokenizer_test.exs` | role-match |
| `test/fablebook/canon/tokens_test.exs` | test | transform | `test/fablebook/catalog_test.exs` | role-match |
| `test/fablebook/canon/scheme_test.exs` | test | transform | `test/fablebook/catalog_test.exs` | role-match |
| `test/fablebook/canon/contrast_test.exs` | test | transform | `test/fablebook/canvas_token_test.exs` | role-match |
| `test/fablebook/canon/provenance_test.exs` | test | file-I/O | `test/fablebook/html/tokenizer_test.exs` | partial |
| `test/fablebook/canon/layers_test.exs` | test | transform | `test/fablebook/catalog_test.exs` | role-match |
| `test/fablebook/canon/catalog_integration_test.exs` | test (integration) | request-response | `test/fablebook/catalog_test.exs` | exact |
| `test/fablebook/canon/adr_amendments_test.exs` | test (docs scan) | batch | `test/contract/docs_drift_test.exs` | role-match |
| `test/fixtures/canon/**` | fixture data | file-I/O | `test/support/fablebook/catalog_fixtures.ex` (Book shape) | partial |
| `hosts/operator/design/**` | data (canon) | file-I/O | none (new data tree) | none |
| `hosts/operator/priv/static/assets/fonts/**` | data (assets) | static | existing `app.css` `@font-face` | partial |
| `hosts/operator/test/dispatch_board_test.exs` | test (host) | request-response | `hosts/operator/test/operator_host_test.exs` | exact |
| `hosts/operator/test/canon_test.exs` | test (host) | integration | `hosts/operator/test/operator_host_test.exs` | role-match |
| `hosts/operator/test/operator_host_test.exs` (modify pins) | test (host) | request-response | itself | exact |
| `hosts/operator/test/catalog_ui_test.exs` (modify pins) | test (host) | request-response | itself | exact |
| `hosts/operator/test/fixtures/manifest/{index,components}.json` (regenerate) | fixture data | recorded output | existing fixtures + `Mix.Tasks.Fablebook.Manifest` | exact |
| `bin/verify_canon` | utility (CLI) | batch | `bin/verify_logistify_source` | exact |
| `bin/verify_operator_host` / `_prod` (modify) | utility (CLI) | batch | themselves | exact |
| `docs/adr/0012-*.md`, `docs/adr/0020-*.md` (modify) | docs | static | existing amendment sections | exact |
| `test/contract/canon_source_test.exs` (separate PR) | test (contract) | batch | `test/contract/style_attr_test.exs` + `test/contract/banned_calls_test.exs` | exact |

## Pattern Assignments

### `lib/fablebook/canon/frontmatter.ex` (utility, transform)

**Analog:** `lib/fablebook/html/tokenizer.ex`

This is the closest strict, bounded, byte-level scanner in the project: `@moduledoc false`, size/token caps as module attributes, clause-per-construct scanning, and a public function returning `{:ok, ...} | {:error, reason}`.

**Module shape and caps** (lines 1-8):
```elixir
defmodule Fablebook.HTML.Tokenizer do
  @moduledoc false

  @max_bytes 131_072
  @max_tokens 65_536
```

**Public boundary validates before scanning** (lines 34-45):
```elixir
@spec tokenize(term(), keyword()) :: {:ok, [token()]} | {:error, reason()}
def tokenize(input, opts \\ [])

def tokenize(input, opts) when is_binary(input) do
  cond do
    byte_size(input) > @max_bytes -> {:error, :too_large}
    not valid?(input) -> {:error, :invalid_utf8}
    true -> scan(input, [], 0, Keyword.get(opts, :max_tokens, @max_tokens))
  end
end

def tokenize(_input, _opts), do: {:error, :invalid_utf8}
```

**Clause-per-construct scanning with fail-closed fallthrough** (lines 69-98):
```elixir
defp scan(<<>>, acc, n, max) when n <= max, do: {:ok, Enum.reverse(acc)}
defp scan(_rest, _acc, n, max) when n >= max, do: {:error, :too_many_tokens}
defp scan("<!--" <> rest, acc, n, max), do: comment(rest, acc, n, max)
...
defp scan("<" <> _rest, _acc, _n, _max), do: {:error, :stray_lt}
```

**Divergence to apply:** `Frontmatter.parse/2` returns `{:error, %Fablebook.Error{type: :canon_invalid, details: %{file, line, key, value, fix}}}` rather than a bare reason atom (see `lib/fablebook/error.ex:63-66` and RESEARCH Code Examples). Keep the `{:ok, %{data, key_lines, body, body_line}}` success shape from the research.

**Test-side analog:** `test/fablebook/html/tokenizer_test.exs` `@rejections` table (lines 14-56) and the source-line guard (lines 148-160) are the template for the hostile table, the 500-line guard, and the "no regex / no forbidden construct" source scan.

---

### `lib/fablebook/canon/entry.ex` (model, transform)

**Analog:** `lib/fablebook/story.ex`

The Story macro is the project's strict, literal-metadata validator: closed key set, duplicate-key rejection, nonempty-string checks, and precise compile errors. `Entry.from_frontmatter/2` should mirror the same validation order but return `%Error{type: :canon_invalid}` at runtime instead of raising.

**Closed option set + allowed values** (lines 13-29):
```elixir
@tiers [:primitive, :pattern, :area, :screen]
@story_option_keys [:subject, :tier, :controls, :waiver]
@scenario_option_keys [:title, :desc, :persona, :job, :twin, :state, :group, :tags]
@state_classes [:happy, :empty, :one, :many, :boundary, :loading, :error, :denied,
                :stale, :long, :intl, :huge]
```

**Literal-value and duplicate checks** (lines 314-341, 399-417):
```elixir
defp validate_scenario_literals!(metadata, env) do
  unless Enum.all?(Keyword.values(metadata), &literal_value?/1),
    do: compile_error!(env, metadata, "use literal values in @scenario metadata")
end

defp duplicate_key(keyword) do
  keyword
  |> Keyword.keys()
  |> Enum.frequencies()
  |> Enum.find_value(fn {key, count} -> if count > 1, do: key end)
end

defp nonempty_string?(value), do: is_binary(value) and String.trim(value) != ""
```

**Waiver shape** (lines 271-281) — reuse for product-override `waiver: {reason: "..."}`:
```elixir
defp validate_waiver!(nil, _env), do: :ok

defp validate_waiver!(%{reason: reason}, env) when is_binary(reason) do
  if nonempty_string?(reason),
    do: :ok,
    else: compile_error!(env, reason, "write a nonempty waiver reason")
end
```

**Divergence:** Entry validation is over string-keyed frontmatter maps, not keyword lists, and it must reject unknown keys/kinds with `file`, `line`, `key`, `value`, `fix`. Use the catalog's `with`-chain error propagation style (`catalog.ex:330-366`) rather than compile errors.

---

### `lib/fablebook/canon/tokens.ex` (service, transform)

**Analogs:** `hosts/operator/storybook/operator_bundle.ex` (JSON decode + schema validation) and `lib/fablebook/bundle/json.ex` (canonical bytes)

**Decode and validate a JSON map** (`operator_bundle.ex:209-218`):
```elixir
defp read_json(path) do
  with {:ok, bytes} <- File.read(path),
       decoded when is_map(decoded) <- :json.decode(bytes) do
    {:ok, decoded}
  else
    _ -> error(:evidence_missing, "Pinned source evidence is unavailable")
  end
rescue
  _ -> error(:evidence_missing, "Pinned source evidence is unavailable")
end
```

**Multi-clause schema validation with `with`** (`operator_bundle.ex:220-246`):
```elixir
defp verified_source(manifest, lock) do
  with true <- manifest["format"] == "fablebook-logistify-source/v2",
       repository when is_binary(repository) <- manifest["repository"],
       ...
       true <- book["clone_url"] == repository <> ".git" do
    {:ok, %{repository: repository, tag: tag, commit: commit, ...}}
  else
    _ -> error(:evidence_missing, "Pinned source manifest does not match the source lock")
  end
end
```

**Canonical sorted-key bytes — reuse, do not rebuild** (`bundle/json.ex:1-19`):
```elixir
defmodule Fablebook.Bundle.JSON do
  @moduledoc false

  @spec encode(term()) :: binary()
  def encode(value) do
    encoded =
      :json.encode(value, fn
        map, encode when is_map(map) ->
          map
          |> Enum.sort_by(fn {key, _value} -> key end)
          |> :json.encode_key_value_list(encode)

        other, encode ->
          :json.encode_value(other, encode)
      end)

    IO.iodata_to_binary(encoded) <> "\n"
  end
end
```

**Color normalization** follows the research example (`tokens.ex` pattern 2) with `srgb` component bounds, `hex` verification within 1/255, and `css` built from `hex` or `rgba(...)`. Alias resolution belongs here: resolve against the merged token map with a visited set and a 16-link cap, retaining the raw alias string plus `resolved`.

---

### `lib/fablebook/canon/scheme.ex` (config, transform)

**Analog:** `lib/fablebook/catalog.ex`

The catalog's declaration normalizers are the right template: `with`-chains, `reduce_while` accumulation, closed-key checks, and duplicate rejection.

**`with`-chain + closed keys** (`catalog.ex:330-366`):
```elixir
defp normalize_book(
       %{id: id, title: title, description: description, path: path} = metadata,
       module
     )
     when is_binary(id) and id != "" and is_binary(title) and is_binary(description) and
            is_binary(path) do
  with :ok <- validate_story_source(modules, otp_app, namespace, module),
       {:ok, pages} <- normalize_pages(Map.get(metadata, :pages, [])),
       {:ok, components} <-
         normalize_component_declarations(Map.get(metadata, :components, [])),
       {:ok, bundle} <- normalize_bundle(Map.get(metadata, :bundle, [])) do
    {:ok, %{...}}
  else
    {:error, :story_not_found} = error -> error
    _ -> {:error, :invalid_attrs}
  end
end
```

**Closed-key declaration validation** (`catalog.ex:474-516`):
```elixir
defp valid_component_keys?(declaration),
  do: Map.keys(declaration) -- [:id, :subject, :tier, :section, :fallback] == []
```

**Duplicate-free list normalization** (`catalog.ex:452-470`):
```elixir
if length(Enum.uniq_by(components, & &1.id)) == length(components),
  do: {:ok, components},
  else: :error
```

Apply the same shape to `fablebook-scheme/v1`: validate `format`, `default`, both scheme keys, identical role key sets, every role path exists, and every role's token type matches its group. Return `:canon_invalid` with a `fix`.

---

### `lib/fablebook/canon/contrast.ex` (utility, transform)

**Analog:** `lib/fablebook/canvas_token.ex` (small pure module) and the WCAG helpers in `hosts/operator/test/operator_host_test.exs:961-992`

**Pure-module shape** (`canvas_token.ex:1-10`):
```elixir
defmodule Fablebook.CanvasToken do
  @moduledoc false

  alias Fablebook.Error

  @salt "fablebook canvas topic"
  @max_age 300
```

**The exact WCAG 2.2 formula already exists in the host test** (`operator_host_test.exs:961-992`) — port it into the module and delete the test-local copy only if the host test is changed in the same PR:
```elixir
defp contrast_ratio(foreground, background) do
  foreground_luminance = relative_luminance(foreground)
  background_luminance = relative_luminance(background)
  brightest = max(foreground_luminance, background_luminance)
  darkest = min(foreground_luminance, background_luminance)

  (brightest + 0.05) / (darkest + 0.05)
end

defp relative_luminance(hex) do
  channels =
    hex
    |> String.trim_leading("#")
    |> String.graphemes()
    |> Enum.chunk_every(2)
    |> Enum.map(fn channel -> String.to_integer(Enum.join(channel), 16) / 255 end)
    |> Enum.map(fn channel ->
      if channel <= 0.04045 do
        channel / 12.92
      else
        :math.pow((channel + 0.055) / 1.055, 2.4)
      end
    end)

  Enum.zip([0.2126, 0.7152, 0.0722], channels)
  |> Enum.reduce(0.0, fn {weight, channel}, luminance -> luminance + weight * channel end)
end
```

`Contrast.check/1` returns `:ok | {:error, %Error{type: :canon_invalid}}`; the eight minimums are a module attribute and the eight pairs come from the merged token set, not a second hard-coded table.

---

### `lib/fablebook/canon/provenance.ex` (service, file-I/O)

**Analogs:** `bin/verify_logistify_source` (bounded reads, SHA-256, expected digest map) and `lib/fablebook/bundle/publish.ex` (component-wise symlink walk)

**Bounded, regular-file-only read with digest** (`verify_logistify_source:100-140`):
```elixir
defp read_source_file(path, name) do
  case File.lstat(path) do
    {:ok, %{type: :regular, size: size}} when size > 0 and size <= @max_source_bytes ->
      case File.read(path) do
        {:ok, bytes} when byte_size(bytes) == size ->
          {:ok, %{name: name, size: size, digest: sha256(bytes)}}
        ...
      end

    {:ok, %{type: :regular, size: 0}} ->
      {:error, "source file is empty: #{name}"}

    {:ok, _stat} ->
      {:error, "source entry is not a regular file: #{name}"}

    {:error, :enoent} ->
      {:error, "required source file is missing: #{name}"}
  end
end
```

**Symlink-rejecting component walk** (`publish.ex:200-211`):
```elixir
defp inspect_components(_current, []), do: :ok

defp inspect_components(current, [component | rest]) do
  path = Path.join(current, component)

  case File.lstat(path) do
    {:ok, %{type: :directory}} -> inspect_components(path, rest)
    {:ok, %{type: :symlink}} -> :symlink
    {:error, :enoent} -> :ok
    _ -> :error
  end
end
```

Use `Path.safe_relative/2` for the declared `canon:` roots and provenance paths, then the `lstat` walk; `File.realpath/1` is absent in Elixir 1.20.4 (RESEARCH). Runtime reads only checked-in files; `.cache/` belongs exclusively to `bin/verify_canon --check-source`.

---

### `lib/fablebook/canon/layers.ex` (service, transform)

**Analog:** `lib/fablebook/catalog.ex` merge/accumulate patterns

**Deterministic accumulation with `reduce_while` and reverse** (`catalog.ex:527-547`):
```elixir
declarations
|> Enum.with_index()
|> Enum.reduce_while({:ok, []}, fn {declaration, index}, {:ok, acc} ->
  case build_component(declaration, index, story_by_subject, reader) do
    {:ok, component} -> {:cont, {:ok, [component | acc]}}
    {:error, reason} -> {:halt, {:error, reason}}
  end
end)
|> case do
  {:ok, components} -> {:ok, components |> Enum.reverse() |> ...}
  error -> error
end
```

**Duplicate detection** (`catalog.ex:875-889`) — the model for detecting the same id/token path in both layers:
```elixir
story_collision =
  stories
  |> Enum.group_by(& &1.id, & &1.module)
  |> Enum.find(fn {_id, modules} -> length(modules) > 1 end)
```

`Layers.merge/2` takes brand then product, replaces on the same id or token path, requires a Markdown `waiver.reason` or a `product/waivers.json` token entry, and never supports deletion. Lists are replaced, not appended. Waiver shape validation copies `story.ex:271-281`.

---

### `lib/fablebook/canon.ex` (service, facade, file-I/O)

**Analogs:** `lib/fablebook/bundle.ex` (documented facade) and `lib/fablebook/catalog.ex` (`load/2`)

**Facade `moduledoc` explains the contract, not the implementation** (`bundle.ex:1-18`):
```elixir
defmodule Fablebook.Bundle do
  @moduledoc """
  Behaviour a host implements to add its own evidence to a Scenario bundle.
  ...
  """
```

**Public load boundary with a `with` chain** (`catalog.ex:81-90`):
```elixir
@doc "Builds a Catalog at an observable application boundary."
@spec load(module(), String.t()) :: {:ok, catalog()} | {:error, Error.t()}
def load(book_module, source) when source in ["compile", "reload", "bundle"] do
  build_id = opaque_build_id()

  Telemetry.span([:fablebook, :catalog, :build], %{build_id: build_id, source: source}, fn ->
    result = build(book_module)
    {result, stop_metadata(result, build_id, source)}
  end)
end
```

`Fablebook.Canon.load/1` is the single filesystem boundary. It should not emit telemetry (the reload test pins the catalog stop keys) and should return `{:ok, %Fablebook.Canon{}} | {:error, %Error{}}`. Define `%Fablebook.Canon{}` with the resolved entries, merged tokens, scheme, contrast report, provenance and `digests` map used by `Catalog.membership/1`.

---

### `lib/fablebook/catalog.ex` (modify — service, pipeline)

**Analog:** itself. Apply the exact seams from RESEARCH `Exact Code Seams and Test Pins` (lines 940-952).

**Build pipeline — add `load_canon/1` after `normalize_book/2`** (current lines 116-129):
```elixir
defp build_raw(book_module, reader) do
  with {:ok, declaration} <- book_declaration(book_module),
       {:ok, book} <- normalize_book(declaration, book_module),
       {:ok, modules} <- story_modules(book, book_module),
       {:ok, stories} <- build_stories(modules, book),
       :ok <- ensure_unique_ids(stories),
       {:ok, components} <- build_components(book.components, stories, reader) do
    {:ok, %{book: book, pages: book.pages, stories: stories, components: components}}
  else
    false -> {:error, :invalid_attrs}
    {:error, reason} -> {:error, reason}
    _ -> {:error, :invalid_attrs}
  end
end
```

Required edits:
- Add `{:ok, canon} <- load_canon(book.canon)` after `normalize_book/2` and `canon: canon` to the returned map.
- Add `defp normalize_build_result({:error, %Error{} = error}), do: {:error, error}` **before** the catch-all at line 189, otherwise `:canon_invalid` is swallowed as `:invalid_scenario`.
- Extend `normalize_book/2` (lines 330-366) with `normalize_canon/1` (nil; keyword/map with exactly `:brand`/`:product`, nonempty relative paths, no absolute/`..`/`.`/NUL) and include `canon: canon` in the returned book.
- Extend `membership/1` (lines 218-238) to merge canon digests with a `"canon:"` prefix and widen the spec to `%{(module() | String.t()) => binary()}`.
- Do **not** change `stop_metadata/3` (lines 198-210): the host reload test pins the exact key set (`catalog_reload_test.exs:861-884`).
- `@type catalog` (line 56) gains `canon: Fablebook.Canon.t() | nil`.

**Membership digest primitive already exists** (lines 699-708):
```elixir
defp module_fingerprint(module) do
  case :code.which(module) do
    path when is_list(path) and path != [] ->
      with {:ok, beam} <- File.read(List.to_string(path)),
           do: {:ok, :crypto.hash(:sha256, beam)}

    _in_memory_module ->
      in_memory_module_fingerprint(module)
  end
end
```

---

### `hosts/operator/storybook/dispatch_board.ex` (component + story, request-response)

**Analog:** `hosts/operator/storybook/phase12_controls_demo.ex`

This is the exact pattern: one file with a `use Phoenix.Component` function component and a `use Fablebook.Story` Story whose `@scenario` passes literal attrs.

**Component** (lines 1-24):
```elixir
defmodule OperatorHost.Book.ScenarioControlsComponent do
  use Phoenix.Component

  attr(:enabled, :boolean, required: true)
  attr(:attempts, :integer, required: true)
  ...
  def render(assigns) do
    ~H"""
    <article data-controls-demo>
      <h2>{@title}</h2>
      ...
    </article>
    """
  end
end
```

**Story declaration and literal Scenario** (lines 26-58):
```elixir
defmodule OperatorHost.Book.ScenarioControls do
  use Fablebook.Story,
    subject: &OperatorHost.Book.ScenarioControlsComponent.render/1,
    tier: :screen,
    controls: %{...}

  @scenario title: "Controls demonstration",
            desc: "A compiled Scenario with every approved control type."
  def primary do
    %{
      attrs: %{
        enabled: true,
        ...
      }
    }
  end
end
```

For the board, use `subject: &OperatorHost.Components.DispatchBoard.board/1`, `tier: :screen`, and:
```elixir
@scenario title: "The dispatch board",
          desc: "Five shipments on one aligned board in light, two rows selected and the bulk bar raised.",
          persona: "persona-dispatcher",
          job: "job-dispatcher",
          group: "Board",
          state: :happy,
          tags: ["case-console-board"]
def dispatch_board do
  %{attrs: %{rows: rows(), selected_ids: [...], scheme: "light", case_id: "case-console-board"}}
end
```

Keep the component's markup to `class`/`data-*` only, inert `<button type="button">`, and `aria-selected` on rows. The Story macro already accepts every field (`lib/fablebook/story.ex:15`, `:16-29`) — no Story change.

---

### `hosts/operator/storybook/operator_book.ex` (modify — config, declaration)

**Analog:** itself.

**Current Book declaration** (lines 4-24):
```elixir
def __fablebook_book__ do
  %{
    id: "operator",
    title: "Logistify operator console",
    description: "...",
    path: "/admin/dev/fablebook",
    components: [
      %{
        id: "dispatcher_screen",
        subject: %{module: Fablebook.Render, function: :operator_content, arity: 1},
        tier: :screen,
        section: "Dispatcher"
      }
    ],
    otp_app: :operator_host,
    namespace: OperatorHost.Book,
    story_modules: :discover,
    bundle: [module: OperatorHost.Bundle]
  }
end
```

Add:
```elixir
canon: [brand: "design/brand", product: "design/product"],
```
and the `dispatch_board` component declaration:
```elixir
%{
  id: "dispatch_board",
  subject: %{module: OperatorHost.Components.DispatchBoard, function: :board, arity: 1},
  tier: :screen,
  section: "Board"
}
```
The component declaration's `{module, function}` must exactly match the Story subject so `build_components/3` (`catalog.ex:518-577`) associates them. Coordinate ownership: RESEARCH recommends Plan 4 owns this file entirely.

---

### `hosts/operator/priv/static/assets/app.css` (modify — config, static)

**Analog:** itself.

**Existing `@font-face` block** (lines 10-16):
```css
@font-face {
  font-family: "Schibsted Grotesk";
  src: url("/assets/fonts/SchibstedGrotesk-Variable.ttf") format("truetype");
  font-style: normal;
  font-weight: 400 900;
  font-display: swap;
}
```

**Where the catalog CSS test stops scanning** (line 118):
```css
.operator-preview {
```

Append all board CSS **after** the `.operator-preview` block and its media queries (after line 249). The catalog CSS test slices at `.operator-preview {` and applies a 13/14/16/20/24px size whitelist and 400/600 weight whitelist (`operator_host_test.exs:287-305`), so board values (12px labels, 28px title, 700 wordmark) fail if placed before it. New `@font-face` rules may sit near line 10 because the test strips `@font-face` blocks before scanning (`operator_host_test.exs:291`). Use `@container lx-board (...)` for responsiveness, never `@media (max-width: ...)`, and never `--fb-*`.

---

### `test/support/fablebook/canon_generators.ex` (test support)

**Analog:** `test/support/fablebook/html_generators.ex`

**Structure** (lines 1-20):
```elixir
defmodule Fablebook.Test.HTMLGenerators do
  @moduledoc false

  import StreamData

  @containers ~w(div section article span em strong)
  @voids ~w(br hr img input)
  ...

  def fragment, do: list_of(tree_node(), max_length: 4) |> map(&render_all/1)

  def void_elements, do: @voids
```

Mirror it as `Fablebook.Test.CanonGenerators`: an independent generator for valid frontmatter documents, a reference encoder (so round-trip is property-testable), and a hostile table of rejected constructs. Keep it `@moduledoc false` and dependency-free beyond `StreamData`.

---

### `test/support/fablebook/canon_fixtures.ex` (test support)

**Analog:** `test/support/fablebook/catalog_fixtures.ex`

**Fixture Book shape** (lines 46-60, 86-98):
```elixir
defmodule Fablebook.CatalogFixtures.DiscoveredBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "catalog_fixture",
      title: "Catalog fixture",
      description: "Compiled namespace discovery fixture.",
      path: "/admin/dev/fablebook",
      otp_app: :fablebook,
      namespace: __MODULE__,
      story_modules: :discover
    }
  end
end
```

Add a fixture Book whose `canon:` points at `test/fixtures/canon/brand` and `test/fixtures/canon/product`. Root tests must build this fixture, never `OperatorHost.Book` (Pitfall 4: `Canon.load/1` resolves against `File.cwd!()`).

---

### `test/fablebook/canon/frontmatter_test.exs` (test)

**Analog:** `test/fablebook/html/tokenizer_test.exs`

**Hostile table driven into generated tests** (lines 14-56):
```elixir
@rejections [
  {"a bare less-than in text", "stray_lt_in_text", "a < b", :stray_lt},
  ...
]

for {what, mutant, input, reason} <- @rejections do
  test "fails closed on #{what} (kills mutant #{mutant})" do
    assert Tokenizer.tokenize(unquote(input)) == {:error, unquote(reason)}
  end
end
```

**Property + oracle** (lines 121-133):
```elixir
property "agrees with the lazy_html oracle on generated balanced markup" do
  check all(markup <- HTMLGenerators.fragment(), max_runs: 100) do
    assert {:ok, tokens} = Tokenizer.tokenize(markup)
    assert fold(tokens) == oracle(markup)
  end
end
```

**Source-line / source-scan guard** (lines 148-160):
```elixir
test "the tokenizer source uses no regular expression and spells no style element" do
  code =
    @source
    |> File.read!()
    |> String.split("\n")
    |> Enum.reject(&String.starts_with?(String.trim_leading(&1), "#"))
    |> Enum.join("\n")

  refute code =~ "Regex"
  refute code =~ "~r"
  refute code =~ ":re."
end
```

For `frontmatter_test.exs`, the hostile table asserts the exact `%Error{type: :canon_invalid, details: %{file, line, key, value, fix}}` fields and a nonempty `fix`; add the 500-line guard over the non-comment/non-blank lines. The other canon tests reuse this structure with a smaller `@rejections` table per module.

---

### `test/fablebook/canon/catalog_integration_test.exs` (test, integration)

**Analog:** `test/fablebook/catalog_test.exs`

**Catalog build + membership assertions** (lines 9-35):
```elixir
test "namespace discovery derives full relative Story IDs and keeps repeated Scenario names distinct" do
  assert {:ok, catalog} = Catalog.build(CatalogFixtures.DiscoveredBook)
  ...
  assert {:ok, first_membership} = Catalog.membership(CatalogFixtures.DiscoveredBook)

  assert Map.keys(first_membership) |> Enum.sort() ==
           [CatalogFixtures.DiscoveredBook | Enum.map(catalog.stories, & &1.module)]
           |> Enum.sort()
end
```

**Typed-error assertion** (lines 96-99):
```elixir
assert {:error, %Error{type: :invalid_scenario, details: %{kind: :story, id: "foo_bar"}}} =
         Catalog.build(CatalogFixtures.CollisionBook)
```

Add: `canon` is `nil` for canon-less fixture Books; a malformed canon file surfaces `:canon_invalid` (not `:invalid_scenario`) through `Catalog.build/1`; `membership/1` includes `"canon:"`-prefixed digests and changes when a canon file changes.

---

### `hosts/operator/test/dispatch_board_test.exs` (test, host)

**Analog:** `hosts/operator/test/operator_host_test.exs`

**Opening-Canvas assertion** (lines 93-120):
```elixir
test "the UI catalog opens the first Scenario beside its sidebar tree" do
  conn = get(build_conn(), @root)
  body = html_response(conn, 200)

  assert body =~ "Dispatcher recovery"
  assert body =~ "aria-label=\"Scenarios in Dispatcher recovery\""
  assert body =~ "src=\"#{@scenario}\""
end
```

**Structural CSS + source-scan test shape** (lines 221-356, especially 287-305):
```elixir
catalog_css =
  css
  |> String.split(".operator-preview {", parts: 2)
  |> hd()
  |> then(&Regex.replace(~r/@font-face\s*\{[^}]*\}/s, &1, ""))
  ...
  assert Enum.all?(sizes, &(&1 in ["13px", "14px", "16px", "20px", "24px"]))
  assert Enum.all?(weights, &(&1 in ["400", "600"]))
```

**CSS parsing helpers to copy** (lines 931-993): `css_declarations/3`, `css_declaration/3`, `css_hex_color/1`, `contrast_ratio/2`, `relative_luminance/1`.

For the board test, extract the `.lx-board` fragment and assert: five rows in source order, exact copy, `aria-selected` counts (2 true / 3 false), `data-case-id`, `data-scheme`, no `style=`, no `phx-`, no Signal hex, the notice copy, and the four chip contrast pairs. The board module source scan lives here (the library `style_attr_test` does not scan `hosts/`).

---

### `hosts/operator/test/operator_host_test.exs` and `catalog_ui_test.exs` (modify pins)

**Analog:** themselves. The board sorts first and changes the opening Canvas.

- `operator_host_test.exs:108` `aria-label="Scenarios in Dispatcher recovery"` → `Scenarios in Dispatch board`.
- `operator_host_test.exs:116` and `:553` `src="#{@scenario}"` → board canvas for the opening/default routes.
- `catalog_ui_test.exs:286,289` `scenario-option-group Exceptions` → `Board` for the opening view; the sidebar still lists `Exceptions`.
- `catalog_ui_test.exs:293` and `:379` → board canvas; keep `:380` (explicit `?scenario=failed_shipment`) unchanged.
- `bin/verify_operator_host_prod:59` exact ID pin → prepend `dispatch_board/dispatch_board`.
- `bin/verify_operator_host:7-8` suite list → add `dispatch_board` and `canon`.

Do not touch `test/contract/**` or `test/planning/**` in the implementation PR (ADR 0021; `test/planning/contract_rule_test.exs` enforces it).

---

### `bin/verify_canon` (new — utility, CLI)

**Analog:** `bin/verify_logistify_source`

**Module attrs, `main/1` dispatch, report/halt** (lines 1-79):
```elixir
#!/usr/bin/env elixir

defmodule Fablebook.LogistifySourceVerifier do
  @moduledoc false

  @repo_root Path.expand("..", __DIR__)
  @brand_cache Path.join([@repo_root, ".cache", "brand_sources", "logistify-brand"])
  @max_source_bytes 2_000_000
  ...

  def main do
    case System.argv() do
      ["--check-original", directory] -> report(check_original(directory))
      ["--check-pinned"] -> report(check_pinned())
      ["--self-test"] -> self_test()
      _ ->
        IO.puts(:stderr, "Usage: ...")
        System.halt(2)
    end
  end

  defp report({:ok, message}) do
    IO.puts(message)
    System.halt(0)
  end

  defp report({:error, message}) do
    IO.puts(:stderr, message)
    System.halt(1)
  end
```

For `bin/verify_canon`, modes are `--check-source`, `--check-canon`, `--self-test`; `--check-source` reads `.cache/brand_sources/logistify-brand` only when present and at commit `6189eb2f013496644ece948f287d69a6695c1156`, otherwise prints `not-run` (never `pass`) and exits 0. The error renderer prints the structured `file`/`line`/`key`/`value`/`fix` fields from `%Error{type: :canon_invalid}`.

---

### `test/contract/canon_source_test.exs` (new, separate PR — test, contract)

**Analog:** `test/contract/style_attr_test.exs` + `test/contract/banned_calls_test.exs`

**Source-scan helper** (`style_attr_test.exs:40-47`):
```elixir
defp scan(paths, patterns) do
  regexes = Enum.map(patterns, fn {pattern, _} -> Regex.compile!(pattern) end)

  for path <- paths -- @vendored,
      {line, n} <- path |> File.read!() |> String.split("\n") |> Enum.with_index(1),
      Enum.any?(regexes, &Regex.match?(&1, line)),
      do: "#{path}:#{n}"
end
```

**Banned-term pattern list** (`banned_calls_test.exs:14-43`) — reuse the list style for `lib/fablebook/canon/**`: no `.cache`, `brand_sources`, `File.write`, `File.rm`, `File.cp`, `File.mkdir`, `File.rename`, `String.to_atom`, `binary_to_atom`. Add the parser line-count guard and the board's no-`--fb-*`/no-Signal/no-`style=` scans here. This file must land in its own PR (phase rule, stricter than ADR 0021).

---

### `docs/adr/0012-*.md` and `docs/adr/0020-*.md` (modify — docs)

**Analog:** existing amendment sections.

`docs/adr/0012-*.md` already has `## Amendments (grilling, 2026-10-28)`; append a dated Phase 27 amendment recording: separate `product/journeys/<id>.md` files (superseding the 2026-10-28 journey amendment), the DTCG token profile and `fablebook-scheme/v1`, the `*.resolver.json` naming, and the contrast-annotation deviation. `docs/adr/0020-*.md` has `## Amendment (Phase 26 host consumption, 2026-12-20)`; add the Phase 27 one-Book/two-Sections topology and later three-Book split. `test/contract/docs_drift_test.exs:74-78` pins the Phase 26 amendment string, so preserve it exactly.

---

## Shared Patterns

### Error contract
**Source:** `lib/fablebook/error.ex:9-66`
**Apply to:** every canon module, `Catalog`, `bin/verify_canon`

```elixir
@types [
  :story_not_found, :scenario_not_found, :invalid_scenario, :invalid_attrs,
  :render_failed, :render_timeout, :render_memory_exceeded, :cast_failed,
  :state_too_large, :invalid_canvas_token, :path_rejected, :unsupported_subject,
  :canon_invalid, :broken_citation, :invalid_token_set, :evidence_missing,
  :evidence_stale, :budget_exceeded, :manifest_drift
]

def new(type, message, details)
    when type in @types and is_binary(message) and is_map(details) do
  %__MODULE__{type: type, message: message, details: details}
end
```
`:canon_invalid` and `:invalid_token_set` already exist; do not add a type (`test/fablebook/error_test.exs:183-204` pins the closed set).

### Path safety
**Source:** `lib/fablebook/bundle/publish.ex:189-211`, `lib/fablebook/catalog.ex:298-310`
**Apply to:** `Canon.load/1`, `Provenance.load/2`, `Catalog.normalize_canon/1`

Reject absolute paths, `..`, `.`, and NUL; then walk components with `File.lstat`, rejecting `:symlink`. `File.realpath/1` does not exist in Elixir 1.20.4.

### SHA-256 digests
**Source:** `lib/fablebook/catalog.ex:699-708`, `lib/fablebook/bundle/builder.ex:63`
**Apply to:** provenance file hashes, canon membership digests

```elixir
:ok -> {:ok, :crypto.hash(:sha256, bytes)}
```
Provenance uses `Base.encode16(..., case: :lower)` for the checked-in hex; membership keeps the raw 32-byte digest.

### Deterministic sorted-key JSON
**Source:** `lib/fablebook/bundle/json.ex:1-19`
**Apply to:** `$extensions` canonical bytes and any canonical token output

Reuse `Fablebook.Bundle.JSON.encode/1`; do not add a second encoder.

### Bounded hostile input
**Source:** `lib/fablebook/html/tokenizer.ex:4-5, 37-45`
**Apply to:** `Frontmatter.parse/2`, `Tokens.load/2`, `Scheme.load/2`

Caps as module attributes; validate UTF-8 and reject NUL before scanning; reject rather than guess.

### No atoms from input
**Source:** `test/contract/banned_calls_test.exs:14-43`, `lib/fablebook/catalog.ex:321-328`
**Apply to:** every canon parser/reader

String keys only; no `String.to_atom`, `List.to_atom`, `binary_to_atom`. The existing `Fablebook.Credo.BannedCalls` check covers `lib/`.

### Test pins and recorded outputs
**Source:** `hosts/operator/test/catalog_reload_test.exs:861-884`, `hosts/operator/test/fixtures/manifest/*`
**Apply to:** Catalog integration and host verification

The stop-metadata key set is pinned exactly; do not add a `canon` key. Manifest fixtures are recorded outputs: regenerate with `MIX_ENV=dev mix fablebook.manifest`, assert with `mix fablebook.manifest --check`, and use a `Recorded-Output-Change:` trailer.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `hosts/operator/design/**` | data (canon) | file-I/O | The `design/` tree does not exist yet; it is authored data, not code. Use the CONTEXT file inventory and RESEARCH `Exact Source Facts` (hashes, token paths, statuses) rather than a code analog. |
| `hosts/operator/design/provenance.json` | data | file-I/O | New `fablebook-canon-provenance/v1` data file; shape is an authored choice (RESEARCH A13). Loader pattern comes from `provenance.ex`. |
| `test/fixtures/canon/**` | fixture data | file-I/O | New fixture tree; model the Book wiring on `catalog_fixtures.ex` and the file contents on the host canon inventory. |
| `hosts/operator/priv/static/assets/fonts/**` | data (assets) | static | Byte-for-byte copied assets; no code pattern. Provenance hashes come from RESEARCH `Exact Source Facts`. |

## Metadata

**Analog search scope:** `lib/fablebook/**`, `test/**`, `hosts/operator/{storybook,test,priv,config}/**`, `bin/**`, `docs/adr/**`
**Files scanned:** ~45 (read in full or targeted sections)
**Pattern extraction date:** 2026-12-20
**Tracked-source check:** every named analog verified with `git ls-files` (all tracked; no `.gsd/capabilities` or install mirrors named)
