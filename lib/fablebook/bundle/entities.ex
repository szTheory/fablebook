defmodule Fablebook.Bundle.Entities do
  @moduledoc false

  @named [
    {"amp", "&"},
    {"AMP", "&"},
    {"lt", "<"},
    {"LT", "<"},
    {"gt", ">"},
    {"GT", ">"},
    {"quot", "\""},
    {"QUOT", "\""},
    {"apos", "'"},
    {"nbsp", "\u00A0"},
    {"NonBreakingSpace", "\u00A0"},
    {"colon", ":"},
    {"Tab", "\t"},
    {"tab", "\t"},
    {"NewLine", "\n"},
    {"newline", "\n"},
    {"sol", "/"},
    {"bsol", "\\"},
    {"equals", "="},
    {"period", "."},
    {"lowbar", "_"},
    {"UnderBar", "_"},
    {"comma", ","},
    {"semi", ";"},
    {"lpar", "("},
    {"rpar", ")"},
    {"num", "#"},
    {"excl", "!"},
    {"quest", "?"},
    {"commat", "@"},
    {"ast", "*"},
    {"midast", "*"},
    {"plus", "+"},
    {"lsqb", "["},
    {"lbrack", "["},
    {"rsqb", "]"},
    {"rbrack", "]"},
    {"lcub", "{"},
    {"lbrace", "{"},
    {"rcub", "}"},
    {"rbrace", "}"},
    {"verbar", "|"},
    {"vert", "|"},
    {"VerticalLine", "|"},
    {"percnt", "%"},
    {"dollar", "$"},
    {"Hat", "^"},
    {"grave", "`"},
    {"DiacriticalGrave", "`"},
    {"tilde", "\u02DC"},
    {"DiacriticalTilde", "\u02DC"},
    {"hyphen", "\u2010"},
    {"dash", "\u2010"},
    {"ndash", "\u2013"},
    {"mdash", "\u2014"},
    {"minus", "\u2212"},
    {"hellip", "\u2026"},
    {"lsquo", "\u2018"},
    {"rsquo", "\u2019"},
    {"sbquo", "\u201A"},
    {"ldquo", "\u201C"},
    {"rdquo", "\u201D"},
    {"bdquo", "\u201E"},
    {"laquo", "\u00AB"},
    {"raquo", "\u00BB"},
    {"middot", "\u00B7"},
    {"bull", "\u2022"},
    {"times", "\u00D7"},
    {"divide", "\u00F7"},
    {"deg", "\u00B0"},
    {"copy", "\u00A9"},
    {"reg", "\u00AE"},
    {"trade", "\u2122"},
    {"sect", "\u00A7"},
    {"para", "\u00B6"},
    {"cent", "\u00A2"},
    {"pound", "\u00A3"},
    {"euro", "\u20AC"},
    {"yen", "\u00A5"},
    {"larr", "\u2190"},
    {"rarr", "\u2192"},
    {"uarr", "\u2191"},
    {"darr", "\u2193"},
    {"harr", "\u2194"},
    {"check", "\u2713"},
    {"cross", "\u2717"},
    {"ensp", "\u2002"},
    {"emsp", "\u2003"},
    {"thinsp", "\u2009"}
  ]
  @names Enum.map(@named, &elem(&1, 0))
  @legacy ~w(
    AElig AMP Aacute Acirc Agrave Aring Atilde Auml COPY Ccedil
    ETH Eacute Ecirc Egrave Euml GT Iacute Icirc Igrave Iuml
    LT Ntilde Oacute Ocirc Ograve Oslash Otilde Ouml QUOT REG
    THORN Uacute Ucirc Ugrave Uuml Yacute aacute acirc acute aelig
    agrave amp aring atilde auml brvbar ccedil cedil cent copy
    curren deg divide eacute ecirc egrave eth euml frac12 frac14
    frac34 gt iacute icirc iexcl igrave iquest iuml laquo lt
    macr micro middot nbsp not ntilde oacute ocirc ograve ordf
    ordm oslash otilde ouml para plusmn pound quot raquo reg
    sect shy sup1 sup2 sup3 szlig thorn times uacute ucirc
    ugrave uml uuml yacute yen yuml
  )
  @max_digits 8

  @spec decode(binary()) :: binary()
  def decode(input) when is_binary(input), do: decode(input, <<>>)

  @spec unknown_reference?(binary()) :: boolean()
  def unknown_reference?(input) when is_binary(input) do
    named_unknown?(input) or numeric_unknown?(input) or bare_legacy?(input)
  end

  defp named_unknown?(input) do
    ~r/&([A-Za-z][A-Za-z0-9]*);/
    |> Regex.scan(input, capture: :all_but_first)
    |> Enum.any?(fn [name] -> name not in @names end)
  end

  defp numeric_unknown?(input) do
    ~r/&(#(?:[xX][0-9A-Fa-f]+|[0-9]+))/
    |> Regex.scan(input, capture: :all_but_first)
    |> Enum.any?(fn [reference] ->
      case reference(reference) do
        {:ok, <<codepoint::utf8>>, _rest} -> codepoint in 0x80..0x9F
        _ -> true
      end
    end)
  end

  defp bare_legacy?(input) do
    input
    |> :binary.matches("&")
    |> Enum.any?(fn {start, 1} ->
      rest = binary_part(input, start + 1, byte_size(input) - start - 1)

      Enum.any?(
        @legacy,
        &(String.starts_with?(rest, &1) and not String.starts_with?(rest, &1 <> ";"))
      )
    end)
  end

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
    input = String.trim_leading(input, "0")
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
