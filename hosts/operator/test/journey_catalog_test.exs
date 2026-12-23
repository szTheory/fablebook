defmodule OperatorHost.JourneyCatalogTest do
  use ExUnit.Case, async: false
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint OperatorHost.Endpoint
  @root "/admin/dev/fablebook"
  @book_path "/admin/dev/fablebook/book/operator"

  test "the Story-route Journey preview keeps five steps and two frames" do
    {:ok, view, _html} = build_conn() |> get(@root) |> live()

    journey_path = "#{@book_path}/journey/dispatcher_recovery"
    render_patch(view, journey_path)
    journey_html = render(view)
    assert journey_html =~ ~s(id="journey-step-1")
    assert journey_html =~ ~s(id="journey-step-5")
    refute has_element?(view, ~s{a.journey-link[aria-current="page"] + ul.scenario-groups})

    step_ids =
      Regex.scan(~r/<li id="(journey-step-\d+)"/, journey_html, capture: :all_but_first)
      |> List.flatten()

    assert step_ids == Enum.map(1..5, &"journey-step-#{&1}")
    assert length(Regex.scan(~r/class="journey-step-frame"/, journey_html)) == 2
    assert length(Regex.scan(~r/class="journey-step-gap"/, journey_html)) == 3

    assert has_element?(
             view,
             "#journey-step-1 .journey-step-gap",
             "Screen preview not available."
           )

    assert has_element?(
             view,
             "#journey-step-2 .journey-step-gap",
             "Screen preview not available."
           )

    assert has_element?(
             view,
             "#journey-step-4 .journey-step-gap",
             "Screen preview not available."
           )

    assert has_element?(view, "#journey-step-3 iframe.journey-step-frame[src$=failed_shipment]")
    assert has_element?(view, "#journey-step-5 iframe.journey-step-frame[src$=bulk_reassignment]")

    render_patch(view, "#{journey_path}?scenario=failed_shipment")
    assert render(view) =~ ~s(data-selected-step="journey-step-3")
  end

  test "the canon Journey detail renders five real steps from canon data" do
    body = get(build_conn(), "#{@book_path}/journeys/dispatcher-recovery") |> html_response(200)

    assert body =~ "<h1>Dispatcher recovery</h1>"
    assert body =~ "Job: Run the dispatch day · Started by: Drivers"
    assert body =~ "A driver reports a failed stop so the dispatcher can reassign the shipment."
    assert body =~ ~s(data-status="proposal")
    assert body =~ "Entries marked proposal or assumed await a person's confirmation."

    doc = LazyHTML.from_fragment(body)

    headings = LazyHTML.query(doc, "h3[id^=journey-step]")

    assert LazyHTML.attribute(headings, "id") ==
             Enum.map(1..5, &"journey-step-#{&1}")

    assert LazyHTML.attribute(headings, "tabindex") == List.duplicate("-1", 5)
    assert Enum.count(LazyHTML.query(doc, ".journey-step")) == 5
    assert Enum.count(LazyHTML.query(doc, ".journey-step-index a")) == 5
    assert Enum.count(LazyHTML.query(doc, ".journey-step-gap")) == 0
    assert Enum.count(LazyHTML.query(doc, ".journey-step-scenario-link")) == 5

    for {href, label} <- [
          {"#journey-step-2", "Report a problem"},
          {"#journey-step-3", "Nobody was there"},
          {"#journey-step-4", "Reassign"},
          {"#journey-step-5", "Reassign"}
        ] do
      link = LazyHTML.query(doc, ~s(.journey-step-action[href="#{href}"]))
      assert link |> LazyHTML.text() |> String.trim() == label
    end

    terminal = LazyHTML.query(doc, ".journey-step-terminal")
    assert terminal |> LazyHTML.text() |> String.trim() == "End of journey."
    assert Enum.count(terminal) == 1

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
    assert body =~ "Entries marked proposal or assumed await a person's confirmation."

    doc = LazyHTML.from_fragment(body)

    assert Enum.count(LazyHTML.query(doc, ".journey-entry-list .journey-entry-card")) == 1

    assert LazyHTML.attribute(LazyHTML.query(doc, ".journey-entry-title a"), "href") ==
             ["#{@book_path}/journeys/dispatcher-recovery"]

    assert LazyHTML.query(doc, ".journey-entry-meta") |> LazyHTML.text() =~
             "Job: Run the dispatch day · 5 steps"

    assert LazyHTML.query(doc, ".journey-status") |> LazyHTML.text() |> String.trim() ==
             "proposal"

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
