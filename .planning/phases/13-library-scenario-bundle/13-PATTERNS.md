# Phase 13: Library Scenario Bundle - Pattern Map

**Mapped:** 2026-12-04
**Files analyzed:** 30 classification rows covering about 40 new, modified or deleted files (new test files are grouped into rows)
**Analogs found:** 26 rows with an exact or role-match analog, 4 with a partial analog and 0 with none (30 of 30 rows mapped). Five concerns inside those files have no in-repo analog and are listed under "No Analog Found".
**Tracked-source gate:** every analog path below was checked with `git ls-files` (26 paths, all tracked). No path under `_build/` or `deps/` is named as an analog. Third-party API facts (lazy_html) cite the Hex package, not its local build mirror.

Scope reminder (CONTEXT.md): LLM-01, LLM-02, LLM-04, SEC-04 only. Delivery order is fixed by ADR 0021 and the research PR split (PR-A definition and dependency, PR-B additive `lib/`, PR-C builder, task, host layering, goldens). The v0.8 golden `hosts/operator/test/fixtures/bundles/failed_shipment.md` and the existing host tests stay byte-identical.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/fablebook/html/tokenizer.ex` (new, PR-B) | utility (parser) | transform | `lib/fablebook/controls/cast.ex` and `lib/fablebook/url_state.ex` for bounded, fail-closed binary handling; `hosts/operator/storybook/operator_bundle.ex:426-487` for the regex scanner it replaces | partial (no tokenizer exists) |
| `lib/fablebook/bundle/markup.ex` (new, PR-B) | utility (policy) | transform | `hosts/operator/storybook/operator_bundle.ex:25-26,173-191,426-497` | exact (port) |
| `lib/fablebook/bundle/redact.ex` (new, PR-B) | utility (pure rules) | transform | `lib/fablebook/manifest.ex:460-524` (recursive leaf walker) + `hosts/operator/storybook/operator_bundle.ex:27-31,423-424` (rule shape) | role-match |
| `lib/fablebook/bundle/publish.ex` (new, PR-B) | service | file-I/O | `hosts/operator/storybook/operator_bundle.ex:596-844` (containment, stage, rename) + `lib/fablebook/manifest.ex:551-575` | exact (port + parameterize) |
| `lib/fablebook/bundle/json.ex` (new, PR-B) | utility | transform | `hosts/operator/storybook/operator_bundle.ex:848-863` (`stable_json`, `digest`); alt `lib/fablebook/manifest.ex:1-17,530` | exact (port) |
| `lib/fablebook/bundle/markdown.ex` (new, PR-B) | utility | transform | `hosts/operator/storybook/operator_bundle.ex:499-594` | exact for operator bytes; generic rendering is new design |
| `lib/fablebook/bundle/contract.ex` (new, PR-C) | service | transform (reflection) | `lib/fablebook/render.ex:184-201,445-467` + `lib/fablebook/manifest.ex:345-461` | exact (generalize) |
| `lib/fablebook/bundle/builder.ex` (new, PR-C) | service | request-response pipeline | `hosts/operator/storybook/operator_bundle.ex:33-170` (`generate`, `do_build_artifacts`) | exact (generalize) |
| `lib/fablebook/bundle.ex` (new, PR-C) | behaviour (public) | config | `lib/fablebook/error.ex` and `lib/fablebook/catalog.ex` for public `@moduledoc`/`@spec` style; `lib/fablebook/placeholder.ex` for `@behaviour`/`@impl` consumer shape | partial (first behaviour in `lib/`) |
| `lib/mix/tasks/fablebook.bundle.ex` (new, PR-C) | task (public) | request-response + file-I/O | `lib/mix/tasks/compile.fablebook.ex`; `hosts/operator/storybook/mix/tasks/fablebook.bundle.ex` (the file being deleted) | role-match |
| `lib/fablebook/catalog.ex` (modify `normalize_book/2`, PR-C) | model | transform | `lib/fablebook/catalog.ex:330-364` itself (`pages`, `components` normalization) | exact |
| `.credo.exs` (modify, PR-C) | config | n/a | `.credo.exs:14` (router `MixEnv` exclusion) | exact |
| `hosts/operator/storybook/operator_bundle.ex` (modify, PR-C) | service (host layer) | request-response | itself (lines 33-55, 107-170, 225-424 stay; 173-191, 426-497, 596-863 move to lib) | exact |
| `hosts/operator/storybook/mix/tasks/fablebook.bundle.ex` (delete, PR-C) | task | n/a | n/a (deleted; duplicate module name will not compile) | n/a |
| `hosts/operator/storybook/operator_book.ex` (modify, PR-C) | config (Book declaration) | n/a | `hosts/operator/storybook/operator_book.ex:5-26` | exact |
| `test/fablebook/html/tokenizer_test.exs` (new, PR-B) | test | oracle property + table | `test/fablebook/controls/security_boundary_test.exs:1-60`; `test/fablebook/controls/cast_test.exs:88-100`; `test/contract/ci_shape_test.exs:143-153` | role-match |
| `test/fablebook/bundle/{markup,redact,publish,builder,contract,task}_test.exs` (new) | test | property, table, filesystem | same three analogs plus `test/contract/tarball_test.exs:11-12,71-77` (`:tmp_dir`, built-at-runtime fixtures) | role-match |
| `test/support/` StreamData generator helper (new) | test support | transform | `test/support/fablebook/catalog_fixtures.ex` (compiled test fixtures) + `security_boundary_test.exs:462-471` (generator shape) | partial |
| `test/support/fablebook/` bundle fixture Books (new, for ambiguity and non-Scenario cases) | test support | n/a | `test/support/fablebook/catalog_fixtures.ex:46-70,87-112` | exact |
| `hosts/operator/test/generic_bundle_test.exs` (new, PR-C) | test | golden | `hosts/operator/test/bundle_test.exs:91-131,543-571` | exact |
| `hosts/operator/test/fixtures/bundles/bulk_reassignment.{md,json}` (new, PR-C) | golden | n/a | `hosts/operator/test/fixtures/bundles/failed_shipment.md` | exact |
| `hosts/operator/test/bundle_test.exs` (modify, PR-A: delete sibling-rejection assertion only) | test (contract) | n/a | `hosts/operator/test/bundle_test.exs:231-239` | exact |
| `test/contract/prod_guard_test.exs` (modify, PR-A: add prod-absence refutation) | test (contract) | script probe | `test/contract/prod_guard_test.exs:15-27` (the `mix!(env, ["run", "-e", ...])` probe) | exact |
| `mix.exs`, `mix.lock`, `mix.floor.lock` (modify, PR-A) | config | n/a | Phase 12 commit `de4492f` (`mix.exs:52-53`, both locks) | exact |
| `bin/verify_root_dependency_boundary` (modify, PR-A) | script (policy) | n/a | itself, `bin/verify_root_dependency_boundary:12-60` | exact |
| `test/support/sweep_evidence.ex` (modify, PR-A) | test support | n/a | itself, `test/support/sweep_evidence.ex:23-26,365-404` | exact |
| `docs/adr/0030-*.md` (new), `docs/adr/README.md` row, `docs/adr/0018-dependency-budget.md` amendment (PR-A) | docs | n/a | `docs/adr/0029-security-property-and-mutation-test-dependencies.md`; ADR 0018 "Amendments" section | exact |
| `.github/workflows/ci.yml` the two host `run: mix test test/{bundle_test,...}.exs` lines (modify, PR-C; resolve by that text, at plan time lines 46 and 88) | config | n/a | the same two lines | exact |
| `test/mutation_floor.exs` (modify, PR-C, after first measured score) | test runner | batch | `test/mutation_floor.exs:77-80` | exact |
| `hosts/operator/README.md` (modify, PR-C, line ~100) | docs | n/a | `hosts/operator/README.md:98-104` | exact |

## Pattern Assignments

### `lib/fablebook/html/tokenizer.ex` (utility, transform) — PR-B

**Analog:** no tokenizer exists in tree. Take the *style* from `lib/fablebook/controls/cast.ex` and `lib/fablebook/url_state.ex`; take the *behavior to replace* from the v0.8 regex scanner.

**Module shell and caps** (`lib/fablebook/controls/cast.ex:1-9`):
```elixir
defmodule Fablebook.Controls.Cast do
  @moduledoc false

  alias Fablebook.Error

  @max_string_bytes 512
  @max_numeric_bytes 64
  @max_options 32
