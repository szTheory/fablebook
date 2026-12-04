defmodule Fablebook.Controls.Cast do
  @moduledoc false

  alias Fablebook.Error

  @max_string_bytes 512

  @spec declarations(map() | keyword() | nil, map()) :: [map()]
  def declarations(definitions, attrs) when is_map(attrs) and not is_struct(attrs) do
    definitions
    |> definition_pairs()
    |> Enum.flat_map(fn
      {name, %{type: type} = definition}
      when is_atom(name) and type in [:string, :text] ->
        case Map.fetch(attrs, name) do
          {:ok, value} when is_binary(value) ->
            [
              %{
                name: name,
                name_string: Atom.to_string(name),
                label: label(name, definition),
                type: :string,
                value: value
              }
            ]

          _ ->
            []
        end

      _ ->
        []
    end)
    |> Enum.sort_by(&Atom.to_string(&1.name))
  end

  def declarations(_definitions, _attrs), do: []

  @spec cast([map()], binary(), term()) ::
          {:ok, %{name: atom(), value: binary()}} | {:error, Error.t()}
  def cast(controls, name, value) when is_list(controls) and is_binary(name) do
    case Enum.find(controls, &(&1.name_string === name)) do
      %{name: atom, type: :string}
      when is_atom(atom) and is_binary(value) and byte_size(value) <= @max_string_bytes ->
        if String.valid?(value), do: {:ok, %{name: atom, value: value}}, else: cast_error()

      _ ->
        cast_error()
    end
  end

  def cast(_controls, _name, _value), do: cast_error()

  defp definition_pairs(definitions) when is_map(definitions) and not is_struct(definitions),
    do: Map.to_list(definitions)

  defp definition_pairs(definitions) when is_list(definitions) do
    if Keyword.keyword?(definitions), do: definitions, else: []
  end

  defp definition_pairs(_definitions), do: []

  defp label(name, definition) do
    case Map.get(definition, :label) do
      value when is_binary(value) and byte_size(value) in 1..120 -> value
      _ -> name |> Atom.to_string() |> String.replace("_", " ") |> String.capitalize()
    end
  end

  defp cast_error,
    do: {:error, Error.new(:cast_failed, "Enter a valid value for this attr.")}
end
