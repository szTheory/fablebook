defmodule Fablebook.CatalogCitationFixtures.Subject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Citation fixture"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogCitationFixtures.CitedBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "cited_fixture",
      title: "Cited fixture",
      description: "A canon-backed Book whose Scenarios cite the fixture canon.",
      path: "/admin/dev/fablebook",
      story_modules: [
        Fablebook.CatalogCitationFixtures.CitedBook.CitedStory,
        Fablebook.CatalogCitationFixtures.CitedBook.CitedStoryTwo
      ],
      canon: [
        brand: "test/fixtures/canon/brand",
        product: "test/fixtures/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.CitedBook.CitedStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :screen,
    section: "Fixture",
    state_classes: [:happy, :one],
    waiver: %{reason: "No single-row fixture case.", states: [:one]}

  @scenario title: "Cited",
            desc: "A Screen Scenario that cites the fixture canon.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            state: :happy
  def cited, do: %{attrs: %{label: "Cited"}}
end

defmodule Fablebook.CatalogCitationFixtures.CitedBook.CitedStoryTwo do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :screen,
    section: "Fixture",
    state_classes: [:happy, :one],
    waiver: %{reason: "No single-row fixture case.", states: [:one]}

  @scenario title: "Cited two",
            desc: "A second Screen Scenario that cites the fixture canon.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            state: :happy
  def cited, do: %{attrs: %{label: "Cited two"}}
end
