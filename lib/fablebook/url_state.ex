defmodule Fablebook.URLState do
  @moduledoc false

  alias Fablebook.{Controls.Cast, Error}

  @max_overrides_bytes 2_048

  @spec encode_overrides(map()) :: {:ok, binary() | nil} | {:error, Error.t()}
  def encode_overrides(overrides) when is_map(overrides) and not is_struct(overrides) do
    if map_size(overrides) == 0 do
      {:ok, nil}
    else
      with true <-
             Enum.all?(overrides, fn {name, value} ->
               is_atom(name) and not is_nil(name) and is_binary(value) and String.valid?(value)
             end),
           pairs <- Enum.sort_by(overrides, fn {name, _value} -> Atom.to_string(name) end),
           payload <-
             URI.encode_query(
               Enum.map(pairs, fn {name, value} -> {Atom.to_string(name), value} end)
             ),
           true <- byte_size(payload) <= @max_overrides_bytes do
        {:ok, payload}
      else
        false -> state_error()
      end
    end
  rescue
    _ -> state_error()
  end

  def encode_overrides(_overrides), do: state_error()

  @spec decode_overrides(binary() | nil, [map()]) :: {:ok, map()} | {:error, Error.t()}
  def decode_overrides(nil, _controls), do: {:ok, %{}}

  def decode_overrides(payload, controls) when is_binary(payload) and is_list(controls) do
    with true <- byte_size(payload) <= @max_overrides_bytes,
         true <- String.valid?(payload),
         params when is_map(params) <- URI.decode_query(payload),
         {:ok, overrides} <- cast_params(params, controls) do
      {:ok, overrides}
    else
      _ -> state_error()
    end
  rescue
    _ -> state_error()
  end

  def decode_overrides(_payload, _controls), do: state_error()

  @spec patch(binary(), map()) :: {:ok, binary()} | {:error, Error.t()}
  def patch(uri, overrides) when is_binary(uri) and is_map(overrides) do
    with {:ok, encoded_overrides} <- encode_overrides(overrides),
         %URI{path: path} = parsed <- URI.parse(uri),
         true <- is_binary(path) do
      params = URI.decode_query(parsed.query || "")

      params =
        case encoded_overrides do
          nil -> Map.delete(params, "o")
          value -> Map.put(params, "o", value)
        end

      query = if map_size(params) == 0, do: nil, else: URI.encode_query(params)
      {:ok, path <> if(query, do: "?" <> query, else: "")}
    else
      _ -> state_error()
    end
  rescue
    _ -> state_error()
  end

  def patch(_uri, _overrides), do: state_error()

  @spec append_query(binary(), map()) :: binary()
  def append_query(path, params) when is_binary(path) and is_map(params) do
    case Map.get(params, "o") do
      value when is_binary(value) -> path <> "?" <> URI.encode_query(%{"o" => value})
      _ -> path
    end
  end

  def append_query(path, _params), do: path

  defp cast_params(params, controls) do
    controls_by_name = Map.new(controls, &{&1.name_string, &1})

    Enum.reduce_while(params, {:ok, %{}}, fn {name, value}, {:ok, acc} ->
      control = Map.get(controls_by_name, name)

      case Cast.cast(controls, name, value) do
        {:ok, %{name: control_name, value: cast_value}} when not is_nil(control) ->
          {:cont, {:ok, Map.put(acc, control_name, cast_value)}}

        _ ->
          {:halt, state_error()}
      end
    end)
  end

  defp state_error,
    do: {:error, Error.new(:state_too_large, "Scenario overrides could not be loaded.")}
end