```
Copy: `@moduledoc false`, caps as module attributes (`@max_bytes 131_072`, `@max_depth`/token cap), one private error constructor.

**Bounded, fail-closed guard chain** (`lib/fablebook/url_state.ex:39-50`):
```elixir
  def decode_overrides(payload, controls) when is_binary(payload) and is_list(controls) do
    with true <- byte_size(payload) <= @max_overrides_bytes,
         true <- String.valid?(payload),
         {:ok, params} <- decode_query(payload, []),
         {:ok, overrides} <- cast_params(params, controls) do
      {:ok, overrides}
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
```
Copy: check byte cap and `String.valid?/1` first, collapse every failure into one closed result. The tokenizer's contract is `{:ok, tokens} | {:error, reason}` with an atom/tuple `reason` (CONTEXT), so keep the same `with ... else _ ->` shape but return the reason, and let `Bundle.Markup` map it to `Error.new(:render_failed, ...)`.

**What the tokenizer replaces** (v0.8 regex scanner, `hosts/operator/storybook/operator_bundle.ex:426-436,463-475`):
```elixir
  defp validate_markup(markup) do
    forbidden = Regex.match?(~r/<!|javascript:|data:text\/html|\son[a-z]+\s*=/i, markup)
    tokens = Regex.split(~r/(<[^>]*>)/, markup, include_captures: true, trim: true)
  ...
  defp parse_tag(token) do
    case Regex.run(~r{\A<(/?)([a-z][a-z0-9-]*)(.*?)>\z}s, token) do
```
Do not copy the regexes. `(<[^>]*>)` mis-splits a `>` inside a quoted attribute value, which is the LLM-04 reason for the vendored tokenizer. The new module is binary-pattern only (CONTEXT: "no regex"). A source-scan test asserting no `Regex`/`~r` in the file belongs to the tokenizer test (research Validation map).

**Neighbor to leave alone:** `lib/fablebook/rules.ex:20-25,403-470` is a second, regex-based HTML scanner (`@tag_token`, `@opening_tag`, `@attribute`, `visible_text/1`). It is not an analog to copy. CONTEXT says later requirements (CANON-07, CORE-14, UX-07) may reuse the tokenizer; do not touch `rules.ex` in this phase and do not let `Tokenizer` call into `Rules`, `Markup` or `Redact` (research Pitfall 9: `xref graph --label compile-connected --fail-above 0` runs in `mix ci`).

**Oracle usage (test only)** (lazy_html 0.1.16 `LazyHTML.from_fragment/1` and `LazyHTML.to_tree/2`, documented in the package; returns `{tag, attrs, children}`, `{:comment, text}` and strings):
```elixir
{:ok, tokens} = Fablebook.HTML.Tokenizer.tokenize(markup)
tree = markup |> LazyHTML.from_fragment() |> LazyHTML.to_tree()
```
lazy_html decodes entities and the tokenizer never does, so generators must avoid entity references (research "Oracle comparison"). Comparison must normalize tokens into the same nested tuple shape.

**Parity facts the tokenizer plus `Markup` must reproduce** (golden `hosts/operator/test/fixtures/bundles/failed_shipment.md`, "Rendered markup" block):
- Interior text whitespace is preserved verbatim, for example `<span class="illustrative-action">\n          Illustrative: Reassign\n        </span>` and the `<footer ...>\n    The Logistify name ... \n  </footer>` block.
- Only whitespace-only gaps between tags are removed (v0.8 `Regex.replace(~r/>[\t\n\r ]+</, &1, "><")` at `operator_bundle.ex:179`), after `\r\n` and `\r` become `\n` (lines 176-177), and the whole string is trimmed (line 180).
- Attribute order and quoting are the HEEx-rendered ones (`class` before `data-screen`, double quotes).

---

### `lib/fablebook/bundle/markup.ex` (utility, transform) — PR-B

**Analog:** `hosts/operator/storybook/operator_bundle.ex` — port the policy, swap the engine.

**Policy constants** (`operator_bundle.ex:25-26`):
```elixir
  @allowed_tags ~w(div main article header p h1 dl dt dd section h2 span footer)
  @allowed_attributes ~w(aria-label class data-screen role)
```
These become the guaranteed subset of a wider generic default allowlist (research Pitfall 5, Open Question 2). The generic list must be a strict superset and a test must pin both lists, so operator output cannot change.

**Entry and error shape** (`operator_bundle.ex:173-191`):
```elixir
  def sanitize_markup(markup) when is_binary(markup) and byte_size(markup) <= 131_072 do
    markup =
      markup
      |> String.replace("\r\n", "\n")
      |> String.replace("\r", "\n")
      |> drop_runtime_attributes()
      |> then(&Regex.replace(~r/>[\t\n\r ]+</, &1, "><"))
      |> String.trim()

    with :ok <- validate_markup(markup) do
      {:ok, markup}
    else
      _ -> error(:render_failed, "Rendered markup contains unsupported content")
    end
  rescue
    _ -> error(:render_failed, "Rendered markup is invalid")
  end

  def sanitize_markup(_markup), do: error(:render_failed, "Rendered markup is invalid")
```
Keep the 131_072-byte cap, the `:render_failed` type and both messages. The host delegate `OperatorHost.Bundle.sanitize_markup/1` must keep returning `{:ok, markup} | {:error, %Fablebook.Error{type: :render_failed}}` (called directly at `hosts/operator/test/bundle_test.exs:488-490`).

**Runtime-attribute stripping to reproduce at token level** (`operator_bundle.ex:489-497`): drops `id`, `data-phx-*`, and `(data-)?csrf[_-]?token`, `session[_-]?(id|token)` attributes. Add the research rule set (`phx-session`, `phx-static`, `phx-sticky`, `_csrf_token` values, `on*`, `javascript:` values, comments). The test at `bundle_test.exs:408-452` ("ignored host context is omitted and runtime attributes are stripped") is the behavioral oracle: after sanitizing there must be no `data-phx-session`, no `data-phx-csrf-token` and no `id="`.

**Balance check to reproduce** (`operator_bundle.ex:438-461`): stack-based open/close matching, closing tag must equal stack head, empty stack at end. Add the depth-64 limit (CONTEXT).

---

### `lib/fablebook/bundle/redact.ex` (utility, transform; pure) — PR-B

**Analog 1 — recursive walker over leaf strings and keys:** `lib/fablebook/manifest.ex:467-520` (`json_term/1`). Same `{:ok, value} | :error` shape and `Enum.reduce_while` accumulation, over strings, lists and maps:
```elixir
  defp json_term(value) when is_list(value) do
    Enum.reduce_while(value, {:ok, []}, fn item, {:ok, acc} ->
      case json_term(item) do
        {:ok, safe} -> {:cont, {:ok, [safe | acc]}}
        :error -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, items} -> {:ok, Enum.reverse(items)}
      :error -> :error
    end
  end
```
Adapt: Layer A maps `rule.(string, context)` over every leaf string AND every map key (CONTEXT: "every leaf string and key"); the walker must also carry the `%{kind:, key:}` context the `redact:` hook receives.

**Analog 2 — rule shape and the authored-text refusal that stays in the host** (`operator_bundle.ex:27-31,423-424`): a list of regexes plus `Enum.all?(@private_patterns, &(not Regex.match?(&1, text)))`. This v0.8 reject-on-authored-private-text pre-check STAYS in `hosts/operator` for golden parity (CONTEXT). The library Redact is the *replace* layer and Layer B is the *verify* layer; do not merge them.

**Typed errors and the hook stage:** use the closed `Fablebook.Error` types (`lib/fablebook/error.ex:5-24`) via `Error.new/3` (validates the type against `@types`):
```elixir
  def new(type, message, details)
      when type in @types and is_binary(message) and is_map(details) do
    %__MODULE__{type: type, message: message, details: details}
  end
```
Hook failure is `Error.new(:invalid_scenario, "...", %{stage: :redact_hook})` (CONTEXT). Existing precedent for one private constructor per module: `lib/fablebook/controls/cast.ex:371-372` (`defp cast_error, do: {:error, Error.new(:cast_failed, "...")}`) and `lib/fablebook/manifest.ex:607-608` (`evidence_error(kind, message)`).

