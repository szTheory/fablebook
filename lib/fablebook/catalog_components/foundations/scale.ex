defmodule Fablebook.CatalogComponents.Foundations.Scale do
  @moduledoc false

  use Phoenix.Component

  import Fablebook.CatalogComponents.Foundations.Format

  @space_roles ["space-1", "space-2", "space-3", "space-4"]
  @demo_duration "motion.duration.move"
  @demo_easing "motion.easing.enter"
  # What the stylesheet's keyframes can draw. A canon with other timing is shown at rest.
  @drawn_milliseconds 200
  @drawn_easing [0.2, 0.7, 0.3, 1]

  attr :canon, :map, required: true

  def scale(assigns) do
    view = view(assigns.canon)

    assigns =
      assigns
      |> assign(:view, view)
      |> assign(:spacing?, view.bars != [] or view.rest != [])
      |> assign(:empty?, Enum.all?(Map.values(view), &(&1 in [nil, []])))

    ~H"""
    <p :if={@empty?} class="foundations-empty">
      No spacing, corners or motion roles are declared in this canon.
    </p>

    <h3 :if={@spacing?} class="foundations-subheading">Spacing</h3>
    <ul :if={@view.bars != []} class="foundations-space-bars">
      <li :for={bar <- @view.bars} class="foundations-space-bar">
        <svg width={bar.width} height="25" aria-hidden="true">
          <rect width={bar.value} height="24" fill="currentColor" />
          <line x1="0" x2="100%" y1="24.5" y2="24.5" />
        </svg>
        <p class="visually-hidden">{bar.name}</p>
        <p>{bar.value}</p>
      </li>
    </ul>
    <p :if={@view.rest != []} class="foundations-space-rest">{Enum.join(@view.rest, " · ")}</p>

    <h3 :if={@view.corners != []} class="foundations-subheading">Corners</h3>
    <ul :if={@view.corners != []} class="foundations-corners">
      <li :for={corner <- @view.corners} class="foundations-corner">
        <svg width="64" height="64" aria-hidden="true">
          <rect width="64" height="64" rx={corner.value} fill="currentColor" />
        </svg>
        <p>{corner.name}</p>
        <p>
          {corner.value}
          <span :if={mark?(corner)} class="foundations-scale-role">{corner.role}</span>
        </p>
      </li>
    </ul>

    <h3 :if={@view.demo || @view.others != []} class="foundations-subheading">Motion</h3>
    <div :if={@view.demo} class="foundations-motion" aria-hidden="true">
      <div class="foundations-motion-block" data-playing={@view.demo.plays?}></div>
    </div>
    <p :if={@view.demo} class="foundations-motion-caption">
      <%= if @view.demo.plays? do %>
        <span class="foundations-motion-live">
          {@view.demo.duration} · {@view.demo.easing} — appears and arrives
        </span>
        <span class="foundations-motion-still">Reduced motion: shown at rest.</span>
      <% else %>
        {@view.demo.duration} · {@view.demo.easing}
      <% end %>
    </p>
    <p :if={@view.others != []} class="foundations-motion-others">
      {Enum.join(@view.others, " · ")}
    </p>
    """
  end

  # A role that only repeats the token's name says nothing more.
  defp mark?(%{role: nil}), do: false
  defp mark?(%{role: role, name: name}), do: humanize(role) != name

  def view(%{tokens: tokens} = canon) do
    roles = light_roles(canon)
    bars = bars(roles)
    demo = demo(tokens)

    %{
      bars: bars,
      rest: rest(tokens, bars),
      corners: corners(tokens, roles),
      demo: demo,
      others: others(tokens, demo)
    }
  end

  defp bars(roles) do
    for role <- @space_roles,
        %{path: path, value: value} <- [get_in(roles, ["space", role])] do
      %{path: path, name: humanize(role), value: dimension(value), width: column_width(value)}
    end
  end

  # A column is at least 72px and never narrower than its bar, which is drawn 1:1.
  defp column_width(%{"value" => value, "unit" => "rem"}), do: "#{number(max(value, 4.5))}rem"
  defp column_width(%{"value" => value}), do: number(max(value, 72))

  defp rest(tokens, bars) do
    used = MapSet.new(bars, & &1.path)

    tokens
    |> family("dimension.space.", "dimension")
    |> Enum.reject(&(&1.path in used))
    |> Enum.sort_by(&step_order/1)
    |> Enum.map(&dimension(resolved(&1)))
  end

  defp corners(tokens, roles) do
    marks = Map.new(Map.get(roles, "radius", %{}), fn {role, %{path: path}} -> {path, role} end)

    tokens
    |> family("dimension.radius.", "dimension")
    |> Enum.sort_by(&{resolved(&1)["value"], &1.path})
    |> Enum.map(fn token ->
      %{
        name: token.path |> last_segment() |> humanize(),
        value: dimension(resolved(token)),
        role: marks[token.path]
      }
    end)
  end

  defp demo(%{
         @demo_duration => %{type: "duration"} = duration,
         @demo_easing => %{type: "cubicBezier"} = easing
       }) do
    duration = resolved(duration)
    easing = resolved(easing)

    %{
      duration: duration_label(duration),
      easing: easing_label(easing),
      plays?: milliseconds(duration) == @drawn_milliseconds and easing == @drawn_easing
    }
  end

  defp demo(_tokens), do: nil

  # Only the duration and easing groups are listed; artwork motion sits outside them.
  defp others(tokens, demo) do
    shown = if demo, do: [@demo_duration, @demo_easing], else: []

    durations =
      tokens
      |> family("motion.duration.", "duration")
      |> Enum.sort_by(&{milliseconds(resolved(&1)), &1.path})
      |> Enum.map(&{&1.path, duration_label(resolved(&1))})

    easings =
      tokens
      |> family("motion.easing.", "cubicBezier")
      |> Enum.sort_by(& &1.path)
      |> Enum.map(&{&1.path, easing_label(resolved(&1))})

    for {path, value} <- durations ++ easings, path not in shown do
      "#{path |> last_segment() |> humanize()} #{value}"
    end
  end

  defp duration_label(%{"value" => value, "unit" => unit}), do: "#{number(value)} #{unit}"

  defp easing_label(points), do: "cubic-bezier(#{Enum.map_join(points, ", ", &number/1)})"

  defp milliseconds(%{"value" => value, "unit" => "s"}), do: value * 1000
  defp milliseconds(%{"value" => value}), do: value

  defp light_roles(%{scheme: %{schemes: schemes}}), do: Map.get(schemes, "light", %{})
  defp light_roles(_canon), do: %{}

  defp family(tokens, prefix, type) do
    for {path, %{type: ^type} = token} <- tokens, String.starts_with?(path, prefix), do: token
  end

  # A numbered step sorts as a number; numbers sort before named steps.
  defp step_order(%{path: path}) do
    step = last_segment(path)

    case Integer.parse(step) do
      {number, ""} -> {number, path}
      _ -> {step, path}
    end
  end

  defp last_segment(path), do: path |> String.split(".") |> List.last()

  defp resolved(%{resolved: value}) when not is_nil(value), do: value
  defp resolved(%{value: value}), do: value
end
