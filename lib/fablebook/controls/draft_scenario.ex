defmodule Fablebook.Controls.DraftScenario do
  @moduledoc false

  alias Fablebook.{Controls.Cast, Error}

  @todo_desc "TODO: describe this case"

  @spec generate(binary(), [map()], map()) :: {:ok, binary()} | {:error, Error.t()}
  def generate(title, controls, overrides)
      when is_binary(title) and is_list(controls) and is_map(overrides) and
             not is_struct(overrides) do
    with true <- String.valid?(title),
         {:ok, attrs} <- accepted_attributes(controls, overrides) do
      {:ok, source(title, attrs)}
    else
      _ -> draft_error()
    end
  rescue
    _ -> draft_error()
  end

  def generate(_title, _controls, _overrides), do: draft_error()

  defp accepted_attributes(controls, overrides) do
    overrides
    |> Enum.reduce_while({:ok, []}, fn
      {name, value}, {:ok, attrs} when is_atom(name) and not is_nil(name) ->
        with {:ok, _encoded} <- Cast.encode_value(controls, name, value),
             {:ok, value_source} <- literal(value) do
          {:cont, {:ok, [{name, value_source} | attrs]}}
        else
          _ -> {:halt, draft_error()}
        end

      _invalid, _acc ->
        {:halt, draft_error()}
    end)
    |> case do
      {:ok, attrs} -> {:ok, Enum.sort_by(attrs, fn {name, _value} -> Atom.to_string(name) end)}
      error -> error
    end
  end

  defp source(title, attrs) do
    title = string_literal("Copy of " <> title)

    [
      "@scenario title: ",
      title,
      ",\n          desc: ",
      string_literal(@todo_desc),
      "\ndef draft_scenario do\n  ",
      attrs_literal(attrs),
      "\nend\n"
    ]
    |> IO.iodata_to_binary()
  end

  defp attrs_literal([]), do: "%{attrs: %{}}"

  defp attrs_literal(attrs) do
    lines =
      Enum.map(attrs, fn {name, value_source} ->
        "      " <> atom_literal(name) <> " => " <> value_source
      end)

    [
      "%{\n    attrs: %{\n",
      Enum.intersperse(lines, ",\n"),
      "\n    }\n  }"
    ]
    |> IO.iodata_to_binary()
  end

  defp literal(nil), do: {:ok, "nil"}
  defp literal(true), do: {:ok, "true"}
  defp literal(false), do: {:ok, "false"}
  defp literal(value) when is_integer(value), do: {:ok, Integer.to_string(value)}

  defp literal(value) when is_float(value) do
    if finite_float?(value), do: {:ok, Float.to_string(value)}, else: :error
  end

  defp literal(value) when is_binary(value) do
    if String.valid?(value), do: {:ok, string_literal(value)}, else: :error
  end

  defp literal(value) when is_atom(value), do: {:ok, atom_literal(value)}

  defp literal(value) when is_list(value) do
    with {:ok, values} <- map_literals(value) do
      {:ok, "[" <> Enum.join(values, ", ") <> "]"}
    end
  end

  defp literal(value) when is_tuple(value) do
    with {:ok, values} <- value |> Tuple.to_list() |> map_literals() do
      {:ok, "{" <> Enum.join(values, ", ") <> "}"}
    end
  end

  defp literal(value) when is_map(value) and not is_struct(value) do
    value
    |> Enum.reduce_while({:ok, []}, fn {key, item}, {:ok, entries} ->
      with {:ok, key_source} <- literal_map_key(key),
           {:ok, item_source} <- literal(item) do
        {:cont, {:ok, [{key_source, item_source} | entries]}}
      else
        _ -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, entries} ->
        entries = Enum.sort_by(entries, &elem(&1, 0))

        map_source =
          entries
          |> Enum.map_join(", ", fn {key, item} -> key <> " => " <> item end)

        {:ok, "%{" <> map_source <> "}"}

      :error ->
        :error
    end
  end

  defp literal(_value), do: :error

  defp literal_map_key(key) when is_atom(key) or is_binary(key), do: literal(key)
  defp literal_map_key(_key), do: :error

  defp map_literals(values) do
    Enum.reduce_while(values, {:ok, []}, fn value, {:ok, acc} ->
      case literal(value) do
        {:ok, source} -> {:cont, {:ok, [source | acc]}}
        :error -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, values} -> {:ok, Enum.reverse(values)}
      :error -> :error
    end
  end

  defp atom_literal(atom), do: ":" <> string_literal(Atom.to_string(atom))

  defp string_literal(value) do
    escaped =
      value
      |> String.to_charlist()
      |> escape_characters()
      |> IO.iodata_to_binary()

    "\"" <> escaped <> "\""
  end

  defp escape_characters([?#, ?{ | rest]),
    do: [<<92, 35, 123>> | escape_characters(rest)]

  defp escape_characters([character | rest]),
    do: [escape_character(character) | escape_characters(rest)]

  defp escape_characters([]), do: []

  defp escape_character(?\\), do: <<92, 92>>
  defp escape_character(?\"), do: <<92, 34>>
  defp escape_character(0), do: <<92, 48>>
  defp escape_character(7), do: <<92, 97>>
  defp escape_character(8), do: <<92, 98>>
  defp escape_character(9), do: <<92, 116>>
  defp escape_character(10), do: <<92, 110>>
  defp escape_character(11), do: <<92, 118>>
  defp escape_character(12), do: <<92, 102>>
  defp escape_character(13), do: <<92, 114>>
  defp escape_character(27), do: <<92, 101>>

  defp escape_character(character) when character < 32 or character == 127 do
    <<92, "u{", Integer.to_string(character, 16)::binary, "}">>
  end

  defp escape_character(character), do: <<character::utf8>>

  defp finite_float?(value) do
    case Float.parse(Float.to_string(value)) do
      {parsed, ""} -> parsed === value
      _ -> false
    end
  rescue
    _ -> false
  end

  defp draft_error do
    {:error,
     Error.new(
       :invalid_attrs,
       "Scenario values could not be copied safely.",
       %{kind: :draft_scenario}
     )}
  end
end
