defmodule Mix.Tasks.Compile.Fablebook do
  @moduledoc """
  Validates Story subjects and ownership after the host's Elixir and app compilers.
  """

  use Mix.Task.Compiler

  @recursive true
  @manifest "compile.fablebook"
  @tiers [:primitive, :pattern, :area, :screen]

  @impl Mix.Task.Compiler
  def run(args) do
    app = Mix.Project.config()[:app]

    with {:ok, modules} <- Fablebook.Catalog.compiled_modules(app),
         {:ok, fingerprint} <- compiled_fingerprint() do
      if "--force" not in args and previous_fingerprint() == fingerprint do
        {:noop, []}
      else
        compile_changed_books(modules, fingerprint)
      end
    else
      {:error, reason} ->
        {:error,
         [diagnostic("", 1, "could not enumerate the compiled host modules: #{inspect(reason)}")]}
    end
  end

  defp compile_changed_books(modules, fingerprint) do
    case validate_books(modules) do
      [] ->
        File.mkdir_p!(Path.dirname(manifest_path()))
        File.write!(manifest_path(), fingerprint)
        {:ok, []}

      diagnostics ->
        {:error, diagnostics}
    end
  end

  @impl Mix.Task.Compiler
  def manifests, do: [manifest_path()]

  @impl Mix.Task.Compiler
  def clean do
    case File.rm(manifest_path()) do
      :ok -> :ok
      {:error, :enoent} -> :ok
      error -> error
    end
  end

  defp validate_books(modules) do
    modules
    |> Enum.filter(&loaded_export?(&1, :__fablebook_book__, 0))
    |> Enum.sort_by(&Atom.to_string/1)
    |> Enum.flat_map(&validate_book(&1, modules))
  end

  defp validate_book(book_module, application_modules) do
    case safe_book_declaration(book_module) do
      {:ok, declaration} when is_map(declaration) ->
        case stories_for_book(book_module, declaration, application_modules) do
          {:ok, book, stories} -> validate_book_stories(book_module, book, stories)
          {:error, message} -> [diagnostic(module_file(book_module), 1, message)]
        end

      _ ->
        [
          diagnostic(
            module_file(book_module),
            1,
            "Book #{inspect(book_module)} must return a literal Book declaration map."
          )
        ]
    end
  end

  defp stories_for_book(book_module, declaration, application_modules) do
    namespace = Map.get(declaration, :namespace, book_module)
    declared_modules = Map.get(declaration, :story_modules, [])

    with :ok <- validate_book_fields(book_module, declaration),
         :ok <- validate_book_namespace(book_module, namespace),
         {:ok, discovery?, modules} <-
           resolve_book_stories(book_module, namespace, declared_modules, application_modules) do
      {:ok, %{namespace: namespace, discovery?: discovery?}, modules}
    else
      {:error, message} -> {:error, message}
    end
  end

  defp validate_book_fields(book_module, declaration) do
    if valid_book_fields?(declaration) do
      :ok
    else
      {:error,
       "Book #{inspect(book_module)} must declare nonempty id, title, description, and path strings."}
    end
  end

  defp validate_book_namespace(book_module, namespace) do
    if is_atom(namespace) and namespace_within_book?(namespace, book_module) do
      :ok
    else
      {:error,
       "Book #{inspect(book_module)} has a namespace outside its own module; set namespace to the Book module or one of its child namespaces."}
    end
  end

  defp resolve_book_stories(_book_module, namespace, :discover, application_modules) do
    prefix = Atom.to_string(namespace) <> "."

    modules =
      Enum.filter(application_modules, fn module ->
        is_atom(module) and String.starts_with?(Atom.to_string(module), prefix) and
          loaded_export?(module, :__fablebook_story__, 0)
      end)

    {:ok, true, Enum.sort_by(modules, &Atom.to_string/1)}
  end

  defp resolve_book_stories(book_module, _namespace, declared_modules, _application_modules)
       when is_list(declared_modules) do
    invalid_module =
      Enum.find(declared_modules, fn module ->
        not declared_story_module?(module, book_module)
      end)

    duplicate? = length(Enum.uniq(declared_modules)) != length(declared_modules)

    cond do
      duplicate? ->
        {:error, "Book #{inspect(book_module)} must declare each Story module once."}

      not is_nil(invalid_module) ->
        {:error,
         "Book #{inspect(book_module)} references #{inspect(invalid_module)}, which is not a compiled Story under the Book namespace."}

      true ->
        {:ok, false, Enum.sort_by(declared_modules, &Atom.to_string/1)}
    end
  end

  defp resolve_book_stories(book_module, _namespace, _declared_modules, _application_modules) do
    {:error,
     "Book #{inspect(book_module)} must use story_modules: :discover or a list of compiled Story modules."}
  end

  defp valid_book_fields?(%{id: id, title: title, description: description, path: path}) do
    Enum.all?([id, title, description, path], &(is_binary(&1) and String.trim(&1) != ""))
  end

  defp valid_book_fields?(_declaration), do: false

  defp declared_story_module?(module, book_module) when is_atom(module) do
    String.starts_with?(Atom.to_string(module), Atom.to_string(book_module) <> ".") and
      loaded_export?(module, :__fablebook_story__, 0)
  end

  defp declared_story_module?(_module, _book_module), do: false

  defp validate_book_stories(book_module, book, modules) do
    results = Enum.map(modules, &story_record(&1, book))

    story_records = for {:ok, record} <- results, do: record
    subject_results = Enum.map(story_records, &validate_subject/1)

    declaration_diagnostics =
      Enum.flat_map(results, fn
        {:ok, _record} -> []
        {:error, record, message} -> [record_diagnostic(record, message)]
      end)

    subject_diagnostics =
      Enum.flat_map(subject_results, fn
        {:ok, _record} -> []
        {:error, diagnostic} -> [diagnostic]
      end)

    valid_subject_records = for {:ok, record} <- subject_results, do: record

    declaration_diagnostics ++
      subject_diagnostics ++
      duplicate_diagnostics(valid_subject_records, & &1.subject_identity, fn record ->
        "Story #{inspect(record.module)} claims component subject #{inspect(record.subject_identity)} more than once in Book #{inspect(book_module)}. Give this subject to one Story."
      end) ++
      duplicate_diagnostics(story_records, & &1.story_id, fn record ->
        "Story route ID #{inspect(record.story_id)} collides in Book #{inspect(book_module)} after namespace slugging. Rename one Story module path so each route ID is unique."
      end) ++
      Enum.flat_map(story_records, &duplicate_scenario_diagnostics(&1, book_module))
  end

  defp story_record(module, book) do
    case safe_story_metadata(module) do
      {:ok, %{id: metadata_id, scenarios: scenarios} = metadata}
      when is_binary(metadata_id) and is_list(scenarios) ->
        case Fablebook.Catalog.story_id(module, book, metadata_id) do
          {:ok, story_id} ->
            source = source(metadata, module)
            subject = Map.get(metadata, :subject)

            {:ok,
             %{
               module: module,
               metadata: metadata,
               source: source,
               story_id: story_id,
               subject: subject,
               subject_identity: declared_subject_identity(subject)
             }}

          :error ->
            {:error, %{module: module, source: source(metadata, module)},
             "Story #{inspect(module)} is outside its Book namespace or has an invalid ID; keep its module under the declared namespace and use a unique path."}
        end

      _ ->
        {:error, %{module: module, source: %{file: module_file(module), line: 1}},
         "Story #{inspect(module)} must expose compiled ID, subject, tier, and Scenario metadata."}
    end
  end

  defp validate_subject(%{module: story_module, metadata: metadata} = record) do
    tier = Map.get(metadata, :tier)
    controls = Map.get(metadata, :controls)
    waiver = Map.get(metadata, :waiver)

    with true <- tier in @tiers,
         {:ok, subject_kind, identity} <- classify_subject(Map.get(metadata, :subject)),
         :ok <- subject_tier_allowed(subject_kind, tier, controls, waiver) do
      {:ok, Map.merge(record, %{subject_identity: identity, subject_kind: subject_kind})}
    else
      false ->
        {:error,
         record_diagnostic(
           record,
           "Story #{inspect(story_module)} must declare one tier from #{inspect(@tiers)}."
         )}

      {:error, message} ->
        {:error, record_diagnostic(record, message)}
    end
  end

  defp classify_subject(%{module: module, function: function, arity: arity} = subject)
       when is_atom(module) do
    case :code.ensure_loaded(module) do
      {:module, ^module} ->
        live_kind = live_module_kind(module)

        case live_kind do
          :live_view -> {:ok, :live_view, {:live_view, module}}
          :live_component -> {:ok, :live_component, {:live_component, module}}
          nil -> classify_function_component(module, function, arity, subject)
        end

      _ ->
        {:error,
         "Story subject module #{inspect(module)} is not compiled; compile a presentational function component, LiveComponent, or waived LiveView first."}
    end
  end

  defp classify_subject(subject),
    do:
      {:error,
       "Story subject #{inspect(subject)} is malformed; use a public function component capture or a LiveComponent/LiveView module."}

  defp classify_function_component(module, function, 1, _subject)
       when is_atom(function) do
    cond do
      not function_exported?(module, function, 1) ->
        {:error,
         "Story subject #{inspect(module)}.#{function}/1 is not a public function; capture an exported component function."}

      not function_exported?(module, :__components__, 0) ->
        {:error,
         "Story subject #{inspect(module)}.#{function}/1 is not declared with Phoenix.Component; use a presentational function component."}

      true ->
        {:ok, :component, {:component, module, function, 1}}
    end
  end

  defp classify_function_component(module, nil, nil, _subject) do
    if function_exported?(module, :__components__, 0) do
      {:error,
       "Phoenix.Component subject #{inspect(module)} must identify a public function with arity 1."}
    else
      {:error,
       "Story subject module #{inspect(module)} is not a LiveComponent or LiveView and has no presentational component function."}
    end
  end

  defp classify_function_component(module, function, arity, _subject),
    do:
      {:error,
       "Story subject #{inspect({module, function, arity})} must be a public function component with arity 1."}

  defp live_module_kind(module) do
    if function_exported?(module, :__live__, 0) do
      case safe_apply(module, :__live__, []) do
        {:ok, %{kind: :view}} -> :live_view
        {:ok, %{kind: :component}} -> :live_component
        _ -> nil
      end
    end
  end

  defp subject_tier_allowed(:component, _tier, _controls, _waiver), do: :ok

  defp subject_tier_allowed(:live_component, :screen, _controls, _waiver),
    do:
      {:error,
       "LiveComponent subjects are allowed only through Area; extract a presentational function component for a Screen."}

  defp subject_tier_allowed(:live_component, _tier, controls, _waiver)
       when is_map(controls) and map_size(controls) > 0,
       do: :ok

  defp subject_tier_allowed(:live_component, _tier, controls, _waiver)
       when is_list(controls) and controls != [],
       do:
         if(Keyword.keyword?(controls),
           do: :ok,
           else:
             {:error,
              "LiveComponent subjects require declared controls as a nonempty literal map or keyword list."}
         )

  defp subject_tier_allowed(:live_component, _tier, controls, _waiver),
    do: {:error, "LiveComponent subject is missing declared controls: #{inspect(controls)}."}

  defp subject_tier_allowed(:live_view, _tier, _controls, %{reason: reason})
       when is_binary(reason) and byte_size(reason) > 0,
       do: :ok

  defp subject_tier_allowed(:live_view, _tier, _controls, waiver),
    do:
      {:error,
       "LiveView subjects require a Story-scoped Waiver with a written reason; received #{inspect(waiver)}."}

  defp duplicate_diagnostics(records, key_fun, message_fun) do
    records
    |> Enum.group_by(key_fun)
    |> Enum.filter(fn {key, owners} -> not is_nil(key) and length(owners) > 1 end)
    |> Enum.sort_by(fn {key, _owners} -> inspect(key) end)
    |> Enum.flat_map(fn {_key, owners} -> duplicate_group_diagnostics(owners, message_fun) end)
  end

  defp duplicate_group_diagnostics(owners, message_fun) do
    owners = Enum.sort_by(owners, &Atom.to_string(&1.module))
    Enum.map(owners, &duplicate_owner_diagnostic(&1, owners, message_fun))
  end

  defp duplicate_owner_diagnostic(owner, owners, message_fun) do
    others = Enum.reject(owners, &(&1.module == owner.module))

    detail =
      Enum.map_join(others, "; ", fn other ->
        "#{inspect(other.module)} at #{other.source.file}:#{other.source.line}"
      end)

    record_diagnostic(owner, message_fun.(owner) <> " Other declaration(s): " <> detail <> ".")
  end

  defp duplicate_scenario_diagnostics(record, book_module) do
    record.metadata.scenarios
    |> Enum.group_by(&Map.get(&1, :id))
    |> Enum.filter(fn {id, scenarios} -> is_binary(id) and length(scenarios) > 1 end)
    |> Enum.flat_map(fn {id, scenarios} ->
      Enum.map(scenarios, fn scenario ->
        line = get_in(scenario, [:source, :line]) || record.source.line
        file = get_in(scenario, [:source, :file]) || record.source.file

        diagnostic(
          file,
          line,
          "Scenario ID #{inspect(id)} is duplicated inside Story #{inspect(record.module)} in Book #{inspect(book_module)}; use a unique public function name."
        )
      end)
    end)
  end

  defp declared_subject_identity(%{module: module, function: function, arity: arity, kind: kind})
       when is_atom(module) do
    case kind do
      :component -> {:component, module, function, arity}
      :module -> {:module, module}
      _ -> {:invalid_subject, module, function, arity, kind}
    end
  end

  defp declared_subject_identity(_subject), do: nil

  defp source(metadata, module) do
    case Map.get(metadata, :source) do
      %{file: file, line: line} when is_binary(file) and is_integer(line) and line > 0 ->
        %{file: relative_file(file), line: line}

      _ ->
        %{file: module_file(module), line: 1}
    end
  end

  defp record_diagnostic(record, message),
    do: diagnostic(record.source.file, record.source.line, message)

  defp diagnostic(file, line, message) do
    %Mix.Task.Compiler.Diagnostic{
      file: relative_file(file),
      position: line,
      severity: :error,
      message: message,
      compiler_name: :fablebook
    }
  end

  defp relative_file(file) when is_binary(file) do
    Path.relative_to(file, File.cwd!())
  end

  defp relative_file(_file), do: ""

  defp module_file(module) do
    case :code.which(module) do
      path when is_list(path) ->
        case :beam_lib.chunks(path, [:compile_info]) do
          {:ok, {_module, [{:compile_info, info}]}} ->
            info |> Keyword.get(:source, "") |> List.to_string() |> relative_file()

          _ ->
            ""
        end

      _ ->
        ""
    end
  end

  defp namespace_within_book?(namespace, book_module) do
    namespace_name = Atom.to_string(namespace)
    book_name = Atom.to_string(book_module)
    namespace_name == book_name or String.starts_with?(namespace_name, book_name <> ".")
  end

  defp loaded_export?(module, function, arity) when is_atom(module) do
    match?({:module, ^module}, :code.ensure_loaded(module)) and
      function_exported?(module, function, arity)
  end

  defp loaded_export?(_module, _function, _arity), do: false

  defp safe_book_declaration(module), do: safe_apply(module, :__fablebook_book__, [])
  defp safe_story_metadata(module), do: safe_apply(module, :__fablebook_story__, [])

  defp safe_apply(module, function, args) do
    {:ok, apply(module, function, args)}
  rescue
    _exception -> :error
  catch
    _kind, _reason -> :error
  end

  defp compiled_fingerprint do
    ebin = Path.join(Mix.Project.app_path(), "ebin")

    beams =
      ebin
      |> Path.join("*.beam")
      |> Path.wildcard()
      |> Enum.sort()

    digest =
      Enum.map(beams, fn path ->
        case File.read(path) do
          {:ok, beam} -> {Path.basename(path), :crypto.hash(:sha256, beam)}
          {:error, reason} -> {Path.basename(path), {:error, reason}}
        end
      end)

    if Enum.any?(digest, fn {_name, value} -> match?({:error, _}, value) end) do
      {:error, :beam_read_failed}
    else
      {:ok, :crypto.hash(:sha256, :erlang.term_to_binary(digest)) |> Base.encode16(case: :lower)}
    end
  end

  defp previous_fingerprint do
    case File.read(manifest_path()) do
      {:ok, fingerprint} -> fingerprint
      _ -> nil
    end
  end

  defp manifest_path, do: Path.join(Mix.Project.manifest_path(), @manifest)
end
