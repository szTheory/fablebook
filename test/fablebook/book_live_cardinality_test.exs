defmodule Fablebook.BookLiveCardinalityTest do
  @moduledoc false

  use ExUnit.Case, async: false

  import Phoenix.Component, only: [assign: 3]

  alias Fablebook.BookLive
  alias Fablebook.BookLiveCardinalityTest.ManyJourneysBook
  alias Fablebook.CanonFixtures
  alias Fablebook.CatalogFixtures.EmptyBook
  alias Phoenix.HTML.Safe

  @book_base "http://localhost/admin/dev/fablebook"
  @structures [".catalog-sidebar", ".book-overview-collection"]
  @current ~s(aside.catalog-sidebar [aria-current="page"])

  setup_all do
    provision_canon("test/fixtures/tmp_canon_journey", [
      {"dispatcher-recovery", "Dispatcher recovery"}
    ])

    provision_canon("test/fixtures/tmp_canon_many", [
      {"dispatcher-recovery", "Zeta recovery"},
      {"second-recovery", "Alpha recovery"},
      {"third-recovery", "Mu recovery"}
    ])

    on_exit(fn ->
      File.rm_rf("test/fixtures/tmp_canon_journey")
      File.rm_rf("test/fixtures/tmp_canon_many")
    end)

    :ok
  end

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
    assert count(doc, ".journey-list") == 0
    assert count(doc, ".journey-link") == 0
    assert count(doc, ".book-overview-journey") == 0
    assert count(doc, ".scenario-link") == 0
    assert count(doc, @current) == 1
    assert_structures(doc)
  end

  test "the empty catalog renders the documented empty state" do
    doc = render_live_state(%{"book" => EmptyBook}, :catalog, %{}, @book_base)

    assert text(doc, ".empty-state") =~ "No Scenarios in this Book yet."
  end

  test "one canon Journey renders one journey link and one overview card" do
    doc =
      render_live_state(
        %{"book" => CanonFixtures.Book},
        :book,
        %{"book_id" => "canon_fixture", "view" => "overview"},
        "#{@book_base}/book/canon_fixture?view=overview"
      )

    assert count(doc, ".journey-list") == 1
    assert count(doc, ".journey-link") == 1
    assert count(doc, ".book-overview-journey") == 1
    assert count(doc, ".scenario-link") == 0
    assert count(doc, @current) == 1
    assert_structures(doc)
  end

  test "many canon Journeys render one link and one overview card each" do
    doc =
      render_live_state(
        %{"book" => ManyJourneysBook},
        :book,
        %{"book_id" => "many_journeys_fixture", "view" => "overview"},
        "#{@book_base}/book/many_journeys_fixture?view=overview"
      )

    assert count(doc, ".journey-list") == 1
    assert count(doc, ".journey-link") == 3
    assert count(doc, ".book-overview-journey") == 3
    assert count(doc, @current) == 1
    assert_structures(doc)
  end

  test "the Journeys listing sorts cards by title, not by id" do
    doc =
      render_live_state(
        %{"book" => ManyJourneysBook},
        :book,
        %{"book_id" => "many_journeys_fixture", "view" => "journeys"},
        "#{@book_base}/book/many_journeys_fixture?view=journeys"
      )

    assert count(doc, ".journey-entry-card") == 3

    assert doc
           |> LazyHTML.query(".journey-entry-title a")
           |> LazyHTML.attribute("href") ==
             [
               "/admin/dev/fablebook/book/many_journeys_fixture/journeys/second-recovery",
               "/admin/dev/fablebook/book/many_journeys_fixture/journeys/third-recovery",
               "/admin/dev/fablebook/book/many_journeys_fixture/journeys/dispatcher-recovery"
             ]
  end

  test "the canon detail shows exactly one current cue" do
    doc =
      render_live_state(
        %{"book" => CanonFixtures.Book},
        :journey_detail,
        %{"book_id" => "canon_fixture", "journey_id" => "dispatcher-recovery"},
        "#{@book_base}/book/canon_fixture/journeys/dispatcher-recovery"
      )

    assert count(doc, ~s(.journey-link[aria-current="page"])) == 1
    assert count(doc, @current) == 1
  end

  test "a direct detail URL for a canon-less Book renders the unavailable state" do
    doc =
      render_live_state(
        %{"book" => CanonFixtures.CanonlessBook},
        :journey_detail,
        %{"book_id" => "canonless_fixture", "journey_id" => "missing"},
        "#{@book_base}/book/canonless_fixture/journeys/missing"
      )

    assert text(doc, ".unavailable-state") =~ "Screen unavailable"
  end

  defp provision_canon(dir, journeys) do
    File.rm_rf!(dir)
    File.mkdir_p!(dir)
    File.cp_r!("test/fixtures/canon/brand", Path.join(dir, "brand"))
    File.cp_r!("test/fixtures/canon/product", Path.join(dir, "product"))
    File.cp!("test/fixtures/canon/provenance.json", Path.join(dir, "provenance.json"))
    File.mkdir_p!(Path.join([dir, "product", "journeys"]))

    for {id, title} <- journeys do
      File.write!(
        Path.join([dir, "product", "journeys", id <> ".md"]),
        journey_md(id, title)
      )
    end
  end

  defp journey_md(id, title) do
    """
    ---
    kind: journey
    id: #{id}
    status: proposal
    owner: "Fablebook"
    reviewed: "2026-12-20"
    title: "#{title}"
    job: "job-dispatcher"
    provenance: ["persona-dispatcher"]
    steps:
      - title: "Fixture step"
        scenario: "journey_fixture/fixture_step"
    ---
    A fixture journey for cardinality coverage.
    """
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

defmodule Fablebook.BookLiveCardinalityTest.ManyJourneysBook do
  @moduledoc false

  def __fablebook_book__ do
    %{
      id: "many_journeys_fixture",
      title: "Many journeys fixture",
      description: "Three canon journeys sharing one Scenario.",
      path: "/admin/dev/fablebook",
      story_modules: [Fablebook.BookLiveCardinalityTest.ManyJourneysBook.JourneyFixture],
      canon: [
        brand: "test/fixtures/tmp_canon_many/brand",
        product: "test/fixtures/tmp_canon_many/product"
      ]
    }
  end
end

defmodule Fablebook.BookLiveCardinalityTest.ManyJourneysBook.JourneyFixture do
  @moduledoc false

  alias Fablebook.CanonFixtures.JourneySubject

  use Fablebook.Story,
    subject: &JourneySubject.render/1,
    tier: :primitive

  @scenario title: "Fixture step",
            desc: "The fixture journey's one resolvable Scenario.",
            persona: "persona-dispatcher",
            job: "job-dispatcher"
  def fixture_step, do: %{attrs: %{label: "Fixture step"}}
end
