defmodule OperatorHost.JourneyCatalogTest do
  use ExUnit.Case, async: false
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint OperatorHost.Endpoint
  @root "/admin/dev/fablebook"
  @book_path "/admin/dev/fablebook/book/operator"

  test "the Story route renders its Available states and no steps" do
    {:ok, view, _html} = build_conn() |> get(@root) |> live()

    journey_path = "#{@book_path}/journey/dispatcher_recovery"
    render_patch(view, journey_path)
    journey_html = render(view)

    assert journey_html =~ "<h1>Dispatcher recovery</h1>"
    assert journey_html =~ ~s(<h2 id="journey-scenarios-heading">Available states</h2>)
    refute journey_html =~ ~s(id="journey-step-)
    refute journey_html =~ "Screen preview not available."
    sidebar = LazyHTML.query(LazyHTML.from_document(journey_html), ".journey-navigation")

    assert Enum.empty?(LazyHTML.query(sidebar, ".journey-step-link"))
    assert Enum.empty?(LazyHTML.query(sidebar, ".journey-step-links"))
    assert [journey_href] = LazyHTML.attribute(LazyHTML.query(sidebar, ".journey-link"), "href")
    assert String.ends_with?(journey_href, "/journeys/dispatcher-recovery")

    for scenario_id <- ["failed_shipment", "bulk_reassignment"] do
      assert journey_html =~
               ~s(href="#{@book_path}/journey/dispatcher_recovery?scenario=#{scenario_id}")
    end

    assert journey_html =~ "A failed shipment"
    assert journey_html =~ "Twelve shipments reassigned"
  end

  test "the canon Journey detail renders five real steps from canon data" do
    body = get(build_conn(), "#{@book_path}/journeys/dispatcher-recovery") |> html_response(200)

    assert body =~ "<h1>Dispatcher recovery</h1>"
    refute body =~ "platform-marker"
    refute body =~ "Job: Run the dispatch day"
    assert body =~ "A driver reports a failed stop so the dispatcher can reassign the shipment."
    refute body =~ "proposal"
    refute body =~ "assumed"

    doc = LazyHTML.from_fragment(body)

    assert LazyHTML.query(doc, ".breadcrumbs a") |> LazyHTML.text() |> String.trim() == "Journeys"

    assert Enum.empty?(LazyHTML.query(doc, ".journey-view > header .journey-persona"))

    actors = LazyHTML.query(doc, ".journey-step-details .journey-persona")

    assert Enum.uniq(LazyHTML.attribute(actors, "href")) == [
             "#{@book_path}?view=personas#canon-persona-driver",
             "#{@book_path}?view=personas#canon-persona-dispatcher"
           ]

    assert Enum.map(LazyHTML.query(actors, ".journey-persona-name"), &LazyHTML.text/1) ==
             ["Driver", "Driver", "Dispatcher", "Dispatcher", "Dispatcher"]

    index_actors = LazyHTML.query(doc, ".journey-step-index .journey-persona")

    assert Enum.map(LazyHTML.query(index_actors, ".journey-persona-name"), &LazyHTML.text/1) == [
             "Driver",
             "Dispatcher"
           ]

    assert Enum.map(index_actors, fn actor ->
             LazyHTML.attribute(LazyHTML.query(actor, ".device-icons svg"), "data-device")
           end) == [["phone"], ["tablet", "laptop"]]

    groups = LazyHTML.query(doc, ".journey-step-group")
    assert Enum.map(groups, &Enum.count(LazyHTML.query(&1, "a"))) == [2, 3]
    assert Enum.count(LazyHTML.query(doc, ".journey-step-actors .job-avatar svg")) == 2

    for section <- [".journey-step-index", ".journey-step-details"] do
      assert Enum.empty?(LazyHTML.query(doc, section <> " .journey-step-title .device-icons"))
      assert Enum.count(LazyHTML.query(doc, section <> " .journey-step-symbol")) == 2

      assert Enum.map(LazyHTML.query(doc, section <> " .journey-step-outcome"), &LazyHTML.text/1) ==
               ["Failed", "Reassigned"]
    end

    assert Enum.empty?(LazyHTML.query(doc, ".journey-step-index a a"))

    headings = LazyHTML.query(doc, "h3[id^=journey-step]")

    assert LazyHTML.attribute(headings, "id") ==
             Enum.map(1..5, &"journey-step-#{&1}")

    assert LazyHTML.attribute(headings, "tabindex") == List.duplicate("-1", 5)
    assert LazyHTML.attribute(LazyHTML.query(headings, "a"), "href") ==
             Enum.map(1..5, &"#journey-step-#{&1}")

    index_titles =
      LazyHTML.query(doc, ".journey-step-index .journey-step-title")
      |> Enum.map(&String.trim(LazyHTML.text(&1)))

    assert index_titles ==
             Enum.map(LazyHTML.query(headings, ".journey-step-title"), &LazyHTML.text/1)

    personas = get(build_conn(), "#{@book_path}?view=personas") |> html_response(200)
    tasks = LazyHTML.from_document(personas) |> LazyHTML.query(".persona-tasks a")

    labels =
      Map.new(tasks, fn task ->
        [href] = LazyHTML.attribute(task, "href")
        {URI.decode_query(URI.parse(href).query)["scenario"], String.trim(LazyHTML.text(task))}
      end)

    assert Enum.take(index_titles, 4) ==
             Enum.map(
               ~w(driver_next_stop driver_failed_stop board_failed_shipment board_bulk_selected),
               &Map.fetch!(labels, &1)
             )

    assert Enum.count(LazyHTML.query(doc, ".journey-step")) == 5
    assert Enum.count(LazyHTML.query(doc, ".journey-step-index a")) == 5
    assert Enum.count(LazyHTML.query(doc, ".journey-step-gap")) == 0
    refute body =~ "Four one-tap reasons for a stop that did not complete."
    assert Enum.count(LazyHTML.query(doc, ".journey-step-description")) == 5
    assert Enum.empty?(LazyHTML.query(doc, ".journey-step-action"))

    refute body =~ "End of journey."

    frame_srcs = doc |> LazyHTML.query(".journey-step-frame") |> LazyHTML.attribute("src")
    assert length(frame_srcs) == 5

    for scenario_id <- ~w(driver_next_stop driver_failed_stop board_failed_shipment
                          board_bulk_selected board_bulk_done) do
      assert Enum.any?(frame_srcs, &String.contains?(&1, scenario_id))
    end
  end

  test "the Journeys listing renders a canon card linking to the detail" do
    body = get(build_conn(), "#{@book_path}?view=journeys") |> html_response(200)

    assert body =~ ~s(<h1 id="book-overview-journeys-heading">Journeys</h1>)
    assert body =~ "A job shown end to end as an ordered set of Scenarios."
    refute body =~ "proposal"
    refute body =~ "assumed"

    doc = LazyHTML.from_fragment(body)

    assert Enum.count(LazyHTML.query(doc, ".journey-entry-list .journey-entry-card")) == 1

    assert LazyHTML.attribute(LazyHTML.query(doc, ".journey-entry-title a"), "href") ==
             ["#{@book_path}/journeys/dispatcher-recovery"]

    steps = LazyHTML.query(doc, ".journey-entry-card .journey-step-index a")

    assert LazyHTML.attribute(steps, "href") ==
             Enum.map(1..5, &"#{@book_path}/journeys/dispatcher-recovery#journey-step-#{&1}")

    assert Enum.count(LazyHTML.query(doc, ".journey-step-actors .job-avatar svg")) == 2
    refute body =~ "5 steps"

    assert LazyHTML.query(doc, ".journey-entry-description") |> LazyHTML.text() =~
             "A driver reports a failed stop"
  end

  test "the sidebar renders a childless canon Journeys group above Screens" do
    body = get(build_conn(), @root) |> html_response(200)

    assert index(body, ~s(id="journeys-heading")) < index(body, ">Screens</h2>")

    doc = LazyHTML.from_fragment(body)

    assert LazyHTML.attribute(LazyHTML.query(doc, ".journey-list .journey-link"), "href") ==
             ["#{@book_path}/journeys/dispatcher-recovery"]

    assert Enum.count(LazyHTML.query(doc, ".journey-list .scenario-groups")) == 0
    assert Enum.count(LazyHTML.query(doc, ".journey-list .scenario-link")) == 0
  end

  test "the canon detail marks the open journey as current in the sidebar" do
    body = get(build_conn(), "#{@book_path}/journeys/dispatcher-recovery") |> html_response(200)

    doc = LazyHTML.from_fragment(body)
    current = LazyHTML.query(doc, ~s(.journey-link[aria-current="page"]))

    assert Enum.count(current) == 1

    assert LazyHTML.attribute(current, "href") ==
             ["#{@book_path}/journeys/dispatcher-recovery"]
  end

  defp index(html, marker) do
    case :binary.match(html, marker) do
      {position, _length} -> position
      :nomatch -> flunk("expected #{inspect(marker)} in the rendered page")
    end
  end
end
