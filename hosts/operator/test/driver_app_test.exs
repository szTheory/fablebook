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

  defp render_scenario(id) do
    attrs = apply(OperatorHost.Book.DriverApp, String.to_atom(id), []).attrs
    render_component(&OperatorHost.Components.StopScreen.stop/1, attrs)
  end
end
