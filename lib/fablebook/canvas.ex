defmodule Fablebook.Canvas do
  @moduledoc false

  alias Fablebook.Bundle.Bounded
  alias Fablebook.Error
  alias Fablebook.Render
  alias Phoenix.HTML.Safe
  alias Phoenix.LiveView.{Component, Comprehension, Rendered}

  @timeout_ms 2_000
  @max_heap_words 8_000_000
  @component_prefix "cannot convert component"

  @type rendered :: {:markup, binary()} | :inline

  @doc false
  @spec timeout_ms() :: pos_integer()
  def timeout_ms, do: @timeout_ms

  @doc false
  @spec max_heap_words() :: pos_integer()
  def max_heap_words, do: @max_heap_words

  @doc false
  @spec contain((-> term()), keyword()) :: {:ok, term()} | {:error, Error.t()}
  def contain(fun, opts \\ []) when is_function(fun, 0) do
    timeout = Keyword.get(opts, :timeout, @timeout_ms)

    case Bounded.run(fun, timeout, max_heap_words: @max_heap_words) do
      {:ok, value} ->
        {:ok, value}

      {:error, :timeout} ->
        {:error, Error.new(:render_timeout, "Scenario rendering timed out")}

      {:error, :heap_exceeded} ->
        {:error, memory_error()}

      {:error, {:exit, _reason}} ->
        {:error, Error.new(:render_failed, "Scenario rendering failed")}
    end
  end

  @doc false
  @spec prepare(map(), keyword()) :: {:ok, map()} | {:error, Error.t()}
  def prepare(entry, opts \\ []) do
    case contain(fn -> Render.prepare(entry, %{}) end, opts) do
      {:ok, result} -> result
      {:error, %Error{}} = error -> error
    end
  end

  @doc false
  @spec render(map(), keyword()) :: {:ok, rendered()} | {:error, Error.t()}
  def render(prepared, opts \\ []) do
    case contain(fn -> flatten(prepared) end, opts) do
      {:ok, result} -> result
      {:error, %Error{}} = error -> error
    end
  end

  defp flatten(prepared) do
    with {:ok, %Rendered{} = rendered} <- Render.render_prepared(prepared) do
      flatten_rendered(rendered)
    end
  end

  defp flatten_rendered(rendered) do
    {:ok, {:markup, rendered |> Safe.to_iodata() |> IO.iodata_to_binary()}}
  rescue
    error in ArgumentError ->
      if String.starts_with?(Exception.message(error), @component_prefix) do
        probe(rendered)
        {:ok, :inline}
      else
        reraise error, __STACKTRACE__
      end
  end

  # Mirrors the Phoenix.HTML.Safe implementations of the documented structs but
  # leaves stateful LiveComponent structs unevaluated.
  defp probe(%Rendered{dynamic: dynamic}), do: dynamic.(false) |> Enum.each(&probe/1)

  defp probe(%Comprehension{entries: entries}) do
    for {_key, _vars, render} <- entries, do: render.(%{}, false) |> Enum.each(&probe/1)
    :ok
  end

  defp probe(%Component{}), do: :ok

  defp probe(%_{} = struct) do
    _ = Safe.to_iodata(struct)
    :ok
  end

  defp probe(_other), do: :ok

  defp memory_error,
    do:
      Error.new(:render_memory_exceeded, "Scenario used more memory than the render limit allows")
end
