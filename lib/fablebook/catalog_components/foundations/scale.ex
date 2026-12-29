defmodule Fablebook.CatalogComponents.Foundations.Scale do
  @moduledoc false

  use Phoenix.Component

  import Fablebook.CatalogComponents.Foundations.Format

  @space_roles ["space-1", "space-2", "space-3", "space-4"]

  attr :canon, :map, required: true

  def scale(assigns) do
    view = view(assigns.canon)

    assigns =
      assigns
      |> assign(:view, view)
      |> assign(:spacing?, view.bars != [] or view.rest != [])
      |> assign(:empty?, Enum.all?(Map.values(view), &(&1 == [])))

    ~H"""
    <p :if={@empty?} class="foundations-empty">
      No spacing, corners or motion roles are declared in this canon.
    </p>

    <h3 :if={@spacing?} class="foundations-subheading">Spacing</h3>
    <ul :if={@view.bars != []} class="foundations-space-bars">
      <li :for={bar <- @view.bars} class="foundations-space-bar">
        <svg width="100%" height="25" aria-hidden="true">
          <rect width={bar.value} height="24" fill="currentColor" />
          <line x1="0" x2="100%" y1="24.5" y2="24.5" />
        </svg>
        <p>{bar.name}</p>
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
          <span :if={corner.role} class="foundations-scale-role">{corner.role}</span>
        </p>
      </li>
    </ul>
    """
  end

  def view(%{tokens: tokens} = canon) do
    roles = light_roles(canon)
    bars = bars(roles)

    %{bars: bars, rest: rest(tokens, bars), corners: corners(tokens, roles)}
  end

  defp bars(roles) do
    for role <- @space_roles,
        %{path: path, value: value} <- [get_in(roles, ["space", role])] do
      %{path: path, name: humanize(role), value: dimension(value)}
    end
  end

  defp rest(tokens, bars) do
    used = MapSet.new(bars, & &1.path)

    tokens
    |> family("dimension.space.")
    |> Enum.reject(&(&1.path in used))
    |> Enum.sort_by(&step_order/1)
    |> Enum.map(&dimension(resolved(&1)))
  end

  defp corners(tokens, roles) do
    marks = Map.new(Map.get(roles, "radius", %{}), fn {role, %{path: path}} -> {path, role} end)

    tokens
    |> family("dimension.radius.")
    |> Enum.sort_by(&{resolved(&1)["value"], &1.path})
    |> Enum.map(fn token ->
      %{
        name: token.path |> last_segment() |> humanize(),
        value: dimension(resolved(token)),
        role: marks[token.path]
      }
    end)
  end

  defp light_roles(%{scheme: %{schemes: schemes}}), do: Map.get(schemes, "light", %{})
  defp light_roles(_canon), do: %{}

  defp family(tokens, prefix) do
    for {path, token} <- tokens, String.starts_with?(path, prefix), do: token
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
