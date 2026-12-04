defmodule Fablebook.Manifest.OrderedObject do
  @moduledoc false

  defstruct pairs: []
end

defimpl JSON.Encoder, for: Fablebook.Manifest.OrderedObject do
  def encode(%{pairs: pairs}, encoder) do
    entries =
      Enum.map(pairs, fn {key, value} ->
        [encoder.(key, encoder), ?:, encoder.(value, encoder)]
      end)

    [?{, Enum.intersperse(entries, ?,), ?}]
  end
end

defmodule Fablebook.Manifest do
  @moduledoc false

  alias Fablebook.{Catalog, ComponentInfo, Error, Manifest.OrderedObject, Render}

  @file_names ["index.json", "components.json"]

  @type files :: %{optional(binary()) => binary()}

  @doc "Projects one compiled Catalog into the two canonical, newline-terminated JSON files."
  @spec files(map(), String.t()) :: {:ok, files()} | {:error, Error.t()}
  def files(catalog, project_root) when is_map(catalog) and is_binary(project_root) do
    with :ok <- validate_inputs(catalog, project_root),
         {:ok, index} <- index_document(catalog, project_root),
         {:ok, components} <- components_document(catalog) do
      {:ok,
       %{
         "index.json" => encode(index),
         "components.json" => encode(components)
       }}
    else
      {:error, %Error{} = error} -> {:error, error}
      _ -> {:error, evidence_error(:catalog, "Compiled Catalog evidence is unavailable")}
    end
  rescue
    _ -> {:error, evidence_error(:catalog, "Compiled Catalog evidence is unavailable")}
  catch
    _kind, _reason ->
      {:error, evidence_error(:catalog, "Compiled Catalog evidence is unavailable")}
  end

  def files(_catalog, _project_root),
    do: {:error, evidence_error(:catalog, "Compiled Catalog or project root is invalid")}

  @doc "Writes only the two canonical Manifest files, replacing each through a same-directory temporary file."
  @spec write(String.t(), map(), String.t()) :: {:ok, :written} | {:error, Error.t()}
  def write(directory, catalog, project_root)
      when is_binary(directory) and is_map(catalog) and is_binary(project_root) do
    with :ok <- validate_directory(directory),
         {:ok, output} <- files(catalog, project_root),
         :ok <- File.mkdir_p(directory),
         :ok <- replace_files(directory, output) do
      {:ok, :written}
    else
      {:error, %Error{} = error} ->
        {:error, error}

      {:error, _reason} ->
        {:error, evidence_error(:write, "Manifest output could not be written")}
    end
  rescue
    _ -> {:error, evidence_error(:write, "Manifest output could not be written")}
  catch
    _kind, _reason -> {:error, evidence_error(:write, "Manifest output could not be written")}
  end

  def write(_directory, _catalog, _project_root),
    do: {:error, evidence_error(:write, "Manifest output directory is invalid")}

  @doc "Checks both canonical Manifest files against freshly projected bytes without rewriting them."
  @spec check_current(String.t(), map(), String.t()) :: :ok | {:error, Error.t()}
  def check_current(directory, catalog, project_root)
      when is_binary(directory) and is_map(catalog) and is_binary(project_root) do
    with :ok <- validate_directory(directory),
         {:ok, expected} <- files(catalog, project_root) do
      drift = Enum.reject(@file_names, &matches?(Path.join(directory, &1), expected[&1]))

      case drift do
        [] -> :ok
        names -> {:error, drift_error(names, directory)}
      end
    end
  rescue
    _ -> {:error, evidence_error(:check, "Manifest output could not be checked")}
  catch
    _kind, _reason -> {:error, evidence_error(:check, "Manifest output could not be checked")}
  end

  def check_current(_directory, _catalog, _project_root),
    do: {:error, evidence_error(:check, "Manifest output directory is invalid")}

  defp validate_inputs(
         %{
           book: %{id: id, title: title, description: description, path: path},
           stories: stories,
           components: components
         },
         project_root
       ) do
    with :ok <- validate_book_identity(id, title, description, path),
         :ok <- validate_project_root(project_root) do
      validate_catalog_collections(stories, components)
    end
  end

  defp validate_inputs(_catalog, _project_root),
    do: {:error, evidence_error(:catalog, "Compiled Catalog or project root is invalid")}

  defp validate_book_identity(id, title, description, path)
       when is_binary(id) and id != "" and is_binary(title) and is_binary(description) and
              is_binary(path),
       do: :ok

  defp validate_book_identity(_id, _title, _description, _path),
    do: invalid_catalog()

  defp validate_project_root(root)
       when is_binary(root) and root != "" do
    if Path.type(root) == :absolute, do: :ok, else: invalid_catalog()
  end

  defp validate_project_root(_root), do: invalid_catalog()

  defp validate_catalog_collections(stories, components)
       when is_list(stories) and is_list(components),
       do: :ok

  defp validate_catalog_collections(_stories, _components), do: invalid_catalog()

  defp invalid_catalog,
    do: {:error, evidence_error(:catalog, "Compiled Catalog or project root is invalid")}

  defp validate_directory(directory) do
    if String.trim(directory) != "" and Path.type(directory) == :absolute do
      :ok
    else
      {:error,
       evidence_error(:directory, "Manifest output directory must be an absolute local path")}
    end
  end

  defp index_document(%{book: book, stories: stories}, project_root) do
    with {:ok, story_rows} <- project_stories(stories, project_root),
         {:ok, scenario_rows} <- project_scenarios(stories, book, project_root) do
      {:ok,
       object([
         {"book",
          object([{"id", book.id}, {"title", book.title}, {"description", book.description}])},
         {"stories", Enum.sort_by(story_rows, &object_value(&1, "id"))},
         {"scenarios", Enum.sort_by(scenario_rows, &scenario_sort_key/1)}
       ])}
    end
  end

  defp project_stories(stories, project_root) do
    Enum.reduce_while(stories, {:ok, []}, fn story, {:ok, rows} ->
      with true <- is_binary(Map.get(story, :id)) and is_binary(Map.get(story, :title)),
           {:ok, source} <- source_object(story, project_root) do
        row =
          object([
            {"id", story.id},
            {"title", story.title},
            {"tier", term_string(Map.get(story, :tier))},
            {"source", source}
          ])

        {:cont, {:ok, [row | rows]}}
      else
        _ -> {:halt, {:error, evidence_error(:story, "Compiled Story evidence is invalid")}}
      end
    end)
    |> reverse_rows()
  end

  defp project_scenarios(stories, book, project_root) do
    Enum.reduce_while(stories, {:ok, []}, fn story, {:ok, rows} ->
      case project_story_scenarios(story, book, project_root) do
        {:ok, scenarios} -> {:cont, {:ok, Enum.reverse(scenarios, rows)}}
        {:error, %Error{} = error} -> {:halt, {:error, error}}
      end
    end)
    |> reverse_rows()
  end

  defp project_story_scenarios(%{id: story_id, scenarios: scenarios} = story, book, project_root)
       when is_binary(story_id) and is_list(scenarios) do
    Enum.reduce_while(scenarios, {:ok, []}, fn scenario, {:ok, rows} ->
      with true <- is_binary(Map.get(scenario, :id)) and is_binary(Map.get(scenario, :title)),
           true <- is_binary(Map.get(scenario, :description)),
           {:ok, source} <- source_object(scenario, project_root),
           {:ok, tags} <- project_tags(Map.get(scenario, :tags)),
           {:ok, citations} <- project_citations(Map.get(scenario, :citations, [])) do
        {mode, render_evidence} = render_evidence(scenario)

        row =
          object([
            {"book_id", book.id},
            {"story_id", story_id},
            {"scenario_id", scenario.id},
            {"title", scenario.title},
            {"description", scenario.description},
            {"tier", term_string(Map.get(scenario, :tier, Map.get(story, :tier)))},
            {"state_class", state_classes(Map.get(scenario, :state))},
            {"citations", citations},
            {"tags", tags},
            {"source", source},
            {"render_mode", mode},
            {"render_evidence", render_evidence},
            {"url_template", scenario_url_template(book, story, scenario)}
          ])

        {:cont, {:ok, [row | rows]}}
      else
        _ -> {:halt, {:error, evidence_error(:scenario, "Compiled Scenario evidence is invalid")}}
      end
    end)
  end

  defp project_story_scenarios(_story, _book, _project_root),
    do: {:error, evidence_error(:scenario, "Compiled Scenario evidence is invalid")}

  defp project_citations(citations) when is_list(citations) do
    citations
    |> Enum.reduce_while({:ok, []}, fn
      %{kind: kind, id: id}, {:ok, acc} when kind in [:persona, :job, :twin] and is_binary(id) ->
        {:cont, {:ok, [object([{"kind", Atom.to_string(kind)}, {"id", id}]) | acc]}}

      _citation, _acc ->
        {:halt, {:error, evidence_error(:citation, "Compiled citation evidence is invalid")}}
    end)
    |> case do
      {:ok, records} ->
        {:ok, Enum.sort_by(records, &(object_value(&1, "kind") <> ":" <> object_value(&1, "id")))}

      error ->
        error
    end
  end

  defp project_citations(_citations),
    do: {:error, evidence_error(:citation, "Compiled citation evidence is invalid")}

  defp project_tags(tags) when is_list(tags) do
    with {:ok, values} <- json_term(tags) do
      {:ok, Enum.sort_by(values, &JSON.encode!/1)}
    end
  end

  defp project_tags(tags), do: json_term(tags)

  defp state_classes(nil), do: nil
  defp state_classes(state) when is_atom(state), do: Atom.to_string(state)

  defp state_classes(states) when is_list(states),
    do: states |> Enum.map(&term_string/1) |> Enum.sort()

  defp state_classes(_state), do: nil

  defp render_evidence(scenario) do
    case Render.mode(scenario) do
      mode when mode in [:attrs_slots, :heex] ->
        {Atom.to_string(mode), object([{"status", "supported"}])}

      :unsupported ->
        {nil, object([{"status", "unsupported"}, {"reason", "unsupported_subject"}])}
    end
  end

  defp scenario_url_template(book, story, _scenario) do
    view = if story.tier == :screen, do: "screen", else: "journey"
    story_id = URI.encode_www_form(story.id)
    "#{book.path}/book/#{book.id}/#{view}/#{story_id}?scenario={scenario_id}"
  end

  defp source_object(row, project_root) do
    case Catalog.relative_source(row, project_root) do
      {:ok, %{file: file, line: line}} ->
        {:ok, object([{"file", file}, {"line", line}])}

      {:error, %Error{type: :evidence_missing}} ->
        {:ok, object([{"status", "unavailable"}])}

      _ ->
        {:error, evidence_error(:source, "Compiled source evidence is unavailable")}
    end
  end

  defp components_document(%{components: components}) when is_list(components) do
    Enum.reduce_while(components, {:ok, []}, fn component, {:ok, rows} ->
      case project_component(component) do
        {:ok, row} -> {:cont, {:ok, [row | rows]}}
        {:error, %Error{} = error} -> {:halt, {:error, error}}
      end
    end)
    |> case do
      {:ok, rows} ->
        sorted =
          Enum.sort_by(
            rows,
            &{object_value(&1, "id"), object_value(&1, "module"), object_value(&1, "function")}
          )

        {:ok, object([{"components", sorted}])}

      error ->
        error
    end
  end

  defp components_document(_catalog),
    do: {:error, evidence_error(:component, "Compiled component evidence is invalid")}

  defp project_component(
         %{id: id, module: module, function: function, tier: tier, section: section} = component
       )
       when is_binary(id) and is_atom(module) and is_atom(function) do
    contract = component_contract(component)
    function_doc = function_doc(module, function)

    {:ok,
     object([
       {"id", id},
       {"module", Atom.to_string(module)},
       {"function", Atom.to_string(function)},
       {"tier", term_string(tier)},
       {"section", section},
       {"status", term_string(Map.get(component, :status))},
       {"contract", contract},
       {"function_doc", function_doc}
     ])}
  rescue
    _ -> {:error, evidence_error(:component, "Compiled component evidence is invalid")}
  end

  defp project_component(_component),
    do: {:error, evidence_error(:component, "Compiled component evidence is invalid")}

  defp component_contract(%{module: module, function: function}) do
    case ComponentInfo.fetch(module, function) do
      {:ok, %{status: :present, attrs: attrs, slots: slots}} ->
        object([
          {"status", "present"},
          {"attrs", Enum.map(attrs, &project_attribute!/1)},
          {"slots", Enum.map(slots, &project_slot!/1)}
        ])

      {:ok, :missing} ->
        object([{"status", "missing"}])

      {:error, reason} ->
        object([{"status", "unavailable"}, {"reason", Atom.to_string(reason)}])
    end
  end

  defp project_attribute!(%{
         name: name,
         type: type,
         required: required,
         doc: doc,
         opts: opts,
         line: line
       }) do
    object([
      {"name", Atom.to_string(name)},
      {"type", project_type(type)},
      {"required", required},
      {"doc", project_doc(doc)},
      {"line", line},
      {"options", project_options!(opts)}
    ])
  end

  defp project_slot!(%{name: name, required: required, doc: doc, line: line, attrs: attrs}) do
    object([
      {"name", Atom.to_string(name)},
      {"required", required},
      {"doc", project_doc(doc)},
      {"line", line},
      {"attrs", Enum.map(attrs, &project_attribute!/1)}
    ])
  end

  defp project_type({:struct, module}),
    do: object([{"kind", "struct"}, {"module", Atom.to_string(module)}])

  defp project_type({:fun, arity}),
    do: object([{"kind", "function"}, {"arity", arity}])

  defp project_type(type) when is_atom(type), do: Atom.to_string(type)
  defp project_type(type), do: stable_term!(type)

  defp project_doc(doc) when is_binary(doc), do: doc
  defp project_doc(false), do: object([{"status", "hidden"}])
  defp project_doc(nil), do: object([{"status", "missing"}])

  defp project_options!(options) when is_list(options) do
    if Keyword.keyword?(options) do
      Enum.map(options, fn {key, value} -> {Atom.to_string(key), stable_term!(value)} end)
      |> object()
    else
      raise ArgumentError, "component options are invalid"
    end
  end

  defp project_options!(_options), do: raise(ArgumentError, "component options are invalid")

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

  defp function_doc_evidence(entries, function) do
    case Enum.find(entries, &function_doc_entry?(&1, function)) do
      {{:function, ^function, 1}, _line, _signatures, doc, _metadata} -> doc_evidence(doc)
      nil -> object([{"status", "missing"}])
    end
  end

  defp function_doc_entry?(
         {{:function, function, 1}, _line, _signatures, _doc, _metadata},
         function
       ),
       do: true

  defp function_doc_entry?(_entry, _function), do: false

  defp doc_evidence(%{"en" => text}) when is_binary(text),
    do: object([{"status", "present"}, {"text", text}])

  defp doc_evidence(docs) when is_map(docs) do
    case Enum.sort_by(docs, &elem(&1, 0)) do
      [{_locale, text} | _rest] when is_binary(text) ->
        object([{"status", "present"}, {"text", text}])

      _ ->
        object([{"status", "missing"}])
    end
  end

  defp doc_evidence(:hidden), do: object([{"status", "hidden"}])
  defp doc_evidence(:none), do: object([{"status", "missing"}])
  defp doc_evidence(_doc), do: object([{"status", "unavailable"}])

  defp stable_term!(term) do
    case json_term(term) do
      {:ok, value} -> value
      :error -> raise ArgumentError, "value cannot be represented in the Manifest"
    end
  end

  defp json_term(value) when is_binary(value) or is_integer(value) or is_float(value),
    do: {:ok, value}

  defp json_term(value) when is_boolean(value) or is_nil(value), do: {:ok, value}
  defp json_term(value) when is_atom(value), do: {:ok, Atom.to_string(value)}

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

  defp json_term(value) when is_tuple(value) do
    value
    |> Tuple.to_list()
    |> json_term()
    |> case do
      {:ok, items} -> {:ok, object([{"kind", "tuple"}, {"values", items}])}
      :error -> :error
    end
  end

  defp json_term(value) when is_map(value) do
    Enum.reduce_while(value, {:ok, []}, fn {key, item}, {:ok, acc} ->
      with {:ok, key} <- json_key(key),
           {:ok, safe} <- json_term(item) do
        {:cont, {:ok, [{key, safe} | acc]}}
      else
        _ -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, pairs} ->
        pairs = Enum.reverse(pairs)

        if length(pairs) == MapSet.size(MapSet.new(Enum.map(pairs, &elem(&1, 0)))) do
          {:ok, object(pairs)}
        else
          :error
        end

      :error ->
        :error
    end
  end

  defp json_term(_value), do: :error

  defp json_key(key) when is_binary(key), do: {:ok, key}
  defp json_key(key) when is_atom(key), do: {:ok, Atom.to_string(key)}
  defp json_key(_key), do: :error

  defp object(pairs) do
    %OrderedObject{pairs: Enum.sort_by(pairs, &elem(&1, 0))}
  end

  defp encode(value), do: JSON.encode!(value) <> "\n"

  defp term_string(value) when is_atom(value), do: Atom.to_string(value)
  defp term_string(value) when is_binary(value), do: value
  defp term_string(_value), do: "unavailable"

  defp scenario_sort_key(%OrderedObject{} = scenario) do
    {object_value(scenario, "book_id"), object_value(scenario, "story_id"),
     object_value(scenario, "scenario_id")}
  end

  defp object_value(%OrderedObject{pairs: pairs}, key) do
    case List.keyfind(pairs, key, 0) do
      {^key, value} when is_binary(value) -> value
      _ -> ""
    end
  end

  defp reverse_rows({:ok, rows}), do: {:ok, Enum.reverse(rows)}
  defp reverse_rows(error), do: error

  defp matches?(path, expected) do
    case File.read(path) do
      {:ok, ^expected} -> true
      _ -> false
    end
  end

  defp replace_files(directory, output) do
    Enum.reduce_while(@file_names, :ok, fn name, :ok ->
      path = Path.join(directory, name)

      case atomic_replace(path, Map.fetch!(output, name)) do
        :ok ->
          {:cont, :ok}

        {:error, _reason} ->
          {:halt, {:error, evidence_error(:write, "Manifest output could not be written")}}
      end
    end)
  end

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

  defp drift_error(names, directory) do
    statuses =
      Enum.map(names, fn name ->
        status =
          case File.stat(Path.join(directory, name)) do
            {:ok, _stat} -> "stale"
            {:error, :enoent} -> "missing"
            {:error, _reason} -> "unavailable"
          end

        {name, status}
      end)
      |> Map.new()

    Error.new(:manifest_drift, "Committed Manifest output is missing or stale", %{
      kind: :manifest,
      files: statuses
    })
  end

  defp evidence_error(kind, message),
    do: Error.new(:evidence_missing, message, %{kind: kind})
end
