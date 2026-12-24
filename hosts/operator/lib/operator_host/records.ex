defmodule OperatorHost.Records do
  @moduledoc false

  @doc "Renders a window as the twin writes it: `Today, 14:00 to 16:00 CET`."
  def display_window(%{"start" => start, "end" => finish}, reference) do
    with {:ok, start} <- parse_instant(start),
         {:ok, finish} <- parse_instant(finish),
         {:ok, reference} <- parse_instant(reference),
         day when is_binary(day) <- day_label(start.date, reference.date) do
      "#{day}, #{start.time} to #{finish.time} CET"
    else
      _ -> nil
    end
  end

  def display_window(_window, _reference), do: nil

  @doc "Renders an instant as the twin writes it: `Today, 14:20 CET`."
  def display_instant(instant, reference) do
    with {:ok, instant} <- parse_instant(instant),
         {:ok, reference} <- parse_instant(reference),
         day when is_binary(day) <- day_label(instant.date, reference.date) do
      "#{day}, #{instant.time} CET"
    else
      _ -> nil
    end
  end

  @doc "Renders a weight as the twin writes it: `1,280 kg`."
  def display_weight(kilograms) when is_integer(kilograms) and kilograms >= 0 do
    thousands =
      kilograms
      |> Integer.to_string()
      |> String.reverse()
      |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
      |> String.reverse()

    "#{thousands} kg"
  end

  def display_weight(_kilograms), do: nil

  @weekdays ~w(Monday Tuesday Wednesday Thursday Friday Saturday Sunday)

  defp day_label(date, reference) do
    with {:ok, date} <- Date.from_iso8601(date),
         {:ok, reference} <- Date.from_iso8601(reference) do
      case Date.diff(date, reference) do
        0 -> "Today"
        1 -> "Tomorrow"
        _ -> Enum.at(@weekdays, Date.day_of_week(date) - 1)
      end
    else
      _ -> nil
    end
  end

  defp parse_instant(instant) when is_binary(instant) do
    case Regex.run(~r/\A(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2}):\d{2}\+01:00\z/, instant) do
      [_, date, time] -> {:ok, %{date: date, time: time}}
      _ -> :error
    end
  end

  defp parse_instant(_instant), do: :error
end
