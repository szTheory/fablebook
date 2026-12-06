defmodule OperatorHost.ControlsURLTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @patch_guard_ms 30_000
  @endpoint OperatorHost.Endpoint
  @scenario_path "/admin/dev/fablebook/book/operator/journey/scenario_controls?scenario=primary"
  @global_query "&vw=834&frame=phone&scheme=dark&theme=brand&direction=brand-direction&dir=rtl&locale=fr-CA&motion=reduce&zoom=125&twin=admin&check=axe"

  test "valid URL state reloads into the selected Scenario, controls and Canvas" do
    uri = @scenario_path <> @global_query <> "&o=title%3DShared+title%26enabled%3Dfalse"
    {:ok, view, html} = live(build_conn(), uri)

    assert has_element?(view, ".scenario-link[aria-current=page]", "Controls demonstration")
    assert has_element?(view, "#scenario-control-input-title[value='Shared title']")
    assert has_element?(view, "#scenario-control-input-enabled")
    refute has_element?(view, "#scenario-control-input-enabled[checked]")

    canvas_uri = canvas_uri(html)
    canvas_query = URI.decode_query(URI.parse(canvas_uri).query)

    assert Enum.all?(
             ~w(vw frame scheme theme direction dir locale motion zoom twin check),
             &Map.has_key?(canvas_query, &1)
           )

    assert canvas_query["vw"] == "834"
    assert canvas_query["scheme"] == "dark"
    assert canvas_query["dir"] == "rtl"
    assert canvas_html(html) =~ "Shared title"
    assert canvas_html(html) =~ "Enabled: false"
  end

  test "Back and Forward URL patches restore exact accepted Scenario and Canvas state" do
    {:ok, view, _html} = live(build_conn(), @scenario_path <> @global_query)
    patch_control(view, "title", "First")
    first_uri = assert_patch(view, @patch_guard_ms)
    assert URI.decode_query(URI.parse(first_uri).query)["o"] == "title=First"
    assert canvas_html(render(view)) =~ "First"

    patch_control(view, "title", "Second")
    second_uri = assert_patch(view, @patch_guard_ms)
    assert URI.decode_query(URI.parse(second_uri).query)["o"] == "title=Second"
    assert canvas_html(render(view)) =~ "Second"

    render_patch(view, first_uri)
    assert_patch(view, first_uri, @patch_guard_ms)
    assert has_element?(view, "#scenario-control-input-title[value='First']")
    assert canvas_html(render(view)) =~ "First"

    render_patch(view, second_uri)
    assert_patch(view, second_uri, @patch_guard_ms)
    assert has_element?(view, "#scenario-control-input-title[value='Second']")
    assert canvas_html(render(view)) =~ "Second"
  end

  test "text bursts replace after the first push, blur ends a burst, and discrete actions push" do
    {:ok, view, _html} = live(build_conn(), @scenario_path)

    assert %{kind: :push} = patch_event(view, "title", "First")
    assert %{kind: :replace} = patch_event(view, "title", "Second")

    view |> element("#scenario-control-input-title") |> render_blur()
    assert %{kind: :push} = patch_event(view, "title", "Third")
    assert %{kind: :push} = patch_event(view, "state", "1")
    assert %{kind: :push} = patch_event(view, "enabled", "false")

    view |> element(".scenario-restore", "Restore scenario") |> render_click()
    {ref, topic, _proxy} = view.proxy
    assert_receive {^ref, {:patch, ^topic, %{to: restored_uri, kind: :push}}}, @patch_guard_ms
    assert URI.decode_query(URI.parse(restored_uri).query) == %{"scenario" => "primary"}
  end

  test "malformed overrides remain visible, apply atomically and restore while preserving valid view state" do
    valid_uri = @scenario_path <> "&vw=834&scheme=dark&o=title%3DLast+valid"
    {:ok, view, _html} = live(build_conn(), valid_uri)
    bad_uri = @scenario_path <> "&vw=834&scheme=dark&o=enabled%3Dfalse%26unknown%3Dvalue"

    render_patch(view, bad_uri)
    assert_patch(view, bad_uri, @patch_guard_ms)
    assert has_element?(view, ".scenario-state-error[role=alert]")
    assert has_element?(view, ".scenario-restore", "Restore scenario")
    assert has_element?(view, "#scenario-control-input-title[value='Controls demonstration']")
    refute canvas_html(render(view)) =~ "Enabled: false"
    assert canvas_query(render(view))["vw"] == "834"
    assert canvas_query(render(view))["scheme"] == "dark"
    view |> element(".scenario-restore", "Restore scenario") |> render_click()
    {ref, topic, _proxy} = view.proxy
    assert_receive {^ref, {:patch, ^topic, %{to: restored_uri, kind: :push}}}, @patch_guard_ms

    assert URI.decode_query(URI.parse(restored_uri).query) == %{
             "scenario" => "primary",
             "vw" => "834",
             "scheme" => "dark"
           }

    refute has_element?(view, ".scenario-state-error")
    assert canvas_query(render(view))["vw"] == "834"

    render_patch(view, bad_uri)
    assert_patch(view, bad_uri, @patch_guard_ms)
    assert has_element?(view, ".scenario-state-error[role=alert]")
  end

  test "malformed view state is recoverable without losing the selected Scenario" do
    {:ok, view, _html} = live(build_conn(), @scenario_path)
    bad_uri = @scenario_path <> "&vw=08"

    render_patch(view, bad_uri)
    assert_patch(view, bad_uri, @patch_guard_ms)
    assert has_element?(view, ".scenario-link[aria-current=page]", "Controls demonstration")
    assert has_element?(view, ".scenario-state-error[role=alert]")
    assert has_element?(view, ".scenario-restore", "Restore scenario")

    view |> element(".scenario-restore", "Restore scenario") |> render_click()
    {ref, topic, _proxy} = view.proxy
    assert_receive {^ref, {:patch, ^topic, %{to: restored_uri, kind: :push}}}, @patch_guard_ms
    assert URI.decode_query(URI.parse(restored_uri).query) == %{"scenario" => "primary"}
    refute has_element?(view, ".scenario-state-error")
  end

  test "Canvas text derived from a URL override stays escaped" do
    {:ok, view, _html} = live(build_conn(), @scenario_path)
    payload = "<img src=x onerror=\"alert(1)\">"
    patch_control(view, "title", payload)
    assert_patch(view, @patch_guard_ms)

    rendered_canvas = canvas_html(render(view))
    assert rendered_canvas =~ "&lt;img"
    refute rendered_canvas =~ ~s(<img src=x)
  end

  defp patch_control(view, name, value) do
    view
    |> element("#scenario-control-#{name}")
    |> render_change(%{"name" => name, "value" => value})
  end

  defp patch_event(view, name, value) do
    patch_control(view, name, value)
    {ref, topic, _proxy} = view.proxy
    assert_receive {^ref, {:patch, ^topic, %{to: _uri} = opts}}, @patch_guard_ms
    opts
  end

  defp canvas_html(html) do
    get(build_conn(), canvas_uri(html)) |> html_response(200)
  end

  defp canvas_uri(html) do
    Regex.run(
      ~r/src="([^\"]*\/canvas\/operator\/(?:scenario_controls|scenario_empty_controls)\/primary[^\"]*)"/,
      html
    )
    |> Enum.at(1)
    |> String.replace("&amp;", "&")
  end

  defp canvas_query(html),
    do: html |> canvas_uri() |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
end
