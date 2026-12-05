defmodule Fablebook.URLState do
  @moduledoc false

  alias Fablebook.{Controls.Cast, Error}

  @max_overrides_bytes 2_048
  @view_keys ~w(vw frame scheme theme direction dir locale motion zoom twin check)
  @state_keys ["o" | @view_keys]
  @route_keys ~w(scenario view)
  @frame_values ~w(none phone tablet laptop desktop)
  @scheme_values ~w(light dark system)
  @direction_values ~w(ltr rtl)
  @motion_values ~w(full reduce off)
  @fixed_widths ~w(320 375 768 1280 1440 fill)

  @spec encode_overrides(map()) :: {:ok, binary() | nil} | {:error, Error.t()}
  def encode_overrides(overrides) when is_map(overrides) and not is_struct(overrides),
    do: encode_overrides(overrides, nil)

  @spec encode_overrides(map(), [map()] | nil) :: {:ok, binary() | nil} | {:error, Error.t()}
  def encode_overrides(overrides, controls)
      when is_map(overrides) and not is_struct(overrides) and
             (is_list(controls) or is_nil(controls)) do
    with {:ok, pairs} <- encode_pairs(overrides, controls),
         payload <- if(pairs == [], do: nil, else: URI.encode_query(pairs)),
         true <- is_nil(payload) or byte_size(payload) <= @max_overrides_bytes do
      {:ok, payload}
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
  end

  def encode_overrides(_overrides, _controls), do: override_error()

  @spec decode_overrides(binary() | nil, [map()]) :: {:ok, map()} | {:error, Error.t()}
  def decode_overrides(nil, _controls), do: {:ok, %{}}

  def decode_overrides(payload, controls) when is_binary(payload) and is_list(controls) do
    with true <- byte_size(payload) <= @max_overrides_bytes,
         true <- String.valid?(payload),
         {:ok, params} <- decode_query(payload, []),
         {:ok, overrides} <- cast_params(params, controls) do
      {:ok, overrides}
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
  end

  def decode_overrides(_payload, _controls), do: override_error()

  @doc false
  @spec decode_view_state(binary(), map()) ::
          {:ok, %{route: map(), view: map()}} | {:error, Error.t()}
  def decode_view_state(uri, choices \\ %{})

  def decode_view_state(uri, choices) when is_binary(uri) and is_map(choices) do
    with %URI{query: query} <- URI.parse(uri),
         {:ok, params} <- decode_query(query, ["o"]),
         true <- Enum.all?(Map.keys(params), &(&1 in @route_keys or &1 in @view_keys)),
         route <- Map.take(params, @route_keys),
         view <- Map.drop(params, @route_keys),
         {:ok, view} <- validate_view_state(view, choices) do
      {:ok, %{route: route, view: view}}
    else
      _ -> view_error()
    end
  rescue
    _ -> view_error()
  end

  def decode_view_state(_uri, _choices), do: view_error()

  @doc false
  @spec decode_state(binary(), [map()], map()) ::
          {:ok, %{route: map(), view: map(), overrides: map()}} | {:error, Error.t()}
  def decode_state(uri, controls, choices \\ %{})

  def decode_state(uri, controls, choices)
      when is_binary(uri) and is_list(controls) and is_map(choices) do
    with {:ok, %{route: route, view: view}} <- decode_view_state(uri, choices),
         {:ok, overrides} <- decode_overrides_from_uri(uri, controls) do
      {:ok, %{route: route, view: view, overrides: overrides}}
    else
      {:error, %Error{} = error} -> {:error, error}
    end
  end

  def decode_state(_uri, _controls, _choices), do: view_error()

  @doc false
  @spec encode_view_state(map(), map()) :: {:ok, binary() | nil} | {:error, Error.t()}
  def encode_view_state(view, choices \\ %{})

  def encode_view_state(view, choices) when is_map(view) and is_map(choices) do
    case validate_view_state(view, choices) do
      {:ok, validated_view} ->
        pairs = Enum.sort_by(validated_view, fn {key, _value} -> key end)
        {:ok, if(pairs == [], do: nil, else: URI.encode_query(pairs))}

      _ ->
        view_error()
    end
  rescue
    _ -> view_error()
  end

  def encode_view_state(_view, _choices), do: view_error()

  @doc false
  @spec decode_overrides_from_uri(binary(), [map()]) :: {:ok, map()} | {:error, Error.t()}
  def decode_overrides_from_uri(uri, controls) when is_binary(uri) and is_list(controls) do
    with %URI{query: query} <- URI.parse(uri),
         {:ok, raw_value} <- raw_override(query),
         :ok <- bounded_raw_value(raw_value) do
      decode_raw_override(raw_value, controls)
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
  end

  def decode_overrides_from_uri(_uri, _controls), do: override_error()

  defp decode_raw_override(nil, _controls), do: {:ok, %{}}

  defp decode_raw_override(raw, controls) do
    with true <- valid_percent_encoding?(raw),
         payload <- URI.decode_www_form(raw),
         true <- String.valid?(payload) and byte_size(payload) <= @max_overrides_bytes do
      decode_overrides(payload, controls)
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
  end

  @doc false
  @spec clear_overrides(binary()) :: {:ok, binary()} | {:error, Error.t()}
  def clear_overrides(uri), do: clear_keys(uri, ["o"])

  @doc false
  @spec clear_state(binary()) :: {:ok, binary()} | {:error, Error.t()}
  def clear_state(uri), do: clear_keys(uri, @state_keys)

  @doc false
  @spec clear_url_state(binary()) :: {:ok, binary()} | {:error, Error.t()}
  def clear_url_state(uri), do: clear_state(uri)

  @spec patch(binary(), map()) :: {:ok, binary()} | {:error, Error.t()}
  def patch(uri, overrides), do: patch(uri, overrides, nil)

  @spec patch(binary(), map(), [map()] | nil) :: {:ok, binary()} | {:error, Error.t()}
  def patch(uri, overrides, controls)
      when is_binary(uri) and is_map(overrides) and (is_list(controls) or is_nil(controls)) do
    case decode_view_state(uri) do
      {:ok, %{view: view}} -> patch_state(uri, view, overrides, controls)
      _ -> override_error()
    end
  end

  def patch(_uri, _overrides, _controls), do: override_error()

  @doc false
  @spec patch_state(binary(), map(), map(), [map()] | nil, map()) ::
          {:ok, binary()} | {:error, Error.t()}
  def patch_state(uri, view, overrides, controls, choices \\ %{})

  def patch_state(uri, view, overrides, controls, choices)
      when is_binary(uri) and is_map(view) and is_map(overrides) and
             (is_list(controls) or is_nil(controls)) and is_map(choices) do
    with %URI{path: path, query: query} <- URI.parse(uri),
         true <- is_binary(path),
         {:ok, raw_override} <- raw_override(query),
         :ok <- validate_raw_override(raw_override),
         {:ok, params} <- decode_query(query, ["o"]),
         true <- Enum.all?(Map.keys(params), &(&1 in @route_keys or &1 in @state_keys)),
         route <- Map.drop(params, @state_keys),
         {:ok, view} <- validate_view_state(view, choices),
         {:ok, encoded_overrides} <- encode_overrides(overrides, controls),
         true <-
           is_nil(encoded_overrides) or
             byte_size(URI.encode_www_form(encoded_overrides)) <= @max_overrides_bytes do
      params =
        route
        |> Map.merge(view)
        |> maybe_put_override(encoded_overrides)

      {:ok, path <> encode_query_suffix(params)}
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
  end

  def patch_state(_uri, _view, _overrides, _controls, _choices), do: override_error()

  @doc false
  def without_state?(query, expected) do
    expected_params = decode_expected_query(expected)
    expected_query = canonical_query(expected_params)

    route_pairs = query |> query_pairs() |> Enum.reject(&state_pair?/1)

    params =
      if route_pairs == [], do: {:ok, %{}}, else: decode_query(Enum.join(route_pairs, "&"), [])

    expected_params != :invalid and match?({:ok, ^expected_params}, params) and
      Enum.join(route_pairs, "&") == expected_query
  rescue
    _ -> false
  end

  @doc false
  def without_overrides?(query, expected), do: without_state?(query, expected)

  defp encode_pairs(overrides, controls) do
    legacy_string_encoding? = is_nil(controls)
    controls = controls || []

    overrides
    |> Enum.sort_by(fn {name, _value} -> if is_atom(name), do: Atom.to_string(name), else: "" end)
    |> Enum.reduce_while({:ok, []}, fn pair, result ->
      encode_override_pair(pair, result, controls, legacy_string_encoding?)
    end)
    |> finish_encoded_pairs()
  end

  defp encode_override_pair({name, value}, {:ok, acc}, controls, legacy?)
       when is_atom(name) and not is_nil(name) do
    case encode_override_value(name, value, controls, legacy?) do
      {:ok, encoded_value} -> {:cont, {:ok, [{Atom.to_string(name), encoded_value} | acc]}}
      :error -> {:halt, override_error()}
    end
  end

  defp encode_override_pair(_invalid, _result, _controls, _legacy?),
    do: {:halt, override_error()}

  defp encode_override_value(_name, value, _controls, true) when is_binary(value) do
    if String.valid?(value), do: {:ok, value}, else: :error
  end

  defp encode_override_value(_name, _value, _controls, true), do: :error

  defp encode_override_value(name, value, controls, false) do
    case Cast.encode_value(controls, name, value) do
      {:ok, encoded_value} -> {:ok, encoded_value}
      _ -> :error
    end
  end

  defp finish_encoded_pairs({:ok, pairs}), do: {:ok, Enum.reverse(pairs)}
  defp finish_encoded_pairs(error), do: error

  defp decode_query(nil, _excluded), do: {:ok, %{}}
  defp decode_query("", _excluded), do: {:ok, %{}}

  defp decode_query(query, excluded) when is_binary(query) do
    Enum.reduce_while(query_pairs(query), {:ok, %{}}, fn pair, result ->
      decode_query_pair(pair, excluded, result)
    end)
  rescue
    _ -> override_error()
  end

  defp decode_query_pair(pair, excluded, {:ok, acc}) do
    case String.split(pair, "=", parts: 2) do
      [raw_key, raw_value] -> decode_query_pair(raw_key, raw_value, excluded, acc)
      [raw_key] -> decode_query_pair(raw_key, nil, excluded, acc)
    end
  end

  defp decode_query_pair(raw_key, raw_value, excluded, acc) do
    case decode_query_key(raw_key) do
      {:ok, key} ->
        decode_query_value_pair(key, raw_value, excluded, acc)

      :error ->
        {:halt, override_error()}
    end
  end

  defp decode_query_value_pair(key, raw_value, excluded, acc) do
    if key in excluded do
      {:cont, {:ok, acc}}
    else
      insert_query_value(key, raw_value, acc)
    end
  end

  defp insert_query_value(key, raw_value, acc) do
    case decode_query_value(raw_value) do
      {:ok, value} when not is_map_key(acc, key) ->
        {:cont, {:ok, Map.put(acc, key, value)}}

      _ ->
        {:halt, override_error()}
    end
  end

  defp decode_query_key(raw_key) do
    with true <- valid_percent_encoding?(raw_key),
         key <- URI.decode_www_form(raw_key),
         true <- String.valid?(key) do
      {:ok, key}
    else
      _ -> :error
    end
  rescue
    _ -> :error
  end

  defp decode_query_value(nil), do: {:ok, ""}

  defp decode_query_value(raw_value) do
    with true <- valid_percent_encoding?(raw_value),
         value <- URI.decode_www_form(raw_value),
         true <- String.valid?(value) do
      {:ok, value}
    else
      _ -> :error
    end
  rescue
    _ -> :error
  end

  defp raw_override(nil), do: {:ok, nil}

  defp raw_override(query) do
    Enum.reduce_while(query_pairs(query), {:ok, nil}, fn pair, {:ok, found} ->
      raw_override_pair(pair, found)
    end)
  rescue
    _ -> override_error()
  end

  defp raw_override_pair(pair, found) do
    case String.split(pair, "=", parts: 2) do
      [raw_key, raw_value] -> take_raw_override(raw_key, raw_value, found)
      [raw_key] -> take_raw_override(raw_key, "", found)
    end
  end

  defp take_raw_override(raw_key, raw_value, found) do
    case decode_query_key(raw_key) do
      {:ok, "o"} when is_nil(found) -> {:cont, {:ok, raw_value}}
      {:ok, "o"} -> {:halt, override_error()}
      {:ok, _key} -> {:cont, {:ok, found}}
      :error -> {:halt, override_error()}
    end
  end

  defp bounded_raw_value(nil), do: :ok
  defp bounded_raw_value(value) when byte_size(value) <= @max_overrides_bytes, do: :ok
  defp bounded_raw_value(_value), do: override_error()

  defp validate_raw_override(nil), do: :ok

  defp validate_raw_override(raw) do
    with :ok <- bounded_raw_value(raw),
         true <- valid_percent_encoding?(raw),
         payload <- URI.decode_www_form(raw),
         true <- String.valid?(payload) and byte_size(payload) <= @max_overrides_bytes do
      :ok
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
  end

  defp clear_keys(uri, keys) when is_binary(uri) do
    with %URI{path: path, query: query} <- URI.parse(uri),
         true <- is_binary(path) do
      remaining = query |> query_pairs() |> Enum.reject(&state_pair?(&1, keys))
      {:ok, path <> encode_raw_query_suffix(remaining)}
    else
      _ -> override_error()
    end
  rescue
    _ -> override_error()
  end

  defp clear_keys(_uri, _keys), do: override_error()

  defp validate_view_state(view, choices) do
    Enum.reduce_while(view, {:ok, %{}}, fn
      {key, value}, {:ok, acc} when is_binary(key) and is_binary(value) ->
        if key in @view_keys and valid_view_value?(key, value, choices) do
          {:cont, {:ok, Map.put(acc, key, value)}}
        else
          {:halt, view_error()}
        end

      _invalid, _acc ->
        {:halt, view_error()}
    end)
  end

  defp valid_view_value?("vw", value, _choices) when value in @fixed_widths, do: true
  defp valid_view_value?("vw", value, _choices), do: canonical_positive_integer?(value)
  defp valid_view_value?("frame", value, _choices), do: value in @frame_values
  defp valid_view_value?("scheme", value, _choices), do: value in @scheme_values
  defp valid_view_value?("dir", value, _choices), do: value in @direction_values
  defp valid_view_value?("motion", value, _choices), do: value in @motion_values
  defp valid_view_value?("zoom", value, _choices), do: canonical_integer_in?(value, 50..200)
  defp valid_view_value?("locale", value, _choices), do: locale?(value)

  defp valid_view_value?(key, value, choices) when key in ["theme", "direction", "twin"] do
    slug?(value) and allowed_choice?(choices, key, value)
  end

  defp valid_view_value?("check", value, choices) do
    Regex.match?(~r/\A[A-Za-z0-9][A-Za-z0-9._:-]{0,127}\z/, value) and
      allowed_choice?(choices, "check", value)
  end

  defp valid_view_value?(_key, _value, _choices), do: false

  defp allowed_choice?(choices, key, value) do
    case Map.fetch(choices, key) do
      :error -> true
      {:ok, values} when is_list(values) -> value in values
      _ -> false
    end
  end

  defp slug?(value), do: Regex.match?(~r/\A[a-z][a-z0-9_-]{0,63}\z/, value)

  defp locale?(value) do
    Regex.match?(
      ~r/\A[a-z]{2,3}(?:-[A-Z][a-z]{3})?(?:-(?:[A-Z]{2}|[0-9]{3}))?\z/,
      value
    )
  end

  defp canonical_integer_in?(value, range) do
    with {integer, ""} <- Integer.parse(value),
         true <- Integer.to_string(integer) === value,
         true <- integer in range do
      true
    else
      _ -> false
    end
  rescue
    _ -> false
  end

  defp canonical_positive_integer?(value) do
    with {integer, ""} <- Integer.parse(value),
         true <- integer > 0,
         true <- Integer.to_string(integer) === value do
      true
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

      case Cast.decode_value(controls, name, value) do
        {:ok, %{name: control_name, value: cast_value}} when not is_nil(control) ->
          {:cont, {:ok, Map.put(acc, control_name, cast_value)}}

        _ ->
          {:halt, override_error()}
      end
    end)
  end

  defp maybe_put_override(params, nil), do: Map.delete(params, "o")
  defp maybe_put_override(params, value), do: Map.put(params, "o", value)

  defp encode_query_suffix(params) when map_size(params) == 0, do: ""

  defp encode_query_suffix(params) do
    pairs = Enum.sort_by(params, fn {key, _value} -> key end)
    "?" <> URI.encode_query(pairs)
  end

  defp encode_raw_query_suffix([]), do: ""
  defp encode_raw_query_suffix(pairs), do: "?" <> Enum.join(pairs, "&")

  defp decode_expected_query(nil), do: %{}
  defp decode_expected_query(""), do: %{}

  defp decode_expected_query(expected) when is_binary(expected) do
    case decode_query(expected, []) do
      {:ok, params} -> params
      _ -> :invalid
    end
  end

  defp decode_expected_query(_expected), do: :invalid

  defp canonical_query(:invalid), do: nil

  defp canonical_query(params) do
    params
    |> Enum.sort_by(fn {key, _value} -> key end)
    |> URI.encode_query()
  end

  defp state_pair?(pair), do: state_pair?(pair, @state_keys)

  defp state_pair?(pair, keys) do
    raw_key = pair |> String.split("=", parts: 2) |> hd()

    with true <- valid_percent_encoding?(raw_key),
         key <- URI.decode_www_form(raw_key) do
      key in keys
    else
      _ -> false
    end
  rescue
    _ -> false
  end

  defp valid_percent_encoding?(value),
    do: not Regex.match?(~r/%(?![0-9A-Fa-f]{2})/, value)

  defp query_pairs(nil), do: []
  defp query_pairs(""), do: []
  defp query_pairs(query), do: String.split(query, "&", trim: false)

  defp override_error do
    {:error,
     Error.new(
       :state_too_large,
       "Overrides could not be loaded. The base Scenario is shown. Restore the Scenario to clear the invalid overrides.",
       %{kind: :override}
     )}
  end

  defp view_error do
    {:error,
     Error.new(
       :state_too_large,
       "URL state could not be loaded. The base Scenario is shown. Restore the Scenario to clear invalid state.",
       %{kind: :view}
     )}
  end
end