**Pure-by-injection pattern:** CONTEXT says env values "enter as data". The in-tree precedent for injecting an environment fact instead of reading it inside the function is `Catalog.relative_source(row, project_root)` (`lib/fablebook/catalog.ex:280-296`) and `Testing.scenario_cases(book, source_root: ...)` (`lib/fablebook/testing.ex:11-18`). `Redact` takes `%{env: map, cwd: path, build_path: path}`; only the task/builder reads `System.get_env/0` and `File.cwd!/0`.

**Constraints that will bite this file (verified):**
1. `test/contract/tarball_test.exs:19,145-151` scans every packaged file, including `lib/`, for the two OS home-root prefixes and an email-shaped string. A literal rule such as the macOS or Linux home root, or a doc example with an address, inside `lib/fablebook/bundle/redact.ex` fails `mix ci` (`@moduletag :release`). Build such prefixes from parts (for example a list of root names joined at compile time) and keep emails out of `@moduledoc`/`@doc` text. The v0.8 host file is exempt only because it is not packaged.
2. `mix.exs` `files:` packages `lib` only; `.credo.exs` runs `Credo.Check.Warning.UnsafeToAtom` and `Fablebook.Credo.BannedCalls` on `lib/`. Compile regexes with literal `~r` sigils (module attributes), never `Regex.compile/1` from input; no `String.to_atom`.
3. `Regex` is already used in `lib/` (`rules.ex`, `catalog.ex:301,308`), so regexes are allowed for Redact (only the tokenizer is regex-free).

**Marker contract:** `[redacted:<rule>]`, no `<`, no hash; closed rule ids `path env url-credentials secret token custom` (CONTEXT). Idempotence (`redact(redact(x)) == redact(x)`) is a property in the test file.

---

### `lib/fablebook/bundle/publish.ex` (service, file-I/O) — PR-B

**Analog:** `hosts/operator/storybook/operator_bundle.ex:596-844`. Port, then replace the two module attributes with arguments.

**What is hardcoded and must become a parameter** (`operator_bundle.ex:18,24,600-611,629-630,662-666,685-690,842-844`):
```elixir
  @repo_root Path.expand("../../../", __DIR__)
  @approved_root Path.join(@repo_root, "_build/operator_host/bundles")
  ...
      cwd = File.cwd!()
      destination = Path.expand(output, cwd)

      with true <- strict_descendant?(destination, @approved_root),
           true <- lexical_path_safe?(output, cwd, destination),
           :ok <- inspect_path_chain(destination) do
  ...
    initial_project = within?(current, @repo_root)
    initial_approved = within?(current, @approved_root)
  ...
  defp strict_descendant?(path, root), do: path != root and within?(path, root)
  defp within?(path, root), do: path == root or String.starts_with?(path, root <> "/")
```
Replace `@repo_root` with a `chain_start` argument and `@approved_root` with `approved_root` (research Open Question 4: `chain_start` = longest common ancestor of `File.cwd!()` and the approved root; for the generic default both are the cwd/`_build/fablebook/bundles`). `strict_descendant?` (root itself denied) is asserted by `bundle_test.exs:254-272`.

**Staged exclusive write and rename** (`operator_bundle.ex:729-756,787-833`) — copy `publish/2`, `existing_destination/2`, `compare_existing/2`, `create_stage/1`, `write_stage/2`, `publish_stage/3`, `cleanup_stage/1`, `regular_file/1`, `inspect_path_chain/1`, `inspect_components/4`, `ensure_parent_directories/1` unchanged except for the parameterization. The identical-rerun no-op is `compare_existing` returning `:identical` (lines 766-778); its file-set check `Enum.sort(files) == ["BUNDLE.md", "bundle.json"]` stays.

**Messages that v0.8 tests match verbatim** (`hosts/operator/test/bundle_test.exs:262,292,314,323`, regex `~r/Output destination/`): `"Output destination is outside the approved bundle directory"`, `"Output destination conflicts with an existing bundle"`, `"Output destination already exists and is unsafe"`, plus `"Output destination is invalid"` (lines 596-616, 608, 762, 776). All are `Error.new(:path_rejected, ...)`.

**Library-level precedent for the same write idiom** (`lib/fablebook/manifest.ex:561-575`):
```elixir
  defp atomic_replace(path, bytes) do
    temporary =
      Path.join(
        Path.dirname(path),
        ".#{Path.basename(path)}.#{:erlang.unique_integer([:positive, :monotonic])}.tmp"
      )

    try do
      with :ok <- File.write(temporary, bytes, [:binary, :exclusive]),
           do: File.rename(temporary, path)
    after
      File.rm(temporary)
    end
  end
```
Same `[:binary, :exclusive]` plus rename plus `after` cleanup; `Publish` applies it to a staged directory.

**Lexical project-root containment precedent** (`lib/fablebook/catalog.ex:280-310`): `Path.type == :absolute`, no NUL, no `.`/`..` segments, `Path.relative_to`. Reuse its `unambiguous_absolute_path?` idea for the `--out` argument check.

**Tests (PR-B, new file `test/fablebook/bundle/publish_test.exs`):** use `@moduletag :tmp_dir` (precedent `test/contract/tarball_test.exs:11-12`, `%{tmp_dir: dir}`) and port the table from `bundle_test.exs:254-331` (absolute, relative escape, prefix sibling, root itself, re-entering traversal, symlinked parent, dangling symlink, pre-existing artifact symlink, conflicting directory, sentinel bytes unchanged, inode unchanged on identical rerun at lines 206-214).

---

### `lib/fablebook/bundle/json.ex` and `lib/fablebook/bundle/markdown.ex` (utility, transform) — PR-B

**JSON analog (port as-is)** (`operator_bundle.ex:848-863`):
```elixir
  defp stable_json(value) do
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

  defp digest(markup), do: :crypto.hash(:sha256, markup) |> Base.encode16(case: :lower)
```
A second in-tree encoder exists (`lib/fablebook/manifest.ex:1-17` `OrderedObject` + `defimpl JSON.Encoder`, and `encode/1` at line 530). Pick one and do not add a third. Recommendation: keep the v0.8 `:json` form for `bundle.json` because it is already proven for these exact bytes and avoids a new struct.

**Naming caution:** a module named `Fablebook.Bundle.JSON` shadows the stdlib `JSON` for any module that writes `alias Fablebook.Bundle.JSON`. `manifest.ex` uses stdlib `JSON.encode!/1` and `JSON.Encoder`. Inside `Fablebook.Bundle.*` call the new module by full name (or `alias ... , as:`), never as bare `JSON`.

**Markdown analog** (`operator_bundle.ex:499-594`): `build_markdown/6`, `contract_markdown/1` (two clauses: `"present"` and `"missing"`), `contract_doc_text/1`, `table_cell/1`, `longest_backtick_run/1`. Port `contract_markdown`, `contract_doc_text`, `table_cell` and `longest_backtick_run` verbatim; they are generic already. The fence logic is the Markdown-injection defense:
```elixir
    fence = String.duplicate("`", max(3, longest_backtick_run(markup) + 1))
