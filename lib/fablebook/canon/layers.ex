defmodule Fablebook.Canon.Layers do
  @moduledoc false

  alias Fablebook.Canon.Entry

  @spec merge(map(), map()) :: {:ok, map()} | {:error, Fablebook.Error.t()}
  def merge(brand, product) do
    entries = merge_entries(brand.entries, product.entries)
    tokens = Map.merge(brand.tokens, product.tokens)

    {:ok, %{entries: Entry.sort(entries), tokens: tokens}}
  end

  defp merge_entries(brand, product) do
    by_key = Map.new(brand, fn entry -> {{entry.kind, entry.id}, entry} end)

    product
    |> Enum.reduce(by_key, fn entry, acc -> Map.put(acc, {entry.kind, entry.id}, entry) end)
    |> Map.values()
  end
end
