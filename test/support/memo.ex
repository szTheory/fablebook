defmodule Fablebook.Test.Memo do
  @moduledoc false

  @table __MODULE__

  def create! do
    if :ets.whereis(@table) == :undefined do
      :ets.new(@table, [:named_table, :public, :set, read_concurrency: true])
    end

    :ok
  end

  def fetch(key, fun) when is_function(fun, 0) do
    case lookup(key) do
      {:ok, value} ->
        value

      :error ->
        value = fun.()
        store(key, value)
        value
    end
  end

  def digest(term) when is_map(term) and not is_struct(term) do
    term
    |> Enum.sort()
    |> Enum.reduce(:crypto.hash_init(:sha256), fn {key, value}, ctx ->
      ctx
      |> :crypto.hash_update(:erlang.term_to_binary(key, [:deterministic]))
      |> :crypto.hash_update(:erlang.term_to_binary(value, [:deterministic]))
    end)
    |> :crypto.hash_final()
  end

  def digest(term), do: :crypto.hash(:sha256, :erlang.term_to_binary(term, [:deterministic]))

  def fingerprint(lane, graph, evidence, records, extra) do
    {lane, digest(graph), digest(Map.delete(evidence, :archive_root)), digest(records),
     digest(extra)}
  end

  defp lookup(key) do
    case :ets.whereis(@table) do
      :undefined ->
        :error

      _ref ->
        case :ets.lookup(@table, key) do
          [{^key, value}] -> {:ok, value}
          [] -> :error
        end
    end
  end

  defp store(key, value) do
    if :ets.whereis(@table) != :undefined, do: :ets.insert(@table, {key, value})
  end
end