```
**Do not port `build_markdown/6` as written.** Lines 507-535 hard-code operator wording ("Review the fixed failed-shipment Scenario...", "Authored framing; supporting evidence", the "Source evidence" section with repository/tag/commit, the Logistify notice, "Pinned source verification: pass"). Research Pitfall 6: render from the assembled data map plus Markdown fragments supplied by `enrich/1`, and use `failed_shipment.md` (section order and every line) as the byte oracle. The section order is asserted by `section_positions/1` at `bundle_test.exs:618-628`.

---

### `lib/fablebook/bundle/contract.ex` (service, transform) — PR-C

**Analog:** `lib/fablebook/render.ex:184-201` (`operator_contract/0`) and `445-467` (`contract_attr/1`, `contract_slot/1`, `contract_type/1`, `contract_doc/1`). Generalize from the hard-coded `Fablebook.Render.operator_content/1` to `ComponentInfo.fetch(module, function)`:
```elixir
  def operator_contract do
    case ComponentInfo.fetch(__MODULE__, :operator_content) do
      {:ok, %{status: :present, attrs: attrs, slots: slots}} when attrs != [] or slots != [] ->
        %{
          "status" => "present",
          "declaration" => %{
            "component" => "Fablebook.Render.operator_content/1",
            "doc" => @operator_content_doc,
            "attrs" => Enum.map(attrs, &contract_attr/1),
            "slots" => Enum.map(slots, &contract_slot/1)
          }
        }

      _ ->
        %{"status" => "missing", "declaration" => :null}
    end
  end
```
Differences to implement: `"component"` becomes `"#{inspect(module)}.#{function}/1"` and `"doc"` comes from `Code.fetch_docs`. Keep the `contract_attr`/`contract_slot` projections byte-compatible (`"name"`, `"type"`, `"required"`, `"doc"`; slots add `"attrs"`; `:null` for a missing doc; no new keys, CONTEXT).

**Docs lookup precedent** (`lib/fablebook/manifest.ex:414-441`): `Code.fetch_docs(module)` matched against `{:docs_v1, ...}`, entry shape `{{:function, ^function, 1}, _line, _signatures, doc, _metadata}`, rescue and catch fall back to a `"status"`-style missing value:
```elixir
  defp function_doc(module, function) do
    case Code.fetch_docs(module) do
      {:docs_v1, _anno, _language, _format, _moduledoc, _metadata, entries} ->
        function_doc_evidence(entries, function)

      _ ->
        object([{"status", "unavailable"}])
    end
  rescue
    _ -> object([{"status", "unavailable"}])
  catch
    _kind, _reason -> object([{"status", "unavailable"}])
  end
```
`doc_evidence/1` (line 443) shows how the `%{"en" => text}` doc map is unwrapped. `Code.fetch_docs` is not in the banned set (`test/contract/banned_calls_test.exs` bans eval/compile/atom conversion families, not docs).

**Reflection entry point** (`lib/fablebook/component_info.ex:35-42`): `ComponentInfo.fetch(module, function)` returns `{:ok, %{status: :present, attrs, slots}}`, `{:ok, :missing}` or `{:error, reason}`; it is the only module that reads `__components__/0` (ADR 0008). LiveComponent or LiveView subjects (subject kind `:module`) must yield `status: "missing"` with `declaration: :null`.

**Parity test (host, not root):** the generic Contract must equal `Fablebook.Render.operator_contract/0` for the operator subject. The oracle value is asserted literally at `hosts/operator/test/bundle_test.exs:49-67`; reuse that map in `generic_bundle_test.exs` or `test/fablebook/bundle/contract_test.exs` (the operator subject `Fablebook.Render.operator_content/1` lives in root `lib/`, so a root test can cover it without the host).

---

### `lib/fablebook/bundle/builder.ex` (service, request-response pipeline) — PR-C

**Analog:** `hosts/operator/storybook/operator_bundle.ex:33-170`. Same `with` pipeline, generic stages:

**Pipeline and rescue shape** (`operator_bundle.ex:33-55`):
```elixir
  def generate(selector, output) do
    with :ok <- validate_selector(selector),
         {:ok, destination} <- safe_destination(output),
         :ok <- verify_source_pin(),
         ...
         {:ok, entry, scenario} <- fixed_scenario(),
         {:ok, render_evidence} <- render_evidence(scenario),
         {:ok, artifacts} <- build_artifacts(...),
         :ok <- publish(destination, artifacts) do
      {:ok, :written}
    end
  rescue
    _ -> error(:render_failed, "Bundle generation failed")
  end
```
The provider-only stages (`verify_source_pin`, the two `read_json` calls, `validate_fixed_scenario`, `verified_source`, `citation_projection`, `validate_claims`, `validate_public_content`) move behind the `Fablebook.Bundle.enrich/1` callback and stay in `hosts/operator` (CONTEXT).

**Frozen output map** (`operator_bundle.ex:130-164`) — the key set and insertion into one string-keyed map is the contract; do not rename or add keys except `"capture" => "no-browser"`:
```elixir
      bundle = %{
        "schema" => "fablebook.bundle/1",
        "ids" => %{"book" => ..., "story" => ..., "scenario" => ...},
        "scenario_source" => %{"file" => scenario_source.file, "line" => scenario_source.line},
        "task" => ...,
        "situation" => situation,
        "contract" => contract,
        "markup" => safe_markup,
        "render_digest" => render_digest,
        "citations" => citations,
        "files" => %{"markdown" => "BUNDLE.md", "json" => "bundle.json"},
        "checks" => %{
          "source_verification" => "pass",
          "uncaptured_evidence" => "not-run",
          "stale_evidence" => "not-run",
          "browser" => "not-run",
          "reproducibility" => "not-run"
        },
        "est_tokens" => div(byte_size(markdown) + 3, 4),
        ...
      }
```
For the generic path (`bulk_reassignment`) `checks.source_verification`, `source_sha` and `brandbook_inventory_pin` are provider-only and absent. `est_tokens` is computed from the Markdown byte size, so Markdown is built first.

**Source provenance:** `Catalog.relative_source(entry, root)` (`lib/fablebook/catalog.ex:280-296`) returns `{:ok, %{file:, line:}} | {:error, %Error{type: :evidence_missing}}`; the host passes `@repo_root`, the generic builder passes the task root.

**`render_digest` rule** (`operator_bundle.ex:58-63,66-102`): digest is `sha256` of the FINAL sanitized markup; the two `build_artifacts/5` clauses (binary markup and `%{markup:, render_digest:}`) must both keep working via the host delegate.

**Render seam** (`lib/fablebook/render.ex:27-41` and `78-90`): `Render.render(entry, %{}, :bundle)` on a catalog entry (no scenario map) renders through `fragment/2` with its own `rescue`/`catch`:
```elixir
  def fragment(entry, globals) do
    with {:ok, prepared} <- prepare(entry, globals),
         {:ok, %Rendered{} = rendered} <- render_prepared(prepared) do
      {:ok, rendered}
    else
      {:error, %Error{} = render_error} -> {:error, render_error}
    end
  rescue
    _ -> {:error, error(:render_failed, "Scenario rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario rendering failed")}
  end
```
Research verified markup from the entry path is byte-identical to the v0.8 scenario-map path for `failed_shipment`. Only hang/timeout needs the bounded process (see "No Analog Found").

---

### `lib/fablebook/bundle.ex` (behaviour, public) — PR-C

**Analog (partial):** there is no `@callback` in `lib/` today. Public-module documentation style: `lib/fablebook/error.ex:1-9` (`@moduledoc` with a plain explanation, `@type`, `@spec`) and `lib/fablebook/catalog.ex:1-8`. Consumer-side shape: `lib/fablebook/placeholder.ex` (`@behaviour Plug`, `@impl Plug`) and `hosts/operator/storybook/operator_bundle.ex` will use `@behaviour Fablebook.Bundle` plus `@impl true`.

Rules that apply: three optional callbacks `enrich/1`, `redact/1` (or `redact/2`, see Open Question 1 below), `root/0` via `@optional_callbacks`; `mix docs --warnings-as-errors` (research Pitfall 10) fails on any `@doc`/`@moduledoc` reference to a `@moduledoc false` module, so describe the contract in prose and reference only `Fablebook.Error` and `Fablebook.Catalog`; public docs must follow GLOSSARY.md vocabulary (Scenario, Book, Story; never the two banned words for Scenarios).

---

### `lib/mix/tasks/fablebook.bundle.ex` (task, request-response + file-I/O) — PR-C

**Analog 1 — task location, `Mix.Project.config()[:app]`, compiled-module discovery** (`lib/mix/tasks/compile.fablebook.ex:12-16,448-464`):
```elixir
  def run(args) do
    app = Mix.Project.config()[:app]

    with {:ok, modules} <- Fablebook.Catalog.compiled_modules(app),
         {:ok, fingerprint} <- compiled_fingerprint() do
  ...
  defp loaded_export?(module, function, arity) when is_atom(module) do
    match?({:module, ^module}, :code.ensure_loaded(module)) and
      function_exported?(module, function, arity)
  end
  ...
  defp safe_apply(module, function, args) do
    {:ok, apply(module, function, args)}
  rescue
    _exception -> :error
  catch
    _kind, _reason -> :error
  end
