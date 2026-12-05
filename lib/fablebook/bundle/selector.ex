defmodule Fablebook.Bundle.Selector do
  @moduledoc false

  alias Fablebook.{Catalog, Error}

  @prefix "Unsupported Scenario selector"

  @spec parse(term()) :: {:ok, {String.t(), String.t(), String.t()}} | {:error, Error.t()}
  def parse(selector) when is_binary(selector) do
    case String.split(selector, "/") do
      [book, _story, _scenario | _] = segments when book != "" ->
        if "" in segments, do: malformed(), else: {:ok, split(segments)}

      _ ->
        malformed()
    end
  end

  def parse(_selector), do: malformed()

  @spec resolve([module()], {String.t(), String.t(), String.t()}) ::
          {:ok, %{book_module: module(), book: map(), entry: map(), ids: map()}}
          | {:error, Error.t()}
  def resolve(modules, {book, story, scenario}) when is_list(modules) do
    case Enum.filter(modules, &book_with_id?(&1, book)) do
      [] ->
        not_found("no compiled Book matches")

      [module] ->
        resolve_in(module, %{"book" => book, "story" => story, "scenario" => scenario})

      _several ->
        {:error,
         Error.new(
           :invalid_attrs,
           "Scenario selector is ambiguous: more than one Book has this id",
           %{}
         )}
    end
  end

  defp split([book | rest]) do
    {scenario, story} = List.pop_at(rest, -1)
    {book, Enum.join(story, "/"), scenario}
  end

  defp resolve_in(module, %{"book" => book, "story" => story, "scenario" => scenario} = ids) do
    with {:ok, catalog} <- Catalog.load(module, "bundle"),
         {:ok, entry} <- Catalog.resolve(catalog, book, story, scenario) do
      {:ok, %{book_module: module, book: catalog.book, entry: entry, ids: ids}}
    else
      :error -> not_found("no Scenario matches")
      {:error, %Error{}} = error -> error
    end
  end

  defp book_with_id?(module, id) when is_atom(module) do
    loaded_export?(module, :__fablebook_book__, 0) and
      match?({:ok, %{id: ^id}}, safe_apply(module, :__fablebook_book__, []))
  end

  defp book_with_id?(_module, _id), do: false

  defp loaded_export?(module, function, arity) do
    match?({:module, ^module}, :code.ensure_loaded(module)) and
      function_exported?(module, function, arity)
  end

  defp safe_apply(module, function, args) do
    {:ok, apply(module, function, args)}
  rescue
    _exception -> :error
  catch
    _kind, _reason -> :error
  end

  defp malformed,
    do: {:error, Error.new(:invalid_attrs, "#{@prefix}: expected book/story/scenario", %{})}

  defp not_found(reason),
    do: {:error, Error.new(:scenario_not_found, "#{@prefix}: #{reason}", %{})}
end
