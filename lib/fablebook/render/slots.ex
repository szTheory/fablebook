defmodule Fablebook.Render.Slots do
  @moduledoc false

  alias Fablebook.Error
  alias Phoenix.LiveView.Rendered

  @reserved_assigns [:__changed__, :__given__, :__slot__, :inner_block]

  @doc false
  def build(data) when is_map(data) and not is_struct(data) do
    attrs = Map.get(data, :attrs, %{})
    slots = Map.get(data, :slots, %{})

    with true <- Enum.all?(Map.keys(data), &(&1 in [:attrs, :slots])),
         true <- is_map(attrs) and not is_struct(attrs),
         true <- is_map(slots) and not is_struct(slots),
         true <- valid_attrs?(attrs),
         {:ok, normalized_slots} <- normalize_slots(slots) do
      {:ok, Map.merge(attrs, normalized_slots)}
    else
      _ -> invalid_scenario()
    end
  end

  def build(_data), do: invalid_scenario()

  defp normalize_slots(slots) do
    Enum.reduce_while(slots, {:ok, %{}}, fn
      {name, value}, {:ok, acc} when is_atom(name) and name not in [:__slot__, :__changed__] ->
        case normalize_slot(name, value) do
          {:ok, entries} -> {:cont, {:ok, Map.put(acc, name, entries)}}
          :error -> {:halt, :error}
        end

      _invalid, _acc ->
        {:halt, :error}
    end)
  end

  defp normalize_slot(:inner_block, value) do
    case slot_entry(:inner_block, value, %{}) do
      {:ok, entry} -> {:ok, [entry]}
      :error -> :error
    end
  end

  defp normalize_slot(name, entries) when is_list(entries) do
    Enum.reduce_while(entries, {:ok, []}, fn
      entry, {:ok, acc} when is_map(entry) and not is_struct(entry) ->
        content = Map.get(entry, :content, Map.get(entry, :inner_block, :missing))
        attrs = Map.drop(entry, [:content, :inner_block])

        case slot_entry(name, content, attrs) do
          {:ok, normalized} -> {:cont, {:ok, [normalized | acc]}}
          :error -> {:halt, :error}
        end

      _invalid, _acc ->
        {:halt, :error}
    end)
    |> case do
      {:ok, normalized} -> {:ok, Enum.reverse(normalized)}
      :error -> :error
    end
  end

  defp normalize_slot(_name, _value), do: :error

  defp slot_entry(name, content, attrs) when is_map(attrs) and not is_struct(attrs) do
    if valid_attrs?(attrs) do
      case normalize_content(content, attrs) do
        {:ok, inner_block} ->
          {:ok,
           attrs
           |> Map.put(:__slot__, name)
           |> Map.put(:inner_block, inner_block)}

        :error ->
          :error
      end
    else
      :error
    end
  end

  defp slot_entry(_name, _content, _attrs), do: :error

  defp normalize_content(content, _assigns) when is_binary(content) do
    {:ok, fn _changed, _argument -> content end}
  end

  defp normalize_content(%Rendered{} = rendered, _assigns) do
    {:ok, rendered}
  end

  defp normalize_content(fun, assigns) when is_function(fun, 0) or is_function(fun, 1) do
    rendered = if is_function(fun, 0), do: fun.(), else: fun.(assigns)

    case rendered do
      %Rendered{} = template -> {:ok, template}
      _ -> :error
    end
  rescue
    _ -> :error
  catch
    _kind, _reason -> :error
  end

  defp normalize_content(_content, _assigns), do: :error

  defp valid_attrs?(attrs) do
    Enum.all?(attrs, fn {key, value} ->
      is_atom(key) and key not in @reserved_assigns and safe_data?(value)
    end)
  end

  defp safe_data?(value) when is_nil(value) or is_atom(value) or is_binary(value), do: true
  defp safe_data?(value) when is_number(value), do: true
  defp safe_data?(value) when is_list(value), do: Enum.all?(value, &safe_data?/1)

  defp safe_data?(value) when is_map(value) and not is_struct(value) do
    Enum.all?(value, fn {key, item} -> is_atom(key) and safe_data?(item) end)
  end

  defp safe_data?(_value), do: false

  defp invalid_scenario do
    {:error, Error.new(:invalid_scenario, "Scenario component data is invalid")}
  end
end
