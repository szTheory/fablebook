defmodule OperatorHost.ControlsTracerTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @patch_guard_ms 30_000
  @endpoint OperatorHost.Endpoint
  @screen_path "/admin/dev/fablebook/book/operator/screen/dispatcher_screen?scenario=failed_shipment"

  test "a declared string edit reaches the selected Canvas and canonical URL" do
    {:ok, view, html} = live(build_conn(), @screen_path)

    assert html =~ "Nobody was at the dock."
    assert has_element?(view, "#scenario-control-input-summary[value='Nobody was at the dock.']")
    assert html =~ "Summary"

    changed_html =
      view
      |> element("#scenario-control-summary")
      |> render_change(%{"name" => "summary", "value" => "Dispatch the recovery team."})

    patched_uri = assert_patch(view, @patch_guard_ms)
    parsed_patch = URI.parse(patched_uri)
    assert parsed_patch.path == URI.parse(@screen_path).path
    assert URI.decode_query(parsed_patch.query)["scenario"] == "failed_shipment"
    assert URI.decode_query(parsed_patch.query)["o"] == "summary=Dispatch+the+recovery+team."

    assert changed_html =~ "value=\"Dispatch the recovery team.\""

    assert changed_html =~
             "canvas/operator/dispatcher_recovery/failed_shipment?o=summary%3DDispatch%2Bthe%2Brecovery%2Bteam."

    canvas_uri =
      Regex.run(
        ~r/src="([^"]*\/canvas\/operator\/dispatcher_recovery\/failed_shipment\?o=[^"]+)"/,
        changed_html
      )
      |> Enum.at(1)
      |> String.replace("&amp;", "&")

    canvas_html = get(build_conn(), canvas_uri) |> html_response(200)
    assert canvas_html =~ "Dispatch the recovery team."
    refute canvas_html =~ "Nobody was at the dock."

    invalid_html =
      view
      |> element("#scenario-control-summary")
      |> render_change(%{"name" => "summary", "value" => String.duplicate("x", 513)})

    assert invalid_html =~ "aria-invalid=\"true\""
    assert invalid_html =~ "Enter a valid value for this attr."
    assert invalid_html =~ "value=\"#{String.duplicate("x", 513)}\""
    refute_patched(view)

    assert invalid_html =~
             "canvas/operator/dispatcher_recovery/failed_shipment?o=summary%3DDispatch%2Bthe%2Brecovery%2Bteam."
  end
end
