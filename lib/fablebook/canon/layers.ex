defmodule Fablebook.Canon.Layers do
  @moduledoc false

  alias Fablebook.Canon.Entry
  alias Fablebook.Error

  @spec merge(map(), map()) :: {:ok, map()} | {:error, Error.t()}
  def merge(brand, product) do
    waivers = Map.get(product, :waivers, %{})

    with :ok <- check_entry_waivers(brand.entries, product.entries),
         :ok <- check_token_waivers(brand.tokens, product.tokens, waivers) do
      {:ok,
       %{
         entries: brand.entries |> merge_entries(product.entries) |> Entry.sort(),
         tokens: Map.merge(brand.tokens, product.tokens)
       }}
    end
  end

  defp check_entry_waivers(brand, product) do
    brand_keys = MapSet.new(brand, &{&1.kind, &1.id})

    Enum.reduce_while(product, :ok, fn entry, :ok ->
      if MapSet.member?(brand_keys, {entry.kind, entry.id}) and not waiver_reason?(entry) do
        {:halt,
         {:error,
          invalid("Product canon overrides a brand entry without a waiver", %{
            file: entry.file,
            kind: entry.kind,
            id: entry.id,
            fix: ~s(Add waiver:\n  reason: "..." to the product entry.)
          })}}
      else
        {:cont, :ok}
      end
    end)
  end

  defp waiver_reason?(%{data: %{"waiver" => %{"reason" => reason}}}) when is_binary(reason),
    do: String.trim(reason) != ""

  defp waiver_reason?(_entry), do: false

  defp check_token_waivers(brand, product, waivers) do
    Enum.reduce_while(product, :ok, fn {path, _token}, :ok ->
      if Map.has_key?(brand, path) and not valid_reason?(Map.get(waivers, path)) do
        {:halt,
         {:error,
          invalid("Product token override requires a waiver", %{
            path: path,
            fix: "Add {path, reason} to product/waivers.json"
          })}}
      else
        {:cont, :ok}
      end
    end)
  end

  defp valid_reason?(reason), do: is_binary(reason) and String.trim(reason) != ""

  defp merge_entries(brand, product) do
    by_key = Map.new(brand, fn entry -> {{entry.kind, entry.id}, entry} end)

    product
    |> Enum.reduce(by_key, fn entry, acc -> Map.put(acc, {entry.kind, entry.id}, entry) end)
    |> Map.values()
  end

  defp invalid(message, details), do: Error.new(:canon_invalid, message, details)
end
