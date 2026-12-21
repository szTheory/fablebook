defmodule Fablebook.CatalogComponents.Foundations do
  @moduledoc false

  use Phoenix.Component

  @color_groups [
    {"color.light.", "Light"},
    {"color.dark.", "Dark"},
    {"color.secondary.", "Secondary"},
    {"color.signal.", "Signal"},
    {"color.status.", "Status"}
  ]

  @role_order [
    {"space-1", "space"},
    {"space-2", "space"},
    {"space-3", "space"},
    {"space-4", "space"},
    {"console", "radius"},
    {"press", "motion"},
    {"enter", "motion"}
  ]

  @specimen_samples %{
    "typography.display" => "Logistify",
    "typography.heading" => "Dispatch board",
    "typography.body" => "One consignment, one id.",
    "typography.dense-text" => "LGX-0417-DE · Today",
    "typography.label" => "STATUS",
    "typography.ids-and-codes" => "LGX-0417-DE"
  }

  attr :catalog, :map, required: true
  attr :canon, :map, required: true
  attr :info, :map, required: true
  attr :scenario_path, :any, required: true

  def foundations(assigns) do
    assigns =
      assigns
      |> assign(:color_groups, color_groups(assigns.canon.tokens))
      |> assign(:specimens, specimens(assigns.canon.tokens))
      |> assign(:font_line, font_line(assigns.canon.tokens))
      |> assign(:role_rows, role_rows(assigns.canon.scheme))

    ~H"""
    <div class="foundations">
      <section class="foundations-section" aria-labelledby="foundations-tokens">
        <h2 id="foundations-tokens">Tokens</h2>

        <h3 class="foundations-subheading">Color</h3>
        <p :if={@color_groups == []} class="foundations-empty">
          No color tokens are declared in this canon.
        </p>
        <div :for={{label, tokens, prefix} <- @color_groups} class="foundations-color-group">
          <p class="foundations-group-label">{label}</p>
          <ul class="foundations-swatch-grid">
            <li :for={token <- tokens} class="foundations-swatch">
              <svg width="48" height="48" aria-hidden="true">
                <rect
                  width="48"
                  height="48"
                  rx="4"
                  fill={color_hex(token)}
                  stroke="#D9D6CE"
                  stroke-width="1"
                />
              </svg>
              <code class="foundations-token-path">{relative_path(token.path, prefix)}</code>
              <code class="foundations-token-value">{color_hex(token)}</code>
            </li>
          </ul>
          <p :if={label == "Signal"} class="foundations-note">Orange is artwork, never a status.</p>
        </div>

        <h3 class="foundations-subheading">Type</h3>
        <p :if={@specimens == []} class="foundations-empty">
          No type tokens are declared in this canon.
        </p>
        <p :if={@specimens != []} class="foundations-font-line">{@font_line}</p>
        <ul :if={@specimens != []} class="foundations-type-list">
          <li :for={specimen <- @specimens} class="foundations-type-row">
            <svg class="foundations-type-specimen" viewBox="0 0 320 80" aria-hidden="true">
              <text
                x="0"
                y="60"
                font-family={specimen.family}
                font-size={specimen.size}
                font-weight={specimen.weight}
                letter-spacing={specimen.tracking}
              >
                {specimen.sample}
              </text>
            </svg>
            <p class="foundations-type-values">
              <code class="foundations-token-path">{specimen.path}</code>
              <span>{specimen.values}</span>
            </p>
          </li>
        </ul>

        <h3 class="foundations-subheading">Spacing, radius and motion</h3>
        <p :if={@role_rows == []} class="foundations-empty">
          No spacing, radius or motion roles are declared in this canon.
        </p>
        <div
          :if={@role_rows != []}
          class="foundations-table-scroll"
          role="region"
          aria-label="Role values"
          tabindex="0"
        >
          <table class="foundations-table">
            <caption class="visually-hidden">Role values</caption>
            <thead>
              <tr>
                <th scope="col">Role</th>
                <th scope="col">Token</th>
                <th scope="col">Value</th>
              </tr>
            </thead>
            <tbody>
              <tr :for={row <- @role_rows}>
                <td>{row.role}</td>
                <td><code class="foundations-token-path">{row.path}</code></td>
                <td>{row.value}</td>
              </tr>
            </tbody>
          </table>
        </div>
        <p :if={@role_rows != []} class="foundations-note">
          The same values apply in both schemes.
        </p>
      </section>
    </div>
    """
  end

  defp color_tokens(tokens) do
    tokens
    |> Map.values()
    |> Enum.filter(&(&1.type == "color"))
    |> Enum.reject(&String.starts_with?(&1.path, "color.contrast-pairs."))
    |> Enum.sort_by(& &1.path)
  end

  defp color_groups(tokens) do
    colors = color_tokens(tokens)

    Enum.flat_map(@color_groups, fn {prefix, label} ->
      entries = Enum.filter(colors, &String.starts_with?(&1.path, prefix))
      if entries == [], do: [], else: [{label, entries, prefix}]
    end)
  end

  defp relative_path(path, prefix), do: String.replace_prefix(path, prefix, "")

  defp color_hex(%{value: %{hex: hex}}), do: hex
  defp color_hex(%{resolved: %{hex: hex}}), do: hex
  defp color_hex(_token), do: "#000000"

  defp specimens(tokens) do
    tokens
    |> Map.values()
    |> Enum.filter(&(&1.type == "typography"))
    |> Enum.sort_by(& &1.path)
    |> Enum.map(&specimen/1)
  end

  defp specimen(token) do
    value = typography_value(token)
    family = family_string(value["fontFamily"])
    size = dimension(value["fontSize"])
    weight = format_number(value["fontWeight"])
    line_height = line_height(value["lineHeight"])
    tracking = tracking(value["letterSpacing"])

    %{
      path: token.path,
      family: family,
      size: size,
      weight: weight,
      tracking: tracking,
      sample: Map.get(@specimen_samples, token.path, token.path),
      values: Enum.join([family, size, weight, line_height, tracking], " · ")
    }
  end

  defp typography_value(%{value: value}) when is_map(value), do: value
  defp typography_value(%{resolved: value}) when is_map(value), do: value
  defp typography_value(_token), do: %{}

  defp family_string(family) when is_binary(family), do: family
  defp family_string(family) when is_list(family), do: Enum.join(family, ", ")
  defp family_string(_family), do: ""

  defp dimension(%{"value" => value, "unit" => unit}), do: "#{format_number(value)}#{unit}"
  defp dimension(_value), do: ""

  defp line_height(value) when is_number(value), do: format_number(value)
  defp line_height(value), do: dimension(value)

  defp tracking(nil), do: "0"
  defp tracking(value), do: dimension(value)

  defp format_number(value) when is_integer(value), do: Integer.to_string(value)
  defp format_number(value) when is_float(value), do: Float.to_string(value)
  defp format_number(value), do: to_string(value)

  defp font_line(tokens) do
    "Sans: #{font_family(tokens, "font.sans")} / Mono: #{font_family(tokens, "font.mono")}"
  end

  defp font_family(tokens, path) do
    case Map.fetch(tokens, path) do
      {:ok, token} -> family_string(token.value)
      :error -> ""
    end
  end

  defp role_rows(%{schemes: schemes}) do
    light = Map.get(schemes, "light", %{})

    Enum.flat_map(@role_order, fn {role, group} ->
      case get_in(light, [group, role]) do
        %{path: path, value: value} -> [%{role: role, path: path, value: role_value(value)}]
        _ -> []
      end
    end)
  end

  defp role_rows(_scheme), do: []

  defp role_value(%{"value" => value, "unit" => unit}), do: "#{format_number(value)}#{unit}"

  defp role_value(value) when is_list(value),
    do: "cubic-bezier(#{Enum.map_join(value, ", ", &format_number/1)})"

  defp role_value(value), do: to_string(value)
end
