defmodule OperatorHost.DriverAppTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint OperatorHost.Endpoint
  @driver_scenario "/admin/dev/fablebook/canvas/operator/driver_app/driver_next_stop"
  @app_css Path.expand("../priv/static/assets/app.css", __DIR__)

  test "the driver Canvas renders the next stop through the host pipeline" do
    body = get(build_conn(), @driver_scenario) |> html_response(200)

    assert body =~ "data-canvas-document"
    assert length(Regex.scan(~r/class="lx-driver"/, body)) == 1
    assert body =~ ~s(data-screen="stop")
    assert body =~ ~s(data-state="next_stop")
    assert body =~ ~s(data-scheme="light")
    assert body =~ ~s(data-case-id="case-driver-next-stop")
    assert body =~ ~s(data-source-ref="/cases/21")

    assert body =~ "Next stop 7 of 12"
    assert body =~ "Rue de la Gare 4, Lyon"
    assert body =~ "Hand over 3 pallets."
    assert body =~ "Complete stop"
    assert body =~ "Report a problem"
  end

  test "the rendered next-stop fragment carries one heading, the lane and two inert buttons" do
    fragment = render_scenario("driver_next_stop")

    assert length(Regex.scan(~r/<h1\b/, fragment)) == 1
    assert length(Regex.scan(~r/data-stop="[a-z]+"/, fragment)) == 5
    assert length(Regex.scan(~r/<button\b/, fragment)) == 2

    assert fragment =~ ~s(aria-disabled="true")
    assert fragment =~ ~s(tabindex="-1")
    refute fragment =~ ~r/\bstyle\s*=/
    refute fragment =~ ~r/\bphx-[a-z]/
    refute fragment =~ ~r/\bJS\./
  end

  test "the driver CSS section sits before the board block" do
    css = File.read!(@app_css)
    {driver_offset, _} = :binary.match(css, ".lx-driver")
    {board_offset, _} = :binary.match(css, ".lx-board {")

    assert driver_offset < board_offset
  end

  test "the completed stop keeps the address, shows the Delivered chip and advances the lane" do
    fragment = render_scenario("driver_completed")

    assert one_heading?(fragment)
    assert fragment =~ "Stop 7 of 12"
    assert fragment =~ "Rue de la Gare 4, Lyon"
    assert fragment =~ ~s(class="lx-driver-status")
    assert fragment =~ "Delivered"
    assert length(Regex.scan(~r/data-stop="done"/, fragment)) == 1
    assert length(Regex.scan(~r/data-stop="next"/, fragment)) == 1
    assert length(Regex.scan(~r/<button\b/, fragment)) == 0
  end

  test "the empty route says nothing more than the two sentences" do
    fragment = render_scenario("driver_empty")

    assert one_heading?(fragment)
    assert fragment =~ "No stops today."
    assert fragment =~ "Rest well."
    assert length(Regex.scan(~r/<button\b/, fragment)) == 0
    assert length(Regex.scan(~r/data-stop="/, fragment)) == 0
    refute fragment =~ "lx-driver-label"
    refute fragment =~ ~s(role="status")
    refute fragment =~ ~s(role="alert")
    refute fragment =~ "aria-live"
  end

  test "the loading route shows static skeleton bars and five squares, never a spinner" do
    fragment = render_scenario("driver_loading")

    assert fragment =~ ~s(aria-busy="true")
    assert fragment =~ "Loading your stops"
    assert length(Regex.scan(~r/data-bar="address"/, fragment)) == 1
    assert length(Regex.scan(~r/data-bar="instruction"/, fragment)) == 1
    assert length(Regex.scan(~r/data-bar="button"/, fragment)) == 1
    assert length(Regex.scan(~r/data-stop="skeleton"/, fragment)) == 5
    assert length(Regex.scan(~r/<h1\b/, fragment)) == 0
    refute fragment =~ "spinner"
  end

  test "the offline route alerts with the saved-on-phone hint and an inert retry" do
    fragment = render_scenario("driver_offline")

    assert one_heading?(fragment)
    assert fragment =~ ~s(role="alert")
    assert fragment =~ "No signal."
    assert fragment =~ "Your stops are saved on this phone."
    assert fragment =~ "Try again"
    assert fragment =~ ~s(aria-disabled="true")
    refute fragment =~ "lx-driver-label"
    assert length(Regex.scan(~r/<button\b/, fragment)) == 1
  end

  test "the long state renders both German lines and the German action" do
    fragment = render_scenario("driver_long")

    assert one_heading?(fragment)
    assert fragment =~ ~s(data-state="long")
    assert fragment =~ "Zustellfenster überschritten"
    assert fragment =~ "Rückfrage beim Disponenten offen. Bitte anrufen."
    assert fragment =~ "Disponent anrufen"
    assert length(Regex.scan(~r/lang="de"/, fragment)) == 3
  end

  test "the many route shows the position label with no instruction" do
    fragment = render_scenario("driver_many")

    assert one_heading?(fragment)
    assert fragment =~ "Stop 12 of 41"
    assert fragment =~ "Rue de la Gare 4, Lyon"
    refute fragment =~ "lx-driver-instruction"
    assert length(Regex.scan(~r/data-stop="next"/, fragment)) == 1
  end

  test "the boundary stop says nothing in the address position and carries one lane square" do
    fragment = render_scenario("driver_boundary")

    assert one_heading?(fragment)
    assert fragment =~ "Stop 41 of 41"
    assert fragment =~ "Last stop."
    assert fragment =~ "Then you are done."
    refute fragment =~ "Rue de la Gare"
    assert length(Regex.scan(~r/data-stop="/, fragment)) == 1
    assert length(Regex.scan(~r/<button\b/, fragment)) == 1
  end

  defp one_heading?(fragment), do: length(Regex.scan(~r/<h1\b/, fragment)) == 1

  defp render_scenario(id) do
    attrs = apply(OperatorHost.Book.DriverApp, String.to_atom(id), []).attrs
    render_component(&OperatorHost.Components.StopScreen.stop/1, attrs)
  end
end
