defmodule Fablebook.Canon.Frontmatter do
  @moduledoc false

  alias Fablebook.Error

  @max_frontmatter 16_384
  @max_body 262_144
  @max_keys 128
  @max_items 1_000
  @max_depth 3
  @message "Canon frontmatter is invalid"

  @type parsed :: %{
          data: map(),
          key_lines: %{optional(String.t()) => pos_integer()},
          body: binary(),
          body_line: pos_integer()
        }

  @spec parse(binary(), String.t()) :: {:ok, parsed()} | {:error, Error.t()}
  def parse(bytes, file) when is_binary(bytes) and is_binary(file) do
    with :ok <- validate_bytes(bytes, file),
         {:ok, front, body, body_line} <- split_document(bytes, file),
         :ok <- within_cap(front_size(front), @max_frontmatter, file, "frontmatter", 16),
         :ok <- within_cap(byte_size(body), @max_body, file, "body", 256),
         {:ok, lines} <- lex(front, file),
         {:ok, data, rest, key_lines} <- block(lines, 0, 1, file),
         :ok <- complete(data, rest, file) do
      {:ok, %{data: data, key_lines: key_lines, body: body, body_line: body_line}}
    end
  end

  def parse(_bytes, file), do: error(file, 1, nil, nil, "Pass the file contents as a binary.")

  defp validate_bytes(bytes, file) do
    cond do
      not String.valid?(bytes) -> error(file, 1, nil, nil, "Save the file as UTF-8.")
      :binary.match(bytes, <<0>>) != :nomatch -> error(file, 1, nil, nil, "Remove the NUL byte.")
      true -> :ok
    end
  end

  defp split_document(bytes, file) do
    case String.split(bytes, "\n") do
      [first | rest] ->
        if strip_cr(first) == "---",
          do: closing(rest, file, 2, []),
          else: error(file, 1, nil, nil, ~s(Start the file with a "---" line.))

      _ ->
        error(file, 1, nil, nil, ~s(Start the file with a "---" line.))
    end
  end

  defp closing([], file, line, _acc),
    do: error(file, line, nil, nil, ~s(Close the frontmatter with a "---" line.))

  defp closing([raw | rest], file, line, acc) do
    if strip_cr(raw) == "---",
      do: {:ok, Enum.reverse(acc), Enum.join(rest, "\n"), line + 1},
      else: closing(rest, file, line + 1, [{line, strip_cr(raw)} | acc])
  end

  defp strip_cr(raw) do
    if String.ends_with?(raw, "\r"),
      do: binary_part(raw, 0, byte_size(raw) - 1),
      else: raw
  end

  defp front_size(front),
    do: Enum.reduce(front, 0, fn {_, text}, size -> size + byte_size(text) + 1 end)

  defp within_cap(size, cap, _file, _name, _kib) when size <= cap, do: :ok

  defp within_cap(_size, cap, file, name, kib),
    do: error(file, 1, nil, nil, "Keep the #{name} under #{kib} KiB (#{cap} bytes).")

  defp lex(lines, file) do
    lines
    |> Enum.reduce_while({:ok, []}, fn {line, raw}, {:ok, acc} ->
      case lex_line(line, raw, file) do
        :skip -> {:cont, {:ok, acc}}
        {:ok, entry} -> {:cont, {:ok, [entry | acc]}}
        {:error, _} = failure -> {:halt, failure}
      end
    end)
    |> reverse_ok()
  end

  defp lex_line(_line, "", _file), do: :skip

  defp lex_line(line, raw, file) do
    cond do
      String.starts_with?(raw, "\t") ->
        error(file, line, nil, nil, "Indent with spaces, never a tab.")

      String.trim(raw) == "" ->
        :skip

      String.starts_with?(String.trim_leading(raw), "#") ->
        :skip

      String.starts_with?(raw, "%") ->
        error(file, line, nil, raw, "Remove the YAML directive.")

      true ->
        indent = indent_of(raw, 0)

        if rem(indent, 2) == 0 do
          {:ok, {line, indent, binary_part(raw, indent, byte_size(raw) - indent)}}
        else
          error(file, line, nil, raw, "Indent by exactly 2 spaces per level.")
        end
    end
  end

  defp indent_of(<<" ", rest::binary>>, count), do: indent_of(rest, count + 1)
  defp indent_of(_raw, count), do: count

  defp block([], _indent, _depth, _file), do: {:ok, %{}, [], %{}}

  defp block([{line, ind, _} | _] = _lines, indent, _depth, file) when ind > indent,
    do: error(file, line, nil, nil, "Indent by exactly 2 spaces per level.")

  defp block([{_, ind, _} | _] = lines, indent, _depth, _file) when ind < indent,
    do: {:ok, %{}, lines, %{}}

  defp block([{_, _, text} | _] = lines, indent, depth, file) do
    if list_item?(text),
      do: list_block(lines, indent, depth, file),
      else: map_block(lines, indent, depth, file)
  end

  defp map_block(lines, indent, depth, file),
    do: map_block(lines, indent, depth, file, %{}, %{}, 0)

  defp map_block([], _indent, _depth, _file, data, key_lines, _count),
    do: {:ok, data, [], key_lines}

  defp map_block([{_, ind, _} | _] = lines, indent, _depth, _file, data, key_lines, _count)
       when ind < indent,
       do: {:ok, data, lines, key_lines}

  defp map_block([{line, ind, _} | _], indent, _depth, file, _data, _key_lines, _count)
       when ind > indent,
       do: error(file, line, nil, nil, "Indent nested keys by exactly 2 spaces.")

  defp map_block([{line, _, _} | _], _indent, _depth, file, _data, _key_lines, count)
       when count >= @max_keys,
       do: error(file, line, nil, nil, "Use at most #{@max_keys} keys in one block.")

  defp map_block([{line, _, text} | rest], indent, depth, file, data, key_lines, count) do
    with {:ok, key, value_text} <- split_key(text, line, file),
         :ok <- unique_key(key, data, line, file),
         {:ok, value, rest} <- map_value(value_text, line, rest, indent, depth, file, key) do
      key_lines = if indent == 0, do: Map.put(key_lines, key, line), else: key_lines
      map_block(rest, indent, depth, file, Map.put(data, key, value), key_lines, count + 1)
    end
  end

  defp split_key("", line, file), do: error(file, line, nil, nil, "Write a key and a value.")

  defp split_key(text, line, file) do
    case :binary.split(text, ": ") do
      [key, value] ->
        check_key(key, String.trim(value), text, line, file)

      [_] ->
        if String.ends_with?(text, ":") do
          check_key(binary_part(text, 0, byte_size(text) - 1), "", text, line, file)
        else
          error(file, line, nil, text, "Write the key as 'key: value'.")
        end
    end
  end

  defp check_key(key, value, text, line, file) do
    if valid_key?(key),
      do: {:ok, key, value},
      else: error(file, line, nil, text, "Use letters, digits, '_' or '-' in the key.")
  end

  defp valid_key?(key) do
    key != "" and
      key
      |> :binary.bin_to_list()
      |> Enum.all?(fn char ->
        char in ?a..?z or char in ?A..?Z or char in ?0..?9 or char in [?_, ?-, ?.]
      end)
  end

  defp unique_key(key, data, line, file) do
    if Map.has_key?(data, key),
      do: error(file, line, key, nil, "Remove the duplicate key."),
      else: :ok
  end

  defp map_value("", line, rest, indent, depth, file, key) do
    case rest do
      [{_, next, _} | _] when next > indent -> nested(rest, line, indent, depth, file, key)
      _ -> {:ok, nil, rest}
    end
  end

  defp map_value(text, line, rest, _indent, _depth, file, key) do
    with {:ok, value} <- scalar(text, file, line, key), do: {:ok, value, rest}
  end

  defp nested([{line, next, _} | _] = _lines, _at, indent, _depth, file, _key)
       when next != indent + 2,
       do: error(file, line, nil, nil, "Indent nested keys by exactly 2 spaces.")

  defp nested(lines, _at, _indent, depth, file, _key) when depth >= @max_depth,
    do: error(file, hd(lines) |> elem(0), nil, nil, "Nest at most #{@max_depth} levels deep.")

  defp nested(lines, _at, indent, depth, file, _key) do
    with {:ok, value, rest, _nested_lines} <- block(lines, indent + 2, depth + 1, file),
         do: {:ok, value, rest}
  end

  defp list_block(lines, indent, depth, file), do: list_block(lines, indent, depth, file, [], 0)

  defp list_block([], _indent, _depth, _file, acc, _count),
    do: {:ok, Enum.reverse(acc), [], %{}}

  defp list_block([{_, ind, _} | _] = lines, indent, _depth, _file, acc, _count)
       when ind < indent,
       do: {:ok, Enum.reverse(acc), lines, %{}}

  defp list_block([{line, ind, _} | _], indent, _depth, file, _acc, _count)
       when ind > indent,
       do: error(file, line, nil, nil, "Indent list items by exactly 2 spaces.")

  defp list_block([{line, _, _} | _], _indent, _depth, file, _acc, count)
       when count >= @max_items,
       do: error(file, line, nil, nil, "Use at most #{@max_items} list items.")

  defp list_block([{line, _, text} | rest], indent, depth, file, acc, count) do
    with {:ok, item} <- list_item_text(text, line, file),
         {:ok, value, rest} <- list_value(item, line, rest, indent, depth, file) do
      list_block(rest, indent, depth, file, [value | acc], count + 1)
    end
  end

  defp list_item_text("-", _line, _file), do: {:ok, ""}
  defp list_item_text("- " <> item, _line, _file), do: {:ok, String.trim(item)}

  defp list_item_text(text, line, file),
    do: error(file, line, nil, text, "Start each list item with '- '.")

  defp list_value("", line, rest, indent, depth, file) do
    case rest do
      [{_, next, _} | _] when next > indent -> nested(rest, line, indent, depth, file, nil)
      _ -> {:ok, nil, rest}
    end
  end

  defp list_value(text, line, rest, indent, depth, file) do
    if map_item?(text),
      do: map_item(text, line, rest, indent, depth, file),
      else: scalar_item(text, line, rest, file)
  end

  defp scalar_item(text, line, rest, file) do
    with {:ok, value} <- scalar(text, file, line, nil), do: {:ok, value, rest}
  end

  defp map_item?(text) do
    case :binary.split(text, ": ") do
      [key, _value] ->
        valid_key?(key)

      [_] ->
        String.ends_with?(text, ":") and valid_key?(binary_part(text, 0, byte_size(text) - 1))
    end
  end

  defp map_item(text, line, rest, indent, depth, file) do
    with {:ok, key, value_text} <- split_key(text, line, file),
         {:ok, value} <- item_value(value_text, line, file, key),
         {:ok, extra, rest} <- item_rest(rest, indent + 2, depth + 1, file),
         :ok <- unique_item(key, extra, line, file) do
      {:ok, Map.put(extra, key, value), rest}
    end
  end

  defp item_value("", _line, _file, _key), do: {:ok, nil}
  defp item_value(text, line, file, key), do: scalar(text, file, line, key)

  defp item_rest([{_, ind, text} | _] = rest, indent, _depth, file) when ind == indent do
    if list_item?(text),
      do: error(file, hd(rest) |> elem(0), nil, nil, "Indent list items by exactly 2 spaces."),
      else: map_rest(rest, indent, file)
  end

  defp item_rest([{line, ind, _} | _], indent, _depth, file) when ind > indent,
    do: error(file, line, nil, nil, "Indent map keys by exactly 2 spaces.")

  defp item_rest(rest, _indent, _depth, _file), do: {:ok, %{}, rest}

  defp map_rest(rest, indent, file) do
    with {:ok, data, rest, _key_lines} <- map_block(rest, indent, @max_depth, file),
         do: {:ok, data, rest}
  end

  defp unique_item(key, extra, line, file) do
    if Map.has_key?(extra, key),
      do: error(file, line, key, nil, "Remove the duplicate key."),
      else: :ok
  end

  defp list_item?(text), do: text == "-" or String.starts_with?(text, "- ")

  defp complete(data, [], _file) when is_map(data), do: :ok

  defp complete(_data, [], file),
    do: error(file, 1, nil, nil, "Write the frontmatter as 'key: value' pairs.")

  defp complete(_data, [{line, _, _} | _], file),
    do: error(file, line, nil, nil, "Align every top-level key at the left margin.")

  defp scalar(text, file, line, key) do
    cond do
      text == "" ->
        {:ok, nil}

      String.starts_with?(text, ["&", "*", "!", "{", "|", ">", "%"]) ->
        outside(text, file, line, key)

      String.starts_with?(text, "[") ->
        inline_list(text, file, line, key)

      String.starts_with?(text, ["'", "\""]) ->
        quoted(text, file, line, key)

      text in ["~", "null"] ->
        {:ok, nil}

      text in ["true", "false"] ->
        {:ok, text == "true"}

      true ->
        plain(text, file, line, key)
    end
  end

  defp outside("&" <> _rest = text, file, line, key),
    do: error(file, line, key, text, "Remove the anchor; anchors are outside the subset.")

  defp outside("*" <> _rest = text, file, line, key),
    do: error(file, line, key, text, "Remove the alias; aliases are outside the subset.")

  defp outside("!" <> _rest = text, file, line, key),
    do: error(file, line, key, text, "Remove the tag; tags are outside the subset.")

  defp outside("{" <> _rest = text, file, line, key),
    do: error(file, line, key, text, "Write a block map instead of a flow map.")

  defp outside("|" <> _rest = text, file, line, key),
    do: block_scalar(text, file, line, key)

  defp outside(">" <> _rest = text, file, line, key),
    do: block_scalar(text, file, line, key)

  defp outside("%" <> _rest = text, file, line, key),
    do: error(file, line, key, text, "Remove the YAML directive.")

  defp block_scalar(text, file, line, key),
    do:
      error(
        file,
        line,
        key,
        text,
        "Keep values on one line; block scalars are outside the subset."
      )

  defp plain(text, file, line, key) do
    cond do
      unquoted_date?(text) -> error(file, line, key, text, "Quote the date: key: \"#{text}\".")
      yaml11_boolean?(text) -> error(file, line, key, text, "Write true or false.")
      integer?(text) -> {:ok, String.to_integer(text)}
      float?(text) -> float_value(text)
      String.contains?(text, ": ") -> error(file, line, key, text, "Quote the value.")
      true -> {:ok, text}
    end
  end

  defp quoted(text, file, line, key) do
    mark = String.first(text)

    if byte_size(text) >= 2 and String.ends_with?(text, mark) do
      {:ok, text |> binary_part(1, byte_size(text) - 2) |> unescape(mark)}
    else
      error(file, line, key, text, "Close the quoted value with the same quote mark.")
    end
  end

  defp unescape(inner, "'"), do: String.replace(inner, "''", "'")

  defp unescape(inner, "\""),
    do: inner |> String.replace("\\\"", "\"") |> String.replace("\\\\", "\\")

  defp inline_list(text, file, line, key) do
    if String.ends_with?(text, "]") do
      inner = binary_part(text, 1, byte_size(text) - 2)

      if String.trim(inner) == "" do
        {:ok, []}
      else
        decode_inline(inner, text, file, line, key)
      end
    else
      error(file, line, key, text, "Close the inline list with ']'.")
    end
  end

  defp decode_inline(inner, text, file, line, key) do
    inner
    |> split_items()
    |> Enum.reduce_while({:ok, []}, fn item, {:ok, acc} ->
      case String.trim(item) do
        "" -> {:halt, error(file, line, key, text, "Remove the empty list item.")}
        item -> {:cont, {:ok, [item | acc]}}
      end
    end)
    |> case do
      {:ok, items} -> decode_items(Enum.reverse(items), file, line, key)
      failure -> failure
    end
  end

  defp decode_items(items, file, line, key) do
    items
    |> Enum.reduce_while({:ok, []}, fn item, {:ok, acc} ->
      case scalar(item, file, line, key) do
        {:ok, value} -> {:cont, {:ok, [value | acc]}}
        failure -> {:halt, failure}
      end
    end)
    |> reverse_ok()
  end

  defp split_items(inner), do: split_items(inner, "", [], nil)

  defp split_items(<<>>, current, acc, _mark), do: Enum.reverse([current | acc])

  defp split_items(<<mark, rest::binary>>, current, acc, nil) when mark in [?", ?'] do
    split_items(rest, <<current::binary, mark>>, acc, mark)
  end

  defp split_items(<<mark, rest::binary>>, current, acc, mark) do
    split_items(rest, <<current::binary, mark>>, acc, nil)
  end

  defp split_items(<<?,, rest::binary>>, current, acc, nil) do
    split_items(rest, "", [current | acc], nil)
  end

  defp split_items(<<char, rest::binary>>, current, acc, mark) do
    split_items(rest, <<current::binary, char>>, acc, mark)
  end

  defp unquoted_date?(<<y1, y2, y3, y4, ?-, m1, m2, ?-, d1, d2>>) do
    Enum.all?([y1, y2, y3, y4, m1, m2, d1, d2], &(&1 in ?0..?9))
  end

  defp unquoted_date?(_text), do: false

  defp yaml11_boolean?(text), do: String.downcase(text) in ~w(yes no on off y n)

  defp integer?(text) do
    case text do
      "-" <> digits -> digits != "" and digits?(digits)
      digits -> digits != "" and digits?(digits)
    end
  end

  defp digits?(text), do: text |> :binary.bin_to_list() |> Enum.all?(&(&1 in ?0..?9))

  defp float?(text) do
    case Float.parse(text) do
      {_value, ""} -> String.contains?(text, ".")
      _ -> false
    end
  end

  defp float_value(text) do
    case Float.parse(text) do
      {value, ""} -> {:ok, value}
      _ -> {:ok, text}
    end
  end

  defp reverse_ok({:ok, list}), do: {:ok, Enum.reverse(list)}
  defp reverse_ok(failure), do: failure

  defp error(file, line, key, value, fix) do
    {:error,
     Error.new(:canon_invalid, @message, %{
       file: file,
       line: line,
       key: key,
       value: value,
       fix: fix
     })}
  end
end