```
Copy `loaded_export?/3`, `safe_apply/3` and the `Catalog.compiled_modules(app)` call. Filter modules by `loaded_export?(m, :__fablebook_book__, 0)`, call `safe_apply(m, :__fablebook_book__, [])` and compare the declared `id` string to the selector segment. `Catalog.compiled_modules/1` (`catalog.ex:245-252`) returns existing module atoms only; the selector strings are never converted to atoms (ADR 0004).

**Analog 2 — what the deleted host task did and which messages the unmodified v0.8 tests pin** (`hosts/operator/storybook/mix/tasks/fablebook.bundle.ex:8-37`):
```elixir
  def run(args) do
    with :ok <- ensure_supported_env(),
         {:ok, output} <- parse_args(args),
         :ok <- ensure_selector(args) do
      case OperatorHost.Bundle.generate(@selector, output) do
        {:ok, :written} -> Mix.shell().info("Bundle written")
        {:error, %{message: message}} -> Mix.raise("bundle generation failed: #{message}")
      end
    else
      {:error, %{message: message}} -> Mix.raise("bundle generation failed: #{message}")
    end
  end

  defp ensure_supported_env do
    if Mix.env() in [:dev, :test], do: :ok, else: failure("Bundle generation is development/test only")
  end
```
Keep: the runtime `Mix.env() in [:dev, :test]` refusal, the `Mix.raise("bundle generation failed: #{message}")` prefix, `Mix.shell().info(...)` for success. Messages the host tests match: `~r/Unsupported Scenario selector/` (`bundle_test.exs:223,235`) for unknown or malformed selector, `~r/Output destination/` for path rejections. `Mix.Error` must be raised for: `[]`, `[selector]` when the operator root rejects the default out, `[selector, "--out"]`, `[selector, "--out", ""]`, duplicate `--out`, and an unknown flag (`bundle_test.exs:241-249`). `OptionParser.parse/2` accepts duplicate switches, so reject `--out` repeated explicitly.

**Analog 3 — closed-error to `Mix.raise` mapping at the task edge:** `hosts/operator/storybook/mix/tasks/fablebook.manifest.ex:8-47` (`Mix.raise("Manifest task failed: #{message}")`, one private `failure/1` that builds a `%Fablebook.Error{type: :invalid_attrs, ..., details: %{kind: ...}}`). Prefer `Error.new/3` (validated) in the new library file.

**Skeleton and prod exclusion** (research Pattern 2; the compile-time guard precedent is `lib/fablebook/router.ex:27` `if Mix.env() == :prod do`):
```elixir
if Mix.env() != :prod do
  defmodule Mix.Tasks.Fablebook.Bundle do
    @moduledoc "..."
    use Mix.Task
    @requirements ["app.config"]
    @shortdoc "Writes a no-browser context bundle for one Scenario"
    @impl true
    def run(args), do: ...
  end
end
```
- `@requirements ["app.config"]` is the only sanctioned way to load config: `{Mix.Task, :run, :_}`, `:rerun` and `:run_in_apps` are banned in `lib/` (`test/contract/banned_calls_test.exs:268,372-375`). Calling `run/1` directly in tests is allowed.
- `Credo.Check.Warning.MixEnv` is enabled strict with only the router excluded (`.credo.exs:14`: `{Credo.Check.Warning.MixEnv, [files: %{excluded: ["lib/fablebook/router.ex"]}]}`). Add `"lib/mix/tasks/fablebook.bundle.ex"` to that list. Do NOT use `credo:disable`: `banned_calls_test.exs:2188-2196` fails any `credo:disable` naming a ban check (`MixEnv` is one of `@ban_checks`).
- The existing probes are the prod-exclusion tests and already name this module: `bin/verify_operator_host_prod:47` (`Mix.Task.get("fablebook.bundle") == Mix.Tasks.Fablebook.Bundle` in dev and test) and `:66` (`false = Code.ensure_loaded?(Mix.Tasks.Fablebook.Bundle)` and `nil = Mix.Task.get("fablebook.bundle")` in the prod build). Leave the script unchanged (CONTEXT).

**Selector parsing — decision needed (see "Planner Decisions").**

**Output default** (CONTEXT): `--out` optional, default `_build/fablebook/bundles/<scenario-id>`, resolved against `File.cwd!()` taken once at task start.

---

### `lib/fablebook/catalog.ex` — `normalize_book/2` (model, transform) — PR-C

**Analog:** the function itself. Today it pattern-matches `%{id:, title:, description:, path:}`, reads optional keys with `Map.get`, and silently drops every other key (`lib/fablebook/catalog.ex:330-364`):
```elixir
    modules = Map.get(metadata, :story_modules, [])
    otp_app = Map.get(metadata, :otp_app)
    namespace = Map.get(metadata, :namespace)

    with :ok <- validate_story_source(modules, otp_app, namespace, module),
         {:ok, pages} <- normalize_pages(Map.get(metadata, :pages, [])),
         {:ok, components} <-
           normalize_component_declarations(Map.get(metadata, :components, [])) do
      {:ok, %{id: id, ..., pages: pages, components: components}}
    else
      {:error, :story_not_found} = error -> error
      _ -> {:error, :invalid_attrs}
    end
```
Add `{:ok, bundle} <- normalize_bundle(Map.get(metadata, :bundle, []))` and carry `bundle:` in the returned `book`. A bad shape returns `{:error, :invalid_attrs}`, which `normalize_build_result/1` already turns into the closed `:invalid_attrs` Error (`catalog.ex:142-149`). Model the helper on `normalize_pages/1` and `normalize_component_declarations/1` (`catalog.ex:396-446`: `{:ok, normalized} | :error`). Validate shape only (`{Module, :function}` or nil); resolve and check `function_exported?` at use time in the task, not at catalog build, so a hook module defined later still resolves (research Pattern 1). `Mix.Tasks.Compile.Fablebook.valid_book_fields?/1` (`compile.fablebook.ex:151-155`) only checks four string keys and ignores extras, so the compiler task needs no change.

Existing tests do not assert the exact `book` map (research grep), so adding a key is non-breaking. `NimbleOptions` is a declared runtime dependency but has zero uses in `lib/` today; a 10-line pattern match matches the surrounding code and avoids a first-use surprise.

---

### `hosts/operator/storybook/operator_bundle.ex` (host layer, request-response) — PR-C

**Analog:** itself. Keep lines 33-55 (`generate/2` becomes the host's `Fablebook.Bundle` entry), 66-105 (`build_artifacts/5` clauses as thin delegates), 107-170 (provider enrichment), 193-424 (pin check, claim validation, citation projection, private-text refusal, `@pointers`, source manifest/lock). Move to lib: markup sanitizer (173-191, 426-497), Markdown helpers (539-594), publish/containment (596-844), `stable_json`/`digest` (848-863).

The strict root stays host-side and becomes `root/0`:
```elixir
  @approved_root Path.join(@repo_root, "_build/operator_host/bundles")
