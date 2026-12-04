defmodule Fablebook.Controls.Cast do
  @moduledoc false

  alias Fablebook.Error

  @max_string_bytes 512
  @max_numeric_bytes 64
  @max_options 32
  @max_label_bytes 120
  @reserved_attrs [:__changed__, :__given__, :__slot__, :inner_block]

  @type control :: %{
          required(:name) => atom(),
          required(:name_string) => String.t(),
          required(:label) => String.t(),
          required(:type) => :string | :integer | :float | :boolean | :select | :preset,
          required(:value) => term()
        }

  @spec declarations(map() | keyword() | nil, map()) :: [control()]
  def declarations(definitions, attrs) when is_map(attrs) and not is_struct(attrs) do
    definitions
    |> definition_pairs()
    |> Enum.flat_map(fn {name, definition} ->
      case normalize_control(name, definition, attrs) do
        {:ok, control} -> [control]
        :error -> []
      end
    end)
    |> Enum.sort_by(& &1.name_string)
  end

  def declarations(_definitions, _attrs), do: []

  @spec cast([control()], binary(), term()) ::
          {:ok, %{name: atom(), value: term()}} | {:error, Error.t()}
  def cast(controls, name, value) when is_list(controls) and is_binary(name) do
    case Enum.find(controls, &(&1.name_string === name)) do
      %{name: atom, type: type} = control when is_atom(atom) ->
        case cast_value(type, control, value) do
          {:ok, cast_value} -> {:ok, %{name: atom, value: cast_value}}
          :error -> cast_error()
        end

      _ ->
        cast_error()
    end
  end

  def cast(_controls, _name, _value), do: cast_error()

  @doc false
  @spec decode_value([control()], binary(), binary()) ::
          {:ok, %{name: atom(), value: term()}} | {:error, Error.t()}
  def decode_value(controls, name, value) when is_binary(name) and is_binary(value) do
    with {:ok, %{name: control_name, value: decoded}} <- cast(controls, name, value),
         {:ok, ^value} <- encode_value(controls, control_name, decoded) do
      {:ok, %{name: control_name, value: decoded}}
    else
      _ -> cast_error()
    end
  end

  def decode_value(_controls, _name, _value), do: cast_error()

  @doc false
  @spec encode_value([control()], atom(), term()) :: {:ok, binary()} | {:error, Error.t()}
  def encode_value(controls, name, value) when is_list(controls) and is_atom(name) do
    case Enum.find(controls, &(&1.name === name)) do
      %{type: type} = control ->
        case url_value(type, control, value) do
          {:ok, encoded} -> {:ok, encoded}
          :error -> cast_error()
        end

      _ ->
        cast_error()
    end
  end

  def encode_value(_controls, _name, _value), do: cast_error()

  @doc false
  @spec form_value([control()], atom(), term()) :: binary()
  def form_value(controls, name, value) when is_list(controls) and is_atom(name) do
    case Enum.find(controls, &(&1.name === name)) do
      control when is_map(control) -> input_value(control, value)
      _ -> ""
    end
  end

  def form_value(_controls, _name, _value), do: ""

  defp normalize_control(name, definition, attrs)
       when is_atom(name) and name not in @reserved_attrs do
    with {:ok, config} <- normalize_definition(definition),
         {:ok, value} <- Map.fetch(attrs, name),
         true <- valid_base?(config, value) do
      {:ok,
       Map.merge(config, %{
         name: name,
         name_string: Atom.to_string(name),
         label: label(name, config.label),
         value: value,
         input_value: input_value(config, value)
       })}
    else
      _ -> :error
    end
  end

  defp normalize_control(_name, _definition, _attrs), do: :error

  defp normalize_definition(definition) when is_list(definition) and not is_struct(definition) do
    if Keyword.keyword?(definition),
      do: normalize_definition(Map.new(definition)),
      else: normalize_select(definition, nil)
  end

  defp normalize_definition(%{type: type} = definition)
       when is_map(definition) and not is_struct(definition) do
    normalize_definition_type(type, definition, Map.get(definition, :label))
  end

  defp normalize_definition(_definition), do: :error

  defp normalize_definition_type(type, definition, label) when type in [:string, :text] do
    normalize_simple_definition(definition, [:type, :label], %{type: :string, label: label})
  end

  defp normalize_definition_type(type, definition, label)
       when type in [:integer, :float, :boolean] do
    normalize_simple_definition(definition, [:type, :label], %{type: type, label: label})
  end

  defp normalize_definition_type(:select, definition, label) do
    if exact_keys?(definition, [:type, :label, :values]),
      do: normalize_select(Map.get(definition, :values), label),
      else: :error
  end

  defp normalize_definition_type(:preset, definition, label) do
    if exact_keys?(definition, [:type, :label, :presets]),
      do: normalize_presets(Map.get(definition, :presets), label),
      else: :error
  end

  defp normalize_definition_type(_type, _definition, _label), do: :error

  defp normalize_simple_definition(definition, allowed_keys, normalized) do
    if exact_keys?(definition, allowed_keys), do: {:ok, normalized}, else: :error
  end

  defp normalize_select(values, label)
       when is_list(values) and length(values) in 1..@max_options do
    if Enum.all?(values, &select_value?/1) and length(Enum.uniq(values)) == length(values) do
      options =
        values
        |> Enum.with_index()
        |> Enum.map(fn {value, index} ->
          %{key: Integer.to_string(index), label: choice_label(value), value: value}
        end)

      {:ok, %{type: :select, label: label, options: options}}
    else
      :error
    end
  end

  defp normalize_select(_values, _label), do: :error

  defp normalize_presets(presets, label) when is_map(presets) and not is_struct(presets) do
    normalize_presets(Map.to_list(presets), label)
  end

  defp normalize_presets(presets, label)
       when is_list(presets) and length(presets) in 1..@max_options do
    valid_presets? =
      Enum.all?(presets, fn
        {name, value} -> preset_name(name) != nil and safe_preset_value?(value)
        _ -> false
      end)

    unique_names? =
      presets
      |> Enum.flat_map(fn
        {name, _value} -> [preset_name(name)]
        _ -> []
      end)
      |> Enum.uniq()
      |> length() == length(presets)

    if valid_presets? and unique_names? do
      options =
        presets
        |> Enum.sort_by(fn {name, _value} -> preset_name(name) || "" end)
        |> Enum.with_index()
        |> Enum.map(fn {{name, value}, index} ->
          %{key: Integer.to_string(index), label: preset_label(name), value: value}
        end)

      {:ok, %{type: :preset, label: label, options: options}}
    else
      :error
    end
  end

  defp normalize_presets(_presets, _label), do: :error

  defp cast_value(:string, _control, value)
       when is_binary(value) and byte_size(value) <= @max_string_bytes do
    if String.valid?(value), do: {:ok, value}, else: :error
  end

  defp cast_value(:integer, _control, value)
       when is_binary(value) and byte_size(value) <= @max_numeric_bytes do
    if String.valid?(value) do
      case Integer.parse(value) do
        {integer, ""} -> {:ok, integer}
        _ -> :error
      end
    else
      :error
    end
  end

  defp cast_value(:float, _control, value)
       when is_binary(value) and byte_size(value) <= @max_numeric_bytes do
    with true <- String.valid?(value),
         {number, ""} when is_float(number) <- Float.parse(value),
         true <- finite_float?(number) do
      {:ok, number}
    else
      _ -> :error
    end
  rescue
    _ -> :error
  end

  defp cast_value(:boolean, _control, "true"), do: {:ok, true}
  defp cast_value(:boolean, _control, "false"), do: {:ok, false}

  defp cast_value(type, control, value) when type in [:select, :preset] and is_binary(value) do
    case Enum.find(control.options, &(&1.key === value)) do
      %{value: option_value} -> {:ok, option_value}
      _ -> :error
    end
  end

  defp cast_value(_type, _control, _value), do: :error

  defp url_value(:string, _control, value)
       when is_binary(value) and byte_size(value) <= @max_string_bytes do
    if String.valid?(value), do: {:ok, value}, else: :error
  end

  defp url_value(:integer, _control, value) when is_integer(value),
    do: {:ok, Integer.to_string(value)}

  defp url_value(:float, _control, value) when is_float(value) do
    if finite_float?(value), do: {:ok, Float.to_string(value)}, else: :error
  end

  defp url_value(:boolean, _control, true), do: {:ok, "true"}
  defp url_value(:boolean, _control, false), do: {:ok, "false"}

  defp url_value(type, control, value) when type in [:select, :preset] do
    case Enum.find(control.options, &(&1.value === value)) do
      %{key: key} -> {:ok, key}
      _ -> :error
    end
  end

  defp url_value(_type, _control, _value), do: :error

  defp valid_base?(%{type: :string}, value), do: is_binary(value) and String.valid?(value)
  defp valid_base?(%{type: :integer}, value), do: is_integer(value)
  defp valid_base?(%{type: :float}, value), do: is_float(value) and finite_float?(value)
  defp valid_base?(%{type: :boolean}, value), do: is_boolean(value)

  defp valid_base?(%{type: type, options: options}, value) when type in [:select, :preset],
    do: Enum.any?(options, &(&1.value === value))

  defp input_value(%{type: type} = control, value) when type in [:select, :preset] do
    case Enum.find(control.options, &(&1.value === value)) do
      %{key: key} -> key
      _ -> ""
    end
  end

  defp input_value(%{type: :boolean}, true), do: "true"
  defp input_value(%{type: :boolean}, false), do: "false"
  defp input_value(%{type: :integer}, value), do: Integer.to_string(value)
  defp input_value(%{type: :float}, value), do: Float.to_string(value)
  defp input_value(%{type: :string}, value), do: value

  defp select_value?(value) when is_binary(value),
    do: String.valid?(value) and byte_size(value) <= @max_string_bytes

  defp select_value?(value) when is_boolean(value) or is_nil(value) or is_atom(value), do: true
  defp select_value?(value) when is_integer(value), do: true
  defp select_value?(value) when is_float(value), do: finite_float?(value)
  defp select_value?(_value), do: false

  defp safe_preset_value?(value) when is_nil(value) or is_atom(value) or is_binary(value),
    do: is_nil(value) or is_atom(value) or String.valid?(value)

  defp safe_preset_value?(value) when is_integer(value), do: true
  defp safe_preset_value?(value) when is_float(value), do: finite_float?(value)
  defp safe_preset_value?(value) when is_list(value), do: Enum.all?(value, &safe_preset_value?/1)

  defp safe_preset_value?(value) when is_tuple(value),
    do: value |> Tuple.to_list() |> Enum.all?(&safe_preset_value?/1)

  defp safe_preset_value?(value) when is_map(value) and not is_struct(value) do
    Enum.all?(value, fn {key, item} ->
      (is_atom(key) or (is_binary(key) and String.valid?(key))) and safe_preset_value?(item)
    end)
  end

  defp safe_preset_value?(_value), do: false

  defp finite_float?(value) do
    case Float.parse(Float.to_string(value)) do
      {parsed, ""} -> parsed === value
      _ -> false
    end
  rescue
    _ -> false
  end

  defp exact_keys?(map, allowed),
    do: Enum.all?(Map.keys(map), &(&1 in allowed)) and Map.has_key?(map, :type)

  defp definition_pairs(definitions) when is_map(definitions) and not is_struct(definitions),
    do: Map.to_list(definitions)

  defp definition_pairs(definitions) when is_list(definitions) do
    if Keyword.keyword?(definitions), do: definitions, else: []
  end

  defp definition_pairs(_definitions), do: []

  defp label(name, value) when is_binary(value) and byte_size(value) in 1..@max_label_bytes do
    if String.valid?(value), do: value, else: humanize(Atom.to_string(name))
  end

  defp label(name, _value), do: humanize(Atom.to_string(name))

  defp choice_label(value) when is_binary(value), do: value
  defp choice_label(true), do: "True"
  defp choice_label(false), do: "False"
  defp choice_label(nil), do: "None"
  defp choice_label(value) when is_atom(value), do: humanize(Atom.to_string(value))
  defp choice_label(value) when is_number(value), do: to_string(value)

  defp preset_name(name) when is_atom(name) and name not in [nil, true, false],
    do: Atom.to_string(name)

  defp preset_name(name) when is_binary(name) and byte_size(name) in 1..64 do
    if String.valid?(name), do: name, else: nil
  end

  defp preset_name(_name), do: nil

  defp preset_label(name), do: name |> preset_name() |> humanize()

  defp humanize(value),
    do: value |> String.replace("_", " ") |> String.capitalize()

  defp cast_error,
    do: {:error, Error.new(:cast_failed, "Enter a valid value for this attr.")}
end
