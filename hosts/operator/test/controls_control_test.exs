defmodule OperatorHost.ControlsControlTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @patch_guard_ms 30_000
  @endpoint OperatorHost.Endpoint
  @controls_path "/admin/dev/fablebook/book/operator/journey/scenario_controls?scenario=primary"
  @empty_path "/admin/dev/fablebook/book/operator/journey/scenario_empty_controls?scenario=primary"

  test "the Inspector renders every compiled control and sends typed edits to the Canvas" do
    {:ok, view, html} = live(build_conn(), @controls_path)

    for {name, label} <- [
          {"enabled", "Enabled"},
          {"attempts", "Attempts"},
          {"ratio", "Ratio"},
          {"title", "Title"},
          {"state", "State"},
          {"settings", "Settings"}
        ] do
      assert has_element?(view, "#scenario-control-#{name}")
      assert has_element?(view, "#scenario-control-input-#{name}")
      assert html =~ label
    end

    assert has_element?(view, "#scenario-control-input-state option[value='0']", "Ready")
    assert has_element?(view, "#scenario-control-input-state option[value='1']", "Paused")
    assert has_element?(view, "#scenario-control-input-settings option[value='0']", "Compact")
    assert has_element?(view, "#scenario-control-input-settings option[value='1']", "Spacious")

    {changed_html, _uri} = change_control(view, "enabled", "false")
    assert canvas_html(changed_html) =~ "Enabled: false"

    {changed_html, _uri} = change_control(view, "attempts", "7")
    assert canvas_html(changed_html) =~ "Attempts: 7"

    {changed_html, _uri} = change_control(view, "ratio", "1.25")
    assert canvas_html(changed_html) =~ "Ratio: 1.25"

    {changed_html, _uri} = change_control(view, "title", "A changed title")
    assert canvas_html(changed_html) =~ "A changed title"

    {changed_html, _uri} = change_control(view, "state", "1")
    assert canvas_html(changed_html) =~ "State: Paused"

    {changed_html, _uri} = change_control(view, "settings", "1")
    assert canvas_html(changed_html) =~ "Gap: 8"
    assert has_element?(view, ".scenario-edited", "Edited")

    view |> element(".scenario-restore", "Restore scenario") |> render_click()
    restored_uri = assert_patch(view, @patch_guard_ms)
    assert URI.decode_query(URI.parse(restored_uri).query) == %{"scenario" => "primary"}
    assert canvas_html(render(view)) =~ "Enabled: true"
    assert canvas_html(render(view)) =~ "Gap: 4"
    refute has_element?(view, ".scenario-edited")
  end

  test "invalid drafts stay visible while the accepted URL and Canvas remain unchanged" do
    {:ok, view, _html} = live(build_conn(), @controls_path)
    {accepted_html, accepted_uri} = change_control(view, "title", "Last valid title")
    assert canvas_html(accepted_html) =~ "Last valid title"

    invalid_html =
      view
      |> element("#scenario-control-attempts")
      |> render_change(%{"name" => "attempts", "value" => "7items"})

    assert invalid_html =~ "aria-invalid=\"true\""

    assert has_element?(
             view,
             "#scenario-control-error-attempts[aria-live=polite][aria-atomic=true]",
             "Enter a valid value for this attr."
           )

    assert invalid_html =~ "Enter a valid value for this attr."
    assert invalid_html =~ "value=\"7items\""
    refute_patched(view)
    assert canvas_html(invalid_html) =~ "Last valid title"

    assert URI.decode_query(URI.parse(accepted_uri).query)["o"] ==
             "title=Last+valid+title"

    assert canvas_uri(invalid_html) == canvas_uri(accepted_html)

    corrected_html =
      view
      |> element("#scenario-control-attempts")
      |> render_change(%{"name" => "attempts", "value" => "8"})

    assert_patch(view, @patch_guard_ms)
    refute corrected_html =~ "Enter a valid value for this attr."
    assert canvas_html(corrected_html) =~ "Attempts: 8"
  end

  test "malformed, duplicate, and oversized URL overrides keep the base Scenario and can be restored" do
    for override <- [
          "title%3DMalformed%2",
          "title%3DFirst%26title%3DSecond",
          String.duplicate("a", 2_049),
          "enabled%3Dfalse%26unknown%3Dvalue"
        ] do
      path = @controls_path <> "&o=" <> override
      {:ok, view, html} = live(build_conn(), path)

      assert html =~ "Overrides could not be loaded."
      assert has_element?(view, ".scenario-state-error[role=alert]")
      assert has_element?(view, ".scenario-restore", "Restore scenario")
      assert canvas_html(html) =~ "Enabled: true"
      assert canvas_html(html) =~ "Controls demonstration"

      view |> element(".scenario-restore", "Restore scenario") |> render_click()
      restored_uri = assert_patch(view, @patch_guard_ms)
      assert URI.decode_query(URI.parse(restored_uri).query) == %{"scenario" => "primary"}
      refute has_element?(view, ".scenario-state-error")
    end
  end

  test "empty Attrs state remains explicit" do
    {:ok, empty_view, empty_html} = live(build_conn(), @empty_path)

    assert empty_html =~ "This Scenario has no editable attrs."
    assert empty_html =~ "Select a Scenario with declared attrs to edit them here."
    assert has_element?(empty_view, "iframe[data-canvas-frame]")
    refute has_element?(empty_view, ".scenario-control-form")
  end

  test "a valid empty string remains an accepted override" do
    {:ok, view, _html} = live(build_conn(), @controls_path)
    {changed_html, patched_uri} = change_control(view, "title", "")

    assert URI.decode_query(URI.parse(patched_uri).query)["o"] == "title="
    assert has_element?(view, ".scenario-edited", "Edited")
    assert canvas_html(changed_html) =~ ~s(id="controls-demo-enabled")
    assert changed_html =~ "value=\"\""
  end

  defp change_control(view, name, value) do
    html =
      view
      |> element("#scenario-control-#{name}")
      |> render_change(%{"name" => name, "value" => value})

    {html, assert_patch(view, @patch_guard_ms)}
  end

  defp canvas_html(html) do
    get(build_conn(), canvas_uri(html)) |> html_response(200)
  end

  defp canvas_uri(html) do
    Regex.run(
      ~r/src="([^"]*\/canvas\/operator\/(?:scenario_controls|scenario_empty_controls)\/primary[^"]*)"/,
      html
    )
    |> Enum.at(1)
    |> String.replace("&amp;", "&")
  end
end
