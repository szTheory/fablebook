defmodule Fablebook.CatalogComponents.Foundations.Format do
  @moduledoc false

  def color_hex(%{value: %{hex: hex}}), do: hex
  def color_hex(%{resolved: %{hex: hex}}), do: hex
  def color_hex(_token), do: "#000000"

  def color_hex_at(tokens, path) do
    case Map.fetch(tokens, path) do
      {:ok, token} -> color_hex(token)
      :error -> "#000000"
    end
  end

  def dimension(%{"value" => value, "unit" => unit}), do: "#{number(value)}#{unit}"
  def dimension(_value), do: ""

  def number(value) when is_integer(value), do: Integer.to_string(value)
  def number(value) when is_float(value), do: Float.to_string(value)
  def number(value), do: to_string(value)

  def humanize(id), do: id |> String.replace("-", " ") |> String.capitalize()
end