```
Delegates required by unmodified v0.8 tests: `build_artifacts/5` (both clauses; `entry.description == "API_KEY=known-sensitive-canary"` must still return `{:error, %Fablebook.Error{type: :invalid_scenario}}`, test at `bundle_test.exs:454-471`), `sanitize_markup/1` (`bundle_test.exs:488-490`) and `render_evidence/1` (`bundle_test.exs:599-611`, reached through `function_exported?`).

Host calling `@moduledoc false` library internals already has precedent: `operator_bundle.ex:4,59` aliases and calls `Fablebook.Render.render/3`, `Render.operator_contract/0` and `Catalog.relative_source/2`.

**`hosts/operator/storybook/operator_book.ex` modify:** add `bundle: [module: OperatorHost.Bundle]` to the Book map at `operator_book.ex:5-26` (the map already carries `components`, `otp_app`, `namespace`, `story_modules: :discover`). The host has two Books, `"operator"` and `"subject_matrix"` (`phase10_subject_matrix.ex:68`), so the task must select a Book by exact `id` string.

**`hosts/operator/README.md` (lines 98-104):** the documented command keeps working; update the sentence about the output location and the "no-browser" label only if the default changes for the host.

---

### `hosts/operator/test/generic_bundle_test.exs` + goldens (test, golden) — PR-C

**Analog:** `hosts/operator/test/bundle_test.exs`. Reuse these helpers verbatim (`bundle_test.exs:543-571`):
```elixir
  defp invoke_bundle(output), do: invoke_task([@selector, "--out", output])

  defp invoke_task(args), do: Mix.Task.rerun("fablebook.bundle", args)

  defp output_dir do
    path = Path.join(@approved_root, "bundle-test-#{unique_suffix()}")
    File.mkdir_p!(path)
    on_exit(fn -> File.rm_rf!(path) end)
    Path.join(path, "out")
  end

  defp existing_atom?(value) do
    String.to_existing_atom(value)
    true
  rescue
    ArgumentError -> false
  end
```
`Mix.Task.rerun` is banned only in `lib/`; host tests call it freely. Golden assertion style (`bundle_test.exs:92-131`): run twice into clean destinations, `assert first_markdown == File.read!(@bundle_golden)` with a diff-friendly message, compare both runs byte-for-byte, then assert `render_digest == sha256(markup)`, `files`, `checks`, `est_tokens == div(byte_size(markdown) + 3, 4)`.

New golden pair for `operator/dispatcher_recovery/bulk_reassignment` (`.md` and `.json`). Note the v0.8 JSON is asserted structurally, not from a file; the new `.json` golden is new ground, so generate it once and review it. To keep goldens environment-independent, run the generic builder with an explicit env/cwd (research Pitfall 7) and keep one separate task-level test that two real-env runs are byte-identical.

**Required wiring in `.github/workflows/ci.yml` (PR-C):** a new host test file does not run in CI unless the two host test lines name it. Find them by their exact text (core lane and floor lane):
```yaml
        run: mix test test/{bundle_test,operator_host_test,controls_security_test}.exs --warnings-as-errors
```
Rewrite each in place to the shared-suffix brace glob, not an appended list entry:
```yaml
        run: mix test test/{bundle,operator_host,controls_security,generic_bundle}_test.exs --warnings-as-errors
