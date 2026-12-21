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

defmodule Fablebook.CatalogCitationFixtures.BrokenBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "broken_fixture",
      title: "Broken fixture",
      description: "A canon-backed Book that cites a persona absent from the canon.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogCitationFixtures.BrokenBook.BrokenStory],
      canon: [
        brand: "test/fixtures/canon/brand",
        product: "test/fixtures/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.BrokenBook.BrokenStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :screen

  @scenario title: "Broken",
            desc: "A Screen Scenario citing a persona absent from the canon.",
            persona: "persona-missing",
            job: "job-dispatcher"
  def broken, do: %{attrs: %{label: "Broken"}}
end

defmodule Fablebook.CatalogCitationFixtures.MissingBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "missing_fixture",
      title: "Missing fixture",
      description: "A canon-backed Book with an uncited Screen Scenario.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogCitationFixtures.MissingBook.MissingStory],
      canon: [
        brand: "test/fixtures/canon/brand",
        product: "test/fixtures/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.MissingBook.MissingStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :screen

  @scenario title: "Missing", desc: "A Screen Scenario with no persona or job citation."
  def missing, do: %{attrs: %{label: "Missing"}}
end

defmodule Fablebook.CatalogCitationFixtures.WaivedBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "waived_fixture",
      title: "Waived fixture",
      description: "A canon-backed Book whose uncited Screen Scenario is waived.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogCitationFixtures.WaivedBook.WaivedStory],
      canon: [
        brand: "test/fixtures/canon/brand",
        product: "test/fixtures/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.WaivedBook.WaivedStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :screen

  @scenario title: "Waived",
            desc: "A control fixture that is not product content.",
            waiver: %{reason: "A control fixture, not product content."}
  def waived, do: %{attrs: %{label: "Waived"}}
end

defmodule Fablebook.CatalogCitationFixtures.StoryWaivedBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "story_waived_fixture",
      title: "Story-waived fixture",
      description: "A canon-backed Book with a Story waiver and an uncited Screen Scenario.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogCitationFixtures.StoryWaivedBook.StoryWaivedStory],
      canon: [
        brand: "test/fixtures/canon/brand",
        product: "test/fixtures/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.StoryWaivedBook.StoryWaivedStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :screen,
    waiver: %{reason: "A Story waiver does not suppress a missing citation."}

  @scenario title: "Story waived", desc: "A Story waiver cannot suppress this finding."
  def story_waived, do: %{attrs: %{label: "Story waived"}}
end

defmodule Fablebook.CatalogCitationFixtures.CanonlessBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "canonless_citation_fixture",
      title: "Canonless citation fixture",
      description: "A Book with no canon and an uncited Screen Scenario.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogCitationFixtures.CanonlessBook.CanonlessStory]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.CanonlessBook.CanonlessStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :screen

  @scenario title: "Canonless", desc: "A Screen Scenario in a Book with no canon."
  def canonless, do: %{attrs: %{label: "Canonless"}}
end

defmodule Fablebook.CatalogCitationFixtures.PatternTwinBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "pattern_twin_fixture",
      title: "Pattern and twin fixture",
      description: "A canon-backed Book with an uncited Pattern Story and an ignored twin.",
      path: "/admin/dev/fablebook",
      story_modules: [
        Fablebook.CatalogCitationFixtures.PatternTwinBook.PatternStory,
        Fablebook.CatalogCitationFixtures.PatternTwinBook.TwinStory
      ],
      canon: [
        brand: "test/fixtures/canon/brand",
        product: "test/fixtures/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.PatternTwinBook.PatternStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :pattern

  @scenario title: "Pattern", desc: "A Pattern Scenario is exempt from citation enforcement."
  def pattern, do: %{attrs: %{label: "Pattern"}}
end

defmodule Fablebook.CatalogCitationFixtures.PatternTwinBook.TwinStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story, subject: &Subject.render/1, tier: :screen

  @scenario title: "Twin",
            desc: "A Screen Scenario whose twin is absent from the canon.",
            persona: "persona-dispatcher",
            job: "job-dispatcher",
            twin: "fr-dispatch"
  def twin, do: %{attrs: %{label: "Twin"}}
end

defmodule Fablebook.CatalogCitationFixtures.NoPersonaBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "no_persona_fixture",
      title: "No-persona fixture",
      description: "A Book whose canon copy has no persona.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogCitationFixtures.NoPersonaBook.NoPersonaStory],
      canon: [
        brand: "_build/catalog_no_persona/canon/brand",
        product: "_build/catalog_no_persona/canon/product"
      ]
    }
  end
end

defmodule Fablebook.CatalogCitationFixtures.NoPersonaBook.NoPersonaStory do
  @moduledoc false

  alias Fablebook.CatalogCitationFixtures.Subject

  use Fablebook.Story,
    subject: &Subject.render/1,
    tier: :screen,
    section: "Fixture",
    state_classes: [:happy]

  @scenario title: "No persona",
            desc: "A Screen Scenario that can only cite the job while the canon has no persona.",
            job: "job-dispatcher",
            state: :happy
  def no_persona, do: %{attrs: %{label: "No persona"}}
end
