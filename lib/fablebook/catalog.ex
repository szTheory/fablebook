defmodule Fablebook.Catalog do
  @moduledoc """
  Builds a catalog from one compiled Book and its compiled Story modules.

  The result is assembled on demand and contains only compiled module and
  function references declared by the Book. Request strings are resolved by
  exact comparison and are never converted to atoms or modules.
  """

  @type scenario :: %{
          id: String.t(),
          function: atom(),
          arity: 0 | 1,
          module: module(),
          subject: map(),
          tier: atom(),
          story_id: String.t(),
          title: String.t(),
          description: String.t()
        }

  @type story :: %{id: String.t(), module: module(), title: String.t(), scenarios: [scenario()]}
  @type page :: %{id: String.t(), title: String.t()}

  @type catalog :: %{book: map(), pages: [page()], stories: [story()]}

  @doc "Builds the in-memory catalog from a fixed, compiled Book module."
  @spec build(module()) ::
          {:ok, catalog()}
          | {:error, :invalid_book | :invalid_story | {:duplicate_id, map()}}
  def build(book_module) when is_atom(book_module) do
    with {:ok, declaration} <- book_declaration(book_module),
         {:ok, book} <- normalize_book(declaration, book_module),
         {:ok, modules} <- story_modules(book, book_module),
         {:ok, stories} <- build_stories(modules, book),
         :ok <- ensure_unique_ids(stories) do
      {:ok, %{book: book, pages: book.pages, stories: stories}}
    else
      false -> {:error, :invalid_book}
      {:error, reason} -> {:error, reason}
      _ -> {:error, :invalid_book}
    end
  end

  def build(_book_module), do: {:error, :invalid_book}

  @doc "Returns compiled Story membership, including BEAM digests for discovered Stories."
  @spec membership(module()) ::
          {:ok, %{optional(module()) => binary() | :declared}} | {:error, atom()}
  def membership(book_module) when is_atom(book_module) do
    with {:ok, declaration} <- book_declaration(book_module),
         {:ok, book} <- normalize_book(declaration, book_module),
         {:ok, modules} <- story_modules(book, book_module) do
      if book.discovery? do
        Enum.reduce_while(modules, {:ok, %{}}, fn module, {:ok, acc} ->
          case module_digest(module) do
            {:ok, digest} -> {:cont, {:ok, Map.put(acc, module, digest)}}
            :error -> {:halt, {:error, :invalid_story}}
          end
        end)
      else
        {:ok, Map.new(modules, &{&1, :declared})}
      end
    end
  end

  def membership(_book_module), do: {:error, :invalid_book}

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

  defp book_declaration(book_module) do
    with {:module, ^book_module} <- :code.ensure_loaded(book_module),
         true <- function_exported?(book_module, :__fablebook_book__, 0) do
      {:ok, book_module.__fablebook_book__()}
    else
      _ -> {:error, :invalid_book}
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

    valid_source? =
      is_list(modules) or
        (modules == :discover and is_atom(otp_app) and is_atom(namespace) and
           namespace_within_book?(namespace, module))

    valid_modules? =
      modules == :discover or
        (is_list(modules) and Enum.all?(modules, &trusted_story_module?(&1, module)))

    with true <- valid_source? and valid_modules?,
         {:ok, pages} <- normalize_pages(Map.get(metadata, :pages, [])) do
      {:ok,
       %{
         id: id,
         title: title,
         description: description,
         path: path,
         module: module,
         otp_app: otp_app,
         namespace: namespace,
         story_modules: modules,
         discovery?: modules == :discover,
         pages: pages
       }}
    else
      _ -> {:error, :invalid_book}
    end
  end

  defp normalize_book(_metadata, _module), do: {:error, :invalid_book}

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
        {:error, :invalid_book}
    end
  end

  defp application_modules(otp_app) do
    case compiled_application_modules(otp_app) do
      {:ok, modules} -> modules
      :error -> Application.spec(otp_app, :modules)
    end
  end

  defp compiled_application_modules(otp_app) do
    if Process.whereis(Mix.ProjectStack) do
      project = Mix.Project.config()

      if project[:app] == otp_app do
        ebin = Path.join(Mix.Project.app_path(), "ebin")

        modules =
          ebin
          |> Path.join("*.beam")
          |> Path.wildcard()
          |> Enum.flat_map(fn path ->
            case :beam_lib.info(String.to_charlist(path)) do
              info when is_list(info) ->
                case Keyword.fetch(info, :module) do
                  {:ok, module} when is_atom(module) -> [module]
                  _ -> []
                end

              _ ->
                []
            end
          end)

        {:ok, modules}
      else
        :error
      end
    else
      :error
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
        id = story_parts |> Enum.map(&Macro.underscore/1) |> Enum.join("/")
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
         path when is_list(path) <- :code.which(module),
         {:ok, beam} <- File.read(List.to_string(path)) do
      {:ok, :crypto.hash(:sha256, beam)}
    else
      _ -> :error
    end
  end

  defp build_stories(modules, book) do
    Enum.reduce_while(modules, {:ok, []}, fn module, {:ok, acc} ->
      case build_story(module, book) do
        {:ok, story} -> {:cont, {:ok, [story | acc]}}
        :error -> {:halt, {:error, :invalid_story}}
      end
    end)
    |> case do
      {:ok, stories} -> {:ok, Enum.reverse(stories)}
      error -> error
    end
  end

  defp build_story(module, book) do
    metadata = module.__fablebook_story__()

    with %{id: metadata_id, scenarios: scenarios}
         when is_binary(metadata_id) and is_list(scenarios) <- metadata,
         {:ok, id} <- story_id(module, book, metadata_id),
         {:ok, entries} <-
           build_scenarios(
             module,
             id,
             Map.get(metadata, :subject),
             Map.get(metadata, :tier),
             scenarios
           ) do
      {:ok, %{id: id, module: module, title: humanize(id), scenarios: entries}}
    else
      _ -> :error
    end
  end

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
         %{function: function, arity: arity, metadata: metadata}
       )
       when is_atom(function) and arity in [0, 1] and is_map(metadata) do
    title = Map.get(metadata, :title, Map.get(metadata, :desc))
    description = Map.get(metadata, :desc)

    if is_binary(title) and is_binary(description) and description != "" and
         function_exported?(module, function, arity) do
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
         description: description
       }}
    else
      :error
    end
  end

  defp build_scenario(_module, _story_id, _subject, _tier, _scenario), do: :error

  defp ensure_unique_ids(stories) do
    story_collision =
      stories
      |> Enum.group_by(& &1.id, & &1.module)
      |> Enum.find(fn {_id, modules} -> length(modules) > 1 end)

    case story_collision do
      {id, modules} ->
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
