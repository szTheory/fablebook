defmodule Fablebook.CatalogComponents do
  @moduledoc false

  use Phoenix.Component

  @tiers [
    {:screen, "Screens"},
    {:area, "Areas"},
    {:pattern, "Patterns"},
    {:primitive, "Primitives"}
  ]

  attr :catalog, :map, required: true
  attr :previews, :map, default: %{}
  attr :current_component, :string, default: nil
  attr :component_path, :any, required: true
  attr :show_platform, :boolean, default: false

  def components(assigns) do
    assigns = assign(assigns, :tier_groups, tier_groups(assigns.catalog.components))

    ~H"""
    <div class="components-tree">
      <div :if={@catalog.components == []} class="components-empty">
        <h2 class="components-empty-heading">No components are listed for this Book.</h2>
        <p>Add components to the Book's components list to browse them here.</p>
      </div>
      <div :for={{tier, label, sections} <- @tier_groups} class="component-tier" data-tier={tier}>
        <h2 class="group-label">{label}</h2>
        <section :for={{section, entries} <- sections} class="component-section">
          <h3 :if={tier != :screen && component_section_heading?(section, entries)}>{section}</h3>
          <ul class="nav-group-items">
            <li :for={component <- entries} class="component-entry" data-component={component.id}>
              <.component_name
                component={component}
                path={@component_path.(component)}
                current={component.id === @current_component}
                show_platform={@show_platform}
              />
              <div
                :if={!component.story && component.status == :normal}
                class="component-declarations"
              >
                <ul :if={component.candidates != []}>
                  <li :for={candidate <- component.candidates}>
                    <span>{candidate.name}</span>
                    <span :if={candidate.source != :none}>{candidate_value(candidate)}</span>
                  </li>
                </ul>
                <span :if={needs_story?(component)} class="needs-story">Needs a story.</span>
              </div>
              <div
                :if={component.status in [:reflection_failed_with_fallback, :reflection_failed_without_fallback]}
                class="component-reflection-error"
                role="alert"
                aria-live="assertive"
              >
                <p :if={component.fallback}>
                  Component metadata could not be read. Manual controls are shown for this component.
                </p>
                <p :if={is_nil(component.fallback)}>
                  Component metadata could not be read, and this Book has no fallback declaration for manual controls.
                </p>
              </div>
              <div
                :if={component.status == :reflection_failed_with_fallback && component.fallback}
                class="component-fallback"
              >
                <form
                  :for={control <- component.fallback.controls}
                  id={form_id(component, control)}
                  phx-change="catalog_component_preview"
                  phx-value-component={component.id}
                  phx-value-control={Atom.to_string(control.name)}
                >
                  <label :if={control.values != []} for={control_id(component, control)}>
                    {control.label}
                  </label>
                  <span :if={control.values == []} class="component-control-label">
                    {control.label}
                  </span>
                  <p :if={control.values == []} class="component-no-values">
                    No declared values are available for this preview.
                  </p>
                  <select
                    :if={control.values != []}
                    id={control_id(component, control)}
                    name="option"
                    value={selected_index(@previews, component, control)}
                  >
                    <option :for={{value, index} <- Enum.with_index(control.values)} value={index}>
                      {value}
                    </option>
                  </select>
                </form>
                <div
                  :if={Enum.any?(component.fallback.controls, &(&1.values != []))}
                  class="component-preview"
                  data-component-preview={component.id}
                >
                  {render_preview(component, Map.get(@previews, component.id, %{}))}
                </div>
              </div>
            </li>
          </ul>
        </section>
      </div>
    </div>
    """
  end

  attr :catalog, :map, required: true
  attr :component_path, :any, required: true

  def overview(assigns) do
    assigns = assign(assigns, :tier_groups, tier_groups(assigns.catalog.components))

    ~H"""
    <div class="book-component-overview">
      <p :if={@catalog.components == []} class="components-empty">
        No components are listed for this Book. Add components to the Book's components list to browse them here.
      </p>
      <section
        :for={{tier, label, sections} <- @tier_groups}
        class="book-overview-collection"
        data-tier={tier}
        aria-labelledby={"book-overview-tier-#{tier}"}
      >
        <h2 id={"book-overview-tier-#{tier}"} class="group-label">{label}</h2>
        <section :for={{section, entries} <- sections} class="book-overview-section">
          <h3 :if={component_section_heading?(section, entries)}>{section}</h3>
          <ul>
            <li :for={component <- entries}>
              <.component_name component={component} path={@component_path.(component)} />
            </li>
          </ul>
        </section>
      </section>
    </div>
    """
  end

  attr :component, :map, required: true
  attr :path, :string, default: nil
  attr :current, :boolean, default: false
  attr :show_platform, :boolean, default: false

  defp component_name(assigns) do
    ~H"""
    <.link :if={@path} class="component-name" patch={@path} aria-current={if @current, do: "page"}>
      {component_label(@component)}
      <.platform_icon
        :if={@show_platform && platform_icon_name(@component)}
        platform={platform_icon_name(@component)}
      />
    </.link>
    <span :if={!@path} class="component-name">
      {component_label(@component)}
      <.platform_icon
        :if={@show_platform && platform_icon_name(@component)}
        platform={platform_icon_name(@component)}
      />
    </span>
    """
  end

  @doc false
  def platform_icon_name(%{story: %{platform: platform}}), do: platform_icon_name(platform)
  def platform_icon_name(platform) when platform in [:mobile, :desktop, :web], do: platform
  def platform_icon_name(_platform), do: nil

  @doc false
  def platform_icon_for(platforms) do
    case platforms |> Enum.reject(&is_nil/1) |> Enum.uniq() do
      [platform] -> platform_icon_name(platform)
      _ -> nil
    end
  end

  @doc false
  def platform_icon_label(:mobile), do: "Mobile app"
  def platform_icon_label(:desktop), do: "Desktop app"
  def platform_icon_label(:web), do: "Web app"

  attr :platform, :atom, required: true

  def platform_icon(assigns) do
    ~H"""
    <span class="platform-icon" data-platform={@platform}>
      <svg viewBox="0 0 16 16" width="16" height="16" aria-hidden="true" focusable="false">
        <%= case @platform do %>
          <% :mobile -> %>
            <rect x="4.5" y="1.5" width="7" height="13" rx="1.5" />
            <path d="M7 12.5h2" />
          <% :desktop -> %>
            <rect x="1.5" y="3.5" width="13" height="8" rx="1" />
            <path d="M5 13.5h6" />
          <% :web -> %>
            <circle cx="8" cy="8" r="6" />
            <path d="M2 8h12M8 2c2 2 2 10 0 12M8 2c-2 2-2 10 0 12" />
        <% end %>
      </svg>
      <span class="visually-hidden">{platform_icon_label(@platform)}</span>
    </span>
    """
  end

  @doc false
  def platform_name(platform) when platform in [:mobile, :desktop, :web],
    do: platform |> Atom.to_string() |> String.capitalize()

  def platform_name(_platform), do: nil

  @doc false
  def platform_names(platforms) do
    order = Fablebook.Story.platforms()

    case platforms
         |> Enum.reject(&is_nil/1)
         |> Enum.uniq()
         |> Enum.sort_by(&platform_rank(&1, order)) do
      [] -> nil
      platforms -> platforms |> Enum.map_join(" + ", &platform_name/1)
    end
  end

  defp platform_rank(platform, order), do: Enum.find_index(order, &(&1 == platform)) || 0

  defp tier_groups(components) do
    Enum.flat_map(@tiers, fn {tier, label} ->
      entries = Enum.filter(components, &(&1.tier == tier))

      sections = section_groups(entries)

      if sections == [], do: [], else: [{tier, label, sections}]
    end)
  end

  defp component_section_heading?(section, [entry]) do
    String.downcase(section) != String.downcase(component_label(entry))
  end

  defp component_section_heading?(_section, _entries), do: true

  defp section_groups(entries) do
    {order, grouped} =
      Enum.reduce(entries, {[], %{}}, fn entry, {order, grouped} ->
        section = entry_section(entry)

        if Map.has_key?(grouped, section) do
          {order, Map.update!(grouped, section, &[entry | &1])}
        else
          {[section | order], Map.put(grouped, section, [entry])}
        end
      end)

    order
    |> Enum.reverse()
    |> Enum.map(fn section -> {section, grouped |> Map.fetch!(section) |> Enum.reverse()} end)
  end

  @doc false
  def entry_section(%{story: %{section: section}}) when is_binary(section) and section != "",
    do: section

  def entry_section(%{section: section}), do: section

  @doc false
  def component_label(%{id: id}) do
    id
    |> String.replace_suffix("_screen", "")
    |> humanize()
  end

  defp humanize(id) do
    id
    |> String.replace("_", " ")
    |> String.capitalize()
  end

  defp needs_story?(%{story: nil, candidates: candidates}) do
    Enum.any?(candidates, &(&1.source == :none))
  end

  defp needs_story?(_component), do: false

  defp control_id(component, control),
    do: "component-#{control_token(component, control)}"

  defp form_id(component, control),
    do: "component-preview-form-#{control_token(component, control)}"

  defp control_token(component, control) do
    {component.id, Atom.to_string(control.name)}
    |> :erlang.term_to_binary()
    |> Base.url_encode64(padding: false)
  end

  defp selected_index(previews, component, control) do
    selected =
      previews
      |> Map.get(component.id, %{})
      |> Map.get(control.name, List.first(control.values))

    Enum.find_index(control.values, &(&1 === selected)) || 0
  end

  defp render_preview(
         %{module: module, function: function, fallback: %{controls: controls}},
         selected
       ) do
    attrs =
      Enum.reduce(controls, %{}, fn control, acc ->
        if control.values == [] do
          acc
        else
          value = Map.get(selected, control.name, List.first(control.values))
          Map.put(acc, control.name, value)
        end
      end)

    apply(module, function, [attrs])
  rescue
    _ -> nil
  catch
    _, _ -> nil
  end

  defp candidate_value(%{value: value}) when is_binary(value), do: value
  defp candidate_value(%{value: value}), do: inspect(value)
end
