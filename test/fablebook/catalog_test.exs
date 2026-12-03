defmodule Fablebook.CatalogTest do
  use ExUnit.Case, async: true

  alias Fablebook.{Catalog, Error}
  alias Fablebook.CatalogFixtures
  alias Phoenix.HTML.Safe

  test "namespace discovery derives full relative Story IDs and keeps repeated Scenario names distinct" do
    assert {:ok, catalog} = Catalog.build(CatalogFixtures.DiscoveredBook)
    assert Enum.map(catalog.stories, & &1.id) == ["journeys/first", "journeys/second"]

    assert {:ok, first} = Catalog.resolve(catalog, "catalog_fixture", "journeys/first", "default")
    assert first.module == CatalogFixtures.DiscoveredBook.Journeys.First

    assert {:ok, second} =
             Catalog.resolve(catalog, "catalog_fixture", "journeys/second", "default")

    assert second.module == CatalogFixtures.DiscoveredBook.Journeys.Second

    assert {:ok, first_membership} = Catalog.membership(CatalogFixtures.DiscoveredBook)

    assert Map.keys(first_membership) |> Enum.sort() ==
             [CatalogFixtures.DiscoveredBook | Enum.map(catalog.stories, & &1.module)]
             |> Enum.sort()

    assert {:ok, repeated} = Catalog.build(CatalogFixtures.DiscoveredBook)
    assert repeated.stories == catalog.stories
  end

  test "explicit Story module lists include compiled content digests in reload membership" do
    book = CatalogFixtures.ExplicitBook
    story = CatalogFixtures.ExplicitBook.Journeys.First

    assert {:ok, membership} = Catalog.membership(book)
    assert is_binary(membership[book])
    assert byte_size(membership[book]) == 32
    assert is_binary(membership[story])
    assert byte_size(membership[story]) == 32
  end

  test "nested Story IDs use one encoded route segment for Journey and Canvas URLs" do
    {:ok, socket} =
      Fablebook.BookLive.mount(
        %{},
        %{"book" => CatalogFixtures.DiscoveredBook},
        %Phoenix.LiveView.Socket{}
      )

    journey_uri =
      "http://localhost/admin/dev/fablebook/book/catalog_fixture/journey/journeys%2Ffirst"

    {:noreply, journey_socket} =
      Fablebook.BookLive.handle_params(
        %{"book_id" => "catalog_fixture", "story_id" => "journeys/first"},
        journey_uri,
        Phoenix.Component.assign(socket, :live_action, :journey)
      )

    assert journey_socket.assigns.selected_story.id == "journeys/first"

    journey_html =
      journey_socket.assigns
      |> Fablebook.BookLive.render()
      |> Safe.to_iodata()
      |> IO.iodata_to_binary()

    assert journey_html =~
             "href=\"/admin/dev/fablebook/book/catalog_fixture/journey/journeys%2Ffirst\""

    canvas_uri =
      "http://localhost/admin/dev/fablebook/canvas/catalog_fixture/journeys%2Ffirst/default"

    {:noreply, canvas_socket} =
      Fablebook.BookLive.handle_params(
        %{
          "book_id" => "catalog_fixture",
          "story_id" => "journeys/first",
          "scenario_id" => "default"
        },
        canvas_uri,
        Phoenix.Component.assign(socket, :live_action, :canvas)
      )

    assert canvas_socket.assigns.scenario_id == "default"
  end

  test "a normalized Story ID collision identifies every compiled source module" do
    assert {:error, %Error{type: :invalid_scenario, details: %{kind: :story, id: "foo_bar"}}} =
             Catalog.build(CatalogFixtures.CollisionBook)
  end

  test "discovered and explicit Books with no Stories build deterministic empty catalogs" do
    assert {:ok, discovered} = Catalog.build(CatalogFixtures.EmptyBook)
    assert discovered.stories == []

    assert {:ok, explicit} = Catalog.build(CatalogFixtures.ExplicitEmptyBook)
    assert explicit.stories == []
  end

  test "missing and malformed Books use the invalid Book failure" do
    assert {:error, %Error{type: :story_not_found}} =
             Catalog.build(Fablebook.CatalogFixtures.MissingBook)

    assert {:error, %Error{type: :invalid_attrs}} = Catalog.build(CatalogFixtures.InvalidBook)
    assert {:error, %Error{type: :invalid_attrs}} = Catalog.build("not a module")
  end

  test "compiled Story and Scenario declarations retain metadata and source locations" do
    assert {:ok, catalog} = Catalog.build(Fablebook.CatalogTest.MetadataBook)
    story = hd(catalog.stories)
    scenario = hd(story.scenarios)

    assert story.controls == %{density: [:compact, :comfortable]}
    assert story.waiver == %{reason: "Retained as Story declaration metadata."}
    assert %{file: story_file, line: story_line} = story.source
    assert is_binary(story_file)
    assert is_integer(story_line) and story_line > 0

    assert scenario.state == :intl
    assert scenario.tags == ["source-backed", "important"]

    assert scenario.citations == [
             %{kind: :persona, id: "ops-lead"},
             %{kind: :job, id: "JOB-01"},
             %{kind: :job, id: "JOB-02"},
             %{kind: :twin, id: "fr-dispatch"}
           ]

    assert %{file: scenario_file, line: scenario_line} = scenario.source
    assert scenario_file == story_file
    assert is_integer(scenario_line) and scenario_line > story_line

    assert function_exported?(Catalog, :relative_source, 2)
    root = File.cwd!()

    assert {:ok, %{file: "test/fablebook/catalog_test.exs", line: ^story_line}} =
             apply(Catalog, :relative_source, [story, root])

    assert {:ok, %{file: "test/fablebook/catalog_test.exs", line: ^scenario_line}} =
             apply(Catalog, :relative_source, [scenario, root])
  end

  test "source provenance stays the same under distinct compile roots and rejects unsafe paths" do
    assert function_exported?(Catalog, :relative_source, 2)

    root_a = Path.expand("/tmp/catalog-root-a")
    root_b = Path.expand("/tmp/catalog-root-b")
    story_a = %{source: %{file: Path.join(root_a, "lib/demo/story.ex"), line: 7}}
    story_b = %{source: %{file: Path.join(root_b, "lib/demo/story.ex"), line: 7}}

    assert {:ok, %{file: "lib/demo/story.ex", line: 7}} =
             apply(Catalog, :relative_source, [story_a, root_a])

    assert apply(Catalog, :relative_source, [story_a, root_a]) ==
             apply(Catalog, :relative_source, [story_b, root_b])

    for {row, root} <- [
          {%{}, root_a},
          {%{source: %{file: Path.join("/tmp", "outside.ex"), line: 3}}, root_a},
          {%{source: %{file: Path.join(root_a, "../outside.ex"), line: 3}}, root_a},
          {%{source: %{file: "lib/demo/story.ex", line: 3}}, root_a},
          {%{source: %{file: Path.join(root_a, "lib/demo/story.ex"), line: 0}}, root_a}
        ] do
      assert {:error, %Error{type: :evidence_missing} = error} =
               apply(Catalog, :relative_source, [row, root])

      refute error.message =~ root_a
      refute inspect(error.details) =~ root_a
    end
  end
end

defmodule Fablebook.CatalogTest.MetadataSubject do
  @moduledoc false

  use Phoenix.Component

  attr :label, :string, default: "Metadata fixture"
  def render(assigns), do: ~H"<span>{@label}</span>"
end

defmodule Fablebook.CatalogTest.MetadataBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "metadata_fixture",
      title: "Metadata fixture",
      description: "Compiled Story metadata fixture.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.CatalogTest.MetadataBook.AuthoredStory]
    }
  end
end

defmodule Fablebook.CatalogTest.MetadataBook.AuthoredStory do
  @moduledoc false

  use Fablebook.Story,
    subject: &Fablebook.CatalogTest.MetadataSubject.render/1,
    tier: :screen,
    controls: %{density: [:compact, :comfortable]},
    waiver: %{reason: "Retained as Story declaration metadata."}

  @scenario title: "Metadata state",
            desc: "The authored metadata fixture has a stable situation.",
            persona: "ops-lead",
            job: ["JOB-01", "JOB-02"],
            twin: "fr-dispatch",
            state: :intl,
            group: "Metadata",
            tags: ["source-backed", "important"]
  def default, do: %{attrs: %{label: "Metadata fixture"}}
end
