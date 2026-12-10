defmodule VanillaWeb.CanvasTokenTest do
  @moduledoc """
  CTAIN-03: the workbench and each canvas share a topic only through a signed,
  expiring token minted into the iframe src of the macro-owned canvas.
  """
  use VanillaWeb.ConnCase

  import Phoenix.LiveViewTest

  alias Fablebook.CanvasToken

  @book_path "/dev/fablebook"
  @copy "Reload the UI catalog to refresh this Canvas"

  setup do
    {:ok, catalog} = Fablebook.Catalog.load(VanillaWeb.Storybook, "compile")
    story = Enum.find(catalog.stories, &(&1.module == VanillaWeb.Storybook.Header))
    scenario = Enum.find(story.scenarios, &(&1.title == "Title only"))
    {:ok, canvas_path: "#{@book_path}/canvas/vanilla/#{story.id}/#{scenario.id}"}
  end

  defp iframe_src(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("iframe#book-canvas")
    |> LazyHTML.attribute("src")
    |> List.first()
  end

  defp token_of(src),
    do: src |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query() |> Map.fetch!("fbt")

  defp workbench_src(conn) do
    {:ok, view, html} = live(conn, @book_path)
    {view, iframe_src(html)}
  end

  defp assert_rejected(html) do
    doc = LazyHTML.from_fragment(html)
    assert LazyHTML.query(doc, "main[data-canvas-token-error]") |> Enum.count() == 1
    assert LazyHTML.query(doc, ~s([data-error-type="invalid_canvas_token"])) |> Enum.count() == 1
    assert LazyHTML.query(doc, "#canvas-screen") |> Enum.count() == 0
    assert html =~ @copy
    refute html =~ "Listing posts"
  end

  test "the connected workbench iframe src carries a token that verifies to a canvas topic" do
    {_view, src} = workbench_src(build_conn())

    assert {:ok, "fablebook:canvas:" <> id} =
             CanvasToken.verify(VanillaWeb.Endpoint, token_of(src))

    assert byte_size(id) == 22
  end

  test "a GET of the minted src renders the Scenario", %{conn: conn} do
    {_view, src} = workbench_src(conn)
    {:ok, view, _html} = live(build_conn(), src)

    assert view |> element("#canvas-screen") |> render() =~ "probe ok"
  end

  test "the src is identical across immediate renders of one workbench", %{conn: conn} do
    {view, src} = workbench_src(conn)

    assert iframe_src(render(view)) == src
    assert iframe_src(render(view)) == src
  end

  test "an absent token renders normally with no topic", %{canvas_path: path} do
    {:ok, view, _html} = live(build_conn(), path)

    assert view |> element("#canvas-screen") |> render() =~ "Listing posts"
    assert :sys.get_state(view.pid).socket.assigns.canvas_topic == nil
  end

  describe "rejected tokens never run the Scenario" do
    setup %{conn: conn} do
      {_view, src} = workbench_src(conn)
      token = token_of(src)
      {:ok, id: id_of(token), token: token}
    end

    defp id_of(token) do
      {:ok, id} =
        Phoenix.Token.verify(VanillaWeb.Endpoint, CanvasToken.salt(), token, max_age: 300)

      id
    end

    defp reject(path, token) do
      url = "#{path}?fbt=#{token}"
      assert_rejected(html_response(get(build_conn(), url), 200))
      {:ok, _view, html} = live(build_conn(), url)
      assert_rejected(html)
      refute html =~ token
    end

    test "forged", %{canvas_path: path, token: token} do
      <<head::binary-size(10), char, rest::binary>> = token
      reject(path, <<head::binary, if(char == ?A, do: ?B, else: ?A), rest::binary>>)
    end

    test "wrong salt", %{canvas_path: path, id: id} do
      reject(path, Phoenix.Token.sign(VanillaWeb.Endpoint, "other salt", id))
    end

    test "expired", %{canvas_path: path, id: id} do
      now = System.system_time(:second) - 301
      reject(path, CanvasToken.mint(VanillaWeb.Endpoint, id, now: now))
    end
  end

  test "the workbench and the canvas subscribe to the same verified topic", %{conn: conn} do
    {workbench, src} = workbench_src(conn)
    {:ok, canvas, _html} = live(build_conn(), src)
    {:ok, topic} = CanvasToken.verify(VanillaWeb.Endpoint, token_of(src))

    assert :sys.get_state(canvas.pid).socket.assigns.canvas_topic == topic

    subscribers = Vanilla.PubSub |> Registry.lookup(topic) |> Enum.map(&elem(&1, 0))
    assert workbench.pid in subscribers
    assert canvas.pid in subscribers
  end

  test "an unknown extra query key still shows the unavailable panel", %{conn: conn} do
    {_view, src} = workbench_src(conn)
    {:ok, view, html} = live(build_conn(), src <> "&unknown=1")

    refute has_element?(view, "#canvas-screen")
    assert html =~ "unavailable"
  end
end
