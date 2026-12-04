defmodule Fablebook.URLState do
  @moduledoc false

  alias Fablebook.{Controls.Cast, Error}

  @max_overrides_bytes 2_048

  @spec encode_overrides(map()) :: {:ok, binary() | nil} | {:error, Error.t()}
  def encode_overrides(overrides) when is_map(overrides) and not is_struct(overrides) do
    encode_overrides(overrides, nil)
  end

  @spec encode_overrides(map(), [map()] | nil) :: {:ok, binary() | nil} | {:error, Error.t()}
  def encode_overrides(overrides, controls)
      when is_map(overrides) and not is_struct(overrides) and
             (is_list(controls) or is_nil(controls)) do
    with {:ok, pairs} <- encode_pairs(overrides, controls),
         payload <- if(pairs == [], do: nil, else: URI.encode_query(pairs)),
         true <- is_nil(payload) or byte_size(payload) <= @max_overrides_bytes do
      {:ok, payload}
    else
      _ -> state_error()
    end
  rescue
    _ -> state_error()
  end

  def encode_overrides(_overrides, _controls), do: state_error()

  @spec decode_overrides(binary() | nil, [map()]) :: {:ok, map()} | {:error, Error.t()}
  def decode_overrides(nil, _controls), do: {:ok, %{}}

  def decode_overrides(payload, controls) when is_binary(payload) and is_list(controls) do
    with true <- byte_size(payload) <= @max_overrides_bytes,
         true <- String.valid?(payload),
         {:ok, params} <- decode_pairs(payload),
         {:ok, overrides} <- cast_params(params, controls) do
      {:ok, overrides}
    else
      _ -> state_error()
    end
  rescue
    _ -> state_error()
  end

  def decode_overrides(_payload, _controls), do: state_error()

  @doc false
  @spec decode_overrides_from_uri(binary(), [map()]) :: {:ok, map()} | {:error, Error.t()}
  def decode_overrides_from_uri(uri, controls) when is_binary(uri) and is_list(controls) do
    with %URI{query: query} <- URI.parse(uri),
         {:ok, raw_value} <- raw_override(query),
         :ok <- bounded_raw_value(raw_value) do
      case raw_value do
        nil ->
          {:ok, %{}}

        raw ->
          with true <- valid_percent_encoding?(raw),
               payload <- URI.decode_www_form(raw),
               true <- String.valid?(payload) and byte_size(payload) <= @max_overrides_bytes do
            decode_overrides(payload, controls)
          else
            _ -> state_error()
          end
      end
    else
      _ -> state_error()
    end
  rescue
    _ -> state_error()
  end

  def decode_overrides_from_uri(_uri, _controls), do: state_error()

  @doc false
  @spec clear_overrides(binary()) :: {:ok, binary()} | {:error, Error.t()}
  def clear_overrides(uri) when is_binary(uri) do
    with %URI{path: path, query: query} <- URI.parse(uri),
         true <- is_binary(path) do
      remaining =
        query
        |> query_pairs()
        |> Enum.reject(&override_pair?/1)

      query = if remaining == [], do: nil, else: Enum.join(remaining, "&")
      {:ok, path <> if(query, do: "?" <> query, else: "")}
    else
      _ -> state_error()
    end
  rescue
    _ -> state_error()
  end

  def clear_overrides(_uri), do: state_error()

  @spec patch(binary(), map()) :: {:ok, binary()} | {:error, Error.t()}
  def patch(uri, overrides), do: patch(uri, overrides, nil)

  @spec patch(binary(), map(), [map()] | nil) :: {:ok, binary()} | {:error, Error.t()}
  def patch(uri, overrides, controls)
      when is_binary(uri) and is_map(overrides) and (is_list(controls) or is_nil(controls)) do
    with {:ok, encoded_overrides} <- encode_overrides(overrides, controls),
         true <-
           is_nil(encoded_overrides) or
             byte_size(URI.encode_www_form(encoded_overrides)) <= @max_overrides_bytes,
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

  def patch(_uri, _overrides, _controls), do: state_error()

  @spec append_query(binary(), map()) :: binary()
  def append_query(path, params) when is_binary(path) and is_map(params) do
    case Map.get(params, "o") do
      value when is_binary(value) -> path <> "?" <> URI.encode_query(%{"o" => value})
      _ -> path
    end
  end

  def append_query(path, _params), do: path

  @doc false
  def without_overrides?(query, expected) do
    expected_params = if expected, do: URI.decode_query(expected), else: %{}

    params =
      query
      |> query_pairs()
      |> Enum.reject(&override_pair?/1)
      |> case do
        [] -> %{}
        pairs -> pairs |> Enum.join("&") |> URI.decode_query()
      end

    params === expected_params
  rescue
    _ -> false
  end

  defp encode_pairs(overrides, controls) do
    legacy_string_encoding? = is_nil(controls)
    controls = controls || []

    overrides
    |> Enum.sort_by(fn {name, _value} -> if is_atom(name), do: Atom.to_string(name), else: "" end)
    |> Enum.reduce_while({:ok, []}, fn
      {name, value}, {:ok, acc} when is_atom(name) and not is_nil(name) ->
        encoded =
          if legacy_string_encoding? do
            if is_binary(value) and String.valid?(value), do: {:ok, value}, else: :error
          else
            case Cast.encode_value(controls, name, value) do
              {:ok, encoded_value} -> {:ok, encoded_value}
              _ -> :error
            end
          end

        case encoded do
          {:ok, encoded_value} -> {:cont, {:ok, [{Atom.to_string(name), encoded_value} | acc]}}
          _ -> {:halt, state_error()}
        end

      _invalid, _acc ->
        {:halt, state_error()}
    end)
    |> case do
      {:ok, pairs} -> {:ok, Enum.reverse(pairs)}
      error -> error
    end
  end

  defp decode_pairs(""), do: {:ok, %{}}

  defp decode_pairs(payload) do
    payload
    |> String.split("&", trim: false)
    |> Enum.reduce_while({:ok, %{}}, fn pair, {:ok, acc} ->
      with [key, _value] <- String.split(pair, "=", parts: 2),
           true <- key != "" and valid_percent_encoding?(pair),
           decoded when is_map(decoded) <- URI.decode_query(pair),
           [{decoded_key, decoded_value}] <- Map.to_list(decoded),
           true <- String.valid?(decoded_key) and String.valid?(decoded_value),
           false <- Map.has_key?(acc, decoded_key) do
        {:cont, {:ok, Map.put(acc, decoded_key, decoded_value)}}
      else
        _ -> {:halt, state_error()}
      end
    end)
  rescue
    _ -> state_error()
  end

  defp valid_percent_encoding?(value) do
    not Regex.match?(~r/%(?![0-9A-Fa-f]{2})/, value)
  end

  defp raw_override(nil), do: {:ok, nil}

  defp raw_override(query) do
    query
    |> query_pairs()
    |> Enum.reduce_while({:ok, nil}, fn pair, {:ok, found} ->
      case String.split(pair, "=", parts: 2) do
        [raw_key, raw_value] ->
          with true <- valid_percent_encoding?(raw_key),
               key <- URI.decode_www_form(raw_key),
               true <- String.valid?(key) do
            if key == "o" do
              if is_nil(found), do: {:cont, {:ok, raw_value}}, else: {:halt, state_error()}
            else
              {:cont, {:ok, found}}
            end
          else
            _ -> {:halt, state_error()}
          end

        ["o"] ->
          if is_nil(found), do: {:cont, {:ok, ""}}, else: {:halt, state_error()}

        _ ->
          {:halt, state_error()}
      end
    end)
  end

  defp bounded_raw_value(nil), do: :ok
  defp bounded_raw_value(value) when byte_size(value) <= @max_overrides_bytes, do: :ok
  defp bounded_raw_value(_value), do: state_error()

  defp query_pairs(nil), do: []
  defp query_pairs(""), do: []
  defp query_pairs(query), do: String.split(query, "&", trim: false)

  defp override_pair?(pair) do
    raw_key = pair |> String.split("=", parts: 2) |> List.first()

    with true <- valid_percent_encoding?(raw_key),
         key <- URI.decode_www_form(raw_key) do
      key == "o"
    else
      _ -> false
    end
  rescue
    _ -> false
  end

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
    do:
      {:error,
       Error.new(
         :state_too_large,
         "Overrides could not be loaded. The base Scenario is shown. Restore the Scenario to clear the invalid overrides."
       )}
end
