defmodule Fablebook.Catalog do
  @moduledoc """
  Builds a catalog from one compiled Book and its compiled Story modules.

  The result is assembled on demand and contains only compiled module and
  function references declared by the Book. Request strings are resolved by
  exact comparison and are never converted to atoms or modules.

  The `journeys` field holds the Book canon's journeys resolved against the
  built Scenarios; a Book without canon, or a canon without a journey, holds an
  empty list.
  """

  alias Fablebook.{Canon, ComponentInfo, Error, Rules, Telemetry}

  @type scenario :: %{
          id: String.t(),
          function: atom(),
          arity: 0 | 1,
          module: module(),
          subject: map(),
          tier: atom(),
          story_id: String.t(),
          title: String.t(),
          description: String.t(),
          group: String.t() | nil,
          state: atom() | [atom()] | nil,
          tags: term(),
          citations: [%{kind: :persona | :job | :twin, id: String.t()}],
          waiver: map() | nil,
          source: %{file: String.t(), line: pos_integer()} | nil
        }

  @type story :: %{
          id: String.t(),
          module: module(),
          title: String.t(),
          subject: map(),
          tier: atom(),
          controls: map() | keyword() | nil,
          waiver: map() | nil,
          phone_waiver: map() | nil,
          section: String.t() | nil,
          state_classes: [atom()] | nil,
          viewports: [atom()] | nil,
          platform: atom() | nil,
          source: %{file: String.t(), line: pos_integer()} | nil,
          scenarios: [scenario()],
          scenario_groups: [{String.t() | nil, [scenario()]}]
        }
  @type page :: %{id: String.t(), title: String.t()}

  @type journey_step :: %{
          number: pos_integer(),
          title: String.t() | nil,
          description: String.t() | nil,
          action: String.t() | nil,
          outcome: %{label: String.t(), tone: String.t()} | nil,
          scenario: scenario() | nil
        }

  @type journey :: %{
          id: String.t(),
          title: String.t() | nil,
          body: binary(),
          status: String.t(),
          job_id: String.t() | nil,
          provenance_ids: [String.t()],
          steps: [journey_step()]
        }

  @type component :: %{
          id: String.t(),
          module: module(),
          function: atom(),
          tier: atom(),
          section: String.t(),
          story: story() | nil,
          status: atom(),
          attrs: [map()],
          candidates: [map()],
          fallback: map() | nil
        }

  @type coverage_finding :: %{
          status: :pass | :warning | :waived | :error,
          kind: :persona | :job | nil,
          id: String.t() | nil,
          story_id: String.t(),
          scenario_id: String.t(),
          issue: atom() | nil,
          error: Error.t() | nil
        }

  @type coverage_section :: %{
          section: String.t(),
          applicable: [atom()],
          covered: [atom()],
          waived: [atom()],
          gaps: [atom()]
        }

  @type coverage :: %{
          citations: %{
            status: :ok | :warning | :error | :not_run,
            findings: [coverage_finding()],
            waived: non_neg_integer()
          },
          orphan_personas: [String.t()] | :not_run,
          uncovered_jobs: [String.t()] | :not_run,
          sections: [coverage_section()]
        }

  @type catalog :: %{
          book: map(),
          pages: [page()],
          stories: [story()],
          components: [component()],
          canon: Canon.t() | nil,
          coverage: coverage(),
          journeys: [journey()]
        }

  @tiers [:primitive, :pattern, :area, :screen]
  @screen_states [:loading, :error, :empty]

  @journey_invalid "Canon journey is invalid"
  @journey_broken "A Journey cites a record absent from the Book canon"

  @doc "Builds the in-memory catalog from a fixed, compiled Book module without emitting telemetry."
  @spec build(module()) :: {:ok, catalog()} | {:error, Error.t()}
  def build(book_module) when is_atom(book_module),
    do: safe_build(book_module, &component_metadata/1)

  def build(_book_module),
    do:
      {:error,
       Error.new(:invalid_attrs, "Book declaration is invalid; provide a compiled Book module", %{
         kind: :book
       })}

  @doc false
  @spec build(module(), (module() -> term())) :: {:ok, catalog()} | {:error, Error.t()}
  def build(book_module, reader) when is_atom(book_module) and is_function(reader, 1),
    do: safe_build(book_module, reader)

  def build(_book_module, _reader),
    do:
      {:error, Error.new(:invalid_attrs, "Catalog reader options are invalid", %{kind: :reader})}

  @doc "Builds a Catalog at an observable application boundary."
  @spec load(module(), String.t()) :: {:ok, catalog()} | {:error, Error.t()}
  def load(book_module, source) when source in ["compile", "reload", "bundle"] do
    build_id = opaque_build_id()

    Telemetry.span([:fablebook, :catalog, :build], %{build_id: build_id, source: source}, fn ->
      result = build(book_module)
      {result, stop_metadata(result, build_id, source)}
    end)
  end

  def load(_book_module, _source),
    do: {:error, Error.new(:invalid_attrs, "Catalog load source is invalid", %{kind: :source})}

  defp safe_build(book_module, reader) do
    result = build_raw(book_module, reader)
    normalize_build_result(result)
  rescue
    _exception ->
      {:error,
       Error.new(
         :invalid_scenario,
         "A trusted Book or Story declaration could not be read; check the declaration callback and recompile",
         %{kind: :declaration}
       )}
  catch
    _kind, _reason ->
      {:error,
       Error.new(
         :invalid_scenario,
         "A trusted Book or Story declaration could not be read; check the declaration callback and recompile",
         %{kind: :declaration}
       )}
  end

  defp build_raw(book_module, reader) do
    with {:ok, declaration} <- book_declaration(book_module),
         {:ok, book} <- normalize_book(declaration, book_module),
         {:ok, canon} <- load_canon(book.canon),
         {:ok, modules} <- story_modules(book, book_module),
         {:ok, stories} <- build_stories(modules, book),
         :ok <- ensure_unique_ids(stories),
         {:ok, coverage} <- build_coverage(stories, canon),
         {:ok, journeys} <- resolve_journeys(canon, stories),
         {:ok, components} <- build_components(book.components, stories, reader) do
      {:ok,
       %{
         book: book,
         pages: book.pages,
         stories: stories,
         components: components,
         canon: canon,
         coverage: coverage,
         journeys: journeys
       }}
    else
      false -> {:error, :invalid_attrs}
      {:error, reason} -> {:error, reason}
      _ -> {:error, :invalid_attrs}
    end
  end

  defp normalize_build_result({:ok, catalog}), do: {:ok, catalog}

  defp normalize_build_result({:error, %Error{} = error}), do: {:error, error}

  defp normalize_build_result({:error, :story_not_found}) do
    {:error,
     Error.new(
       :story_not_found,
       "A trusted Book or declared Story is unavailable; check that each listed Story is compiled inside its Book namespace",
       %{kind: :story}
     )}
  end

  defp normalize_build_result({:error, :invalid_attrs}) do
    {:error,
     Error.new(
       :invalid_attrs,
       "Book declarations or component attributes are invalid; check required identifiers, tiers, sections, and fallback values",
       %{kind: :book}
     )}
  end

  defp normalize_build_result({:error, :unsupported_subject}) do
    {:error,
     Error.new(
       :unsupported_subject,
       "A Story subject is unsupported; use a function capture with arity 1 or a LiveView component module",
       %{kind: :subject}
     )}
  end

  defp normalize_build_result({:error, {:duplicate_id, %{kind: :story, id: id}}}) do
    {:error,
     Error.new(
       :invalid_scenario,
       "Story identities collide in this Book; rename one Story so each generated route ID is unique",
       %{kind: :story, id: id}
     )}
  end

  defp normalize_build_result(
         {:error, {:duplicate_id, %{kind: :scenario, story_id: story_id, id: id}}}
       ) do
    {:error,
     Error.new(
       :invalid_scenario,
       "Scenario identities collide in this Story; rename one Scenario function so each route ID is unique",
       %{kind: :scenario, story_id: story_id, id: id}
     )}
  end

  defp normalize_build_result({:error, :invalid_scenario}) do
    {:error,
     Error.new(
       :invalid_scenario,
       "A Story or Scenario declaration is invalid; check its subject, Scenario function, title, description, and group",
       %{kind: :scenario}
     )}
  end

  defp normalize_build_result(_result) do
    {:error,
     Error.new(
       :invalid_scenario,
       "A trusted Book or Story declaration could not be read; check the declaration callback and recompile",
       %{kind: :declaration}
     )}
  end

  defp stop_metadata({:ok, catalog}, build_id, source) do
    %{
      build_id: build_id,
      source: source,
      outcome: :ok,
      story_count: length(catalog.stories),
      scenario_count: Enum.reduce(catalog.stories, 0, &(length(&1.scenarios) + &2))
    }
  end

  defp stop_metadata({:error, %Error{type: type}}, build_id, source) do
    %{build_id: build_id, source: source, outcome: :error, error_type: type}
  end

  defp opaque_build_id do
    :crypto.strong_rand_bytes(8)
    |> :binary.decode_unsigned()
    |> max(1)
  end

  @doc "Returns stable Book and Story fingerprints, using BEAM bytes for compiled modules."
  @spec membership(module()) ::
          {:ok, %{(module() | String.t()) => binary()}} | {:error, Error.t() | atom()}
  def membership(book_module) when is_atom(book_module) do
    with {:ok, declaration} <- book_declaration(book_module),
         {:ok, book} <- normalize_book(declaration, book_module),
         {:ok, canon} <- load_canon(book.canon),
         {:ok, modules} <- story_modules(book, book_module) do
      with {:ok, module_digests} <- membership_for([book_module | modules]) do
        {:ok, Map.merge(module_digests, canon_digests(canon))}
      end
    end
  end

  def membership(_book_module), do: {:error, :invalid_book}

  defp membership_for(modules) do
    Enum.reduce_while(modules, {:ok, %{}}, fn module, {:ok, acc} ->
      case module_digest(module) do
        {:ok, digest} -> {:cont, {:ok, Map.put(acc, module, digest)}}
        :error -> {:halt, {:error, :invalid_story}}
      end
    end)
  end

  defp canon_digests(nil), do: %{}

  defp canon_digests(%Canon{digests: digests}) do
    Map.new(digests, fn {path, digest} -> {"canon:" <> path, digest} end)
  end

  defp load_canon(nil), do: {:ok, nil}
  defp load_canon(%{} = declaration), do: Canon.load(declaration)

  @doc false
  def topic(book_module) when is_atom(book_module),
    do: "fablebook:catalog:#{inspect(book_module)}"

  @doc false
  def compiled_modules(otp_app) when is_atom(otp_app) do
    case compiled_application_modules(otp_app) do
      {:ok, modules} -> {:ok, Enum.sort_by(modules, &Atom.to_string/1)}
      :error -> {:error, :unknown_application}
    end
  end

  def compiled_modules(_otp_app), do: {:error, :unknown_application}

  @doc "Resolves a route selection using exact strings from the compiled catalog."
  @spec resolve(catalog(), String.t(), String.t(), String.t()) :: {:ok, scenario()} | :error
  def resolve(%{book: %{id: book_id}, stories: stories}, book_id, story_id, scenario_id)
      when is_binary(book_id) and is_binary(story_id) and is_binary(scenario_id) do
    Enum.find_value(stories, :error, &matching_story(&1, story_id, scenario_id))
  end

  def resolve(_catalog, _book_id, _story_id, _scenario_id), do: :error

  defp matching_story(%{id: story_id, scenarios: scenarios}, story_id, scenario_id) do
    Enum.find_value(scenarios, &matching_scenario(&1, scenario_id))
  end

  defp matching_story(_story, _story_id, _scenario_id), do: nil

  defp matching_scenario(%{id: scenario_id} = scenario, scenario_id), do: {:ok, scenario}
  defp matching_scenario(_scenario, _scenario_id), do: nil

  @doc "Returns the Book only when its complete fixed route ID matches."
  @spec resolve_book(catalog(), String.t()) :: {:ok, map()} | :error
  def resolve_book(%{book: %{id: id} = book}, id) when is_binary(id), do: {:ok, book}
  def resolve_book(_catalog, _id), do: :error

  @doc "Returns a checked project-relative source location for a compiled Story or Scenario row."
  @spec relative_source(story() | scenario(), String.t()) ::
          {:ok, %{file: String.t(), line: pos_integer()}} | {:error, Error.t()}
  def relative_source(%{source: %{file: file, line: line}}, project_root)
      when is_binary(file) and is_integer(line) and line > 0 and is_binary(project_root) do
    with true <- unambiguous_absolute_path?(file),
         true <- String.trim(project_root) != "" and Path.type(project_root) == :absolute,
         root <- Path.expand(project_root),
         source <- Path.expand(file),
         relative <- Path.relative_to(source, root),
         true <- contained_relative_path?(relative) do
      {:ok, %{file: relative, line: line}}
    else
      _ -> missing_source()
    end
  rescue
    _ -> missing_source()
  end

  def relative_source(_row, _project_root), do: missing_source()

  defp unambiguous_absolute_path?(path) do
    Path.type(path) == :absolute and not String.contains?(path, <<0>>) and
      path
      |> String.split(~r{[\\/]+}, trim: true)
      |> Enum.all?(&(&1 not in [".", ".."]))
  end

  defp contained_relative_path?(relative) do
    Path.type(relative) == :relative and relative not in ["", "."] and
      relative
      |> String.split(~r{[\\/]+}, trim: true)
      |> Enum.all?(&(&1 not in [".", ".."]))
  end

  defp missing_source do
    {:error,
     Error.new(
       :evidence_missing,
       "Compiled source provenance is missing or outside the project root",
       %{kind: :source}
     )}
  end

  defp book_declaration(book_module) do
    with {:module, ^book_module} <- :code.ensure_loaded(book_module),
         true <- function_exported?(book_module, :__fablebook_book__, 0) do
      {:ok, book_module.__fablebook_book__()}
    else
      _ -> {:error, :story_not_found}
    end
  end

  defp normalize_book(
         %{id: id, title: title, description: description, path: path} = metadata,
         module
       )
       when is_binary(id) and id != "" and is_binary(title) and is_binary(description) and
              is_binary(path) do
    modules = Map.get(metadata, :story_modules, [])
    otp_app = Map.get(metadata, :otp_app)
    namespace = Map.get(metadata, :namespace)
    stylesheet = Map.get(metadata, :catalog_stylesheet)
    illustrations = Map.get(metadata, :persona_illustrations, %{})
    tasks = Map.get(metadata, :persona_tasks, %{})
    look_book = Map.get(metadata, :look_book, [])
    signal_note = Map.get(metadata, :signal_note)
    type_samples = Map.get(metadata, :type_samples, %{})
    term_icons = Map.get(metadata, :term_icons, %{})
    term_personas = Map.get(metadata, :term_personas, %{})
    job_icons = Map.get(metadata, :job_icons, %{})
    term_groups = Map.get(metadata, :term_groups, [])

    with true <- valid_catalog_stylesheet?(stylesheet),
         true <- valid_persona_tasks?(tasks),
         :ok <-
           book_option(
             valid_look_book?(look_book),
             :look_book,
             "a list of {title, story_id, scenario_id, component_module} tuples"
           ),
         :ok <-
           book_option(
             is_nil(signal_note) or (is_binary(signal_note) and signal_note != ""),
             :signal_note,
             "a non-empty sentence"
           ),
         :ok <-
           book_option(
             valid_string_map?(type_samples),
             :type_samples,
             "a map of token paths to sample strings"
           ),
         true <- is_list(term_groups),
         true <-
           Enum.all?(term_groups, fn
             {title, ids} when is_binary(title) and is_list(ids) -> Enum.all?(ids, &is_binary/1)
             _ -> false
           end),
         true <- valid_string_map?(term_personas),
         true <- valid_string_map?(term_icons),
         true <- valid_string_map?(job_icons),
         true <- is_map(illustrations),
         true <-
           Enum.all?(illustrations, fn {id, render} ->
             is_binary(id) and is_function(render, 1)
           end),
         :ok <- validate_story_source(modules, otp_app, namespace, module),
         {:ok, pages} <- normalize_pages(Map.get(metadata, :pages, [])),
         {:ok, components} <-
           normalize_component_declarations(Map.get(metadata, :components, [])),
         {:ok, bundle} <- normalize_bundle(Map.get(metadata, :bundle, [])),
         {:ok, canon} <- normalize_canon(Map.get(metadata, :canon)) do
      {:ok,
       %{
         id: id,
         title: title,
         description: description,
         path: path,
         module: module,
         otp_app: otp_app,
         namespace: namespace,
         catalog_stylesheet: stylesheet,
         persona_illustrations: illustrations,
         persona_tasks: tasks,
         look_book: look_book,
         signal_note: signal_note,
         type_samples: type_samples,
         term_icons: term_icons,
         term_personas: term_personas,
         job_icons: job_icons,
         term_groups: term_groups,
         story_modules: modules,
         discovery?: modules == :discover,
         pages: pages,
         components: components,
         bundle: bundle,
         canon: canon
       }}
    else
      {:error, :story_not_found} = error -> error
      {:error, %Error{}} = error -> error
      _ -> {:error, :invalid_attrs}
    end
  end

  defp normalize_book(_metadata, _module), do: {:error, :invalid_attrs}

  defp book_option(true, _option, _shape), do: :ok

  defp book_option(false, option, shape) do
    {:error,
     Error.new(:invalid_attrs, "The Book option #{option}: is invalid; declare #{shape}", %{
       kind: :book,
       option: option
     })}
  end

  defp valid_string_map?(entries) do
    is_map(entries) and
      Enum.all?(entries, fn {id, value} -> is_binary(id) and is_binary(value) end)
  end

  defp valid_persona_tasks?(tasks) when is_map(tasks) do
    Enum.all?(tasks, fn
      {id, entries} when is_binary(id) and is_list(entries) ->
        Enum.all?(entries, fn
          {label, story, scenario, icon} when is_binary(icon) or is_nil(icon) ->
            Enum.all?([label, story, scenario], &(is_binary(&1) and &1 != ""))

          _ ->
            false
        end)

      _ ->
        false
    end)
  end

  defp valid_persona_tasks?(_), do: false

  defp valid_look_book?(plates) when is_list(plates) do
    Enum.all?(plates, fn
      {title, story, scenario, component}
      when is_atom(component) and not is_nil(component) and not is_boolean(component) ->
        Enum.all?([title, story, scenario], &(is_binary(&1) and &1 != ""))

      _ ->
        false
    end)
  end

  defp valid_look_book?(_), do: false

  defp valid_catalog_stylesheet?(nil), do: true

  defp valid_catalog_stylesheet?(path) when is_binary(path) do
    Regex.match?(~r{\A/(?:[a-zA-Z0-9_-]+/)*[a-zA-Z0-9_-]+\.css\z}, path)
  end

  defp valid_catalog_stylesheet?(_), do: false

  defp normalize_canon(nil), do: {:ok, nil}

  defp normalize_canon(canon) when is_list(canon) do
    if Keyword.keyword?(canon), do: normalize_canon(Map.new(canon)), else: canon_error()
  end

  defp normalize_canon(%{brand: brand, product: product} = canon) when map_size(canon) == 2 do
    with :ok <- safe_canon_path(brand),
         :ok <- safe_canon_path(product) do
      {:ok, %{brand: brand, product: product}}
    end
  end

  defp normalize_canon(_canon), do: canon_error()

  defp safe_canon_path(path) when is_binary(path) do
    cond do
      String.trim(path) == "" -> canon_error()
      :binary.match(path, <<0>>) != :nomatch -> canon_error()
      Path.type(path) != :relative -> canon_error()
      String.starts_with?(path, "~") -> canon_error()
      Enum.any?(Path.split(path), &(&1 in ["", ".", ".."])) -> canon_error()
      true -> :ok
    end
  end

  defp safe_canon_path(_path), do: canon_error()

  defp canon_error do
    {:error,
     Error.new(
       :path_rejected,
       "Canon declaration is invalid; declare a brand and product relative path",
       %{kind: :canon, fix: ~s(Use canon: [brand: "design/brand", product: "design/product"])}
     )}
  end

  defp validate_story_source(modules, otp_app, namespace, book_module) do
    cond do
      not valid_story_source?(modules, otp_app, namespace, book_module) ->
        {:error, :invalid_attrs}

      not valid_story_modules?(modules, book_module) ->
        {:error, :story_not_found}

      true ->
        :ok
    end
  end

  defp valid_story_source?(modules, _otp_app, _namespace, _book_module) when is_list(modules),
    do: true

  defp valid_story_source?(:discover, otp_app, namespace, book_module) do
    is_atom(otp_app) and is_atom(namespace) and namespace_within_book?(namespace, book_module)
  end

  defp valid_story_source?(_modules, _otp_app, _namespace, _book_module), do: false

  defp valid_story_modules?(modules, book_module) do
    case modules do
      :discover -> true
      modules when is_list(modules) -> Enum.all?(modules, &trusted_story_module?(&1, book_module))
      _ -> false
    end
  end

  defp normalize_bundle(options)
       when is_list(options) or (is_map(options) and not is_struct(options)) do
    pairs = Enum.to_list(options)

    with true <- Enum.all?(pairs, &bundle_pair?/1),
         keys = Enum.map(pairs, &elem(&1, 0)),
         true <- keys == Enum.uniq(keys) do
      {:ok, %{module: Keyword.get(pairs, :module), redact: Keyword.get(pairs, :redact)}}
    else
      _ -> :error
    end
  end

  defp normalize_bundle(_options), do: :error

  defp bundle_pair?({:module, module}), do: named_atom?(module)

  defp bundle_pair?({:redact, {module, function}}),
    do: named_atom?(module) and named_atom?(function)

  defp bundle_pair?(_pair), do: false

  defp named_atom?(value), do: is_atom(value) and value not in [nil, true, false]

  defp normalize_pages(pages) when is_list(pages) do
    normalized =
      Enum.reduce_while(pages, {:ok, []}, fn
        %{id: id, title: title} = page, {:ok, acc}
        when is_binary(id) and id != "" and is_binary(title) and title != "" ->
          if Map.has_key?(page, :subject) or Map.has_key?(page, :scenarios) do
            {:halt, :error}
          else
            {:cont, {:ok, [%{id: id, title: title} | acc]}}
          end

        _page, _acc ->
          {:halt, :error}
      end)

    case normalized do
      {:ok, pages} ->
        pages = Enum.reverse(pages)

        if length(Enum.uniq_by(pages, & &1.id)) == length(pages),
          do: {:ok, pages},
          else: :error

      :error ->
        :error
    end
  end

  defp normalize_pages(_pages), do: :error

  defp normalize_component_declarations(declarations) when is_list(declarations) do
    Enum.reduce_while(declarations, {:ok, []}, fn declaration, {:ok, acc} ->
      case normalize_component_declaration(declaration) do
        {:ok, component} -> {:cont, {:ok, [component | acc]}}
        :error -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, components} ->
        components = Enum.reverse(components)

        if length(Enum.uniq_by(components, & &1.id)) == length(components),
          do: {:ok, components},
          else: :error

      :error ->
        :error
    end
  end

  defp normalize_component_declarations(_declarations), do: :error

  defp normalize_component_declaration(
         %{
           id: id,
           subject: %{module: module, function: function, arity: 1},
           tier: tier,
           section: section
         } = declaration
       ) do
    if valid_component_declaration?(id, module, function, tier, section, declaration) do
      {:ok, normalized_component_declaration(id, module, function, tier, section, declaration)}
    else
      :error
    end
  end

  defp normalize_component_declaration(_declaration), do: :error

  defp valid_component_declaration?(id, module, function, tier, section, declaration) do
    valid_component_identity?(id) and valid_component_subject?(module, function) and
      tier in @tiers and valid_component_section?(section) and
      valid_component_fallback?(declaration) and valid_component_keys?(declaration)
  end

  defp valid_component_identity?(id), do: is_binary(id) and id != ""
  defp valid_component_subject?(module, function), do: is_atom(module) and is_atom(function)
  defp valid_component_section?(section), do: is_binary(section) and section != ""

  defp valid_component_fallback?(declaration),
    do: not is_map_key(declaration, :fallback) or is_map(declaration.fallback)

  defp valid_component_keys?(declaration),
    do: Map.keys(declaration) -- [:id, :subject, :tier, :section, :fallback] == []

  defp normalized_component_declaration(id, module, function, tier, section, declaration) do
    %{
      id: id,
      module: module,
      function: function,
      tier: tier,
      section: section,
      fallback: Map.get(declaration, :fallback)
    }
  end

  defp build_components(declarations, stories, reader) do
    story_by_subject =
      Map.new(stories, fn story ->
        subject = story_subject(story)
        {subject, story}
      end)

    declarations
    |> Enum.with_index()
    |> Enum.reduce_while({:ok, []}, fn {declaration, index}, {:ok, acc} ->
      case build_component(declaration, index, story_by_subject, reader) do
        {:ok, component} -> {:cont, {:ok, [component | acc]}}
        {:error, reason} -> {:halt, {:error, reason}}
      end
    end)
    |> case do
      {:ok, components} ->
        ordered =
          components
          |> Enum.reverse()
          |> Enum.sort_by(fn component ->
            {Enum.find_index(@tiers, &(&1 == component.tier)), component.order}
          end)
          |> Enum.map(&Map.delete(&1, :order))

        {:ok, ordered}

      error ->
        error
    end
  end

  defp build_component(declaration, index, story_by_subject, reader) do
    identity = {declaration.module, declaration.function}

    fallbacks =
      if is_map(declaration.fallback), do: %{identity => declaration.fallback}, else: %{}

    case ComponentInfo.resolve(declaration.module, declaration.function, fallbacks, reader) do
      {:ok, %{status: status, metadata: metadata, fallback: fallback}} ->
        attrs = component_attrs(metadata)

        component =
          declaration
          |> Map.put(:story, Map.get(story_by_subject, identity))
          |> Map.put(:status, status)
          |> Map.put(:attrs, attrs)
          |> Map.put(:candidates, component_candidates(attrs))
          |> Map.put(:fallback, fallback)
          |> Map.put(:order, index)

        {:ok, component}

      {:error, :invalid_component} ->
        {:error, :unsupported_subject}

      {:error, _reason} ->
        {:error, :invalid_attrs}
    end
  end

  defp component_attrs(metadata) when is_map(metadata), do: Map.get(metadata, :attrs, [])
  defp component_attrs(_metadata), do: []

  defp component_metadata(module), do: module.__components__()

  defp story_subject(%{subject: %{module: module, function: function}}),
    do: {module, function}

  defp story_subject(_story), do: nil

  defp component_candidates(attrs) do
    Enum.flat_map(attrs, fn attr ->
      case ComponentInfo.candidate(attr) do
        {:declared, candidate} -> [Map.put(candidate, :name, attr.name)]
        :none when attr.required -> [%{name: attr.name, source: :none}]
        :none -> []
      end
    end)
  end

  defp trusted_story_module?(story_module, book_module) when is_atom(story_module) do
    prefix = Atom.to_string(book_module) <> "."

    String.starts_with?(Atom.to_string(story_module), prefix) and
      match?({:module, ^story_module}, :code.ensure_loaded(story_module)) and
      function_exported?(story_module, :__fablebook_story__, 0)
  end

  defp trusted_story_module?(_story_module, _book_module), do: false

  defp story_modules(%{discovery?: false, story_modules: modules}, _book_module),
    do: {:ok, modules}

  defp story_modules(%{otp_app: otp_app, namespace: namespace}, _book_module) do
    case application_modules(otp_app) do
      modules when is_list(modules) ->
        prefix = Atom.to_string(namespace) <> "."

        stories =
          modules
          |> Enum.filter(&(is_atom(&1) and String.starts_with?(Atom.to_string(&1), prefix)))
          |> Enum.sort_by(&Atom.to_string/1)
          |> Enum.filter(fn module ->
            match?({:module, ^module}, :code.ensure_loaded(module)) and
              function_exported?(module, :__fablebook_story__, 0)
          end)

        {:ok, stories}

      _ ->
        {:error, :story_not_found}
    end
  end

  defp application_modules(otp_app) do
    case compiled_application_modules(otp_app) do
      {:ok, modules} -> modules
      :error -> Application.spec(otp_app, :modules)
    end
  end

  defp compiled_application_modules(otp_app) do
    if Process.whereis(Mix.ProjectStack) && Mix.Project.config()[:app] == otp_app do
      ebin = Path.join(Mix.Project.app_path(), "ebin")
      modules = ebin |> Path.join("*.beam") |> Path.wildcard() |> Enum.flat_map(&beam_module/1)
      {:ok, modules}
    else
      :error
    end
  end

  defp beam_module(path) do
    case :beam_lib.info(String.to_charlist(path)) do
      info when is_list(info) ->
        case Keyword.get(info, :module) do
          module when is_atom(module) -> [module]
          _ -> []
        end

      _ ->
        []
    end
  end

  @doc false
  def story_id(module, %{discovery?: false}, metadata_id) do
    expected = module |> Module.split() |> List.last() |> Macro.underscore()
    if metadata_id == expected, do: {:ok, metadata_id}, else: :error
  end

  def story_id(module, %{namespace: namespace}, _metadata_id) do
    namespace_parts = Module.split(namespace)
    module_parts = Module.split(module)

    case Enum.split(module_parts, length(namespace_parts)) do
      {^namespace_parts, [_ | _] = story_parts} ->
        id = Enum.map_join(story_parts, "/", &Macro.underscore/1)
        {:ok, id}

      _ ->
        :error
    end
  end

  defp namespace_within_book?(namespace, book_module) do
    namespace_name = Atom.to_string(namespace)
    book_name = Atom.to_string(book_module)

    namespace_name == book_name or String.starts_with?(namespace_name, book_name <> ".")
  end

  defp module_digest(module) do
    with {:module, ^module} <- :code.ensure_loaded(module),
         {:ok, fingerprint} <- module_fingerprint(module) do
      {:ok, fingerprint}
    else
      _ -> :error
    end
  end

  defp module_fingerprint(module) do
    case :code.which(module) do
      path when is_list(path) and path != [] ->
        with {:ok, beam} <- File.read(List.to_string(path)),
             do: {:ok, :crypto.hash(:sha256, beam)}

      _in_memory_module ->
        in_memory_module_fingerprint(module)
    end
  end

  defp in_memory_module_fingerprint(module) do
    metadata = in_memory_catalog_metadata(module)

    if is_map(metadata) do
      {:ok, :crypto.hash(:sha256, :erlang.term_to_binary(metadata))}
    else
      :error
    end
  rescue
    _ -> :error
  catch
    _, _ -> :error
  end

  defp in_memory_catalog_metadata(module) do
    cond do
      function_exported?(module, :__fablebook_story__, 0) -> module.__fablebook_story__()
      function_exported?(module, :__fablebook_book__, 0) -> module.__fablebook_book__()
      true -> nil
    end
  end

  defp build_stories(modules, book) do
    Enum.reduce_while(modules, {:ok, []}, fn module, {:ok, acc} ->
      case build_story(module, book) do
        {:ok, story} -> {:cont, {:ok, [story | acc]}}
        {:error, reason} -> {:halt, {:error, reason}}
      end
    end)
    |> case do
      {:ok, stories} -> {:ok, Enum.reverse(stories)}
      error -> error
    end
  end

  defp build_story(module, book) do
    metadata = module.__fablebook_story__()

    with %{id: metadata_id, scenarios: scenarios, subject: subject, tier: tier}
         when is_binary(metadata_id) and is_list(scenarios) <- metadata,
         :ok <- validate_subject(subject),
         {:ok, id} <- story_id(module, book, metadata_id),
         {:ok, entries} <-
           build_scenarios(
             module,
             id,
             Map.get(metadata, :subject),
             Map.get(metadata, :tier),
             scenarios
           ) do
      {:ok,
       %{
         id: id,
         module: module,
         title: humanize(id),
         subject: subject,
         tier: tier,
         controls: Map.get(metadata, :controls),
         waiver: Map.get(metadata, :waiver),
         phone_waiver: Map.get(metadata, :phone_waiver),
         section: Map.get(metadata, :section),
         state_classes: Map.get(metadata, :state_classes),
         viewports: Map.get(metadata, :viewports),
         platform: Map.get(metadata, :platform),
         source: Map.get(metadata, :source),
         scenarios: entries,
         scenario_groups: group_scenarios(entries)
       }}
    else
      {:error, :unsupported_subject} -> {:error, :unsupported_subject}
      _ -> {:error, :invalid_scenario}
    end
  end

  defp validate_subject(%{module: module, function: function, arity: 1, kind: :component})
       when is_atom(module) and is_atom(function),
       do: :ok

  defp validate_subject(%{module: module, function: nil, arity: nil, kind: :module})
       when is_atom(module) and module not in [nil, true, false],
       do: :ok

  defp validate_subject(_subject), do: {:error, :unsupported_subject}

  defp build_scenarios(module, story_id, subject, tier, scenarios) do
    Enum.reduce_while(scenarios, {:ok, []}, fn scenario, {:ok, acc} ->
      case build_scenario(module, story_id, subject, tier, scenario) do
        {:ok, entry} -> {:cont, {:ok, [entry | acc]}}
        :error -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, entries} -> {:ok, Enum.reverse(entries)}
      :error -> :error
    end
  end

  defp build_scenario(
         module,
         story_id,
         subject,
         tier,
         %{function: function, arity: arity, metadata: metadata} = scenario
       )
       when is_atom(function) and arity in [0, 1] and is_map(metadata) do
    title = Map.get(metadata, :title, Map.get(metadata, :desc))
    description = Map.get(metadata, :desc)
    group = Map.get(metadata, :group)

    if valid_scenario?(module, function, arity, title, description, group) do
      {:ok,
       %{
         id: Atom.to_string(function),
         function: function,
         arity: arity,
         module: module,
         subject: subject,
         tier: tier,
         story_id: story_id,
         title: title,
         description: description,
         group: if(is_atom(group), do: Atom.to_string(group), else: group),
         state: Map.get(metadata, :state),
         tags: Map.get(metadata, :tags),
         citations: scenario_citations(metadata),
         waiver: Map.get(metadata, :waiver),
         source: Map.get(scenario, :source)
       }}
    else
      :error
    end
  end

  defp build_scenario(_module, _story_id, _subject, _tier, _scenario), do: :error

  defp scenario_citations(metadata) do
    Enum.flat_map([:persona, :job, :twin], fn kind ->
      metadata
      |> Map.get(kind)
      |> citation_ids()
      |> Enum.map(&%{kind: kind, id: &1})
    end)
  end

  defp citation_ids(id) when is_binary(id), do: [id]
  defp citation_ids(ids) when is_list(ids), do: Enum.filter(ids, &is_binary/1)
  defp citation_ids(_value), do: []

  defp valid_scenario?(module, function, arity, title, description, group) do
    is_binary(title) and is_binary(description) and description != "" and
      (is_nil(group) or is_binary(group) or is_atom(group)) and
      function_exported?(module, function, arity)
  end

  defp group_scenarios(scenarios) do
    {order, grouped} =
      Enum.reduce(scenarios, {[], %{}}, fn scenario, {order, grouped} ->
        group = scenario.group

        if Map.has_key?(grouped, group) do
          {order, Map.update!(grouped, group, &[scenario | &1])}
        else
          {[group | order], Map.put(grouped, group, [scenario])}
        end
      end)

    order
    |> Enum.reverse()
    |> Enum.map(fn group -> {group, grouped |> Map.fetch!(group) |> Enum.reverse()} end)
  end

  @doc false
  @spec coverage([story()], Canon.t() | nil) :: coverage()
  def coverage(stories, canon) when is_list(stories) do
    personas = canon_entries(canon, "persona")
    jobs = canon_entries(canon, "job")

    %{
      citations: citation_coverage(stories, canon, personas, jobs),
      orphan_personas: if(canon, do: uncovered_ids(personas, stories, :persona), else: :not_run),
      uncovered_jobs: if(canon, do: uncovered_ids(jobs, stories, :job), else: :not_run),
      sections: section_coverage(stories)
    }
  end

  def coverage(_stories, _canon) do
    %{
      citations: %{status: :not_run, findings: [], waived: 0},
      orphan_personas: :not_run,
      uncovered_jobs: :not_run,
      sections: []
    }
  end

  defp citation_coverage(_stories, nil, _personas, _jobs),
    do: %{status: :not_run, findings: [], waived: 0}

  defp citation_coverage(stories, %Canon{}, personas, jobs) do
    {findings, waived} = citation_findings(stories, personas, jobs)

    %{
      status: citation_status(findings, personas),
      findings: sort_findings(findings),
      waived: waived
    }
  end

  defp build_coverage(stories, nil), do: {:ok, coverage(stories, nil)}

  defp build_coverage(stories, %Canon{} = canon) do
    personas = canon_entries(canon, "persona")
    jobs = canon_entries(canon, "job")
    {findings, _waived} = citation_findings(stories, personas, jobs)

    case Enum.find(findings, &(&1.status == :error)) do
      nil -> {:ok, coverage(stories, canon)}
      %{error: %Error{} = error} -> {:error, error}
    end
  end

  defp resolve_journeys(nil, _stories), do: {:ok, []}

  defp resolve_journeys(%Canon{entries: entries} = canon, stories) do
    scenarios = index_scenarios(stories)
    personas = canon_entries(canon, "persona")
    jobs = canon_entries(canon, "job")

    entries
    |> Enum.filter(&(&1.kind == "journey"))
    |> Enum.reduce_while({:ok, []}, fn entry, {:ok, acc} ->
      case resolve_journey(entry, scenarios, personas, jobs) do
        {:ok, journey} -> {:cont, {:ok, [journey | acc]}}
        {:error, %Error{} = error} -> {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, journeys} -> {:ok, Enum.sort_by(journeys, & &1.id)}
      error -> error
    end
  end

  defp index_scenarios(stories) do
    for story <- stories, scenario <- story.scenarios, into: %{} do
      {{scenario.story_id, scenario.id}, scenario}
    end
  end

  defp resolve_journey(entry, scenarios, personas, jobs) do
    with {:ok, title} <- journey_title(entry),
         {:ok, job_id} <- journey_job(entry, jobs),
         {:ok, provenance_ids} <- journey_provenance(entry, personas),
         {:ok, steps} <- journey_steps(entry, scenarios) do
      {:ok,
       %{
         id: entry.id,
         title: title,
         body: entry.body,
         status: entry.status,
         job_id: job_id,
         provenance_ids: provenance_ids,
         steps: steps
       }}
    end
  end

  defp journey_title(entry) do
    case Map.get(entry.data, "title") do
      title when is_binary(title) and title != "" ->
        {:ok, title}

      title ->
        {:error,
         journey_error(
           :canon_invalid,
           entry,
           "title",
           title,
           "Write a nonempty title for the Journey."
         )}
    end
  end

  defp journey_job(entry, jobs) do
    case Map.fetch(entry.data, "job") do
      :error ->
        {:error,
         journey_error(:canon_invalid, entry, "job", nil, "Add the job this Journey serves.")}

      {:ok, job} when is_binary(job) and job != "" ->
        if Map.has_key?(jobs, job),
          do: {:ok, job},
          else:
            {:error,
             journey_broken(entry, "job", job, "Cite a job that exists in the Book canon.")}

      {:ok, job} ->
        {:error,
         journey_error(:canon_invalid, entry, "job", job, "Write job as a nonempty string.")}
    end
  end

  defp journey_provenance(entry, personas) do
    case Map.fetch(entry.data, "provenance") do
      :error ->
        {:error,
         journey_error(
           :canon_invalid,
           entry,
           "provenance",
           nil,
           "Add the persona that starts this Journey."
         )}

      {:ok, []} ->
        {:error,
         journey_error(
           :canon_invalid,
           entry,
           "provenance",
           [],
           "Name at least one persona in provenance."
         )}

      {:ok, provenance} when is_list(provenance) ->
        provenance_ids(entry, provenance, personas)

      {:ok, provenance} ->
        {:error,
         journey_error(
           :canon_invalid,
           entry,
           "provenance",
           provenance,
           "Write provenance as a list of persona ids."
         )}
    end
  end

  defp provenance_ids(entry, provenance, personas) do
    if Enum.all?(provenance, &is_binary/1),
      do: provenance_against_canon(entry, provenance, personas),
      else:
        {:error,
         journey_error(
           :canon_invalid,
           entry,
           "provenance",
           provenance,
           "Write provenance as a list of persona ids."
         )}
  end

  defp provenance_against_canon(entry, provenance, personas) do
    case Enum.reject(provenance, &Map.has_key?(personas, &1)) do
      [] ->
        {:ok, provenance}

      missing ->
        {:error,
         journey_broken(
           entry,
           "provenance",
           missing,
           "Cite a persona that exists in the Book canon."
         )}
    end
  end

  defp journey_steps(entry, scenarios) do
    case Map.fetch(entry.data, "steps") do
      :error ->
        {:error,
         journey_error(
           :canon_invalid,
           entry,
           "steps",
           nil,
           "Add the ordered steps of this Journey."
         )}

      {:ok, steps} when is_list(steps) and steps != [] ->
        resolve_steps(entry, steps, scenarios)

      {:ok, steps} ->
        {:error, journey_error(:canon_invalid, entry, "steps", steps, "Add at least one step.")}
    end
  end

  defp resolve_steps(entry, steps, scenarios) do
    steps
    |> Enum.with_index(1)
    |> Enum.reduce_while({:ok, [], MapSet.new()}, fn {step, number}, {:ok, acc, seen} ->
      case resolve_step(entry, step, number, scenarios, seen) do
        {:ok, resolved, key} -> {:cont, {:ok, [resolved | acc], MapSet.put(seen, key)}}
        {:error, %Error{} = error} -> {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, resolved, _seen} ->
        steps = Enum.reverse(resolved)

        case List.last(steps) do
          %{action: action} = last when is_binary(action) ->
            {:error,
             step_error(
               :canon_invalid,
               entry,
               last.number,
               last.title,
               "action",
               action,
               "The final step is terminal; remove its action."
             )}

          _ ->
            {:ok, steps}
        end

      error ->
        error
    end
  end

  defp resolve_step(entry, step, number, scenarios, seen) when is_map(step) do
    title = Map.get(step, "title")

    with {:ok, title} <- step_title(entry, number, title),
         {:ok, description} <- step_optional_string(entry, step, number, title, "description"),
         {:ok, action} <- step_optional_string(entry, step, number, title, "action"),
         {:ok, outcome} <- step_outcome(entry, step, number, title),
         {:ok, reference} <- step_reference(entry, step, number, title),
         {:ok, scenario} <- step_scenario(entry, reference, number, title, scenarios) do
      key = {scenario.story_id, scenario.id}

      if MapSet.member?(seen, key) do
        {:error,
         step_error(
           :canon_invalid,
           entry,
           number,
           title,
           "scenario",
           reference,
           "Each step must reference a different Scenario."
         )}
      else
        {:ok, step_map(number, title, description, action, outcome, scenario), key}
      end
    end
  end

  defp resolve_step(entry, _step, number, _scenarios, _seen) do
    {:error,
     step_error(
       :canon_invalid,
       entry,
       number,
       nil,
       "steps",
       nil,
       "Write each step as a map with a title and a scenario."
     )}
  end

  defp step_title(_entry, _number, title) when is_binary(title) and title != "", do: {:ok, title}

  defp step_title(entry, number, title) do
    {:error,
     step_error(
       :canon_invalid,
       entry,
       number,
       title,
       "title",
       title,
       "Give the step a nonempty title."
     )}
  end

  defp step_reference(entry, step, number, title) do
    case Map.fetch(step, "scenario") do
      :error ->
        {:error,
         step_error(
           :canon_invalid,
           entry,
           number,
           title,
           "scenario",
           nil,
           "Add the Scenario this step shows as <story_id>/<scenario_id>."
         )}

      {:ok, reference} when is_binary(reference) and reference != "" ->
        {:ok, reference}

      {:ok, reference} ->
        {:error,
         step_error(
           :canon_invalid,
           entry,
           number,
           title,
           "scenario",
           reference,
           "Write the Scenario reference as <story_id>/<scenario_id>."
         )}
    end
  end

  defp step_scenario(entry, reference, number, title, scenarios) do
    case Map.fetch(scenarios, split_reference(reference)) do
      {:ok, scenario} -> {:ok, scenario}
      :error -> {:error, step_broken(entry, number, title, reference)}
    end
  end

  defp step_map(number, title, description, action, outcome, scenario) do
    %{
      number: number,
      title: title,
      description: description,
      action: action,
      outcome: outcome,
      scenario: scenario
    }
  end

  defp step_outcome(entry, step, number, title) do
    case {step["outcome"], step["outcome_tone"]} do
      {nil, nil} ->
        {:ok, nil}

      {label, tone}
      when is_binary(label) and label != "" and tone in ~w(error warning success) ->
        {:ok, %{label: label, tone: tone}}

      value ->
        {:error,
         step_error(
           :canon_invalid,
           entry,
           number,
           title,
           "outcome",
           value,
           "Use an outcome label and an outcome_tone of error, warning or success."
         )}
    end
  end

  defp step_optional_string(entry, step, number, title, key) do
    case Map.get(step, key) do
      nil ->
        {:ok, nil}

      value when is_binary(value) and value != "" ->
        {:ok, value}

      value ->
        {:error,
         step_error(
           :canon_invalid,
           entry,
           number,
           title,
           key,
           value,
           "Use a non-empty string or omit the key."
         )}
    end
  end

  defp split_reference(reference) when is_binary(reference) do
    case String.split(reference, "/") do
      [_single] -> nil
      parts -> {parts |> Enum.drop(-1) |> Enum.join("/"), List.last(parts)}
    end
  end

  defp journey_error(type, entry, key, value, fix) do
    Error.new(type, @journey_invalid, %{
      journey_id: entry.id,
      key: key,
      value: value,
      file: entry.file,
      line: Map.get(entry.key_lines, key, 1),
      fix: fix
    })
  end

  defp journey_broken(entry, key, value, fix) do
    Error.new(:broken_citation, @journey_broken, %{
      journey_id: entry.id,
      key: key,
      value: value,
      file: entry.file,
      line: Map.get(entry.key_lines, key, 1),
      fix: fix
    })
  end

  defp step_error(type, entry, number, title, key, value, fix) do
    Error.new(type, @journey_invalid, %{
      journey_id: entry.id,
      step: %{number: number, title: title},
      key: key,
      value: value,
      file: entry.file,
      line: Map.get(entry.key_lines, "steps", 1),
      fix: fix
    })
  end

  defp step_broken(entry, number, title, reference) do
    Error.new(:broken_citation, @journey_broken, %{
      journey_id: entry.id,
      step: %{number: number, title: title},
      key: "scenario",
      value: reference,
      reference: reference,
      file: entry.file,
      line: Map.get(entry.key_lines, "steps", 1),
      fix:
        "Point the step at an existing Scenario as <story_id>/<scenario_id>, or add that Scenario."
    })
  end

  defp sort_findings(findings) do
    Enum.sort_by(findings, fn finding ->
      {finding.story_id, finding.scenario_id, finding.kind || :none, finding.id || ""}
    end)
  end

  defp citation_findings(stories, personas, jobs) do
    findings =
      Enum.flat_map(stories, fn story ->
        Enum.flat_map(story.scenarios, fn scenario ->
          scenario_citation_findings(story, scenario, personas, jobs)
        end)
      end)

    {findings, Enum.count(findings, &(&1.status == :waived))}
  end

  defp scenario_citation_findings(story, scenario, personas, jobs) do
    citations = Enum.filter(scenario.citations, &(&1.kind in [:persona, :job]))
    kinds = MapSet.new(citations, & &1.kind)

    resolved =
      if citations == [] do
        []
      else
        citations
        |> Rules.resolve_citations(%{persona: personas, job: jobs})
        |> Map.fetch!(:findings)
        |> Enum.map(&coverage_finding(story, scenario, &1))
      end

    complete? = MapSet.member?(kinds, :persona) and MapSet.member?(kinds, :job)
    broken? = Enum.any?(resolved, &(&1.status == :error))

    if complete? or broken?,
      do: resolved,
      else: resolved ++ missing_or_exempt(story, scenario, personas)
  end

  defp missing_or_exempt(_story, %{tier: tier}, _personas) when tier in [:primitive, :pattern],
    do: []

  defp missing_or_exempt(story, scenario, personas),
    do: [missing_citation_finding(story, scenario, personas)]

  defp missing_citation_finding(story, scenario, personas) do
    base = %{
      status: nil,
      kind: nil,
      id: nil,
      story_id: story.id,
      scenario_id: scenario.id,
      issue: :missing_citation,
      error: nil
    }

    cond do
      waiver?(scenario.waiver) ->
        %{base | status: :waived}

      map_size(personas) == 0 ->
        %{base | status: :warning}

      true ->
        %{base | status: :error, error: missing_citation_error(story, scenario)}
    end
  end

  defp missing_citation_error(story, scenario) do
    {file, line} = scenario_source(scenario)

    Error.new(:broken_citation, "An Area or Screen Scenario must cite a persona and a job", %{
      issue: :missing_citation,
      story_id: story.id,
      scenario_id: scenario.id,
      file: file,
      line: line,
      fix: "Cite the persona and job this Scenario serves, or declare a Scenario waiver"
    })
  end

  defp waiver?(%{reason: reason}) when is_binary(reason), do: true
  defp waiver?(_waiver), do: false

  defp coverage_finding(story, scenario, %{status: :pass} = finding) do
    citation = Map.get(finding, :citation)

    %{
      status: :pass,
      kind: citation_kind(citation),
      id: citation_id(citation),
      story_id: story.id,
      scenario_id: scenario.id,
      issue: nil,
      error: nil
    }
  end

  defp coverage_finding(story, scenario, finding) do
    citation = Map.get(finding, :citation)

    %{
      status: :error,
      kind: citation_kind(citation),
      id: citation_id(citation),
      story_id: story.id,
      scenario_id: scenario.id,
      issue: Map.get(finding, :issue) || :broken_citation,
      error: coverage_error(story, scenario, citation, Map.get(finding, :issue))
    }
  end

  defp coverage_error(story, scenario, %{kind: kind, id: id}, _issue) do
    {file, line} = scenario_source(scenario)

    Error.new(:broken_citation, "A Scenario cites a record absent from the Book canon", %{
      kind: kind,
      id: id,
      story_id: story.id,
      scenario_id: scenario.id,
      file: file,
      line: line,
      fix: "Add the #{kind} to the Book canon or cite an existing id"
    })
  end

  defp coverage_error(story, scenario, _citation, issue) do
    {file, line} = scenario_source(scenario)

    Error.new(:broken_citation, "A Scenario citation could not be resolved against the canon", %{
      issue: issue || :broken_citation,
      story_id: story.id,
      scenario_id: scenario.id,
      file: file,
      line: line,
      fix: "Check the Scenario citation and the Book canon, then rebuild"
    })
  end

  defp citation_kind(%{kind: kind}) when kind in [:persona, :job], do: kind
  defp citation_kind(_citation), do: nil

  defp citation_id(%{id: id}) when is_binary(id), do: id
  defp citation_id(_citation), do: nil

  defp scenario_source(%{source: %{file: file, line: line}})
       when is_binary(file) and is_integer(line) and line > 0,
       do: {file, line}

  defp scenario_source(_scenario), do: {"", 1}

  defp canon_entries(nil, _kind), do: %{}

  defp canon_entries(%Canon{entries: entries}, kind) do
    entries
    |> Enum.filter(&(&1.kind == kind))
    |> Map.new(&{&1.id, &1})
  end

  defp uncovered_ids(ids, stories, kind) do
    cited =
      stories
      |> Enum.flat_map(& &1.scenarios)
      |> Enum.flat_map(& &1.citations)
      |> Enum.filter(&(&1.kind == kind))
      |> MapSet.new(& &1.id)

    ids
    |> Map.keys()
    |> Enum.reject(&MapSet.member?(cited, &1))
    |> Enum.sort()
  end

  @doc false
  def screen_report(%{tier: :screen} = story) do
    covered = story_covered_states(story)
    waived = story_waived_states(story)
    required = Enum.uniq(@screen_states ++ story_state_classes(story))

    %{
      missing: sort_states((required -- covered) -- waived),
      stale: waived |> Enum.filter(&(&1 in covered)) |> sort_states(),
      waived: sort_states(waived -- covered),
      phone?: :phone in (Map.get(story, :viewports) || Fablebook.Story.viewports()),
      phone_waived?: is_map(Map.get(story, :phone_waiver))
    }
  end

  defp section_coverage(stories) do
    stories
    |> Enum.filter(&is_binary(&1.section))
    |> Enum.group_by(& &1.section)
    |> Enum.map(fn {section, group} ->
      applicable = group |> Enum.flat_map(&story_state_classes/1) |> Enum.uniq() |> sort_states()
      covered = group |> Enum.flat_map(&story_covered_states/1) |> Enum.uniq() |> sort_states()
      waived = group |> Enum.flat_map(&story_waived_states/1) |> Enum.uniq() |> sort_states()
      gaps = sort_states((applicable -- covered) -- waived)

      %{section: section, applicable: applicable, covered: covered, waived: waived, gaps: gaps}
    end)
    |> Enum.sort_by(& &1.section)
  end

  defp story_state_classes(%{state_classes: classes}) when is_list(classes), do: classes
  defp story_state_classes(_story), do: []

  defp story_covered_states(%{scenarios: scenarios}) do
    Enum.flat_map(scenarios, &scenario_states/1)
  end

  defp story_covered_states(_story), do: []

  defp scenario_states(%{state: state}) when is_atom(state) and not is_nil(state), do: [state]
  defp scenario_states(%{state: states}) when is_list(states), do: states
  defp scenario_states(_scenario), do: []

  defp story_waived_states(%{waiver: %{states: states}}) when is_list(states), do: states
  defp story_waived_states(_story), do: []

  defp sort_states(states) do
    order = Fablebook.Story.state_classes()

    Enum.sort_by(states, fn state ->
      Enum.find_index(order, &(&1 == state)) || length(order)
    end)
  end

  defp citation_status(findings, personas) do
    cond do
      Enum.any?(findings, &(&1.status == :error)) -> :error
      map_size(personas) == 0 -> :warning
      Enum.any?(findings, &(&1.status == :warning)) -> :warning
      true -> :ok
    end
  end

  defp ensure_unique_ids(stories) do
    story_collision =
      stories
      |> Enum.group_by(& &1.id, & &1.module)
      |> Enum.find(fn {_id, modules} -> length(modules) > 1 end)

    case story_collision do
      {id, modules} ->
        modules = Enum.sort_by(modules, &Atom.to_string/1)
        {:error, {:duplicate_id, %{kind: :story, id: id, modules: modules}}}

      nil ->
        ensure_unique_scenario_ids(stories)
    end
  end

  defp ensure_unique_scenario_ids(stories) do
    collision =
      Enum.flat_map(stories, fn story ->
        Enum.map(story.scenarios, &{{story.id, &1.id}, &1.module})
      end)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
      |> Enum.find(fn {_identity, modules} -> length(modules) > 1 end)

    case collision do
      {{story_id, scenario_id}, modules} ->
        modules = Enum.sort_by(modules, &Atom.to_string/1)

        {:error,
         {:duplicate_id,
          %{kind: :scenario, story_id: story_id, id: scenario_id, modules: modules}}}

      nil ->
        :ok
    end
  end

  defp humanize(id) do
    id
    |> String.replace("/", " ")
    |> String.replace("_", " ")
    |> String.capitalize()
  end
end
