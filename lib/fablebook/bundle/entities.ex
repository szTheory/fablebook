defmodule Fablebook.Bundle.Entities do
  @moduledoc false

  @named [
    {"amp", "&"},
    {"lt", "<"},
    {"gt", ">"},
    {"quot", "\""},
    {"apos", "'"},
    {"nbsp", " "},
    {"colon", ":"},
    {"Tab", "\t"},
    {"tab", "\t"},
    {"NewLine", "\n"},
    {"newline", "\n"},
    {"sol", "/"}
  ]
  @max_digits 8

  @spec decode(binary()) :: binary()
  def decode(input) when is_binary(input), do: decode(input, <<>>)

  @spec escape(binary(), :text | :attr) :: binary()
  def escape(input, kind) when is_binary(input) and kind in [:text, :attr],
    do: escape(input, kind, <<>>)

  defp decode(<<>>, acc), do: acc

  defp decode(<<"&", rest::binary>>, acc) do
    case reference(rest) do
      {:ok, decoded, rest} -> decode(rest, <<acc::binary, decoded::binary>>)
      :error -> decode(rest, <<acc::binary, ?&>>)
    end
  end

  defp decode(<<c, rest::binary>>, acc), do: decode(rest, <<acc::binary, c>>)

  defp reference(<<"#x", rest::binary>>), do: numeric(rest, 16)
  defp reference(<<"#X", rest::binary>>), do: numeric(rest, 16)
  defp reference(<<"#", rest::binary>>), do: numeric(rest, 10)

  for {name, value} <- @named do
    defp reference(<<unquote(name), ";", rest::binary>>), do: {:ok, unquote(value), rest}
  end

  defp reference(_rest), do: :error

  defp numeric(input, base) do
    len = digit_length(input, base, 0)

    with true <- len in 1..@max_digits,
         <<digits::binary-size(^len), rest::binary>> <- input,
         {codepoint, ""} <- Integer.parse(digits, base),
         true <- scalar?(codepoint) do
      {:ok, <<codepoint::utf8>>, drop_semicolon(rest)}
    else
      _ -> :error
    end
  end

  defp digit_length(<<c, rest::binary>>, base, len) when len <= @max_digits do
    if digit?(c, base), do: digit_length(rest, base, len + 1), else: len
  end

  defp digit_length(_input, _base, len), do: len

  defp digit?(c, 10), do: c in ?0..?9
  defp digit?(c, 16), do: c in ?0..?9 or c in ?a..?f or c in ?A..?F

  defp scalar?(codepoint),
    do: codepoint in 1..0x10FFFF and codepoint not in 0xD800..0xDFFF

  defp drop_semicolon(<<";", rest::binary>>), do: rest
  defp drop_semicolon(rest), do: rest

  defp escape(<<>>, _kind, acc), do: acc
  defp escape(<<"&", rest::binary>>, kind, acc), do: escape(rest, kind, <<acc::binary, "&amp;">>)
  defp escape(<<"<", rest::binary>>, kind, acc), do: escape(rest, kind, <<acc::binary, "&lt;">>)
  defp escape(<<">", rest::binary>>, kind, acc), do: escape(rest, kind, <<acc::binary, "&gt;">>)

  defp escape(<<"\"", rest::binary>>, :attr, acc),
    do: escape(rest, :attr, <<acc::binary, "&quot;">>)

  defp escape(<<c, rest::binary>>, kind, acc), do: escape(rest, kind, <<acc::binary, c>>)
end
