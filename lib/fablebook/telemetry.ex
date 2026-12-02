defmodule Fablebook.Telemetry do
  @moduledoc false

  alias Fablebook.Error

  @catalog_build_prefix [:fablebook, :catalog, :build]
  @events [
    @catalog_build_prefix ++ [:start],
    @catalog_build_prefix ++ [:stop]
  ]
  @sources ["compile", "reload", "bundle"]

  @doc "Returns the telemetry events currently emitted by Fablebook."
  def events, do: @events

  @doc "Wraps an allowlisted Fablebook operation in a native Telemetry span."
  def span(@catalog_build_prefix, start_metadata, callback)
      when is_map(start_metadata) and is_function(callback, 0) do
    :telemetry.span(@catalog_build_prefix, safe_metadata(start_metadata), fn ->
      case callback.() do
        {result, stop_metadata} when is_map(stop_metadata) ->
          {result, safe_metadata(stop_metadata)}

        {result, measurements, stop_metadata}
        when is_map(measurements) and is_map(stop_metadata) ->
          {result, safe_measurements(measurements), safe_metadata(stop_metadata)}
      end
    end)
  end

  def span(_event_prefix, _metadata, _callback),
    do: raise(ArgumentError, "unsupported Fablebook telemetry span")

  defp safe_metadata(metadata) do
    Enum.reduce(metadata, %{}, fn
      {:build_id, value}, acc when is_integer(value) and value > 0 ->
        Map.put(acc, :build_id, value)

      {:source, value}, acc when value in @sources ->
        Map.put(acc, :source, value)

      {:outcome, value}, acc when value in [:ok, :error] ->
        Map.put(acc, :outcome, value)

      {:error_type, value}, acc ->
        if value in Error.types(), do: Map.put(acc, :error_type, value), else: acc

      {key, value}, acc
      when key in [:story_count, :scenario_count] and is_integer(value) and value >= 0 ->
        Map.put(acc, key, value)

      _entry, acc ->
        acc
    end)
  end

  defp safe_measurements(measurements) do
    Enum.reduce(measurements, %{}, fn
      {key, value}, acc
      when key in [:story_count, :scenario_count] and is_integer(value) and value >= 0 ->
        Map.put(acc, key, value)

      _entry, acc ->
        acc
    end)
  end
end
