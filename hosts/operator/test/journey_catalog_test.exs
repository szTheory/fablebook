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
end
