defmodule VanillaWeb.CanvasRouteTest do
  use VanillaWeb.ConnCase

  import Phoenix.LiveViewTest

  @book_path "/dev/fablebook"

  setup do
    {:ok, catalog} = Fablebook.Catalog.load(VanillaWeb.Storybook, "compile")
    story = Enum.find(catalog.stories, &(&1.module == VanillaWeb.Storybook.Header))
    scenario = Enum.find(story.scenarios, &(&1.title == "Title only"))

    {:ok,
     header_path: "#{@book_path}/canvas/vanilla/#{story.id}/#{scenario.id}", story_id: story.id}
  end

  defp workbench_iframe_src(conn) do
    {:ok, _view, html} = live(conn, @book_path)

    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("iframe#book-canvas")
    |> LazyHTML.attribute("src")
    |> List.first()
  end

  test "the workbench iframe points at the macro-owned canvas path", %{conn: conn} do
    assert workbench_iframe_src(conn) =~ ~r{^/dev/fablebook/canvas/vanilla/[^/]+/[^/]+$}
  end

  test "the workbench iframe src is served through the host pipeline and root layout", %{
    conn: conn
  } do
    conn = get(build_conn(), workbench_iframe_src(conn))

    assert html_response(conn, 200) =~ ~s(<meta name="csrf-token")
    assert [csp] = get_resp_header(conn, "content-security-policy")
    assert csp =~ "frame-ancestors 'self'"
  end

  test "the canvas mounts a Header Scenario in #canvas-screen", %{header_path: header_path} do
    {:ok, view, _html} = live(build_conn(), header_path)

    assert view |> element("#canvas-screen") |> render() =~ "Listing posts"
  end

  test "an unknown or malformed canvas path shows the unavailable panel", %{story_id: story_id} do
    for path <- [
          "#{@book_path}/canvas/vanilla/#{story_id}/missing",
          "#{@book_path}/canvas/vanilla/only/two/segments/extra",
          "#{@book_path}/canvas"
        ] do
      assert html_response(get(build_conn(), path), 200) =~ "unavailable"
    end
  end
end
