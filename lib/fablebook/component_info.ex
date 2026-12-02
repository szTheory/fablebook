defmodule Fablebook.ComponentInfo do
  @moduledoc false

  @type attribute :: %{
          required(:name) => atom(),
          required(:type) => term(),
          required(:required) => boolean(),
          required(:doc) => binary() | nil | false,
          required(:opts) => keyword(),
          required(:line) => pos_integer()
        }

  @type slot :: %{
          required(:name) => atom(),
          required(:required) => boolean(),
          required(:doc) => binary() | nil | false,
          required(:line) => pos_integer(),
          required(:attrs) => [attribute()]
        }

  @type component :: %{status: :present, attrs: [attribute()], slots: [slot()]}
  @type error_reason ::
          :invalid_component
          | :reflection_failed
          | :incompatible_reflection
          | :invalid_fallback
  @type result :: {:ok, component() | :missing} | {:error, error_reason()}
  @type entry_status ::
          :normal
          | :reflection_failed_with_fallback
          | :reflection_failed_without_fallback

  @spec fetch(module(), atom()) :: result()
  @spec fetch(module(), atom(), (module() -> term())) :: result()
  def fetch(module, function, reader \\ &read_metadata/1)

  def fetch(module, function, reader)
      when is_atom(module) and is_atom(function) and is_function(reader, 1) do
    if compiled_component?(module, function) do
      read_and_normalize(module, function, reader)
    else
      {:error, :invalid_component}
    end
  end

  def fetch(_module, _function, _reader), do: {:error, :invalid_component}

  @spec candidate(attribute()) ::
          {:declared, %{source: :default | :examples | :values, value: term()}} | :none
  def candidate(%{opts: opts}) when is_list(opts) do
    if Keyword.keyword?(opts), do: candidate_option(opts), else: :none
  end

  def candidate(_attribute), do: :none

  defp candidate_option(opts) do
    case Keyword.fetch(opts, :default) do
      {:ok, value} ->
        {:declared, %{source: :default, value: value}}

      :error ->
        candidate_without_default(opts)
    end
  end

  defp candidate_without_default(opts) do
    case {first_option_value(opts, :examples), first_option_value(opts, :values)} do
      {{:found, example}, _values} -> {:declared, %{source: :examples, value: example}}
      {:missing, {:found, value}} -> {:declared, %{source: :values, value: value}}
      _ -> :none
    end
  end

  @spec resolve(module(), atom(), map()) ::
          {:ok,
           %{
             status: entry_status(),
             component: {module(), atom()},
             metadata: term(),
             fallback: term()
           }}
          | {:error, error_reason()}
  @spec resolve(module(), atom(), map(), (module() -> term())) ::
          {:ok,
           %{
             status: entry_status(),
             component: {module(), atom()},
             metadata: term(),
             fallback: term()
           }}
          | {:error, error_reason()}
  def resolve(module, function, fallbacks \\ %{}, reader \\ &read_metadata/1)

  def resolve(module, function, fallbacks, reader) when is_map(fallbacks) do
    with {:ok, fallback} <- configured_fallback(fallbacks, module, function) do
      case fetch(module, function, reader) do
        {:ok, metadata} ->
          {:ok,
           %{status: :normal, component: {module, function}, metadata: metadata, fallback: nil}}

        {:error, :invalid_component} = error ->
          error

        {:error, _reflection_failure} ->
          failed_entry(module, function, fallback)
      end
    end
  end

  def resolve(_module, _function, _fallbacks, _reader), do: {:error, :invalid_fallback}

  defp compiled_component?(module, function) do
    Code.ensure_loaded?(module) and function_exported?(module, function, 1) and
      function_exported?(module, :__components__, 0)
  end

  defp read_and_normalize(module, function, reader) do
    raw =
      try do
        reader.(module)
      rescue
        _ -> :reader_exception
      catch
        _, _ -> :reader_exception
      end

    case raw do
      :reader_exception ->
        {:error, :reflection_failed}

      nil ->
        {:error, :incompatible_reflection}

      components when is_map(components) ->
        case Map.fetch(components, function) do
          :error ->
            {:ok, :missing}

          {:ok, component} ->
            normalize_component(component)
        end

      _ ->
        {:error, :incompatible_reflection}
    end
  end

  defp read_metadata(module) do
    if function_exported?(module, :__components__, 0) do
      module.__components__()
    else
      nil
    end
  end

  defp first_option_value(opts, key) do
    case Keyword.get(opts, key) do
      [first | _rest] -> {:found, first}
      _ -> :missing
    end
  end

  defp configured_fallback(fallbacks, module, function) do
    case Map.fetch(fallbacks, {module, function}) do
      :error ->
        {:ok, :none}

      {:ok, declaration} ->
        case normalize_fallback(declaration) do
          {:ok, fallback} -> {:ok, fallback}
          :error -> {:error, :invalid_fallback}
        end
    end
  end

  defp failed_entry(module, function, :none) do
    {:ok,
     %{
       status: :reflection_failed_without_fallback,
       component: {module, function},
       metadata: nil,
       fallback: nil
     }}
  end

  defp failed_entry(module, function, fallback) do
    {:ok,
     %{
       status: :reflection_failed_with_fallback,
       component: {module, function},
       metadata: nil,
       fallback: fallback
     }}
  end

  defp normalize_fallback(%{controls: controls} = declaration)
       when is_list(controls) and map_size(declaration) == 1 and length(controls) <= 10 do
    Enum.reduce_while(controls, {:ok, []}, fn control, {:ok, acc} ->
      case normalize_control(control) do
        {:ok, normalized} -> {:cont, {:ok, [normalized | acc]}}
        :error -> {:halt, :error}
      end
    end)
    |> case do
      {:ok, normalized} ->
        normalized = Enum.reverse(normalized)

        if unique_names?(normalized) do
          {:ok, %{controls: normalized}}
        else
          :error
        end

      :error ->
        :error
    end
  end

  defp normalize_fallback(_declaration), do: :error

  defp normalize_control(%{name: name, label: label, type: :select, values: values} = control) do
    if valid_control?(name, label, values, control) do
      normalize_valid_control(name, label, values)
    else
      :error
    end
  end

  defp normalize_control(_control), do: :error

  defp valid_control?(name, label, values, control) do
    is_atom(name) and not is_nil(name) and is_binary(label) and byte_size(label) in 1..120 and
      is_list(values) and length(values) <= 50 and map_size(control) == 4
  end

  defp normalize_valid_control(name, label, values) do
    values_valid? =
      String.trim(label) != "" and Enum.all?(values, &(is_binary(&1) and byte_size(&1) <= 120))

    if values_valid? and length(values) == MapSet.size(MapSet.new(values)) do
      {:ok, %{name: name, label: label, type: :select, values: values}}
    else
      :error
    end
  end

  defp valid_type?(type) when is_atom(type) and not is_nil(type), do: true
  defp valid_type?({:fun, arity}) when is_integer(arity), do: true
  defp valid_type?({:struct, module}) when is_atom(module), do: true
  defp valid_type?(_type), do: false

  defp normalize_component(%{kind: :def, line: line, attrs: attrs, slots: slots})
       when is_integer(line) and line > 0 and is_list(attrs) and is_list(slots) do
    with {:ok, normalized_attrs} <- normalize_attributes(attrs),
         {:ok, normalized_slots} <- normalize_slots(slots),
         true <- unique_names?(normalized_attrs) and unique_names?(normalized_slots) do
      {:ok,
       %{
         status: :present,
         attrs: sort_by_declaration(normalized_attrs),
         slots: sort_by_declaration(normalized_slots)
       }}
    else
      _ -> {:error, :incompatible_reflection}
    end
  end

  defp normalize_component(_component), do: {:error, :incompatible_reflection}

  defp normalize_attributes(attributes) do
    Enum.reduce_while(attributes, {:ok, []}, fn attribute, {:ok, acc} ->
      case normalize_attribute(attribute) do
        {:ok, normalized} -> {:cont, {:ok, [normalized | acc]}}
        :error -> {:halt, {:error, :incompatible_reflection}}
      end
    end)
    |> case do
      {:ok, normalized} -> {:ok, Enum.reverse(normalized)}
      error -> error
    end
  end

  defp normalize_attribute(%{
         name: name,
         type: type,
         required: required,
         doc: doc,
         opts: opts,
         line: line
       }) do
    if valid_attribute?(name, type, required, doc, opts, line) do
      {:ok, %{name: name, type: type, required: required, doc: doc, opts: opts, line: line}}
    else
      :error
    end
  end

  defp normalize_attribute(_attribute), do: :error

  defp valid_attribute?(name, type, required, doc, opts, line) do
    valid_attribute_identity?(name, required, line) and valid_doc?(doc) and
      valid_options?(opts) and valid_type?(type)
  end

  defp valid_attribute_identity?(name, required, line),
    do:
      is_atom(name) and not is_nil(name) and is_boolean(required) and is_integer(line) and
        line > 0

  defp valid_doc?(doc), do: is_binary(doc) or is_nil(doc) or doc == false

  defp valid_options?(opts), do: is_list(opts) and Keyword.keyword?(opts)

  defp normalize_slots(slots) do
    Enum.reduce_while(slots, {:ok, []}, fn slot, {:ok, acc} ->
      case normalize_slot(slot) do
        {:ok, normalized} -> {:cont, {:ok, [normalized | acc]}}
        :error -> {:halt, {:error, :incompatible_reflection}}
      end
    end)
    |> case do
      {:ok, normalized} -> {:ok, Enum.reverse(normalized)}
      error -> error
    end
  end

  defp normalize_slot(%{
         name: name,
         required: required,
         doc: doc,
         line: line,
         attrs: attrs
       })
       when is_atom(name) and not is_nil(name) and is_boolean(required) and
              (is_binary(doc) or is_nil(doc) or doc == false) and
              is_integer(line) and line > 0 and is_list(attrs) do
    with {:ok, normalized_attrs} <- normalize_attributes(attrs),
         true <- unique_names?(normalized_attrs) do
      {:ok,
       %{
         name: name,
         required: required,
         doc: doc,
         line: line,
         attrs: sort_by_declaration(normalized_attrs)
       }}
    else
      _ -> :error
    end
  end

  defp normalize_slot(_slot), do: :error

  defp sort_by_declaration(entries),
    do: Enum.sort_by(entries, &{&1.line, Atom.to_string(&1.name)})

  defp unique_names?(entries) do
    names = Enum.map(entries, & &1.name)
    length(names) == MapSet.size(MapSet.new(names))
  end
end
