defmodule OperatorHost.ControlsSecurityTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @patch_guard_ms 30_000
  @endpoint OperatorHost.Endpoint
  @scenario_path "/admin/dev/fablebook/book/operator/journey/scenario_controls?scenario=primary"

  test "connected control and hostile URL inputs keep the atom count fixed and XSS escaped" do
    {:ok, view, _html} = live(build_conn(), @scenario_path)
    warm = change_control(view, "title", "Warm input")
    assert_patch(view, @patch_guard_ms)
    canvas_html(warm)

    control_inputs = [
      {"unknown-control", "value"},
      {"", ""},
      {"title", String.duplicate("x", 513)},
      {"title", "<img src=x onerror=alert(1)>"}
    ]

    for {name, value} <- control_inputs do
      html = change_control(view, name, value)

      if name == "title" and String.starts_with?(value, "<img") do
        assert_patch(view, @patch_guard_ms)
        canvas_html(html)
      end
    end

    warmed = change_control(view, "title", "Warm input")
    assert_patch(view, @patch_guard_ms)
    canvas_html(warmed)

    for {name, value} <- control_inputs do
      before_atoms = atom_count()
      result = change_control(view, name, value)
      assert atom_count() == before_atoms

      if name == "title" and String.starts_with?(value, "<img") do
        assert_patch(view, @patch_guard_ms)
        rendered_canvas = canvas_html(result)
        assert rendered_canvas =~ "&lt;img"
        refute rendered_canvas =~ "<img src=x onerror=alert(1)>"
      end
    end

    url_inputs = [
      "&o=title%3D%25FF",
      "&o=title%3Dfirst%26title%3Dsecond",
      "&o=" <> String.duplicate("x", 2_100)
    ]

    {:ok, warm_url_view, _warm_html} = live(build_conn(), @scenario_path)

    for suffix <- url_inputs do
      render_patch(warm_url_view, @scenario_path <> suffix)
      canvas_html(render(warm_url_view))
    end

    {:ok, url_view, _html} = live(build_conn(), @scenario_path)

    for suffix <- url_inputs do
      before_atoms = atom_count()
      hostile_html = render_patch(url_view, @scenario_path <> suffix)
      assert atom_count() == before_atoms
      assert has_element?(url_view, ".scenario-link[aria-current=page]", "Controls demonstration")
      assert has_element?(url_view, ".scenario-state-error[role=alert]")
      assert canvas_html(hostile_html) =~ "Controls demonstration"
    end
  end

  defp change_control(view, name, value) do
    view
    |> element("#scenario-control-title")
    |> render_change(%{"name" => name, "value" => value})
  end

  defp canvas_html(html) do
    get(build_conn(), canvas_uri(html)) |> html_response(200)
  end

  defp canvas_uri(html) do
    Regex.run(
      ~r/src="([^\"]*\/canvas\/operator\/scenario_controls\/primary[^\"]*)"/,
      html
    )
    |> Enum.at(1)
    |> String.replace("&amp;", "&")
  end

  defp atom_count, do: :erlang.system_info(:atom_count)
end
