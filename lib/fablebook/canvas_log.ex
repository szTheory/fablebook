defmodule Fablebook.CanvasLog do
  @moduledoc false

  @max_payload_bytes 4_096
  @max_entries 50
  @max_name_bytes 256
  @kinds ["event", "navigate", "info"]
  @keys [:kind, :name, :payload, :scenario]

  @type entry :: %{
          kind: String.t(),
          name: String.t(),
          payload: String.t(),
          scenario: String.t()
        }

  @doc false
  @spec max_payload_bytes() :: pos_integer()
  def max_payload_bytes, do: @max_payload_bytes

  @doc false
  @spec max_entries() :: pos_integer()
  def max_entries, do: @max_entries

  @spec event(term(), term(), term()) :: entry()
  def event(name, params, scenario) when is_binary(name),
    do: build("event", name, params, scenario)

  def event(_name, params, scenario), do: build("event", "unknown", params, scenario)

  @spec navigation(term(), term()) :: entry()
  def navigation(path, scenario) when is_binary(path), do: build("navigate", path, "", scenario)
  def navigation(_path, scenario), do: build("navigate", "unknown", "", scenario)

  @spec info(term(), term()) :: entry()
  def info(message, scenario), do: build("info", "message", message, scenario)

  @spec push([entry()], entry()) :: [entry()]
  def push(log, entry), do: Enum.take([entry | Enum.reverse(log)], @max_entries) |> Enum.reverse()

  @spec broadcast_from(module(), String.t(), entry()) :: :ok | {:error, term()}
  def broadcast_from(endpoint, topic, entry),
    do:
      Phoenix.PubSub.broadcast_from(
        endpoint.config(:pubsub_server),
        self(),
        topic,
        {:fablebook_canvas_event, entry}
      )

  @spec valid_entry?(term()) :: boolean()
  def valid_entry?(%{kind: kind, name: name, payload: payload, scenario: scenario} = entry)
      when map_size(entry) == length(@keys) and kind in @kinds do
    bounded?(name, @max_name_bytes) and bounded?(payload, @max_payload_bytes) and
      bounded?(scenario, @max_name_bytes)
  end

  def valid_entry?(_entry), do: false

  @spec text(entry()) :: String.t()
  def text(%{kind: "event", name: name}), do: "Event recorded: " <> name
  def text(%{kind: "navigate", name: path}), do: "Would navigate to " <> path
  def text(%{kind: "info"}), do: "Message ignored"

  defp build(kind, name, value, scenario) do
    %{
      kind: kind,
      name: clip(name, @max_name_bytes),
      payload: payload(value),
      scenario: scenario_text(scenario)
    }
  end

  defp payload(value) when is_binary(value) and value == "", do: ""

  defp payload(value) do
    value
    |> inspect(limit: 50, printable_limit: @max_payload_bytes)
    |> clip(@max_payload_bytes)
  end

  defp scenario_text(scenario) when is_binary(scenario), do: clip(scenario, @max_name_bytes)
  defp scenario_text(_scenario), do: ""

  defp clip(text, max) do
    text
    |> String.replace_invalid("?")
    |> String.byte_slice(0, max)
  end

  defp bounded?(text, max), do: is_binary(text) and byte_size(text) <= max and String.valid?(text)
end
