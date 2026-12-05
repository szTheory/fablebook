defmodule Fablebook.HTML.Tokenizer do
  @moduledoc false

  @max_bytes 131_072
  @max_tokens 65_536
  @inline_style_element "sty" <> "le"
  @raw_text_elements ["script", @inline_style_element]

  @type reason ::
          :too_large
          | :invalid_utf8
          | :too_many_tokens
          | :stray_lt
          | :doctype
          | :cdata
          | :bogus_comment
          | :duplicate_attribute
          | :unterminated
          | :invalid_tag
          | :invalid_attribute

  @type token ::
          {:open, String.t(), [{String.t(), String.t() | nil}], boolean()}
          | {:close, String.t()}
          | {:text, String.t()}
          | {:comment, String.t()}

  defguardp is_ws(c) when c in [?\s, ?\t, ?\n, ?\r, ?\f]
  defguardp is_letter(c) when c in ?a..?z or c in ?A..?Z
  defguardp is_name_char(c) when is_letter(c) or c in ?0..?9 or c == ?-
  defguardp is_attr_start(c) when is_letter(c) or c in [?_, ?:]
  defguardp is_attr_char(c) when is_letter(c) or c in ?0..?9 or c in [?_, ?:, ?., ?-]

  @spec tokenize(term(), keyword()) :: {:ok, [token()]} | {:error, reason()}
  def tokenize(input, opts \\ [])

  def tokenize(input, opts) when is_binary(input) do
    cond do
      byte_size(input) > @max_bytes -> {:error, :too_large}
      not valid?(input) -> {:error, :invalid_utf8}
      true -> scan(input, [], 0, Keyword.get(opts, :max_tokens, @max_tokens))
    end
  end

  def tokenize(_input, _opts), do: {:error, :invalid_utf8}

  @spec serialize([token()]) :: String.t()
  def serialize(tokens), do: tokens |> Enum.map(&serialize_token/1) |> IO.iodata_to_binary()

  defp serialize_token({:text, raw}), do: raw
  defp serialize_token({:comment, raw}), do: ["<!--", raw, "-->"]
  defp serialize_token({:close, name}), do: ["</", name, ">"]

  defp serialize_token({:open, name, attrs, self_closing?}),
    do: [
      "<",
      name,
      Enum.map(attrs, &serialize_attribute/1),
      if(self_closing?, do: "/>", else: ">")
    ]

  defp serialize_attribute({name, nil}), do: [?\s, name]

  defp serialize_attribute({name, value}) do
    quote_mark = if String.contains?(value, "\""), do: "'", else: "\""
    [?\s, name, "=", quote_mark, value, quote_mark]
  end

  defp valid?(input), do: String.valid?(input) and :binary.match(input, <<0>>) == :nomatch

  defp scan(<<>>, acc, n, max) when n <= max, do: {:ok, Enum.reverse(acc)}
  defp scan(_rest, _acc, n, max) when n >= max, do: {:error, :too_many_tokens}
  defp scan("<!--" <> rest, acc, n, max), do: comment(rest, acc, n, max)
  defp scan("<![CDATA[" <> _rest, _acc, _n, _max), do: {:error, :cdata}

  defp scan("<!" <> rest, _acc, _n, _max),
    do: if(doctype?(rest), do: {:error, :doctype}, else: {:error, :bogus_comment})

  defp scan("<?" <> _rest, _acc, _n, _max), do: {:error, :bogus_comment}

  defp scan("</" <> rest, acc, n, max) do
    with {:ok, name, rest} <- close_tag(rest), do: scan(rest, [{:close, name} | acc], n + 1, max)
  end

  defp scan(<<"<", c, rest::binary>>, acc, n, max) when is_letter(c) do
    with {:ok, name, attrs, self_closing?, rest} <- open_tag(<<c, rest::binary>>),
         {:ok, text, rest} <- raw_text(name, self_closing?, rest) do
      tokens = [{:open, name, attrs, self_closing?} | text]
      scan(rest, Enum.reverse(tokens, acc), n + length(tokens), max)
    end
  end

  defp scan("<" <> _rest, _acc, _n, _max), do: {:error, :stray_lt}

  defp scan(input, acc, n, max) do
    {text, rest} = split_text(input)
    scan(rest, [{:text, text} | acc], n + 1, max)
  end

  defp split_text(input) do
    case :binary.match(input, "<") do
      :nomatch ->
        {input, <<>>}

      {pos, _} ->
        <<text::binary-size(^pos), rest::binary>> = input
        {text, rest}
    end
  end

  defp doctype?(<<name::binary-size(7), _::binary>>),
    do: String.downcase(name, :ascii) == "doctype"

  defp doctype?(_), do: false

  defp comment(<<">", _::binary>>, _acc, _n, _max), do: {:error, :bogus_comment}
  defp comment(<<"->", _::binary>>, _acc, _n, _max), do: {:error, :bogus_comment}

  defp comment(rest, acc, n, max) do
    case :binary.split(rest, "-->") do
      [body, rest] ->
        if nested_comment?(body),
          do: {:error, :bogus_comment},
          else: scan(rest, [{:comment, body} | acc], n + 1, max)

      [_] ->
        {:error, :unterminated}
    end
  end

  defp nested_comment?(body), do: contains?(body, "--!>") or contains?(body, "<!--")

  defp contains?(binary, pattern), do: :binary.match(binary, pattern) != :nomatch

  defp close_tag(<<>>), do: {:error, :unterminated}
  defp close_tag(<<c, _::binary>>) when c == ?> or is_ws(c), do: {:error, :bogus_comment}

  defp close_tag(input) do
    with {:ok, name, rest} <- tag_name(input) do
      case skip_ws(rest) do
        ">" <> rest -> {:ok, name, rest}
        <<>> -> {:error, :unterminated}
        _ -> {:error, :invalid_tag}
      end
    end
  end

  defp open_tag(input) do
    with {:ok, name, rest} <- tag_name(input),
         :ok <- tag_boundary(rest),
         {:ok, attrs, self_closing?, rest} <- attributes(rest, {[], MapSet.new()}, true) do
      {:ok, name, attrs, self_closing?, rest}
    end
  end

  defp tag_name(<<c, _::binary>> = input) when is_letter(c) do
    len = name_length(input, 0)
    <<name::binary-size(^len), rest::binary>> = input
    {:ok, String.downcase(name, :ascii), rest}
  end

  defp tag_name(_input), do: {:error, :invalid_tag}

  defp name_length(<<c, rest::binary>>, len) when is_name_char(c), do: name_length(rest, len + 1)
  defp name_length(_rest, len), do: len

  defp tag_boundary(<<>>), do: {:error, :unterminated}
  defp tag_boundary(<<c, _::binary>>) when c in [?/, ?>] or is_ws(c), do: :ok
  defp tag_boundary(_rest), do: {:error, :invalid_tag}

  defp skip_ws(<<c, rest::binary>>) when is_ws(c), do: skip_ws(rest)
  defp skip_ws(input), do: input

  defp attributes(input, state, separated?) do
    trimmed = skip_ws(input)
    attribute(trimmed, state, separated? or byte_size(trimmed) < byte_size(input))
  end

  defp attribute(<<>>, _acc, _separated?), do: {:error, :unterminated}
  defp attribute("/", _acc, _separated?), do: {:error, :unterminated}

  defp attribute(">" <> rest, {acc, _seen}, _separated?),
    do: {:ok, Enum.reverse(acc), false, rest}

  defp attribute("/>" <> rest, {acc, _seen}, _separated?),
    do: {:ok, Enum.reverse(acc), true, rest}

  defp attribute(<<c, _::binary>> = input, {acc, seen}, true) when is_attr_start(c) do
    with {:ok, name, rest} <- attribute_name(input),
         :ok <- unique(name, seen),
         {:ok, value, rest} <- attribute_value(rest) do
      attributes(rest, {[{name, value} | acc], MapSet.put(seen, name)}, false)
    end
  end

  defp attribute(_input, _acc, _separated?), do: {:error, :invalid_attribute}

  defp attribute_name(input) do
    len = attribute_name_length(input, 0)
    <<name::binary-size(^len), rest::binary>> = input
    {:ok, String.downcase(name, :ascii), rest}
  end

  defp attribute_name_length(<<c, rest::binary>>, len) when is_attr_char(c),
    do: attribute_name_length(rest, len + 1)

  defp attribute_name_length(_rest, len), do: len

  defp unique(name, seen),
    do: if(MapSet.member?(seen, name), do: {:error, :duplicate_attribute}, else: :ok)

  defp attribute_value(input) do
    case skip_ws(input) do
      "=" <> rest -> rest |> skip_ws() |> value()
      _ -> {:ok, nil, input}
    end
  end

  defp value(<<>>), do: {:error, :unterminated}

  defp value(<<quote_mark, rest::binary>>) when quote_mark in [?", ?'] do
    case :binary.split(rest, <<quote_mark>>) do
      [value, rest] -> {:ok, value, rest}
      [_] -> {:error, :unterminated}
    end
  end

  defp value(input), do: unquoted(input, input, 0)

  defp unquoted(<<>>, _input, _len), do: {:error, :unterminated}

  defp unquoted(<<c, _::binary>>, _input, 0) when c == ?> or is_ws(c),
    do: {:error, :invalid_attribute}

  defp unquoted(<<c, _::binary>>, input, len) when c == ?> or is_ws(c) do
    <<value::binary-size(^len), rest::binary>> = input
    {:ok, value, rest}
  end

  defp unquoted(<<c, _::binary>>, _input, _len) when c in [?", ?', ?=, ?<, ?`],
    do: {:error, :invalid_attribute}

  defp unquoted(<<_, rest::binary>>, input, len), do: unquoted(rest, input, len + 1)

  defp raw_text(name, false, rest) when name in @raw_text_elements do
    case close_position(rest, name, 0) do
      nil ->
        {:error, :unterminated}

      pos ->
        <<text::binary-size(^pos), rest::binary>> = rest
        raw_text_tokens(text, rest)
    end
  end

  defp raw_text(_name, _self_closing?, rest), do: {:ok, [], rest}

  defp raw_text_tokens("", rest), do: {:ok, [], rest}

  defp raw_text_tokens(text, rest) do
    if contains?(text, "<!--"), do: {:error, :bogus_comment}, else: {:ok, [{:text, text}], rest}
  end

  defp close_position(input, name, from) do
    case :binary.match(input, "</", scope: {from, byte_size(input) - from}) do
      :nomatch ->
        nil

      {pos, 2} ->
        if closes?(input, pos + 2, name), do: pos, else: close_position(input, name, pos + 2)
    end
  end

  defp closes?(input, pos, name) do
    len = byte_size(name)

    case input do
      <<_::binary-size(^pos), candidate::binary-size(^len), c, _::binary>> ->
        String.downcase(candidate, :ascii) == name and (c in [?/, ?>] or is_ws(c))

      _ ->
        false
    end
  end
end
