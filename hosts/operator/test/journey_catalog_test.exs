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
end
