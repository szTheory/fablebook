defmodule Fablebook.Test.CanonGenerators do
  @moduledoc false

  import StreamData

  @keys ~w(alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu nu xi omicron pi
           rho sigma tau upsilon phi chi psi omega k01 k02 k03 k04 k05 k06 k07 k08)
  @dates ~w(2026-12-20 1999-01-01)
  @reserved ~w(true false null ~ yes no on off y n)
  @special ~w(& * ! { [ | > % ' ")

  def document do
    map_of(key(), value(), min_length: 1, max_length: 6)
  end

  def encode(document) do
    ["---\n", encode_map(document, 0), "---\n", "Body text.\n"]
    |> IO.iodata_to_binary()
  end

  defp value do
    one_of([
      scalar(),
      list_of(scalar(), max_length: 3),
      map_of(key(), scalar(), min_length: 1, max_length: 3),
      list_of(map_of(key(), scalar(), min_length: 1, max_length: 2), max_length: 3)
    ])
  end

  defp scalar do
    one_of([
      text(),
      member_of(@dates),
      integer(-999..999),
      float(min: -1000.0, max: 1000.0),
      boolean(),
      constant(nil)
    ])
  end

  defp key, do: member_of(@keys)

  defp text do
    string(Enum.concat([?a..?z, ?A..?Z, ?0..?9, [?\s, ?:, ?-, ?#]]), min_length: 1, max_length: 8)
  end

  defp encode_map(map, indent) do
    Enum.map(map, fn {key, value} -> encode_pair(key, value, indent) end)
  end

  defp encode_pair(key, value, indent) when is_map(value),
    do: [pad(indent), key, ":\n", encode_map(value, indent + 2)]

  defp encode_pair(key, value, indent) when is_list(value) do
    if Enum.all?(value, &(not is_map(&1))) do
      [pad(indent), key, ": ", encode_inline(value), "\n"]
    else
      [pad(indent), key, ":\n", encode_list(value, indent + 2)]
    end
  end

  defp encode_pair(key, value, indent),
    do: [pad(indent), key, ": ", encode_scalar(value), "\n"]

  defp encode_list(items, indent) do
    Enum.map(items, fn item ->
      [{key, value} | rest] = Enum.to_list(item)

      [
        pad(indent),
        "- ",
        key,
        ": ",
        encode_scalar(value),
        "\n",
        Enum.map(rest, fn {k, v} -> encode_pair(k, v, indent + 2) end)
      ]
    end)
  end

  defp encode_inline([]), do: "[]"

  defp encode_inline(items), do: ["[", Enum.map_intersperse(items, ", ", &encode_scalar/1), "]"]

  defp encode_scalar(nil), do: "null"
  defp encode_scalar(true), do: "true"
  defp encode_scalar(false), do: "false"
  defp encode_scalar(value) when is_integer(value), do: Integer.to_string(value)
  defp encode_scalar(value) when is_float(value), do: Float.to_string(value)

  defp encode_scalar(value) when is_binary(value) do
    if quote?(value), do: ["\"", escape(value), "\""], else: value
  end

  defp quote?(value) do
    value == "" or String.downcase(value) in @reserved or value in @dates or number?(value) or
      String.starts_with?(value, @special) or String.contains?(value, [": ", "#"]) or
      value != String.trim(value)
  end

  defp number?(value) do
    case Integer.parse(value) do
      {_integer, ""} -> true
      _ -> match?({_, ""}, Float.parse(value))
    end
  end

  defp escape(value) do
    value |> String.replace("\\", "\\\\") |> String.replace("\"", "\\\"")
  end

  defp pad(indent), do: String.duplicate(" ", indent)
end
