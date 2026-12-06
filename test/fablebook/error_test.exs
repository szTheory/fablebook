defmodule Fablebook.CatalogErrorFixtures.InvalidSubjectBook do
  def __fablebook_book__ do
    %{
      id: "invalid_subject",
      title: "Invalid subject",
      description: "Fixture",
      path: "/fablebook",
      story_modules: [__MODULE__.Story]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.InvalidSubjectBook.Story do
  def __fablebook_story__ do
    %{id: "story", subject: %{kind: :unsupported}, tier: :primitive, scenarios: []}
  end
end

defmodule Fablebook.CatalogErrorFixtures.InvalidScenarioBook do
  def __fablebook_book__ do
    %{
      id: "invalid_scenario",
      title: "Invalid Scenario",
      description: "Fixture",
      path: "/fablebook",
      story_modules: [__MODULE__.Story]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.InvalidScenarioBook.Story do
  def __fablebook_story__ do
    %{
      id: "story",
      subject: %{
        module: Fablebook.CatalogFixtures.Subjects.First,
        function: :render,
        arity: 1,
        kind: :component
      },
      tier: :primitive,
      scenarios: [%{function: :missing, arity: 0, metadata: %{title: "", desc: ""}}]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.InvalidAttrsBook do
  def __fablebook_book__ do
    %{
      id: "invalid_attrs",
      title: "Invalid attributes",
      description: "Fixture",
      path: "/fablebook",
      story_modules: [],
      components: [
        %{
          id: "bad",
          subject: %{
            module: Fablebook.CatalogFixtures.Subjects.First,
            function: :render,
            arity: 1
          },
          tier: :screen,
          section: "Fixture",
          fallback: :not_a_map
        }
      ]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.MissingStoryBook do
  def __fablebook_book__ do
    %{
      id: "missing_story",
      title: "Missing Story",
      description: "Fixture",
      path: "/fablebook",
      story_modules: [__MODULE__.UnavailableStory]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.SingleBook do
  def __fablebook_book__ do
    %{
      id: "single_fixture",
      title: "Single fixture",
      description: "One Story and one Scenario.",
      path: "/fablebook",
      story_modules: [__MODULE__.OnlyStory]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.SingleBook.OnlyStory do
  alias Fablebook.CatalogFixtures.Subjects.First

  use Fablebook.Story,
    subject: &First.render/1,
    tier: :primitive

  @scenario title: "Only Scenario", desc: "The sole compiled Scenario."
  def only, do: %{id: "only"}
end

defmodule Fablebook.CatalogErrorFixtures.DuplicateScenarioBook do
  def __fablebook_book__ do
    %{
      id: "duplicate_scenario",
      title: "Duplicate Scenario",
      description: "Fixture",
      path: "/fablebook",
      story_modules: [__MODULE__.Story]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.DuplicateScenarioBook.Story do
  def __fablebook_story__ do
    %{
      id: "story",
      subject: %{
        module: Fablebook.CatalogFixtures.Subjects.First,
        function: :render,
        arity: 1,
        kind: :component
      },
      tier: :primitive,
      scenarios: [
        %{function: :only, arity: 0, metadata: %{title: "One", desc: "First identity."}},
        %{function: :only, arity: 0, metadata: %{title: "Two", desc: "Same identity."}}
      ]
    }
  end

  def only, do: %{id: "only"}
end

defmodule Fablebook.CatalogErrorFixtures.ReversedCollisionBook do
  def __fablebook_book__ do
    %{
      id: "reversed_collision",
      title: "Reversed collision",
      description: "Fixture",
      path: "/fablebook",
      story_modules: [__MODULE__.Foo_bar, __MODULE__.FooBar]
    }
  end
end

defmodule Fablebook.CatalogErrorFixtures.ReversedCollisionBook.FooBar do
  alias Fablebook.CatalogFixtures.Subjects.First

  use Fablebook.Story,
    subject: &First.render/1,
    tier: :primitive

  @scenario title: "First", desc: "First source of the colliding ID."
  def show, do: %{id: "first"}
end

# This adversarial name keeps the reversed-order diagnostic fixture's slug collision.
# credo:disable-for-next-line Credo.Check.Readability.ModuleNames
defmodule Fablebook.CatalogErrorFixtures.ReversedCollisionBook.Foo_bar do
  alias Fablebook.CatalogFixtures.Subjects.Second

  use Fablebook.Story,
    subject: &Second.render/1,
    tier: :primitive

  @scenario title: "Second", desc: "Second source of the colliding ID."
  def show, do: %{id: "second"}
end

defmodule Fablebook.CatalogErrorTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Error}
  alias Fablebook.CatalogErrorFixtures
  alias Fablebook.CatalogFixtures

  test "runtime error types remain the documented closed set" do
    assert Error.types() == [
             :story_not_found,
             :scenario_not_found,
             :invalid_scenario,
             :invalid_attrs,
             :render_failed,
             :render_timeout,
             :render_memory_exceeded,
             :cast_failed,
             :state_too_large,
             :invalid_canvas_token,
             :path_rejected,
             :unsupported_subject,
             :canon_invalid,
             :broken_citation,
             :invalid_token_set,
             :evidence_missing,
             :evidence_stale,
             :budget_exceeded,
             :manifest_drift
           ]

    assert %Error{type: :invalid_scenario} = Error.new(:invalid_scenario, "Scenario is invalid")
    assert_raise ArgumentError, fn -> Error.new(:catalog_crashed, "unknown") end
  end

  test "Catalog reports missing Books, malformed declarations, invalid subjects, and collisions as typed errors" do
    assert {:error, %Error{type: :story_not_found}} = Catalog.build(CatalogFixtures.MissingBook)

    assert {:error, %Error{type: :story_not_found}} =
             Catalog.build(CatalogErrorFixtures.MissingStoryBook)

    assert {:error, %Error{type: :invalid_attrs}} = Catalog.build(CatalogFixtures.InvalidBook)

    assert {:error, %Error{type: :unsupported_subject}} =
             Catalog.build(CatalogErrorFixtures.InvalidSubjectBook)

    assert {:error, %Error{type: :invalid_attrs}} =
             Catalog.build(CatalogErrorFixtures.InvalidAttrsBook)

    assert {:error, %Error{type: :invalid_scenario}} =
             Catalog.build(CatalogErrorFixtures.InvalidScenarioBook)

    assert {:error,
            %Error{
              type: :invalid_scenario,
              details: %{kind: :scenario, story_id: "story", id: "only"}
            }} = Catalog.build(CatalogErrorFixtures.DuplicateScenarioBook)

    assert {:error,
            %Error{type: :invalid_scenario, details: %{kind: :story, id: "foo_bar"}} = error} =
             Catalog.build(CatalogFixtures.CollisionBook)

    refute inspect(error.details) =~ "CollisionBook"
  end

  test "empty and valid Books still build deterministic Catalogs" do
    assert {:ok, %{stories: [], pages: [], components: []}} =
             Catalog.build(CatalogFixtures.EmptyBook)

    assert {:ok, %{stories: [single_story]}} =
             Catalog.build(CatalogErrorFixtures.SingleBook)

    assert length(single_story.scenarios) == 1

    assert {:ok, catalog} = Catalog.build(CatalogFixtures.DiscoveredBook)
    assert Enum.map(catalog.stories, & &1.id) == ["journeys/first", "journeys/second"]
    assert {:ok, repeated} = Catalog.build(CatalogFixtures.DiscoveredBook)
    assert repeated == catalog
  end

  test "parallel failures keep independent closed diagnostics" do
    results =
      [CatalogFixtures.CollisionBook, CatalogErrorFixtures.InvalidAttrsBook]
      |> Enum.map(&Task.async(fn -> Catalog.build(&1) end))
      |> Enum.map(&Task.await(&1, :infinity))

    assert [
             {:error, %Error{type: :invalid_scenario, details: %{kind: :story, id: "foo_bar"}}},
             {:error, %Error{type: :invalid_attrs, details: %{kind: :book}}}
           ] = results
  end

  test "duplicate Story diagnostics do not depend on discovery order" do
    assert {:error, original} = Catalog.build(CatalogFixtures.CollisionBook)
    assert {:error, reversed} = Catalog.build(CatalogErrorFixtures.ReversedCollisionBook)
    assert reversed == original
  end
end
