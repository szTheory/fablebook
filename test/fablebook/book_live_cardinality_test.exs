defmodule Fablebook.BookLiveCardinalityTest do
  @moduledoc false

  use ExUnit.Case, async: true

  import Phoenix.Component, only: [assign: 3]

  alias Fablebook.BookLive
  alias Fablebook.CatalogFixtures.{EmptyBook, ExplicitBook, ManyBook}
  alias Phoenix.HTML.Safe

  @book_base "http://localhost/admin/dev/fablebook"
  @structures [".catalog-sidebar", ".journey-list", ".book-overview-collection"]
  @current ~s(aside.catalog-sidebar [aria-current="page"])

  test "a host with no Book renders the documented empty state and no selection cue" do
    doc = render_live_state(%{}, :catalog, %{}, "http://localhost/")

    assert text(doc, ".empty-state") =~ "No Book is available"
    assert count(doc, @current) == 0
  end

  test "zero Journeys and Scenarios render the same structures with one Book cue" do
    doc =
      render_live_state(
        %{"book" => EmptyBook},
        :book,
        %{"book_id" => "empty_fixture", "view" => "overview"},
        "#{@book_base}/book/empty_fixture?view=overview"
      )

    assert text(doc, ".book-overview-empty") =~ "No Journeys are listed for this Book."
    assert count(doc, ".journey-link") == 0
    assert count(doc, ".scenario-link") == 0
    assert count(doc, @current) == 1
    assert_structures(doc)
  end

  test "the empty catalog renders the documented empty state" do
    doc = render_live_state(%{"book" => EmptyBook}, :catalog, %{}, @book_base)

    assert text(doc, ".empty-state") =~ "No Scenarios in this Book yet."
  end

  test "one Journey and one Scenario render the same structures with one Book cue" do
    doc =
      render_live_state(
        %{"book" => ExplicitBook},
        :book,
        %{"book_id" => "explicit_fixture", "view" => "overview"},
        "#{@book_base}/book/explicit_fixture?view=overview"
      )

    assert count(doc, ".journey-link") == 1
    assert count(doc, ".scenario-link") == 1
    assert count(doc, ".book-overview-journey") == 1
    assert count(doc, @current) == 1
    assert_structures(doc)
  end

  test "many Journeys and Scenarios render the same structures with one Book cue" do
    doc =
      render_live_state(
        %{"book" => ManyBook},
        :book,
        %{"book_id" => "many_fixture", "view" => "overview"},
        "#{@book_base}/book/many_fixture?view=overview"
      )

    assert count(doc, ".journey-link") == 3
    assert count(doc, ".scenario-link") == 9
    assert count(doc, ".book-overview-journey") == 3
    assert count(doc, @current) == 1
    assert_structures(doc)
  end

  test "a selected Journey shows exactly one current cue" do
    doc =
      render_live_state(
        %{"book" => ExplicitBook},
        :journey,
        %{"book_id" => "explicit_fixture", "story_id" => "first"},
        "#{@book_base}/book/explicit_fixture/journey/first"
      )

    assert count(doc, ~s(.journey-link[aria-current="page"])) == 1
    assert count(doc, @current) == 1
  end

  test "a selected Scenario shows exactly one current cue" do
    doc =
      render_live_state(
        %{"book" => ExplicitBook},
        :book,
        %{"book_id" => "explicit_fixture", "scenario" => "default"},
        "#{@book_base}/book/explicit_fixture?scenario=default"
      )

    assert count(doc, ~s(.scenario-link[aria-current="page"])) == 1
    assert count(doc, @current) == 1
  end

  defp render_live_state(session, action, params, uri) do
    {:ok, socket} = BookLive.mount(%{}, session, %Phoenix.LiveView.Socket{})
    socket = assign(socket, :live_action, action)
    {:noreply, socket} = BookLive.handle_params(params, uri, socket)

    socket.assigns
    |> BookLive.render()
    |> Safe.to_iodata()
    |> IO.iodata_to_binary()
    |> LazyHTML.from_fragment()
  end

  defp assert_structures(doc) do
    for selector <- @structures do
      assert count(doc, selector) == 1, "expected one #{selector}"
    end
  end

  defp count(doc, selector), do: doc |> LazyHTML.query(selector) |> Enum.count()

  defp text(doc, selector), do: doc |> LazyHTML.query(selector) |> LazyHTML.text()
end
