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
end