```
Appending `,generic_bundle_test` makes the line 127 characters and fails the 120-character rule in `test/contract/ci_shape_test.exs`; a folded `>-` form makes the file 252 lines, over its 250-line cap. The glob form is 112 characters and keeps the file at exactly 246 lines (measured). This is an `.github/**` change, so the PR must not also modify any existing `test/contract/**` file (ADR 0021; `test/planning/contract_rule_test.exs:9-12`).

---

### `test/fablebook/html/tokenizer_test.exs`, `test/fablebook/bundle/*_test.exs` (tests) — PR-B/PR-C

**Property style** (`test/fablebook/controls/security_boundary_test.exs:1-8,33-60`):
```elixir
defmodule Fablebook.Controls.SecurityBoundaryTest do
  use ExUnit.Case, async: false
  use ExUnitProperties

  import StreamData
  ...
  property "arbitrary URL override bytes cannot crash or allocate atoms" do
    check all(
            payload <- url_payloads(),
            key <- binary(max_length: 64),
            extra <- binary(max_length: 128),
            max_runs: 120
          ) do
      ...
      before_atoms = atom_count()
      ...
      assert atom_count() == before_atoms
```
Copy: `use ExUnitProperties`, `import StreamData`, `check all(... max_runs: 100)` (CONTEXT: 100 per PR), a private `atom_count/0` (`:erlang.system_info(:atom_count)`, line 493) for the selector no-atoms property, small `one_of([constant(...), ...])` generator helpers (lines 462-471). Warm success and failure branches in `setup_all` before sampling atom counts (lines 12-27).

**Table-of-invalid-inputs style** (`test/fablebook/controls/cast_test.exs:88-100`): a literal list of `{input, expected}` driven by `Enum.each`. Use it for the tokenizer fail-closed set (stray `<`, DOCTYPE, CDATA, bogus comment, duplicate attribute, unterminated input, over-cap, depth over 64) and the redaction negative controls (digest, route href, `localhost`, `en_US.UTF-8`).

**Mutant-recording idiom** (CONTEXT: "each security test records the mutant it kills"; `test/contract/ci_shape_test.exs:37,143-153`): a module-attribute table `{rule, target, from, to}` expanded into one generated test per row, each asserting that exactly the intended rule fires:
```elixir
  for {{rule, target, from, to}, i} <- Enum.with_index(@mutations, 1) do
    @tag rule: rule, target: target, from: from, to: to
    test "mutation #{i} of #{target} fires exactly #{rule}", tags do
```
Use this shape for per-rule redaction tests (`{:path, ...}`, `{:env, ...}`, ...), so the test name carries the rule that removal would break.

**Synthetic-secret fixtures — build at runtime, never as repository literals** (`test/contract/tarball_test.exs:71-77`):
```elixir
    home = <macOS home-root literal> <> "sample/project"
    email = "dev" <> "@" <> "example.com"
```
Gitleaks-shaped strings (cloud-provider key prefixes, token prefixes, JWTs, PEM headers) and home paths in test files can trip hosted secret scanning and the no-PII rule. Assemble each from parts inside the test or generator.

**Mix task test at root, no host needed** (research Pitfall 11): `Fablebook.CatalogFixtures.DiscoveredBook` (`test/support/fablebook/catalog_fixtures.ex:46-70`) has `otp_app: :fablebook` and `story_modules: :discover`, so `Mix.Tasks.Fablebook.Bundle.run/1` can resolve `catalog_fixture/...` ids at root with `Mix.Project.config()[:app] == :fablebook`. There is no in-tree precedent for capturing Mix task output; use `Mix.shell(Mix.Shell.Process)` and `assert_received {:mix_shell, :info, [_]}`, restoring the shell in `on_exit`. Ambiguity (two Books with one id) and non-Scenario cases need NEW fixture Books in a new `test/support/fablebook/` file (a new file is allowed; do not edit `catalog_fixtures.ex` unless necessary). Existing fixture ids: `catalog_fixture`, `explicit_fixture`, `collision_fixture`, `empty_fixture`, `explicit_empty_fixture` (lines 51, 91, 117, 159, 175) and one invalid Book with `id: ""` (line 187).

**Process-hygiene test for the bounded render:** no in-tree precedent for asserting process or registered-name counts after a timeout (search for `:erlang.processes`, `Process.registered` found nothing). Use `Process.registered/0` and `:erlang.system_info(:process_count)` before and after success and timeout.

**ExUnit discovery:** root `mix.exs` `test_ignore_filters` already excludes `test/fixtures/`, `test/support/` and `test/mutation_floor.exs`; new test files under `test/fablebook/` are discovered automatically.

---

### `test/contract/prod_guard_test.exs` (modify, PR-A: test-only definition) — contract test

**Analog:** the existing probe at `test/contract/prod_guard_test.exs:15-27` and the prod block at 30-39:
```elixir
      sentinel =
        mix!(env, [
          "run",
          "-e",
          "IO.write(Atom.to_string(GuardHostWeb.SentinelStory.witness()))"
        ])
  ...
    clean!("prod")
    assert_ok(mix("prod", ~w(compile --warnings-as-errors)))
    routes = mix!("prod", ~w(phx.routes GuardHostWeb.Router)) |> route_lines()
    refute Enum.any?(routes, &(&1 =~ ~r/fablebook/i)), inspect(routes)
```
Add, after the prod compile, a `mix!("prod", ["run", "-e", "..."])` probe asserting `Code.ensure_loaded?(Mix.Tasks.Fablebook.Bundle) == false`, and in the dev/test loop a positive control is NOT possible without the PR-C task, so keep the positive control in the new root `task_test.exs` (research table). This edit passes on current `main` (vacuous until PR-C). This is the only `test/contract/**` file modified in the whole phase and it must ride in PR-A, which touches no `lib/**` and no `.github/**`.

---

### `mix.exs`, `mix.lock`, `mix.floor.lock`, `bin/verify_root_dependency_boundary`, `test/support/sweep_evidence.ex` (PR-A, dependency change)

**Precedent:** Phase 12 commit `de4492f` changed exactly this set for `stream_data` and `muex` (plus ADR 0029). Copy its shape.

**`mix.exs` line** (existing declarations at `mix.exs:52-53`; the allowed `+` line must match the boundary script character-for-character, six-space indent):
```elixir
      {:stream_data, "~> 1.4", only: :test, runtime: false},
      {:muex, "== 0.13.1", only: :test, runtime: false},
      # add: {:lazy_html, "~> 0.1.16", only: :test, runtime: false},
```
`test/contract/dependency_budget_test.exs:70-77` classifies `only: :test` as a `:tool` dependency and bans by name (`jason mdex floki telemetry_metrics`, `ya?ml|yamerl`); `lazy_html` passes both. `mix ci` runs `deps.unlock --check-unused` (`mix.exs:62`), satisfied because the four lock lines are real transitive entries.

**Exact lock lines to add to BOTH `mix.lock` and `mix.floor.lock`** (identical in `hosts/operator/mix.lock` lines 3,4,5,8 and `hosts/operator/mix.floor.lock` lines 3,7,11,13; none present in either root lock today). Copy them from the host lock with `grep`, do not retype checksums; do NOT run `bin/floor_lock` (it deletes and re-resolves `mix.floor.lock`, and the boundary script rejects any `-` line):
```
  "cc_precompiler": {:hex, :cc_precompiler, "0.1.11", ...},
  "elixir_make": {:hex, :elixir_make, "0.10.1", ...},
  "fine": {:hex, :fine, "0.2.0", ...},
  "lazy_html": {:hex, :lazy_html, "0.1.16", ...},
```

**Boundary script** (`bin/verify_root_dependency_boundary:12-39`) — the allowlist is an exact-string `case`; extend both branches and the self-test:
```bash
    mix.exs)
      case "$change" in
        '+      {:stream_data, "~> 1.4", only: :test, runtime: false},'|'+      {:muex, "== 0.13.1", only: :test, runtime: false},')
          return 0
  ...
    mix.lock|mix.floor.lock)
      case "$change" in
        '+  "muex": {:hex, :muex, "0.13.1", ...'
          return 0
```
Add the `lazy_html` `mix.exs` line and the four lock lines as new alternatives. In `self_test` (lines 42-60) add one allowed example per file kind and at least two rejected mutations (`runtime: true`, a wrong checksum on a lazy_html lock line), mirroring the existing `rejected` list. The script runs at `ci.yml:30` and `:69` and inside `bin/verify_operator_host_prod:44`.

**`test/support/sweep_evidence.ex`** (lines 23-26 and 365-404): the archived-lock identity check strips exact test-tool lock entries before comparing sha, and each entry must match exactly once:
```elixir
  @test_tool_lock_entries [
    "  \"muex\": {:hex, :muex, \"0.13.1\", ...},\n",
    "  \"stream_data\": {:hex, :stream_data, \"1.4.0\", ...},\n"
  ]
  ...
    bytes = if digest(bytes) == expected_sha, do: bytes, else: remove_test_tool_entries!(bytes)
```
Append the four new lines (with trailing `\n`, escaped quotes) to `@test_tool_lock_entries`. Failure mode if forgotten: `source evidence test_dependency_identity` from `test/contract/sweep_evidence_lock_test.exs`.

**ADR 0030** (template `docs/adr/0029-security-property-and-mutation-test-dependencies.md`): headings `Status`, `Context`, `Decision`, `Alternatives considered`, `Reversal trigger`, `Evidence`; status line style `**Status:** Accepted for Phase 13 Plan 13-01 · 2026-12-04 · **Cites:** ADR 0010, ADR 0018, ADR 0028, ADR 0029, LLM-04`. It must (a) justify root test-only `lazy_html` as the tokenizer oracle, (b) supersede ADR 0028's sentence "Keep root `mix.lock` and `mix.floor.lock` byte-for-byte unchanged" and its "Revisit this ADR before adding LazyHTML to any adopter or runtime dependency set" clause (`docs/adr/0028-operator-liveview-test-client.md`), (c) state the oracle-only scope and the fallback (run the oracle from `hosts/operator/test`) as the reversal trigger, (d) record the reading that a transient `spawn_monitor` process inside a dev-only Mix task is consistent with ADR 0005 "Processes: zero" (research assumption A6). Add the index row to `docs/adr/README.md` in the existing format (`| [0030](0030-....md) | title |`). **ADR 0018 amendment:** add `Fablebook.HTML.Tokenizer` (original code, `@moduledoc false`, Q20 answered yes) to the "Vendored" list and a dated bullet in "Amendments"; ADR 0018 line 11 already lists `lazy_html` under dev/test.

---

### `test/mutation_floor.exs` (modify, PR-C) — batch runner

**Analog:** `test/mutation_floor.exs:77-80`:
```elixir
floors = [
  {"Fablebook.Controls.Cast", "lib/fablebook/controls/cast.ex", 80},
  {"Fablebook.URLState", "lib/fablebook/url_state.ex", 80}
]
```
Add rows for `Fablebook.HTML.Tokenizer` (`lib/fablebook/html/tokenizer.ex`), `Fablebook.Bundle.Markup`, `Fablebook.Bundle.Redact` and the containment module, with floors set from the first measured score (ratchet-only). Constraints from the runner: `verify_source_scope!/2` compares `Path.basename` of each mutation's file to the target, so target basenames must be unique across rows; `verify_complete_report!/4` rejects a partial report or zero mutations; the weekly lane command is `mix deps.get --check-locked && mix deps.compile muex && elixir test/mutation_floor.exs` (`ci.yml:187-191`), so a new floor changes weekly runtime only, not PR runtime. `test/contract/mutation_floor_discovery_test.exs` already proves ExUnit ignores this file.

---

## Shared Patterns

### Closed errors, one constructor per module
**Source:** `lib/fablebook/error.ex:5-24,46-60`; instances at `lib/fablebook/controls/cast.ex:371-372`, `lib/fablebook/manifest.ex:607-608`, `lib/fablebook/render.ex:469`.
**Apply to:** every new `lib/fablebook/bundle/*` module and the task.
```elixir
  def new(type, message, details)
      when type in @types and is_binary(message) and is_map(details) do
    %__MODULE__{type: type, message: message, details: details}
  end
```
Use only existing types: `:scenario_not_found`, `:invalid_attrs`, `:invalid_scenario`, `:render_failed`, `:render_timeout`, `:render_memory_exceeded`, `:path_rejected`, `:evidence_missing`, `:broken_citation`. Messages and `details` pass through redaction (SEC-04, V7). The host file builds the struct literally (`operator_bundle.ex:865`); library code should prefer `Error.new/3`.

### Fail closed at module boundaries (`rescue` plus `catch`)
**Source:** `lib/fablebook/render.ex:78-90`, `lib/fablebook/catalog.ex:95-114`, `lib/fablebook/manifest.ex:55-72`.
**Apply to:** `Builder`, `Redact` hook invocation, `Publish`, `Contract`, `Tokenizer` entry.
```elixir
  rescue
    _ -> {:error, error(:render_failed, "Scenario rendering failed")}
  catch
    _kind, _reason -> {:error, error(:render_failed, "Scenario rendering failed")}
```
A hook crash or throw becomes `:invalid_scenario` with `%{stage: :redact_hook}` and no output (CONTEXT).

### Strings from input are compared, never interned (ADR 0004)
**Source:** `lib/fablebook/catalog.ex:1-8,254-270` (`resolve/4` is exact string comparison) and `bundle_test.exs:218-229,566-571` (`existing_atom?` test).
**Apply to:** the task's selector handling and every test of it. `Catalog.compiled_modules/1`, `loaded_export?/3` and `safe_apply/3` only touch atoms that already exist. Banned in `lib/`: `String.to_atom`, `to_existing_atom` and friends (`test/contract/banned_calls_test.exs:12-28,80-88`).

### Environment and root enter as arguments; only the task reads the world
**Source:** `lib/fablebook/catalog.ex:280-296` (`project_root` argument), `lib/fablebook/testing.ex:11-18` (`source_root` option).
**Apply to:** `Redact` (env map, cwd, build path), `Publish` (approved root, chain start), `Builder` (project root for `relative_source/2`). Only `Mix.Tasks.Fablebook.Bundle` calls `System.get_env/0` and `File.cwd!/0`, once, at task start.

### No processes started in the host, no ETS, no named singletons (ADR 0005, ADR 0008)
**Apply to:** the bounded render only; see "No Analog Found". No `Application.ensure_all_started`, no supervisor, no `name: __MODULE__`.

### Internal modules are `@moduledoc false`; only the task and behaviour are public
**Source:** the 7 public modules today (`Fablebook`, `Fablebook.Catalog`, `Fablebook.Error`, `Fablebook.Router`, `Fablebook.Story`, `Fablebook.Testing`, `Mix.Tasks.Compile.Fablebook`). Adding `Fablebook.Bundle` and `Mix.Tasks.Fablebook.Bundle` makes 9 of the 25-module cap.
**Apply to:** Tokenizer, Markup, Redact, Publish, Json, Markdown, Contract, Builder.

### Credo strict and xref
**Source:** `mix.exs:60-68` (`mix ci`), `.credo.exs`.
**Apply to:** all new `lib/` code. Keep functions small (strict complexity and ABC limits apply to the tokenizer), keep the compile-connected graph acyclic (Tokenizer must not reference Markup, Redact or Builder), and never write comments that restate code (project rule).

### Contract tests are never edited with the implementation they guard (ADR 0021)
**Source:** `test/planning/contract_rule_test.exs:9-12,21-26`; ADR 0021 table.
**Apply to PR order:** `test/contract/**` `M` or `D` may not share a PR with `lib/**` or `.github/**`. PR-A holds the one contract-test edit and the one host-test deletion. PR-B and PR-C add only `A` files under `test/contract/` (if any) and never modify an existing one.

### Vocabulary
GLOSSARY.md: say Scenario, Story, Book, Contract, Canvas. Task output lines, docs, ADR text and error messages must not use the two banned synonyms for a Scenario, and must not call the Canvas a sandbox.

---

## Planner Decisions Surfaced by the Mapping

These are conflicts or gaps between CONTEXT/RESEARCH and the code that the plans must settle explicitly. None changes a locked CONTEXT decision on its own; each needs a one-line choice recorded in a plan.

1. **Story ids can contain `/`, so "exactly three string segments" is not always addressable.** `Catalog.story_id/3` derives `journeys/first` style ids by joining nested module segments with `/` (`lib/fablebook/catalog.ex:643-653`; ADR 0008 "Story id is the namespace path, e.g. `deliveries/status_badge`"; test at `test/fablebook/catalog_test.exs:11-22`). A selector `book/story/scenario` split on `/` gives four segments for such a Story. The workbench already solves addressing by URL-encoding the Story id (`lib/fablebook/book_live.ex:1262`: `URI.encode_www_form(entry.story_id)`). Options: (a) accept first segment = Book id, last = Scenario id, middle (joined) = Story id, compared by exact string against `Catalog.resolve/4`; (b) require a percent-encoded Story segment. The unmodified v0.8 test needs only: a two-segment unknown selector raises `Mix.Error` matching `Unsupported Scenario selector`.
2. **`Containment` has no module.** CONTEXT's mutation-floor list names `Redact`, `Containment` and the tokenizer/sanitizer, but the module list and research PR table put containment inside `Fablebook.Bundle.Publish`. Either split `Fablebook.Bundle.Containment` out of `Publish` (cleaner mutation target; unique file basename) or put the floor on `publish.ex`.
3. **`redact/1` callback versus the 2-arity hook** (research Open Question 1). CONTEXT locks the hook as `(String.t(), %{kind:, key:}) -> String.t() | {:ok, binary}` configured as `{Module, :function}` on the Book, and separately lists an optional callback `redact/1`. Two configuration paths for one capability is a one-way public surface; settle the arity in PR-A's ADR 0030 text or the definition plan before any public doc is written.
4. **`root/0` semantics** (research Open Question 4): approved bundles root versus trusted chain start. The unmodified v0.8 tests require the operator root `_build/operator_host/bundles` to be a strict-descendant rule with the repo root as the lstat chain start, resolved from cwd `hosts/operator`.
5. **Tarball PII scan covers `lib/`.** Redact rule literals for macOS and Linux home roots, and any email-shaped string in docs, fail `test/contract/tarball_test.exs` (`mix ci` with `--include release`). Construct such strings from parts.
6. **Generic Markdown is new design, not a port.** Only the Contract/fence/table helpers are generic; `build_markdown/6` is operator-specific. The operator golden bytes are the oracle; the `bulk_reassignment` Markdown golden is created by the generic path. Its Scenario `citations` are catalog citations (`%{kind: :persona | :job, id: ...}`; see `Catalog.scenario` type, `catalog.ex:25`) in the catalog entry, whereas the operator Scenario map carries `citations` with `path/section/url`. Decide where the generic `"citations"` array is sourced (the entry's catalog citations versus the Scenario map's) before writing the second golden.
7. **Mutation lane builds test deps with `mix deps.compile muex` only** (`ci.yml:191`). `stream_data` already relies on `mix test` compiling it on demand; `lazy_html` fetches a precompiled NIF (needs network, assumption A5 in research). No edit to the mutation step is required unless the first weekly run shows a compile failure; any such edit is `.github/**` and must stay out of any PR that modifies a contract test.

## No Analog Found

| File / Concern | Role | Data Flow | Reason |
|----------------|------|-----------|--------|
| Bounded render in a transient monitored process (`spawn_monitor` plus `receive ... after` plus kill, mapped to `:render_timeout`/`:render_failed`) | service | request-response | `lib/` has no `Task`, `spawn` or timeout code (grep of `lib/`); `Render` only isolates raise/throw. Use research Pattern 3 and the closed `:render_timeout` type (`lib/fablebook/error.ex:15`, currently never emitted). `Task.async` links the caller; a brutal kill would propagate, so use unlinked `spawn_monitor`. |
| `Fablebook.HTML.Tokenizer` binary-pattern implementation | utility | transform | Only regex scanners exist (`lib/fablebook/rules.ex`, v0.8 sanitizer). Follow research and CONTEXT token shapes; use the `lazy_html` oracle and the fail-closed table as the spec. |
| Public behaviour definition (`@callback`, `@optional_callbacks`) | behaviour | config | No behaviour defined in `lib/` today. |
| StreamData generator for well-formed balanced HTML (attribute values containing `>`, `<`, quotes) | test support | transform | No HTML generator exists; the closest are the small `one_of`/`constant` helpers at `security_boundary_test.exs:462-471`. |
| Asserting Mix task output and process hygiene in a root test | test | n/a | No `Mix.shell` capture or process-count assertions in the tree. |

## Metadata

**Analog search scope:** `lib/`, `lib/mix/tasks/`, `test/` (contract, fablebook, support, planning), `hosts/operator/` (storybook, test, README), `bin/`, `docs/adr/`, `.github/workflows/ci.yml`, `.github/actions/setup/action.yml`, `.credo.exs`, `mix.exs`, both root locks and both host locks, Phase 12 commit `de4492f`.
**Files read in full or in targeted ranges:** about 40 (operator_bundle.ex 1-866, host task, host manifest task, compile.fablebook.ex, catalog.ex 1-370 and 570-662, render.ex, error.ex, manifest.ex, component_info.ex head, testing.ex head, cast.ex and url_state.ex heads, bundle_test.exs 1-652, golden, mutation_floor.exs, boundary script, prod verify script, sweep_evidence.ex excerpts, banned_calls_test.exs excerpts, tarball_test.exs, dependency_budget_test.exs, ci_shape_test.exs excerpts, prod_guard_test.exs, ADRs 0008, 0010, 0018, 0021, 0028, 0029).
**Pattern extraction date:** 2026-12-04
