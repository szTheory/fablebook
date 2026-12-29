defmodule Fablebook.CatalogComponents.Foundations.LookBook do
  @moduledoc false

  use Phoenix.Component

  alias Fablebook.CatalogComponents

  def plates(catalog) do
    stories = Map.new(catalog.stories, &{&1.id, &1})

    scenarios =
      for story <- catalog.stories,
          scenario <- story.scenarios,
          into: %{},
          do: {{scenario.story_id, scenario.id}, scenario}

    for {title, story_id, scenario_id, component} <- Map.get(catalog.book, :look_book, []),
        scenario = scenarios[{story_id, scenario_id}] do
      story = Map.fetch!(stories, story_id)

      %{
        title: title,
        scenario: scenario,
        provenance: provenance(scenario, story, component),
        phone?: match?([{:phone, _, _}], CatalogComponents.story_viewports(story))
      }
    end
  end

  attr :catalog, :map, required: true
  attr :plate_src, :any, required: true

  def look_book(assigns) do
    assigns = assign(assigns, :plates, plates(assigns.catalog))

    ~H"""
    <section class="foundations-section" aria-labelledby="foundations-lookbook">
      <h2 id="foundations-lookbook">Look book</h2>
      <p :if={@plates != []} class="foundations-intro">
        The system in use. Each plate is a real Scenario from this Book.
      </p>
      <p :if={@plates == []} class="foundations-empty">
        No Scenarios are available for the look book.
      </p>
      <ul :if={@plates != []} class="foundations-lookbook">
        <li :for={plate <- @plates}>
          <figure class="foundations-plate">
            <iframe
              class={["foundations-plate-frame", plate.phone? && "is-phone"]}
              loading="lazy"
              title={plate.scenario.title}
              src={@plate_src.(plate.scenario)}
            />
            <figcaption class="foundations-plate-caption">
              <p class="foundations-plate-title">{plate.title}</p>
              <p class="foundations-plate-provenance">{plate.provenance}</p>
            </figcaption>
          </figure>
        </li>
      </ul>
    </section>
    """
  end

  defp provenance(scenario, story, component) do
    [scenario.title, story.section, inspect(component)]
    |> Enum.reject(&is_nil/1)
    |> Enum.join(" · ")
  end
end
